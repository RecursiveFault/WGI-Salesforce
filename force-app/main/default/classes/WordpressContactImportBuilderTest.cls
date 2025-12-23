@IsTest
private class WordpressContactImportBuilderTest {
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

    Contact testContact = new Contact(
      FirstName = 'Johnny',
      LastName = 'Test',
      Birthdate = Date.today().AddYears(-20),
      Judge_Colorguard__c = 'Design Analysis;Equipment;General Effect;Movement;T&P',
      Judge_Percussion__c = 'Effect-Music;Effect-Visual;Music;T&P;Visual',
      Judge_Winds__c = 'Music Analysis;Overall Effect;T&P;Visual Analysis',
      Circuit_Colorguard__c = 'Design Analysis;Equipment;General Effect;Movement;T&P',
      Circuit_Percussion__c = 'Effect-Music;Effect-Visual;Music;T&P;Visual',
      Circuit_Winds__c = 'Music Analysis;Overall Effect;T&P;Visual Analysis',
      WGI_Judge_Status__c = 'Working',
      Circuit_Judge_Status__c = 'Active',
      Judge_Bio__c = 'Test bio',
      TSA_Precheck_Number__c = 'abc123',
      npe01__HomeEmail__c = 'test@candoris.com'
    );
    insert testContact;

    String contactRespString =
      '{"pagination":{"record_total":1},"data":[{"id":456,"sf_id":"' +
      testContact.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', contactRespString, headers));

    Test.setMock(HttpCalloutMock.class, mockQueue);
    Test.stopTest();

    List<Wordpress_Import__c> imports = [
      SELECT Id, Endpoint__c, Status__c
      FROM Wordpress_Import__c
      WHERE Endpoint__c = 'contacts'
    ];

    System.assertEquals('Completed', imports[0].Status__c);

    List<Contact> contactResults = [
      SELECT Id, Last_Sync_Time__c, Wordpress_Id__c
      FROM Contact
      LIMIT 1
    ];

    System.assertEquals('456', contactResults[0].Wordpress_Id__c);
    System.assertEquals(Date.today(), contactResults[0].Last_Sync_Time__c.date());
  }

  @IsTest
  static void testUpdate() {
    Map<String, String> headers = new Map<String, String>{
      'Content-Type' => 'application/json; Charset=UTF-8'
    };
    HttpMockQueueContainer mockQueue = new HttpMockQueueContainer();

    Test.startTest();

    Contact testContact = new Contact(
      FirstName = 'Johnny',
      LastName = 'Test',
      Birthdate = Date.today().AddYears(-20),
      Judge_Colorguard__c = 'Design Analysis;Equipment;General Effect;Movement;T&P',
      Judge_Percussion__c = 'Effect-Music;Effect-Visual;Music;T&P;Visual',
      Judge_Winds__c = 'Music Analysis;Overall Effect;T&P;Visual Analysis',
      Circuit_Colorguard__c = 'Design Analysis;Equipment;General Effect;Movement;T&P',
      Circuit_Percussion__c = 'Effect-Music;Effect-Visual;Music;T&P;Visual',
      Circuit_Winds__c = 'Music Analysis;Overall Effect;T&P;Visual Analysis',
      WGI_Judge_Status__c = 'Working',
      Circuit_Judge_Status__c = 'Active',
      Judge_Bio__c = 'Test bio',
      TSA_Precheck_Number__c = 'abc123',
      npe01__HomeEmail__c = 'test@candoris.com'
    );
    insert testContact;

    String contactRespString1 =
      '{"pagination":{"record_total":1},"data":[{"id":456,"sf_id":"' +
      testContact.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', contactRespString1, headers));

    testContact.Caption__c = 'Testing Caption';
    update testContact;

    String contactRespString2 =
      '{"pagination":{"record_total":1},"data":[{"id":456,"sf_id":"' +
      testContact.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', contactRespString2, headers));

    Test.setMock(HttpCalloutMock.class, mockQueue);
    Test.stopTest();

    List<Wordpress_Import__c> imports = [
      SELECT Id, Endpoint__c, Status__c
      FROM Wordpress_Import__c
      WHERE Endpoint__c = 'contacts'
    ];

    System.assertEquals('Completed', imports[0].Status__c);

    List<Contact> contactResults = [
      SELECT Id, Last_Sync_Time__c, Wordpress_Id__c, Caption__c
      FROM Contact
      LIMIT 1
    ];

    System.assertEquals('456', contactResults[0].Wordpress_Id__c);
    System.assertEquals('Testing Caption', contactResults[0].Caption__c);
    System.assertEquals(Date.today(), contactResults[0].Last_Sync_Time__c.date());
  }
}