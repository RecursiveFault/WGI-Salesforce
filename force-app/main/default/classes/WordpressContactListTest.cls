@IsTest
private class WordpressContactListTest {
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
    List<WordpressContact> contacts = new List<WordpressContact>();

    Test.startTest();

    WordpressContact wc1 = new WordpressContact();
    wc1.Address = '475 N Weaber St';
    wc1.Address2 = 'Suite 1';
    wc1.alternate_email = 'alternate@test.com';
    wc1.CellPhone = '7175551234';
    wc1.City = 'Annville';
    wc1.Country = 'US';
    wc1.DayPhone = '7175554321';
    wc1.Dob = '';
    wc1.Email = 'email@test.com';
    wc1.EmergencyContact = 'Jerry Test';
    wc1.EmergencyContactPhone = '7175556789';
    wc1.EmergencyRelationship = 'Brother';
    wc1.EveningPhone = '7175556473';
    wc1.Fax = '7175559134';
    wc1.FirstName = 'John';
    wc1.Gender = 'Male';
    wc1.LastName = 'Smith';
    wc1.MiddleName = 'Adam';
    wc1.State = 'PA';
    wc1.Usertype = '';
    wc1.wp_id = '123';
    wc1.Zip = '17003';
    wc1.contact_cat_name = '';
    wc1.contact_cat_name_cg_event_partner = '';
    wc1.contact_cat_name_cg_steering_commitee = '';
    wc1.contact_cat_name_contest_administrator = '';
    wc1.contact_cat_name_contest_administrator = '';
    wc1.contact_cat_name_e_board = '';
    wc1.contact_cat_name_perc_event_partner = '';
    wc1.contact_cat_name_perc_steering_commitee = '';
    wc1.contact_cat_name_tabulator = '';
    wc1.contact_cat_name_volunteer = '';
    wc1.contact_cat_name_wgi_board = '';
    wc1.contact_cat_name_wgi_hof = '';
    wc1.contact_cat_name_winds_event_partner = '';
    wc1.contact_cat_name_winds_steering_commitee = '';
    wc1.contact_type = '';
    wc1.captionname = '';
    wc1.captiongroupname = 'wgi,Colorguard,Equipment;wgi,Colorguard,Movement;wgi,Colorguard,Design Analysis;wgi,Colorguard,General Effect;wgi,Percussion,Effect-Music;wgi,Percussion,Effect-Visual;wgi,Percussion,Music;wgi,Percussion,T&P;wgi,Winds,Music Analysis;wgi,Winds,Overall Effect;wgi,Winds,T&P;wgi,Winds,Visual Analysis;circuit,Colorguard,Design Analysis;circuit,Colorguard,Equipment;circuit,Colorguard,General Effect;circuit,Percussion,Effect-Visual;circuit,Percussion,Music;circuit,Percussion,T&P;circuit,Winds,Overall Effect;circuit,Winds,T&P;circuit,Winds,Visual Analysis';
    wc1.captionInfo = '';
    wc1.judgestatus = 'working';
    wc1.judge_bio = 'test judge bio';
    wc1.TSA_precheckNO = 'ABC123';
    wc1.circuit_judgestatus = '';
    wc1.is_volunteer = '1';

