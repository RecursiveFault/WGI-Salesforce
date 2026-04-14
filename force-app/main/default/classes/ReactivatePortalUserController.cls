public without sharing class ReactivatePortalUserController {

    @AuraEnabled(cacheable=true)
    public static User getLinkedUser(Id contactId) {
        List<Contact> contacts = [
            SELECT Id, Experience_Cloud_User__c
            FROM Contact
            WHERE Id = :contactId
            LIMIT 1
        ];
        if (contacts.isEmpty() || contacts[0].Experience_Cloud_User__c == null) {
            return null;
        }
        List<User> users = [
            SELECT Id, Name, IsActive
            FROM User
            WHERE Id = :contacts[0].Experience_Cloud_User__c
            LIMIT 1
        ];
        return users.isEmpty() ? null : users[0];
    }

    @AuraEnabled
    public static void reactivatePortalUser(Id contactId) {
        List<Contact> contacts = [
            SELECT Id, Experience_Cloud_User__c
            FROM Contact
            WHERE Id = :contactId
            LIMIT 1
        ];
        if (contacts.isEmpty() || contacts[0].Experience_Cloud_User__c == null) {
            throw new AuraHandledException('No Experience Cloud user is linked to this contact.');
        }
        List<User> users = [
            SELECT Id, IsActive
            FROM User
            WHERE Id = :contacts[0].Experience_Cloud_User__c
            LIMIT 1
        ];
        if (users.isEmpty()) {
            throw new AuraHandledException('The linked Experience Cloud user could not be found.');
        }
        if (users[0].IsActive) {
            throw new AuraHandledException('This user is already active.');
        }
        users[0].IsActive = true;
        update users[0];
    }
}
