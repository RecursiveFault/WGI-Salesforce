@isTest
private class AccountRelationshipServiceTest {
  @TestSetup
  static void makeData() {
    WordpressTestHelper.createCustomSettings();
  }

  @isTest
  static void testInsert() {
    Map<String, String> headers = new Map<String, String>{
      'Content-Type' => 'application/json; Charset=UTF-8'
    };
    HttpMockQueueContainer mockQueue = new HttpMockQueueContainer();

    Test.startTest();

    List<RecordType> recordTypes = [
      SELECT Id, Name
      FROM RecordType
      WHERE Name IN ('Group', 'Organization')
    ];

    Id groupRecordTypeId;
    Id orgRecordTypeId;
    for (RecordType t : recordTypes) {
      if (t.Name == 'Group') {
        groupRecordTypeId = t.Id;
      } else {
        orgRecordTypeId = t.Id;
      }
    }

    Season__c testSeason = new Season__c(
      Name = 'Test Season',
      Start_Date__c = Date.today().addMonths(-1),
      End_Date__c = Date.today().addMonths(2)
    );
    insert testSeason;

    Account acct1 = new Account();
    acct1.Name = 'Test 1';
    acct1.Short_Name__c = 'Test 1';
    acct1.RecordTypeId = groupRecordTypeId;
    acct1.WP_Unit_Id__c = '789';
    insert acct1;

    String groupRespString =
      '{"pagination":{"record_total":1},"data":[{"id":789,"sf_id":"' +
      acct1.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', groupRespString, headers));
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', groupRespString, headers));

    Account acct2 = new Account();
    acct2.Name = 'Test 2';
    acct2.Circuit_Type__c = 'Circuit';
    acct2.RecordTypeId = orgRecordTypeId;
    acct2.WP_Org_Id__c = '456';
    insert acct2;

    String orgRespString =
      '{"pagination":{"record_total":1},"data":[{"id":456,"sf_id":"' +
      acct2.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', orgRespString, headers));

    Account_Relationship__c rel = new Account_Relationship__c();
    rel.Account__c = acct1.Id;
    rel.Related_Account__c = acct2.Id;
    rel.Status__c = 'Current';
    rel.Type__c = 'Circuit';
    rel.Start_Date__c = Date.today();
    rel.Season__c = testSeason.Id;
    insert rel;

    String acctRelRespString =
      '{"pagination":{"record_total":1},"data":[{"id":111,"sf_id":"' +
      rel.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', acctRelRespString, headers));
    Test.setMock(HttpCalloutMock.class, mockQueue);

    List<Account_Relationship__c> rels = [
      SELECT Id, Account__c, Related_Account__c, Status__c, Type__c
      FROM Account_Relationship__c
    ];
    System.assertEquals(2, rels.size());

    Test.stopTest();
  }

  @isTest
  static void testUpdate() {
    Map<String, String> headers = new Map<String, String>{
      'Content-Type' => 'application/json; Charset=UTF-8'
    };
    HttpMockQueueContainer mockQueue = new HttpMockQueueContainer();

    List<RecordType> recordTypes = [
      SELECT Id, Name
      FROM RecordType
      WHERE Name IN ('Group', 'Organization')
    ];

    Id groupRecordTypeId;
    Id orgRecordTypeId;
    for (RecordType t : recordTypes) {
      if (t.Name == 'Group') {
        groupRecordTypeId = t.Id;
      } else {
        orgRecordTypeId = t.Id;
      }
    }

    Account acct1 = new Account();
    acct1.Name = 'Test 1';
    acct1.Short_Name__c = 'Test 1';
    acct1.RecordTypeId = groupRecordTypeId;
    acct1.WP_Unit_Id__c = '789';
    insert acct1;

    String groupRespString =
      '{"pagination":{"record_total":1},"data":[{"id":789,"sf_id":"' +
      acct1.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', groupRespString, headers));

    Account acct2 = new Account();
    acct2.Name = 'Test 2';
    acct2.RecordTypeId = orgRecordTypeId;
    acct2.WP_Org_Id__c = '456';
    insert acct2;

    String orgRespString =
      '{"pagination":{"record_total":1},"data":[{"id":456,"sf_id":"' +
      acct2.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', orgRespString, headers));

    String groupRespString2 =
      '{"pagination":{"record_total":1},"data":[{"id":789,"sf_id":"' +
      acct1.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', groupRespString2, headers));

    Account_Relationship__c rel = new Account_Relationship__c();
    rel.Account__c = acct1.Id;
    rel.Related_Account__c = acct2.Id;
    rel.Status__c = 'Current';
    rel.Type__c = 'Partner';
    rel.Start_Date__c = Date.today();
    insert rel;

    Test.startTest();

    rel.Status__c = 'Former';
    update rel;

    List<Account_Relationship__c> rels = [
      SELECT Id, Account__c, Related_Account__c, Status__c, Type__c
      FROM Account_Relationship__c
    ];
    System.assertEquals(2, rels.size());
    for (Account_Relationship__c r : rels) {
      System.assertEquals('Former', r.Status__c);
    }

    rel.Related_Account__c = null;
    update rel;
    rels = [
      SELECT Id, Account__c, Related_Account__c, Status__c, Type__c
      FROM Account_Relationship__c
    ];
    System.assertEquals(0, rels.size());

    Test.setMock(HttpCalloutMock.class, mockQueue);
    Test.stopTest();
  }

