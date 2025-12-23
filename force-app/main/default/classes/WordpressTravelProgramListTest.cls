@IsTest
private class WordpressTravelProgramListTest {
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
    List<WordpressTravelProgram> travelPrograms = new List<WordpressTravelProgram>();

    Test.startTest();

    Contact testContact = new Contact(
      FirstName = 'Contact',
      LastName = 'Test',
      npe01__HomeEmail__c = 'test@candoris.com',
      npe01__Preferred_Email__c = 'Personal',
      Wordpress_Id__c = '123'
    );
    insert testContact;

    String contactRespString =
      '{"pagination":{"record_total":1},"data":[{"id":123,"sf_id":"' +
      testContact.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(
      new HttpMock(200, 'Complete', contactRespString, headers)
    );

    WordpressTravelProgram wtp1 = new WordpressTravelProgram();
    wtp1.ffid = '250';
    wtp1.ffname = 'American Airlines';
    wtp1.ffcontactid = '123';
    wtp1.ffnumber = 'AB123456';

    String travelProgramRespString2 = '{"pagination":{"record_total":1},"data":[{"id":250,"sf_id":null,"message":""}]}';
    mockQueue.addResponseMock(
      new HttpMock(200, 'Complete', travelProgramRespString2, headers)
    );

    WordpressTravelProgram wtp2 = new WordpressTravelProgram();
    wtp2.ffid = '300';
    wtp2.ffname = '';
    wtp2.ffcontactid = '500';
    wtp2.ffnumber = '';

    String travelProgramRespString = '{"pagination":{"record_total":1},"data":[{"id":300,"sf_id":null,"message":""}]}';
    mockQueue.addResponseMock(
      new HttpMock(200, 'Complete', travelProgramRespString, headers)
    );

    travelPrograms.add(wtp1);
    travelPrograms.add(wtp2);

    WordpressPagination testPagination = new WordpressPagination();
    testPagination.record_limit = 1;
    testPagination.record_offset = 1;
    testPagination.record_total = 1;

    WordpressTravelProgramList wol = new WordpressTravelProgramList();
    wol.pagination = testPagination;
    wol.data = travelPrograms;

    wol.processExportRecords();

    Test.setMock(HttpCalloutMock.class, mockQueue);
    Test.stopTest();

    List<Travel_Program__c> travelProgramResults = [
      SELECT
        Id,
        Wordpress_Id__c,
        Last_Sync_Time__c,
        Company__c,
        Contact__c,
        Number__c,
        Type__c
      FROM Travel_Program__c
    ];

    System.assertEquals(1, travelProgramResults.size());
    System.assertEquals(testContact.Id, travelProgramResults[0].Contact__c);
    System.assertEquals(wtp1.ffname, travelProgramResults[0].Company__c);
    System.assertEquals('Airline', travelProgramResults[0].Type__c);
    System.assertEquals(wtp1.ffnumber, travelProgramResults[0].Number__c);
    System.assertEquals(wtp1.ffid, travelProgramResults[0].Wordpress_Id__c);
    System.assertEquals(
      Date.today(),
      travelProgramResults[0].Last_Sync_Time__c.Date()
    );
  }
}