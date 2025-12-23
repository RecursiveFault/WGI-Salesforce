@IsTest
private class WordpressTitleListTest {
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
    List<WordpressTitle> titles = new List<WordpressTitle>();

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

    String eventRespString1 =
      '{"pagination":{"record_total":1},"data":[{"id":3000,"sf_id":"' +
      testEvent.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', eventRespString1, headers));

    Show__c testShow = new Show__c(
      Name = 'Test Show',
      Show_Date__c = Date.today(),
      Event__c = testEvent.Id,
      Wordpress_Id__c = '3500'
    );
    insert testShow;

    String showRespString1 =
      '{"pagination":{"record_total":1},"data":[{"id":3500,"sf_id":"' +
      testShow.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', showRespString1, headers));

    Account testIndependentGroupAcct = new Account(
      Name = 'Test Group Account',
      Division_Type__c = 'Color Guard',
      Division_Class__c = 'Independent Open',
      RecordTypeId = groupRecordTypeId,
      WP_Unit_Id__c = '789'
    );
    insert testIndependentGroupAcct;

    String groupRespString1 =
      '{"pagination":{"record_total":1},"data":[{"id":789,"sf_id":"' +
      testIndependentGroupAcct.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', groupRespString1, headers));

    Group_Season__c testGroupSeason = new Group_Season__c(
      Name = 'Test Group Season',
      Season__c = testSeason.Id,
      Group__c = testIndependentGroupAcct.Id,
      Division_Type__c = 'Color Guard',
      Division_Class__c = 'Independent Open',
      Wordpress_Id__c = testSeason.Id + '_Group_789'
    );
    insert testGroupSeason;

    String groupSeasonRespString1 =
      '{"pagination":{"record_total":1},"data":[{"id":789,"sf_id":"' +
      testGroupSeason.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', groupSeasonRespString1, headers));

    Performance__c testPerformance = new Performance__c(
      Group_Season__c = testGroupSeason.Id,
      Locked__c = false,
      Wordpress_Id__c = '753'
    );
    insert testPerformance;

    String performanceRespString =
      '{"pagination":{"record_total":1},"data":[{"id":753,"sf_id":"' +
      testPerformance.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', performanceRespString, headers));

    WordpressTitle wt = new WordpressTitle();
    wt.artist = 'Test Artist';
    wt.cdtitle = 'Test CD Title';
    wt.composer = 'Test Composer';
    wt.music_id = '753';
    wt.length_used = '30 seconds';
    wt.licensing_organization = 'ASCAP';
    wt.original_composition = 'yes';
    wt.public_domain = '1';
    wt.publisher_arranger = 'Test Publisher Arranger';
    wt.sf_id = null;
    wt.song_id = '121';
    wt.song_title = 'Test Song Title';
    wt.copyright_owner = 'Test Copyright Owner';
    wt.arrange_permission = 'yes';
    wt.copyrightinfo = null;
    wt.sLastUpdated = String.valueOf(Datetime.now());

