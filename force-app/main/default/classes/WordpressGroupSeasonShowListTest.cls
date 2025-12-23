@IsTest
private class WordpressGroupSeasonShowListTest {
  @TestSetup
  static void makeData() {
    WordpressTestHelper.createCustomSettings();
  }

  @IsTest
  static void testProcessExportRecords() {
    Map<String, String> headers = new Map<String, String>{
      'Content-Type' => 'application/json; Charset=UTF-8'
    };
    HttpMockQueueContainer mockQueue = new HttpMockQueueContainer();
    List<WordpressGroupSeasonShow> groupSeasonShows = new List<WordpressGroupSeasonShow>();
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

    Show__c testShow = new Show__c(
      Name = 'Test Show',
      Show_Date__c = Date.today(),
      Event__c = testEvent.Id,
      Wordpress_Id__c = '3500'
    );
    insert testShow;

    String showRespString =
      '{"pagination":{"record_total":1},"data":[{"id":3500,"sf_id":"' +
      testShow.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', showRespString, headers));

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

    String groupSeasonRespString =
      '{"pagination":{"record_total":1},"data":[{"id":789,"sf_id":"' +
      testGroupSeason.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', groupSeasonRespString, headers));

    WordpressGroupSeason testWordpressGroupSeason = createTestWordpressGroupSeason();

    List<WordpressPerformance> testPerformances = new List<WordpressPerformance>();
    WordpressPerformance testWordpressPerformance = createTestWordpressPerformance();
    testPerformances.add(testWordpressPerformance);

    List<WordpressTitle> testTitles = new List<WordpressTitle>();

    WordpressTitle testWordpressTitle1 = new WordpressTitle();
    testWordpressTitle1.song_id = '12345';
    testWordpressTitle1.music_id = '9245';
    testWordpressTitle1.song_title = 'Song 1';
    testWordpressTitle1.composer = 'Song 1 Composer';
    testWordpressTitle1.copyright_owner = 'Song 1 Copyright Owner';
    testWordpressTitle1.publisher_arranger = 'Song 1 Publisher Arranger';
    testWordpressTitle1.length_used = 'Song 1 Length Used';
    testWordpressTitle1.cdtitle = 'Song 1 CD Title';
    testWordpressTitle1.artist = 'Song 1 Artist';
    testWordpressTitle1.licensing_organization = 'Song 1 Licensing Organization';
    testWordpressTitle1.arrange_permission = 'no';
    testWordpressTitle1.original_composition = '';
    testWordpressTitle1.public_domain = '0';
    testWordpressTitle1.sLastUpdated = String.valueOf(Datetime.now());

    WordpressTitle testWordpressTitle2 = new WordpressTitle();
    testWordpressTitle2.song_id = '12346';
    testWordpressTitle2.music_id = '9245';
    testWordpressTitle2.song_title = 'Song 2';
    testWordpressTitle2.composer = 'Song 2 Composer';
    testWordpressTitle2.copyright_owner = 'Song 2 Copyright Owner';
    testWordpressTitle2.publisher_arranger = 'Song 2 Publisher Arranger';
    testWordpressTitle2.length_used = 'Song 2 Length Used';
    testWordpressTitle2.cdtitle = 'Song 2 CD Title';
    testWordpressTitle2.artist = 'Song 2 Artist';
    testWordpressTitle2.licensing_organization = 'Song 2 Licensing Organization';
    testWordpressTitle2.arrange_permission = 'no';
    testWordpressTitle2.original_composition = '';
    testWordpressTitle2.public_domain = '0';
    testWordpressTitle2.sLastUpdated = String.valueOf(Datetime.now());

    testTitles.add(testWordpressTitle1);
    testTitles.add(testWordpressTitle2);

    WordpressGroupSeasonShow wgss1 = new WordpressGroupSeasonShow();
    wgss1.id = '1234';
    wgss1.postmarkdate = String.valueOf(Date.today());
    wgss1.pluspass = '1';
    wgss1.unitid = '789';
    wgss1.showid = '3500';
    wgss1.no_show = '1';
    wgss1.groupSeason = testWordpressGroupSeason;
    wgss1.performance = testPerformances;
    wgss1.titles = testTitles;

    String groupSeasonShowRespString1 = '{"pagination":{"record_total":1},"data":[{"id":1234,"sf_id":null,"message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', groupSeasonShowRespString1, headers));

    WordpressGroupSeasonShow wgss2 = new WordpressGroupSeasonShow();
    wgss2.id = '12345';
    wgss2.postmarkdate = String.valueOf(Date.today());
    wgss2.pluspass = '0';
    wgss2.no_show = '0';

    String groupSeasonShowRespString2 = '{"pagination":{"record_total":1},"data":[{"id":12345,"sf_id":null,"message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', groupSeasonShowRespString2, headers));

    groupSeasonShows.add(wgss1);
    groupSeasonShows.add(wgss2);

    WordpressPagination testPagination = new WordpressPagination();
    testPagination.record_limit = 1;
    testPagination.record_offset = 1;
    testPagination.record_total = 1;

    WordpressGroupSeasonShowList wol = new WordpressGroupSeasonShowList();
    wol.pagination = testPagination;
    wol.data = groupSeasonShows;

    wol.processExportRecords();

    Test.setMock(HttpCalloutMock.class, mockQueue);
    Test.stopTest();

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
        Wordpress_Id__c,
        Last_Sync_Time__c
      FROM Group_Season_Show__c
    ];

    List<Group_Season__c> groupSeason = [SELECT Id FROM Group_Season__c];

    List<Performance__c> performances = [SELECT Id, Group_Season__c FROM Performance__c];

    List<Title__c> titles = [SELECT Id, Performance__c FROM Title__c];

    for (Group_Season_Show__c gss : groupSeasonShowResults) {
      if (gss.Wordpress_Id__c == '1234') {
        System.assertEquals(true, gss.Plus_Pass__c);
        System.assertEquals(Date.today(), gss.Postmark_Date__c.date());
        System.assertEquals(testShow.Id, gss.Show__c);
        System.assertEquals(testGroupSeason.Id, gss.Group_Season__c);
        System.assertEquals(true, gss.No_Show__c);
      }
    }

    System.assertEquals(1, performances.size());
    System.assertEquals(2, titles.size());

    for (Title__c title : titles) {
      System.assertEquals(title.Performance__c, performances[0].Id);
    }
  }

  private static WordpressGroupSeason createTestWordpressGroupSeason() {
    WordpressGroupSeason testWordpressGroupSeason = new WordpressGroupSeason();

    testWordpressGroupSeason.unitid = '789';
    testWordpressGroupSeason.accident_medical = '0000-00-00';
    testWordpressGroupSeason.accident_medical_expiry = '0000-00-00';
    testWordpressGroupSeason.advisory_board = '';
    testWordpressGroupSeason.audition_additionalinfo = '';
    testWordpressGroupSeason.audition_contact = '';
    testWordpressGroupSeason.audition_cost = 0.00;
    testWordpressGroupSeason.audition_date = '0000-00-00';
    testWordpressGroupSeason.audition_location = '';
    testWordpressGroupSeason.person_incharge = '';
    testWordpressGroupSeason.combined_schools = '0';
    testWordpressGroupSeason.costume_design_vid = '';
    testWordpressGroupSeason.director = '';
    testWordpressGroupSeason.classname = 'Independent Open';
    testWordpressGroupSeason.subtype = 'Independent';
    testWordpressGroupSeason.type = 'Color Guard';
    testWordpressGroupSeason.cell1 = '';
    testWordpressGroupSeason.cell2 = '';
    testWordpressGroupSeason.fullname = 'Test Group Account';
    testWordpressGroupSeason.general_liability = '0';
    testWordpressGroupSeason.general_liability_expiry = '0000-00-00';
    testWordpressGroupSeason.imc_first_name = '';
    testWordpressGroupSeason.imc_first_email = '';
    testWordpressGroupSeason.imc_first_phone = '';
    testWordpressGroupSeason.imc_second_name = '';
    testWordpressGroupSeason.imc_second_email = '';
    testWordpressGroupSeason.imc_second_phone = '';
    testWordpressGroupSeason.imc_third_name = '';
    testWordpressGroupSeason.imc_third_email = '';
    testWordpressGroupSeason.imc_third_phone = '';
    testWordpressGroupSeason.insurance = '0';
    testWordpressGroupSeason.insurance_expiry = '0000-00-00';
    testWordpressGroupSeason.liability_and_media_release_form = '';
    testWordpressGroupSeason.letter_received = '0';
    testWordpressGroupSeason.marching_member = '';
    testWordpressGroupSeason.masteragreementdocumentupload = '';
    testWordpressGroupSeason.avg_age = '0';
    testWordpressGroupSeason.music_license_form = '1';
    testWordpressGroupSeason.notes = '';
    testWordpressGroupSeason.notes_or_comments = '';
    testWordpressGroupSeason.number_of_nights = 0;
    testWordpressGroupSeason.number_of_rooms = 0;
    testWordpressGroupSeason.membership_paid = '0';
    testWordpressGroupSeason.set_design_vid = '';
    testWordpressGroupSeason.show_title = '';
    testWordpressGroupSeason.show_description = '';
    testWordpressGroupSeason.sponsoring_organization_name = '';
    testWordpressGroupSeason.sponsors_vid = '';
    testWordpressGroupSeason.staff = '';
    testWordpressGroupSeason.transportation = '';
    testWordpressGroupSeason.is_university = '0';
    testWordpressGroupSeason.primary_contact_id = '0';
    testWordpressGroupSeason.secondary_contact_id = '0';
    testWordpressGroupSeason.financial_contact_id = '0';

    return testWordpressGroupSeason;
  }

  private static WordpressPerformance createTestWordpressPerformance() {
    WordpressPerformance testWordpressPerformance = new WordpressPerformance();

    testWordpressPerformance.id = '9245';
    testWordpressPerformance.unitid = '789';
    testWordpressPerformance.music_status = 'Active';
    testWordpressPerformance.music_year = String.valueOf(Date.today().year());
    testWordpressPerformance.music_show_title = '';
    testWordpressPerformance.type = 'songs';

    return testWordpressPerformance;
  }
}