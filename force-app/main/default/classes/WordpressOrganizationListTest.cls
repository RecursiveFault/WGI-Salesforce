@IsTest
private class WordpressOrganizationListTest {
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
    List<WordpressOrganization> orgs = new List<WordpressOrganization>();

    Test.startTest();

    Contact primaryContact = new Contact(
      FirstName = 'Johnny',
      LastName = 'Test',
      npe01__HomeEmail__c = 'test@test.com',
      Wordpress_Id__c = '100'
    );
    insert primaryContact;

    WordpressOrganization wo1 = new WordpressOrganization();
    wo1.organization_cat_name = 'Color Guard;Percussion;Winds;Advertiser;Judges Association;Circuit;Marketing Vendor';
    wo1.organization_city = 'Annville';
    wo1.organization_country = 'US';
    wo1.organization_email = 'org@example.com';
    wo1.organization_id = '123';
    wo1.organization_international = 'Test International Info';
    wo1.organization_name = 'Testing Organization 1';
    wo1.organization_notes = 'Test Notes.';
    wo1.organization_state = 'PA';
    wo1.organization_website = 'https://www.candoris.com/';
    wo1.organization_zip = '17003';
    wo1.primary_contact_id = '100';
    wo1.sf_id = null;

    String orgRespString1 = '{"pagination":{"record_total":1},"data":[{"id":123,"sf_id":null,"message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', orgRespString1, headers));

    WordpressOrganization wo2 = new WordpressOrganization();
    wo2.organization_cat_name = 'Marketing';
    wo2.organization_id = '124';
    wo2.organization_name = 'Testing Organization 2';
    wo2.sf_id = null;

    String orgRespString2 = '{"pagination":{"record_total":1},"data":[{"id":124,"sf_id":null,"message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', orgRespString2, headers));

    WordpressOrganization wo3 = new WordpressOrganization();
    wo3.organization_cat_name = 'Color Guard';
    wo3.organization_id = '125';
    wo3.organization_name = 'Testing Organization 3';
    wo3.sf_id = null;

    String orgRespString3 = '{"pagination":{"record_total":1},"data":[{"id":125,"sf_id":null,"message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', orgRespString3, headers));

    WordpressOrganization wo4 = new WordpressOrganization();
    wo4.organization_cat_name = 'Percussion';
    wo4.organization_id = '126';
    wo4.organization_name = 'Testing Organization 4';
    wo4.sf_id = null;

    String orgRespString4 = '{"pagination":{"record_total":1},"data":[{"id":126,"sf_id":null,"message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', orgRespString4, headers));

    WordpressOrganization wo5 = new WordpressOrganization();
    wo5.organization_cat_name = 'Winds';
    wo5.organization_id = '127';
    wo5.organization_name = 'Testing Organization 5';
    wo5.sf_id = null;

    String orgRespString5 = '{"pagination":{"record_total":1},"data":[{"id":127,"sf_id":null,"message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', orgRespString5, headers));

    WordpressOrganization wo6 = new WordpressOrganization();
    wo6.organization_cat_name = 'Advertiser';
    wo6.organization_id = '128';
    wo6.organization_name = 'Testing Organization 6';
    wo6.sf_id = null;

    String orgRespString6 = '{"pagination":{"record_total":1},"data":[{"id":128,"sf_id":null,"message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', orgRespString6, headers));

    WordpressOrganization wo7 = new WordpressOrganization();
    wo7.organization_cat_name = 'Judges Association';
    wo7.organization_id = '129';
    wo7.organization_name = 'Testing Organization 7';
    wo7.sf_id = null;

    String orgRespString7 = '{"pagination":{"record_total":1},"data":[{"id":129,"sf_id":null,"message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', orgRespString7, headers));

    WordpressOrganization wo8 = new WordpressOrganization();
    wo8.organization_cat_name = 'International Circuit';
    wo8.organization_id = '130';
    wo8.organization_name = 'Testing Organization 8';
    wo8.sf_id = null;

    String orgRespString8 = '{"pagination":{"record_total":1},"data":[{"id":130,"sf_id":null,"message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', orgRespString8, headers));

    WordpressOrganization wo9 = new WordpressOrganization();
    wo9.organization_cat_name = 'Circuit';
    wo9.organization_id = '131';
    wo9.organization_name = 'Testing Organization 9';
    wo9.sf_id = null;

    String orgRespString9 = '{"pagination":{"record_total":1},"data":[{"id":131,"sf_id":null,"message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', orgRespString9, headers));

    WordpressOrganization wo10 = new WordpressOrganization();
    wo10.organization_cat_name = 'Vendor';
    wo10.organization_id = '132';
    wo10.organization_name = 'Testing Organization 10';
    wo10.sf_id = null;

    String orgRespString10 = '{"pagination":{"record_total":1},"data":[{"id":132,"sf_id":null,"message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', orgRespString10, headers));

    orgs.add(wo1);
    orgs.add(wo2);
    orgs.add(wo3);
    orgs.add(wo4);
    orgs.add(wo5);
    orgs.add(wo6);
    orgs.add(wo7);
    orgs.add(wo8);
    orgs.add(wo9);
    orgs.add(wo10);

    WordpressPagination testPagination = new WordpressPagination();
    testPagination.record_limit = 10;
    testPagination.record_offset = 1;
    testPagination.record_total = 10;

    WordpressOrganizationList wol = new WordpressOrganizationList();
    wol.pagination = testPagination;
    wol.data = orgs;

    Id orgRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
      .get('Organization')
      .getRecordTypeId();

    Account existingOrg = new Account(
      Name = 'Existing Organization',
      RecordTypeId = orgRecordTypeId,
      WP_Org_Id__c = '124'
    );
    insert existingOrg;

    String orgRespString =
      '{"pagination":{"record_total":1},"data":[{"id":124,"sf_id":"' +
      existingOrg.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', orgRespString, headers));

    wol.processExportRecords();

    Test.setMock(HttpCalloutMock.class, mockQueue);
    Test.stopTest();

    List<Account> updatedOrgs = [
      SELECT
        Id,
        Name,
        BillingStreet,
        BillingCity,
        BillingState,
        BillingPostalCode,
        BillingCountry,
        Advertiser__c,
        Circuit_Type__c,
        Email__c,
        International_Information__c,
        Judges_Association__c,
        Marketing_Vendor__c,
        Notes__c,
        Website,
        Supported_Divisions__c,
        WP_Org_Id__c,
        RecordTypeId,
        Last_Sync_Time__c
      FROM Account
    ];

    for (Account a : updatedOrgs) {
      switch on a.WP_Org_Id__c {
        when '123' {
          System.assertNotEquals(null, a.Supported_Divisions__c);
          System.assertEquals('Annville', a.BillingCity);
          System.assertEquals('PA', a.BillingState);
          System.assertEquals('United States', a.BillingCountry);
          System.assertEquals('17003', a.BillingPostalCode);
          System.assertEquals('https://www.candoris.com/', a.Website);
          System.assertEquals('Test Notes.', a.Notes__c);
          System.assertEquals('Test International Info', a.International_Information__c);
          System.assertEquals('org@example.com', a.Email__c);
          System.assertEquals('Testing Organization 1', a.Name);
          System.assertEquals(true, a.Marketing_Vendor__c);
          System.assertEquals('Circuit', a.Circuit_Type__c);
          System.assertEquals(true, a.Judges_Association__c);
          System.assertEquals(true, a.Advertiser__c);
          System.assertEquals(orgRecordTypeId, a.RecordTypeId);
        }
        when '124' {
          System.assertEquals(null, a.Supported_Divisions__c);
          System.assertEquals(null, a.BillingCity);
          System.assertEquals(null, a.BillingState);
          System.assertEquals(null, a.BillingCountry);
          System.assertEquals(null, a.BillingPostalCode);
          System.assertEquals(null, a.Website);
          System.assertEquals(null, a.Notes__c);
          System.assertEquals(null, a.International_Information__c);
          System.assertEquals(null, a.Email__c);
          System.assertEquals('Testing Organization 2', a.Name);
          System.assertEquals(true, a.Marketing_Vendor__c);
          System.assertEquals(null, a.Circuit_Type__c);
          System.assertEquals(false, a.Judges_Association__c);
          System.assertEquals(false, a.Advertiser__c);
          System.assertEquals(orgRecordTypeId, a.RecordTypeId);
        }
        when '125' {
          System.assertEquals('Color Guard', a.Supported_Divisions__c);
          System.assertEquals('Testing Organization 3', a.Name);
        }
        when '126' {
          System.assertEquals('Percussion', a.Supported_Divisions__c);
          System.assertEquals('Testing Organization 4', a.Name);
        }
        when '127' {
          System.assertEquals('Winds', a.Supported_Divisions__c);
          System.assertEquals('Testing Organization 5', a.Name);
        }
        when '128' {
          System.assertEquals(true, a.Advertiser__c);
          System.assertEquals('Testing Organization 6', a.Name);
        }
        when '129' {
          System.assertEquals(true, a.Judges_Association__c);
          System.assertEquals('Testing Organization 7', a.Name);
        }
        when '130' {
          System.assertEquals('International Circuit', a.Circuit_Type__c);
          System.assertEquals('Testing Organization 8', a.Name);
        }
        when else {
          continue;
        }
      }
    }
  }
}