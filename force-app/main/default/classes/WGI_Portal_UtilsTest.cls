@isTest
private class WGI_Portal_UtilsTest {
  
  @TestSetup
  static void makeData(){
    WGI_Test_BuildDataHelper.buildDirectorsData(); 
  }

  @isTest
  static void testGetContactId() {
    User commUser = WGI_Test_BuildDataHelper.getUser('abby.apple@example.com');
    System.runAs(commUser) {
      Test.startTest();
      Id contactId = WGI_Portal_Utils.getContactId();
      Test.stopTest();
      
      Assert.isNotNull(contactId);
    }
  }
  
  @isTest
  static void testFindUsername() {
    Test.startTest();
    WGI_Portal_Utils.findUsername('abby.apple@example.com');
    Test.stopTest();
  }

  @isTest
  static void testFindExistingContact() {
    Contact con = WGI_Test_BuildDataHelper.getContact('Abby Apple');
    Test.startTest();
    Id contactId = WGI_Portal_Utils.findExistingContact(con);
    Test.stopTest();
  }
  
  @isTest
  static void testFindExistingAccount() {
    Account grp = WGI_Test_BuildDataHelper.getGroup('Percussion Ensemble');
    Test.startTest();
    Id grpId = WGI_Portal_Utils.findExistingAccount(grp);
    Test.stopTest();
  }

  @isTest
  static void testFormData() {
    Test.startTest();
    WGI_Directors_Models.FormData fd = new WGI_Directors_Models.FormData();
    fd.campaignId = null;
    fd.stripePublicKey = 'PublicKey';
    fd.campaign = null;
    fd.selectOptions = new Map<String, List<Schema.PicklistEntry>>();
    Test.stopTest();
  }

  @isTest
  static void testEventRegistrationSubmission() {
    Test.startTest();
    WGI_Directors_Models.EventRegistrationSubmission model = new WGI_Directors_Models.EventRegistrationSubmission();
    model.campaignId = null;
    model.fs = null;
    model.stripeToken = null;
    model.stripeAccountNumber = null;
    model.stripeRoutingNumber = null;
    model.accountType = null;
    model.nameOnAccount = null;
    model.stripeSourceId = null;
    model.submissionTimestamp = null;
    model.internal = null;
    model.capture = null;
    Test.stopTest();
  }
  
  @isTest
  static void testFormResponse() {
    Test.startTest();
    WGI_Directors_Models.FormResponse model = new WGI_Directors_Models.FormResponse();
    model.success = null;
    model.error = null;
    model.formSubmissionId = null;
    model.paypalPlanId = null;
    Test.stopTest();
  }
  
  @isTest
  static void testPaymentResponse() {
    Test.startTest();
    WGI_Directors_Models.PaymentResponse model = new WGI_Directors_Models.PaymentResponse();
    model.success = null;
    model.error = null;
    model.type = null;
    model.transactionId = null;
    model.subscriptionId = null;
    model.subscriptionScheduleId = null;
    model.customerId = null;
    model.paymentMethodId = null;
    model.paymentMethodType = null;
    model.last4 = null;
    model.brand = null;
    model.routingNumber = null;
    model.status = null;
    model.createTime = null;
    model.convertedAmount = null;
    Test.stopTest();
  }

  @isTest
  static void testWGIGroup() {
    Director_Request__c dr = new Director_Request__c();
    dr.Id = null;
    dr.Group__c = null;
    dr.Group_Name__c = 'Test Group';
    dr.Division__c = 'Color Guard';
    dr.Class__c = 'Independent A';

    WGI_Directors_Models.WGIGroup model = new WGI_Directors_Models.WGIGroup(dr);
    Test.startTest();
  }
}