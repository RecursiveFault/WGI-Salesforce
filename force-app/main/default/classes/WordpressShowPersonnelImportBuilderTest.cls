@IsTest
private class WordpressShowPersonnelImportBuilderTest {
  @TestSetup
  static void setupTestData() {
    WordpressTestHelper.createCustomSettings();
  }

  @IsTest
  static void testInsertAndUpdate() {
    Map<String, String> headers = new Map<String, String>{
      'Content-Type' => 'application/json; Charset=UTF-8'
    };
    HttpMockQueueContainer mockQueue = new HttpMockQueueContainer();

    Test.startTest();

    Season__c testSeason = new Season__c(
      Name = 'Test Season',
      Start_Date__c = Date.today(),
      End_Date__c = Date.today().addMonths(1)
    );
    insert testSeason;

    Event__c testEvent = new Event__c(
      Name = 'Test Event',
      Show_Type__c = 'Color Guard',
      Status__c = 'Active',
      Start_Date__c = Date.today(),
      Registration_Cutoff_Date__c = Date.today().addMonths(-1),
      Season__c = testSeason.Id,
      Wordpress_Id__c = '456',
      Number_of_Days__c = '7'
    );
    insert testEvent;

    String eventRespString =
      '{"pagination":{"record_total":1},"data":[{"id":456,"sf_id":"' +
      testEvent.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', eventRespString, headers));

    Show__c testShow = new Show__c(
      Name = 'Test Show',
      Event__c = testEvent.Id,
      Show_Date__c = Date.today(),
      Start_Time__c = System.now().time(),
      Capacity__c = 10,
      Status__c = 'Active',
      Wordpress_Id__c = '789'
    );
    insert testShow;

    String showRespString =
      '{"pagination":{"record_total":1},"data":[{"id":789,"sf_id":"' +
      testShow.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', showRespString, headers));

    String eventRespString2 =
      '{"pagination":{"record_total":1},"data":[{"id":456,"sf_id":"' +
      testEvent.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', eventRespString2, headers));

    Contact testContact = new Contact(
      LastName = 'Test',
      npe01__HomeEmail__c = 'test@test.com',
      Wordpress_Id__c = '147'
    );
    insert testContact;

    String contactRespString1 =
      '{"pagination":{"record_total":1},"data":[{"id":147,"sf_id":"' +
      testContact.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', contactRespString1, headers));

    Show_Personnel__c testShowPersonnel = new Show_Personnel__c(
      Show__c = testShow.Id,
      Contact__c = testContact.Id,
      Type__c = 'Announcer;Contest Administrator;Judge Personnel;Site Manager;Tabulator'
    );
    insert testShowPersonnel;

    String showPersonnelRespString1 =
      '{"pagination":{"record_total":1},"data":[{"id":753,"sf_id":"' +
      testShowPersonnel.Id +
      '","message":"test message"}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', showPersonnelRespString1, headers));

    Contact updatedContact = new Contact(
      LastName = 'Test',
      npe01__HomeEmail__c = 'test1@test.com',
      Wordpress_Id__c = '963'
    );
    insert updatedContact;

    String contactRespString2 =
      '{"pagination":{"record_total":1},"data":[{"id":963,"sf_id":"' +
      updatedContact.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', contactRespString2, headers));

    testShowPersonnel.Contact__c = updatedContact.Id;
    update testShowPersonnel;

    String showPersonnelRespString2 =
      '{"pagination":{"record_total":1},"data":[{"id":753,"sf_id":"' +
      testShowPersonnel.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', showPersonnelRespString2, headers));

    Test.setMock(HttpCalloutMock.class, mockQueue);
    Test.stopTest();

    List<Wordpress_Import__c> imports = [
      SELECT Id, Endpoint__c, Status__c
      FROM Wordpress_Import__c
      WHERE Endpoint__c = 'show-personnel'
    ];

    System.assertEquals('Completed', imports[0].Status__c);

    List<Show_Personnel__c> showPersonnelResults = [
      SELECT Id, Show__c, Contact__c, Type__c, Wordpress_Id__c, Last_Sync_Time__c
      FROM Show_Personnel__c
      LIMIT 1
    ];

    System.assertEquals(updatedContact.Id, showPersonnelResults[0].Contact__c);
    System.assertEquals(Date.today(), showPersonnelResults[0].Last_Sync_Time__c.date());
  }
}