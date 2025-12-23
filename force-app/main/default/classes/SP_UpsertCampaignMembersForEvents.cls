public with sharing class SP_UpsertCampaignMembersForEvents {
    public class Request {
        @InvocableVariable(required=true)
        public Id eventId;
    }

    @InvocableMethod(
        label='Upsert Campaign Members for Events'
        description='Creates/Updates Campaign Members based on Group Season Events and their registration statuses.'
    )
    public static void setCampaignMemberStatusForEvent(List<Request> requests) {
        Set<Id> eventIds = new Set<Id>();

        for(Request request : requests) {
            if(request != null) {
                if(request.eventId != null) {
                    eventIds.add(request.eventId);
                }
            }
        }

        // Retrieve Group Season Events associated with the provided Event IDs
        List<Group_Season_Event__c> gseList = [
            SELECT Id, Event__c, Event__r.Campaign__c, Group_Season__c, Group_Season__r.Primary_Contact__c, Group_Season__r.Secondary_Contact__c, Group_Season__r.Financial_Contact__c
            FROM Group_Season_Event__c
            WHERE Event__c IN :eventIds
        ];

        // Exit if no Group Season Events found
        if(gseList.isEmpty()) {
            return;
        }

        // Collect the Contact IDs from the Group Season Events
        Set<Id> contactIds = new Set<Id>();
        for (Group_Season_Event__c gse : gseList) {
            if (gse.Group_Season__r.Primary_Contact__c != null) {
                contactIds.add(gse.Group_Season__r.Primary_Contact__c);
            }
            if (gse.Group_Season__r.Secondary_Contact__c != null) {
                contactIds.add(gse.Group_Season__r.Secondary_Contact__c);
            }
            if (gse.Group_Season__r.Financial_Contact__c != null) {
                contactIds.add(gse.Group_Season__r.Financial_Contact__c);
            }
        }

        // Collect Group Season IDs from the Group Season Events
        Set<Id> groupSeasonIds = new Set<Id>();
        for (Group_Season_Event__c gse : gseList) {
            if (gse.Group_Season__c != null) {
                groupSeasonIds.add(gse.Group_Season__c);
            }
        }

        // Retrieve Events based on provided IDs
        List<Event__c> eventList = [
            SELECT Id, Campaign__c
            FROM Event__c
            WHERE Id IN :eventIds
        ];

        // Exit if no Events found
        if(eventList.isEmpty()) {
            return;
        }

        // Retrieve active Group Seasons associated with the collected Contact IDs
        List<Group_Season__c> activeSeasons = [
            SELECT Id,
                    SP_Season_Active__c,
                    Primary_Contact__c,
                    Secondary_Contact__c,
                    Financial_Contact__c
            FROM Group_Season__c
            WHERE SP_Season_Active__c = true
                AND (Primary_Contact__c   IN :contactIds
                    OR Secondary_Contact__c IN :contactIds
                    OR Financial_Contact__c IN :contactIds)
        ];

        // Also collect all Season IDs
        Set<Id> allSeasonIds = new Set<Id>();

        for(Group_Season__c gs : activeSeasons) {
            allSeasonIds.add(gs.Id);
        }

        // Retrieve relevant Group Season Events based on Event IDs and active Season IDs
        List<Group_Season_Event__c> relevantGSEs = [
            SELECT Id, Event__c, Group_Season__c, SP_Season_Active__c, SP_Registration_Requirements_Status__c, Event__r.Campaign__c
            FROM Group_Season_Event__c
            WHERE Event__c IN :eventIds
            AND Group_Season__c IN :allSeasonIds
            AND SP_Season_Active__c = true
        ];

        // Map of Season IDs to a list of their associated Group Season Events
        Map<Id, List<Group_Season_Event__c>> gseBySeasonId = new Map<Id, List<Group_Season_Event__c>>();
        List<Id> campaignIds = new List<Id>();
        for(Group_Season_Event__c gse : relevantGSEs) {
            if(!gseBySeasonId.containsKey(gse.Group_Season__c)) {
                gseBySeasonId.put(gse.Group_Season__c, new List<Group_Season_Event__c>());
            }
            gseBySeasonId.get(gse.Group_Season__c).add(gse);

            if(gse.Event__r.Campaign__c != null) {
                campaignIds.add(gse.Event__r.Campaign__c);
            }
        }

        // Retrieve Campaign Members associated with the collected Campaign IDs
        List<CampaignMember> campaignMembers = [
            SELECT Id, CampaignId, ContactId, Status
            FROM CampaignMember
            WHERE CampaignId IN :campaignIds
            AND ContactId != null
        ];


        // Create a set to hold Contact IDs
        Map<Id, CampaignMember> cmContactIds = new Map<Id, CampaignMember>();
        for (CampaignMember cm : campaignMembers) {
            if (cm.ContactId != null) {
                cmContactIds.put(cm.ContactId, cm);
            }
        }

        // Prepare lists for new Campaign Member Statuses and Campaign Members to update
        List<CampaignMember> campaignMembersToUpsert = new List<CampaignMember>();

        // Iterate through Group Seasons to determine and set Campaign Member Statuses
        Map<Id, Set<Id>> contactIdsForCampaigns = new Map<Id, Set<Id>>();
        for(Group_Season__c gs : activeSeasons) {
            List<Group_Season_Event__c> gseListForSeason = gseBySeasonId.get(gs.Id);
            if(gseListForSeason == null) {
                continue;
            }

            // Determine the best status from associated Group Season Events
            Set<String> registrationStatuses = new Set<String>();
            for(Group_Season_Event__c gse : gseListForSeason) {
                if(gse.SP_Registration_Requirements_Status__c != null) {
                    registrationStatuses.add(gse.SP_Registration_Requirements_Status__c);
                }
            }

            String derivedStatus = pickBestStatus(registrationStatuses);

            // Create / Update Campaign Members for each Key Contact in each Group Season Event
            for(Group_Season_Event__c gse : gseListForSeason) {
                if (gse.Event__r.Campaign__c != null) {
                    if(!contactIdsForCampaigns.containsKey(gse.Event__r.Campaign__c)) {
                        contactIdsForCampaigns.put(gse.Event__r.Campaign__c, new Set<Id>());
                    }

                    if(gs.Primary_Contact__c != null && !contactIdsForCampaigns.get(gse.Event__r.Campaign__c).contains(gs.Primary_Contact__c)) {
                        CampaignMember cm = new CampaignMember();

                        if(cmContactIds.containsKey(gs.Primary_Contact__c)) {
                            cm.Id = cmContactIds.get(gs.Primary_Contact__c).Id;
                        }
                        else {
                            cm.ContactId = gs.Primary_Contact__c;
                            cm.CampaignId = gse.Event__r.Campaign__c;
                            cm.GroupSeasonEventID__c = gse.Id;
                            cm.Group_Season_Event__c = gse.Id;
                        }

                        if(derivedStatus != null) {
                            cm.Status = derivedStatus;
                        }
                        else {
                            cm.Status = 'Prospect';
                        }

                        campaignMembersToUpsert.add(cm);
                        contactIdsForCampaigns.get(gse.Event__r.Campaign__c).add(gs.Primary_Contact__c);
                    }

                    if(gs.Secondary_Contact__c != null && !contactIdsForCampaigns.get(gse.Event__r.Campaign__c).contains(gs.Secondary_Contact__c)) {
                        CampaignMember cm = new CampaignMember();

                        if(cmContactIds.containsKey(gs.Secondary_Contact__c)) {
                            cm.Id = cmContactIds.get(gs.Secondary_Contact__c).Id;
                        }
                        else {
                            cm.ContactId = gs.Secondary_Contact__c;
                            cm.CampaignId = gse.Event__r.Campaign__c;
                            cm.GroupSeasonEventID__c = gse.Id;
                            cm.Group_Season_Event__c = gse.Id;
                        }

                        if(derivedStatus != null) {
                            cm.Status = derivedStatus;
                        }
                        else {
                            cm.Status = 'Prospect';
                        }

                        campaignMembersToUpsert.add(cm);
                        contactIdsForCampaigns.get(gse.Event__r.Campaign__c).add(gs.Secondary_Contact__c);
                    }

                    if(gs.Financial_Contact__c != null && !contactIdsForCampaigns.get(gse.Event__r.Campaign__c).contains(gs.Financial_Contact__c)) {
                        CampaignMember cm = new CampaignMember();

                        if(cmContactIds.containsKey(gs.Financial_Contact__c)) {
                            cm.Id = cmContactIds.get(gs.Financial_Contact__c).Id;
                        }
                        else {
                            cm.ContactId = gs.Financial_Contact__c;
                            cm.CampaignId = gse.Event__r.Campaign__c;
                            cm.GroupSeasonEventID__c = gse.Id;
                            cm.Group_Season_Event__c = gse.Id;
                        }

                        if(derivedStatus != null) {
                            cm.Status = derivedStatus;
                        }
                        else {
                            cm.Status = 'Prospect';
                        }

                        campaignMembersToUpsert.add(cm);
                        contactIdsForCampaigns.get(gse.Event__r.Campaign__c).add(gs.Financial_Contact__c);
                    }
                }
            }
        }

        // Update Campaign Members with new statuses
        if(!campaignMembersToUpsert.isEmpty()) {
            upsert campaignMembersToUpsert;
        }
    }

    private static String pickBestStatus(Set<String> statuses) {
        if (statuses == null || statuses.isEmpty()) {
            return 'Other';
        }

        List<String> priority = new List<String>{
            'Registered - Incomplete',
            'Waitlisted - Incomplete',
            'Registered - Complete',
            'Waitlisted - Complete'
        };

        for (String label : priority) {
            if (statuses.contains(label)) {
                return label;
            }
        }

        // fallback: anything else becomes "Other" to match the Flow
        return 'Other';
    }
}