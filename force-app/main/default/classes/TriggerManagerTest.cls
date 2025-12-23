@IsTest
public class TriggerManagerTest {
  @TestSetup
  static void setupTestData() {
    WordpressTestHelper.createCustomSettings();
  }

  @IsTest
  static void testTriggerManager() {
    Map<String, String> headers = new Map<String, String>{
      'Content-Type' => 'application/json; Charset=UTF-8'
    };
    HttpMockQueueContainer mockQueue = new HttpMockQueueContainer();

    Contact testContact = new Contact(
      FirstName = 'John',
      LastName = 'Smith',
      Email = 'jsmith@candoristest.com',
      npe01__HomeEmail__c = 'jsmith@candoristest.com',
      npe01__Preferred_Email__c = 'Personal'
    );

    Test.startTest();

    insert testContact;

    String contactRespString1 =
      '{"pagination":{"record_total":1},"data":[{"id":456,"sf_id":"' +
      testContact.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', contactRespString1, headers));

    testContact.Phone = '7175551234';
    update testContact;

    String contactRespString2 =
      '{"pagination":{"record_total":1},"data":[{"id":456,"sf_id":"' +
      testContact.Id +
      '","message":""}]}';
    mockQueue.addResponseMock(new HttpMock(200, 'Complete', contactRespString2, headers));

    Test.setMock(HttpCalloutMock.class, mockQueue);
    Test.stopTest();
  }
}