  @isTest
  static void testDelete() {
    Map<String, String> headers = new Map<String, String>{
      'Content-Type' => 'application/json; Charset=UTF-8'
    };
    HttpMockQueueContainer mockQueue = new HttpMockQueueContainer();

    List<RecordType> recordTypes = [
      SELECT Id, Name
      FROM RecordType
      WHERE Name IN ('Group', 'Organization')
    ];

    Id groupRecordTypeId;
    Id orgRecordTypeId;
    for (RecordType t : recordTypes) {
      if (t.Name == 'Group') {
        groupRecordTypeId = t.Id;
      } else {
        orgRecordTypeId = t.Id;
      }
    }

    Account acct1 = new Account();
    acct1.Name = 'Test 1';
    acct1.Short_Name__c = 'Test 1';
    acct1.RecordTypeId = groupRecordTypeId;
    acct1.WP_Unit_Id__c = '789';
    insert acct1;

    String groupRespString =
      '{"pagination":{"record_total":1},"data":[{"id":789,"sf_id":"' +
      acct1.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', groupRespString, headers));

    Account acct2 = new Account();
    acct2.Name = 'Test 2';
    acct2.Circuit_Type__c = 'Circuit';
    acct2.RecordTypeId = orgRecordTypeId;
    acct2.WP_Org_Id__c = '456';
    insert acct2;

    String orgRespString =
      '{"pagination":{"record_total":1},"data":[{"id":456,"sf_id":"' +
      acct2.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', orgRespString, headers));

    Account_Relationship__c rel = new Account_Relationship__c();
    rel.Account__c = acct1.Id;
    rel.Related_Account__c = acct2.Id;
    rel.Status__c = 'Current';
    rel.Type__c = 'Partner';
    rel.Start_Date__c = Date.today();
    insert rel;

    Test.startTest();

    delete rel;
    List<Account_Relationship__c> rels = [
      SELECT Id, Account__c, Related_Account__c, Status__c, Type__c
      FROM Account_Relationship__c
    ];
    System.assertEquals(0, rels.size());

    Test.setMock(HttpCalloutMock.class, mockQueue);
    Test.stopTest();
  }

  @isTest
  static void testvalidateCircuitListOnInsert() {
    Map<String, String> headers = new Map<String, String>{
      'Content-Type' => 'application/json; Charset=UTF-8'
    };
    HttpMockQueueContainer mockQueue = new HttpMockQueueContainer();

    Id groupRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName()
      .get('Group')
      .getRecordTypeId();

    Id orgRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName()
      .get('Organization')
      .getRecordTypeId();

    Account acct1 = new Account();
    acct1.Name = 'Group';
    acct1.Short_Name__c = 'Group';
    acct1.RecordTypeId = groupRecordTypeId;
    acct1.WP_Unit_Id__c = '1234';
    insert acct1;

    String groupRespString =
      '{"pagination":{"record_total":1},"data":[{"id":1234,"sf_id":"' +
      acct1.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', groupRespString, headers));

    Account acct2 = new Account();
    acct2.Name = 'Circuit 1';
    acct2.RecordTypeId = orgRecordTypeId;
    acct2.Circuit_Type__c = 'Circuit';
    acct2.WP_Org_Id__c = '4567';
    insert acct2;

    String orgRespString1 =
      '{"pagination":{"record_total":1},"data":[{"id":4567,"sf_id":"' +
      acct2.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', orgRespString1, headers));

    Account acct3 = new Account();
    acct3.Name = 'Circuit 2';
    acct3.RecordTypeId = orgRecordTypeId;
    acct3.Circuit_Type__c = 'Circuit';
    acct3.WP_Org_Id__c = '897';
    insert acct3;

    String orgRespString2 =
      '{"pagination":{"record_total":1},"data":[{"id":897,"sf_id":"' +
      acct3.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', orgRespString2, headers));

    Season__c s = new Season__c();
    s.Name = 'Season 1';
    s.Start_Date__c = Date.today().addMonths(-1);
    s.End_Date__c = Date.today().addMonths(2);
    insert s;

    Test.startTest();

    Account_Relationship__c rel1 = new Account_Relationship__c();
    rel1.Account__c = acct1.Id;
    rel1.Related_Account__c = acct2.Id;
    rel1.Status__c = 'Current';
    rel1.Type__c = 'Circuit';
    rel1.Season__c = s.Id;
    rel1.Start_Date__c = Date.today();
    insert rel1;

    String acctRelRespString1 =
      '{"pagination":{"record_total":1},"data":[{"id":111,"sf_id":"' +
      rel1.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', acctRelRespString1, headers));

    Account_Relationship__c rel2 = new Account_Relationship__c();
    rel2.Account__c = acct1.Id;
    rel2.Related_Account__c = acct3.Id;
    rel2.Status__c = 'Current';
    rel2.Type__c = 'Circuit';
    rel2.Season__c = s.Id;
    rel2.Start_Date__c = Date.today();
    insert rel2;

    String acctRelRespString2 =
      '{"pagination":{"record_total":1},"data":[{"id":112,"sf_id":"' +
      rel2.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', acctRelRespString2, headers));

    Test.setMock(HttpCalloutMock.class, mockQueue);

    List<Account_Relationship__c> rels = [
      SELECT Id, Account__c, Related_Account__c, Status__c, Type__c, Circuit_Number__c
      FROM Account_Relationship__c
      WHERE Account__c = :acct1.Id
    ];
    System.assertEquals(2, rels.size());
    System.assertNotEquals(rels[0].Circuit_Number__c, rels[1].Circuit_Number__c);

    Test.stopTest();
  }

