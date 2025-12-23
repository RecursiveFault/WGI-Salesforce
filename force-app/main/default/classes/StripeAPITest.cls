@isTest
private class StripeAPITest {
  private static StripeAPI stripeAPI = new StripeAPI('testkey', true);

  private static StripeAPIMock createMock(String response) {
    Map<String, String> headers = new Map<String, String>();
    return new StripeAPIMock(200, 'Complete', response, headers);
  }

  @isTest
  static void testError() {
    String response = '{"error": {"type": "invalid_request_error", "message": "Test Error Message"}}';
    StripeAPIMock apiMock = createMock(response);
    apiMock.code = 402;
    Test.setMock(HttpCalloutMock.class, apiMock);

    Test.startTest();
    try {
      stripeAPI.retrieveCustomer('invalid_id');
    } catch (StripeAPIException ex) {
      System.debug(ex);
      System.assertEquals('invalid_request_error', ex.apiError.error.type);
    }
    Test.stopTest();
  }

  @isTest
  static void testAddSourceParams() {
    StripeModel.Source source = new StripeModel.Source();
    source.address_city = 'Harrisburg';
    source.address_country = 'United States';
    source.address_line1 = '123 Test St.';
    source.address_line2 = 'Apt. 1';
    source.address_state = 'PA';
    source.address_zip = '17101';
    source.number_z = '4111111111111111';
    source.cvc = '123';
    source.name = 'John Smith';
    source.exp_month = 1;
    source.exp_year = 2020;
    source.object_z = 'card';
    StripeAPI.addSourceParams(source, new List<String>());
  }

  @isTest
  static void testAddMetadataParams() {
    Map<String, String> metadata = new Map<String, String>{ 'test' => 'test' };
    StripeAPI.addMetadataParams(metadata, new List<String>());

    Map<String, String> metadata2 = new Map<String, String>();
    StripeAPI.addMetadataParams(metadata2, new List<String>());
  }

  @isTest
  static void testAddOwnerParams() {
    Map<String, String> owner = new Map<String, String>{ 'test' => 'test' };
    StripeAPI.addOwnerParams(owner, new List<String>());

    Map<String, String> owner2 = new Map<String, String>();
    StripeAPI.addOwnerParams(owner2, new List<String>());
  }

  @isTest
  static void testAddShippingParams() {
    StripeModel.Shipping shipping = new StripeModel.Shipping();
    shipping.name = 'test';
    shipping.phone = '5555555555';
    shipping.address = new StripeModel.Address();
    shipping.address.line1 = '123 Test St.';
    shipping.address.line2 = 'Apt. 1';
    shipping.address.city = 'Harrisburg';
    shipping.address.state = 'PA';
    shipping.address.postal_code = '17101';
    shipping.address.country = 'United States';
    StripeAPI.addShippingParams(shipping, new List<String>());
  }

  @isTest
  static void testCreateCustomer() {
    String response = '{"id":"cus_9h79G9mEZR7ydi","object":"customer","account_balance":0,"created":1481030648,"currency":"usd","default_source":"card_19NivF2eZvKYlo2Cm9UrSQks","delinquent":false,"description":"James Harris","discount":null,"email":"james.harris.69@example.com","livemode":false,"metadata":{},"shipping":null,"sources":{"object":"list","data":[{"id":"card_19NivF2eZvKYlo2Cm9UrSQks","object":"card","address_city":null,"address_country":null,"address_line1":null,"address_line1_check":null,"address_line2":null,"address_state":null,"address_zip":null,"address_zip_check":null,"brand":"Visa","country":"US","customer":"cus_9h79G9mEZR7ydi","cvc_check":"pass","dynamic_last4":null,"exp_month":12,"exp_year":2017,"funding":"credit","last4":"4242","metadata":{},"name":null,"tokenization_method":null}],"has_more":false,"total_count":1,"url":"/v1/customers/cus_9h79G9mEZR7ydi/sources"},"subscriptions":{"object":"list","data":[{"id":"sub_9h7BCcBdzp6TMI","object":"subscription","application_fee_percent":null,"cancel_at_period_end":false,"canceled_at":null,"created":1481030730,"current_period_end":1483709130,"current_period_start":1481030730,"customer":"cus_9h79G9mEZR7ydi","discount":null,"ended_at":null,"livemode":false,"metadata":{},"plan":{"id":"silver-complete-881","object":"plan","amount":999,"created":1481030713,"currency":"usd","interval":"month","interval_count":1,"livemode":false,"metadata":{},"name":"Silver Complete","statement_descriptor":null,"trial_period_days":null},"quantity":1,"start":1481030730,"status":"active","tax_percent":null,"trial_end":null,"trial_start":null}],"has_more":false,"total_count":1,"url":"/v1/customers/cus_9h79G9mEZR7ydi/subscriptions"}}';
    Test.setMock(HttpCalloutMock.class, createMock(response));

    Test.startTest();
    StripeModel.Customer customer = stripeAPI.createCustomer(
      'Test Test',
      'test@stripetest.test',
      'tester',
      'tester',
      'tester',
      'tester',
      'tester',
      'tester',
      null,
      'tok_7893578934',
      null,
      null,
      null,
      null,
      null,
      null,
      null,
      null,
      null
    );
    Test.stopTest();
  }

