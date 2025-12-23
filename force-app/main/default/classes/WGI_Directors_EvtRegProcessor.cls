public without sharing class WGI_Directors_EvtRegProcessor {
  private Form_Submission__c fs;
  private Contact contact;
  private Account account;
  private Season__c season;

  public WGI_Directors_EvtRegProcessor(Form_Submission__c submission) {
    this.fs = submission;
  }

  public WGI_Directors_EvtRegProcessor(Id fsId) {
    String fsQuery =
      'SELECT ' +
      getQueryFields() +
      ' FROM Form_Submission__c WHERE Id = \'' +
      fsId +
      '\'';
    List<Form_Submission__c> donationQuery = Database.query(fsQuery);
    this.fs = donationQuery[0];
  }

  private static String getQueryFields() {
    Map<String, Schema.SObjectField> fieldMap = Schema.SObjectType.Form_Submission__c.fields.getMap();
    List<String> fields = new List<String>();
    for (Schema.SObjectField sObjField : fieldMap.values()) {
      Schema.DescribeFieldResult dfr = sObjField.getDescribe();
      fields.add(dfr.getName());
    }
    return String.join(fields, ',');
  }

  private static void updateGroupSeasonRecord(Form_Submission__c fs) {
    if (fs.One_Time_Fee__c > 0) {
      Group_Season__c gs = new Group_Season__c();
      gs.Id = fs.Group_Season__c;
      gs.Processing_Fee__c = 'Paid';
      update gs;
    }
  }

  private static void createGroupSeasonEvents(Form_Submission__c fs) {
    List<Group_Season_Event__c> gses = new List<Group_Season_Event__c>();
    List<Group_Season_Show__c> gsss = new List<Group_Season_Show__c>();

    String divisionType = '%' + fs.Division_Type__c + '%';
    // Get Events
    List<WGI_Directors_Models.EventInfo> events = (List<WGI_Directors_Models.EventInfo>) JSON.deserialize(
      fs.Events_JSON__c, List<WGI_Directors_Models.EventInfo>.class
    );
    // Build set of SF event ids
    Set<Id> eventIds = new Set<Id>();
    for (WGI_Directors_Models.EventInfo evt : events) {
      eventIds.add(evt.event_id);
    }
    // Create a map of shows
    Map<Id, Show__c> showMap = new Map<Id, Show__c>();
    for (Show__c show : [
      SELECT Id, Event__c
      FROM Show__c
      WHERE Type__c LIKE :divisionType
        AND Event__c IN :eventIds
        AND Classes__c INCLUDES (:fs.Division_Class__c)
        AND Sub_Type__c = 'Prelims'
      ORDER BY Capacity__c DESC
    ]) {
      showMap.put(show.Event__c, show);
    }

    // Query existing GSE records so we don't create duplicate registrations
    Map<Id, Id> gseMap = new Map<Id, Id>();
    for (Group_Season_Event__c gse : [
      SELECT Id, Group_Season__c, Event__c
      FROM Group_Season_Event__c
      WHERE Group_Season__c = :fs.Group_Season__c
        AND Event__c IN :eventIds
    ]) {
      gseMap.put(gse.Event__c, gse.Id);
    }

    // Query existing GSE records so we don't create duplicate registrations
    Map<Id, Id> gssMap = new Map<Id, Id>();
    for (Group_Season_Show__c gss : [
      SELECT Id, Group_Season__c, Show__r.Event__c
      FROM Group_Season_Show__c
      WHERE Group_Season__c = :fs.Group_Season__c
        AND Show__r.Event__c IN :eventIds
    ]) {
      gssMap.put(gss.Show__r.Event__c, gss.Id);
    }

    // Upsert GSE records
    for (WGI_Directors_Models.EventInfo evt : events) {
      Group_Season_Event__c gse = new Group_Season_Event__c();
      gse.Id = gseMap.containsKey(evt.event_id) ? gseMap.get(evt.event_id) : null;
      gse.Event__c = evt.event_id;
      gse.Group_Season__c = fs.Group_Season__c;
      gse.Payment_Status__c = fs.Charged__c ? 'Paid' : 'Pending';
      gse.Plus_Pass__c = evt.include_pluspass == true;
      gse.Postmark_Date__c = fs.Submitted_On__c;
      gse.Registration_Date__c = Date.valueOf(fs.Submitted_On__c);
      gse.Registration_Status__c = !evt.event_capacity ? 'Waitlisted' : 'Registered';
      gse.Form_Submission__c = fs.Id;
      gse.Division_Class__c = fs.Division_Class__c;
      gses.add(gse);

      if (showMap.containsKey(evt.event_id)) {
        Group_Season_Show__c gss = new Group_Season_Show__c();
        gss.Id = gssMap.containsKey(evt.event_id) ? gssMap.get(evt.event_id) : null;
        gss.Show__c = showMap.get(evt.event_id).Id;
        gss.Group_Season__c = fs.Group_Season__c;
        gss.Division_Class__c = fs.Division_Class__c;
        gss.Participation_Type__c = 'Competing';
        gss.Plus_Pass__c = evt.include_pluspass == true;
        gss.Postmark_Date__c = fs.Submitted_On__c;
        gss.Status__c = !evt.event_capacity ? 'Waitlisted' : 'Registered';
        gss.Form_Submission__c = fs.Id;
        gss.Group_Season_Event__r = gse;
        gsss.add(gss);
      }
    }

    upsert gses;

    if (!gsss.isEmpty()) {
      for (Group_Season_Show__c gss : gsss) {
        gss.Group_Season_Event__c = gss.Group_Season_Event__r?.Id;
      }

      upsert gsss;
    }
  }

  public void sendReceiptEmail(Form_Submission__c fs) {
    Event_Registration_Settings__c evtRegSettings = Event_Registration_Settings__c.getOrgDefaults();
    List<OrgWideEmailAddress> orgWideEmail = [
      SELECT Id
      FROM OrgWideEmailAddress
      WHERE
        DisplayName = :evtRegSettings.Receipt_Invoice_From_Email_Address__c
        OR Address = :evtRegSettings.Receipt_Invoice_From_Email_Address__c
        OR DisplayName = :evtRegSettings.Receipt_Invoice_Email_Display_From__c
    ];

    // Determine email template to use
    String templateId;
    String relatedObjectId;
    if ((fs.Payment_Method__c == 'Credit Card')) {
      templateId = evtRegSettings.Receipt_Template_Id__c;
      relatedObjectId = fs.Id;
    } else if ((fs.Payment_Method__c == 'Purchase Order')){
      templateId = evtRegSettings.Purchase_Order_Receipt_Id__c;
      relatedObjectId = fs.Id;
    } else {
      templateId = evtRegSettings.Invoice_Template_Id__c;
      relatedObjectId = fs.Id;
    }

    Id contactId = this.contact != null
      ? this.contact.Id
      : fs.Contact__c != null ? fs.Contact__c : null;

    List<Messaging.SingleEmailMessage> emailsToSend = new List<Messaging.SingleEmailMessage>();
    if (
      ((String.isNotBlank(templateId) && !Test.isRunningTest()) || Test.isRunningTest()) &&
      contactId != null &&
      relatedObjectId != null &&
      fs.Last_Email_Receipt_Invoice_Sent__c == null
    ) {
      Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
      if (!orgWideEmail.isEmpty()) {
        email.setOrgWideEmailAddressId(orgWideEmail[0].Id);
      } else {
        email.setSenderDisplayName(evtRegSettings.Receipt_Invoice_Email_Display_From__c);
      }
      if (String.isNotBlank(evtRegSettings.Receipt_Invoice_BCC_Email__c)) {
        email.setBccAddresses(evtRegSettings.Receipt_Invoice_BCC_Email__c.remove(' ').split(','));
      }
      email.setTemplateID(templateId);
      email.setTargetObjectId(contactId);
      email.setWhatId(relatedObjectId);
      email.setSaveAsActivity(false);
      emailsToSend.add(email);
    }

    if (!emailsToSend.isEmpty()) {
      try {
        if (!Test.isRunningTest()) {
          System.debug(
            'DonationPageProcessor: Receipt for online donation (fs Id: ' +
            fs.Id +
            ')'
          );
          Messaging.reserveSingleEmailCapacity(emailsToSend.size());
          Messaging.sendEmail(emailsToSend);
        }
        this.fs.Last_Email_Receipt_Invoice_Sent__c = Datetime.now();
      } catch (Exception e) {
        String errMsg =
          e.getLineNumber() +
          ': ' +
          e.getMessage() +
          '\r\n' +
          e.getStackTraceString();

        this.fs.Id = fs.Id;
        this.fs.Has_Errors__c = true;
        this.fs.Errors__c = errMsg;
        this.fs.Processing_Status__c = 'Errored';
      }
    }
  }

  public void run() {
    try {
      // Get Custom Settings
      Event_Registration_Settings__c evtRegSettings = Event_Registration_Settings__c.getOrgDefaults();

      // Create Registrations
      updateGroupSeasonRecord(this.fs);
      createGroupSeasonEvents(this.fs);

      // Send Invoice/Receipt Email
      sendReceiptEmail(this.fs);

      // Processing Successful
      // this.fs.Has_Errors__c = false;
      // this.fs.Errors__c = null;
      this.fs.Processing_Status__c = 'Complete';
    } catch (Exception e) {
      this.fs.Has_Errors__c = true;
      this.fs.Processing_Status__c = 'Errored';
      this.fs.Errors__c =
        e.getLineNumber() +
        ': ' +
        e.getMessage() +
        '\r\n' +
        e.getStackTraceString();
    }
    update this.fs;
  }

  public class QueueableHandler implements Queueable, Database.AllowsCallouts, Finalizer {
    public List<Id> fsIds = new List<Id>();
    public Boolean isRetry = false;

    public QueueableHandler(List<Id> fsIds) {
      this.fsIds = fsIds;
    }

    public QueueableHandler(List<Id> fsIds, Boolean isRetry) {
      this.fsIds = fsIds;
      this.isRetry = isRetry;
    }

    public void execute(QueueableContext context) {
        // Any exception thrown will be handled by finalizer
        System.attachFinalizer(this);

        if (fsIds.isEmpty()) {
            return;
        }

        WGI_Directors_EvtRegProcessor processor = new WGI_Directors_EvtRegProcessor(fsIds[0]);
        processor.run();

        chainNextJob();
    }

    public void execute(FinalizerContext finalizerContext) {

        Id parentJobId = finalizerContext.getAsyncApexJobId();
        System.ParentJobResult result = finalizerContext.getResult();

        if (result == System.ParentJobResult.UNHANDLED_EXCEPTION) {
            System.Exception e = finalizerContext.getException();
            System.debug('WGI_Directors_EvtRegProcessor.QueueableHandler job id ' + parentJobId + ' failed with an exception: ' + e.getMessage());

            if (isRetry) {
                // Log error and proceed if this is the second attempt resulting in a failure
                Form_Submission__c fs = new Form_Submission__c(
                    Id = fsIds[0],
                    Has_Errors__c = true,
                    Processing_Status__c = 'Errored',
                    Errors__c = e.getLineNumber() + ': ' + e.getMessage() + '\r\n' + e.getStackTraceString()
                );
                update fs;
                chainNextJob();
            } else {
                retryJob();
            }
        }
    }

    private void chainNextJob() {
        if (fsIds.isEmpty()) {
            return;
        }

        fsIds.remove(0);

        if (!fsIds.isEmpty()) {
          WGI_Directors_EvtRegProcessor.QueueableHandler processor = new WGI_Directors_EvtRegProcessor.QueueableHandler(fsIds);
          if (!Test.isRunningTest()) System.enqueueJob(processor);
        }
    }

    private void retryJob() {
        WGI_Directors_EvtRegProcessor.QueueableHandler processor = new WGI_Directors_EvtRegProcessor.QueueableHandler(fsIds, true);
        if (!Test.isRunningTest()) System.enqueueJob(processor);
    }
  }
}