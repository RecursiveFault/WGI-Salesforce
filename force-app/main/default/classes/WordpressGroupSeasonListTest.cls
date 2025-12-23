@IsTest
private class WordpressGroupSeasonListTest {
  @TestSetup
  static void makeData() {
    WordpressTestHelper.createCustomSettings();
  }

  @IsTest
  static void testGetClosestSeason() {
    WordpressTestHelper.turnOffIntegration();

    List<Season__c> testSeasons = new List<Season__c>();

    Season__c currentSeason = new Season__c(
      Name = 'Current Season',
      Start_Date__c = Date.today().addMonths(-1),
      End_Date__c = Date.today().addMonths(1)
    );
    testSeasons.add(currentSeason);

    Test.startTest();

    Test.stopTest();
  }

  @IsTest
  static void testProcessExportRecords() {
    Map<String, String> headers = new Map<String, String>{
      'Content-Type' => 'application/json; Charset=UTF-8'
    };
    HttpMockQueueContainer mockQueue = new HttpMockQueueContainer();
    List<WordpressGroupSeason> groupSeasons = new List<WordpressGroupSeason>();
    Id groupRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
      .get('Group')
      .getRecordTypeId();

    Season__c testSeason = new Season__c(
      Name = 'Test Season',
      Start_Date__c = Date.today(),
      End_Date__c = Date.today().addMonths(1)
    );
    insert testSeason;

    Test.startTest();
    List<Account> testAccounts = new List<Account>();

    Account testIndependentGroupAcct = new Account(
      Name = 'Test Group Account',
      Division_Type__c = 'Color Guard',
      Division_Class__c = 'Independent Open A',
      RecordTypeId = groupRecordTypeId,
      WP_Unit_Id__c = '100'
    );
    testAccounts.add(testIndependentGroupAcct);

    Account testScholasticGroupAcct = new Account(
      Name = 'Test Group Account',
      Division_Type__c = 'Color Guard',
      Division_Class__c = 'Scholastic Open A',
      RecordTypeId = groupRecordTypeId,
      WP_Unit_Id__c = '101'
    );
    testAccounts.add(testScholasticGroupAcct);

    insert testAccounts;

    String groupRespString1 =
      '{"pagination":{"record_total":1},"data":[{"id":100,"sf_id":"' +
      testIndependentGroupAcct.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', groupRespString1, headers));

    String groupRespString2 =
      '{"pagination":{"record_total":1},"data":[{"id":101,"sf_id":"' +
      testScholasticGroupAcct.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', groupRespString2, headers));

    List<Contact> testContacts = new List<Contact>();

    Contact imc1 = new Contact(
      FirstName = 'IMC',
      LastName = 'One',
      npe01__HomeEmail__c = 'imc1@example.com',
      npe01__Preferred_Email__c = 'Personal',
      npe01__PreferredPhone__c = 'Home',
      HomePhone = '7171111111',
      Wordpress_Id__c = '400'
    );
    testContacts.add(imc1);

    Contact imc2 = new Contact(
      FirstName = 'IMC',
      LastName = 'Two',
      npe01__HomeEmail__c = 'imc2@example.com',
      npe01__Preferred_Email__c = 'Personal',
      npe01__PreferredPhone__c = 'Home',
      HomePhone = '7172222222',
      Wordpress_Id__c = '401'
    );
    testContacts.add(imc2);

    Contact imc3 = new Contact(
      FirstName = 'IMC',
      LastName = 'Three',
      npe01__HomeEmail__c = 'imc3@example.com',
      npe01__Preferred_Email__c = 'Personal',
      npe01__PreferredPhone__c = 'Home',
      HomePhone = '7173333333',
      Wordpress_Id__c = '402'
    );
    testContacts.add(imc3);

    Contact testPrimaryContact = new Contact(
      FirstName = 'Test',
      LastName = 'Primary',
      npe01__HomeEmail__c = 'primary@example.com',
      npe01__Preferred_Email__c = 'Personal',
      npe01__PreferredPhone__c = 'Home',
      HomePhone = '7174444444',
      Wordpress_Id__c = '403'
    );
    testContacts.add(testPrimaryContact);

    Contact testSecondaryContact = new Contact(
      FirstName = 'Test',
      LastName = 'Secondary',
      npe01__HomeEmail__c = 'secondary@example.com',
      npe01__Preferred_Email__c = 'Personal',
      npe01__PreferredPhone__c = 'Home',
      HomePhone = '7175555555',
      Wordpress_Id__c = '404'
    );
    testContacts.add(testSecondaryContact);

    Contact testFinancialContact = new Contact(
      FirstName = 'Test',
      LastName = 'Financial',
      npe01__HomeEmail__c = 'financial@example.com',
      npe01__Preferred_Email__c = 'Personal',
      npe01__PreferredPhone__c = 'Home',
      HomePhone = '7176666666',
      Wordpress_Id__c = '405'
    );
    testContacts.add(testFinancialContact);

    insert testContacts;

    String imcRespString1 =
      '{"pagination":{"record_total":1},"data":[{"id":400,"sf_id":"' +
      imc1.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', imcRespString1, headers));

    String imcRespString2 =
      '{"pagination":{"record_total":1},"data":[{"id":401,"sf_id":"' +
      imc2.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', imcRespString2, headers));

    String imcRespString3 =
      '{"pagination":{"record_total":1},"data":[{"id":402,"sf_id":"' +
      imc3.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', imcRespString3, headers));

    String primaryContactRespString =
      '{"pagination":{"record_total":1},"data":[{"id":403,"sf_id":"' +
      testPrimaryContact.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', primaryContactRespString, headers));

    String secondaryContactRespString =
      '{"pagination":{"record_total":1},"data":[{"id":404,"sf_id":"' +
      testSecondaryContact.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', secondaryContactRespString, headers));

    String financialContactRespString =
      '{"pagination":{"record_total":1},"data":[{"id":405,"sf_id":"' +
      testFinancialContact.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', financialContactRespString, headers));

    WordpressGroupSeason wgs1 = new WordpressGroupSeason();
    wgs1.unitid = '100';
    wgs1.accident_medical_expiry = String.valueOf(Date.today().addMonths(1));
    wgs1.accident_medical = '1';
    wgs1.fullname = 'Test Wordpress Group Season 1';
    wgs1.advisory_board = '1';
    wgs1.audition_cost = 10.00;
    wgs1.audition_date = String.valueOf(Date.today());
    wgs1.audition_location = 'Annville, PA';
    wgs1.person_incharge = 'Jane Doe';
    wgs1.combined_schools = '1';
    wgs1.costume_design_vid = 'Test Costume Design';
    wgs1.notes = 'Test Notes';
    wgs1.director = 'Test Director';
    wgs1.classname = 'Independent Open';
    wgs1.cell1 = '1111111111';
    wgs1.cell2 = '2222222222';
    wgs1.general_liability = '1';
    wgs1.audition_additionalinfo = 'Test Additional Info';
    wgs1.general_liability_expiry = String.valueOf(Date.today().addMonths(1));
    wgs1.primary_contact_id = '403';
    wgs1.secondary_contact_id = '404';
    wgs1.financial_contact_id = '405';
    wgs1.imc_first_name = 'IMC One';
    wgs1.imc_first_email = 'imc1@example.com';
    wgs1.imc_first_phone = '7171111111';
    wgs1.imc_second_name = 'IMC Two';
    wgs1.imc_second_email = 'imc2@example.com';
    wgs1.imc_second_phone = '7172222222';
    wgs1.imc_third_name = 'IMC Three';
    wgs1.imc_third_email = 'imc3@example.com';
    wgs1.imc_first_phone = '7173333333';
    wgs1.insurance = '1';
    wgs1.insurance_expiry = String.valueOf(Date.today().addMonths(1));
    wgs1.subtype = 'Independent';
    wgs1.type = 'Color Guard';
    wgs1.liability_and_media_release_form = '1';
    wgs1.avg_age = '15';
    wgs1.music_license_form = '1';
    wgs1.performer_release_form = '1';
    wgs1.marching_member = 'Test Marching Members';
    wgs1.notes_or_comments = 'Test Notes or Comments';
    wgs1.show_title = 'Test Show Title';
    wgs1.number_of_nights = 5;
    wgs1.number_of_rooms = 5;
    wgs1.set_design_vid = 'Test Set Design';
    wgs1.staff = 'Test Staff';
    wgs1.membership_paid = '1';
    wgs1.audition_contact = 'Test Audition Contact';
    wgs1.transportation = 'fly';
    wgs1.is_university = '1';
    wgs1.show_description = 'Test Show Description';

    String groupSeasonRespString = '{"pagination":{"record_total":1},"data":[{"id":100,"sf_id":null,"message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', groupSeasonRespString, headers));

    groupSeasons.add(wgs1);

    WordpressPagination testPagination = new WordpressPagination();
    testPagination.record_limit = 1;
    testPagination.record_offset = 1;
    testPagination.record_total = 1;

    WordpressGroupSeasonList wol = new WordpressGroupSeasonList();
    wol.pagination = testPagination;
    wol.data = groupSeasons;

    wol.processExportRecords();

    Test.setMock(HttpCalloutMock.class, mockQueue);
    Test.stopTest();

    List<Group_Season__c> groupSeasonResults = [
      SELECT
        Id,
        Name,
        Accident_Medical__c,
        Accident_Medical_Expiration__c,
        Advisory_Board__c,
        Audition_Cost__c,
        Audition_Date__c,
        Audition_Location__c,
        Championships_Contact__c,
        Championships_Notes_and_Comments__c,
        Combined_Schools__c,
        Description__c,
        Director__c,
        Division_Class__c,
        Division_Type__c,
        Event_Cell_Phone_1__c,
        Event_Cell_Phone_2__c,
        General_Liability__c,
        Additional_Audition_Information__c,
        General_Liability_Expiration__c,
        Primary_Contact__c,
        Secondary_Contact__c,
        Financial_Contact__c,
        Independent_Management_Contact_1__c,
        Independent_Management_Contact_2__c,
        Independent_Management_Contact_3__c,
        Insurance__c,
        Insurance_Expiration__c,
        Marching_Members__c,
        Master_Agreement__c,
        Members_Average_Age__c,
        Music_License_Form__c,
        Notes_and_Comments__c,
        Show_Title__c,
        Number_of_Nights__c,
        Number_of_Rooms__c,
        Staff__c,
        Processing_Fee__c,
        Audition_Contact__c,
        Travel_Method__c,
        University__c,
        Performer_Release_Form__c,
        Last_Sync_Time__c,
        Wordpress_Id__c
      FROM Group_Season__c
    ];

    for (Group_Season__c gs : groupSeasonResults) {
      if (gs.Wordpress_Id__c == (String.valueOf(Date.today().year()) + '_100')) {
        System.assertEquals('Test Wordpress Group Season 1', gs.Name);
        System.assertEquals(true, gs.Accident_Medical__c);
        System.assertEquals(Date.today().addMonths(1), gs.Accident_Medical_Expiration__c);
        System.assertEquals(true, gs.Advisory_Board__c);
        System.assertEquals(10.00, gs.Audition_Cost__c);
        System.assertEquals(Date.today(), gs.Audition_Date__c);
        System.assertEquals('Annville, PA', gs.Audition_Location__c);
        System.assertEquals('Jane Doe', gs.Championships_Contact__c);
        System.assertEquals('Test Notes or Comments', gs.Championships_Notes_and_Comments__c);
        System.assertEquals(true, gs.Combined_Schools__c);
        //System.assertEquals('Test Costume Design', gs.Costume_Design__c);
        System.assertEquals('Test Notes', gs.Description__c);
        System.assertEquals('Test Director', gs.Director__c);
        System.assertEquals('Independent Open', gs.Division_Class__c);
        System.assertEquals('Color Guard', gs.Division_Type__c);
        System.assertEquals('(111) 111-1111', gs.Event_Cell_Phone_1__c);
        System.assertEquals('(222) 222-2222', gs.Event_Cell_Phone_2__c);
        System.assertEquals(true, gs.General_Liability__c);
        System.assertEquals(true, gs.Performer_Release_Form__c);
        System.assertEquals('Test Additional Info', gs.Additional_Audition_Information__c);
        System.assertEquals(Date.today().addMonths(1), gs.General_Liability_Expiration__c);
        System.assertEquals(testPrimaryContact.Id, gs.Primary_Contact__c);
        System.assertEquals(testSecondaryContact.Id, gs.Secondary_Contact__c);
        System.assertEquals(testFinancialContact.Id, gs.Financial_Contact__c);
        System.assertEquals(imc1.Id, gs.Independent_Management_Contact_1__c);
        System.assertEquals(imc2.Id, gs.Independent_Management_Contact_2__c);
        System.assertEquals(imc3.Id, gs.Independent_Management_Contact_3__c);
        System.assertEquals(true, gs.Insurance__c);
        System.assertEquals(Date.today().addMonths(1), gs.Insurance_Expiration__c);
        System.assertEquals('Test Marching Members', gs.Marching_Members__c);
        System.assertEquals(true, gs.Master_Agreement__c);
        System.assertEquals('15', gs.Members_Average_Age__c);
        System.assertEquals(true, gs.Music_License_Form__c);
        System.assertEquals('Test Show Description', gs.Notes_and_Comments__c);
        System.assertEquals('Test Show Title', gs.Show_Title__c);
        System.assertEquals(5, gs.Number_of_Nights__c);
        System.assertEquals(5, gs.Number_of_Rooms__c);
        //System.assertEquals('Test Set Design', gs.Set_Design__c);
        System.assertEquals('Test Staff', gs.Staff__c);
        System.assertEquals('Paid', gs.Processing_Fee__c);
        System.assertEquals('Test Audition Contact', gs.Audition_Contact__c);
        System.assertEquals('Fly', gs.Travel_Method__c);
        System.assertEquals(true, gs.University__c);
        System.assertEquals(Date.today(), gs.Last_Sync_Time__c.date());
      }
    }
  }

  @IsTest
  static void testNonExistingImcContacts() {
    Map<String, String> headers = new Map<String, String>{
      'Content-Type' => 'application/json; Charset=UTF-8'
    };
    HttpMockQueueContainer mockQueue = new HttpMockQueueContainer();
    List<WordpressGroupSeason> groupSeasons = new List<WordpressGroupSeason>();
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

    Account testIndependentGroupAcct = new Account(
      Name = 'Test Group Account',
      Division_Type__c = 'Color Guard',
      Division_Class__c = 'Independent Open A',
      RecordTypeId = groupRecordTypeId,
      WP_Unit_Id__c = '100'
    );
    insert testIndependentGroupAcct;

    String groupRespString1 =
      '{"pagination":{"record_total":1},"data":[{"id":100,"sf_id":"' +
      testIndependentGroupAcct.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', groupRespString1, headers));

    Account testScholasticGroupAcct = new Account(
      Name = 'Test Group Account',
      Division_Type__c = 'Color Guard',
      Division_Class__c = 'Scholastic Open',
      RecordTypeId = groupRecordTypeId,
      WP_Unit_Id__c = '101'
    );
    insert testScholasticGroupAcct;

    String groupRespString2 =
      '{"pagination":{"record_total":1},"data":[{"id":101,"sf_id":"' +
      testScholasticGroupAcct.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', groupRespString2, headers));

    Group_Season__c testGroupSeason = new Group_Season__c(
      Group__c = testScholasticGroupAcct.Id,
      Season__c = testSeason.Id,
      Name = 'Test Group Season',
      Division_Type__c = 'Color Guard',
      Division_Class__c = 'Scholastic Open',
      Wordpress_Id__c = testSeason.Id + '_Group_101'
    );
    insert testGroupSeason;

    String groupSeasonRespString1 =
      '{"pagination":{"record_total":1},"data":[{"id":101,"sf_id":"' +
      testGroupSeason.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', groupSeasonRespString1, headers));

    Contact testPrimaryContact = new Contact(
      FirstName = 'Test',
      LastName = 'Primary',
      npe01__HomeEmail__c = 'primary@example.com',
      npe01__Preferred_Email__c = 'Personal',
      npe01__PreferredPhone__c = 'Home',
      HomePhone = '7174444444',
      Wordpress_Id__c = '403'
    );
    insert testPrimaryContact;

    String primaryContactRespString =
      '{"pagination":{"record_total":1},"data":[{"id":403,"sf_id":"' +
      testPrimaryContact.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', primaryContactRespString, headers));

    Contact testSecondaryContact = new Contact(
      FirstName = 'Test',
      LastName = 'Secondary',
      npe01__HomeEmail__c = 'secondary@example.com',
      npe01__Preferred_Email__c = 'Personal',
      npe01__PreferredPhone__c = 'Home',
      HomePhone = '7175555555',
      Wordpress_Id__c = '404'
    );
    insert testSecondaryContact;

    String secondaryContactRespString =
      '{"pagination":{"record_total":1},"data":[{"id":404,"sf_id":"' +
      testSecondaryContact.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', secondaryContactRespString, headers));

    Contact testFinancialContact = new Contact(
      FirstName = 'Test',
      LastName = 'Financial',
      npe01__HomeEmail__c = 'financial@example.com',
      npe01__Preferred_Email__c = 'Personal',
      npe01__PreferredPhone__c = 'Home',
      HomePhone = '7176666666',
      Wordpress_Id__c = '405'
    );
    insert testFinancialContact;

    String financialContactRespString =
      '{"pagination":{"record_total":1},"data":[{"id":405,"sf_id":"' +
      testFinancialContact.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', financialContactRespString, headers));

    WordpressGroupSeason wgs1 = new WordpressGroupSeason();
    wgs1.unitid = '100';
    wgs1.accident_medical_expiry = String.valueOf(Date.today().addMonths(1));
    wgs1.accident_medical = '1';
    wgs1.fullname = 'Test Wordpress Group Season 1';
    wgs1.advisory_board = '1';
    wgs1.audition_cost = 10.00;
    wgs1.audition_date = String.valueOf(Date.today());
    wgs1.audition_location = 'Annville, PA';
    wgs1.person_incharge = 'Jane Doe';
    wgs1.combined_schools = '1';
    wgs1.costume_design_vid = 'Test Costume Design';
    wgs1.notes = 'Test Notes';
    wgs1.director = 'Test Director';
    wgs1.classname = 'Independent Open';
    wgs1.cell1 = '1111111111';
    wgs1.cell2 = '2222222222';
    wgs1.general_liability = '1';
    wgs1.audition_additionalinfo = 'Test Additional Info';
    wgs1.general_liability_expiry = String.valueOf(Date.today().addMonths(1));
    wgs1.primary_contact_id = '403';
    wgs1.secondary_contact_id = '404';
    wgs1.financial_contact_id = '405';
    wgs1.imc_first_name = 'IMC One';
    wgs1.imc_first_email = 'imc1@example.com';
    wgs1.imc_first_phone = '7171111111';
    wgs1.imc_second_name = 'IMC Two';
    wgs1.imc_second_email = 'imc2@example.com';
    wgs1.imc_second_phone = '7172222222';
    wgs1.imc_third_name = 'IMC Three';
    wgs1.imc_third_email = 'imc3@example.com';
    wgs1.imc_third_phone = '7173333333';
    wgs1.insurance = '1';
    wgs1.insurance_expiry = String.valueOf(Date.today().addMonths(1));
    wgs1.subtype = 'Independent';
    wgs1.type = 'Color Guard';
    wgs1.liability_and_media_release_form = '1';
    wgs1.avg_age = '15';
    wgs1.music_license_form = '1';
    wgs1.marching_member = 'Test Marching Members';
    wgs1.notes_or_comments = 'Test Notes or Comments';
    wgs1.show_title = 'Test Show Title';
    wgs1.number_of_nights = 5;
    wgs1.number_of_rooms = 5;
    wgs1.set_design_vid = 'Test Set Design';
    wgs1.staff = 'Test Staff';
    wgs1.membership_paid = '1';
    wgs1.audition_contact = 'Test Audition Contact';
    wgs1.transportation = 'fly';
    wgs1.is_university = '1';
    wgs1.financial_contact_name = 'Test Financial';
    wgs1.show_description = 'Test Show Description';

    String groupSeasonRespString2 = '{"pagination":{"record_total":1},"data":[{"id":100,"sf_id":null,"message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', groupSeasonRespString2, headers));

    WordpressGroupSeason wgs2 = new WordpressGroupSeason();
    wgs2.unitid = '101';
    wgs2.type = 'Color Guard';
    wgs2.subtype = 'Scholastic';
    wgs2.classname = 'Scholastic Open';
    wgs2.imc_first_name = 'IMC Four';
    wgs2.imc_first_email = 'imc4@example.com';
    wgs2.imc_first_phone = '7174444444';

    String groupSeasonRespString3 =
      '{"pagination":{"record_total":1},"data":[{"id":101,"sf_id":"' +
      testGroupSeason.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', groupSeasonRespString3, headers));

    groupSeasons.add(wgs1);
    groupSeasons.add(wgs2);

    WordpressPagination testPagination = new WordpressPagination();
    testPagination.record_limit = 1;
    testPagination.record_offset = 1;
    testPagination.record_total = 1;

    WordpressGroupSeasonList wol = new WordpressGroupSeasonList();
    wol.pagination = testPagination;
    wol.data = groupSeasons;

    wol.processExportRecords();

    List<Contact> imcContacts = [SELECT Id FROM Contact WHERE FirstName = 'IMC'];

    for (Integer i = 0; i < imcContacts.size(); i++) {
      String imcRespString =
        '{"pagination":{"record_total":1},"data":[{"id":40' +
        i +
        ',"sf_id":"' +
        imcContacts.get(i).Id +
        '","message":""}]}';
      mockQueue.addResponseMock(new HttpMock(200, 'Complete', imcRespString, headers));
    }

    Test.setMock(HttpCalloutMock.class, mockQueue);
    Test.stopTest();

    List<Group_Season__c> groupSeasonResults = [
      SELECT
        Id,
        Name,
        Accident_Medical__c,
        Accident_Medical_Expiration__c,
        Advisory_Board__c,
        Audition_Cost__c,
        Audition_Date__c,
        Audition_Location__c,
        Championships_Contact__c,
        Championships_Notes_and_Comments__c,
        Combined_Schools__c,
        //Costume_Design__c,
        Description__c,
        Director__c,
        Division_Class__c,
        Division_Type__c,
        Event_Cell_Phone_1__c,
        Event_Cell_Phone_2__c,
        General_Liability__c,
        Additional_Audition_Information__c,
        General_Liability_Expiration__c,
        Primary_Contact__c,
        Secondary_Contact__c,
        Financial_Contact__c,
        Independent_Management_Contact_1__c,
        Independent_Management_Contact_2__c,
        Independent_Management_Contact_3__c,
        Insurance__c,
        Insurance_Expiration__c,
        Marching_Members__c,
        Master_Agreement__c,
        Members_Average_Age__c,
        Music_License_Form__c,
        Notes_and_Comments__c,
        Show_Title__c,
        Number_of_Nights__c,
        Number_of_Rooms__c,
        //Set_Design__c,
        Staff__c,
        Processing_Fee__c,
        Audition_Contact__c,
        Travel_Method__c,
        University__c,
        Last_Sync_Time__c,
        Wordpress_Id__c
      FROM Group_Season__c
    ];

    List<Contact> contacts = [SELECT Id, FirstName, LastName, Email, Phone FROM Contact];

    for (Group_Season__c gs : groupSeasonResults) {
      if (gs.Wordpress_Id__c == (String.valueOf(Date.today().year()) + '_100')) {
        System.assertEquals('Test Wordpress Group Season 1', gs.Name);
        System.assertEquals(true, gs.Accident_Medical__c);
        System.assertEquals(Date.today().addMonths(1), gs.Accident_Medical_Expiration__c);
        System.assertEquals(true, gs.Advisory_Board__c);
        System.assertEquals(10.00, gs.Audition_Cost__c);
        System.assertEquals(Date.today(), gs.Audition_Date__c);
        System.assertEquals('Annville, PA', gs.Audition_Location__c);
        System.assertEquals('Jane Doe', gs.Championships_Contact__c);
        System.assertEquals('Test Notes or Comments', gs.Championships_Notes_and_Comments__c);
        System.assertEquals(true, gs.Combined_Schools__c);
        //System.assertEquals('Test Costume Design', gs.Costume_Design__c);
        System.assertEquals('Test Notes', gs.Description__c);
        System.assertEquals('Test Director', gs.Director__c);
        System.assertEquals('Independent Open', gs.Division_Class__c);
        System.assertEquals('Color Guard', gs.Division_Type__c);
        System.assertEquals('(111) 111-1111', gs.Event_Cell_Phone_1__c);
        System.assertEquals('(222) 222-2222', gs.Event_Cell_Phone_2__c);
        System.assertEquals(true, gs.General_Liability__c);
        System.assertEquals('Test Additional Info', gs.Additional_Audition_Information__c);
        System.assertEquals(Date.today().addMonths(1), gs.General_Liability_Expiration__c);
        System.assertEquals(testPrimaryContact.Id, gs.Primary_Contact__c);
        System.assertEquals(testSecondaryContact.Id, gs.Secondary_Contact__c);
        System.assertEquals(testFinancialContact.Id, gs.Financial_Contact__c);
        System.assertEquals(true, gs.Insurance__c);
        System.assertEquals(Date.today().addMonths(1), gs.Insurance_Expiration__c);
        System.assertEquals('Test Marching Members', gs.Marching_Members__c);
        System.assertEquals(true, gs.Master_Agreement__c);
        System.assertEquals('15', gs.Members_Average_Age__c);
        System.assertEquals(true, gs.Music_License_Form__c);
        System.assertEquals('Test Show Description', gs.Notes_and_Comments__c);
        System.assertEquals('Test Show Title', gs.Show_Title__c);
        System.assertEquals(5, gs.Number_of_Nights__c);
        System.assertEquals(5, gs.Number_of_Rooms__c);
        System.assertEquals('Test Staff', gs.Staff__c);
        System.assertEquals('Paid', gs.Processing_Fee__c);
        System.assertEquals('Test Audition Contact', gs.Audition_Contact__c);
        System.assertEquals('Fly', gs.Travel_Method__c);
        System.assertEquals(true, gs.University__c);
        System.assertEquals(Date.today(), gs.Last_Sync_Time__c.date());

        for (Contact c : contacts) {
          if (c.FirstName == 'IMC' && c.LastName == 'One') {
            System.assertEquals(c.Id, gs.Independent_Management_Contact_1__c);
            System.assertEquals('imc1@example.com', c.Email);
            System.assertEquals('(717) 111-1111', c.Phone);
          } else if (c.FirstName == 'IMC' && c.LastName == 'Two') {
            System.assertEquals(c.Id, gs.Independent_Management_Contact_2__c);
            System.assertEquals('imc2@example.com', c.Email);
            System.assertEquals('(717) 222-2222', c.Phone);
          } else if (c.FirstName == 'IMC' && c.LastName == 'Three') {
            System.assertEquals(c.Id, gs.Independent_Management_Contact_3__c);
            System.assertEquals('imc3@example.com', c.Email);
            System.assertEquals('(717) 333-3333', c.Phone);
          }
        }
      } else if (gs.Wordpress_Id__c == (String.valueOf(Date.today().year()) + '_101')) {
        for (Contact c : contacts) {
          if (c.FirstName == 'IMC' && c.LastName == 'Four') {
            System.assertEquals(c.Id, gs.Independent_Management_Contact_1__c);
            System.assertEquals('imc4@example.com', c.Email);
            System.assertEquals('(717) 444-4444', c.Phone);
          }
        }
      }
    }
  }
}