  @isTest
  static void testValidateCircuitListOnUpdate() {
    Map<String, String> headers = new Map<String, String>{
      'Content-Type' => 'application/json; Charset=UTF-8'
    };
    HttpMockQueueContainer mockQueue = new HttpMockQueueContainer();

    Id groupRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName()
      .get('Group')
      .getRecordTypeId();

    Id orgRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName()
      .get('Organization')
      .getRecordTypeId();

    Account acct1 = new Account();
    acct1.Name = 'Group';
    acct1.Short_Name__c = 'Group';
    acct1.RecordTypeId = groupRecordTypeId;
    acct1.WP_Unit_Id__c = '1234';
    insert acct1;

    String groupRespString =
      '{"pagination":{"record_total":1},"data":[{"id":1234,"sf_id":"' +
      acct1.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', groupRespString, headers));

    Account acct2 = new Account();
    acct2.Name = 'Circuit 1';
    acct2.RecordTypeId = orgRecordTypeId;
    acct2.Circuit_Type__c = 'Circuit';
    acct2.WP_Org_Id__c = '4567';
    insert acct2;

    String orgRespString1 =
      '{"pagination":{"record_total":1},"data":[{"id":4567,"sf_id":"' +
      acct2.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', orgRespString1, headers));

    Account acct3 = new Account();
    acct3.Name = 'Circuit 2';
    acct3.RecordTypeId = orgRecordTypeId;
    acct3.Circuit_Type__c = 'Circuit';
    acct3.WP_Org_Id__c = '897';
    insert acct3;

    String orgRespString2 =
      '{"pagination":{"record_total":1},"data":[{"id":897,"sf_id":"' +
      acct3.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', orgRespString2, headers));

    Account acct4 = new Account();
    acct4.Name = 'Circuit 3';
    acct4.RecordTypeId = orgRecordTypeId;
    acct4.Circuit_Type__c = 'Circuit';
    acct4.WP_Org_Id__c = '159';
    insert acct4;

    String orgRespString3 =
      '{"pagination":{"record_total":1},"data":[{"id":159,"sf_id":"' +
      acct4.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', orgRespString3, headers));

    Season__c s = new Season__c();
    s.Name = 'Season 1';
    s.Start_Date__c = Date.today().addMonths(-1);
    s.End_Date__c = Date.today().addMonths(2);
    insert s;

    Account_Relationship__c rel1 = new Account_Relationship__c();
    rel1.Account__c = acct1.Id;
    rel1.Related_Account__c = acct2.Id;
    rel1.Status__c = 'Current';
    rel1.Season__c = s.Id;
    rel1.Start_Date__c = Date.today();
    insert rel1;

    String acctRelRespString1 =
      '{"pagination":{"record_total":1},"data":[{"id":111,"sf_id":"' +
      rel1.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', acctRelRespString1, headers));

    Account_Relationship__c rel2 = new Account_Relationship__c();
    rel2.Account__c = acct1.Id;
    rel2.Related_Account__c = acct3.Id;
    rel2.Status__c = 'Current';
    rel2.Start_Date__c = Date.today();
    insert rel2;

    String acctRelRespString2 =
      '{"pagination":{"record_total":1},"data":[{"id":112,"sf_id":"' +
      rel2.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', acctRelRespString2, headers));

    Account_Relationship__c rel3 = new Account_Relationship__c();
    rel3.Account__c = acct1.Id;
    rel3.Related_Account__c = acct4.Id;
    rel3.Type__c = 'Circuit';
    rel3.Status__c = 'Current';
    rel3.Season__c = s.Id;
    rel3.Start_Date__c = Date.today();
    insert rel3;

    String acctRelRespString3 =
      '{"pagination":{"record_total":1},"data":[{"id":113,"sf_id":"' +
      rel3.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', acctRelRespString3, headers));

    Test.startTest();

    rel1.Type__c = 'Circuit';
    update rel1;

    acctRelRespString1 =
      '{"pagination":{"record_total":1},"data":[{"id":111,"sf_id":"' +
      rel1.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', acctRelRespString1, headers));

    rel2.Type__c = 'Circuit';
    rel2.Season__c = s.Id;
    update rel2;

    acctRelRespString2 =
      '{"pagination":{"record_total":1},"data":[{"id":112,"sf_id":"' +
      rel2.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', acctRelRespString2, headers));

    Test.setMock(HttpCalloutMock.class, mockQueue);

    List<Account_Relationship__c> rels = [
      SELECT Id, Account__c, Related_Account__c, Status__c, Type__c, Circuit_Number__c
      FROM Account_Relationship__c
      WHERE Account__c = :acct1.Id
    ];
    System.assertEquals(3, rels.size());
    System.assertNotEquals(rels[0].Circuit_Number__c, rels[1].Circuit_Number__c);
    System.assertNotEquals(rels[0].Circuit_Number__c, rels[2].Circuit_Number__c);
    System.assertNotEquals(rels[1].Circuit_Number__c, rels[2].Circuit_Number__c);

    Test.stopTest();
  }

