@isTest
private class EventService_Test {
  @isTest
  static void testUpdateGroupSeasonEvents() {
    WordpressTestHelper.turnOffIntegration();
    Id groupRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName()
      .get('Group')
      .getRecordTypeId();

    Season__c testSeason = new Season__c(
      Name = 'Test Season',
      Start_Date__c = Date.today().addMonths(-6),
      End_Date__c = Date.today().addMonths(6)
    );
    insert testSeason;

    Account testAccount = new Account(
      Name = 'Test Account',
      Short_Name__c = 'Test Account',
      Division_Type__c = 'Color Guard',
      Division_Class__c = 'Independent A',
      RecordTypeId = groupRecordTypeId
    );
    insert testAccount;

    Group_Season__c testGroupSeason = new Group_Season__c(
      Group__c = testAccount.Id,
      Season__c = testSeason.Id,
      Division_Class__c = 'Independent A',
      Name = 'Test Group Season'
    );
    insert testGroupSeason;

    Event__c testEvent = new Event__c(
      Name = 'Test Event',
      Season__c = testSeason.Id,
      Status__c = 'Active',
      Start_Date__c = Date.today().addDays(7),
      Division_Type__c = 'World Championships'
    );
    insert testEvent;

    Group_Season_Event__c testGroupSeasonEvent = new Group_Season_Event__c(
      Group_Season__c = testGroupSeason.Id,
      Event__c = testEvent.Id,
      Postmark_Date__c = Datetime.now()
    );
    insert testGroupSeasonEvent;

    List<Group_Season_Event__c> groupSeasonEvents = [
      SELECT Event__c, Group_Season_Event_Date__c
      FROM Group_Season_Event__c
      WHERE Id = :testGroupSeasonEvent.Id
    ];

    Test.startTest();

    System.assertEquals(testEvent.Start_Date__c, groupSeasonEvents[0].Group_Season_Event_Date__c);

    testEvent.Start_Date__c = Date.today().addDays(14);
    update testEvent;

    groupSeasonEvents = [
      SELECT Event__c, Group_Season_Event_Date__c
      FROM Group_Season_Event__c
      WHERE Id = :testGroupSeasonEvent.Id
    ];

    System.assertEquals(testEvent.Start_Date__c, groupSeasonEvents[0].Group_Season_Event_Date__c);

    Test.stopTest();
  }

  @isTest
  static void testCreateCampaigns() {
    WordpressTestHelper.turnOffIntegration();

    Season__c testSeason = new Season__c(
      Name = 'Test Season',
      Start_Date__c = Date.today(),
      End_Date__c = Date.today().addMonths(1)
    );
    insert testSeason;

    Event__c testActiveEvent = new Event__c(
      Name = 'Test Active Event',
      Season__c = testSeason.Id,
      Status__c = 'Active'
    );

    Event__c testInactiveEvent = new Event__c(
      Name = 'Test Inactive Event',
      Season__c = testSeason.Id,
      Status__c = 'Inactive'
    );

    Test.startTest();

    System.assertEquals(null, testActiveEvent.Campaign__c);
    System.assertEquals(null, testInactiveEvent.Campaign__c);

    insert testActiveEvent;
    insert testInactiveEvent;

    List<Campaign> newCampaigns = [SELECT Id, Name, IsActive FROM Campaign];

    System.assertNotEquals(null, newCampaigns);

    for (Campaign camp : newCampaigns) {
      if (camp.IsActive) {
        System.assertEquals(testActiveEvent.Name, camp.Name);
      } else {
        System.assertEquals(testInactiveEvent.Name, camp.Name);
      }
    }

    List<Event__c> updatedEvents = [SELECT Id, Name, Campaign__c FROM Event__c];

    for (Campaign camp : newCampaigns) {
      for (Event__c event : updatedEvents) {
        if (camp.Name == event.Name) {
          System.assertEquals(camp.Id, event.Campaign__c);
        }
      }
    }

    Test.stopTest();
  }

