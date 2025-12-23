@IsTest
private class WordpressShowImportBuilderTest {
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

    Test.startTest();
    Season__c season = new Season__c();
    season.Name = 'Test Season';
    season.Start_Date__c = Date.today();
    season.End_Date__c = Date.today().addMonths(1);
    insert season;

    // String seasonRespString =
    //   '{"pagination":{"record_total":1},"data":[{"id":123,"sf_id":"' +
    //   season.Id +
    //   '","message":""}]}';
    // mockQueue.addResponseMock(new HttpMock(200, 'Complete', seasonRespString, headers));

    Event__c event = new Event__c();
    event.Name = 'Test Event';
    event.Number_of_Days__c = '7';
    event.Show_Type__c = 'Color Guard';
    event.Status__c = 'Pending';
    event.Start_Date__c = Date.today();
    event.Registration_Cutoff_Date__c = Date.today();
    event.Event_Date__c = Date.today();
    event.Season__c = season.Id;
    event.Wordpress_Id__c = '456'; // Setting this on insert because otherwise it won't be set in time for the show trigger.
    insert event;

    String eventRespString =
      '{"pagination":{"record_total":1},"data":[{"id":456,"sf_id":"' +
      event.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', eventRespString, headers));

    Show__c show = new Show__c();
    show.Name = 'Test Show';
    show.Event__c = event.Id;
    show.Show_Date__c = Date.today();
    show.Start_Time__c = System.now().time();
    show.Capacity__c = 100;
    show.Status__c = 'Pending';
    show.Sub_Type__c = 'Finals';
    show.Classes__c = 'Independent A;Independent A Winds;';
    insert show;

    String showRespString =
      '{"pagination":{"record_total":1},"data":[{"id":789,"sf_id":"' +
      show.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', showRespString, headers));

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
      WHERE Endpoint__c = 'shows'
    ];

    System.assertEquals('Completed', imports[0].Status__c);

    List<Event__c> eventResults = [SELECT Id, Last_Sync_Time__c, Wordpress_Id__c FROM Event__c];

    System.assertEquals('456', eventResults[0].Wordpress_Id__c);
    System.assertEquals(Date.today(), eventResults[0].Last_Sync_Time__c.date());

    List<Show__c> showResults = [SELECT Id, Last_Sync_Time__c, Wordpress_Id__c FROM Show__c];

    System.assertEquals('789', showResults[0].Wordpress_Id__c);
    System.assertEquals(Date.today(), showResults[0].Last_Sync_Time__c.date());
  }

  @IsTest
  static void testUpdate() {
    Map<String, String> headers = new Map<String, String>{
      'Content-Type' => 'application/json; Charset=UTF-8'
    };

    HttpMockQueueContainer mockQueue = new HttpMockQueueContainer();

    Test.startTest();
    Season__c season = new Season__c();
    season.Name = 'Test Season';
    season.Start_Date__c = Date.today();
    season.End_Date__c = Date.today().addMonths(1);
    insert season;

    // String seasonRespString =
    //   '{"pagination":{"record_total":1},"data":[{"id":123,"sf_id":"' +
    //   season.Id +
    //   '","message":""}]}';
    // mockQueue.addResponseMock(new HttpMock(200, 'Complete', seasonRespString, headers));

    Event__c event = new Event__c();
    event.Name = 'Test Event';
    event.Number_of_Days__c = '7';
    event.Show_Type__c = 'Color Guard';
    event.Status__c = 'Pending';
    event.Start_Date__c = Date.today();
    event.Registration_Cutoff_Date__c = Date.today();
    event.Event_Date__c = Date.today();
    event.Season__c = season.Id;
    event.Wordpress_Id__c = '456'; // Setting this on insert because otherwise it won't be set in time for the show trigger.
    insert event;

    String eventRespString =
      '{"pagination":{"record_total":1},"data":[{"id":456,"sf_id":"' +
      event.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', eventRespString, headers));

    Show__c show = new Show__c();
    show.Name = 'Test Show';
    show.Event__c = event.Id;
    show.Show_Date__c = Date.today();
    show.Start_Time__c = System.now().time();
    show.Capacity__c = 100;
    show.Status__c = 'Pending';
    insert show;

    String showRespString1 =
      '{"pagination":{"record_total":1},"data":[{"id":789,"sf_id":"' +
      show.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', showRespString1, headers));

    show.Capacity__c = 200;
    update show;

    String showRespString2 =
      '{"pagination":{"record_total":1},"data":[{"id":789,"sf_id":"' +
      show.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', showRespString2, headers));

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
      WHERE Endpoint__c = 'shows'
    ];

    System.assertEquals('Completed', imports[0].Status__c);

    List<Event__c> eventResults = [SELECT Id, Last_Sync_Time__c, Wordpress_Id__c FROM Event__c];

    System.assertEquals('456', eventResults[0].Wordpress_Id__c);
    System.assertEquals(Date.today(), eventResults[0].Last_Sync_Time__c.date());

    List<Show__c> showResults = [
      SELECT Id, Capacity__c, Last_Sync_Time__c, Wordpress_Id__c
      FROM Show__c
    ];

    System.assertEquals('789', showResults[0].Wordpress_Id__c);
    System.assertEquals(Date.today(), showResults[0].Last_Sync_Time__c.date());
  }
}