@IsTest
private class WPGroupSeasonShowImportBuilderTest {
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

    Id groupRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
      .get('Group')
      .getRecordTypeId();

    Season__c testSeason = new Season__c(
      Name = 'Test Season',
      Start_Date__c = Date.today(),
      End_Date__c = Date.today().addYears(1)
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

    Account groupAcct = new Account(
      Name = 'Test Group Account',
      RecordTypeId = groupRecordTypeId,
      BillingStreet = '475 N Weaber St',
      BillingState = 'PA',
      BillingCity = 'Annville',
      BillingPostalCode = '17003',
      BillingCountry = 'United States',
      Division_Class__c = 'Scholastic Open',
      Phone = '5555555555',
      Website = 'https://www.candoris.com/',
      Facebook_URL__c = 'fb-test',
      Status__c = 'Active',
      Instagram_URL__c = 'ig-test',
      International_Information__c = 'Test international info',
      Snapchat_Username__c = '@testsnap',
      Division_Type__c = 'Color Guard',
      School_District_Name__c = 'Annville-Cleona School District',
      School_City__c = 'Annville',
      School_State__c = 'PA',
      School_Street__c = '520 S White Oak St',
      School_Postal_Code__c = '17003',
      School_Name__c = 'Annville-Cleona High School',
      Twitter_URL__c = 'twitter-test',
      WP_Unit_Id__c = '123'
    );
    insert groupAcct;

    String groupRespString =
      '{"pagination":{"record_total":1},"data":[{"id":123,"sf_id":"' +
      groupAcct.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', groupRespString, headers));

    Group_Season__c testGroupSeason = new Group_Season__c(
      Name = 'Test Group Season',
      Season__c = testSeason.Id,
      Group__c = groupAcct.Id,
      Accident_Medical__c = true,
      Accident_Medical_Expiration__c = Date.today().addMonths(1),
      Advisory_Board__c = true,
      Audition_Contact__c = 'Test Audition Contact',
      Master_Agreement__c = true,
      Audition_Cost__c = 25.00,
      Audition_Date__c = Date.today().addMonths(1),
      Audition_Location__c = 'Test Location',
      Championships_Contact__c = 'Test Championship Contact',
      Championships_Notes_and_Comments__c = 'Test Championship Notes and Comments',
      Combined_Schools__c = true,
      //Costume_Design__c = 'Test costume design',
      Description__c = 'Test Description',
      Director__c = 'Test Director',
      Division_Type__c = 'Color Guard',
      Division_Class__c = 'Scholastic Open',
      Event_Cell_Phone_1__c = '1111111111',
      Event_Cell_Phone_2__c = '2222222222',
      General_Liability__c = true,
      General_Liability_Expiration__c = Date.today().addMonths(1),
      Insurance__c = true,
      Insurance_Expiration__c = Date.today().addMonths(1),
      Members_Average_Age__c = '18',
      Music_License_Form__c = true,
      Notes_and_Comments__c = 'Test Notes and Comments',
      Number_of_Nights__c = 2,
      Number_of_Rooms__c = 5,
      Processing_Fee__c = 'Paid',
      Show_Title__c = 'The Candoris Show',
      Staff__c = 'Test Staff',
      Travel_Method__c = 'Fly',
      University__c = true,
      Additional_Audition_Information__c = 'Test Audition Information',
      Wordpress_Id__c = (String.valueOf(Date.today().year())) + '_789'
    );
    insert testGroupSeason;

    String groupSeasonRespString =
      '{"pagination":{"record_total":1},"data":[{"id":789,"sf_id":"' +
      testGroupSeason.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', groupSeasonRespString, headers));

    Group_Season_Show__c testGss = new Group_Season_Show__c(
      Show__c = testShow.Id,
      Group_Season__c = testGroupSeason.Id,
      Postmark_Date__c = Datetime.now(),
      Plus_Pass__c = true,
      No_Show__c = false,
      Status__c = 'Registered',
      Participation_Type__c = 'Competing'
    );
    insert testGss;

    String groupSeasonShowRespString =
      '{"pagination":{"record_total":1},"data":[{"id":2121,"sf_id":"' +
      testGss.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', groupSeasonShowRespString, headers));

    Test.setMock(HttpCalloutMock.class, mockQueue);
    Test.stopTest();

    List<Wordpress_Import__c> imports = [
      SELECT Id, Endpoint__c, Status__c
      FROM Wordpress_Import__c
      WHERE Endpoint__c = 'group-season-shows'
    ];

    System.assertEquals('Completed', imports[0].Status__c);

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

    System.assertEquals('2121', groupSeasonShowResults[0].Wordpress_Id__c);
    System.assertEquals(Date.today(), groupSeasonShowResults[0].Last_Sync_Time__c.date());
  }

