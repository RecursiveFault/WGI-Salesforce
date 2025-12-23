/**
 * @description This class handles all communication and operations between Salesforce and the
 * Stripe API.
 */
public class StripeAPI {
  private final String secretKey;
  private final String apiURL;

  /**
   * @description Constructor
   * @param secretKey Stripe account secret API key
   * @param isTest Indicates if the request should use the live or test API
   */
  public StripeAPI(String secretKey, Boolean isTest) {
    this.secretKey = secretKey;
    this.apiURL = 'https://api.stripe.com/v1';
    if (this.secretKey == null) {
      String jsonString = '{"error": {"message": "No Secret Key Defined"}}';
      StripeModel.APIError apiError = (StripeModel.APIError) JSON.deserialize(
        jsonString,
        StripeModel.APIError.class
      );
      System.debug(jsonString);
      throw new StripeAPIException(apiError);
    }
  }

  /**
   * @decription This method makes a callout to the API using the provided parameters.
   * @param url The API endpoint for the request
   * @param method The HTTP method of the request
   * @param params A list of strings including the parameters of the request
   * @return A JSON string response from the API
   */
  private String sendRequest(String url, String method, List<String> params) {
    System.debug(url);
    HttpRequest req = new HttpRequest();
    req.setMethod(method);
    req.setHeader('Content-Type', 'application/x-www-form-urlencoded');
    req.setHeader('Authorization', 'Bearer ' + this.secretKey);
    if (params != null && !params.isEmpty()) {
      String paramsStr = String.join(params, '&');
      if (method == 'GET') {
        url += '?' + paramsStr;
      } else {
        req.setBody(String.join(params, '&'));
      }
    }
    req.setEndpoint(url);
    req.setTimeout(120000);
    Http http = new Http();
    HttpResponse res;
    Integer retryCount = 0;
    Integer maxRetries = 3;
    Long baseDelay = 750;
    String responseBody = null;

    while (true) {
      try {
        System.debug(req.getBody());
        res = http.send(req);
        System.debug(JSON.serializePretty(JSON.deserializeUntyped(res.getBody())));
        if (res.getStatusCode() == 200) {
          responseBody = StripeModel.cleanReservedIdentifiers(res.getBody());
          break;
        }

        if (res.getStatusCode() == 429 || (res.getStatusCode() >= 500 && res.getStatusCode() < 600)) {
          retryCount++;
          if (retryCount >= maxRetries) {
            StripeModel.APIError apiError = (StripeModel.APIError) JSON.deserialize(
              res.getBody(),
              StripeModel.APIError.class
            );
            System.debug('Max retries reached. Last status code: ' + res.getStatusCode());
            throw new StripeAPIException(apiError);
          }
          Long delay = baseDelay * (Long) Math.pow(2, retryCount - 1) + Math.round(Math.random() * 1000);
          Long startTime = System.currentTimeMillis();
          while (System.currentTimeMillis() < startTime + delay) {
          }
          continue;
        } else {
          StripeModel.APIError apiError = (StripeModel.APIError) JSON.deserialize(
            res.getBody(),
            StripeModel.APIError.class
          );
          System.debug(apiError.error.message);
          throw new StripeAPIException(apiError);
        }
      } catch (System.CalloutException e) {
        retryCount++;
        if (retryCount >= maxRetries) {
          String jsonString = '{"error": {"message": "Request failed after ' +
            maxRetries +
            ' retries. ' +
            e.getMessage() +
            '"}}';
          StripeModel.APIError apiError = (StripeModel.APIError) JSON.deserialize(
            jsonString,
            StripeModel.APIError.class
          );
          throw new StripeAPIException(apiError);
        }
        Long delay = baseDelay * (Long) Math.pow(2, retryCount - 1) + Math.round(Math.random() * 1000);
        Long startTime = System.currentTimeMillis();
        while (System.currentTimeMillis() < startTime + delay) {
        }
      }
    }

    return responseBody;
  }