  @isTest
  static void testUpdateRelatedCampaignIsActive() {
    WordpressTestHelper.turnOffIntegration();

    Season__c testSeason = new Season__c(
      Name = 'Test Season',
      Start_Date__c = Date.today(),
      End_Date__c = Date.today().addMonths(1)
    );
    insert testSeason;

    Event__c testActiveEvent = new Event__c(
      Name = 'Test Active Event',
      Season__c = testSeason.Id,
      Status__c = 'Active'
    );
    insert testActiveEvent;

    Event__c testInactiveEvent = new Event__c(
      Name = 'Test Inactive Event',
      Season__c = testSeason.Id,
      Status__c = 'Inactive'
    );
    insert testInactiveEvent;

    List<Campaign> createdCampaigns = [SELECT Id, Name, IsActive FROM Campaign];

    Test.startTest();

    for (Campaign campaign : createdCampaigns) {
      if (campaign.Name == testActiveEvent.Name) {
        System.assertEquals(true, campaign.IsActive);
      } else if (campaign.Name == testInactiveEvent.Name) {
        System.assertEquals(false, campaign.IsActive);
      }
    }

    List<Event__c> eventsToUpdate = [SELECT Id, Status__c FROM Event__c];

    for (Event__c event : eventsToUpdate) {
      if (event.Status__c == 'Active') {
        event.Status__c = 'Inactive';
      } else if (event.Status__c != 'Active') {
        event.Status__c = 'Active';
      }
    }

    update eventsToUpdate;

    createdCampaigns = [SELECT Id, Name, IsActive FROM Campaign];

    for (Campaign campaign : createdCampaigns) {
      // The active status on the campaigns should have flipped after the update
      if (campaign.Name == testActiveEvent.Name) {
        System.assertEquals(false, campaign.IsActive);
      } else if (campaign.Name == testInactiveEvent.Name) {
        System.assertEquals(true, campaign.IsActive);
      }
    }

    Test.stopTest();
  }

  @isTest
  static void testSetEventUrl() {
    Wordpress_Integration_Settings__c testSettings = new Wordpress_Integration_Settings__c(
      Mode__c = 'test',
      Check_Time_Hours__c = 0,
      Check_Time_Minutes__c = 10,
      Export_Limit__c = 100
    );
    insert testSettings;

    // URL names may have to change if environments change.
    Wordpress_API_Settings__c testApiSettings = new Wordpress_API_Settings__c(
      Name = 'test',
      Password__c = 'test',
      Username__c = 'test',
      Base_URL__c = 'https://20-candoris-wgiorg.pantheonsite.io/wp-json/wgi-salesforce-api/v1/',
      Event_Base_URL__c = 'https://20-candoris-wgiorg.pantheonsite.io/individual-events/?single_event='
    );
    insert testApiSettings;

    Wordpress_API_Settings__c apiSettings = Wordpress_API_Settings__c.getInstance(
      Wordpress_Integration_Settings__c.getOrgDefaults().Mode__c
    );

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
      Wordpress_Id__c = '123456'
    );
    insert testEvent;

    Map<String, String> headers = new Map<String, String>{
      'Content-Type' => 'application/json; Charset=UTF-8'
    };
    HttpMockQueueContainer mockQueue = new HttpMockQueueContainer();
    String eventRespString1 =
      '{"pagination":{"record_total":1},"data":[{"id":111,"sf_id":"' +
      testEvent.Id +
      '","message":""}]}';

    Test.startTest();

    mockQueue.addResponseMock(new HttpMock(200, 'Complete', eventRespString1, headers));
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', eventRespString1, headers));
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', eventRespString1, headers));
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', eventRespString1, headers));
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', eventRespString1, headers));
    Test.setMock(HttpCalloutMock.class, mockQueue);

    Event__c myTestEvent = [
      SELECT Id, Event_URL__c, Wordpress_Id__c
      FROM Event__c
      WHERE Id = :testEvent.Id
      LIMIT 1
    ];

    System.assertEquals(null, myTestEvent.Event_URL__c);

    myTestEvent.Division_Type__c = 'Regional';
    update myTestEvent;

    myTestEvent = [
      SELECT Id, Event_URL__c, Wordpress_Id__c
      FROM Event__c
      WHERE Id = :testEvent.Id
      LIMIT 1
    ];

    // This assertion will need to be changed if environments change.
    System.assertEquals(
      apiSettings.Event_Base_URL__c + 'test_event_123456',
      myTestEvent.Event_Url__c
    );

    Test.stopTest();
  }
}