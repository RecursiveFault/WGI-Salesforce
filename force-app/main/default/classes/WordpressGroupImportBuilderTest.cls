@isTest
private class WordpressGroupImportBuilderTest {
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

    Id groupRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
      .get('Group')
      .getRecordTypeId();

    Contact testBandDir = new Contact(
      FirstName = 'Johnny',
      LastName = 'Test',
      Email = 'jtest@candoris.com',
      npe01__HomeEmail__c = 'jtest@candoris.com',
      npe01__Preferred_Email__c = 'Personal'
    );
    insert testBandDir;

    String contactRespString =
      '{"pagination":{"record_total":1},"data":[{"id":123,"sf_id":"' +
      testBandDir.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', contactRespString, headers));

    Account groupAcct = new Account(
      Name = 'Test Group Account',
      Short_Name__c = 'Test Group Account',
      RecordTypeId = groupRecordTypeId,
      BillingStreet = '475 N Weaber St',
      BillingState = 'PA',
      BillingCity = 'Annville',
      BillingPostalCode = '17003',
      BillingCountry = 'United States',
      Division_Class__c = 'Scholastic Open',
      Phone = '5555555555',
      Website = 'https://www.candoris.com/',
      Facebook_URL__c = 'fb-test',
      Status__c = 'Active',
      Instagram_URL__c = 'ig-test',
      International_Information__c = 'Test international info',
      Snapchat_Username__c = '@testsnap',
      Division_Type__c = 'Color Guard',
      School_District_Name__c = 'Annville-Cleona School District',
      School_City__c = 'Annville',
      School_State__c = 'PA',
      School_Street__c = '520 S White Oak St',
      School_Postal_Code__c = '17003',
      School_Name__c = 'Annville-Cleona High School',
      Band_Director__c = testBandDir.Id,
      Twitter_URL__c = 'twitter-test'
    );
    insert groupAcct;

    String groupRespString =
      '{"pagination":{"record_total":1},"data":[{"id":123,"sf_id":"' +
      groupAcct.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', groupRespString, headers));

    Account circuitAcct = new Account(Name = 'Circuit', Circuit_Type__c = 'Circuit');
    insert circuitAcct;

    String orgRespString =
      '{"pagination":{"record_total":1},"data":[{"id":123,"sf_id":"' +
      groupAcct.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', orgRespString, headers));

    Season__c testSeason = new Season__c(
      Name = 'Test Season',
      Season_Type__c = 'Primary',
      Start_Date__c = Date.today(),
      End_Date__c = Date.today().addMonths(1)
    );
    insert testSeason;

    String seasonRespString =
      '{"pagination":{"record_total":1},"data":[{"id":10,"sf_id":"' +
      testSeason.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', seasonRespString, headers));

    Account_Relationship__c acctRel = new Account_Relationship__c(
      Account__c = groupAcct.Id,
      Related_Account__c = circuitAcct.Id,
      Type__c = 'Circuit',
      Status__c = 'Current',
      Circuit_Number__c = '1',
      Season__c = testSeason.Id
    );
    insert acctRel;

    String acctRelRespString =
      '{"pagination":{"record_total":1},"data":[{"id":1234,"sf_id":"' +
      acctRel.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', acctRelRespString, headers));

    Test.setMock(HttpCalloutMock.class, mockQueue);
    Test.stopTest();

    List<Wordpress_Import__c> imports = [
      SELECT Id, Endpoint__c, Status__c
      FROM Wordpress_Import__c
      WHERE Endpoint__c = 'groups'
    ];

    System.assertEquals('Completed', imports[0].Status__c);

    List<Account> groupResults = [
      SELECT
        Id,
        WP_Unit_Id__c,
        BillingStreet,
        BillingCity,
        BillingState,
        BillingPostalCode,
        BillingCountry,
        Website,
        Division_Class__c,
        Division_Subtype__c,
        Division_Type__c,
        Phone,
        Facebook_URL__c,
        Instagram_URL__c,
        Twitter_URL__c,
        Snapchat_Username__c,
        Status__c,
        International_Information__c,
        School_District_Name__c,
        School_City__c,
        School_State__c,
        School_Street__c,
        School_Postal_Code__c,
        School_Name__c,
        Band_Director__c,
        Last_Sync_Time__c
      FROM Account
      WHERE Id = :groupAcct.Id
      LIMIT 1
    ];