  /**
   * @description This method converts a Source object into the parameters needed for a request.
   * @param source The object containing the parameter information
   * @param params The list of parameters to pass into the request
   */
  @TestVisible
  private void addSourceParams(StripeModel.Source source, List<String> params) {
    params.add('source[name]=' + source.name);
    params.add('source[exp_month]=' + source.exp_month);
    params.add('source[exp_year]=' + source.exp_year);
    params.add('source[number]=' + source.number_z);
    params.add('source[object]=' + source.object_z);
    params.add('source[cvc]=' + source.cvc);
    if (source.address_city != null)
      params.add('source[address_city]=' + source.address_city);
    if (source.address_country != null)
      params.add('source[address_country]=' + source.address_country);
    if (source.address_line1 != null)
      params.add('source[address_line1]=' + source.address_line1);
    if (source.address_line2 != null)
      params.add('source[address_line2]=' + source.address_line2);
    if (source.address_state != null)
      params.add('source[address_state]=' + source.address_state);
    if (source.address_zip != null)
      params.add('source[address_zip]=' + source.address_zip);
  }

  /**
   * @description This method converts a map into the metadata to be added to a request.
   * @param metadata The map containing the metadata information
   * @param params The list of parameters to pass into the request
   */
  @TestVisible
  private void addMetadataParams(Map<String, String> metadata, List<String> params) {
    if (metadata == null)
      return;
    if (!metadata.isEmpty()) {
      for (String key : metadata.keySet()) {
        params.add('metadata[' + key + ']=' + EncodingUtil.urlEncode(metadata.get(key), 'UTF-8'));
      }
    } else {
      params.add('metadata=');
    }
  }

  /**
   * @description This method converts a map of owner info into the parameters needed for a request.
   * @param owner The map containing the owner information
   * @param params The list of parameters to pass into the request
   */
  @TestVisible
  private void addOwnerParams(Map<String, String> owner, List<String> params) {
    if (owner == null)
      return;
    if (!owner.isEmpty()) {
      for (String key : owner.keySet()) {
        params.add('owner[' + key + ']=' + EncodingUtil.urlEncode(owner.get(key), 'UTF-8'));
      }
    } else {
      params.add('owner=');
    }
  }

  /**
   * @description This method converts a map of info into the parameters needed for a request.
   * @param objMap The map containing the parameter information
   * @param params The list of parameters to pass into the request
   * @param parent The object to be marked as the parent of the request object
   */
  @TestVisible
  private void addParams(Map<String, String> objMap, List<String> params, String parent) {
    if (objMap == null)
      return;
    if (!objMap.isEmpty()) {
      for (String key : objMap.keySet()) {
        params.add(parent + '[' + key + ']=' + EncodingUtil.urlEncode(objMap.get(key), 'UTF-8'));
        System.debug(parent + '[' + key + ']=' + EncodingUtil.urlEncode(objMap.get(key), 'UTF-8'));
      }
    } else {
      params.add(parent + '=');
    }
  }

  /**
   * @description This method converts a Shipping object into the parameters needed for a request.
   * @param source The object containing the parameter information
   * @param params The list of parameters to pass into the request
   */
  @TestVisible
  private void addShippingParams(StripeModel.Shipping shipping, List<String> params) {
    if (shipping.name != null) {
      params.add('shipping[name]=' + EncodingUtil.urlEncode(shipping.name, 'UTF-8'));
    } else {
      // throw exception
    }

    if (shipping.phone != null)
      params.add('shipping[phone]=' + EncodingUtil.urlEncode(shipping.phone, 'UTF-8'));
    if (shipping.address != null) {
      if (shipping.address.line1 != null)
        params.add(
          'shipping[address][line1]=' + EncodingUtil.urlEncode(shipping.address.line1, 'UTF-8')
        );
      if (shipping.address.city != null)
        params.add(
          'shipping[address][city]=' + EncodingUtil.urlEncode(shipping.address.city, 'UTF-8')
        );
      if (shipping.address.country != null)
        params.add(
          'shipping[address][country]=' + EncodingUtil.urlEncode(shipping.address.country, 'UTF-8')
        );
      if (shipping.address.line2 != null)
        params.add(
          'shipping[address][line2]=' + EncodingUtil.urlEncode(shipping.address.line2, 'UTF-8')
        );
      if (shipping.address.postal_code != null)
        params.add(
          'shipping[address][postal_code]=' +
          EncodingUtil.urlEncode(shipping.address.postal_code, 'UTF-8')
        );
      if (shipping.address.state != null)
        params.add(
          'shipping[address][state]=' + EncodingUtil.urlEncode(shipping.address.state, 'UTF-8')
        );
    } else {
      // throw exception
    }
  }

