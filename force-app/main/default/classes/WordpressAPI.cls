public class WordpressAPI {
  private final Wordpress_API_Settings__c apiSettings;
  private final String baseUrl;
  private final String username;
  private final String password;

  public WordpressAPI(Wordpress_API_Settings__c apiSettings) {
    this.apiSettings = apiSettings;
    this.baseUrl = apiSettings.Base_URL__c;
    this.username = apiSettings.Username__c;
    this.password = apiSettings.Password__c;
  }

  private String sendRequest(String url, String body, String method) {
    HttpRequest req = new HttpRequest();
    if (body != null) {
      req.setBody(body);
    }
    req.setEndpoint(url);
    req.setHeader('Content-Type', 'application/json');
    req.setHeader(
      'Authorization',
      'Basic ' + EncodingUtil.base64Encode(Blob.valueOf(this.username + ':' + this.password))
    );
    req.setMethod(method);
    req.setTimeout(30000);
    Http http = new Http();
    HttpResponse res = http.send(req);
    if (res.getStatusCode() != 200) {
      throw new WordpressIntegrationException(res.getBody());
    }
    return res.getBody();
  }

  public String sendExportRequest(
    String endpointName,
    String startDate,
    Datetime endDate,
    Integer lim,
    Integer offset
  ) {
    String url = baseUrl + endpointName;
    List<String> params = new List<String>();
    if (startDate != null) {
      params.add('sf_timestamp=' + startDate);
    }
    //   if (endDate != null) {
    //     params.add('endDate=' + endDate.format());
    //   }

    if (lim != null) {
      params.add('limit=' + String.valueOf(lim));
    }
    if (offset != null) {
      params.add('offset=' + String.valueOf(offset));
    }
    if (!params.isEmpty()) {
      url += ('?' + String.join(params, '&'));
    }
    return sendRequest(url, null, 'GET');
  }

  public WordpressImportResponse sendImportRequest(String endpointName, String jsonData) {
    return (WordpressImportResponse) JSON.deserialize(
      sendRequest(baseUrl + endpointName, jsonData, 'POST'),
      WordpressImportResponse.class
    );
  }
}