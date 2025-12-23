@IsTest
private class WordpressShowPersonnelListTest {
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
    List<WordpressShowPersonnel> showPersonnel = new List<WordpressShowPersonnel>();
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

    Contact testContact = new Contact(
      FirstName = 'Test',
      LastName = 'Contact',
      npe01__HomeEmail__c = 'test@example.com',
      npe01__Preferred_Email__c = 'Personal',
      Wordpress_Id__c = '1000'
    );
    insert testContact;

    String contactRespString =
      '{"pagination":{"record_total":1},"data":[{"id":1000,"sf_id":"' +
      testContact.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', contactRespString, headers));

    WordpressShowPersonnel wsp = new WordpressShowPersonnel();
    wsp.wp_id = '1000';
    wsp.showid = '3500';
    wsp.type = '';
    wsp.umeta_id = '456';

    String showPersonnelRespString = '{"pagination":{"record_total":1},"data":[{"id":456,"sf_id":null,"message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', showPersonnelRespString, headers));

    showPersonnel.add(wsp);

    WordpressPagination testPagination = new WordpressPagination();
    testPagination.record_limit = 1;
    testPagination.record_offset = 1;
    testPagination.record_total = 1;

    WordpressShowPersonnelList wol = new WordpressShowPersonnelList();
    wol.pagination = testPagination;
    wol.data = showPersonnel;

    wol.processExportRecords();

    Test.setMock(HttpCalloutMock.class, mockQueue);
    Test.stopTest();

    List<Show_Personnel__c> showPersonnelResults = [
      SELECT Id, Contact__c, Show__c, Wordpress_Id__c, Last_Sync_Time__c
      FROM Show_Personnel__c
    ];

    for (Show_Personnel__c sp : showPersonnelResults) {
      if (sp.Wordpress_Id__c == '') {
        System.assertEquals(testShow.Id, sp.Show__c);
        System.assertEquals(testContact.Id, sp.Contact__c);
        System.assertEquals(Date.today(), sp.Last_Sync_Time__c.Date());
        // System.assertEquals(true, sp.Type__c.contains('Announcer'));
        // System.assertEquals(true, sp.Type__c.contains('Contest Administrator'));
        // System.assertEquals(true, sp.Type__c.contains('Judge Personnel'));
        // System.assertEquals(true, sp.Type__c.contains('Site Manager'));
        // System.assertEquals(true, sp.Type__c.contains('Tabulator'));
        // System.assertEquals(true, sp.Type__c.contains('TP Judge'));
      }
    }
  }
}