  @isTest
  static void testUpdateCustomer() {
    String response = '{"id":"cus_9h79G9mEZR7ydi","object":"customer","account_balance":0,"created":1481030648,"currency":"usd","default_source":"card_19NivF2eZvKYlo2Cm9UrSQks","delinquent":false,"description":"James Harris","discount":null,"email":"james.harris.69@example.com","livemode":false,"metadata":{},"shipping":null,"sources":{"object":"list","data":[{"id":"card_19NivF2eZvKYlo2Cm9UrSQks","object":"card","address_city":null,"address_country":null,"address_line1":null,"address_line1_check":null,"address_line2":null,"address_state":null,"address_zip":null,"address_zip_check":null,"brand":"Visa","country":"US","customer":"cus_9h79G9mEZR7ydi","cvc_check":"pass","dynamic_last4":null,"exp_month":12,"exp_year":2017,"funding":"credit","last4":"4242","metadata":{},"name":null,"tokenization_method":null}],"has_more":false,"total_count":1,"url":"/v1/customers/cus_9h79G9mEZR7ydi/sources"},"subscriptions":{"object":"list","data":[{"id":"sub_9h7BCcBdzp6TMI","object":"subscription","application_fee_percent":null,"cancel_at_period_end":false,"canceled_at":null,"created":1481030730,"current_period_end":1483709130,"current_period_start":1481030730,"customer":"cus_9h79G9mEZR7ydi","discount":null,"ended_at":null,"livemode":false,"metadata":{},"plan":{"id":"silver-complete-881","object":"plan","amount":999,"created":1481030713,"currency":"usd","interval":"month","interval_count":1,"livemode":false,"metadata":{},"name":"Silver Complete","statement_descriptor":null,"trial_period_days":null},"quantity":1,"start":1481030730,"status":"active","tax_percent":null,"trial_end":null,"trial_start":null}],"has_more":false,"total_count":1,"url":"/v1/customers/cus_9h79G9mEZR7ydi/subscriptions"}}';
    Test.setMock(HttpCalloutMock.class, createMock(response));

    Test.startTest();
    StripeModel.Customer customer = stripeAPI.updateCustomer(
      'cus_9h79G9mEZR7ydi',
      null,
      null,
      null,
      null,
      null,
      null,
      null,
      null,
      null
    );
    Test.stopTest();
  }

  @isTest
  static void testRetrieveCustomer() {
    String response = '{"id":"cus_9h79G9mEZR7ydi","object":"customer","account_balance":0,"created":1481030648,"currency":"usd","default_source":"card_19NivF2eZvKYlo2Cm9UrSQks","delinquent":false,"description":"James Harris","discount":null,"email":"james.harris.69@example.com","livemode":false,"metadata":{},"shipping":null,"sources":{"object":"list","data":[{"id":"card_19NivF2eZvKYlo2Cm9UrSQks","object":"card","address_city":null,"address_country":null,"address_line1":null,"address_line1_check":null,"address_line2":null,"address_state":null,"address_zip":null,"address_zip_check":null,"brand":"Visa","country":"US","customer":"cus_9h79G9mEZR7ydi","cvc_check":"pass","dynamic_last4":null,"exp_month":12,"exp_year":2017,"funding":"credit","last4":"4242","metadata":{},"name":null,"tokenization_method":null}],"has_more":false,"total_count":1,"url":"/v1/customers/cus_9h79G9mEZR7ydi/sources"},"subscriptions":{"object":"list","data":[{"id":"sub_9h7BCcBdzp6TMI","object":"subscription","application_fee_percent":null,"cancel_at_period_end":false,"canceled_at":null,"created":1481030730,"current_period_end":1483709130,"current_period_start":1481030730,"customer":"cus_9h79G9mEZR7ydi","discount":null,"ended_at":null,"livemode":false,"metadata":{},"plan":{"id":"silver-complete-881","object":"plan","amount":999,"created":1481030713,"currency":"usd","interval":"month","interval_count":1,"livemode":false,"metadata":{},"name":"Silver Complete","statement_descriptor":null,"trial_period_days":null},"quantity":1,"start":1481030730,"status":"active","tax_percent":null,"trial_end":null,"trial_start":null}],"has_more":false,"total_count":1,"url":"/v1/customers/cus_9h79G9mEZR7ydi/subscriptions"}}';
    Test.setMock(HttpCalloutMock.class, createMock(response));

    Test.startTest();
    StripeModel.Customer customer = stripeAPI.retrieveCustomer('cus_9h79G9mEZR7ydi');
    Test.stopTest();
  }