    WordpressContact wc2 = new WordpressContact();
    wc2.Address = '475 N Weaber St';
    wc2.Address2 = '';
    wc2.alternate_email = 'alternate2@test.com';
    wc2.CellPhone = '7175551234';
    wc2.City = 'Annville';
    wc2.Country = 'US';
    wc2.DayPhone = '';
    wc2.Dob = '';
    wc2.Email = 'email2@test.com';
    wc2.EmergencyContact = 'Jerry Example';
    wc2.EmergencyContactPhone = '7175556759';
    wc2.EmergencyRelationship = 'Brother';
    wc2.EveningPhone = '7175551473';
    wc2.Fax = '7175559174';
    wc2.FirstName = 'Jane';
    wc2.Gender = 'Female';
    wc2.LastName = 'Smith';
    wc2.MiddleName = 'Adam';
    wc2.State = 'PA';
    wc2.Usertype = '';
    wc2.wp_id = '1234';
    wc2.Zip = '17003';
    wc2.contact_cat_name = 'Announcer;CG Event Partner;CG Steering Committee;Contest Administrator;Tabulator';
    wc2.contact_cat_name_cg_event_partner = '';
    wc2.contact_cat_name_cg_steering_commitee = '';
    wc2.contact_cat_name_contest_administrator = '';
    wc2.contact_cat_name_contest_administrator = '';
    wc2.contact_cat_name_e_board = '';
    wc2.contact_cat_name_perc_event_partner = '';
    wc2.contact_cat_name_perc_steering_commitee = '';
    wc2.contact_cat_name_tabulator = '';
    wc2.contact_cat_name_volunteer = '';
    wc2.contact_cat_name_wgi_board = '';
    wc2.contact_cat_name_wgi_hof = '';
    wc2.contact_cat_name_winds_event_partner = '';
    wc2.contact_cat_name_winds_steering_commitee = '';
    wc2.contact_type = '';
    wc2.captionname = '';
    wc2.captiongroupname = 'wgi,Colorguard,Equipment;wgi,Colorguard,Movement;wgi,Colorguard,Design Analysis;wgi,Colorguard,General Effect;wgi,Percussion,Effect-Music;wgi,Percussion,Effect-Visual;wgi,Percussion,Music;wgi,Percussion,T&P;wgi,Winds,Music Analysis;wgi,Winds,Overall Effect;wgi,Winds,T&P;wgi,Winds,Visual Analysis;circuit,Colorguard,Design Analysis;circuit,Colorguard,Equipment;circuit,Colorguard,General Effect;circuit,Percussion,Effect-Visual;circuit,Percussion,Music;circuit,Percussion,T&P;circuit,Winds,Overall Effect;circuit,Winds,T&P;circuit,Winds,Visual Analysis';
    wc2.captionInfo = '';
    wc2.judgestatus = 'working';
    wc2.judge_bio = 'test judge bio';
    wc2.TSA_precheckNO = 'ABC123';
    wc2.circuit_judgestatus = 'circuit-certified';
    wc2.is_volunteer = '0';

    String contactResponseString1 = '{"pagination":{"record_total":1},"data":[{"id":123,"sf_id":null,"message":""}]}';
    String contactResponseString2 = '{"pagination":{"record_total":1},"data":[{"id":1234,"sf_id":null,"message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', contactResponseString1, headers));
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', contactResponseString2, headers));

    contacts.add(wc1);
    contacts.add(wc2);

    WordpressPagination testPagination = new WordpressPagination();
    testPagination.record_limit = 10;
    testPagination.record_offset = 1;
    testPagination.record_total = 10;

    WordpressContactList wcl = new WordpressContactList();
    wcl.pagination = testPagination;
    wcl.data = contacts;

    wcl.processExportRecords();

    Test.setMock(HttpCalloutMock.class, mockQueue);
    Test.stopTest();

    List<Contact> updatedContacts = [
      SELECT
        Wordpress_Id__c,
        Birthdate,
        Email,
        Fax,
        FirstName,
        Gender__c,
        LastName,
        MailingCity,
        MailingCountry,
        MailingPostalCode,
        MailingState,
        MailingStreet,
        MiddleName,
        MobilePhone,
        npe01__AlternateEmail__c,
        OtherPhone,
        Phone
      FROM Contact
    ];

    for (Contact c : updatedContacts) {
      if (c.Wordpress_Id__c == '123') {
        System.assertEquals('123', c.Wordpress_Id__c);
        System.assertEquals('John', c.FirstName);
        System.assertEquals('Adam', c.MiddleName);
        System.assertEquals('Smith', c.LastName);
        System.assertEquals('475 N Weaber St Suite 1', c.MailingStreet);
        System.assertEquals('Annville', c.MailingCity);
        System.assertEquals('PA', c.MailingState);
        System.assertEquals('17003', c.MailingPostalCode);
        System.assertEquals('United States', c.MailingCountry);
        System.assertEquals('(717) 555-1234', c.MobilePhone);
        System.assertEquals('alternate@test.com', c.npe01__AlternateEmail__c);
        System.assertEquals('(717) 555-6473', c.OtherPhone);
      }
    }
  }
}