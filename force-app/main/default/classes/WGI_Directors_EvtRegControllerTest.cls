@isTest
private class WGI_Directors_EvtRegControllerTest {
  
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
    settings.Open_Registration_for_Tier_1_Color_Guard__c = Date.today().addMonths(-1);
    settings.Open_Registration_for_Tier_1_Perc_Winds__c = Date.today().addMonths(-1);
    settings.Open_Registration_for_Tier_2_Color_Guard__c = Date.today().addMonths(1);
    settings.Open_Registration_for_Tier_2_Perc_Winds__c = Date.today().addMonths(1);
    settings.Open_Registration_for_Tier_3_Color_Guard__c = Date.today().addMonths(3);
    settings.Open_Registration_for_Tier_3_Perc_Winds__c = Date.today().addMonths(3);
    settings.Rate_Change_Date__c = Date.today().addDays(14);
    settings.Receipt_Invoice_Email_Display_From__c = 'noreply@wgi.org';
    settings.Receipt_Invoice_From_Email_Address__c = 'noreply@wgi.org';
    settings.Receipt_Template_Id__c = 'ReceiptId';
    settings.Registration_Closed__c = false;
    insert settings;
  }

  @isTest
  static void testSubmitPaymentAndCreateTransaction() {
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
  static void testUpdateFSErrors() {
    Contact con = WGI_Test_BuildDataHelper.getContact('Brian Banana');
    Account grp = WGI_Test_BuildDataHelper.getGroup('Color Guard Group');
    Group_Season__c gs = WGI_Test_BuildDataHelper.getGroupSeason('Color Guard Group');
    Event__c evt = WGI_Test_BuildDataHelper.getEvent('Event Name 1');
    
    Form_Submission__c fs = new Form_Submission__c();
    fs.Charged__c = true;
    fs.City__c = 'Annville';
    fs.Contact__c = con.Id;
    fs.Country__c = 'United States';
    fs.Credit_Card_Last_4__c = '1234';
    fs.Credit_Card_Type__c = 'Visa';
    fs.Donation_Amount__c = 100;
    fs.Email__c = 'sample.email@example.com';
    fs.Errors__c = null;
    fs.Event_Fees__c = 300;
    fs.Events_JSON__c = '[{"include_pluspass":true,"event_required":false,"event_price":300,"event_pluspass":100,"event_name":"Event Name 1","event_location":"Annville","event_id":"' + evt.Id + '","event_disabled":false,"event_date_formatted":"Mar 4","event_date":"2023-03-04","event_css":"event-card color-guard","event_capacity":true}]';
    fs.Expiration_Month__c = '01';
    fs.Expiration_Year__c = String.valueOf(Date.today().addYears(1).year());
    fs.First_Name__c = 'Sample';
    fs.Form_Submission_JSON__c = '{"zip_postal_code":"12345","total_price":625.0,"test_mode":true,"state_province":"PA","season_id":null,"plus_pass_price":100.0,"phone_number":"9876543210","payment_method":"Credit Card","one_time_fee":125.0,"last_name":"Contact","group_season_id":"' + gs.Id + '","group_id":"' + grp.Id + '","first_name":"Sample","events":[{"include_pluspass":true,"event_required":false,"event_price":300,"event_pluspass":100,"event_name":"Event Name 1","event_location":"Annville","event_id":"' + evt.Id + '","event_disabled":false,"event_date_formatted":"Mar 4","event_date":"2023-03-04","event_css":"event-card color-guard","event_capacity":true}],"event_price":300.0,"email":"sample.email@example.com","donation_amount":100.0,"country":"United States","contact_id":"' + con.Id + '","city":"Annville","address":"123 Test Avenue"}';
    fs.Group__c = grp.Id;
    fs.Group_Season__c = gs.Id;
    fs.Has_Errors__c = false;
    fs.Historical_Transaction__c = null;
    fs.Last_Name__c = 'Contact';
    fs.One_Time_Fee__c = 125;
    fs.Payment_Method__c = 'Credit Card';
    fs.Phone__c = '987-654-3210';
    fs.Plus_Pass_Fees__c = 100;
    fs.Processing_Status__c = 'Charged';
    fs.State_Province__c = 'PA';
    fs.Street__c = '123 Test Avenue';
    fs.Stripe_Customer_Id__c = 'Stripe_Customer_Id';
    fs.Stripe_Token_Card_Id__c = 'Stripe_Token_Card_Id';
    fs.Stripe_Token_Id__c = 'Stripe_Token_Id';
    fs.Stripe_Transaction_Id__c = 'Stripe_Transaction_Id';
    fs.Submitted_On__c = Date.today();
    fs.Terms_Conditions__c = true;
    fs.Test_Mode__c = true;
    fs.Total_Registration_Cost__c = 625;
    fs.Zip_Postal_Code__c = '12345';
    insert fs;

    Test.startTest();
    WGI_Directors_EvtRegController.updateFSErrors(fs.Id, 'Oops! Something went wrong.');
    Test.stopTest();
  }
}