  @isTest
  static void testDeleteCustomer() {
    String response = '{"deleted":true,"id":"cus_9h79G9mEZR7ydi"}';
    Test.setMock(HttpCalloutMock.class, createMock(response));

    Test.startTest();
    StripeModel.DeletedObject deletedObj = stripeAPI.deleteCustomer('cus_9h79G9mEZR7ydi');
    Test.stopTest();
  }

  @isTest
  static void testCreateBankAccountSource() {
    String response = '{"id": "src_1234567890", "object": "bank_account", "status": "succeeded"}';
    Test.setMock(HttpCalloutMock.class, createMock(response));

    Test.startTest();
    StripeModel.Source source = stripeAPI.createBankAccountSource(
      'cus_1234567890',
      'usd',
      '1234567890',
      '0987654321',
      'Johnny Test',
      'individual'
    );
    Test.stopTest();
  }

  @isTest
  static void testAttachSource() {
    String response = '{"id":"src_19NjuI2eZvKYlo2CiqIhc716","object":"source","amount":null,"card":{"exp_month":4,"exp_year":2024},"owner":{"email":"test@test.com"},"livemode":false,"status":"succeeded","type":"card","usage":"reusable"}';
    Test.setMock(HttpCalloutMock.class, createMock(response));

    Test.startTest();
    StripeModel.CardSource source = stripeAPI.attachSource(
      'cus_1234567890',
      'src_19NjuI2eZvKYlo2CiqIhc716'
    );
    Test.stopTest();
  }

  @isTest
  static void testRetrieveSource() {
    String response = '{"id":"src_19NjuI2eZvKYlo2CiqIhc716","object":"source","amount":null,"card":{"exp_month":4,"exp_year":2024},"owner":{"email":"test@test.com"},"livemode":false,"status":"succeeded","type":"card","usage":"reusable"}';
    Test.setMock(HttpCalloutMock.class, createMock(response));

    Test.startTest();
    StripeModel.CardSource source = stripeAPI.retrieveSource('src_19NjuI2eZvKYlo2CiqIhc716');
    Test.stopTest();
  }

  @isTest
  static void testCreateCharge() {
    String response = '{"id":"ch_19NjuI2eZvKYlo2CiqIhc716","object":"charge","amount":100,"amount_refunded":0,"application":null,"application_fee":null,"balance_transaction":"txn_18tiU12eZvKYlo2CetxoRTDG","captured":false,"created":1481034418,"currency":"usd","customer":{"id":"cus_9h8ByNRPY1QKSi","object":"customer","account_balance":0,"created":1481034449,"currency":"usd","default_source":null,"delinquent":false,"description":"CustomerSounds","discount":null,"email":null,"livemode":false,"metadata":{},"shipping":null,"sources":{"object":"list","data":[],"has_more":false,"total_count":0,"url":"/v1/customers/cus_9h8ByNRPY1QKSi/sources"},"subscriptions":{"object":"list","data":[],"has_more":false,"total_count":0,"url":"/v1/customers/cus_9h8ByNRPY1QKSi/subscriptions"}},"description":null,"destination":null,"dispute":null,"failure_code":null,"failure_message":null,"fraud_details":{},"invoice":null,"livemode":false,"metadata":{},"order":null,"outcome":{"network_status":"approved_by_network","reason":null,"risk_level":"normal","seller_message":"Payment complete.","type":"authorized"},"paid":true,"receipt_email":null,"receipt_number":null,"refunded":false,"refunds":{"object":"list","data":[],"has_more":false,"total_count":0,"url":"/v1/charges/ch_19NjuI2eZvKYlo2CiqIhc716/refunds"},"review":null,"shipping":null,"source":{"id":"card_19Eesv2eZvKYlo2Cxih7h4l4","object":"card","address_city":null,"address_country":null,"address_line1":null,"address_line1_check":null,"address_line2":null,"address_state":null,"address_zip":null,"address_zip_check":null,"brand":"Visa","country":"US","customer":"cus_9XkNtpFUiWgz4W","cvc_check":null,"dynamic_last4":null,"exp_month":5,"exp_year":2020,"funding":"unknown","last4":"1111","metadata":{},"name":null,"tokenization_method":null},"source_transfer":null,"statement_descriptor":null,"status":"succeeded"}';
    Test.setMock(HttpCalloutMock.class, createMock(response));

    Test.startTest();
    StripeModel.Charge charge = stripeAPI.createCharge(
      500,
      'usd',
      true,
      'test',
      'stripetest@stripetest.test',
      'cus_9XkNtpFUiWgz4W',
      null,
      null,
      'statement_descriptor',
      null
    );
    Test.stopTest();
  }

