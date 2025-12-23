@IsTest
public class HttpMockQueueContainerTest {
  @IsTest
  static void testMockQueueContainer() {
    HttpMockQueueContainer mockQueue = new HttpMockQueueContainer();
    Map<String, String> headers = new Map<String, String>{
      'Content-Type' => 'application/json; Charset=UTF-8'
    };

    mockQueue.addResponseMock(new HttpMock(200, 'Complete', 'test', headers));
    mockQueue.respond(new HttpRequest());
  }
}