@isTest
private class CAND_DuplicateJob_CreateControllerTest {
  @isTest
  static void testLoadSObjectTypeOptions() {
    Test.startTest();
    CAND_DuplicateJob_CreateController.loadSObjectTypeOptions();
    Test.stopTest();
  }

  @isTest
  static void testLoadDuplicateRuleOptions() {
    Test.startTest();
    CAND_DuplicateJob_CreateController.loadDuplicateRuleOptions('Contact');
    Test.stopTest();
  }

  @isTest
  static void testLoadJobMappingOptions() {
    Test.startTest();
    CAND_DuplicateJob_CreateController.loadJobMappingOptions('Contact');
    Test.stopTest();
  }

  @isTest
  static void testCreateDuplicateJob() {
    Test.startTest();
    List<CAND_DuplicateJob_CreateController.SelectOpt> opts = CAND_DuplicateJob_CreateController.loadDuplicateRuleOptions(
      'Contact'
    );
    CAND_DuplicateJob_CreateController.createDuplicateJob(
      'Contact',
      opts[0].value,
      null,
      true
    );
    Test.stopTest();
  }
}