  /**
   * @description This method creates a customer record in Stripe.
   * @param name The name of the customer
   * @param email The customer's email address
   * @param street The customer's street address
   * @param city The customer's city
   * @param state The customer's state
   * @param postalCode The customer's postal code
   * @param country The customer's country
   * @param description A string description of the customer record
   * @param source The default payment source to be set on the customer
   * @param tokenSource A payment token to be used for the customer's default payment method
   * @param metadata A map of metadata to set on the customer
   * @param plan The Stripe plan to subscribe the new customer to
   * @param quantity The number of a plan's product to subscribe the customer to
   * @param coupon A coupon code for the customer
   * @param shipping The customer's shipping address
   * @param account_balance The amount of available balance for the customer
   * @param business_vat_id The customer's business id
   * @param tax_percent The customer's tax percentage
   * @param trial_end Sets a date whereafter the customer will start making subscription payments
   * @return A Stripe customer object
   */
  public StripeModel.Customer createCustomer(
    String name,
    String email,
    String street,
    String city,
    String state,
    String postalCode,
    String country,
    String description,
    StripeModel.Source source,
    String tokenSource,
    Map<String, String> metadata,
    String plan,
    Integer quantity,
    String coupon,
    StripeModel.Shipping shipping,
    Integer account_balance,
    String business_vat_id,
    Decimal tax_percent,
    Long trial_end
  ) {
    String url = (this.apiURL + '/customers');
    List<String> params = new List<String>();
    if (name != null)
      params.add('name=' + name);
    if (email != null)
      params.add('email=' + email);
    if (description != null)
      params.add('description=' + description);
    if (plan != null)
      params.add('plan=' + plan);
    if (quantity != null)
      params.add('quantity=' + quantity);
    if (coupon != null)
      params.add('coupon=' + coupon);
    if (account_balance != null)
      params.add('account_balance=' + account_balance);
    if (business_vat_id != null)
      params.add('business_vat_id=' + business_vat_id);
    if (tax_percent != null)
      params.add('tax_percent=' + tax_percent);
    if (trial_end != null)
      params.add('trial_end=' + trial_end);
    if (metadata != null)
      addMetadataParams(metadata, params);
    if (shipping != null)
      addShippingParams(shipping, params);
    if (source != null) {
      addSourceParams(source, params);
    } else if (tokenSource != null) {
      params.add('source=' + tokenSource);
    }
    if (street != null) {
      params.add('address[line1]=' + street);
      params.add('address[city]=' + city);
      params.add('address[state]=' + state);
      params.add('address[postal_code]=' + postalCode);
      params.add('address[country]=' + country);
    }
    return (StripeModel.Customer) JSON.deserialize(
      sendRequest(url, 'POST', params),
      StripeModel.Customer.class
    );
  }

  /**
   * @description This method updates a customer record in Stripe.
   * @param id Stripe customer id
   * @param email The customer's email address
   * @param description A string description of the customer record
   * @param default_source Stripe id of a payment method to be used as customer's default
   * @param coupon A coupon code for the customer
   * @param account_balance The amount of available balance for the customer
   * @param business_vat_id The customer's business id
   * @param metadata A map of metadata to set on the customer
   * @param shipping The customer's shipping address
   * @param source The default payment source to be set on the customer
   * @return An updated Stripe customer object
   */
  public StripeModel.Customer updateCustomer(
    String id,
    String email,
    String description,
    String default_source,
    String coupon,
    Integer account_balance,
    String business_vat_id,
    Map<String, String> metadata,
    StripeModel.Shipping shipping,
    StripeModel.Source source
  ) {
    String url = (this.apiURL + '/customers/' + id);
    List<String> params = new List<String>();
    if (email != null)
      params.add('email=' + email);
    if (description != null)
      params.add('description=' + description);
    if (coupon != null)
      params.add('coupon=' + coupon);
    if (account_balance != null)
      params.add('account_balance=' + account_balance);
    if (business_vat_id != null)
      params.add('business_vat_id=' + business_vat_id);
    if (default_source != null)
      params.add('default_source=' + default_source);
    if (source != null)
      addSourceParams(source, params);
    if (metadata != null)
      addMetadataParams(metadata, params);
    if (shipping != null)
      addShippingParams(shipping, params);
    return (StripeModel.Customer) JSON.deserialize(
      sendRequest(url, 'POST', params),
      StripeModel.Customer.class
    );
  }