  @isTest
  static void testvalidateCircuitListOnDelete() {
    WordpressTestHelper.turnOffIntegration();

    Id groupRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName()
      .get('Group')
      .getRecordTypeId();

    Id orgRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName()
      .get('Organization')
      .getRecordTypeId();

    Account acct1 = new Account();
    acct1.Name = 'Group';
    acct1.Short_Name__c = 'Group';
    acct1.RecordTypeId = groupRecordTypeId;
    acct1.WP_Unit_Id__c = '1234';
    insert acct1;

    Account acct2 = new Account();
    acct2.Name = 'Circuit 1';
    acct2.RecordTypeId = orgRecordTypeId;
    acct2.Circuit_Type__c = 'Circuit';
    acct2.WP_Org_Id__c = '4567';
    insert acct2;

    Account acct3 = new Account();
    acct3.Name = 'Circuit 2';
    acct3.RecordTypeId = orgRecordTypeId;
    acct3.Circuit_Type__c = 'Circuit';
    acct3.WP_Org_Id__c = '897';
    insert acct3;

    Season__c s = new Season__c();
    s.Name = 'Season 1';
    s.Start_Date__c = Date.today().addMonths(-1);
    s.End_Date__c = Date.today().addMonths(2);
    insert s;

    Account_Relationship__c rel1 = new Account_Relationship__c();
    rel1.Account__c = acct1.Id;
    rel1.Related_Account__c = acct2.Id;
    rel1.Status__c = 'Current';
    rel1.Type__c = 'Circuit';
    rel1.Season__c = s.Id;
    rel1.Start_Date__c = Date.today();
    rel1.Circuit_Number__c = '2';
    insert rel1;

    Account_Relationship__c rel2 = new Account_Relationship__c();
    rel2.Account__c = acct1.Id;
    rel2.Related_Account__c = acct3.Id;
    rel2.Status__c = 'Current';
    rel2.Type__c = 'Circuit';
    rel2.Season__c = s.Id;
    rel2.Start_Date__c = Date.today();
    rel2.Circuit_Number__c = '1';
    insert rel2;

    Test.startTest();

    List<Account_Relationship__c> rels = [
      SELECT Id
      FROM Account_Relationship__c
      WHERE Account__c = :acct1.Id
    ];

    System.assertEquals(2, rels.size());

    delete rel2;

    Test.stopTest();

    rels = [
      SELECT Id, Account__c, Related_Account__c, Status__c, Type__c, Circuit_Number__c
      FROM Account_Relationship__c
      WHERE Account__c = :acct1.Id
    ];

    System.assertEquals(1, rels.size());
  }
}