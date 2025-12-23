public without sharing class WGI_Directors_EvtRegController {
  public Boolean testMode { get; set; }

  /* Description:
   *
   */
  @AuraEnabled
  public static Id createTransaction(
    WGI_Directors_Models.PaymentResponse res,
    Form_Submission__c fs
  ) {
    Event_Registration_Settings__c evtRegSettings = Event_Registration_Settings__c.getOrgDefaults();

    Historical_Transaction__c ht = new Historical_Transaction__c();
    ht.Transaction_Id__c = res.transactionId;
    ht.Amount__c = fs.Total_Registration_Cost__c;
    ht.Created_Date__c = res.createTime;
    ht.Status__c = res.status;
    ht.Email__c = fs.Email__c;
    ht.First_Name__c = fs.First_Name__c;
    ht.Last_Name__c = fs.Last_Name__c;
    ht.Street__c = fs.Street__c;
    ht.City__c = fs.City__c;
    ht.State_Province__c = fs.State_Province__c;
    ht.Postal_Code__c = fs.Zip_Postal_Code__c;
    ht.Country__c = fs.Country__c;
    ht.Phone__c = fs.Phone__c;
    ht.Form_Submission__c = fs.Id;

    // Only credit card payments are processed through stripe.
    ht.Processed__c = true;

    insert ht;
    return ht.Id;
  }

  /* Description: This method handles the initial charge in stripe when a donation is submitted via the donation page */
  @AuraEnabled
  public static WGI_Directors_Models.PaymentResponse submitPayment(
    WGI_Directors_Models.EventRegistrationSubmission submission
  ) {
    // Handle Charging the Card
    WGI_Directors_Models.PaymentResponse res = new WGI_Directors_Models.PaymentResponse();
    WGI_Directors_EvtRegStripePaymentService paymentService = new WGI_Directors_EvtRegStripePaymentService(
      submission.fs.Test_Mode__c
    );
    paymentService.createOneTimeCardPayment(submission, res);    
    
    // Update Form Submission
    Form_Submission__c fs = new Form_Submission__c();
    fs.Id = submission.fs.Id;
    
    if (String.isNotBlank(res.last4)) {
      fs.Credit_Card_Last_4__c = res.last4;
    }
    if (String.isNotBlank(res.brand)) {
      fs.Credit_Card_Type__c = res.brand;
    }
    if (String.isNotBlank(res.transactionId)) {
      fs.Stripe_Transaction_Id__c = res.transactionId;
    }
    if (String.isNotBlank(res.customerId)) {
      fs.Stripe_Customer_Id__c = res.customerId;
    }

    if (res.success) {
      // Create a Historical Transaction Record when successfully charged.
      if (String.isNotBlank(res.transactionId)) {
        fs.Historical_Transaction__c = createTransaction(res, submission.fs);
      }
      fs.Processing_Status__c = 'Charged';
      fs.Charged__c = true;
      fs.Has_Errors__c = false;
      fs.Errors__c = null;
    } else {
      fs.Processing_Status__c = 'Errored';
      fs.Has_Errors__c = true;
      fs.Errors__c = res.error;
    }
    
    update fs;
    
    return res;
  }

  @AuraEnabled
  public static void updateFSErrors(String fsId, String errMsg) {
    if (String.isNotBlank(fsId) && String.isNotBlank(errMsg)) {
      Form_Submission__c fs = new Form_Submission__c();
      fs.Id = fsId;
      fs.Has_Errors__c = true;
      fs.Errors__c = errMsg;
      update fs;
    }
  }

  @AuraEnabled
  public static void processRegistration(Id formSubmissionId) {
    Process_Event_Registration_Form__e dse = new Process_Event_Registration_Form__e();
    dse.FS_Record_Id__c = formSubmissionId;
    EventBus.publish(dse);
  }

  public class EventRegistrationException extends Exception {
  }
}