  /**
   * @description This method fetches a customer record from Stripe.
   * @param id The Stripe id of the customer record to fetch
   * @return A Stripe customer object
   */
  public StripeModel.Customer retrieveCustomer(String id) {
    String url = (this.apiURL + '/customers/' + id);
    return (StripeModel.Customer) JSON.deserialize(
      sendRequest(url, 'GET', null),
      StripeModel.Customer.class
    );
  }

  /**
   * @description This method delets a customer record from Stripe.
   * @param id The Stripe id of the customer record to delete
   * @return A Stripe object indicating outcome of the delete
   */
  public StripeModel.DeletedObject deleteCustomer(String id) {
    String url = (this.apiURL + '/customers/' + id);
    return (StripeModel.DeletedObject) JSON.deserialize(
      sendRequest(url, 'DELETE', null),
      StripeModel.DeletedObject.class
    );
  }

  /**
   * @description This method creates a card payment source in Stripe.
   * @param customerId The Stripe id of the customer record to apply the source to
   * @param token A payment method token representing the payment method
   * @return A Stripe source object
   */
  public StripeModel.CardSource createCardSource(String customerId, String token) {
    String url = (this.apiURL + '/customers/' + customerId + '/sources');
    List<String> params = new List<String>();
    if (token != null)
      params.add('source=' + token);
    return (StripeModel.CardSource) JSON.deserialize(
      sendRequest(url, 'POST', params),
      StripeModel.CardSource.class
    );
  }

  /**
   * @description This method creates a bank account payment source in Stripe.
   * @param customerId The Stripe id of the customer record to apply the source to
   * @param curr The currency code for the account
   * @param routingNumber Routing number for the account
   * @param accountNumber Account number for the account
   * @param holderName Name of the account holder
   * @param holderType Type of the account
   * @return A Stripe source object
   */
  public StripeModel.Source createBankAccountSource(
    String customerId,
    String curr,
    String routingNumber,
    String accountNumber,
    String holderName,
    String holderType
  ) {
    String url = (this.apiURL + '/customers/' + customerId + '/sources');
    List<String> params = new List<String>();
    params.add('source[object]=bank_account');
    params.add('source[country]=us');
    params.add('source[verification_method]=skip');
    if (curr != null)
      params.add('source[currency]=' + curr);
    if (routingNumber != null)
      params.add('source[routing_number]=' + routingNumber);
    if (accountNumber != null)
      params.add('source[account_number]=' + accountNumber);
    if (holderName != null)
      params.add('source[account_holder_name]=' + holderName);
    if (holderType != null)
      params.add('source[account_holder_type]=' + holderType);
    return (StripeModel.Source) JSON.deserialize(
      sendRequest(url, 'POST', params),
      StripeModel.Source.class
    );
  }

  /**
   * @description This method connects a payment source to a customer in Stripe.
   * @param customer_id The Stripe id of the customer record to attach the source to
   * @param source_id The Stripe id of the source record
   * @return The attached Stripe source object
   */
  public StripeModel.CardSource attachSource(String customer_id, String source_id) {
    String url = (this.apiURL + '/customers/' + customer_id);
    List<String> params = new List<String>();
    params.add('source=' + source_id);
    return (StripeModel.CardSource) JSON.deserialize(
      sendRequest(url, 'POST', params),
      StripeModel.CardSource.class
    );
  }

  /**
   * @description This method fetches a payment source from Stripe.
   * @param source_id The Stripe id of the payment source
   * @return The Stripe source object
   */
  public StripeModel.CardSource retrieveSource(String source_id) {
    String url = (this.apiURL + '/sources/' + source_id);
    List<String> params = new List<String>();
    return (StripeModel.CardSource) JSON.deserialize(
      sendRequest(url, 'GET', params),
      StripeModel.CardSource.class
    );
  }