    System.assertEquals('123', groupResults[0].WP_Unit_Id__c);
    System.assertEquals(Date.today(), groupResults[0].Last_Sync_Time__c.date());
  }

  @isTest
  static void testUpdate() {
    Map<String, String> headers = new Map<String, String>{
      'Content-Type' => 'application/json; Charset=UTF-8'
    };

    HttpMockQueueContainer mockQueue = new HttpMockQueueContainer();

    Test.startTest();

    Id groupRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
      .get('Group')
      .getRecordTypeId();

    Contact testBandDir = new Contact(
      FirstName = 'Johnny',
      LastName = 'Test',
      Email = 'jtest@candoris.com',
      npe01__HomeEmail__c = 'jtest@candoris.com',
      npe01__Preferred_Email__c = 'Personal'
    );
    insert testBandDir;

    String contactRespString =
      '{"pagination":{"record_total":1},"data":[{"id":123,"sf_id":"' +
      testBandDir.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', contactRespString, headers));

    Account groupAcct = new Account(
      Name = 'Test Group Account',
      Short_Name__c = 'Test Group Account',
      RecordTypeId = groupRecordTypeId,
      BillingStreet = '475 N Weaber St',
      BillingState = 'PA',
      BillingCity = 'Annville',
      BillingPostalCode = '17003',
      BillingCountry = 'United States',
      Division_Class__c = 'Scholastic Open',
      Phone = '5555555555',
      Website = 'https://www.candoris.com/',
      Facebook_URL__c = 'fb-test',
      Status__c = 'Active',
      Instagram_URL__c = 'ig-test',
      International_Information__c = 'Test international info',
      Snapchat_Username__c = '@testsnap',
      Division_Type__c = 'Color Guard',
      School_District_Name__c = 'Annville-Cleona School District',
      School_City__c = 'Annville',
      School_State__c = 'PA',
      School_Street__c = '520 S White Oak St',
      School_Postal_Code__c = '17003',
      School_Name__c = 'Annville-Cleona High School',
      Band_Director__c = testBandDir.Id,
      Twitter_URL__c = 'twitter-test'
    );
    insert groupAcct;

    String groupRespString1 =
      '{"pagination":{"record_total":1},"data":[{"id":123,"sf_id":"' +
      groupAcct.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', groupRespString1, headers));

    groupAcct.Twitter_URL__c = 'new-twiiter-test';
    update groupAcct;

    String groupRespString2 =
      '{"pagination":{"record_total":1},"data":[{"id":123,"sf_id":"' +
      groupAcct.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', groupRespString2, headers));

    groupAcct.Division_Class__c = 'Independent Open';
    update groupAcct;

    String groupRespString3 =
      '{"pagination":{"record_total":1},"data":[{"id":123,"sf_id":"' +
      groupAcct.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', groupRespString3, headers));

    String groupRespString4 =
      '{"pagination":{"record_total":1},"data":[{"id":123,"sf_id":"' +
      groupAcct.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', groupRespString4, headers));

    String groupRespString5 =
      '{"pagination":{"record_total":1},"data":[{"id":123,"sf_id":"' +
      groupAcct.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', groupRespString5, headers));

    Test.setMock(HttpCalloutMock.class, mockQueue);
    Test.stopTest();

    List<Wordpress_Import__c> imports = [
      SELECT Id, Endpoint__c, Status__c
      FROM Wordpress_Import__c
      WHERE Endpoint__c = 'groups'
    ];

    System.assertEquals('Completed', imports[0].Status__c);

    List<Account> groupResults = [
      SELECT
        Id,
        WP_Unit_Id__c,
        BillingStreet,
        BillingCity,
        BillingState,
        BillingPostalCode,
        BillingCountry,
        Website,
        Division_Class__c,
        Division_Subtype__c,
        Division_Type__c,
        Phone,
        Facebook_URL__c,
        Instagram_URL__c,
        Twitter_URL__c,
        Snapchat_Username__c,
        Status__c,
        International_Information__c,
        School_District_Name__c,
        School_City__c,
        School_State__c,
        School_Street__c,
        School_Postal_Code__c,
        School_Name__c,
        Band_Director__c,
        Last_Sync_Time__c
      FROM Account
      WHERE Id = :groupAcct.Id
      LIMIT 1
    ];

    System.assertEquals('123', groupResults[0].WP_Unit_Id__c);
    System.assertEquals('Independent', groupResults[0].Division_Subtype__c);
    System.assertEquals(Date.today(), groupResults[0].Last_Sync_Time__c.date());
  }
}