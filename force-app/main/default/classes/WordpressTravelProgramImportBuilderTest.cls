@IsTest
private class WordpressTravelProgramImportBuilderTest {
  @TestSetup
  static void setupTestData() {
    WordpressTestHelper.createCustomSettings();
  }

  @IsTest
  static void testInsertAndUpdate() {
    Map<String, String> headers = new Map<String, String>{
      'Content-Type' => 'application/json; Charset=UTF-8'
    };

    HttpMockQueueContainer mockQueue = new HttpMockQueueContainer();

    Test.startTest();
    Contact contact = new Contact();
    contact.LastName = 'Test Contact';
    contact.Wordpress_Id__c = '123';
    contact.npe01__HomeEmail__c = 'test@test.com';
    insert contact;

    Travel_Program__c travelProgram = new Travel_Program__c();
    travelProgram.Company__c = 'Test Company';
    travelProgram.Contact__c = contact.Id;
    travelProgram.Type__c = 'Airline';
    insert travelProgram;

    travelProgram.Number__c = '1234567899';
    update travelProgram;

    String contactRespString1 =
      '{"pagination":{"record_total":1},"data":[{"id":123,"sf_id":"' +
      contact.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(
      new HttpMock(200, 'Complete', contactRespString1, headers)
    );

    String travelProgramRespString1 =
      '{"pagination":{"record_total":1},"data":[{"id":456,"sf_id":"' +
      travelProgram.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(
      new HttpMock(200, 'Complete', travelProgramRespString1, headers)
    );

    String travelProgramRespString2 =
      '{"pagination":{"record_total":1},"data":[{"id":456,"sf_id":"' +
      travelProgram.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(
      new HttpMock(200, 'Complete', travelProgramRespString2, headers)
    );

    Test.setMock(HttpCalloutMock.class, mockQueue);

    Test.stopTest();

    List<Wordpress_Import__c> imports = [
      SELECT Id, Endpoint__c, Status__c
      FROM Wordpress_Import__c
      WHERE Endpoint__c = 'frequent-fliers'
      ORDER BY Id DESC
    ];

    System.assertEquals(2, imports.size());
    System.assertEquals('Completed', imports[0].Status__c);
    System.assertEquals('Completed', imports[1].Status__c);

    List<Travel_Program__c> travelProgramResults = [
      SELECT Id, Last_Sync_Time__c, Number__c, Wordpress_Id__c
      FROM Travel_Program__c
    ];

    System.assertEquals('456', travelProgramResults[0].Wordpress_Id__c);
    System.assertEquals(
      Date.today(),
      travelProgramResults[0].Last_Sync_Time__c.date()
    );
    System.assertEquals('1234567899', travelProgramResults[0].Number__c);
  }
}