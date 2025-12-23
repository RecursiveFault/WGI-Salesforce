@IsTest
private class WordpressGroupListTest {
  @TestSetup
  static void makeData() {
    WordpressTestHelper.createCustomSettings();
  }

  @IsTest
  static void testInsertProcessExportRecords() {
    Map<String, String> headers = new Map<String, String>{
      'Content-Type' => 'application/json; Charset=UTF-8'
    };
    HttpMockQueueContainer mockQueue = new HttpMockQueueContainer();
    List<WordpressGroup> groups = new List<WordpressGroup>();
    Id groupRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
      .get('Group')
      .getRecordTypeId();

    Id orgRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
      .get('Organization')
      .getRecordTypeId();

    Test.startTest();

    Season__c testSeason = new Season__c(
      Name = 'Test Season',
      Start_Date__c = Date.today(),
      End_Date__c = Date.today().addMonths(1)
    );
    insert testSeason;

    Contact testBandDirector = new Contact(
      FirstName = 'Band',
      LastName = 'Director',
      npe01__HomeEmail__c = 'banddirector@example.com',
      npe01__Preferred_Email__c = 'Personal',
      Wordpress_Id__c = '1000'
    );
    insert testBandDirector;

    String bandDirectorRespString =
      '{"pagination":{"record_total":1},"data":[{"id":1000,"sf_id":"' +
      testBandDirector.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', bandDirectorRespString, headers));

    Account existingGroup = new Account(
      Name = 'Existing Group',
      Short_Name__c = 'Existing Group',
      RecordTypeId = groupRecordTypeId,
      WP_Unit_Id__c = '101'
    );
    insert existingGroup;

    String groupRespString =
      '{"pagination":{"record_total":1},"data":[{"id":101,"sf_id":"' +
      existingGroup.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', groupRespString, headers));

    Account circuit1 = new Account(
      Name = 'Circuit 1',
      RecordTypeId = orgRecordTypeId,
      WP_Org_Id__c = '200',
      Circuit_Type__c = 'Circuit'
    );
    insert circuit1;

    String circuitRespString1 =
      '{"pagination":{"record_total":1},"data":[{"id":200,"sf_id":"' +
      circuit1.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', circuitRespString1, headers));

    Account circuit2 = new Account(
      Name = 'Circuit 2',
      RecordTypeId = orgRecordTypeId,
      WP_Org_Id__c = '201',
      Circuit_Type__c = 'Circuit'
    );
    insert circuit2;

    String circuitRespString2 =
      '{"pagination":{"record_total":1},"data":[{"id":201,"sf_id":"' +
      circuit2.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', circuitRespString2, headers));

    Account circuit3 = new Account(
      Name = 'Circuit 3',
      RecordTypeId = orgRecordTypeId,
      WP_Org_Id__c = '202',
      Circuit_Type__c = 'Circuit'
    );
    insert circuit3;

    String circuitRespString3 =
      '{"pagination":{"record_total":1},"data":[{"id":202,"sf_id":"' +
      circuit3.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', circuitRespString3, headers));

    WordpressGroup wg1 = new WordpressGroup();
    wg1.sf_id = null;
    wg1.fullname = 'Test Group 1';
    wg1.unitid = '100';
    wg1.city = 'Annville';
    wg1.zip = '17003';
    wg1.state = 'PA';
    wg1.country = 'US';
    wg1.school_bdn = 'Band Director';
    wg1.school_bde = 'banddirector@example.com';
    wg1.school_district_name = 'Testing School District';
    wg1.school_address = '123 Main St';
    wg1.school_city = 'Annville';
    wg1.school_state = 'PA';
    wg1.school_zip = '17003';
    wg1.school_phone = '5555555555';
    wg1.school_name = 'Testing HS';
    wg1.circuit_affiliation = '200,201,202';
    wg1.status = 'Active';
    wg1.facebookaddress = 'https://www.facebook.com/example';
    wg1.instagramhandle = 'https://www.instagram.com/example';
    wg1.snapchatusername = '@example';
    wg1.twitteraddress = 'https://www.twitter.com/example';
    wg1.website = 'https://www.example.com';
    wg1.internationalinformation = 'Test International Info';
    wg1.type = 'Color Guard';
    wg1.subtype = 'Independent';
    wg1.classname = 'Independent Open A';

    String groupRespString1 = '{"pagination":{"record_total":1},"data":[{"id":100,"sf_id":null,"message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', groupRespString1, headers));

    groups.add(wg1);

    WordpressPagination testPagination = new WordpressPagination();
    testPagination.record_limit = 1;
    testPagination.record_offset = 1;
    testPagination.record_total = 1;

    WordpressGroupList wol = new WordpressGroupList();
    wol.pagination = testPagination;
    wol.data = groups;

    wol.processExportRecords();

    List<Account_Relationship__c> acctRels = [
      SELECT Id, Account__c, Related_Account__c, Season__c, Status__c, Type__c, Circuit_Number__c
      FROM Account_Relationship__c
    ];

    for (Integer i = 0; i < acctRels.size(); i++) {
      String acctRelRespString =
        '{"pagination":{"record_total":1},"data":[{"id":200' +
        i +
        ',"sf_id":"' +
        acctRels.get(i).Id +
        '","message":""}]}';
      mockQueue.addResponseMock(new HttpMock(200, 'Complete', acctRelRespString, headers));
    }

    Test.setMock(HttpCalloutMock.class, mockQueue);
    Test.stopTest();

    List<Account> updatedGroups = [
      SELECT
        Id,
        Name,
        BillingStreet,
        BillingCity,
        BillingState,
        BillingPostalCode,
        BillingCountry,
        School_Street__c,
        School_City__c,
        School_State__c,
        School_Postal_Code__c,
        School_District_Name__c,
        School_Phone__c,
        Facebook_URL__c,
        Status__c,
        Instagram_URL__c,
        International_Information__c,
        Snapchat_Username__c,
        Twitter_URL__c,
        Website,
        Legacy_Full_Name__c,
        Division_Type__c,
        Division_Subtype__c,
        Division_Class__c,
        Band_Director__c,
        RecordTypeId,
        WP_Unit_Id__c,
        Short_Name__c,
        Last_Sync_Time__c
      FROM Account
    ];

    for (Account a : updatedGroups) {
      if (a.WP_Unit_Id__c == '100') {
        Integer circuitCount = 0;
        for (Account_Relationship__c acctRel : acctRels) {
          if (acctRel.Account__c == a.Id) {
            System.assertEquals('Current', acctRel.Status__c);
            System.assertEquals('Circuit', acctRel.Type__c);
            circuitCount++;
          }
        }
        System.assertEquals(circuitCount, 3);
        System.assertNotEquals(null, a.Id);
        System.assertEquals('Test Group 1', a.Short_Name__c);
        System.assertEquals(null, a.BillingStreet);
        System.assertEquals('Annville', a.BillingCity);
        System.assertEquals('PA', a.BillingState);
        System.assertEquals('17003', a.BillingPostalCode);
        System.assertEquals('United States', a.BillingCountry);
        System.assertEquals('123 Main St', a.School_Street__c);
        System.assertEquals('Annville', a.School_City__c);
        System.assertEquals('PA', a.School_State__c);
        System.assertEquals('17003', a.School_Postal_Code__c);
        System.assertEquals('Testing School District', a.School_District_Name__c);
        System.assertEquals('5555555555', a.School_Phone__c);
        System.assertEquals('https://www.facebook.com/example', a.Facebook_URL__c);
        System.assertEquals('Active', a.Status__c);
        System.assertEquals('https://www.instagram.com/example', a.Instagram_URL__c);
        System.assertEquals('Test International Info', a.International_Information__c);
        System.assertEquals('https://www.twitter.com/example', a.Twitter_URL__c);
        System.assertEquals('https://www.example.com', a.Website);
        System.assertEquals('Test Group 1', a.Legacy_Full_Name__c);
        System.assertEquals('Color Guard', a.Division_Type__c);
        System.assertEquals('Independent Open A', a.Division_Class__c);
        System.assertEquals(testBandDirector.Id, a.Band_Director__c);
        System.assertEquals(groupRecordTypeId, a.RecordTypeId);
        System.assertEquals(Date.today(), a.Last_Sync_Time__c.date());
      }
    }
  }

  @IsTest
  static void testUpdateProcessExportRecords() {
    Map<String, String> headers = new Map<String, String>{
      'Content-Type' => 'application/json; Charset=UTF-8'
    };
    HttpMockQueueContainer mockQueue = new HttpMockQueueContainer();
    List<WordpressGroup> groups = new List<WordpressGroup>();
    Id groupRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
      .get('Group')
      .getRecordTypeId();

    Id orgRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
      .get('Organization')
      .getRecordTypeId();

    Test.startTest();

    Season__c testSeason = new Season__c(
      Name = 'Test Season',
      Start_Date__c = Date.today(),
      End_Date__c = Date.today().addMonths(1)
    );
    insert testSeason;

    Account circuit1 = new Account(
      Name = 'Circuit 1',
      RecordTypeId = orgRecordTypeId,
      WP_Org_Id__c = '200',
      Circuit_Type__c = 'Circuit'
    );
    insert circuit1;

    String circuitRespString1 =
      '{"pagination":{"record_total":1},"data":[{"id":200,"sf_id":"' +
      circuit1.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', circuitRespString1, headers));

    Account circuit2 = new Account(
      Name = 'Circuit 2',
      RecordTypeId = orgRecordTypeId,
      WP_Org_Id__c = '201',
      Circuit_Type__c = 'Circuit'
    );
    insert circuit2;

    String circuitRespString2 =
      '{"pagination":{"record_total":1},"data":[{"id":201,"sf_id":"' +
      circuit2.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', circuitRespString2, headers));

    Account circuit3 = new Account(
      Name = 'Circuit 3',
      RecordTypeId = orgRecordTypeId,
      WP_Org_Id__c = '202',
      Circuit_Type__c = 'Circuit'
    );
    insert circuit3;

    String circuitRespString3 =
      '{"pagination":{"record_total":1},"data":[{"id":202,"sf_id":"' +
      circuit3.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', circuitRespString3, headers));

    Account existingGroup = new Account(
      Name = 'Test Group 1',
      Short_Name__c = 'Test Group 1',
      RecordTypeId = groupRecordTypeId,
      WP_Unit_Id__c = '100'
    );
    insert existingGroup;

    String existingGroupRespString =
      '{"pagination":{"record_total":1},"data":[{"id":100,"sf_id":"' +
      existingGroup.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', existingGroupRespString, headers));

    Account_Relationship__c acctRel1 = new Account_Relationship__c(
      Account__c = existingGroup.Id,
      Related_Account__c = circuit1.Id,
      Type__c = 'Circuit',
      Status__c = 'Current',
      Season__c = testSeason.Id
    );
    insert acctRel1;

    String acctRelRespString1 =
      '{"pagination":{"record_total":1},"data":[{"id":2000,"sf_id":"' +
      acctRel1.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', acctRelRespString1, headers));

    Account_Relationship__c acctRel2 = new Account_Relationship__c(
      Account__c = existingGroup.Id,
      Related_Account__c = circuit2.Id,
      Type__c = 'Circuit',
      Status__c = 'Current',
      Season__c = testSeason.Id
    );
    insert acctRel2;

    String acctRelRespString2 =
      '{"pagination":{"record_total":1},"data":[{"id":2001,"sf_id":"' +
      acctRel2.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', acctRelRespString2, headers));

    Account_Relationship__c acctRel3 = new Account_Relationship__c(
      Account__c = existingGroup.Id,
      Related_Account__c = circuit3.Id,
      Type__c = 'Circuit',
      Status__c = 'Current',
      Season__c = testSeason.Id
    );
    insert acctRel3;

    String acctRelRespString3 =
      '{"pagination":{"record_total":1},"data":[{"id":2002,"sf_id":"' +
      acctRel3.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', acctRelRespString3, headers));

    WordpressGroup wg1 = new WordpressGroup();
    wg1.sf_id = null;
    wg1.fullname = 'Test Group 1';
    wg1.unitid = '100';
    wg1.city = 'Annville';
    wg1.zip = '17003';
    wg1.state = 'PA';
    wg1.country = 'US';
    wg1.school_bdn = 'Band Director';
    wg1.school_bde = 'banddirector@example.com';
    wg1.school_district_name = 'Testing School District';
    wg1.school_address = '123 Main St';
    wg1.school_city = 'Annville';
    wg1.school_state = 'PA';
    wg1.school_zip = '17003';
    wg1.school_phone = '5555555555';
    wg1.school_name = 'Testing HS';
    wg1.circuit_affiliation = '200,201,';
    wg1.status = 'Active';
    wg1.facebookaddress = 'https://www.facebook.com/example';
    wg1.instagramhandle = 'https://www.instagram.com/example';
    wg1.snapchatusername = '@example';
    wg1.twitteraddress = 'https://www.twitter.com/example';
    wg1.website = 'https://www.example.com';
    wg1.internationalinformation = 'Test International Info';
    wg1.type = 'Color Guard';
    wg1.subtype = 'Independent';
    wg1.classname = 'Independent Open A';

    String groupRespString1 = '{"pagination":{"record_total":1},"data":[{"id":100,"sf_id":null,"message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', groupRespString1, headers));

    groups.add(wg1);

    WordpressPagination testPagination = new WordpressPagination();
    testPagination.record_limit = 1;
    testPagination.record_offset = 1;
    testPagination.record_total = 1;

    WordpressGroupList wol = new WordpressGroupList();
    wol.pagination = testPagination;
    wol.data = groups;

    wol.processExportRecords();

    List<Account_Relationship__c> acctRels = [
      SELECT Id, Account__c, Related_Account__c, Season__c, Status__c, Type__c, Circuit_Number__c
      FROM Account_Relationship__c
    ];

    for (Integer i = 0; i < acctRels.size(); i++) {
      String acctRelRespString =
        '{"pagination":{"record_total":1},"data":[{"id":200' +
        i +
        ',"sf_id":"' +
        acctRels.get(i).Id +
        '","message":""}]}';
      mockQueue.addResponseMock(new HttpMock(200, 'Complete', acctRelRespString, headers));
    }

    Test.setMock(HttpCalloutMock.class, mockQueue);
    Test.stopTest();

    List<Account> updatedGroups = [
      SELECT
        Id,
        Name,
        BillingStreet,
        BillingCity,
        BillingState,
        BillingPostalCode,
        BillingCountry,
        School_Street__c,
        School_City__c,
        School_State__c,
        School_Postal_Code__c,
        School_District_Name__c,
        School_Phone__c,
        Facebook_URL__c,
        Status__c,
        Instagram_URL__c,
        International_Information__c,
        Snapchat_Username__c,
        Twitter_URL__c,
        Website,
        Legacy_Full_Name__c,
        Division_Type__c,
        Division_Subtype__c,
        Division_Class__c,
        Band_Director__c,
        RecordTypeId,
        WP_Unit_Id__c,
        Short_Name__c,
        Last_Sync_Time__c
      FROM Account
    ];

    for (Account a : updatedGroups) {
      if (a.WP_Unit_Id__c == '100') {
        Integer circuitCount = 0;
        for (Account_Relationship__c acctRel : acctRels) {
          if (acctRel.Account__c == a.Id) {
            if (acctRel.Related_Account__c != circuit3.Id) {
              System.assertEquals('Current', acctRel.Status__c);
              System.assertEquals('Circuit', acctRel.Type__c);
            } else if (acctRel.Related_Account__c != circuit3.Id) {
              System.assertEquals('Former', acctRel.Status__c);
            }
            circuitCount++;
          }
        }
        System.assertEquals(circuitCount, 3);
        System.assertNotEquals(null, a.Id);
        System.assertEquals('Test Group 1', a.Short_Name__c);
        System.assertEquals(null, a.BillingStreet);
        System.assertEquals('Annville', a.BillingCity);
        System.assertEquals('PA', a.BillingState);
        System.assertEquals('17003', a.BillingPostalCode);
        System.assertEquals('United States', a.BillingCountry);
        System.assertEquals('123 Main St', a.School_Street__c);
        System.assertEquals('Annville', a.School_City__c);
        System.assertEquals('PA', a.School_State__c);
        System.assertEquals('17003', a.School_Postal_Code__c);
        System.assertEquals('Testing School District', a.School_District_Name__c);
        System.assertEquals('5555555555', a.School_Phone__c);
        System.assertEquals('https://www.facebook.com/example', a.Facebook_URL__c);
        System.assertEquals('Active', a.Status__c);
        System.assertEquals('https://www.instagram.com/example', a.Instagram_URL__c);
        System.assertEquals('Test International Info', a.International_Information__c);
        System.assertEquals('https://www.twitter.com/example', a.Twitter_URL__c);
        System.assertEquals('https://www.example.com', a.Website);
        System.assertEquals('Test Group 1', a.Legacy_Full_Name__c);
        System.assertEquals('Color Guard', a.Division_Type__c);
        System.assertEquals('Independent Open A', a.Division_Class__c);
        System.assertEquals(groupRecordTypeId, a.RecordTypeId);
        System.assertEquals(Date.today(), a.Last_Sync_Time__c.date());
      }
    }
  }

  @IsTest
  static void testNoCircuitProcessExportRecords() {
    Map<String, String> headers = new Map<String, String>{
      'Content-Type' => 'application/json; Charset=UTF-8'
    };
    HttpMockQueueContainer mockQueue = new HttpMockQueueContainer();
    List<WordpressGroup> groups = new List<WordpressGroup>();
    Id groupRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
      .get('Group')
      .getRecordTypeId();

    Id orgRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
      .get('Organization')
      .getRecordTypeId();

    Test.startTest();

    Season__c testSeason = new Season__c(
      Name = 'Test Season',
      Start_Date__c = Date.today(),
      End_Date__c = Date.today().addMonths(1)
    );
    insert testSeason;

    Contact testBandDirector = new Contact(
      FirstName = 'Band',
      LastName = 'Director',
      npe01__HomeEmail__c = 'banddirector@example.com',
      npe01__Preferred_Email__c = 'Personal',
      Wordpress_Id__c = '1000'
    );
    insert testBandDirector;

    String bandDirectorRespString =
      '{"pagination":{"record_total":1},"data":[{"id":1000,"sf_id":"' +
      testBandDirector.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', bandDirectorRespString, headers));

    Account circuit1 = new Account(
      Name = 'Circuit 1',
      RecordTypeId = orgRecordTypeId,
      WP_Org_Id__c = '200',
      Circuit_Type__c = 'Circuit'
    );
    insert circuit1;

    String circuitRespString1 =
      '{"pagination":{"record_total":1},"data":[{"id":200,"sf_id":"' +
      circuit1.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', circuitRespString1, headers));

    Account circuit2 = new Account(
      Name = 'Circuit 2',
      RecordTypeId = orgRecordTypeId,
      WP_Org_Id__c = '201',
      Circuit_Type__c = 'Circuit'
    );
    insert circuit2;

    String circuitRespString2 =
      '{"pagination":{"record_total":1},"data":[{"id":201,"sf_id":"' +
      circuit2.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', circuitRespString2, headers));

    Account circuit3 = new Account(
      Name = 'Circuit 3',
      RecordTypeId = orgRecordTypeId,
      WP_Org_Id__c = '202',
      Circuit_Type__c = 'Circuit'
    );
    insert circuit3;

    String circuitRespString3 =
      '{"pagination":{"record_total":1},"data":[{"id":202,"sf_id":"' +
      circuit3.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', circuitRespString3, headers));

    Account existingGroup = new Account(
      Name = 'Test Group 1',
      Short_Name__c = 'Test Group 1',
      RecordTypeId = groupRecordTypeId,
      WP_Unit_Id__c = '100'
    );
    insert existingGroup;

    String existingGroupRespString =
      '{"pagination":{"record_total":1},"data":[{"id":100,"sf_id":"' +
      existingGroup.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', existingGroupRespString, headers));

    Account_Relationship__c acctRel1 = new Account_Relationship__c(
      Account__c = existingGroup.Id,
      Related_Account__c = circuit1.Id,
      Type__c = 'Circuit',
      Status__c = 'Current',
      Season__c = testSeason.Id
    );
    insert acctRel1;

    String acctRelRespString1 =
      '{"pagination":{"record_total":1},"data":[{"id":2000,"sf_id":"' +
      acctRel1.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', acctRelRespString1, headers));

    String acctReciprocalRelRespString1 =
      '{"pagination":{"record_total":1},"data":[{"id":2005,"sf_id":' +
      null +
      ',"message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', acctReciprocalRelRespString1, headers));

    Account_Relationship__c acctRel2 = new Account_Relationship__c(
      Account__c = existingGroup.Id,
      Related_Account__c = circuit2.Id,
      Type__c = 'Circuit',
      Status__c = 'Current',
      Season__c = testSeason.Id
    );
    insert acctRel2;

    String acctRelRespString2 =
      '{"pagination":{"record_total":1},"data":[{"id":2001,"sf_id":"' +
      acctRel2.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', acctRelRespString2, headers));

    String acctReciprocalRelRespString2 =
      '{"pagination":{"record_total":1},"data":[{"id":2006,"sf_id":' +
      null +
      ',"message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', acctReciprocalRelRespString2, headers));

    WordpressGroup wg1 = new WordpressGroup();
    wg1.sf_id = existingGroup.Id;
    wg1.fullname = 'Test Group 1';
    wg1.unitid = '100';
    wg1.city = 'Annville';
    wg1.zip = '17003';
    wg1.state = 'PA';
    wg1.country = 'US';
    wg1.school_bdn = 'Band Director';
    wg1.school_bde = 'banddirector@example.com';
    wg1.school_district_name = 'Testing School District';
    wg1.school_address = '123 Main St';
    wg1.school_city = 'Annville';
    wg1.school_state = 'PA';
    wg1.school_zip = '17003';
    wg1.school_phone = '5555555555';
    wg1.school_name = 'Testing HS';
    wg1.circuit_affiliation = ',,';
    wg1.status = 'Active';
    wg1.facebookaddress = 'https://www.facebook.com/example';
    wg1.instagramhandle = 'https://www.instagram.com/example';
    wg1.snapchatusername = '@example';
    wg1.twitteraddress = 'https://www.twitter.com/example';
    wg1.website = 'https://www.example.com';
    wg1.internationalinformation = 'Test International Info';
    wg1.type = 'Color Guard';
    wg1.subtype = 'Independent';
    wg1.classname = 'Independent Open A';

    String groupRespString1 =
      '{"pagination":{"record_total":1},"data":[{"id":100,"sf_id":"' +
      existingGroup.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', groupRespString1, headers));

    groups.add(wg1);

    WordpressPagination testPagination = new WordpressPagination();
    testPagination.record_limit = 1;
    testPagination.record_offset = 1;
    testPagination.record_total = 1;

    WordpressGroupList wol = new WordpressGroupList();
    wol.pagination = testPagination;
    wol.data = groups;

    wol.processExportRecords();

    List<Account_Relationship__c> acctRels = [
      SELECT Id, Account__c, Related_Account__c, Season__c, Status__c, Type__c, Circuit_Number__c
      FROM Account_Relationship__c
    ];

    Test.setMock(HttpCalloutMock.class, mockQueue);
    Test.stopTest();

    List<Account> updatedGroups = [
      SELECT
        Id,
        Name,
        BillingStreet,
        BillingCity,
        BillingState,
        BillingPostalCode,
        BillingCountry,
        School_Street__c,
        School_City__c,
        School_State__c,
        School_Postal_Code__c,
        School_District_Name__c,
        School_Phone__c,
        Facebook_URL__c,
        Status__c,
        Instagram_URL__c,
        International_Information__c,
        Snapchat_Username__c,
        Twitter_URL__c,
        Website,
        Legacy_Full_Name__c,
        Division_Type__c,
        Division_Subtype__c,
        Division_Class__c,
        Band_Director__c,
        RecordTypeId,
        WP_Unit_Id__c,
        Short_Name__c,
        Last_Sync_Time__c
      FROM Account
    ];

    for (Account a : updatedGroups) {
      if (a.WP_Unit_Id__c == '100') {
        Integer circuitCount = 0;
        for (Account_Relationship__c acctRel : acctRels) {
          if (acctRel.Account__c == a.Id) {
            System.assertEquals('Former', acctRel.Status__c);
            System.assertEquals('Circuit', acctRel.Type__c);
            circuitCount++;
          }
        }
        System.assertEquals(circuitCount, 2);
        System.assertNotEquals(null, a.Id);
        System.assertEquals('Test Group 1', a.Short_Name__c);
        System.assertEquals(null, a.BillingStreet);
        System.assertEquals('Annville', a.BillingCity);
        System.assertEquals('PA', a.BillingState);
        System.assertEquals('17003', a.BillingPostalCode);
        System.assertEquals('United States', a.BillingCountry);
        System.assertEquals('123 Main St', a.School_Street__c);
        System.assertEquals('Annville', a.School_City__c);
        System.assertEquals('PA', a.School_State__c);
        System.assertEquals('17003', a.School_Postal_Code__c);
        System.assertEquals('Testing School District', a.School_District_Name__c);
        System.assertEquals('5555555555', a.School_Phone__c);
        System.assertEquals('https://www.facebook.com/example', a.Facebook_URL__c);
        System.assertEquals('Active', a.Status__c);
        System.assertEquals('https://www.instagram.com/example', a.Instagram_URL__c);
        System.assertEquals('Test International Info', a.International_Information__c);
        System.assertEquals('https://www.twitter.com/example', a.Twitter_URL__c);
        System.assertEquals('https://www.example.com', a.Website);
        System.assertEquals('Test Group 1', a.Legacy_Full_Name__c);
        System.assertEquals('Color Guard', a.Division_Type__c);
        System.assertEquals('Independent Open A', a.Division_Class__c);
        System.assertEquals(testBandDirector.Id, a.Band_Director__c);
        System.assertEquals(groupRecordTypeId, a.RecordTypeId);
        System.assertEquals(Date.today(), a.Last_Sync_Time__c.date());
      }
    }
  }
}