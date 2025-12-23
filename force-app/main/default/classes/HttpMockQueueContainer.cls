public class HttpMockQueueContainer implements HttpCalloutMock {
  List<HttpCalloutMock> responses;

  public HttpMockQueueContainer() {
    this.responses = new List<HttpCalloutMock>();
  }

  public void addResponseMock(HttpCalloutMock resp) {
    this.responses.add(resp);
  }

  public HttpResponse respond(HttpRequest request) {
    HttpCalloutMock mock = this.responses.remove(0);
    return mock.respond(request);
  }
}