    String titleRespString = '{"pagination":{"record_total":1},"data":[{"id":121,"sf_id":null,"message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', titleRespString, headers));

    titles.add(wt);

    WordpressPagination testPagination = new WordpressPagination();
    testPagination.record_limit = 1;
    testPagination.record_offset = 1;
    testPagination.record_total = 1;

    WordpressTitleList wol = new WordpressTitleList();
    wol.pagination = testPagination;
    wol.data = titles;

    wol.processExportRecords();

    Test.setMock(HttpCalloutMock.class, mockQueue);
    Test.stopTest();

    List<Title__c> titleResults = [
      SELECT
        Id,
        Last_Sync_Time__c,
        Wordpress_Id__c,
        Artist__c,
        CD_Title__c,
        Composer__c,
        Copyright_Owner__c,
        Length_Used__c,
        Licensing_Organization__c,
        Original_Composition__c,
        Performance__c,
        Permission_to_Arrange__c,
        Public_Domain__c,
        Publisher_Arranger__c,
        Name
      FROM Title__c
    ];

    System.assertEquals(1, titleResults.size());
    System.assertEquals(wt.artist, titleResults[0].Artist__c);
    System.assertEquals(wt.cdtitle, titleResults[0].CD_Title__c);
    System.assertEquals(wt.composer, titleResults[0].Composer__c);
    System.assertEquals(wt.copyright_owner, titleResults[0].Copyright_Owner__c);
    System.assertEquals(wt.licensing_organization, titleResults[0].Licensing_Organization__c);
    System.assertEquals(true, titleResults[0].Original_Composition__c);
    System.assertEquals(testPerformance.Id, titleResults[0].Performance__c);
    System.assertEquals(true, titleResults[0].Permission_to_Arrange__c);
    System.assertEquals(true, titleResults[0].Public_Domain__c);
    System.assertEquals(wt.publisher_arranger, titleResults[0].Publisher_Arranger__c);
    System.assertEquals(wt.song_title, titleResults[0].Name);
    System.assertEquals(wt.song_id, titleResults[0].Wordpress_Id__c);
  }

  @IsTest
  static void testUpdateOtherTitles() {
    Map<String, String> headers = new Map<String, String>{
      'Content-Type' => 'application/json; Charset=UTF-8'
    };
    HttpMockQueueContainer mockQueue = new HttpMockQueueContainer();
    List<WordpressTitle> titles = new List<WordpressTitle>();
    WordpressTestHelper.turnOffIntegration();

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

    List<Show__c> testShows = new List<Show__c>();

    Show__c testShow1 = new Show__c(
      Name = 'Test Show 1',
      Show_Date__c = Date.today(),
      Event__c = testEvent.Id,
      Wordpress_Id__c = '3500'
    );
    testShows.add(testShow1);

    Show__c testShow2 = new Show__c(
      Name = 'Test Show 2',
      Show_Date__c = Date.today().addDays(1),
      Event__c = testEvent.Id,
      Wordpress_Id__c = '3600'
    );
    testShows.add(testShow2);

    insert testShows;

    Account testIndependentGroupAcct = new Account(
      Name = 'Test Group Account',
      Division_Type__c = 'Color Guard',
      Division_Class__c = 'Independent Open',
      RecordTypeId = groupRecordTypeId,
      WP_Unit_Id__c = '789'
    );
    insert testIndependentGroupAcct;

    Group_Season__c testGroupSeason = new Group_Season__c(
      Name = 'Test Group Season',
      Season__c = testSeason.Id,
      Group__c = testIndependentGroupAcct.Id,
      Division_Type__c = 'Color Guard',
      Division_Class__c = 'Independent Open',
      Wordpress_Id__c = testSeason.Id + '_Group_789'
    );
    insert testGroupSeason;

    Group_Season_Show__c testGroupSeasonShow1 = new Group_Season_Show__c(
      Show__c = testShow1.Id,
      Group_Season__c = testGroupSeason.Id,
      Postmark_Date__c = Datetime.now(),
      Wordpress_Id__c = '100'
    );
    insert testGroupSeasonShow1;

    Group_Season_Show__c testGroupSeasonShow2 = new Group_Season_Show__c(
      Show__c = testShow2.Id,
      Group_Season__c = testGroupSeason.Id,
      Postmark_Date__c = Datetime.now(),
      Wordpress_Id__c = '101'
    );
    insert testGroupSeasonShow2;

    List<Performance__c> createdPerformances = [
      SELECT (SELECT Id FROM Group_Season_Shows__r)
      FROM Performance__c
    ];

    Performance__c testPerformance1 = null;
    Performance__c testPerformance2 = null;

    for (Performance__c p : createdPerformances) {
      if (p.Group_Season_Shows__r[0].Id == testGroupSeasonShow1.Id) {
        testPerformance1 = p;
      } else {
        testPerformance2 = p;
      }
    }

    List<Title__c> testTitles = new List<Title__c>();

    Title__c testTitle1 = new Title__c(
      Artist__c = 'Test Artist',
      CD_Title__c = 'Test CD Title',
      Composer__c = 'Test Composer',
      Performance__c = testPerformance1.Id,
      Wordpress_Id__c = '121'
    );
    testTitles.add(testTitle1);

    Title__c testTitle2 = new Title__c(
      Artist__c = 'Test Artist',
      CD_Title__c = 'Test CD Title',
      Composer__c = 'Test Composer',
      Performance__c = testPerformance2.Id,
      Wordpress_Id__c = '121'
    );
    testTitles.add(testTitle2);

    insert testTitles;

    WordpressTestHelper.turnOnIntegration();

    WordpressTitle wt = new WordpressTitle();
    wt.artist = 'Test Artist 2';
    wt.cdtitle = 'Test CD Title 2';
    wt.composer = 'Test Composer 2';
    wt.music_id = '753';
    wt.length_used = '30 seconds';
    wt.licensing_organization = 'ASCAP';
    wt.original_composition = 'yes';
    wt.public_domain = '1';
    wt.publisher_arranger = 'Test Publisher Arranger';
    wt.sf_id = null;
    wt.song_id = '121';
    wt.song_title = 'Test Song Title';
    wt.copyright_owner = 'Test Copyright Owner';
    wt.arrange_permission = 'yes';
    wt.copyrightinfo = null;
    wt.sLastUpdated = String.valueOf(Datetime.now());

    String titleRespString = '{"pagination":{"record_total":1},"data":[{"id":121,"sf_id":null,"message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', titleRespString, headers));

    titles.add(wt);

    WordpressPagination testPagination = new WordpressPagination();
    testPagination.record_limit = 1;
    testPagination.record_offset = 1;
    testPagination.record_total = 1;

    WordpressTitleList wol = new WordpressTitleList();
    wol.pagination = testPagination;
    wol.data = titles;

    wol.processExportRecords();

    Test.setMock(HttpCalloutMock.class, mockQueue);
    Test.stopTest();

    List<Title__c> titleResults = [
      SELECT
        Id,
        Last_Sync_Time__c,
        Wordpress_Id__c,
        Artist__c,
        CD_Title__c,
        Composer__c,
        Copyright_Owner__c,
        Length_Used__c,
        Licensing_Organization__c,
        Original_Composition__c,
        Performance__c,
        Permission_to_Arrange__c,
        Public_Domain__c,
        Publisher_Arranger__c,
        Name
      FROM Title__c
    ];

    System.assertEquals(2, titleResults.size());
    System.assertEquals(wt.artist, titleResults[0].Artist__c);
    System.assertEquals(wt.cdtitle, titleResults[0].CD_Title__c);
    System.assertEquals(wt.composer, titleResults[0].Composer__c);
    System.assertEquals(wt.copyright_owner, titleResults[0].Copyright_Owner__c);
    System.assertEquals(wt.licensing_organization, titleResults[0].Licensing_Organization__c);
    System.assertEquals(true, titleResults[0].Original_Composition__c);
    System.assertEquals(true, titleResults[0].Permission_to_Arrange__c);
    System.assertEquals(true, titleResults[0].Public_Domain__c);
    System.assertEquals(wt.publisher_arranger, titleResults[0].Publisher_Arranger__c);
    System.assertEquals(wt.song_title, titleResults[0].Name);
    System.assertEquals(wt.song_id, titleResults[0].Wordpress_Id__c);

    System.assertEquals(titleResults[0].Artist__c, titleResults[1].Artist__c);
    System.assertEquals(titleResults[0].CD_Title__c, titleResults[1].CD_Title__c);
    System.assertEquals(titleResults[0].Composer__c, titleResults[1].Composer__c);
    System.assertEquals(titleResults[0].Copyright_Owner__c, titleResults[1].Copyright_Owner__c);
    System.assertEquals(titleResults[0].Length_Used__c, titleResults[1].Length_Used__c);
    System.assertEquals(titleResults[0].Wordpress_Id__c, titleResults[1].Wordpress_Id__c);
    System.assertEquals(titleResults[0].Name, titleResults[1].Name);
    System.assertNotEquals(titleResults[0].Performance__c, titleResults[1].Performance__c);
    System.assertEquals(
      titleResults[0].Licensing_Organization__c,
      titleResults[1].Licensing_Organization__c
    );
    System.assertEquals(
      titleResults[0].Original_Composition__c,
      titleResults[1].Original_Composition__c
    );
    System.assertEquals(
      titleResults[0].Permission_to_Arrange__c,
      titleResults[1].Permission_to_Arrange__c
    );
    System.assertEquals(titleResults[0].Public_Domain__c, titleResults[1].Public_Domain__c);
    System.assertEquals(
      titleResults[0].Publisher_Arranger__c,
      titleResults[1].Publisher_Arranger__c
    );
  }
}