  @isTest
  static void testRetrieveCharge() {
    String response = '{"id":"ch_19NjuI2eZvKYlo2CiqIhc716","object":"charge","amount":100,"amount_refunded":0,"application":null,"application_fee":null,"balance_transaction":"txn_18tiU12eZvKYlo2CetxoRTDG","captured":false,"created":1481034418,"currency":"usd","customer":{"id":"cus_9h8ByNRPY1QKSi","object":"customer","account_balance":0,"created":1481034449,"currency":"usd","default_source":null,"delinquent":false,"description":"CustomerSounds","discount":null,"email":null,"livemode":false,"metadata":{},"shipping":null,"sources":{"object":"list","data":[],"has_more":false,"total_count":0,"url":"/v1/customers/cus_9h8ByNRPY1QKSi/sources"},"subscriptions":{"object":"list","data":[],"has_more":false,"total_count":0,"url":"/v1/customers/cus_9h8ByNRPY1QKSi/subscriptions"}},"description":null,"destination":null,"dispute":null,"failure_code":null,"failure_message":null,"fraud_details":{},"invoice":{"id":"in_19O6EEIKxv1k0DiQxwj2azdL","object":"invoice","amount_due":999,"application_fee":null,"attempt_count":1,"attempted":true,"charge":"ch_19O6EEIKxv1k0DiQx7HZAiCc","closed":true,"currency":"usd","customer":"cus_9hVDdvX9YQkbvp","date":1481120222,"description":null,"discount":null,"ending_balance":0,"forgiven":false,"lines":{"data":[{"id":"sub_9hVEhI9ovd7Uod","object":"line_item","amount":999,"currency":"usd","description":null,"discountable":true,"livemode":true,"metadata":{},"period":{"start":1483798622,"end":1486477022},"plan":{"id":"test-plan","object":"plan","amount":999,"created":1481120078,"currency":"usd","interval":"month","interval_count":1,"livemode":false,"metadata":{},"name":"Test Plan","statement_descriptor":null,"trial_period_days":null},"proration":false,"quantity":1,"subscription":null,"type":"subscription"}],"total_count":1,"object":"list","url":"/v1/invoices/in_19O6EEIKxv1k0DiQxwj2azdL/lines"},"livemode":false,"metadata":{},"next_payment_attempt":null,"paid":true,"period_end":1481120222,"period_start":1481120222,"receipt_number":null,"starting_balance":0,"statement_descriptor":null,"subscription":"sub_9hVEhI9ovd7Uod","subtotal":999,"tax":null,"tax_percent":null,"total":999,"webhooks_delivered_at":1481120223},"livemode":false,"metadata":{},"order":null,"outcome":{"network_status":"approved_by_network","reason":null,"risk_level":"normal","seller_message":"Payment complete.","type":"authorized"},"paid":true,"receipt_email":null,"receipt_number":null,"refunded":false,"refunds":{"object":"list","data":[],"has_more":false,"total_count":0,"url":"/v1/charges/ch_19NjuI2eZvKYlo2CiqIhc716/refunds"},"review":null,"shipping":null,"source":{"id":"card_19Eesv2eZvKYlo2Cxih7h4l4","object":"card","address_city":null,"address_country":null,"address_line1":null,"address_line1_check":null,"address_line2":null,"address_state":null,"address_zip":null,"address_zip_check":null,"brand":"Visa","country":"US","customer":"cus_9XkNtpFUiWgz4W","cvc_check":null,"dynamic_last4":null,"exp_month":5,"exp_year":2020,"funding":"unknown","last4":"1111","metadata":{},"name":null,"tokenization_method":null},"source_transfer":null,"statement_descriptor":null,"status":"succeeded"}';
    Test.setMock(HttpCalloutMock.class, createMock(response));

    Test.startTest();
    StripeModel.Charge charge = stripeAPI.retrieveCharge('ch_19NjuI2eZvKYlo2CiqIhc716');
    Test.stopTest();
  }

