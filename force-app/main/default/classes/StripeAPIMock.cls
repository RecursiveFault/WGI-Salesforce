@isTest
public class StripeAPIMock implements HttpCalloutMock {
  public Integer code;
  public String status;
  public String bodyAsString;
  public Blob bodyAsBlob;
  public Map<String, String> responseHeaders;

  public StripeAPIMock(Integer code, String status, String body, Map<String, String> responseHeaders) {
    this.code = code;
    this.status = status;
    this.bodyAsString = body;
    this.bodyAsBlob = null;
    this.responseHeaders = responseHeaders;
  }

  public StripeAPIMock(Integer code, String status, Blob body, Map<String, String> responseHeaders) {
    this.code = code;
    this.status = status;
    this.bodyAsBlob = body;
    this.bodyAsString = null;
    this.responseHeaders = responseHeaders;
  }

  public HttpResponse respond(HttpRequest req) {
    HttpResponse res = new HttpResponse();
    res.setStatusCode(code);
    res.setStatus(status);
    if (bodyAsBlob != null) {
      res.setBodyAsBlob(bodyAsBlob);
    } else {
      res.setBody(bodyAsString);
    }

    if (responseHeaders != null) {
      for (String key : responseHeaders.keySet()) {
        res.setHeader(key, responseHeaders.get(key));
      }
    }

    return res;
  }
}