  /**
   * @description This method lists all the sources related to a customer
   * @param customerId The Stripe id of the customer
   * @param sourceType The type of source to retrieve (card or bank_account)
   * @return A list of the customer's payment sources
   */
  public StripeModel.CustomerSourceList getCustomerSources(String customerId, String sourceType) {
    String url = (this.apiURL + '/customers/' + customerId + '/sources?object=' + sourceType);
    return (StripeModel.CustomerSourceList) JSON.deserialize(
      sendRequest(url, 'GET', null),
      StripeModel.CustomerSourceList.class
    );
  }

  /**
   * @description This method returns the Stripe source that matches a token
   * @param token The Stripe token of a payment source
   * @return The source that the token represents
   */
  public StripeModel.TokenResponse getSourceWithToken(String token) {
    String url = (this.apiURL + '/tokens/' + token);
    return (StripeModel.TokenResponse) JSON.deserialize(
      sendRequest(url, 'GET', null),
      StripeModel.TokenResponse.class
    );
  }

  public StripeModel.Charge createCharge(
    Integer amount,
    String curr,
    Boolean capture,
    String description,
    String receipt_email,
    String customer,
    StripeModel.Source source,
    String tokenSource,
    String statement_descriptor,
    Map<String, String> metadata
  ) {
    String url = (this.apiURL + '/charges');
    List<String> params = new List<String>();
    params.add('expand[]=customer');
    params.add('expand[]=invoice');
    params.add('amount=' + amount);
    params.add('currency=' + curr);
    params.add('capture=' + capture);
    //params.add('receipt_email=' + receipt_email);
    if (description != null)
      params.add('description=' + description);
    if (statement_descriptor != null)
      params.add('statement_descriptor=' + statement_descriptor);
    if (customer != null)
      params.add('customer=' + customer);
    if (source != null) {
      addSourceParams(source, params);
    } else if (tokenSource != null) {
      params.add('source=' + tokenSource);
    }

    //TODO: Remove (testing only)
    System.debug('sending');
    System.debug(params);
    StripeModel.Charge ch = (StripeModel.Charge) JSON.deserialize(
      sendRequest(url, 'POST', params),
      StripeModel.Charge.class
    );
    System.debug(ch);
    return ch;
    //

    //return (StripeModel.Charge)JSON.deserialize(sendRequest(url, 'POST', params), StripeModel.Charge.class);
  }

  public StripeModel.Charge retrieveCharge(String id) {
    String url = (this.apiURL + '/charges/' + id);
    List<String> params = new List<String>();
    params.add('expand[]=customer');
    params.add('expand[]=invoice');
    return (StripeModel.Charge) JSON.deserialize(
      sendRequest(url, 'GET', params),
      StripeModel.Charge.class
    );
  }

  public StripeModel.ChargeListResponse listCharges(
    Datetime startTime,
    Datetime endTime,
    String customer,
    String ending_before,
    Integer count,
    String source,
    String starting_after
  ) {
    Long startTimeSeconds = (startTime != null ? startTime.getTime() / 1000 : null);
    Long endTimeSeconds = (endTime != null ? endTime.getTime() / 1000 : null);
    String url = (this.apiURL + '/charges');
    List<String> params = new List<String>();
    params.add('expand[]=data.customer');
    params.add('expand[]=data.invoice');
    if (starting_after != null)
      params.add('starting_after=' + EncodingUtil.urlEncode(starting_after, 'UTF-8'));
    if (ending_before != null)
      params.add('ending_before=' + EncodingUtil.urlEncode(ending_before, 'UTF-8'));
    if (startTimeSeconds != null)
      params.add('created[gte]=' + startTimeSeconds);
    if (endTimeSeconds != null)
      params.add('created[lte]=' + endTimeSeconds);
    if (customer != null)
      params.add('customer=' + customer);
    if (source != null)
      params.add('source[object]=' + source);
    if (count != null)
      params.add('limit=' + count);
    return (StripeModel.ChargeListResponse) JSON.deserialize(
      sendRequest(url, 'GET', params),
      StripeModel.ChargeListResponse.class
    );
  }