  @isTest
  static void testListCharges() {
    String response = '{"object":"list","url":"/v1/charges","has_more":false,"data":[{"id":"ch_19NjuI2eZvKYlo2CiqIhc716","object":"charge","amount":100,"amount_refunded":0,"application":null,"application_fee":null,"balance_transaction":"txn_18tiU12eZvKYlo2CetxoRTDG","captured":false,"created":1481034418,"currency":"usd","customer":{"id":"cus_9h8ByNRPY1QKSi","object":"customer","account_balance":0,"created":1481034449,"currency":"usd","default_source":null,"delinquent":false,"description":"CustomerSounds","discount":null,"email":null,"livemode":false,"metadata":{},"shipping":null,"sources":{"object":"list","data":[],"has_more":false,"total_count":0,"url":"/v1/customers/cus_9h8ByNRPY1QKSi/sources"},"subscriptions":{"object":"list","data":[],"has_more":false,"total_count":0,"url":"/v1/customers/cus_9h8ByNRPY1QKSi/subscriptions"}},"description":null,"destination":null,"dispute":null,"failure_code":null,"failure_message":null,"fraud_details":{},"invoice":null,"livemode":false,"metadata":{},"order":null,"outcome":{"network_status":"approved_by_network","reason":null,"risk_level":"normal","seller_message":"Payment complete.","type":"authorized"},"paid":true,"receipt_email":null,"receipt_number":null,"refunded":false,"refunds":{"object":"list","data":[],"has_more":false,"total_count":0,"url":"/v1/charges/ch_19NjuI2eZvKYlo2CiqIhc716/refunds"},"review":null,"shipping":null,"source":{"id":"card_19Eesv2eZvKYlo2Cxih7h4l4","object":"card","address_city":null,"address_country":null,"address_line1":null,"address_line1_check":null,"address_line2":null,"address_state":null,"address_zip":null,"address_zip_check":null,"brand":"Visa","country":"US","customer":"cus_9XkNtpFUiWgz4W","cvc_check":null,"dynamic_last4":null,"exp_month":5,"exp_year":2020,"funding":"unknown","last4":"1111","metadata":{},"name":null,"tokenization_method":null},"source_transfer":null,"statement_descriptor":null,"status":"succeeded"}]}';
    Test.setMock(HttpCalloutMock.class, createMock(response));

    Test.startTest();
    StripeModel.ChargeListResponse clr = stripeAPI.listCharges(
      Datetime.now(),
      Datetime.now().addDays(-1),
      null,
      null,
      100,
      null,
      null
    );
    Test.stopTest();
  }

  @isTest
  static void testCreatePlan() {
    String response = '{"id":"diamond-group","object":"plan","amount":5000,"created":1481045148,"currency":"usd","interval":"month","interval_count":1,"livemode":false,"metadata":{},"name":"Diamond group","statement_descriptor":null,"trial_period_days":null}';
    Test.setMock(HttpCalloutMock.class, createMock(response));

    Test.startTest();
    StripeModel.Plan plan = stripeAPI.createPlan(
      '123',
      '123',
      50,
      'usd',
      'year',
      'prod_56478678345',
      1,
      null,
      'test',
      null
    );
    Test.stopTest();
  }

  @isTest
  static void testUpdatePlan() {
    String response = '{"id":"diamond-group","object":"plan","amount":5000,"created":1481045148,"currency":"usd","interval":"month","interval_count":1,"livemode":false,"metadata":{},"name":"Diamond group","statement_descriptor":null,"trial_period_days":null}';
    Test.setMock(HttpCalloutMock.class, createMock(response));

    Test.startTest();
    StripeModel.Plan plan = stripeAPI.updatePlan('diamond-group', null, null, null, null);
    Test.stopTest();
  }

  @isTest
  static void testRetrievePlan() {
    String response = '{"id":"diamond-group","object":"plan","amount":5000,"created":1481045148,"currency":"usd","interval":"month","interval_count":1,"livemode":false,"metadata":{},"name":"Diamond group","statement_descriptor":null,"trial_period_days":null}';
    Test.setMock(HttpCalloutMock.class, createMock(response));

    Test.startTest();
    StripeModel.Plan plan = stripeAPI.retrievePlan('diamond-group');
    Test.stopTest();
  }

  @isTest
  static void testDeletePlan() {
    String response = '{"deleted":true,"id":"diamond-group"}';
    Test.setMock(HttpCalloutMock.class, createMock(response));

    Test.startTest();
    StripeModel.DeletedObject deletedObj = stripeAPI.deletePlan('diamond-group');
    Test.stopTest();
  }

