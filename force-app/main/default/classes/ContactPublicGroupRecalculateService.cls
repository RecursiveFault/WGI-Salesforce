/**
 *  Description: Process Contact records where and add their user to the correct public group based
 *  on their active group season records and/or their judges status.
 *  Written By: Rachel Siepelinga 11-18-2022
 **/
public inherited sharing class ContactPublicGroupRecalculateService {
   
  public static void processPublicGroups(List<Contact> contacts) {
    // Get Public Groups
    Map<String, Id> publicGroupMap = new Map<String, Id>();
    Map<Id, String> publicGroupIdToNameMap = new Map<Id, String>();
    for (Group pg : [
      SELECT Id, DeveloperName
      FROM Group
      WHERE DeveloperName IN ('Directors_Color_Guard', 'Directors_Percussion', 'Directors_Winds', 'Judges_Color_Guard', 'Judges_Percussion', 'Judges_Winds')
    ]) {
      publicGroupMap.put(pg.DeveloperName, pg.Id);
      publicGroupIdToNameMap.put(pg.Id, pg.DeveloperName);
    }
    
    // Get Experience Cloud User for a Contact   
    // Get a list of all the contacts current divisions
    Map<Id, Id> contactToUserMap = new Map<Id, Id>();                 
    Map<Id, Set<String>> contactToPublicGroupAccessMap = new Map<Id, Set<String>>();
    for (Contact c : contacts) {
      contactToUserMap.put(c.Id,c.Experience_Cloud_User__c);
      
      if (c.Judge_Public_Group_Access__c != null) {
        contactToPublicGroupAccessMap.put(c.Id, new Set<String>());
        List<String> judgePublicGroupAccess = c.Judge_Public_Group_Access__c.split(';');
        for (String publicGroupName : judgePublicGroupAccess) {
          contactToPublicGroupAccessMap.get(c.Id).add(publicGroupName);
        }
      }
    }
    
    // Get a list of all the users' current groups
    Map<Id, List<GroupMember>> userGroupMemberMap =  new Map<Id, List<GroupMember>>();    
    for (GroupMember gm : [
      SELECT Id, UserOrGroupId, GroupId 
      FROM GroupMember 
      WHERE GroupId IN :publicGroupMap.values() 
      AND UserOrGroupId IN :contactToUserMap.values()
    ]) {
      if (gm.UserOrGroupId != null) {
        if (!userGroupMemberMap.containsKey(gm.UserOrGroupId)){
          userGroupMemberMap.put(gm.UserOrGroupId, new List<GroupMember>());
        } 
        userGroupMemberMap.get(gm.UserOrGroupId).add(gm);         
      }
    }

    for (Group_Season__c gs : [
      SELECT Id, Primary_Contact__c, Secondary_Contact__c, Financial_Contact__c, Division_Type__c 
      FROM Group_Season__c 
      WHERE Season__r.Start_Date__c <= TODAY 
        AND Season__r.End_Date__c > TODAY
        AND (Primary_Contact__c IN :contactToUserMap.keySet() 
          OR Secondary_Contact__c IN :contactToUserMap.keySet() 
          OR Financial_Contact__c IN :contactToUserMap.keySet()
        )
    ]) {
      // Repeat for SC, and FC
      Set<String> divisionTypeGroups = contactToPublicGroupAccessMap.containsKey(gs.Primary_Contact__c)
        ? contactToPublicGroupAccessMap.get(gs.Primary_Contact__c)
        :  new Set<String>();            
      divisionTypeGroups.add(convertDivisionTypeToGroup(gs.Division_Type__c));
      contactToPublicGroupAccessMap.put(gs.Primary_Contact__c, divisionTypeGroups);
      
      Set<String> divisionTypeGroupsSecondary = contactToPublicGroupAccessMap.containsKey(gs.Secondary_Contact__c)
        ? contactToPublicGroupAccessMap.get(gs.Secondary_Contact__c)
        : new Set<String>();
      divisionTypeGroupsSecondary.add(convertDivisionTypeToGroup(gs.Division_Type__c));
      contactToPublicGroupAccessMap.put(gs.Secondary_Contact__c, divisionTypeGroupsSecondary);
      
      Set<String> divisionTypeGroupsFinancial = contactToPublicGroupAccessMap.containsKey(gs.Financial_Contact__c)
        ? contactToPublicGroupAccessMap.get(gs.Financial_Contact__c)
        : new Set<String>();
      divisionTypeGroupsFinancial.add(convertDivisionTypeToGroup(gs.Division_Type__c));
      contactToPublicGroupAccessMap.put(gs.Financial_Contact__c, divisionTypeGroupsFinancial);
    }       
    
    // Create new group members and remove old group members
    List<GroupMember> groupMembersToInsert = new List<GroupMember>();
    List<GroupMember> groupMembersToDelete = new List<GroupMember>();
    for (Id contactId : contactToUserMap.keySet()) {
      Id userId = contactToUserMap.get(contactId);
      if (userId != null) {
        if (contactToPublicGroupAccessMap.containsKey(contactId)) {
          Set<String> publicGroupsToAccess = contactToPublicGroupAccessMap.get(contactId);            
          
          List<GroupMember> groupMembers = userGroupMemberMap.get(userId);
          if (groupMembers != null) { 
            
            for (GroupMember gm : userGroupMemberMap.get(userId)) {
              String groupName = publicGroupIdToNameMap.get(gm.GroupId);
              if (!publicGroupsToAccess.contains(groupName)) {
                // Remove the group because they don't have access to that division type
                groupMembersToDelete.add(gm);
              } else {
                // Remove from the list of division types because it means they already have access
                publicGroupsToAccess.remove(groupName);              
              }
            } 
          }
          
          // Create a group member for all divisions that are left in the list for the user
          for (String publicGroupName : publicGroupsToAccess) {
            Id publicGroupId = publicGroupMap.get(publicGroupName);
            if (publicGroupId != null) {
              GroupMember gm = new GroupMember();
              gm.GroupId = publicGroupId;
              gm.UserOrGroupId = userId;
              groupMembersToInsert.add(gm);
            } else {
              System.debug('Cannot find public group: ' + publicGroupName);
            }
          }
        } else {
          // Delete all their public group access because they're not a part of an active group season
          if (userGroupMemberMap.containsKey(userId)) {
            groupMembersToDelete.addAll(userGroupMemberMap.get(userId));
          }
        }
      }
    }    
    if (!groupMembersToDelete.isEmpty()) {
      delete groupMembersToDelete;
    }
    if (!groupMembersToInsert.isEmpty()) {            
      insert groupMembersToInsert;
    }       
  }

  public static void setContactPublicGroupFlags(Set<Id> contactIds){
    List<Contact> contactsToUpdate = new List<Contact>();
    for (Id conId : contactIds){
      Contact con = new Contact();
      con.Id = conId;
      con.Recalculate_Public_Group__c = false;
      contactsToUpdate.add(con);
    }
    update contactsToUpdate;
  }

  private static String convertDivisionTypeToGroup(String groupName) {
    switch on groupName {
      when 'Color Guard' {
        return 'Directors_Color_Guard';
      }
      when 'Percussion' {
        return 'Directors_Percussion';
      }
      when 'Winds' {
        return 'Directors_Winds';
      }
      when else {
        return null; 
      }
    }
  }
}