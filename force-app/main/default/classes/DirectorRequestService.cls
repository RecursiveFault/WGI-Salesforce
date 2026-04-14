public inherited sharing class DirectorRequestService {
  public class DirectorRequestException extends Exception {}

  public static void processApprovedDirectorRequests(Map<Id, Director_Request__c> newMap, Map<Id, Director_Request__c> oldMap) {
    List<Director_Request__c> requestsToProcess = new List<Director_Request__c>();
    List<String> approvedStatuses = new List<String>{'Approved', 'Auto-Approved'};

    for (Id key : newMap.keySet()) {
      Director_Request__c new_dr = newMap.get(key);
      Director_Request__c old_dr = oldMap.get(key);

      if (approvedStatuses.contains(new_dr.Status__c) && !approvedStatuses.contains(old_dr.Status__c)) {
        requestsToProcess.add(new_dr);
      }
    }

    if (!requestsToProcess.isEmpty()) {
      
      // Create/Update Contacts
      Map<Id, Contact> contactMap = buildContactMap(requestsToProcess);
      if (!contactMap.isEmpty()) {
        upsert contactMap.values();
      }

      // Create Groups
      Map<Id, Account> groupMap = buildGroupMap(requestsToProcess);
      if (!groupMap.isEmpty()) {
        insert groupMap.values();
      }

      // Map contacts and accounts to director requests
      Map<Id, Id> contactIds = new Map<Id, Id>();
      Map<Id, Id> groupIds = new Map<Id, Id>();
      for (Director_Request__c dr : requestsToProcess) {
        Id contactId = contactMap.containsKey(dr.Id) ? contactMap.get(dr.Id).Id : dr.Contact__c;
        contactIds.put(dr.Id, contactId);

        Id groupId = groupMap.containsKey(dr.Id) ? groupMap.get(dr.Id).Id : dr.Group__c;
        groupIds.put(dr.Id, groupId);
      }

      // Get current list of group seasons mapped to the group
      Map<Id, Group_Season__c> groupSeasonMap = buildGroupSeasonMap(requestsToProcess, groupIds, contactIds);
      if (!groupSeasonMap.isEmpty()) {
        upsert groupSeasonMap.values();
      }
      
      // Build users
      Set<Id> reactivatedContactIds = new Set<Id>();
      Map<Id, User> userMap = buildUserMap(requestsToProcess, contactIds, reactivatedContactIds);
      if (!userMap.isEmpty()) {
        List<User> usersToInsert = new List<User>();
        List<User> usersToReactivate = new List<User>();
        for (User u : userMap.values()) {
          if (u.Id == null) {
            usersToInsert.add(u);
          } else if (reactivatedContactIds.contains(u.ContactId)) {
            usersToReactivate.add(u);
          }
        }
        if (!usersToInsert.isEmpty()) {
          try {
            insert usersToInsert;
            System.enqueueJob(new AssignPermissionSets(usersToInsert));
            List<Contact> contactsToFlag = new List<Contact>();
            for (User u : usersToInsert) {
              contactsToFlag.add(new Contact(
                Id = u.ContactId,
                Experience_Cloud_User__c = u.Id,
                Recalculate_Public_Group__c = true
              ));
            }
            if (!contactsToFlag.isEmpty()) {
              update contactsToFlag;
            }
          } catch (Exception e) {
            if (e.getMessage().contains('DUPLICATE_USERNAME')) {
              if (requestsToProcess.size() > 1) {
                requestsToProcess[0].addError('There is a duplicate username in this batch. At least one of the usernames already exists in this or another Salesforce organization. Process the records in a smaller batch to narrow down the results to find the duplicate username.');
              } else {
                requestsToProcess[0].addError('This is a duplicate username. The username already exists in this or another Salesforce organization. Update the username field on the director request and retry.');
              }
            } else {
              throw new DirectorRequestException(e.getMessage());
            }
          }
        }
        if (!usersToReactivate.isEmpty()) {
          update usersToReactivate;
          List<Contact> contactsToFlag = new List<Contact>();
          for (User u : usersToReactivate) {
            contactsToFlag.add(new Contact(
              Id = u.ContactId,
              Experience_Cloud_User__c = u.Id,
              Recalculate_Public_Group__c = true
            ));
          }
          if (!contactsToFlag.isEmpty()) {
            update contactsToFlag;
          }
        }
      }

      List<Director_Request__c> requestsToUpdate = new List<Director_Request__c>();
      for (Director_Request__c dr : requestsToProcess) {
        // Create copy of Director Request
        Director_Request__c requestToUpdate = new Director_Request__c();
        requestToUpdate.Id = dr.Id;
        // Update Contact and Account lookups
        if (contactMap.containsKey(dr.Id)) {
          requestToUpdate.Contact__c = contactMap.get(dr.Id).Id;
        }
        if (groupMap.containsKey(dr.Id)) {
          requestToUpdate.Group__c = groupMap.get(dr.Id).Id;
        }
        Id groupId = groupMap.containsKey(dr.Id) ? groupMap.get(dr.Id).Id : dr.Group__c;
        if (groupSeasonMap.containsKey(groupId)) {
          requestToUpdate.Group_Season__c = groupSeasonMap.get(groupId).Id;
        }
        Id contactId = contactMap.containsKey(dr.Id) ? contactMap.get(dr.Id).Id : dr.Contact__c;
        if (userMap.containsKey(contactId)) {
          requestToUpdate.Experience_Cloud_User__c = userMap.get(contactId).Id;
        }
        // Add to list of records to update
        requestsToUpdate.add(requestToUpdate);
      }

      update requestsToUpdate;
    }
  }

  // Create Contact
  private static Map<Id, Contact> buildContactMap(List<Director_Request__c> drs) {
    Map<Id, Contact> contactMap = new Map<Id, Contact>();
    for (Director_Request__c dr : drs) {
      Contact con = new Contact();
      con.Id = String.isNotBlank(dr.Contact__c) ? dr.Contact__c : null;
      con.FirstName = dr.First_Name__c;
      con.LastName = dr.Last_Name__c;
      con.Email = dr.Email__c;
      con.npe01__HomeEmail__c = dr.Email__c;
      con.MailingStreet = dr.Mailing_Street__c;

      if (String.isNotBlank(dr.Mailing_Street_2__c)) {
        con.MailingStreet += '\n' + dr.Mailing_Street_2__c;
      }

      con.MailingCity = dr.City__c;
      con.MailingState = dr.State__c;
      con.MailingPostalCode = dr.Postal_Code__c;
      con.MailingCountry = dr.Country__c;
      contactMap.put(dr.Id, con);
    }
    return contactMap;
  }
  
  // Create Group
  private static Map<Id, Account> buildGroupMap(List<Director_Request__c> drs) {
    Map<Id, Account> groupMap = new Map<Id, Account>();
    for (Director_Request__c dr : drs) {
      if (dr.Group__c == null) {
        Account grp = new Account();
        grp.Name = dr.Group_Name__c;
        grp.Status__c = 'Active';
        grp.Short_Name__c = dr.Group_Name__c;
        grp.BillingCity = dr.Group_City__c;
        grp.BillingState = dr.Group_State__c;
        grp.BillingCountry = dr.Group_Country__c;
        grp.Division_Type__c = dr.Division__c;
        grp.Division_Class__c = dr.Class__c;
        grp.Group_Phone__c = dr.grpphone__c;

        grp.Band_Director_Name__c = dr.Band_Director_Name__c;
        grp.Band_Director_Email__c = dr.Band_Director_Email__c;

        if (dr.School_Name__c != null) {
          grp.School_Name__c = dr.School_Name__c;
          grp.School_District_Name__c = dr.School_District__c;
          grp.School_Phone__c = dr.School_Phone__c;
          grp.School_Street__c = dr.School_Street__c;
          grp.School_City__c = dr.Group_City__c;
          grp.School_State__c = dr.Group_State__c;
          grp.BillingStreet = dr.School_Street__c;
        }
        grp.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Group').getRecordTypeId();
        groupMap.put(dr.Id, grp);
      }
    }
    return groupMap;
  }
  
  // Create Group Season
  private static Map<Id, Group_Season__c> buildGroupSeasonMap(List<Director_Request__c> drs, Map<Id, Id> groupIds, Map<Id, Id> contactIds) {
    Map<Id, Group_Season__c> groupSeasonMap = new Map<Id, Group_Season__c>();    
    
    // Get current season
    List<Season__c> seasons = [
      SELECT Id 
      FROM Season__c 
      WHERE Start_Date__c <= :Date.today() 
        AND End_Date__c >= :Date.today() 
      LIMIT 1
    ];
    Id currentSeasonId = !seasons.isEmpty() ? seasons[0].Id : null;
    System.debug(currentSeasonId);
    
    // Get current group seasons
    for (Group_Season__c gs : [
      SELECT Id, Group__c 
      FROM Group_Season__c 
      WHERE Season__c = :currentSeasonId 
        AND Group__c IN :groupIds.values()
    ]) {
      groupSeasonMap.put(gs.Group__c, gs);
    }

    // Create/update group seasons as needed
    for (Director_Request__c dr : drs) {
      Group_Season__c gs;
      Id groupId = groupIds.get(dr.Id);
      Id contactId = contactIds.get(dr.Id);

      if (groupSeasonMap.containsKey(groupId)) {
        gs = groupSeasonMap.get(groupId);
      } else {
        gs = new Group_Season__c();
        gs.Name = 'Group Season';
        gs.Group__c = groupId;
        gs.Division_Type__c = dr.Division__c;
        gs.Division_Class__c = dr.Class__c;
        gs.Season__c = currentSeasonId;
        gs.Independent_Management_Contact_1_Name__c = dr.imc1__c;
        gs.Independent_Management_Contact_1_Email__c = dr.imc1_email__c;
        gs.Independent_Management_Contact_2_Name__c = dr.imc2__c;
        gs.Independent_Management_Contact_2_Email__c = dr.imc2_email__c;
        gs.Independent_Management_Contact_3_Name__c = dr.imc3__c;
        gs.Independent_Management_Contact_3_Email__c = dr.imc3_email__c;
        gs.BandDirectorName__c = dr.Band_Director_Name__c;
        gs.BandDirectorEmail__c = dr.Band_Director_Email__c;
        if (dr.UniversityInput__c != null){
          gs.University__c = Boolean.valueOf(dr.UniversityInput__c);
        }
        else{
          gs.University__c = false;
        }
        
      } 

      if (dr.Contact_Type__c == 'Primary Contact') {
        gs.Primary_Contact__c = contactId;
      } else if (dr.Contact_Type__c == 'Secondary Contact') {
        gs.Secondary_Contact__c = contactId;
      } else if (dr.Contact_Type__c == 'Financial Contact') {
        gs.Financial_Contact__c = contactId;
      }

      if (dr.Group__c != null) {
        groupSeasonMap.put(dr.Group__c, gs);
      } else {
        groupSeasonMap.put(groupId, gs);
      }
    }

    return groupSeasonMap;
  }
  
  // Create User
  private static Map<Id, User> buildUserMap(List<Director_Request__c> drs, Map<Id, Id> contactIds, Set<Id> reactivatedContactIds) {
    Map<Id, User> userMap = new Map<Id, User>();

    Profile profile = [SELECT Id FROM Profile WHERE Name = 'WGI Experience User (Partner Login)'];

    for (User u : [
      SELECT Id, ContactId, IsActive
      FROM User
      WHERE ContactId IN :contactIds.values()
    ]) {
      userMap.put(u.ContactId, u);
    }

    for (Director_Request__c dr : drs) {
      User u;
      Id contactId = contactIds.get(dr.Id);

      if (!userMap.containsKey(contactId)) {
        u = new User();
        u.Username = dr.Username__c;
        u.Email = dr.Email__c;
        u.FirstName = dr.First_Name__c;
        u.LastName = dr.Last_Name__c;
        u.ContactId = contactId;
        u.Alias = dr.First_Name__c.substring(0, 1) + dr.Last_Name__c.substring(0, 3);
        u.ProfileId = profile.Id;
        // Set Defaults
        u.EmailEncodingKey = 'UTF-8';
        u.TimeZoneSidKey = 'America/Los_Angeles';
        u.LocaleSidKey = 'en_US';
        u.LanguageLocaleKey = 'en_US';
        userMap.put(contactId, u);
      } else if (!userMap.get(contactId).IsActive) {
        u = userMap.get(contactId);
        u.IsActive = true;
        u.FirstName = dr.First_Name__c;
        u.LastName = dr.Last_Name__c;
        u.Email = dr.Email__c;
        // Username intentionally not updated — reuses existing to avoid duplicate username errors
        reactivatedContactIds.add(contactId);
      }
    }

    return userMap;
  }

  public class AssignPermissionSets implements Queueable { 
    public List<User> users ; 
    public AssignPermissionSets(List<User> users){
        this.users = users ;  
    }
    public void execute(QueueableContext context) {
      List<PermissionSetAssignment> psas = new List<PermissionSetAssignment>();
      PermissionSet ps = [SELECT Id FROM PermissionSet WHERE Name = 'WGI_Directors_Portal_User' LIMIT 1];

        for(User u : users){
          PermissionSetAssignment psa = new PermissionSetAssignment();
          psa.AssigneeId = u.Id;
          psa.PermissionSetId = ps.Id;
          psas.add(psa);
        }
        insert psas;
    }
  }
}