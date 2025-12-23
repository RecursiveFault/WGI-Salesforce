@IsTest
public class ForceWordpressSyncEventServiceTest {
  @TestSetup
  static void makeData() {
    WordpressTestHelper.createCustomSettings();
  }

  @IsTest
  static void testCauseSync() {
    Map<String, String> headers = new Map<String, String>{
      'Content-Type' => 'application/json; Charset=UTF-8'
    };
    HttpMockQueueContainer mockQueue = new HttpMockQueueContainer();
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

    Account testIndependentGroupAcct = new Account(
      Name = 'Test Group Account',
      Division_Type__c = 'Color Guard',
      Division_Class__c = 'Independent Open A',
      RecordTypeId = groupRecordTypeId,
      WP_Unit_Id__c = '100'
    );
    insert testIndependentGroupAcct;

    String groupRespString =
      '{"pagination":{"record_total":1},"data":[{"id":100,"sf_id":"' +
      testIndependentGroupAcct.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', groupRespString, headers));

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
    wgs1.primary_contact_id = '';
    wgs1.secondary_contact_id = '';
    wgs1.financial_contact_id = '';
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

    List<WordpressGroupSeason> groupSeasons = new List<WordpressGroupSeason>();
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

    List<Contact> contacts = [SELECT Force_Sync__c FROM Contact];

    System.assertEquals(3, contacts.size());

    for (Contact contact : contacts) {
      System.assertEquals(false, contact.Force_Sync__c);
    }
  }
}