@IsTest
private class WordpressEventTicketListTest {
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
    List<WordpressEventTicket> eventTickets = new List<WordpressEventTicket>();

    Test.startTest();

    Season__c testSeason = new Season__c(
      Name = 'Test Season',
      Start_Date__c = Date.today().addMonths(-1),
      End_Date__c = Date.today().addMonths(2)
    );
    insert testSeason;

    Event__c testEvent1 = new Event__c(
      Name = 'Test Event',
      Season__c = testSeason.Id,
      Status__c = 'Active',
      Ticket_Comments__c = 'Different Comments',
      Wordpress_Id__c = '200'
    );
    insert testEvent1;

    String eventRespString1 =
      '{"pagination":{"record_total":1},"data":[{"id":200,"sf_id":"' +
      testEvent1.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(
      new HttpMock(200, 'Complete', eventRespString1, headers)
    );

    Event__c testEvent2 = new Event__c(
      Name = 'Test Event 2',
      Season__c = testSeason.Id,
      Status__c = 'Active',
      Ticket_Comments__c = 'Different Comments 2',
      Wordpress_Id__c = '250'
    );
    insert testEvent2;

    String eventRespString2 =
      '{"pagination":{"record_total":1},"data":[{"id":250,"sf_id":"' +
      testEvent2.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(
      new HttpMock(200, 'Complete', eventRespString2, headers)
    );

    String eventRespString3 =
      '{"pagination":{"record_total":1},"data":[{"id":250,"sf_id":"' +
      testEvent2.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(
      new HttpMock(200, 'Complete', eventRespString3, headers)
    );

    Event_Ticket__c existingEventTicket = new Event_Ticket__c(
      Name = 'Existing Event Ticket',
      Event__c = testEvent2.Id,
      Amount__c = 10.00
    );
    insert existingEventTicket;

    String eventTicketRespString =
      '{"pagination":{"record_total":1},"data":[{"id":250,"sf_id":"' +
      existingEventTicket.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(
      new HttpMock(200, 'Complete', eventTicketRespString, headers)
    );

    WordpressEventTicket wet1 = new WordpressEventTicket();
    wet1.sf_id = null;
    wet1.ticket_price = '15 plus a $3.00 per ticket facility fee';
    wet1.eventid = '200';
    wet1.ticket_name = 'Test Event Ticket';
    wet1.ticket_comment = 'Test Comment';

    String evtTicketRespString1 = '{"pagination":{"record_total":1},"data":[{"id":200,"sf_id":null,"message":""}]}';
    mockQueue.addResponseMock(
      new HttpMock(200, 'Complete', evtTicketRespString1, headers)
    );

    WordpressEventTicket wet2 = new WordpressEventTicket();
    wet2.sf_id = testEvent2.Id;
    wet2.ticket_price = '15';
    wet2.eventid = '250';
    wet2.ticket_name = 'Test Event Ticket 2';
    wet2.ticket_comment = 'Test Comment 2';

    String evtTicketRespString2 =
      '{"pagination":{"record_total":1},"data":[{"id":250,"sf_id":"' +
      testEvent2.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(
      new HttpMock(200, 'Complete', evtTicketRespString2, headers)
    );

    eventTickets.add(wet1);
    eventTickets.add(wet2);

    WordpressPagination testPagination = new WordpressPagination();
    testPagination.record_limit = 1;
    testPagination.record_offset = 1;
    testPagination.record_total = 1;

    WordpressEventTicketList wl = new WordpressEventTicketList();
    wl.pagination = testPagination;
    wl.data = eventTickets;

    wl.processExportRecords();

    Test.setMock(HttpCalloutMock.class, mockQueue);
    Test.stopTest();

    List<Event_Ticket__c> evtTicketResults = [
      SELECT
        Id,
        Name,
        Amount__c,
        Ticket_Comments__c,
        Event__c,
        Wordpress_Id__c,
        Last_Sync_Time__c
      FROM Event_Ticket__c
    ];

    for (Event_Ticket__c et : evtTicketResults) {
      if (et.Wordpress_Id__c == '200') {
        System.assertEquals(testEvent1.Id, et.Event__c);
        System.assertEquals(18.00, et.Amount__c);
        System.assertEquals('Test Event Ticket', et.Name);
        System.assertEquals(Date.today(), et.Last_Sync_Time__c.Date());
        System.assertEquals('Test Comment', et.Ticket_Comments__c);
      } else if (et.Wordpress_Id__c == '250') {
        System.assertEquals(testEvent2.Id, et.Event__c);
        System.assertEquals(15.00, et.Amount__c);
        System.assertEquals('Test Event Ticket 2', et.Name);
        System.assertEquals(Date.today(), et.Last_Sync_Time__c.Date());
        System.assertEquals('Test Comment 2', et.Ticket_Comments__c);
      }
    }
  }
}