  @isTest
  static void testRetrieveSubscription() {
    String response = '{"id":"sub_9hCvKyH9TJRcUx","object":"subscription","application_fee_percent":null,"cancel_at_period_end":false,"canceled_at":null,"created":1481052123,"current_period_end":1483730523,"current_period_start":1481052123,"customer":{"id":"cus_9h8ByNRPY1QKSi","object":"customer","account_balance":0,"created":1481034449,"currency":"usd","default_source":null,"delinquent":false,"description":"CustomerSounds","discount":null,"email":null,"livemode":false,"metadata":{},"shipping":null,"sources":{"object":"list","data":[],"has_more":false,"total_count":0,"url":"/v1/customers/cus_9h8ByNRPY1QKSi/sources"},"subscriptions":{"object":"list","data":[],"has_more":false,"total_count":0,"url":"/v1/customers/cus_9h8ByNRPY1QKSi/subscriptions"}},"discount":null,"ended_at":null,"livemode":false,"metadata":{},"plan":{"id":"bronze-advanced-690","object":"plan","amount":999,"created":1480997184,"currency":"usd","interval":"month","interval_count":1,"livemode":false,"metadata":{},"name":"Bronze Advanced","statement_descriptor":null,"trial_period_days":null},"quantity":1,"start":1481052123,"status":"active","tax_percent":null,"trial_end":null,"trial_start":null}';
    Test.setMock(HttpCalloutMock.class, createMock(response));

    Test.startTest();
    StripeModel.SubscriptionResponse sr = stripeAPI.retrieveSubscription('sub_9hCvKyH9TJRcUx');
    Test.stopTest();
  }

  @isTest
  static void testCreateSubscription() {
    String response = '{"id":"sub_9hCvKyH9TJRcUx","object":"subscription","application_fee_percent":null,"cancel_at_period_end":false,"canceled_at":null,"created":1481052123,"current_period_end":1483730523,"current_period_start":1481052123,"customer":{"id":"cus_9h8ByNRPY1QKSi","object":"customer","account_balance":0,"created":1481034449,"currency":"usd","default_source":null,"delinquent":false,"description":"CustomerSounds","discount":null,"email":null,"livemode":false,"metadata":{},"shipping":null,"sources":{"object":"list","data":[],"has_more":false,"total_count":0,"url":"/v1/customers/cus_9h8ByNRPY1QKSi/sources"},"subscriptions":{"object":"list","data":[],"has_more":false,"total_count":0,"url":"/v1/customers/cus_9h8ByNRPY1QKSi/subscriptions"}},"discount":null,"ended_at":null,"livemode":false,"metadata":{},"plan":{"id":"bronze-advanced-690","object":"plan","amount":999,"created":1480997184,"currency":"usd","interval":"month","interval_count":1,"livemode":false,"metadata":{},"name":"Bronze Advanced","statement_descriptor":null,"trial_period_days":null},"quantity":1,"start":1481052123,"status":"active","tax_percent":null,"trial_end":null,"trial_start":null}';
    Test.setMock(HttpCalloutMock.class, createMock(response));

    Test.startTest();
    StripeModel.SubscriptionResponse sr = stripeAPI.createSubscription(
      'cus_9hE2wzRs5mttg2',
      'ivory-basic-739',
      null,
      null,
      null,
      null,
      1,
      null,
      null,
      null,
      null,
      null
    );
    Test.stopTest();
  }

  @isTest
  static void testUpdateSubscription() {
    String response = '{"id":"sub_9hCvKyH9TJRcUx","object":"subscription","application_fee_percent":null,"cancel_at_period_end":false,"canceled_at":null,"created":1481052123,"current_period_end":1483730523,"current_period_start":1481052123,"customer":{"id":"cus_9h8ByNRPY1QKSi","object":"customer","account_balance":0,"created":1481034449,"currency":"usd","default_source":null,"delinquent":false,"description":"CustomerSounds","discount":null,"email":null,"livemode":false,"metadata":{},"shipping":null,"sources":{"object":"list","data":[],"has_more":false,"total_count":0,"url":"/v1/customers/cus_9h8ByNRPY1QKSi/sources"},"subscriptions":{"object":"list","data":[],"has_more":false,"total_count":0,"url":"/v1/customers/cus_9h8ByNRPY1QKSi/subscriptions"}},"discount":null,"ended_at":null,"livemode":false,"metadata":{},"plan":{"id":"bronze-advanced-690","object":"plan","amount":999,"created":1480997184,"currency":"usd","interval":"month","interval_count":1,"livemode":false,"metadata":{},"name":"Bronze Advanced","statement_descriptor":null,"trial_period_days":null},"quantity":1,"start":1481052123,"status":"active","tax_percent":null,"trial_end":null,"trial_start":null}';
    Test.setMock(HttpCalloutMock.class, createMock(response));

    Test.startTest();
    StripeModel.SubscriptionResponse sr = stripeAPI.updateSubscription(
      'sub_9hCvKyH9TJRcUx',
      null,
      null,
      'ivory-basic-739',
      null,
      null,
      null,
      1,
      null,
      null,
      null,
      null
    );
    Test.stopTest();
  }

