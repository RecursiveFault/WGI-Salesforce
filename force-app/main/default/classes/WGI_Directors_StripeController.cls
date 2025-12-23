global without sharing class WGI_Directors_StripeController {
  public String apiKey {get; set;}
  public String fsRecordId { get; set; }
  public String tokenJSON { get; set; }

  public String testMode = ApexPages.currentPage().getParameters().get('testMode');
  
  
  public WGI_Directors_StripeController() {
    this.apiKey = Event_Registration_Stripe_Settings__c.getInstance(this.testMode == 'false' ? 'Production' : 'Sandbox').API_Key__c;
  } 

  /* only used for when the component is in salesforce -- do not use with community site */
  @AuraEnabled(cacheable=true)
  public static string getVFOrigin() {
    string vfOrigin = '';
    string baseURL = URL.getOrgDomainUrl().toExternalForm(); // Expected Format = https://domain.my.salesforce.com

    // Expected Format for DE, Sandbox & Production ORgs = https://domain.sandbox.vf.force.com
    vfOrigin = baseURL.split('.my.')[0] + '.vf.force.com';
    vfOrigin = vfOrigin.replace('.sandbox.', '--c.sandbox.');

    return vfOrigin;
  }

  @RemoteAction
  global static Form_Submission__c updateTokenOnFormSubmission(
    String fsRecordId,
    String tokenJSON
  ) {
    StripeToken token = (StripeToken) JSON.deserialize(tokenJSON, StripeToken.class);

    Form_Submission__c fs = new Form_Submission__c();
    fs.Id = fsRecordId;
    fs.Credit_Card_Last_4__c = token.card.last4;
    fs.Credit_Card_Type__c = token.card.brand;
    fs.Expiration_Month__c = String.valueOf(token.card.exp_month).leftPad(2, '0');
    fs.Expiration_Year__c = String.valueOf(token.card.exp_year);
    fs.Stripe_Token_Id__c = token.id;
    fs.Stripe_Token_Card_Id__c = token.card.id;
    fs.Processing_Status__c = 'Tokenized';
    fs.Errors__c = null;
    update fs;

    return fs;
  }

  @RemoteAction
  global static Form_Submission__c updateErrorOnFormSubmission(
    String fsRecordId,
    String errorMsg
  ) {
    Form_Submission__c fs = new Form_Submission__c();
    fs.Id = fsRecordId;
    fs.Processing_Status__c = 'Errored';
    fs.Errors__c = errorMsg;
    update fs;

    return fs;
  }

  global class StripeToken {
    global String client_ip;
    global String created;
    global String id;
    global Boolean livemode;
    global String type;
    global Boolean used;
    global StripeCard card;
  }

  global class StripeCard {
    global String address_zip;
    global String address_zip_check;
    global String brand;
    global String country;
    global String cvc_check;
    global Integer exp_month;
    global Integer exp_year;
    global String funding;
    global String id;
    global String last4;
    global String name;
    global String tokenization_method;
  }
}