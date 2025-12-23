@isTest
private class WGI_Directors_StripeControllerTest {

  @isTest
  static void testGetVFOrigin() {
    Test.startTest();
    String res = WGI_Directors_StripeController.getVFOrigin();
    Test.stopTest();

    System.assert(res != null, 'No VF Page Origin was returned');
  }

  @isTest
  static void testUpdateTokenOnFormSubmission() {
    Form_Submission__c fs = new Form_Submission__c();
    insert fs;

    String tokenJSON = '{"client_ip":"client_ip","id":"stripeid","livemode":false,"type":"","used":false,"card":{"address_zip":"12345","address_zip_check":"1234","brand":"Visa","country":"United States","cvc_check":"123","exp_month":3,"exp_year":2022,"funding":"","id":"cardid","last4":"1234","name":"Credit Card","tokenization_method":""}}';

    Test.startTest();
    Form_Submission__c res = WGI_Directors_StripeController.updateTokenOnFormSubmission(
      fs.Id,
      tokenJSON
    );
    Test.stopTest();

    System.assertEquals(
      'Tokenized',
      res.Processing_Status__c,
      'The payment method was not tokenized'
    );
  }

  @isTest
  static void testUpdateErrorOnFormSubmission() {
    Form_Submission__c fs = new Form_Submission__c();
    insert fs;

    Test.startTest();
    WGI_Directors_StripeController.updateErrorOnFormSubmission(fs.Id, 'Oops! Something went wrong.');
    Test.stopTest();
  }
}