@isTest
private class WGI_Judges_ControllerTest {
  
  @TestSetup
  static void makeData(){
    WGI_Test_BuildDataHelper.buildJudgesData();
  }

  @isTest
  static void testGetShows() {
    User commUser = WGI_Test_BuildDataHelper.getUser('charlie.carrot@example.com');
    System.runAs(commUser) {
      Test.startTest();
      List<WGI_Judges_Models.Show> res = WGI_Judges_Controller.getShows(3);
      Test.stopTest();

      Assert.isNotNull(res, 'The shows related to the judge should have been returned.');
    }
  }

  @isTest
  static void testGetMyPersonnelRecords() {
    User commUser = WGI_Test_BuildDataHelper.getUser('charlie.carrot@example.com');
    Id showId = WGI_Test_BuildDataHelper.getShow('Show 1 Prelims')?.Id;
    System.runAs(commUser) {
      Test.startTest();
      WGI_Judges_Models.Judge res = WGI_Judges_Controller.getMyPersonnelRecord(showId);
      Test.stopTest();

      Assert.isNotNull(res, 'The judge record should have been returned.');
    }
  }

  @isTest
  static void testUpdateShowPersonnelRecord() {
    User commUser = WGI_Test_BuildDataHelper.getUser('charlie.carrot@example.com');
    Id recordId = WGI_Test_BuildDataHelper.getShowPersonnel(commUser.ContactId)?.Id;
    System.runAs(commUser) {
      Test.startTest();
      WGI_Judges_Controller.updateShowPersonnelRecord(recordId, 'Active');
      Test.stopTest();
    }
  }

  @isTest
  static void testGetRequirements() {
    User commUser = WGI_Test_BuildDataHelper.getUser('charlie.carrot@example.com');
    System.runAs(commUser) {
      Test.startTest();
      List<WGI_Judges_Models.Requirement> res = WGI_Judges_Controller.getRequirements();
      Test.stopTest();

      Assert.isFalse(res.isEmpty(), 'Requirements should be returned.');
    }
  }
}