  public StripeModel.Plan createPlan(
    String id,
    String name,
    Integer amount,
    String curr,
    String interval,
    String product_id,
    Integer interval_count,
    Map<String, String> metadata,
    String statement_descriptor,
    Integer trial_period_days
  ) {
    String url = (this.apiURL + '/plans');
    List<String> params = new List<String>();
    params.add('id=' + id);
    params.add('nickname=' + EncodingUtil.urlEncode(name, 'UTF-8'));
    params.add('amount=' + amount);
    params.add('currency=' + curr);
    params.add('interval=' + interval);
    params.add('product=' + product_id);
    if (interval_count != null)
      params.add('interval_count=' + interval_count);
    if (statement_descriptor != null)
      params.add('statement_descriptor=' + statement_descriptor);
    if (trial_period_days != null)
      params.add('trial_period_days=' + trial_period_days);
    if (metadata != null)
      addMetadataParams(metadata, params);
    return (StripeModel.Plan) JSON.deserialize(
      sendRequest(url, 'POST', params),
      StripeModel.Plan.class
    );
  }

  public StripeModel.Plan retrievePlan(String id) {
    String url = (this.apiURL + '/plans/' + id);
    return (StripeModel.Plan) JSON.deserialize(
      sendRequest(url, 'GET', null),
      StripeModel.Plan.class
    );
  }

  public StripeModel.Plan updatePlan(
    String id,
    Map<String, String> metadata,
    String name,
    String statement_descriptor,
    Long trial_period_days
  ) {
    String url = (this.apiURL + '/plans/' + id);
    List<String> params = new List<String>();
    if (name != null)
      url += '&name=' + EncodingUtil.urlEncode(name, 'UTF-8');
    if (statement_descriptor != null)
      url += '&statement_descriptor=' + statement_descriptor;
    if (trial_period_days != null)
      url += '&trial_period_days=' + trial_period_days;
    if (metadata != null)
      addMetadataParams(metadata, params);
    return (StripeModel.Plan) JSON.deserialize(
      sendRequest(url, 'POST', params),
      StripeModel.Plan.class
    );
  }

  public StripeModel.DeletedObject deletePlan(String id) {
    String url = (this.apiURL + '/plans/' + id);
    return (StripeModel.DeletedObject) JSON.deserialize(
      sendRequest(url, 'DELETE', null),
      StripeModel.DeletedObject.class
    );
  }

  public StripeModel.SubscriptionResponse retrieveSubscription(String id) {
    String url = (this.apiURL + '/subscriptions/' + id);
    List<String> params = new List<String>();
    params.add('expand[]=customer');
    params.add('expand[]=default_source');
    return (StripeModel.SubscriptionResponse) JSON.deserialize(
      sendRequest(url, 'GET', params),
      StripeModel.SubscriptionResponse.class
    );
  }

  public StripeModel.SubscriptionResponse createSubscription(
    String customer,
    String plan,
    Decimal application_fee_percent,
    String coupon,
    StripeModel.Source source,
    String tokenSource,
    Integer quantity,
    Map<String, String> metadata,
    Decimal tax_percent,
    Long trial_end,
    Long billing_cycle_anchor,
    Integer trial_period_days
  ) {
    String url = (this.apiURL + '/subscriptions');
    List<String> params = new List<String>();
    params.add('expand[]=customer');
    params.add('expand[]=schedule');
    params.add('customer=' + customer);
    params.add('plan=' + plan);
    if (application_fee_percent != null)
      params.add('application_fee_percent=' + application_fee_percent);
    if (coupon != null)
      params.add('coupon=' + coupon);
    if (quantity != null)
      params.add('quantity=' + quantity);
    if (application_fee_percent != null)
      params.add('application_fee_percent=' + application_fee_percent);
    if (tax_percent != null)
      params.add('tax_percent=' + tax_percent);
    if (trial_end != null)
      params.add('trial_end=' + trial_end);
    if (billing_cycle_anchor != null)
      params.add('billing_cycle_anchor=' + billing_cycle_anchor);
    if (trial_period_days != null)
      params.add('trial_period_days=' + trial_period_days);
    params.add('proration_behavior=none');
    if (metadata != null)
      addMetadataParams(metadata, params);
    return (StripeModel.SubscriptionResponse) JSON.deserialize(
      sendRequest(url, 'POST', params),
      StripeModel.SubscriptionResponse.class
    );
  }

