public without sharing class WGI_Directors_Controller {
  private class WGI_Exception extends Exception {}

  @AuraEnabled(cacheable=true)
  public static List<WGI_Directors_Models.WGIGroup> getMyGroups(){
    List<WGI_Directors_Models.WGIGroup> groups = new List<WGI_Directors_Models.WGIGroup>();
    Id contactId = WGI_Portal_Utils.getContactId();

    // Return empty list if user is not authenticated or has no associated contact
    if (contactId == null) {
      return groups;
    }

    for (Group_Season__c gs : [
      SELECT Id, Name, Division_Class__c, Division_Type__c, Group__c, Group__r.Short_Name__c, Season__c
      FROM Group_Season__c
      WHERE (Primary_Contact__c = :contactId OR Secondary_Contact__c = :contactId OR Financial_Contact__c = :contactId)
        AND Season__r.Start_Date__c <= :Date.today()
        AND Season__r.End_Date__c > :Date.today()
      ORDER BY Division_Type__c ASC, Group__r.Short_Name__c ASC
    ]) {
      groups.add(new WGI_Directors_Models.WGIGroup(gs));
    }

    return groups;
  }
  @AuraEnabled
  public static List<WGI_Directors_Models.WGIGroup> getMyGroupsUncache(){
    List<WGI_Directors_Models.WGIGroup> groups = new List<WGI_Directors_Models.WGIGroup>();
    Id contactId = WGI_Portal_Utils.getContactId();

    // Return empty list if user is not authenticated or has no associated contact
    if (contactId == null) {
      return groups;
    }

    for (Group_Season__c gs : [
      SELECT Id, Name, Division_Class__c, Division_Type__c, Group__c, Group__r.Short_Name__c, Season__c
      FROM Group_Season__c
      WHERE (Primary_Contact__c = :contactId OR Secondary_Contact__c = :contactId OR Financial_Contact__c = :contactId)
        AND Season__r.Start_Date__c <= :Date.today()
        AND Season__r.End_Date__c > :Date.today()
      ORDER BY Division_Type__c ASC, Group__r.Short_Name__c ASC
    ]) {
      groups.add(new WGI_Directors_Models.WGIGroup(gs));
    }

    return groups;
  }
  
  @AuraEnabled
  public static List<WGI_Directors_Models.WGIGroup> getMyUnregisteredGroups(){
    Map<String, WGI_Directors_Models.WGIGroup> groups = new Map<String, WGI_Directors_Models.WGIGroup>();
    Id contactId = WGI_Portal_Utils.getContactId();

    // Return empty list if user is not authenticated or has no associated contact
    if (contactId == null) {
      return groups.values();
    }

    // Get groups that are registered for the current season.
    Set<Id> registeredGroupIds = new Set<Id>();
    for (Group_Season__c gs : [
      SELECT Id, Name, Division_Class__c, Division_Type__c, Group__c, Group__r.Short_Name__c, Season__c
      FROM Group_Season__c 
      WHERE (Primary_Contact__c = :contactId OR Secondary_Contact__c = :contactId OR Financial_Contact__c = :contactId)
      AND Season__r.Start_Date__c <= :Date.today() 
      AND Season__r.End_Date__c > :Date.today()
    ]) {
      registeredGroupIds.add(gs.Group__c);
    }
    
    // Get groups that have a pending director's request.
    Set<Id> pendingRegistrationGroupIds = new Set<Id>();
    for (Director_Request__c dr : [
      SELECT Id, Group__c, Group_Name__c, Division__c, Class__c, School_Name__c, School_District__c, School_Phone__c, School_Street__c
      FROM Director_Request__c 
      WHERE Status__c = 'Requested' AND Contact__c = :contactId
      ORDER BY Division__c ASC, Group_Name__c ASC
    ]) {
      pendingRegistrationGroupIds.add(dr.Group__c);
      
      WGI_Directors_Models.WGIGroup grp = new WGI_Directors_Models.WGIGroup(dr);
      String key = String.isNotBlank(dr.Group__c) ? String.valueOf(dr.Group__c) : String.valueOf(dr.Group_Name__c);
      groups.put(key, grp);
    }
    
    // Get unregistered groups - commented out because WGI is not going to have people "opt-in"
    // for (Group_Season__c gs : [
    //   SELECT Id, Name, Division_Class__c, Division_Type__c, Group__c, Group__r.Short_Name__c, Season__c
    //   FROM Group_Season__c 
    //   WHERE (Primary_Contact__c = :contactId OR Secondary_Contact__c = :contactId OR Financial_Contact__c = :contactId)
    //     AND Group__c NOT IN :registeredGroupIds
    //     AND Season__r.End_Date__c < :Date.today()
    //     AND Season__r.End_Date__c <= LAST_N_YEARS:2
    //   ORDER BY Division_Type__c ASC, Group__r.Short_Name__c ASC
    // ]) {
    //   WGI_Directors_Models.WGIGroup grp = new WGI_Directors_Models.WGIGroup(gs);
    //   grp.isPending = pendingRegistrationGroupIds.contains(gs.Group__c);
    //   groups.put(gs.Group__c, grp);
    // }

    return groups.values();
  }
  
  @AuraEnabled(cacheable=true)
  public static List<WGI_Directors_Models.Staff> getGroupSeasonStaff(Id recordId){
    Group_Season__c gs = [
      SELECT Staff_JSON__c
      FROM Group_Season__c 
      WHERE Id = :recordId
      LIMIT 1
    ];

    return String.isNotBlank(gs.Staff_JSON__c) 
      ? (List<WGI_Directors_Models.Staff>) JSON.deserialize(gs.Staff_JSON__c, List<WGI_Directors_Models.Staff>.class)
      : new List<WGI_Directors_Models.Staff>();
  }
  
  @AuraEnabled(cacheable=true)
  public static List<Group_Season_Event__c> getGroupSeasonEvents(Id recordId){
    return [
      SELECT Id, Event__r.Name, Event_Date_Formatted__c, Form_Submission__r.Name, Participant_Type__c, Plus_Pass__c, Registration_Date__c, Event__r.GeneratedURL__c, Event__r.e_Override_Event_Calendar_URL__c, Registration_Status__c
      FROM Group_Season_Event__c 
      WHERE Group_Season__c = :recordId
      ORDER BY Event_Date__c ASC
    ];
  }

  @AuraEnabled(cacheable=true)
  public static String getGroupNameFromGroupSeason(Id recordId) {
    List<Group_Season__c> grp_seasons = [
      SELECT Id, 
        Group__r.Short_Name__c, 
        Division_Class__c
      FROM Group_Season__c 
      WHERE Id = :recordId
    ];

    return !grp_seasons.isEmpty() 
      ? grp_seasons[0].Group__r.Short_Name__c + ':' + grp_seasons[0].Division_Class__c 
      : null;
  }
  
  @AuraEnabled
  public static WGI_Directors_Models.GroupSeasonDetails getGroupSeason(Id recordId){
    List<Group_Season__c> grp_seasons = [
      SELECT Id, 
        Group__c,
        Season__c,
        Group__r.Short_Name__c, 
        Group__r.Band_Director_Name__c,
        Group__r.Band_Director_Email__c,
        Group__r.Facebook_URL__c, 
        Group__r.Instagram_URL__c,
        Group__r.Twitter_URL__c,
        Group__r.Tiktok_Profile__c,
        Group__r.Website, 
        Group__r.Snapchat_Username__c,
        Additional_Audition_Information__c,
        Audition_Contact__c,
        Audition_Cost__c,
        Audition_Date__c,
        Audition_Location__c,
        Division_Class__c,
        Division_Type__c,
        Event_Cell_Phone_1__c,
        Event_Cell_Phone_2__c,
        Primary_Contact__c,
        Primary_Contact__r.Id,
        Primary_Contact__r.FirstName,
        Primary_Contact__r.LastName,
        Primary_Contact__r.Email,
        Secondary_Contact__c,
        Secondary_Contact__r.Id,
        Secondary_Contact__r.FirstName,
        Secondary_Contact__r.LastName,
        Secondary_Contact__r.Email,
        Financial_Contact__c,
        Financial_Contact__r.Id,
        Financial_Contact__r.FirstName,
        Financial_Contact__r.LastName,
        Financial_Contact__r.Email,
        Independent_Management_Contact_1_Name__c,
        Independent_Management_Contact_1_Email__c,
        Independent_Management_Contact_2_Name__c,
        Independent_Management_Contact_2_Email__c,
        Independent_Management_Contact_3_Name__c,
        Independent_Management_Contact_3_Email__c,
        Sponsors__c,
        gs_show_release_desc__c
      FROM Group_Season__c 
      WHERE Id = :recordId
    ];

    Group_Season__c gs = !grp_seasons.isEmpty() ? grp_seasons[0] : null;

    if (gs != null) {
      List<Account> circuits = [SELECT Id, Name, Circuit_Type__c FROM Account WHERE Circuit_Type__c != null AND Supported_Divisions__c INCLUDES (:gs.Division_Type__c) ORDER BY Name ASC];

      List<Account_Relationship__c> my_circuits = [
        SELECT Id, Account__c, Related_Account__c, Related_Account__r.Name, Related_Account__r.Circuit_Type__c, Circuit_Number__c 
        FROM Account_Relationship__c 
        WHERE Status__c = 'Current' AND Account__c = :gs.Group__c AND Season__c = :gs.Season__c
      ];

      return new WGI_Directors_Models.GroupSeasonDetails(gs, circuits, my_circuits);
    }
    return null;
  }

  @AuraEnabled
  public static List<WGI_Directors_Models.Requirement> getRequirements(Id recordId){
    List<WGI_Directors_Models.Requirement> results = new List<WGI_Directors_Models.Requirement>();

    for (Requirement__c req : [
      SELECT Id,
        Group_Season__c,
        Group_Season__r.Group__r.Short_Name__c,
        Group_Season__r.Division_Class__c,
        Group_Season__r.Division_Type__c,
        Content_Document_Id__c,
        Unique_Id__c,
        Status__c,
        Submitted_Date__c,
        Form_Completed_By__c,
        Reason_Returned__c,
        Requirement_Source__r.Name,
        Requirement_Source__r.Description__c,
        Requirement_Source__r.Action__c,
        Requirement_Source__r.DocuSign_Powerform_URL__c,
        Requirement_Source__r.Flow_API_Name__c,
        Requirement_Source__r.Required__c,
        Requirement_Source__r.Allow_Multiple_Submissions__c,
        Requirement_Source__r.Performer_Release_18_EN__c,
        Requirement_Source__r.Performer_Release_18_ES__c,
        Requirement_Source__r.Performer_Release_Minor_EN__c,
        Requirement_Source__r.Performer_Release_Minor_ES__c

      FROM Requirement__c
      WHERE Group_Season__c = :recordId
      AND Requirement_Source__r.Is_Active__c = true
      ORDER BY Requirement_Source__r.Order__c ASC
    ]) {
      results.add(new WGI_Directors_Models.Requirement(req));
    }

    return results;
  }

  @AuraEnabled
  public static void updateRequirement(Id recordId, String status, Id contentDocumentId){
    String reqType = recordId.getSObjectType().getDescribe().getName();
    if (reqType == 'Judge_Requirement__c') {
      Judge_Requirement__c req = new Judge_Requirement__c();
      req.Id = recordId;
      req.Status__c = status;
      req.Submitted_Date__c = Date.today();
      if (String.isNotBlank(contentDocumentId)) {
        req.Content_Document_Id__c = contentDocumentId;
      }
      update req;
    } else {
      Requirement__c req = new Requirement__c();
      req.Id = recordId;
      req.Status__c = status;
      req.Submitted_Date__c = Date.today();
      if (String.isNotBlank(contentDocumentId)) {
        req.Content_Document_Id__c = contentDocumentId;
      }
      update req;
    }
  }

  @AuraEnabled
  public static void createAccessRequestToRegisterGroup(Id groupSeasonId){
    List<WGI_Directors_Models.WGIGroup> groups = new List<WGI_Directors_Models.WGIGroup>();
    Id contactId = WGI_Portal_Utils.getContactId();

    List<Group_Season__c> grpSeasons = [
      SELECT Id, 
        Division_Class__c, 
        Division_Type__c, 
        Group__c, 
        Group__r.Short_Name__c, 
        Group__r.BillingCity, 
        Group__r.BillingState, 
        Group__r.BillingCountry, 
        Group__r.School_Name__c,
        Group__r.School_Street__c,
        Group__r.School_District_Name__c,
        Group__r.School_Phone__c,
        Primary_Contact__c, 
        Secondary_Contact__c, 
        Financial_Contact__c
      FROM Group_Season__c 
      WHERE Id = :groupSeasonId
    ];

    if (!grpSeasons.isEmpty()) {
      Group_Season__c gs = grpSeasons[0];

      Director_Request__c dr = new Director_Request__c();
      dr.Status__c = 'Requested';
      dr.Request_Origin__c = 'Director Portal';
      
      // Contact Info
      dr.Contact__c = contactId;
      dr.Contact_Type__c = gs.Primary_Contact__c == contactId 
        ? 'Primary Contact' 
        : gs.Financial_Contact__c == contactId 
          ? 'Financial Contact' 
          : 'Secondary Contact';
      
      // Group Info
      dr.Group__c = gs.Group__c;
      dr.Division__c = gs.Division_Type__c;
      dr.Class__c = gs.Division_Class__c;
      dr.School_Name__c = gs.Group__r.School_Name__c;
      dr.School_District__c = gs.Group__r.School_District_Name__c;
      dr.School_Phone__c = gs.Group__r.School_Phone__c;
      dr.School_Street__c = gs.Group__r.School_Street__c;
      dr.Group_Name__c = gs.Group__r.Short_Name__c;
      dr.Group_City__c = gs.Group__r.BillingCity;
      dr.Group_State__c = gs.Group__r.BillingState;
      dr.Group_Country__c = gs.Group__r.BillingCountry;
      insert dr;
    }
  }

  @AuraEnabled
  public static List<Staff_Members__c> getLmsStaffForReview(Id recordId) {
    return [
      SELECT Id, Name, Email__c, Role__c, Learning_Status__c, Most_Recent_Completion__c,
             Origin_from__c, Status__c, Group_Approval__c
      FROM Staff_Members__c
      WHERE Group_Season__c = :recordId
        AND Status__c = 'sync'
        AND Group_Approval__c = 'LMS Unapproved'
        AND Origin_from__c = 'Intellum Self-Identified'
        AND Removed__c = false
      ORDER BY Name ASC
    ];
  }

  @AuraEnabled
  public static List<Staff_Members__c> getStaffRoster(Id recordId) {
    return [
      SELECT Id, Name, Email__c, Learning_Status__c
      FROM Staff_Members__c
      WHERE Group_Season__c = :recordId
        AND Removed__c = false
        AND (Origin_from__c != 'Intellum Self-Identified'
             OR Group_Approval__c IN ('LMS Approved', 'Confirmed'))
      ORDER BY Name ASC
    ];
  }

  @AuraEnabled(cacheable=true)
  public static Boolean getAllowAddStaff() {
    Staff_Portal_Settings__c s = Staff_Portal_Settings__c.getInstance();
    return s == null || s.Allow_Add_Staff__c;
  }

  @AuraEnabled
  public static void addStaffMember(Id recordId, String name, String email) {
    try {
      insert new Staff_Members__c(
        Name = name,
        Email__c = email,
        Group_Season__c = recordId,
        Origin_from__c = 'User Entry',
        Group_Approval__c = 'User-Submission',
        Status__c = 'Confirmed',
        Removed__c = false
      );
    } catch (Exception e) {
      throw new AuraHandledException(e.getTypeName() + ': ' + e.getMessage());
    }
  }

  @AuraEnabled
  public static void restoreStaffMember(Id staffId) {
    update new Staff_Members__c(Id = staffId, Removed__c = false, Group_Approval__c = 'User-Submission');
  }

  @AuraEnabled
  public static List<Staff_Members__c> getRemovedStaff(Id recordId) {
    return [
      SELECT Id, Name, Email__c
      FROM Staff_Members__c
      WHERE Group_Season__c = :recordId
        AND Removed__c = true
      ORDER BY Name ASC
    ];
  }

  @AuraEnabled
  public static List<Staff_Members__c> getGroupSeasonStaffList(Id recordId) {
    return [
      SELECT Id, Name, Email__c, Role__c
      FROM Staff_Members__c
      WHERE Group_Season__c = :recordId
        AND Removed__c = false
        AND (Origin_from__c != 'Intellum Self-Identified' OR Group_Approval__c != 'LMS Unapproved')
      ORDER BY Name ASC
    ];
  }

  @AuraEnabled
  public static void approveStaffMember(Id staffId) {
    update new Staff_Members__c(Id = staffId, Group_Approval__c = 'Confirmed');
  }

  @AuraEnabled
  public static void removeStaffMember(Id staffId) {
    update new Staff_Members__c(Id = staffId, Removed__c = true, Group_Approval__c = 'Confirmed');
  }

  @AuraEnabled
  public static void mergeStaffMembers(Id sourceId, Id targetId) {
    Staff_Members__c src = [SELECT Id, Email__c FROM Staff_Members__c WHERE Id = :sourceId LIMIT 1];
    update new List<Staff_Members__c>{
      new Staff_Members__c(Id = targetId, Email__c = src.Email__c, Group_Approval__c = 'Confirmed'),
      new Staff_Members__c(Id = sourceId, Removed__c = true, Group_Approval__c = 'Merged')
    };
  }

  @AuraEnabled
  public static void updateStaff(Id recordId, String staffJSON){
    Group_Season__c gs = new Group_Season__c();
    gs.Id = recordId;
    gs.Staff_JSON__c = staffJSON;
    update gs;
  }

  @AuraEnabled
  public static void updateGroupSeason(String groupSeasonJSON, Boolean circuitsChanged){
    WGI_Directors_Models.GroupSeasonDetails gsd = 
      (WGI_Directors_Models.GroupSeasonDetails) JSON.deserialize(groupSeasonJSON, WGI_Directors_Models.GroupSeasonDetails.class);

    // Commenting out because removing the ability to edit PC/FC/SC from Group Season page
    // // Define Contact Variables
    // Contact pc;
    // Contact sc;
    // Contact fc;
    
    // Map<String, Contact> contactMap = new Map<String, Contact>();

    // // Handle Contacts
    // if (String.isNotBlank(gsd.primary_contact?.last_name)) {
    //   pc = handleContact(gsd.primary_contact);
    //   String key = buildContactKey(pc);
      
    //   if (contactMap.containsKey(key)) {
    //     pc = contactMap.get(key);
    //   } else {
    //     contactMap.put(key, pc);
    //   }
    // }
    // if (String.isNotBlank(gsd.secondary_contact?.last_name)) {
    //   sc = handleContact(gsd.secondary_contact);
    //   String key = buildContactKey(sc);

    //   if (contactMap.containsKey(key)) {
    //     sc = contactMap.get(key);
    //   } else {
    //     contactMap.put(key, sc);
    //   }
    // }
    // if (String.isNotBlank(gsd.financial_contact?.last_name)) {
    //   fc = handleContact(gsd.financial_contact);
    //   String key = buildContactKey(fc);

    //   if (contactMap.containsKey(key)) {
    //     fc = contactMap.get(key);
    //   } else {
    //     contactMap.put(key, fc);
    //   }
    // }

    // if (!contactMap.isEmpty()) {
    //   upsert contactMap.values();
    // }

    // Handle Group
    Account grp = new Account();
    grp.Id = gsd.group_id;
    grp.Facebook_URL__c = gsd.group_facebook_url;
    grp.Instagram_URL__c = gsd.group_instagram_url;
    grp.Twitter_URL__c = gsd.group_twitter_url;
    grp.Tiktok_Profile__c = gsd.group_tiktok_profile;
    grp.Website = gsd.group_website;
    grp.Snapchat_Username__c = gsd.group_snapchat;
    grp.Band_Director_Name__c = gsd.group_band_director_name;
    grp.Band_Director_Email__c = gsd.group_band_director_email;
    update grp;

    // Handle Group Season
    Group_Season__c gs = new Group_Season__c();
    gs.Id = gsd.group_season_id;
    gs.Additional_Audition_Information__c = gsd.audition_info;
    gs.Audition_Contact__c = gsd.audition_contact;
    gs.Audition_Cost__c = gsd.audition_cost;
    gs.Audition_Date__c = gsd.audition_date;
    gs.Audition_Location__c = gsd.audition_location;
    gs.Event_Cell_Phone_1__c = gsd.event_cell_1;
    gs.Event_Cell_Phone_2__c = gsd.event_cell_2;
    gs.Sponsors__c = gsd.sponsors;
    // Commenting out because these are becoming read only from the group season page.
    // gs.Primary_Contact__c = pc != null ? pc.Id : null;
    // gs.Secondary_Contact__c = sc != null ? sc.Id : null;
    // gs.Financial_Contact__c = fc != null ? fc.Id : null;
    gs.Independent_Management_Contact_1_Name__c = gsd.independent_contact_1_name;
    gs.Independent_Management_Contact_1_Email__c = gsd.independent_contact_1_email;
    gs.Independent_Management_Contact_2_Name__c = gsd.independent_contact_2_name;
    gs.Independent_Management_Contact_2_Email__c = gsd.independent_contact_2_email;
    gs.Independent_Management_Contact_3_Name__c = gsd.independent_contact_3_name;
    gs.Independent_Management_Contact_3_Email__c = gsd.independent_contact_3_email;
    gs.gs_show_release_desc__c = gsd.show_release_desc;
    update gs;

    // Handle Circuits
    if (circuitsChanged  == true) {
      Map<String, Account_Relationship__c> my_circuits = new Map<String, Account_Relationship__c>();
      
      if (String.isNotBlank(gsd.circuit_1.circuit_id)) {
        Account_Relationship__c ar = new Account_Relationship__c();
        ar.Account__c = gsd.group_id;
        ar.Related_Account__c = gsd.circuit_1.circuit_id;
        ar.Circuit_Number__c = '1';
        ar.Season__c = gsd.season_id;
        ar.Start_Date__c = Date.today();
        ar.Status__c = 'Current';
        my_circuits.put(gsd.circuit_1.circuit_id, ar);
      }
      if (String.isNotBlank(gsd.circuit_2.circuit_id)) {
        Account_Relationship__c ar = new Account_Relationship__c();
        ar.Account__c = gsd.group_id;
        ar.Related_Account__c = gsd.circuit_2.circuit_id;
        ar.Circuit_Number__c = '2';
        ar.Season__c = gsd.season_id;
        ar.Start_Date__c = Date.today();
        ar.Status__c = 'Current';
        my_circuits.put(gsd.circuit_2.circuit_id, ar);
      }
      if (String.isNotBlank(gsd.circuit_3.circuit_id)) {
        Account_Relationship__c ar = new Account_Relationship__c();
        ar.Account__c = gsd.group_id;
        ar.Related_Account__c = gsd.circuit_3.circuit_id;
        ar.Circuit_Number__c = '3';
        ar.Season__c = gsd.season_id;
        ar.Start_Date__c = Date.today();
        ar.Status__c = 'Current';
        my_circuits.put(gsd.circuit_3.circuit_id, ar);
      }
      
      for (Account_Relationship__c ar : [
        SELECT Id, Account__c, Related_Account__c, Related_Account__r.Name, Related_Account__r.Circuit_Type__c, Circuit_Number__c, Start_Date__c
        FROM Account_Relationship__c 
        WHERE Status__c = 'Current' AND Account__c = :gsd.group_id AND Season__c = :gsd.season_id
      ]) {
        if (my_circuits.containsKey(ar.Related_Account__c)) {
          Account_Relationship__c temp = my_circuits.get(ar.Related_Account__c);
          temp.Id = ar.Id;
          temp.Start_Date__c = ar.Start_Date__c;
          my_circuits.put(ar.Related_Account__c, temp);
        } else {
          ar.Status__c = 'Former';
          ar.End_Date__c = Date.today();
          my_circuits.put(ar.Related_Account__c, ar);
        }
      }

      if (!my_circuits.isEmpty()) {
        upsert my_circuits.values();
      }
    }
  }

  // Commenting out because we're removing the ability to do this from the GS detail page
  // private static String buildContactKey(Contact con) {
  //   return con.Id != null ? String.valueOf(con.Id) : con.FirstName + con.LastName + con.Email;
  // }
  
  // private static Contact handleContact(WGI_Directors_Models.ContactDetails cd) {
  //   Contact con = new Contact();
  //   con.Id = String.isNotBlank(cd.contact_id) && !cd.different_person ? cd.contact_id : null;
  //   con.FirstName = cd.first_name;
  //   con.LastName = cd.last_name;
  //   con.Email = cd.email;
  //   con.npe01__HomeEmail__c = cd.email;

  //   if (con.Id == null) {
  //     Id contactId = WGI_Portal_Utils.findExistingContact(con);
  //     con.Id = contactId;
  //   }

  //   return con;
  // }
}