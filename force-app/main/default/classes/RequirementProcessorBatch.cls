public class RequirementProcessorBatch implements Database.Batchable<sObject>{
    public Database.QueryLocator start(Database.BatchableContext bc) {
        List<Requirement__c> reqs = [SELECT Id, Group_Season__r.Primary_Contact__c, Group_Season__r.Secondary_Contact__c, Group_Season__r.Financial_Contact__c FROM Requirement__c WHERE BatchProcessCheck__c = true];

        Set<Id> contactIds = new Set<Id>();
        for (Requirement__c req : reqs) {
            if (req.Group_Season__r.Primary_Contact__c != null) {
                contactIds.add(req.Group_Season__r.Primary_Contact__c);
            }

            if (req.Group_Season__r.Secondary_Contact__c != null) {
                contactIds.add(req.Group_Season__r.Secondary_Contact__c);
            }

            if (req.Group_Season__r.Financial_Contact__c != null) {
                contactIds.add(req.Group_Season__r.Financial_Contact__c);
            }
        }
        Map<String, Object> bindMap = new Map<String, Object>();
        bindMap.put('contactIds', contactIds);
        return Database.getQueryLocatorWithBinds(
            'SELECT Id ' +
            ' FROM Contact ' +
            ' WHERE Id IN :contactIds OR Update_Requirements_List__c = true',
            bindMap,
            AccessLevel.SYSTEM_MODE
        );
    }

    public void execute(Database.BatchableContext bc, List<Contact> scope){
        System.debug(scope);


        List<Group_Season__c> groupSeasons = [SELECT Id, Primary_Contact__c, Secondary_Contact__c, Financial_Contact__c FROM Group_Season__c WHERE Primary_Contact__c IN :scope OR Secondary_Contact__c IN :scope OR Financial_Contact__c IN :scope];

        System.debug(groupSeasons);
        
        Map<Id, List<Group_Season__c>> contactToGroupSeasonsMap = new Map<Id, List<Group_Season__c>>();
       
        for (Group_Season__c groupSeason : groupSeasons) {
            if (groupSeason.Primary_Contact__c != null) {
                if (!contactToGroupSeasonsMap.containsKey(groupSeason.Primary_Contact__c)) {
                    contactToGroupSeasonsMap.put(groupSeason.Primary_Contact__c, new List<Group_Season__c>());
                }
            
                contactToGroupSeasonsMap.get(groupSeason.Primary_Contact__c).add(groupSeason);
            }

            if (groupSeason.Secondary_Contact__c != null) {
                if (!contactToGroupSeasonsMap.containsKey(groupSeason.Secondary_Contact__c)) {
                    contactToGroupSeasonsMap.put(groupSeason.Secondary_Contact__c, new List<Group_Season__c>());
                }
            
                contactToGroupSeasonsMap.get(groupSeason.Secondary_Contact__c).add(groupSeason);
            }

            if (groupSeason.Financial_Contact__c != null) {
                if (!contactToGroupSeasonsMap.containsKey(groupSeason.Financial_Contact__c)) {
                    contactToGroupSeasonsMap.put(groupSeason.Financial_Contact__c, new List<Group_Season__c>());
                }
            
                contactToGroupSeasonsMap.get(groupSeason.Financial_Contact__c).add(groupSeason);
            }
        }

        List<Requirement__c> requirements = [
            SELECT Id, Name, Group_Season__c,Group_Season__r.Group__r.Outbound_Email_Short_Name__c, Requirement_Source__r.Name, Requirement_Source__r.Requirement_Order_Type__c, Status__c
            FROM Requirement__c
            WHERE Group_Season__c IN :groupSeasons
            AND Group_Season__r.Number_of_Active_GSE__c > 0
        ];

        Map<Id, List<Requirement__c>> groupSeasonToRequirementsMap = new Map<Id, List<Requirement__c>>();

        for (Requirement__c requirement : requirements) {
            if (!groupSeasonToRequirementsMap.containsKey(requirement.Group_Season__c)) {
                groupSeasonToRequirementsMap.put(requirement.Group_Season__c, new List<Requirement__c>());
            }
            
            groupSeasonToRequirementsMap.get(requirement.Group_Season__c).add(requirement);
        }

        for (Contact contact : scope) {
            List<Requirement__c> contactRequirements = new List<Requirement__c>();
            List<Group_Season__c> contactGroupSeasons = contactToGroupSeasonsMap.get(contact.Id);

            if (contactGroupSeasons != null) {
                for (Group_Season__c groupSeason : contactGroupSeasons) {
                    if(groupSeasonToRequirementsMap.containsKey(groupSeason.Id)) {
                        contactRequirements.addAll(groupSeasonToRequirementsMap.get(groupSeason.Id));
                    }
                }

                contact.Requirements_List__c = RequirementProcessor.getRequirementsText(contactRequirements);
            }
            contact.Update_Requirements_List__c = false;
        }

        update scope; 
    }

    public void finish(Database.BatchableContext bc){
        List<Requirement__c> reqs = [SELECT Id, BatchProcessCheck__c FROM Requirement__c WHERE BatchProcessCheck__c = true];
        for (Requirement__c req : reqs) {
            req.BatchProcessCheck__c = false;
        }

        update reqs;
   }
}