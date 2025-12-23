@isTest
private class WGI_Directors_SelfRegistrationCtrlTest {
  
  @TestSetup
  static void makeData(){
    WGI_Test_BuildDataHelper.buildDirectorsData();
  }

  @isTest
  static void testLoadGroups() {
    Test.startTest();
    List<WGI_Directors_SelfRegistrationCtrl.ValueSet> res = WGI_Directors_SelfRegistrationCtrl.loadGroups('Color Guard', 'Independent A');
    Test.stopTest();

    Assert.isTrue(res.size() > 0, 'At least one item should be returned in the list.');
  }

  @isTest
  static void testCreateAccessRequestRecord() {
    String regForm = '{"first_name":"Test","last_name":"Contact","email":"test.contact@example.com","phone":"9876543210","con_street1":"123 Test Avenue","con_street2":"","con_city":"Annville","con_state_province":"PA","con_postal_code":"12345","con_country":"United States","contact_type":"Primary Contact","division_type":"Color Guard","division_class":"Independent A","grp_name":"CDI","grp_city":"Annville","grp_country":"United States","grp_state_province":"PA" }';

    Test.startTest();
    WGI_Directors_SelfRegistrationCtrl.createAccessRequestRecord(regForm, 'Self Registration');
    Test.stopTest();
  }
}