  @isTest
  static void testCancelSubscription() {
    String response = '{"id":"sub_9hCvKyH9TJRcUx","object":"subscription","application_fee_percent":null,"cancel_at_period_end":false,"canceled_at":null,"created":1481052123,"current_period_end":1483730523,"current_period_start":1481052123,"customer":{"id":"cus_9h8ByNRPY1QKSi","object":"customer","account_balance":0,"created":1481034449,"currency":"usd","default_source":null,"delinquent":false,"description":"CustomerSounds","discount":null,"email":null,"livemode":false,"metadata":{},"shipping":null,"sources":{"object":"list","data":[],"has_more":false,"total_count":0,"url":"/v1/customers/cus_9h8ByNRPY1QKSi/sources"},"subscriptions":{"object":"list","data":[],"has_more":false,"total_count":0,"url":"/v1/customers/cus_9h8ByNRPY1QKSi/subscriptions"}},"discount":null,"ended_at":null,"livemode":false,"metadata":{},"plan":{"id":"bronze-advanced-690","object":"plan","amount":999,"created":1480997184,"currency":"usd","interval":"month","interval_count":1,"livemode":false,"metadata":{},"name":"Bronze Advanced","statement_descriptor":null,"trial_period_days":null},"quantity":1,"start":1481052123,"status":"active","tax_percent":null,"trial_end":null,"trial_start":null}';
    Test.setMock(HttpCalloutMock.class, createMock(response));

    Test.startTest();
    StripeModel.SubscriptionResponse sr = stripeAPI.cancelSubscription('sub_9hCvKyH9TJRcUx', null);
    Test.stopTest();
  }

  @isTest
  static void testListSubscriptions() {
    String response = '{"object":"list","url":"/v1/subscriptions","has_more":false,"data":[{"id":"sub_9hVEhI9ovd7Uod","object":"subscription","application_fee_percent":null,"cancel_at_period_end":false,"canceled_at":1481120767,"created":1481120222,"current_period_end":1483798622,"current_period_start":1481120222,"customer":{"id":"cus_9h79G9mEZR7ydi","object":"customer","account_balance":0,"created":1481030648,"currency":"usd","default_source":"card_19NivF2eZvKYlo2Cm9UrSQks","delinquent":false,"description":"James Harris","discount":null,"email":"james.harris.69@example.com","livemode":false,"metadata":{},"shipping":null,"sources":{"object":"list","data":[{"id":"card_19NivF2eZvKYlo2Cm9UrSQks","object":"card","address_city":null,"address_country":null,"address_line1":null,"address_line1_check":null,"address_line2":null,"address_state":null,"address_zip":null,"address_zip_check":null,"brand":"Visa","country":"US","customer":"cus_9h79G9mEZR7ydi","cvc_check":"pass","dynamic_last4":null,"exp_month":12,"exp_year":2017,"funding":"credit","last4":"4242","metadata":{},"name":null,"tokenization_method":null}],"has_more":false,"total_count":1,"url":"/v1/customers/cus_9h79G9mEZR7ydi/sources"},"subscriptions":{"object":"list","data":[{"id":"sub_9h7BCcBdzp6TMI","object":"subscription","application_fee_percent":null,"cancel_at_period_end":false,"canceled_at":null,"created":1481030730,"current_period_end":1483709130,"current_period_start":1481030730,"customer":"cus_9h79G9mEZR7ydi","discount":null,"ended_at":null,"livemode":false,"metadata":{},"plan":{"id":"silver-complete-881","object":"plan","amount":999,"created":1481030713,"currency":"usd","interval":"month","interval_count":1,"livemode":false,"metadata":{},"name":"Silver Complete","statement_descriptor":null,"trial_period_days":null},"quantity":1,"start":1481030730,"status":"active","tax_percent":null,"trial_end":null,"trial_start":null}],"has_more":false,"total_count":1,"url":"/v1/customers/cus_9h79G9mEZR7ydi/subscriptions"}},"discount":null,"ended_at":1481120767,"livemode":false,"metadata":{},"plan":{"id":"test-plan","object":"plan","amount":999,"created":1481120078,"currency":"usd","interval":"month","interval_count":1,"livemode":false,"metadata":{},"name":"Test Plan","statement_descriptor":null,"trial_period_days":null},"quantity":1,"start":1481120222,"status":"canceled","tax_percent":null,"trial_end":null,"trial_start":null}]}';
    Test.setMock(HttpCalloutMock.class, createMock(response));

    Test.startTest();
    StripeModel.SubscriptionListResponse slr = stripeAPI.listSubscriptions(
      Datetime.now(),
      Datetime.now().addDays(1),
      null,
      null,
      100,
      null,
      null,
      null
    );
    Test.stopTest();
  }

