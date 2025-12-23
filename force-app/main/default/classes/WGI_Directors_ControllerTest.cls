@isTest
private class WGI_Directors_ControllerTest {
  
  @TestSetup
  static void makeData(){
    WGI_Test_BuildDataHelper.buildDirectorsData();   
  }

  @isTest
  static void testGetMyGroups() {
    User communityUser = WGI_Test_BuildDataHelper.getUser('abby.apple@example.com');
    
    System.runAs(communityUser) {
      Test.startTest();
      List<WGI_Directors_Models.WGIGroup> result = WGI_Directors_Controller.getMyGroups();
      Test.stopTest();

      Assert.areEqual(2, result.size());
    }
  }
    @isTest
  static void testGetMyGroupsUncache() {
    User communityUser = WGI_Test_BuildDataHelper.getUser('abby.apple@example.com');
    
    System.runAs(communityUser) {
      Test.startTest();
      List<WGI_Directors_Models.WGIGroup> result = WGI_Directors_Controller.getMyGroups();
      Test.stopTest();

      Assert.areEqual(2, result.size());
    }
  }
  
  @isTest
  static void testGetMyUnregisteredGroups() {
    User communityUser = WGI_Test_BuildDataHelper.getUser('abby.apple@example.com');
    
    System.runAs(communityUser) {
      Test.startTest();
      List<WGI_Directors_Models.WGIGroup> result = WGI_Directors_Controller.getMyUnregisteredGroups();
      Test.stopTest();

      Assert.areEqual(0, result.size());
    }
  }
  
  @isTest
  static void testGetGroupSeasonStaff() {
    User communityUser = WGI_Test_BuildDataHelper.getUser('abby.apple@example.com');
    Id recordId = WGI_Test_BuildDataHelper.getGroupSeason('Percussion Ensemble')?.Id;
    
    System.runAs(communityUser) {
      Test.startTest();
      List<WGI_Directors_Models.Staff> result = WGI_Directors_Controller.getGroupSeasonStaff(recordId);
      Test.stopTest();

      Assert.areEqual(1, result.size());
    }
  }
  
  @isTest
  static void testGetGroupSeasonEvents() {
    User communityUser = WGI_Test_BuildDataHelper.getUser('abby.apple@example.com');
    Id recordId = WGI_Test_BuildDataHelper.getGroupSeason('Percussion Ensemble')?.Id;
    
    System.runAs(communityUser) {
      Test.startTest();
      List<Group_Season_Event__c> result = WGI_Directors_Controller.getGroupSeasonEvents(recordId);
      Test.stopTest();

      Assert.areEqual(0, result.size());
    }
  }
  
  @isTest
  static void testGetGroupNameFromGroupSeason() {
    User communityUser = WGI_Test_BuildDataHelper.getUser('abby.apple@example.com');
    Id recordId = WGI_Test_BuildDataHelper.getGroupSeason('Percussion Ensemble')?.Id;
    
    System.runAs(communityUser) {
      Test.startTest();
      String result = WGI_Directors_Controller.getGroupNameFromGroupSeason(recordId);
      Test.stopTest();

      Assert.areEqual('Percussion Ensemble:Scholastic Marching A', result);
    }
  }
  
  @isTest
  static void testGetGroupSeason() {
    User communityUser = WGI_Test_BuildDataHelper.getUser('abby.apple@example.com');
    Id recordId = WGI_Test_BuildDataHelper.getGroupSeason('Percussion Ensemble')?.Id;
    
    System.runAs(communityUser) {  
      Test.startTest();
      WGI_Directors_Models.GroupSeasonDetails result = WGI_Directors_Controller.getGroupSeason(recordId);
      Test.stopTest();

      Assert.areNotEqual(null, result);
    }
  }
  
  @isTest
  static void testGetRequirements() {
    User communityUser = WGI_Test_BuildDataHelper.getUser('abby.apple@example.com');
    Id recordId = WGI_Test_BuildDataHelper.getGroupSeason('Percussion Ensemble')?.Id;
    
    System.runAs(communityUser) {
      List<WGI_Directors_Models.Requirement> result = WGI_Directors_Controller.getRequirements(recordId);
    }
  }
  
  @isTest
  static void testUpdateRequirement() {
    User communityUser = WGI_Test_BuildDataHelper.getUser('abby.apple@example.com');
    Id groupSeasonId = WGI_Test_BuildDataHelper.getGroupSeason('Percussion Ensemble')?.Id;
    Season_Requirement__c sr = [SELECT Id FROM Season_Requirement__c LIMIT 1];

    Requirement__c req = new Requirement__c();
    req.Group_Season__c = groupSeasonId;
    req.Requirement_Source__c = sr.Id;
    req.Name = 'Requirement';
    insert req;

    String recordId = req.Id;
    String status = 'Submitted';
    
    System.runAs(communityUser) {
      WGI_Directors_Controller.updateRequirement(recordId, status, null);
    }
  }
  
  @isTest
  static void testCreateAccessRequestToRegisterGroup() {
    User communityUser = WGI_Test_BuildDataHelper.getUser('abby.apple@example.com');
    Id recordId = WGI_Test_BuildDataHelper.getGroupSeason('Percussion Ensemble')?.Id;
    
    System.runAs(communityUser) {
      WGI_Directors_Controller.createAccessRequestToRegisterGroup(recordId);
    }
  }
  
  @isTest
  static void testUpdateStaff() {
    User communityUser = WGI_Test_BuildDataHelper.getUser('abby.apple@example.com');
    Id recordId = WGI_Test_BuildDataHelper.getGroupSeason('Percussion Ensemble')?.Id;
    String staffJSON = '[{"name":"Staff","email":"email@example.com"}]';
    
    System.runAs(communityUser) {
      WGI_Directors_Controller.updateStaff(recordId, staffJSON);
    }
  }
  
  @isTest
  static void testUpdateGroupSeason() {
    User communityUser = WGI_Test_BuildDataHelper.getUser('abby.apple@example.com');
    List<Account> circuits = [SELECT Id FROM Account WHERE Circuit_Type__c = 'Circuit'];
    Group_Season__c groupSeason = WGI_Test_BuildDataHelper.getGroupSeason('Percussion Ensemble');
    String groupSeasonJSON = '{"undefined":{"undefined":"Scholastic Open"},"sponsors":"","group_facebook_url":"","group_twitter_url":"","group_tiktok_profile":"","group_website":"","group_instagram_url":"","group_snapchat":"","primary_contact":{"different_person":false,"first_name":"Rachel","last_name":"Siepelinga","email":"rachel.siepelinga@gmail.com","contact_id":"0030r00000nkNiMAAU"},"secondary_contact":{"different_person":false,"first_name":"Rachel","last_name":"Siepelinga","email":"rachel.siepelinga@gmail.com","contact_id":"0030r00000nkNiMAAU"},"financial_contact":{"different_person":false,"first_name":"","last_name":"","email":"","contact_id":""},"group_band_director_name":"","group_band_director_email":"","event_cell_1":"","event_cell_2":"","group_id":"' + groupSeason.Group__c + '","group_season_id":"' + groupSeason.Id + '","season_id":"' + groupSeason.Season__c + '","circuit_1":{"circuit_id": "' + circuits[0].Id + '"},"circuit_2":{"circuit_id": "' + circuits[1].Id + '"},"circuit_3":{"circuit_id": "' + circuits[2].Id + '"}}';
    Boolean circuitsChanged = true;
    
    System.runAs(communityUser) {
      WGI_Directors_Controller.updateGroupSeason(groupSeasonJSON, circuitsChanged);
    }
  }
}