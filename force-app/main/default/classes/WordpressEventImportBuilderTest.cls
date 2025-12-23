@IsTest
private class WordpressEventImportBuilderTest {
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
      End_Date__c = Date.today().addMonths(1),
      Season_Type__c = 'Primary'
    );
    insert testSeason;

    Event__c testEvent = new Event__c(
      Name = 'Test Event',
      Season__c = testSeason.Id,
      Registration_Cutoff_Date__c = Date.today().addMonths(-1),
      Facebook_Event_Url__c = 'https://www.facebook.com/test',
      Event_URL__c = 'https://nu-candoris-wgiorg.pantheonsite.io/individual-events/?single_event=test_event_200',
      Location__c = 'Test Location',
      Number_of_Days__c = '7',
      Division_Type__c = 'eShowcase',
      Start_Date__c = Date.today(),
      Status__c = 'Active',
      Ticket_Comments__c = 'Test Ticket Comments',
      Show_Type__c = 'Color Guard, Percussion, and Winds'
    );
    insert testEvent;

    String eventRespString =
      '{"pagination":{"record_total":1},"data":[{"id":200,"sf_id":"' +
      testEvent.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', eventRespString, headers));

    testEvent.Ticket_Comments__c = 'Updated Ticket Comments';
    update testEvent;

    String eventRespString2 =
      '{"pagination":{"record_total":1},"data":[{"id":200,"sf_id":"' +
      testEvent.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', eventRespString2, headers));

    String eventRespString3 =
      '{"pagination":{"record_total":1},"data":[{"id":200,"sf_id":"' +
      testEvent.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', eventRespString3, headers));

    String eventRespString4 =
      '{"pagination":{"record_total":1},"data":[{"id":200,"sf_id":"' +
      testEvent.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', eventRespString4, headers));

    Test.setMock(HttpCalloutMock.class, mockQueue);
    Test.stopTest();

    List<Wordpress_Import__c> imports = [
      SELECT Id, Endpoint__c, Status__c
      FROM Wordpress_Import__c
      WHERE Endpoint__c = 'events'
    ];

    System.assertEquals('Completed', imports[0].Status__c);

    List<Event__c> eventResults = [
      SELECT
        Id,
        Name,
        Season__c,
        Registration_Cutoff_Date__c,
        Facebook_Event_Url__c,
        Event_URL__c,
        Location__c,
        Number_of_Days__c,
        Division_Type__c,
        Start_Date__c,
        Status__c,
        Ticket_Comments__c,
        Show_Type__c,
        Wordpress_Id__c,
        Last_Sync_Time__c
      FROM Event__c
      WHERE Id = :testEvent.Id
      LIMIT 1
    ];

    System.assertEquals('200', eventResults[0].Wordpress_Id__c);
    System.assertEquals('Updated Ticket Comments', eventResults[0].Ticket_Comments__c);
    System.assertEquals(Date.today(), eventResults[0].Last_Sync_Time__c.date());
  }
}