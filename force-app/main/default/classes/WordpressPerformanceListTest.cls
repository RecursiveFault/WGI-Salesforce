@IsTest
private class WordpressPerformanceListTest {
  @TestSetup
  static void setupTestData() {
    WordpressTestHelper.createCustomSettings();
  }

  @IsTest
  static void testProcessExportRecords() {
    Map<String, String> headers = new Map<String, String>{
      'Content-Type' => 'application/json; Charset=UTF-8'
    };
    HttpMockQueueContainer mockQueue = new HttpMockQueueContainer();
    List<WordpressPerformance> performances = new List<WordpressPerformance>();
    Id groupRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
      .get('Group')
      .getRecordTypeId();

    Test.startTest();

    Season__c testSeason = new Season__c(
      Name = 'Test Season',
      Start_Date__c = Date.today(),
      End_Date__c = Date.today().addMonths(1)
    );
    insert testSeason;

    Event__c testEvent = new Event__c(
      Name = 'Test Event',
      Season__c = testSeason.Id,
      Status__c = 'Active',
      Wordpress_Id__c = '3000'
    );
    insert testEvent;

    String eventRespString =
      '{"pagination":{"record_total":1},"data":[{"id":3000,"sf_id":"' +
      testEvent.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', eventRespString, headers));

    Show__c testShow1 = new Show__c(
      Name = 'Test Show 1',
      Show_Date__c = Date.today(),
      Event__c = testEvent.Id,
      Wordpress_Id__c = '3500'
    );
    insert testShow1;

    String showRespString1 =
      '{"pagination":{"record_total":1},"data":[{"id":3500,"sf_id":"' +
      testShow1.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', showRespString1, headers));

    Show__c testShow2 = new Show__c(
      Name = 'Test Show 2',
      Show_Date__c = Date.today().addDays(7),
      Event__c = testEvent.Id,
      Wordpress_Id__c = '4500'
    );
    insert testShow2;

    String showRespString2 =
      '{"pagination":{"record_total":1},"data":[{"id":4500,"sf_id":"' +
      testShow2.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', showRespString2, headers));

    Account testIndependentGroupAcct = new Account(
      Name = 'Test Group Account',
      Division_Type__c = 'Color Guard',
      Division_Class__c = 'Independent Open',
      RecordTypeId = groupRecordTypeId,
      WP_Unit_Id__c = '789'
    );
    insert testIndependentGroupAcct;

    String groupRespString =
      '{"pagination":{"record_total":1},"data":[{"id":789,"sf_id":"' +
      testIndependentGroupAcct.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', groupRespString, headers));

    Group_Season__c testGroupSeason = new Group_Season__c(
      Name = 'Test Group Season',
      Season__c = testSeason.Id,
      Group__c = testIndependentGroupAcct.Id,
      Division_Type__c = 'Color Guard',
      Division_Class__c = 'Independent Open',
      Wordpress_Id__c = testSeason.Id + '_Group_789'
    );
    insert testGroupSeason;

    String groupSeasonRespString =
      '{"pagination":{"record_total":1},"data":[{"id":789,"sf_id":"' +
      testGroupSeason.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', groupSeasonRespString, headers));

    Group_Season_Show__c testGroupSeasonShow1 = new Group_Season_Show__c(
      Show__c = testShow1.Id,
      Group_Season__c = testGroupSeason.Id,
      Postmark_Date__c = Datetime.now()
    );
    // This insert will create a blank performance.
    insert testGroupSeasonShow1;

    String groupSeasonShowRespString1 =
      '{"pagination":{"record_total":1},"data":[{"id":852,"sf_id":"' +
      testGroupSeasonShow1.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', groupSeasonShowRespString1, headers));

    Group_Season_Show__c testGroupSeasonShow2 = new Group_Season_Show__c(
      Show__c = testShow2.Id,
      Group_Season__c = testGroupSeason.Id,
      Postmark_Date__c = Datetime.now()
    );
    // This insert will create a blank performance.
    insert testGroupSeasonShow2;

    String groupSeasonShowRespString2 =
      '{"pagination":{"record_total":1},"data":[{"id":853,"sf_id":"' +
      testGroupSeasonShow2.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', groupSeasonShowRespString2, headers));

    String groupSeasonShowRespString3 =
      '{"pagination":{"record_total":1},"data":[{"id":853,"sf_id":"' +
      testGroupSeasonShow2.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', groupSeasonShowRespString3, headers));

    WordpressPerformance wpp = new WordpressPerformance();
    wpp.id = '741';
    wpp.sf_id = '';
    wpp.unitid = '789';
    wpp.music_status = 'Active';
    wpp.music_year = String.valueOf(Date.today().year());
    wpp.type = 'songs';
    wpp.music_show_title = 'Test Show Title 1';

    performances.add(wpp);

    WordpressPagination testPagination = new WordpressPagination();
    testPagination.record_limit = 1;
    testPagination.record_offset = 0;
    testPagination.record_total = 1;

    WordpressPerformanceList wol = new WordpressPerformanceList();
    wol.pagination = testPagination;
    wol.data = performances;

    wol.processExportRecords();

    Test.setMock(HttpCalloutMock.class, mockQueue);
    Test.stopTest();

    List<Performance__c> performanceResults = [
      SELECT
        Id,
        Group_Season__c,
        Locked__c,
        Show_Title__c,
        Status__c,
        Type__c,
        Wordpress_Id__c,
        Last_Sync_Time__c
      FROM Performance__c
    ];

    System.debug('performanceResults: ' + performanceResults);
    System.assertEquals(2, performanceResults.size());
    System.assertEquals(performanceResults[0].Show_Title__c, performanceResults[1].Show_Title__c);
    System.assertEquals(performanceResults[0].Status__c, performanceResults[1].Status__c);
    System.assertEquals(performanceResults[0].Type__c, performanceResults[1].Type__c);
    System.assertEquals(
      performanceResults[0].Wordpress_Id__c,
      performanceResults[1].Wordpress_Id__c
    );
    System.assertEquals(
      performanceResults[0].Group_Season__c,
      performanceResults[1].Group_Season__c
    );

    List<Group_Season_Show__c> groupSeasonShowResults = [
      SELECT
        Id,
        Show__c,
        Group_Season__c,
        Postmark_Date__c,
        Plus_Pass__c,
        No_Show__c,
        Status__c,
        Participation_Type__c,
        Performance__c,
        Wordpress_Id__c,
        Last_Sync_Time__c
      FROM Group_Season_Show__c
    ];

    System.assertEquals(2, groupSeasonShowResults.size());
    System.assertNotEquals(null, groupSeasonShowResults[0].Performance__c);
    System.assertNotEquals(null, groupSeasonShowResults[1].Performance__c);
    System.assertNotEquals(
      groupSeasonShowResults[0].Performance__c,
      groupSeasonShowResults[1].Performance__c
    );
  }
}