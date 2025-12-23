public class RequirementProcessor {
    
    @InvocableMethod(label='Process Requirements' 
                     category='Requirement')
    public static void processRequirements(List<Request> requests) {
        Set<Id> groupSeasonIds = new Set<Id>();
        Set<Id> contactIds = new Set<Id>();
        for (Request req : requests) {
            groupSeasonIds.addAll(req.groupSeasonIds);
            contactIds.add(req.contactId);
        }

        Map<Id, Contact> contactMap = new Map<Id, Contact>([
            SELECT Id
            FROM Contact
            WHERE Id IN :contactIds
        ]);

        List<Requirement__c> requirements = [
            SELECT Id, Name, Group_Season__c,Group_Season__r.Group__r.Outbound_Email_Short_Name__c, Requirement_Source__r.Name, Requirement_Source__r.Requirement_Order_Type__c, Status__c
            FROM Requirement__c
            WHERE Group_Season__c IN :groupSeasonIds
            AND Group_Season__r.Number_of_Active_GSE__c > 0
        ];

        Map<Id, List<Requirement__c>> groupSeasonToRequirementsMap = new Map<Id, List<Requirement__c>>();

        for (Requirement__c requirement : requirements) {
            if (!groupSeasonToRequirementsMap.containsKey(requirement.Group_Season__c)) {
                groupSeasonToRequirementsMap.put(requirement.Group_Season__c, new List<Requirement__c>());
            }
            
            groupSeasonToRequirementsMap.get(requirement.Group_Season__c).add(requirement);
        }

        List<Contact> contacts = new List<Contact>();
        Set<Id> contactIdSet = new Set<Id>();

        for (Request req : requests) {
            if (!contactIdSet.contains(req.contactId)) {
                contactIdSet.add(req.contactId);
            
                Contact contact = contactMap.get(req.contactId);
                List<Requirement__c> requestRequirements = new List<Requirement__c>();

                for (Id groupSeasonId : req.groupSeasonIds) {
                    if(groupSeasonToRequirementsMap.containsKey(groupSeasonId)) {
                        requestRequirements.addAll(groupSeasonToRequirementsMap.get(groupSeasonId));
                    }
                }

                
                contact.Requirements_List__c = getRequirementsText(requestRequirements);
                contacts.add(contact);
            }
        }

        update contacts;
    }

    public static String getRequirementsText(List<Requirement__c> requirements) {
        List<RequirementWrapper> requirementWrappers = new List<RequirementWrapper>();
        for (Requirement__c requirement : requirements) {
            requirementWrappers.add(new RequirementWrapper(requirement));
        }

        requirementWrappers.sort();


        String requirementText = '';
        String currentGroup = '';
        String currentRequirementOrderType = '';
        Boolean first = true;

        for (RequirementWrapper requirementWrapper : requirementWrappers) {
            if (!currentGroup.equals(requirementWrapper.req.Group_Season__r.Group__r.Outbound_Email_Short_Name__c)) {
                currentGroup = requirementWrapper.req.Group_Season__r.Group__r.Outbound_Email_Short_Name__c == null ? '' : requirementWrapper.req.Group_Season__r.Group__r.Outbound_Email_Short_Name__c;
                if (!first) {
                    requirementText += '\n\n';
                }
            }

            requirementText += currentGroup + ':\n';

            if (!currentRequirementOrderType.equals(requirementWrapper.req.Requirement_Source__r.Requirement_Order_Type__c)) {
                currentRequirementOrderType = requirementWrapper.req.Requirement_Source__r.Requirement_Order_Type__c == null ? '' : requirementWrapper.req.Requirement_Source__r.Requirement_Order_Type__c;
                if (currentRequirementOrderType.equals('a-Protection')) {
                    requirementText += 'DUE DECEMBER 31ST:\n';
                } else if (currentRequirementOrderType.equals('c-6 Weeks')) {
                    requirementText += '\nDUE 6 WEEKS BEFORE YOUR FIRST REGISTERED EVENT:\n';
                }
            }

            first = false;

            requirementText += requirementWrapper.req.Requirement_Source__r.Name + '-' + requirementWrapper.req.Status__c + '\n';
        
        }

        return requirementText;
    }
    
    public class Request {
        @InvocableVariable(label='Group Season IDs' 
                          description='List of Group Season IDs to filter requirements'
                          required=true)
        public List<Id> groupSeasonIds;
        
        @InvocableVariable(label='Contact ID' 
                          description='Contact ID'
                          required=true)
        public Id contactId;
    }

    public class RequirementWrapper implements Comparable {
        public Requirement__c req;
        
        public RequirementWrapper(Requirement__c requirement) {
            this.req = requirement;
        }
        
        public Integer compareTo(Object compareTo) {
            RequirementWrapper compareToReq = (RequirementWrapper)compareTo;
            
            String thisGroupName = this.req.Group_Season__r?.Group__r?.Outbound_Email_Short_Name__c;
            String otherGroupName = compareToReq.req.Group_Season__r?.Group__r?.Outbound_Email_Short_Name__c;
            
            if (thisGroupName == null && otherGroupName == null) {
                return compareByRequirementOrder(this.req, compareToReq.req);
            } else if (thisGroupName == null) {
                return 1; 
            } else if (otherGroupName == null) {
                return -1;
            }
            
            Integer groupComparison = thisGroupName.compareTo(otherGroupName);
            
            if (groupComparison == 0) {
                return compareByRequirementOrder(this.req, compareToReq.req);
            }
            
            return groupComparison;
        }
        
        private Integer compareByRequirementOrder(Requirement__c req1, Requirement__c req2) {
            String thisOrderType = req1.Requirement_Source__r?.Requirement_Order_Type__c;
            String otherOrderType = req2.Requirement_Source__r?.Requirement_Order_Type__c;
            
            if (thisOrderType == null && otherOrderType == null) {
                return 0;
            } else if (thisOrderType == null) {
                return 1;
            } else if (otherOrderType == null) {
                return -1;
            }
            
            return thisOrderType.compareTo(otherOrderType);
        }
    }
}