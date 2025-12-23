@isTest
private class WordpressOrganizationImportBuilderTest {
  @TestSetup
  static void setupTestData() {
    WordpressTestHelper.createCustomSettings();
  }

  @isTest
  static void testInsert() {
    Map<String, String> headers = new Map<String, String>{
      'Content-Type' => 'application/json; Charset=UTF-8'
    };
    HttpMockQueueContainer mockQueue = new HttpMockQueueContainer();

    Test.startTest();

    Id orgRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
      .get('Organization')
      .getRecordTypeId();

    Contact testPrimaryContact = new Contact(
      FirstName = 'Johnny',
      LastName = 'Test',
      npe01__HomeEmail__c = 'test@example.com',
      npe01__Preferred_Email__c = 'Personal'
    );
    insert testPrimaryContact;

    String contactRespString =
      '{"pagination":{"record_total":1},"data":[{"id":123,"sf_id":"' +
      testPrimaryContact.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', contactRespString, headers));

    Account testOrg = new Account(
      Name = 'Test Organization',
      RecordTypeId = orgRecordTypeId,
      BillingStreet = '475 N Weaber St',
      BillingCity = 'Annville',
      BillingState = 'PA',
      BillingPostalCode = '17003',
      BillingCountry = 'United States',
      Website = 'https://www.candoris.com/',
      Notes__c = 'Test notes',
      International_Information__c = 'Test international information',
      Advertiser__c = true,
      Marketing_Vendor__c = true,
      Judges_Association__c = true,
      Supported_Divisions__c = 'Color Guard;Percussion;Winds',
      Email__c = 'test@example.com',
      // npe01__One2OneContact__c = testPrimaryContact.Id,
      Circuit_Type__c = 'Circuit'
    );
    insert testOrg;

    String orgRespString =
      '{"pagination":{"record_total":1},"data":[{"id":111,"sf_id":"' +
      testOrg.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', orgRespString, headers));

    Test.setMock(HttpCalloutMock.class, mockQueue);
    Test.stopTest();

    List<Wordpress_Import__c> imports = [
      SELECT Id, Endpoint__c, Status__c
      FROM Wordpress_Import__c
      WHERE Endpoint__c = 'organizations'
    ];

    System.assertEquals('Completed', imports[0].Status__c);

    List<Account> orgResults = [
      SELECT
        Id,
        WP_Org_Id__c,
        BillingStreet,
        BillingCity,
        BillingState,
        BillingPostalCode,
        BillingCountry,
        Website,
        Notes__c,
        International_Information__c,
        Advertiser__c,
        Marketing_Vendor__c,
        Judges_Association__c,
        Supported_Divisions__c,
        Email__c,
        npe01__One2OneContact__c,
        Circuit_Type__c,
        Last_Sync_Time__c
      FROM Account
      WHERE Id = :testOrg.Id
      LIMIT 1
    ];

    System.assertEquals('111', orgResults[0].WP_Org_Id__c);
    System.assertEquals(Date.today(), orgResults[0].Last_Sync_Time__c.date());
  }

  @isTest
  static void testUpdate() {
    Map<String, String> headers = new Map<String, String>{
      'Content-Type' => 'application/json; Charset=UTF-8'
    };
    HttpMockQueueContainer mockQueue = new HttpMockQueueContainer();

    Test.startTest();

    Id orgRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
      .get('Organization')
      .getRecordTypeId();

    Contact testPrimaryContact = new Contact(
      FirstName = 'Johnny',
      LastName = 'Test',
      npe01__HomeEmail__c = 'test@example.com',
      npe01__Preferred_Email__c = 'Personal'
    );
    insert testPrimaryContact;

    String contactRespString =
      '{"pagination":{"record_total":1},"data":[{"id":123,"sf_id":"' +
      testPrimaryContact.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', contactRespString, headers));

    Account testOrg = new Account(
      Name = 'Test Organization',
      RecordTypeId = orgRecordTypeId,
      BillingStreet = '475 N Weaber St',
      BillingCity = 'Annville',
      BillingState = 'PA',
      BillingPostalCode = '17003',
      BillingCountry = 'United States',
      Website = 'https://www.candoris.com/',
      Notes__c = 'Test notes',
      International_Information__c = 'Test international information',
      Advertiser__c = true,
      Marketing_Vendor__c = true,
      Judges_Association__c = true,
      Supported_Divisions__c = 'Color Guard;Percussion;Winds',
      Email__c = 'test@example.com',
      npe01__One2OneContact__c = testPrimaryContact.Id,
      Circuit_Type__c = 'Circuit'
    );
    insert testOrg;

    String orgRespString1 =
      '{"pagination":{"record_total":1},"data":[{"id":111,"sf_id":"' +
      testOrg.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', orgRespString1, headers));

    testOrg.Circuit_Type__c = 'International Circuit';
    update testOrg;

    String orgRespString2 =
      '{"pagination":{"record_total":1},"data":[{"id":111,"sf_id":"' +
      testOrg.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', orgRespString2, headers));

    Test.setMock(HttpCalloutMock.class, mockQueue);
    Test.stopTest();

    List<Wordpress_Import__c> imports = [
      SELECT Id, Endpoint__c, Status__c
      FROM Wordpress_Import__c
      WHERE Endpoint__c = 'organizations'
    ];

    System.assertEquals('Completed', imports[0].Status__c);

    List<Account> orgResults = [
      SELECT
        Id,
        WP_Org_Id__c,
        BillingStreet,
        BillingCity,
        BillingState,
        BillingPostalCode,
        BillingCountry,
        Website,
        Notes__c,
        International_Information__c,
        Advertiser__c,
        Marketing_Vendor__c,
        Judges_Association__c,
        Supported_Divisions__c,
        Email__c,
        npe01__One2OneContact__c,
        Circuit_Type__c,
        Last_Sync_Time__c
      FROM Account
      WHERE Id = :testOrg.Id
      LIMIT 1
    ];

    System.assertEquals('111', orgResults[0].WP_Org_Id__c);
    System.assertEquals('International Circuit', orgResults[0].Circuit_Type__c);
    System.assertEquals(Date.today(), orgResults[0].Last_Sync_Time__c.date());
  }
}