  public StripeModel.SubscriptionResponse updateSubscription(
    String id,
    Decimal application_fee_percent,
    String coupon,
    String plan,
    String prorate,
    Long proration_date,
    Map<String, String> metadata,
    Integer quantity,
    StripeModel.Source source,
    String default_source,
    Decimal tax_percent,
    Long trial_end
  ) {
    String url = (this.apiURL + '/subscriptions/' + id);
    List<String> params = new List<String>();
    params.add('expand[]=customer');
    params.add('expand[]=schedule');
    if (application_fee_percent != null)
      params.add('application_fee_percent=' + application_fee_percent);
    if (coupon != null)
      params.add('coupon=' + coupon);
    if (plan != null)
      params.add('plan=' + plan);
    if (prorate != null)
      params.add('proration_behavior=' + prorate);
    if (proration_date != null)
      params.add('proration_date=' + proration_date);
    if (quantity != null)
      params.add('quantity=' + quantity);
    if (tax_percent != null)
      params.add('tax_percent=' + tax_percent);
    if (trial_end != null)
      params.add('trial_end=' + trial_end);
    if (default_source != null) {
      params.add('default_source=' + default_source);
    }
    params.add('proration_behavior=none');
    if (metadata != null)
      addMetadataParams(metadata, params);
    return (StripeModel.SubscriptionResponse) JSON.deserialize(
      sendRequest(url, 'POST', params),
      StripeModel.SubscriptionResponse.class
    );
  }

  public StripeModel.SubscriptionResponse cancelSubscription(String id, Boolean at_period_end) {
    String url = (this.apiURL + '/subscriptions/' + id);
    List<String> params = new List<String>();
    params.add('expand[]=customer');
    params.add('expand[]=schedule');
    if (at_period_end != null)
      params.add('&at_period_end=' + at_period_end);
    return (StripeModel.SubscriptionResponse) JSON.deserialize(
      sendRequest(url, 'DELETE', params),
      StripeModel.SubscriptionResponse.class
    );
  }

  public StripeModel.SubscriptionListResponse listSubscriptions(
    Datetime startTime,
    Datetime endTime,
    String customer,
    String ending_before,
    Integer count,
    String plan,
    String starting_after,
    String status
  ) {
    Long startTimeSeconds = (startTime != null ? startTime.getTime() / 1000 : null);
    Long endTimeSeconds = (endTime != null ? endTime.getTime() / 1000 : null);

    String url = (this.apiURL + '/subscriptions');
    List<String> params = new List<String>();
    params.add('expand[]=data.customer');
    if (starting_after != null)
      params.add('starting_after=' + EncodingUtil.urlEncode(starting_after, 'UTF-8'));
    if (ending_before != null)
      params.add('ending_before=' + EncodingUtil.urlEncode(ending_before, 'UTF-8'));
    if (startTimeSeconds != null)
      params.add('created[gte]=' + startTimeSeconds);
    if (endTimeSeconds != null)
      params.add('created[lte]=' + endTimeSeconds);
    if (customer != null)
      params.add('customer=' + customer);
    if (plan != null)
      params.add('plan=' + plan);
    if (count != null)
      params.add('count=' + count);
    if (status != null)
      params.add('status=' + status);
    return (StripeModel.SubscriptionListResponse) JSON.deserialize(
      sendRequest(url, 'GET', params),
      StripeModel.SubscriptionListResponse.class
    );
  }

  public StripeModel.RefundListResponse listRefunds(
    String charge,
    String ending_before,
    Integer count,
    String starting_after
  ) {
    String url = (this.apiURL + '/refunds');
    List<String> params = new List<String>();
    params.add('expand[]=data.charge');
    params.add('expand[]=data.charge.customer');
    params.add('expand[]=data.charge.invoice');
    if (charge != null)
      params.add('charge=' + charge);
    if (starting_after != null)
      params.add('starting_after=' + EncodingUtil.urlEncode(starting_after, 'UTF-8'));
    if (ending_before != null)
      params.add('ending_before=' + EncodingUtil.urlEncode(ending_before, 'UTF-8'));
    if (count != null)
      params.add('count=' + count);
    return (StripeModel.RefundListResponse) JSON.deserialize(
      sendRequest(url, 'GET', params),
      StripeModel.RefundListResponse.class
    );
  }

  public StripeModel.BalanceTransaction getBalanceTransaction(String id) {
    String url = (this.apiURL + '/balance_transactions/' + id);
    return (StripeModel.BalanceTransaction) JSON.deserialize(
      sendRequest(url, 'GET', null),
      StripeModel.BalanceTransaction.class
    );
  }
}