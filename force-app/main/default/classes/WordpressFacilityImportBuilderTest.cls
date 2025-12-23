@IsTest
private class WordpressFacilityImportBuilderTest {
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

    Account testVenue = new Account(
      Name = 'Test Venue',
      RecordTypeId = orgRecordTypeId,
      BillingStreet = '475 N Weaber St',
      BillingCity = 'Annville',
      BillingState = 'PA',
      BillingPostalCode = '17003',
      BillingCountry = 'United States',
      Notes__c = 'Test notes',
      Venue__c = true
    );
    insert testVenue;

    String venueRespString =
      '{"pagination":{"record_total":1},"data":[{"id":111,"sf_id":"' +
      testVenue.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', venueRespString, headers));

    Test.setMock(HttpCalloutMock.class, mockQueue);
    Test.stopTest();

    List<Wordpress_Import__c> imports = [
      SELECT Id, Endpoint__c, Status__c
      FROM Wordpress_Import__c
      WHERE Endpoint__c = 'venues'
    ];

    System.assertEquals('Completed', imports[0].Status__c);

    List<Account> venueResults = [
      SELECT
        Id,
        WP_Org_Id__c,
        BillingStreet,
        BillingCity,
        BillingState,
        BillingPostalCode,
        BillingCountry,
        Venue__c,
        Name,
        Last_Sync_Time__c
      FROM Account
      WHERE Id = :testVenue.Id
      LIMIT 1
    ];

    System.assertEquals('111', venueResults[0].WP_Org_Id__c);
    System.assertEquals(Date.today(), venueResults[0].Last_Sync_Time__c.date());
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

    Account testVenue = new Account(
      Name = 'Test Venue',
      RecordTypeId = orgRecordTypeId,
      BillingStreet = '475 N Weaber St',
      BillingCity = 'Annville',
      BillingState = 'PA',
      BillingPostalCode = '17003',
      BillingCountry = 'United States',
      Notes__c = 'Test notes',
      Venue__c = true
    );
    insert testVenue;

    String venueRespString1 =
      '{"pagination":{"record_total":1},"data":[{"id":111,"sf_id":"' +
      testVenue.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', venueRespString1, headers));

    testVenue.Notes__c = 'Updated Notes';
    update testVenue;

    String venueRespString2 =
      '{"pagination":{"record_total":1},"data":[{"id":111,"sf_id":"' +
      testVenue.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', venueRespString2, headers));

    Test.setMock(HttpCalloutMock.class, mockQueue);
    Test.stopTest();

    List<Wordpress_Import__c> imports = [
      SELECT Id, Endpoint__c, Status__c
      FROM Wordpress_Import__c
      WHERE Endpoint__c = 'venues'
    ];

    System.assertEquals('Completed', imports[0].Status__c);

    List<Account> venueResults = [
      SELECT
        Id,
        WP_Org_Id__c,
        BillingStreet,
        BillingCity,
        BillingState,
        BillingPostalCode,
        BillingCountry,
        Venue__c,
        Name,
        Notes__c,
        Last_Sync_Time__c
      FROM Account
      WHERE Id = :testVenue.Id
      LIMIT 1
    ];

    System.assertEquals('111', venueResults[0].WP_Org_Id__c);
    System.assertEquals('Updated Notes', venueResults[0].Notes__c);
    System.assertEquals(Date.today(), venueResults[0].Last_Sync_Time__c.date());
  }
}