  @isTest
  static void testListRefunds() {
    String response = '{"object":"list","url":"/v1/refunds","has_more":false,"data":[{"id":"re_19NpXC2eZvKYlo2Cj5xLGEbm","object":"refund","amount":256,"balance_transaction":"txn_19NpXC2eZvKYlo2CiEU9iSdh","charge":{"id":"ch_19Nj1l2eZvKYlo2CgoYTPctb","object":"charge","amount":999,"amount_refunded":0,"application":null,"application_fee":null,"balance_transaction":"txn_18tiU12eZvKYlo2CetxoRTDG","captured":true,"created":1481031037,"currency":"usd","customer":{"id":"cus_9h79G9mEZR7ydi","object":"customer","account_balance":0,"created":1481030648,"currency":"usd","default_source":"card_19NivF2eZvKYlo2Cm9UrSQks","delinquent":false,"description":"James Harris","discount":null,"email":"james.harris.69@example.com","livemode":false,"metadata":{},"shipping":null,"sources":{"object":"list","data":[{"id":"card_19NivF2eZvKYlo2Cm9UrSQks","object":"card","address_city":null,"address_country":null,"address_line1":null,"address_line1_check":null,"address_line2":null,"address_state":null,"address_zip":null,"address_zip_check":null,"brand":"Visa","country":"US","customer":"cus_9h79G9mEZR7ydi","cvc_check":"pass","dynamic_last4":null,"exp_month":12,"exp_year":2017,"funding":"credit","last4":"4242","metadata":{},"name":null,"tokenization_method":null}],"has_more":false,"total_count":1,"url":"/v1/customers/cus_9h79G9mEZR7ydi/sources"},"subscriptions":{"object":"list","data":[{"id":"sub_9h7BCcBdzp6TMI","object":"subscription","application_fee_percent":null,"cancel_at_period_end":false,"canceled_at":null,"created":1481030730,"current_period_end":1483709130,"current_period_start":1481030730,"customer":"cus_9h79G9mEZR7ydi","discount":null,"ended_at":null,"livemode":false,"metadata":{},"plan":{"id":"silver-complete-881","object":"plan","amount":999,"created":1481030713,"currency":"usd","interval":"month","interval_count":1,"livemode":false,"metadata":{},"name":"Silver Complete","statement_descriptor":null,"trial_period_days":null},"quantity":1,"start":1481030730,"status":"active","tax_percent":null,"trial_end":null,"trial_start":null}],"has_more":false,"total_count":1,"url":"/v1/customers/cus_9h79G9mEZR7ydi/subscriptions"}},"description":null,"destination":null,"dispute":null,"failure_code":null,"failure_message":null,"fraud_details":{},"invoice":null,"livemode":false,"metadata":{},"order":null,"outcome":{"network_status":"approved_by_network","reason":null,"risk_level":"normal","seller_message":"Payment complete.","type":"authorized"},"paid":true,"receipt_email":null,"receipt_number":null,"refunded":false,"refunds":{"object":"list","data":[],"has_more":false,"total_count":0,"url":"/v1/charges/ch_19Nj1l2eZvKYlo2CgoYTPctb/refunds"},"review":null,"shipping":null,"source":{"id":"card_18JMpq2eZvKYlo2CuieM0CXa","object":"card","address_city":null,"address_country":null,"address_line1":null,"address_line1_check":null,"address_line2":null,"address_state":null,"address_zip":null,"address_zip_check":null,"brand":"Visa","country":"US","customer":"cus_8aXwQDORXRLSHE","cvc_check":null,"dynamic_last4":null,"exp_month":12,"exp_year":2017,"funding":"credit","last4":"4242","metadata":{},"name":null,"tokenization_method":null},"source_transfer":null,"statement_descriptor":null,"status":"succeeded"},"created":1481056050,"currency":"usd","metadata":{},"reason":null,"receipt_number":null,"status":"succeeded"}]}';
    Test.setMock(HttpCalloutMock.class, createMock(response));

    Test.startTest();
    StripeModel.RefundListResponse rlr = stripeAPI.listRefunds(null, null, 100, null);
    Test.stopTest();
  }

  @isTest
  static void testGetBalanceTransaction() {
    String response = '{"id":"txn_1032HU2eZvKYlo2CEPtcnUvl","object":"balance_transaction","amount":400,"available_on":1386374400,"created":1385814763,"currency":"usd","description":"Charge for test@example.com","exchange_rate":null,"fee":42,"fee_details":[{"amount":42,"application":null,"currency":"usd","description":"Stripe processing fees","type":"stripe_fee"}],"net":358,"reporting_category":"charge","source":"ch_1032HU2eZvKYlo2C0FuZb3X7","status":"available","type":"charge"}';
    Test.setMock(HttpCalloutMock.class, createMock(response));

    Test.startTest();
    StripeModel.BalanceTransaction balanceTransaction = stripeAPI.getBalanceTransaction(null);
    Test.stopTest();
    System.assertEquals(400, balanceTransaction.amount);
  }
}