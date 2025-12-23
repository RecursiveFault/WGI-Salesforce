@isTest
private class WGI_Directors_RegistrationCtrlTest {
  
  @TestSetup
  static void makeData(){
    WGI_Test_BuildDataHelper.buildDirectorsData();
    Contact con = WGI_Test_BuildDataHelper.getContact('Brian Banana');
    Account grp = WGI_Test_BuildDataHelper.getGroup('Color Guard Group');
    Group_Season__c gs = WGI_Test_BuildDataHelper.getGroupSeason('Color Guard Group');
    Event__c evt = WGI_Test_BuildDataHelper.getEvent('Event Name 1');

    Event_Registration_Stripe_Settings__c stripe_prod = new Event_Registration_Stripe_Settings__c();
    stripe_prod.Name = 'Production';
    stripe_prod.API_Key__c = 'Stripe_API_Key';
    stripe_prod.Product_Id__c = 'Stripe_Prod_Key';
    stripe_prod.Secret_Key__c = 'Stripe_Secret_Key';
    Event_Registration_Stripe_Settings__c stripe_test = new Event_Registration_Stripe_Settings__c();
    stripe_test.Name = 'Sandbox';
    stripe_test.API_Key__c = 'Stripe_API_Key';
    stripe_test.Product_Id__c = 'Stripe_Prod_Key';
    stripe_test.Secret_Key__c = 'Stripe_Secret_Key';
    insert new List<Event_Registration_Stripe_Settings__c>{stripe_prod, stripe_test};
    
    Event_Registration_Settings__c settings = new Event_Registration_Settings__c();
    settings.Close_Registration_for_Color_Guard__c = Date.today().addMonths(6);
    settings.Close_Registration_for_Perc_Winds__c = Date.today().addMonths(6);
    settings.Invoice_Template_Id__c = 'InvoiceId';
    settings.One_Time_Registration_Fee__c = 100;

    // Tier 1
    settings.Tier_1_Color_Guard_World__c = Date.today().addMonths(-1);
    settings.Tier_1_Color_Guard_Open__c  = Date.today().addMonths(-1);
    settings.Tier_1_Color_Guard_A__c     = Date.today().addMonths(-1);
    settings.Tier_1_Perc_World__c        = Date.today().addMonths(-1);
    settings.Tier_1_Perc_Open__c         = Date.today().addMonths(-1);
    settings.Tier_1_Perc_A__c            = Date.today().addMonths(-1);

    // Tier 2
    settings.Tier_2_Color_Guard_World__c = Date.today().addMonths(1);
    settings.Tier_2_Color_Guard_Open__c  = Date.today().addMonths(1);
    settings.Tier_2_Color_Guard_A__c     = Date.today().addMonths(1);
    settings.Tier_2_Perc_World__c        = Date.today().addMonths(1);
    settings.Tier_2_Perc_Open__c         = Date.today().addMonths(1);
    settings.Tier_2_Perc_A__c            = Date.today().addMonths(1);

    // Tier 3
    settings.Tier_3_Color_Guard_All__c   = Date.today().addMonths(3);

    settings.Rate_Change_Date__c = Date.today().addDays(14);
    settings.Receipt_Invoice_Email_Display_From__c = 'noreply@wgi.org';
    settings.Receipt_Invoice_From_Email_Address__c = 'noreply@wgi.org';
    settings.Receipt_Template_Id__c = 'ReceiptId';
    settings.Registration_Closed__c = false;
    insert settings;
  }

  @isTest
  static void testGetContactFromUser() {
    User commUser = WGI_Test_BuildDataHelper.getUser('brian.banana@example.com');
    System.runAs(commUser) {
      Test.startTest();
      User res = WGI_Directors_RegistrationCtrl.getContactFromUser();
      Test.stopTest();

      Assert.isNotNull(res, 'The user should have been returned.');
    }
  }

  @isTest
  static void testGetMyGroups() {
    User commUser = WGI_Test_BuildDataHelper.getUser('brian.banana@example.com');
    System.runAs(commUser) {
      Test.startTest();
      List<WGI_Directors_Models.WGIGroup> res = WGI_Directors_RegistrationCtrl.getMyGroups();
      Test.stopTest();

      Assert.isNotNull(res, 'The groups connected to the user should have been returned.');
    }
  }

  @isTest
  static void testGetIsRegistrationClosed() {    
    User commUser = WGI_Test_BuildDataHelper.getUser('brian.banana@example.com');
    System.runAs(commUser) {
      Test.startTest();
      Boolean res = WGI_Directors_RegistrationCtrl.isRegistrationClosed();
      Test.stopTest();

      Assert.isFalse(res, 'Registration should be open.');
    }
  }
  
  @isTest
  static void testGetRegistrationInfo() {
    User commUser = WGI_Test_BuildDataHelper.getUser('brian.banana@example.com');
    Group_Season__c gs = WGI_Test_BuildDataHelper.getGroupSeason('Color Guard Group');
    System.runAs(commUser) {
      Test.startTest();
      WGI_Directors_Models.EventRegistration res = WGI_Directors_RegistrationCtrl.getEventRegistrationInfo(gs.Id);
      Test.stopTest();
  
      Assert.isNotNull(res, 'The event registration details should have been returned.');
    }
  }

