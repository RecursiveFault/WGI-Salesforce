@isTest
private class CAND_DuplicateJob_RunBatchableTest {
  @isTest
  static void testBatchable() {
    CAND_Duplicate_Job_Unit_Test__c test1 = new CAND_Duplicate_Job_Unit_Test__c();
    test1.Test_Name__c = 'Test Name';
    insert test1;

    CAND_Duplicate_Job_Unit_Test__c test2 = new CAND_Duplicate_Job_Unit_Test__c();
    test2.Test_Name__c = 'Test Name';
    insert test2;

    Test.startTest();

    List<DuplicateRule> rules = [
      SELECT Id, DeveloperName
      FROM DuplicateRule
      WHERE sObjectType = 'CAND_Duplicate_Job_Unit_Test__c'
    ];
    CAND_Duplicate_Job__c dj = new CAND_Duplicate_Job__c();
    dj.Duplicate_Rule_Id__c = rules[0].Id;
    dj.Duplicate_Rule_API_Name__c = rules[0].DeveloperName;
    dj.SObject_Type__c = 'CAND_Duplicate_Job_Unit_Test__c';
    insert dj;

    Database.executeBatch(new CAND_DuplicateJob_RunBatchable(dj.Id, true), 50);

    Test.stopTest();
  }
}