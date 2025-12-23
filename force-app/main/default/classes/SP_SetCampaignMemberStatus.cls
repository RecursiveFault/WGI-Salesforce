public with sharing class SP_SetCampaignMemberStatus {
    public class Request {
        @InvocableVariable(required=true)
        public List<Id> groupSeasonEventIds;
    }

    @InvocableMethod(
        label='Set Campaign Member Status from Group Season Events'
        description='Updates CampaignMember.Status based on Group_Season__c / Group_Season_Event__c registration statuses.'
    )
    public static void setCampaignMemberStatus(List<Request> requests) {
        // Collect all Group Season Event IDs from the requests
        Set<Id> gseIds = new Set<Id>();
        for (Request request : requests) {
            if(request != null && request.groupSeasonEventIds != null) {
                gseIds.addAll(request.groupSeasonEventIds);
            }
        }

        // Exit if no Group Season Event IDs provided
        if(gseIds.isEmpty()) {
            return;
        }

        // Retrieve Group Season Events based on provided IDs
        List<Group_Season_Event__c> gseList = [
            SELECT Id, Event__c, Event__r.Campaign__c
            FROM Group_Season_Event__c
            WHERE Id IN :gseIds
        ];

        // Exit if no Group Season Events found
        if(gseList.isEmpty()) {
            return;
        }

        // Collect Campaign IDs and Event IDs from the Group Season Events
        Set<Id> campaignIds = new Set<Id>();
        Set<Id> eventIds = new Set<Id>();

        for (Group_Season_Event__c gse : gseList) {
            if (gse.Event__r.Campaign__c != null) {
                campaignIds.add(gse.Event__r.Campaign__c);
            }
            if (gse.Event__c != null) {
                eventIds.add(gse.Event__c);
            }
        }

        // Exit if no Campaign IDs found
        if(campaignIds.isEmpty()) {
            return;
        }

        // Retrieve Campaign Members associated with the collected Campaign IDs
        List<CampaignMember> campaignMembers = [
            SELECT Id, CampaignId, ContactId, Status
            FROM CampaignMember
            WHERE CampaignId IN :campaignIds
            AND ContactId != null
        ];

        // Exit if no Campaign Members found
        if (campaignMembers.isEmpty()) {
            return;
        }

        // Collect Contact IDs from Campaign Members
        Set<Id> contactIds = new Set<Id>();
        for (CampaignMember cm : campaignMembers) {
            if (cm.ContactId != null) {
                contactIds.add(cm.ContactId);
            }
        }

        // Exit if no Contact IDs found
        if (contactIds.isEmpty()) {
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

        // Map of Key Contact IDs to a set of their associated Season IDs
        // Also collect all Season IDs
        Map<Id, Set<Id>> seasonIdsByContactId = new Map<Id, Set<Id>>();
        Set<Id> allSeasonIds = new Set<Id>();

        for(Group_Season__c gs : activeSeasons) {
            if(gs.Primary_Contact__c != null) {
                if(!seasonIdsByContactId.containsKey(gs.Primary_Contact__c)) {
                    seasonIdsByContactId.put(gs.Primary_Contact__c, new Set<Id>());
                }
                seasonIdsByContactId.get(gs.Primary_Contact__c).add(gs.Id);
            }
            if(gs.Secondary_Contact__c != null) {
                if(!seasonIdsByContactId.containsKey(gs.Secondary_Contact__c)) {
                    seasonIdsByContactId.put(gs.Secondary_Contact__c, new Set<Id>());
                }
                seasonIdsByContactId.get(gs.Secondary_Contact__c).add(gs.Id);
            }
            if(gs.Financial_Contact__c != null) {
                if(!seasonIdsByContactId.containsKey(gs.Financial_Contact__c)) {
                    seasonIdsByContactId.put(gs.Financial_Contact__c, new Set<Id>());
                }
                seasonIdsByContactId.get(gs.Financial_Contact__c).add(gs.Id);
            }
            allSeasonIds.add(gs.Id);
        }

        // Retrieve relevant Group Season Events based on Event IDs and active Season IDs
        List<Group_Season_Event__c> relevantGSEs = [
            SELECT Id, Event__c, Group_Season__c, SP_Season_Active__c, SP_Registration_Requirements_Status__c
            FROM Group_Season_Event__c
            WHERE Event__c IN :eventIds
            AND Group_Season__c IN :allSeasonIds
            AND SP_Season_Active__c = true
        ];

        // Map of Season IDs to a list of their associated Group Season Events
        Map<Id, List<Group_Season_Event__c>> gseBySeasonId = new Map<Id, List<Group_Season_Event__c>>();
        for(Group_Season_Event__c gse : relevantGSEs) {
            if(!gseBySeasonId.containsKey(gse.Group_Season__c)) {
                gseBySeasonId.put(gse.Group_Season__c, new List<Group_Season_Event__c>());
            }
            gseBySeasonId.get(gse.Group_Season__c).add(gse);
        }

        // Retrieve existing Campaign Member Statuses for the collected Campaign IDs
        List<CampaignMemberStatus> existingStatuses = [
            SELECT Id, CampaignId, Label
            FROM CampaignMemberStatus
            WHERE CampaignId IN :campaignIds
        ];

        // Map of Campaign IDs to a set of their existing Status Labels
        Map<Id, Set<String>> existingStatusLabelsByCampaignId = new Map<Id, Set<String>>();
        for(CampaignMemberStatus cms : existingStatuses) {
            if(!existingStatusLabelsByCampaignId.containsKey(cms.CampaignId)) {
                existingStatusLabelsByCampaignId.put(cms.CampaignId, new Set<String>());
            }
            existingStatusLabelsByCampaignId.get(cms.CampaignId).add(cms.Label);
        }

        // Prepare lists for new Campaign Member Statuses and Campaign Members to update
        List<CampaignMemberStatus> statusesToInsert = new List<CampaignMemberStatus>();
        List<CampaignMember> campaignMembersToUpdate = new List<CampaignMember>();

        // Iterate through Campaign Members to determine necessary updates
        for(CampaignMember cm : campaignMembers) {
            if(cm.ContactId == null || cm.CampaignId == null) {
                continue;
            }

            Set<Id> associatedSeasonIds = seasonIdsByContactId.get(cm.ContactId);
            Set<String> registrationStatuses = new Set<String>();

            // Collect registration requirement statuses from associated seasons
            if(associatedSeasonIds != null) {
                for(Id seasonId : associatedSeasonIds) {
                    List<Group_Season_Event__c> gseForSeason = gseBySeasonId.get(seasonId);
                    if(gseForSeason != null) {
                        for(Group_Season_Event__c gse : gseForSeason) {
                            if(gse.SP_Registration_Requirements_Status__c != null) {
                                registrationStatuses.add(gse.SP_Registration_Requirements_Status__c);
                            }
                        }
                    }
                }
            }

            // Determine the best status for the Campaign Member
            String bestStatus = pickBestStatus(registrationStatuses);

            // Ensure the Campaign Member Status exists
            Set<String> existingLabels = existingStatusLabelsByCampaignId.get(cm.CampaignId);
            if(existingLabels == null || !existingLabels.contains(bestStatus)) {
                CampaignMemberStatus newStatus = new CampaignMemberStatus(
                    CampaignId = cm.CampaignId,
                    Label = bestStatus
                );
                statusesToInsert.add(newStatus);
                if(!existingStatusLabelsByCampaignId.containsKey(cm.CampaignId)) {
                    existingStatusLabelsByCampaignId.put(cm.CampaignId, new Set<String>());
                }
                existingStatusLabelsByCampaignId.get(cm.CampaignId).add(bestStatus);
            }

            //
            if(bestStatus != null && !bestStatus.equals(cm.Status)) {
                cm.Status = bestStatus;
                campaignMembersToUpdate.add(cm);
            }
        }

        // Insert new Campaign Member Statuses
        if(!statusesToInsert.isEmpty()) {
            insert statusesToInsert;
        }

        // Update Campaign Members with new statuses
        if(!campaignMembersToUpdate.isEmpty()) {
            update campaignMembersToUpdate;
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