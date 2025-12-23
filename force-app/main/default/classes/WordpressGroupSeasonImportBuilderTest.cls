@IsTest
private class WordpressGroupSeasonImportBuilderTest {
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
      Start_Date__c = Date.today().addMonths(-1),
      End_Date__c = Date.today().addMonths(2)
    );
    insert testSeason;

    Contact testBandDir = new Contact(
      FirstName = 'Johnny',
      LastName = 'Test',
      npe01__HomeEmail__c = 'jtest@candoris.com',
      npe01__Preferred_Email__c = 'Personal'
    );
    insert testBandDir;

    String contactRespString =
      '{"pagination":{"record_total":1},"data":[{"id":406,"sf_id":"' +
      testBandDir.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', contactRespString, headers));

    Account groupAcct = new Account(
      Name = 'Test Group Account',
      Short_Name__c = 'Test Group Account',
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
      Band_Director__c = testBandDir.Id,
      Twitter_URL__c = 'twitter-test'
    );
    insert groupAcct;

    String groupRespString =
      '{"pagination":{"record_total":1},"data":[{"id":123,"sf_id":"' +
      groupAcct.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', groupRespString, headers));

    Account boosterGroupAcct = new Account(
      Name = 'Boost Group Account',
      Short_Name__c = 'Boost Group Account',
      RecordTypeId = groupRecordTypeId
    );
    insert boosterGroupAcct;

    String boosterAcctRespString =
      '{"pagination":{"record_total":1},"data":[{"id":700,"sf_id":"' +
      boosterGroupAcct.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', boosterAcctRespString, headers));

    Contact indMngContact1 = new Contact(
      FirstName = 'Independent',
      MiddleName = 'Management',
      LastName = 'Contact1',
      npe01__HomeEmail__c = 'ind1@example.com',
      npe01__Preferred_Email__c = 'Personal'
    );
    insert indMngContact1;

    String contactRespString1 =
      '{"pagination":{"record_total":1},"data":[{"id":400,"sf_id":"' +
      indMngContact1.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', contactRespString1, headers));

    Contact primaryContact = new Contact(
      FirstName = 'Primary',
      LastName = 'Contact',
      npe01__HomeEmail__c = 'primary@example.com',
      npe01__Preferred_Email__c = 'Personal'
    );
    insert primaryContact;

    String contactRespString4 =
      '{"pagination":{"record_total":1},"data":[{"id":403,"sf_id":"' +
      primaryContact.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', contactRespString4, headers));

    Contact secondaryContact = new Contact(
      FirstName = 'Secondary',
      LastName = 'Contact',
      npe01__HomeEmail__c = 'secondary@example.com',
      npe01__Preferred_Email__c = 'Personal'
    );
    insert secondaryContact;

    String contactRespString5 =
      '{"pagination":{"record_total":1},"data":[{"id":404,"sf_id":"' +
      secondaryContact.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', contactRespString5, headers));

    Contact financialContact = new Contact(
      FirstName = 'Financial',
      LastName = 'Contact',
      npe01__HomeEmail__c = 'financial@example.com',
      npe01__Preferred_Email__c = 'Personal'
    );
    insert financialContact;

    String contactRespString6 =
      '{"pagination":{"record_total":1},"data":[{"id":405,"sf_id":"' +
      financialContact.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', contactRespString6, headers));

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
      Independent_Management_Contact_1__c = indMngContact1.Id,
      Financial_Contact__c = financialContact.Id,
      Booster_Group_Legal_Name__c = boosterGroupAcct.Id,
      Primary_Contact__c = primaryContact.Id,
      Additional_Audition_Information__c = 'Test Audition Information',
      Secondary_Contact__c = secondaryContact.Id
    );
    insert testGroupSeason;

    String groupSeasonRespString =
      '{"pagination":{"record_total":1},"data":[{"id":789,"sf_id":"' +
      testGroupSeason.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', groupSeasonRespString, headers));

    Test.setMock(HttpCalloutMock.class, mockQueue);
    Test.stopTest();

    List<Wordpress_Import__c> imports = [
      SELECT Id, Endpoint__c, Status__c
      FROM Wordpress_Import__c
      WHERE Endpoint__c = 'group-seasons'
    ];

    System.assertEquals('Completed', imports[0].Status__c);

    List<Group_Season__c> groupSeasonResults = [
      SELECT Id, Wordpress_Id__c, Last_Sync_Time__c
      FROM Group_Season__c
      WHERE Id = :testGroupSeason.Id
      LIMIT 1
    ];

    System.assertEquals(testSeason.Id + '_Group_789', groupSeasonResults[0].Wordpress_Id__c);
    System.assertEquals(Date.today(), groupSeasonResults[0].Last_Sync_Time__c.date());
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
      Start_Date__c = Date.today().addMonths(-1),
      End_Date__c = Date.today().addMonths(2)
    );
    insert testSeason;

    Contact testBandDir = new Contact(
      FirstName = 'Johnny',
      LastName = 'Test',
      npe01__HomeEmail__c = 'jtest@candoris.com',
      npe01__Preferred_Email__c = 'Personal'
    );
    insert testBandDir;

    Contact indMngContact1 = new Contact(
      FirstName = 'Independent',
      MiddleName = 'Management',
      LastName = 'Contact1',
      npe01__HomeEmail__c = 'ind1@example.com',
      npe01__Preferred_Email__c = 'Personal'
    );
    insert indMngContact1;

    Contact primaryContact = new Contact(
      FirstName = 'Primary',
      LastName = 'Contact',
      npe01__HomeEmail__c = 'primary@example.com',
      npe01__Preferred_Email__c = 'Personal'
    );
    insert primaryContact;

    Contact secondaryContact = new Contact(
      FirstName = 'Secondary',
      LastName = 'Contact',
      npe01__HomeEmail__c = 'secondary@example.com',
      npe01__Preferred_Email__c = 'Personal'
    );
    insert secondaryContact;

    Contact financialContact = new Contact(
      FirstName = 'Financial',
      LastName = 'Contact',
      npe01__HomeEmail__c = 'financial@example.com',
      npe01__Preferred_Email__c = 'Personal'
    );
    insert financialContact;

    String contactRespString =
      '{"pagination":{"record_total":1},"data":[{"id":406,"sf_id":"' +
      testBandDir.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', contactRespString, headers));

    String contactRespString1 =
      '{"pagination":{"record_total":1},"data":[{"id":400,"sf_id":"' +
      indMngContact1.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', contactRespString1, headers));

    String contactRespString4 =
      '{"pagination":{"record_total":1},"data":[{"id":403,"sf_id":"' +
      primaryContact.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', contactRespString4, headers));

    String contactRespString5 =
      '{"pagination":{"record_total":1},"data":[{"id":404,"sf_id":"' +
      secondaryContact.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', contactRespString5, headers));

    String contactRespString6 =
      '{"pagination":{"record_total":1},"data":[{"id":405,"sf_id":"' +
      financialContact.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', contactRespString6, headers));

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
      Band_Director__c = testBandDir.Id,
      Twitter_URL__c = 'twitter-test'
    );
    insert groupAcct;

    String groupRespString =
      '{"pagination":{"record_total":1},"data":[{"id":123,"sf_id":"' +
      groupAcct.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', groupRespString, headers));

    Account boosterGroupAcct = new Account(
      Name = 'Boost Group Account',
      Short_Name__c = 'Boost Group Account',
      RecordTypeId = groupRecordTypeId
    );
    insert boosterGroupAcct;

    String boosterAcctRespString =
      '{"pagination":{"record_total":1},"data":[{"id":700,"sf_id":"' +
      boosterGroupAcct.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', boosterAcctRespString, headers));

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
      Independent_Management_Contact_1__c = indMngContact1.Id,
      Financial_Contact__c = financialContact.Id,
      Booster_Group_Legal_Name__c = boosterGroupAcct.Id,
      Primary_Contact__c = primaryContact.Id,
      Additional_Audition_Information__c = 'Test Audition Information',
      Secondary_Contact__c = secondaryContact.Id
    );
    insert testGroupSeason;

    String groupSeasonRespString =
      '{"pagination":{"record_total":1},"data":[{"id":789,"sf_id":"' +
      testGroupSeason.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', groupSeasonRespString, headers));

    testGroupSeason.Secondary_Contact__c = financialContact.Id;
    testGroupSeason.Master_Agreement__c = false;
    update testGroupSeason;

    String groupSeasonRespString2 =
      '{"pagination":{"record_total":1},"data":[{"id":789,"sf_id":"' +
      testGroupSeason.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', groupSeasonRespString2, headers));

    Test.setMock(HttpCalloutMock.class, mockQueue);
    Test.stopTest();

    List<Wordpress_Import__c> imports = [
      SELECT Id, Endpoint__c, Status__c
      FROM Wordpress_Import__c
      WHERE Endpoint__c = 'group-seasons'
    ];

    System.assertEquals('Completed', imports[0].Status__c);

    List<Group_Season__c> groupSeasonResults = [
      SELECT Id, Wordpress_Id__c, Last_Sync_Time__c, Secondary_Contact__c, Master_Agreement__c
      FROM Group_Season__c
      WHERE Id = :testGroupSeason.Id
      LIMIT 1
    ];

    System.assertEquals(testSeason.Id + '_Group_789', groupSeasonResults[0].Wordpress_Id__c);
    System.assertEquals(financialContact.Id, groupSeasonResults[0].Secondary_Contact__c);
    System.assertEquals(false, groupSeasonResults[0].Master_Agreement__c);
    System.assertEquals(Date.today(), groupSeasonResults[0].Last_Sync_Time__c.date());
  }
}