  @IsTest
  static void testUpdate() {
    Map<String, String> headers = new Map<String, String>{
      'Content-Type' => 'application/json; Charset=UTF-8'
    };
    HttpMockQueueContainer mockQueue = new HttpMockQueueContainer();

    Test.startTest();

    Id groupRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
      .get('Group')
      .getRecordTypeId();

    Season__c testSeason = new Season__c(
      Name = 'Test Season',
      Start_Date__c = Date.today(),
      End_Date__c = Date.today().addYears(1)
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

    Account groupAcct = new Account(
      Name = 'Test Group Account',
      RecordTypeId = groupRecordTypeId,
      BillingStreet = '475 N Weaber St',
      BillingState = 'PA',
      BillingCity = 'Annville',
      BillingPostalCode = '17003',
      BillingCountry = 'United States',
      Division_Class__c = 'Scholastic Open',
      Phone = '5555555555',
      Website = 'https://www.candoris.com/',
      Facebook_URL__c = 'fb-test',
      Status__c = 'Active',
      Instagram_URL__c = 'ig-test',
      International_Information__c = 'Test international info',
      Snapchat_Username__c = '@testsnap',
      Division_Type__c = 'Color Guard',
      School_District_Name__c = 'Annville-Cleona School District',
      School_City__c = 'Annville',
      School_State__c = 'PA',
      School_Street__c = '520 S White Oak St',
      School_Postal_Code__c = '17003',
      School_Name__c = 'Annville-Cleona High School',
      Twitter_URL__c = 'twitter-test',
      WP_Unit_Id__c = '123'
    );
    insert groupAcct;

    String groupRespString =
      '{"pagination":{"record_total":1},"data":[{"id":123,"sf_id":"' +
      groupAcct.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', groupRespString, headers));

    Group_Season__c testGroupSeason = new Group_Season__c(
      Name = 'Test Group Season',
      Season__c = testSeason.Id,
      Group__c = groupAcct.Id,
      Accident_Medical__c = true,
      Accident_Medical_Expiration__c = Date.today().addMonths(1),
      Advisory_Board__c = true,
      Audition_Contact__c = 'Test Audition Contact',
      Master_Agreement__c = true,
      Audition_Cost__c = 25.00,
      Audition_Date__c = Date.today().addMonths(1),
      Audition_Location__c = 'Test Location',
      Championships_Contact__c = 'Test Championship Contact',
      Championships_Notes_and_Comments__c = 'Test Championship Notes and Comments',
      Combined_Schools__c = true,
      //Costume_Design__c = 'Test costume design',
      Description__c = 'Test Description',
      Director__c = 'Test Director',
      Division_Type__c = 'Color Guard',
      Division_Class__c = 'Scholastic Open',
      Event_Cell_Phone_1__c = '1111111111',
      Event_Cell_Phone_2__c = '2222222222',
      General_Liability__c = true,
      General_Liability_Expiration__c = Date.today().addMonths(1),
      Insurance__c = true,
      Insurance_Expiration__c = Date.today().addMonths(1),
      Members_Average_Age__c = '18',
      Music_License_Form__c = true,
      Notes_and_Comments__c = 'Test Notes and Comments',
      Number_of_Nights__c = 2,
      Number_of_Rooms__c = 5,
      Processing_Fee__c = 'Paid',
      Show_Title__c = 'The Candoris Show',
      Staff__c = 'Test Staff',
      Travel_Method__c = 'Fly',
      University__c = true,
      Additional_Audition_Information__c = 'Test Audition Information',
      Wordpress_Id__c = (String.valueOf(Date.today().year())) + '_789'
    );
    insert testGroupSeason;

    String groupSeasonRespString =
      '{"pagination":{"record_total":1},"data":[{"id":789,"sf_id":"' +
      testGroupSeason.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', groupSeasonRespString, headers));

    Group_Season_Show__c testGss = new Group_Season_Show__c(
      Show__c = testShow.Id,
      Group_Season__c = testGroupSeason.Id,
      Postmark_Date__c = Datetime.now(),
      Plus_Pass__c = true,
      No_Show__c = false,
      Status__c = 'Registered',
      Participation_Type__c = 'Competing'
    );
    insert testGss;

    String groupSeasonShowRespString1 =
      '{"pagination":{"record_total":1},"data":[{"id":2121,"sf_id":"' +
      testGss.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', groupSeasonShowRespString1, headers));

    testGss.No_Show__c = true;
    update testGss;

    String groupSeasonShowRespString2 =
      '{"pagination":{"record_total":1},"data":[{"id":2121,"sf_id":"' +
      testGss.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', groupSeasonShowRespString2, headers));

    Test.setMock(HttpCalloutMock.class, mockQueue);
    Test.stopTest();

    List<Wordpress_Import__c> imports = [
      SELECT Id, Endpoint__c, Status__c
      FROM Wordpress_Import__c
      WHERE Endpoint__c = 'group-season-shows'
    ];

    System.assertEquals('Completed', imports[0].Status__c);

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

    System.assertEquals(true, groupSeasonShowResults[0].No_Show__c);
    System.assertEquals('2121', groupSeasonShowResults[0].Wordpress_Id__c);
    System.assertEquals(Date.today(), groupSeasonShowResults[0].Last_Sync_Time__c.date());
  }
}