@isTest
private class DirectorRequestServiceTest {
    
  @TestSetup
  static void makeData(){
    WordpressTestHelper.createCustomSettings();
    WordpressTestHelper.turnOffIntegration();

    insert WGI_Test_BuildDataHelper.buildSeason(Date.today().year());
  }

  @isTest
  static void testUpdate() {
    Director_Request__c dr = new Director_Request__c();
    dr.City__c = 'Annville';
    dr.Class__c = 'Independent A';
    dr.Contact__c = null;
    dr.Contact_Type__c = 'Primary Contact';
    dr.Country__c = 'United States';
    dr.Division__c = 'Color Guard';
    dr.Email__c = 'sample.user@example.com';
    dr.First_Name__c = 'Sample';
    dr.Group__c = null;
    dr.Group_City__c = 'Annville';
    dr.Group_Country__c = 'United States';
    dr.Group_Name__c = 'Sample CG Group';
    dr.Group_State__c = 'PA';
    dr.Last_Name__c = 'User';
    dr.Mailing_Street__c = '123 Test Avenue';
    dr.Postal_Code__c = '12345';
    dr.State__c = 'PA';
    dr.Status__c = 'Requested';
    dr.Username__c = 'sample.user@wgiportal.org';
    dr.grpphone__c = '1234567890';
    dr.imc1__c = 'testname1';
    dr.imc1_email__c = 'testname1@wgi.org';
    dr.imc2__c = 'testname2';
    dr.imc2_email__c = 'testname2@wgi.org';
    dr.imc3__c = 'testname3';
    dr.imc3_email__c = 'testname3@wgi.org';
    dr.Band_Director_Name__c = 'Dave Test';
    dr.Band_Director_Email__c = 'dave@test.org';
    dr.UniversityInput__c = 'true';

    insert dr;

    Test.startTest();
    dr.Status__c = 'Approved';
    update dr;
    Test.stopTest();
  }
}