@IsTest
private class WordpressEventTicketImportBuilderTest {
  @TestSetup
  static void setupTestData() {
    WordpressTestHelper.createCustomSettings();
  }

  @IsTest
  static void testInsert() {
    Map<String, String> headers = new Map<String, String>{
      'Content-Type' => 'application/json; Charset=UTF-8'
    };

    HttpMockQueueContainer mockQueue = new HttpMockQueueContainer();

    Season__c season = new Season__c();
    season.Name = 'Test Season';
    season.Start_Date__c = Date.today().addMonths(-6);
    season.End_Date__c = Date.today().addMonths(6);
    insert season;

    Test.startTest();

    Event__c event = new Event__c();
    event.Name = 'Test Event';
    event.Number_of_Days__c = '7';
    event.Show_Type__c = 'Color Guard';
    event.Status__c = 'Pending';
    event.Start_Date__c = Date.today();
    event.Registration_Cutoff_Date__c = Date.today();
    event.Event_Date__c = Date.today();
    event.Season__c = season.Id;
    event.Ticket_Comments__c = 'Test Event Ticket Comments';
    insert event;

    String eventRespString =
      '{"pagination":{"record_total":1},"data":[{"id":456,"sf_id":"' +
      event.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', eventRespString, headers));

    Event_Ticket__c ticket = new Event_Ticket__c();
    ticket.Event__c = event.Id;
    ticket.Amount__c = 100;
    ticket.Name = 'Test Event Ticket';

    insert ticket;

    String eventTicketRespString =
      '{"pagination":{"record_total":1},"data":[{"id":654,"sf_id":"' +
      ticket.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', eventTicketRespString, headers));

    String eventRespString2 =
      '{"pagination":{"record_total":1},"data":[{"id":456,"sf_id":"' +
      event.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', eventRespString2, headers));

    Test.setMock(HttpCalloutMock.class, mockQueue);
    Test.stopTest();

    List<Wordpress_Import__c> imports = [
      SELECT Id, Endpoint__c, Status__c
      FROM Wordpress_Import__c
      WHERE Endpoint__c = 'event-tickets'
    ];

    System.assertEquals('Completed', imports[0].Status__c);

    List<Event_Ticket__c> eventTicketResults = [
      SELECT Id, Last_Sync_Time__c, Wordpress_Id__c
      FROM Event_Ticket__c
    ];

    System.assertEquals('654', eventTicketResults[0].Wordpress_Id__c);
    System.assertEquals(Date.today(), eventTicketResults[0].Last_Sync_Time__c.date());
  }

  @IsTest
  static void testUpdate() {
    Map<String, String> headers = new Map<String, String>{
      'Content-Type' => 'application/json; Charset=UTF-8'
    };

    HttpMockQueueContainer mockQueue = new HttpMockQueueContainer();

    Season__c season = new Season__c();
    season.Name = 'Test Season';
    season.Start_Date__c = Date.today().addMonths(-6);
    season.End_Date__c = Date.today().addMonths(6);
    insert season;

    Test.startTest();

    Event__c event = new Event__c();
    event.Name = 'Test Event';
    event.Number_of_Days__c = '7';
    event.Show_Type__c = 'Color Guard';
    event.Status__c = 'Pending';
    event.Start_Date__c = Date.today();
    event.Registration_Cutoff_Date__c = Date.today();
    event.Event_Date__c = Date.today();
    event.Season__c = season.Id;
    insert event;

    String eventRespString =
      '{"pagination":{"record_total":1},"data":[{"id":456,"sf_id":"' +
      event.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', eventRespString, headers));

    Event_Ticket__c ticket = new Event_Ticket__c();
    ticket.Event__c = event.Id;
    ticket.Amount__c = 100;
    ticket.Name = 'Test Event Ticket';

    insert ticket;

    String eventTicketRespString1 =
      '{"pagination":{"record_total":1},"data":[{"id":654,"sf_id":"' +
      ticket.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', eventTicketRespString1, headers));

    String eventTicketRespString2 =
      '{"pagination":{"record_total":1},"data":[{"id":654,"sf_id":"' +
      ticket.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', eventTicketRespString2, headers));

    String eventTicketRespString3 =
      '{"pagination":{"record_total":1},"data":[{"id":654,"sf_id":"' +
      ticket.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', eventTicketRespString3, headers));

    ticket.Amount__c = 150;
    update ticket;
    Test.setMock(HttpCalloutMock.class, mockQueue);
    Test.stopTest();

    List<Wordpress_Import__c> imports = [
      SELECT Id, Endpoint__c, Status__c
      FROM Wordpress_Import__c
      WHERE Endpoint__c = 'event-tickets'
      ORDER BY Id DESC
    ];

    System.assertEquals('Completed', imports[0].Status__c);

    List<Event_Ticket__c> eventTicketResults = [
      SELECT Amount__c, Id, Last_Sync_Time__c, Wordpress_Id__c
      FROM Event_Ticket__c
    ];

    System.assertEquals('654', eventTicketResults[0].Wordpress_Id__c);
    System.assertEquals(150, eventTicketResults[0].Amount__c);
    System.assertEquals(Date.today(), eventTicketResults[0].Last_Sync_Time__c.date());
  }
}