  @isTest
  static void testCreateFormSubmission() {
    Contact con = WGI_Test_BuildDataHelper.getContact('Brian Banana');
    Account grp = WGI_Test_BuildDataHelper.getGroup('Color Guard Group');
    Group_Season__c gs = WGI_Test_BuildDataHelper.getGroupSeason('Color Guard Group');
    Event__c evt = WGI_Test_BuildDataHelper.getEvent('Event Name 1');

    String submissionJSON = '{"zip_postal_code":"12345","total_price":625.0,"test_mode":true,"state_province":"PA","season_id":null,"plus_pass_price":100.0,"phone_number":"9876543210","payment_method":"Credit Card","one_time_fee":125.0,"last_name":"Contact","group_season_id":"' + gs.Id + '","group_id":"' + grp.Id + '","first_name":"Sample","events":[{"include_pluspass":true,"event_required":false,"event_price":300,"event_pluspass":100,"event_name":"Event Name 1","event_location":"Annville","event_id":"' + evt.Id + '","event_disabled":false,"event_date_formatted":"Mar 4","event_date":"2023-03-04","event_css":"event-card color-guard","event_capacity":true}],"event_price":300.0,"email":"sample.email@example.com","donation_amount":100.0,"country":"United States","contact_id":"' + con.Id + '","city":"Annville","address":"123 Test Avenue"}';

    Test.startTest();
    Id res = WGI_Directors_RegistrationCtrl.createFormSubmission(submissionJSON, null);
    Test.stopTest();

    Assert.isNotNull(res, 'Form submission record should have been created and id returned.');
  }

  @isTest
  static void testHandleCharge() {
    Contact con = WGI_Test_BuildDataHelper.getContact('Brian Banana');
    Account grp = WGI_Test_BuildDataHelper.getGroup('Color Guard Group');
    Group_Season__c gs = WGI_Test_BuildDataHelper.getGroupSeason('Color Guard Group');
    Event__c evt = WGI_Test_BuildDataHelper.getEvent('Event Name 1');

    String submissionJSON = '{"zip_postal_code":"12345","total_price":625.0,"test_mode":true,"state_province":"PA","season_id":null,"plus_pass_price":100.0,"phone_number":"9876543210","payment_method":"Credit Card","one_time_fee":125.0,"last_name":"Contact","group_season_id":"' + gs.Id + '","group_id":"' + grp.Id + '","first_name":"Sample","events":[{"include_pluspass":true,"event_required":false,"event_price":300,"event_pluspass":100,"event_name":"Event Name 1","event_location":"Annville","event_id":"' + evt.Id + '","event_disabled":false,"event_date_formatted":"Mar 4","event_date":"2023-03-04","event_css":"event-card color-guard","event_capacity":true}],"event_price":300.0,"email":"sample.email@example.com","donation_amount":100.0,"country":"United States","contact_id":"' + con.Id + '","city":"Annville","address":"123 Test Avenue"}';

    Id fsId = WGI_Directors_RegistrationCtrl.createFormSubmission(submissionJSON, null);

    // Create Mocks for each callout

    List<HttpCalloutMock> responses = new List<HttpCalloutMock>();
    Map<String, String> headers = new Map<String, String>();

    //Create Customer Mock
    String createCustomerRes = '{"id": "cus_1234567890", "object": "customer", "account_balance": 0, "created": 1552479626, "currency": "usd", "default_source": null, "delinquent": false, "description": null, "discount": null, "email": "johnny@test.com", "invoice_prefix": "12345", "invoice_settings": {"custom_fields": null, "footer": null}, "livemode": false, "metadata": {}, "shipping": null, "sources": {"object": "list", "data": [], "has_more": false, "total_count": 0, "url": "/v1/customers/cus_1234567890/sources"}, "subscriptions": {"object": "list", "data": [], "has_more": false, "total_count": 0, "url": "/v1/customers/cus_1234567890/subscriptions"}}';
    StripeAPIMock createCustomerMock = new StripeAPIMock(
      200,
      'Complete',
      createCustomerRes,
      headers
    );
    responses.add(createCustomerMock);

    //Create Card Source Mock
    String createCardSourceRes = '{"id": "card_1234567890", "object": "card", "brand": "visa", "last4": "4242"}';
    StripeAPIMock createCardSourceMock = new StripeAPIMock(
      200,
      'Complete',
      createCardSourceRes,
      headers
    );
    responses.add(createCardSourceMock);

    //Create Attach Source Mock
    String createAttachSourceRes = '{"id": "card_1234567890", "object": "card", "brand": "visa", "last4": "4242"}';
    StripeAPIMock createAttachSourceMock = new StripeAPIMock(
      200,
      'Complete',
      createAttachSourceRes,
      headers
    );
    responses.add(createAttachSourceMock);

    //Create Charge Mock
    String createChargeRes = '{"id": "ch_19NjuI2eZvKYlo2CiqIhc716", "amount": 1, "status": "succeeded", "created": 1489610643}';
    StripeAPIMock createChargeMock = new StripeAPIMock(200, 'Complete', createChargeRes, headers);
    responses.add(createChargeMock);

    MultiRequestMock multiMock = new MultiRequestMock(responses);
    Test.setMock(HttpCalloutMock.class, multiMock);

    Test.startTest();
    WGI_Directors_RegistrationCtrl.handleCharge(fsId);
    Test.stopTest();
  }

  @isTest
  static void testGetCheckRegistrationMetadata() {
    Test.startTest();
    Check_Registration__mdt res = WGI_Directors_RegistrationCtrl.getCheckRegistrationMetadata();
    Test.stopTest();

    Assert.isNotNull(res, 'Result from the method should not be null.');
  }
}