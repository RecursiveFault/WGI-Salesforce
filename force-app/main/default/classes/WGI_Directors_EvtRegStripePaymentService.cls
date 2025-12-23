public class WGI_Directors_EvtRegStripePaymentService {

  public class EventRegistrationPageException extends Exception{}
  /*
    This class is the payment service class for the Stripe payment processor
    All communication between the page's controller and the Stripe API code is handled through this class
  */

  private Boolean isTestMode;
  private Event_Registration_Stripe_Settings__c stripeSettings;

  /*
    The constructor creates the payment service and defaults to the live Stripe API keys
  */
  public WGI_Directors_EvtRegStripePaymentService() {
    this.isTestMode = false;
    this.stripeSettings = Event_Registration_Stripe_Settings__c.getInstance('Production');
  }
  public WGI_Directors_EvtRegStripePaymentService(Boolean testMode) {
    this.isTestMode = testMode;
    this.stripeSettings = Event_Registration_Stripe_Settings__c.getInstance(testMode ? 'Sandbox' : 'Production');
    if (this.stripeSettings == null) {
      throw new EventRegistrationPageException('No Stripe Settings');
    }
  }

  /*
    Sets the Stripe public key value on the provided FormData object
  */
  public void setPublicKey(WGI_Directors_Models.FormData fd) {
    fd.stripePublicKey = this.stripeSettings.API_Key__c;
  }

  public StripeAPI getStripeAPI() {
    return new StripeAPI(this.stripeSettings.Secret_Key__c, this.isTestMode);
  }

  /**
   * @description Uses the DFS records to charge the card of the donor for a one time payment
   *
   * @param res The response object that contains the payment method info to use for matching
   * @param submission The form submission that contains information about the charge
   *
   * @return The Payment Response for the charge.
   */
  public WGI_Directors_Models.PaymentResponse createOneTimeCardPayment(
    WGI_Directors_Models.EventRegistrationSubmission submission,
    WGI_Directors_Models.PaymentResponse res
  ) {
    System.debug('START: createOneTimeCardPayment');
    System.debug('res: ' + res);
    System.debug('submission: ' + submission);
      
    // Declare variables to be used in the method.
    StripeAPI api = getStripeAPI();
    StripeModel.Charge stripeCharge;
    StripeModel.Source source;
    StripeModel.Customer customer;
    String stripeCustomerId = null;
    String sourceId = null;
    Integer paymentAmount = Integer.valueOf(submission.fs.Total_Registration_Cost__c * 100);

    try {
      // If no stripe customer exists, create a new customer record in Stripe.
      if (stripeCustomerId == null) {
        System.debug('api.createCustomer()');
        customer = api.createCustomer(
          submission.fs.First_Name__c +
          ' ' +
          submission.fs.Last_Name__c,
          submission.fs.Email__c,
          submission.fs.Street__c,
          submission.fs.City__c,
          submission.fs.State_Province__c,
          submission.fs.Zip_Postal_Code__c,
          submission.fs.Country__c,
          'Customer for ' + submission.fs.Email__c,
          null,
          null,
          null,
          null,
          null,
          null,
          null,
          null,
          null,
          null,
          null
        );

        stripeCustomerId = customer.id;
      }

      // If no source exists in stripe, create a new source record in stripe.
      if (sourceId == null) {
        System.debug('No existing stripe source was found. New stripe source needs to be created.');
        System.debug('DFS Payment Token: ' + submission.fs.Stripe_Token_Id__c);
        System.debug('api.createCardSource()');
        source = api.createCardSource(stripeCustomerId, submission.fs.Stripe_Token_Id__c);
        sourceId = source.id;
        res.last4 = source.last4;
        res.brand = source.brand;
      }

      // Update the Response with customer and source Id
      res.customerId = stripeCustomerId;
      res.paymentMethodId = sourceId;

      // Connect the Stripe Source to the Stripe Customer
      System.debug('api.attachSource()');
      source = api.attachSource(stripeCustomerId, sourceId);

      // Create a charge in Stripe.
      System.debug('api.createCharge()');
      stripeCharge = api.createCharge(
        paymentAmount,
        'USD',
        true,
        'Event Registration', // Event Registration?
        submission.fs.Email__c,
        stripeCustomerId,
        null,
        sourceId,
        'Event Registration', // Event Registration?
        null
      );

      // Update results with the response of the stripe charge
      res.success = true;
      res.transactionId = stripeCharge.id;
      res.createTime = Datetime.newInstance(stripeCharge.created * 1000);
      res.status = stripeCharge.status;
    } catch (StripeAPIException ex) {
      res.success = false;
      res.error = ex.apiError.error.message;
    }
    return res;
  }

  /*
    Sets the test mode variable to true
  */
  public void enableTestMode() {
    this.isTestMode = true;
  }

  /*
    Sets the payment settings variable to the settings with the given name
  */
  public void setPaymentSettings(String settingsName) {
    this.stripeSettings = Event_Registration_Stripe_Settings__c.getInstance(settingsName);
    System.debug(this.stripeSettings);
    if (this.stripeSettings == null) {
      throw new EventRegistrationPageException('No Stripe Settings found for :' + settingsName);
    }
  }
}