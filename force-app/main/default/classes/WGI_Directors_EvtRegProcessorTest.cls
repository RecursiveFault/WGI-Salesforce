@isTest
private class WGI_Directors_EvtRegProcessorTest {

  @TestSetup
  static void makeData(){
    WGI_Test_BuildDataHelper.buildDirectorsData();
    Contact con = WGI_Test_BuildDataHelper.getContact('Brian Banana');
    Account grp = WGI_Test_BuildDataHelper.getGroup('Color Guard Group');
    Group_Season__c gs = WGI_Test_BuildDataHelper.getGroupSeason('Color Guard Group');
    Event__c evt = WGI_Test_BuildDataHelper.getEvent('Event Name 1');

    Form_Submission__c fs = new Form_Submission__c();
    fs.Charged__c = true;
    fs.City__c = 'Annville';
    fs.Contact__c = con.Id;
    fs.Country__c = 'United States';
    fs.Credit_Card_Last_4__c = '1234';
    fs.Credit_Card_Type__c = 'Visa';
    fs.Donation_Amount__c = 100;
    fs.Email__c = 'sample.email@example.com';
    fs.Errors__c = null;
    fs.Event_Fees__c = 300;
    fs.Events_JSON__c = '[{"include_pluspass":true,"event_required":false,"event_price":300,"event_pluspass":100,"event_name":"Event Name 1","event_location":"Annville","event_id":"' + evt.Id + '","event_disabled":false,"event_date_formatted":"Mar 4","event_date":"2023-03-04","event_css":"event-card color-guard","event_capacity":true}]';
    fs.Expiration_Month__c = '01';
    fs.Expiration_Year__c = String.valueOf(Date.today().addYears(1).year());
    fs.First_Name__c = 'Sample';
    fs.Form_Submission_JSON__c = '{"zip_postal_code":"12345","total_price":625.0,"test_mode":true,"state_province":"PA","season_id":null,"plus_pass_price":100.0,"phone_number":"9876543210","payment_method":"Credit Card","one_time_fee":125.0,"last_name":"Contact","group_season_id":"' + gs.Id + '","group_id":"' + grp.Id + '","first_name":"Sample","events":[{"include_pluspass":true,"event_required":false,"event_price":300,"event_pluspass":100,"event_name":"Event Name 1","event_location":"Annville","event_id":"' + evt.Id + '","event_disabled":false,"event_date_formatted":"Mar 4","event_date":"2023-03-04","event_css":"event-card color-guard","event_capacity":true}],"event_price":300.0,"email":"sample.email@example.com","donation_amount":100.0,"country":"United States","contact_id":"' + con.Id + '","city":"Annville","address":"123 Test Avenue"}';
    fs.Group__c = grp.Id;
    fs.Group_Season__c = gs.Id;
    fs.Has_Errors__c = false;
    fs.Historical_Transaction__c = null;
    fs.Last_Name__c = 'Contact';
    fs.One_Time_Fee__c = 125;
    fs.Payment_Method__c = 'Credit Card';
    fs.Phone__c = '987-654-3210';
    fs.Plus_Pass_Fees__c = 100;
    fs.Processing_Status__c = 'Charged';
    fs.State_Province__c = 'PA';
    fs.Street__c = '123 Test Avenue';
    fs.Stripe_Customer_Id__c = 'Stripe_Customer_Id';
    fs.Stripe_Token_Card_Id__c = 'Stripe_Token_Card_Id';
    fs.Stripe_Token_Id__c = 'Stripe_Token_Id';
    fs.Stripe_Transaction_Id__c = 'Stripe_Transaction_Id';
    fs.Submitted_On__c = Date.today();
    fs.Terms_Conditions__c = true;
    fs.Test_Mode__c = true;
    fs.Total_Registration_Cost__c = 625;
    fs.Zip_Postal_Code__c = '12345';
    insert fs;
  }

  @isTest
  static void testFormSubmissionProcessing() {
    Form_Submission__c fs = [
      SELECT Id, Group_Season__c
      FROM Form_Submission__c
      WHERE Zip_Postal_Code__c = '12345' LIMIT 1
    ];

    Test.startTest();
    WGI_Directors_EvtRegProcessor processor = new WGI_Directors_EvtRegProcessor(fs.Id);
    processor.run();
    Test.stopTest();

    List<Group_Season_Show__c> gss = [
      SELECT Id
      FROM Group_Season_Show__c
      WHERE Group_Season__c = :fs.Group_Season__c
    ];
    Assert.isTrue(!gss.isEmpty(), 'Group Season Shows should have been created from registration.');

    List<Group_Season_Event__c> gse = [
      SELECT Id
      FROM Group_Season_Event__c
      WHERE Group_Season__c = :fs.Group_Season__c
    ];
    Assert.isTrue(!gse.isEmpty(), 'Group Season Events should have been created from registration.');
  }

  @isTest
  static void testBulkFormSubmissionProcessing() {
    // Platform event triggers are handled in batches up to 2000
    // so this is the max number of submissions that could be processed
    // in a single batch by the EventRegistrationPlatformEventTrigger
    Integer numSubmissions = 2000;

    Form_Submission__c fs = [
      SELECT Id, Group_Season__c
      FROM Form_Submission__c
      WHERE Zip_Postal_Code__c = '12345' LIMIT 1
    ];

    list<Form_Submission__c> fsList = new List<Form_Submission__c>{fs};
    for (Integer i=1; i<numSubmissions; i++) {
      fsList.add(fs.clone(false,true,false,false));
    }

    upsert fsList;

    Test.startTest();
    Integer iterations = 0;
    for (Form_Submission__c fsItem : fsList) {
        if (Limits.getDmlStatements() >= (Limits.getLimitDmlStatements() * 0.95) || Limits.getQueries() >= (Limits.getLimitQueries() * 0.95)) {
            // The DML or SOQL governor limit will likely be hit before all submissions are processed
            // so we abort once we approach either limit and log how many iterations were actually run.
            break;
        }
        WGI_Directors_EvtRegProcessor processor = new WGI_Directors_EvtRegProcessor(fsItem.Id);
        processor.run();
        iterations++;
    }
    Test.stopTest();

    System.debug('Processed ' + iterations + ' of ' + fsList.size() + ' submissions.');

    Assert.isTrue(iterations > 1, 'The loop should have iterated more than once before hitting governor limits.');

    List<Group_Season_Show__c> gss = [
      SELECT Id
      FROM Group_Season_Show__c
      WHERE Group_Season__c = :fs.Group_Season__c
    ];
    Assert.isTrue(!gss.isEmpty(), 'Group Season Shows should have been created from registrations.');

    List<Group_Season_Event__c> gse = [
      SELECT Id
      FROM Group_Season_Event__c
      WHERE Group_Season__c = :fs.Group_Season__c
    ];
    Assert.isTrue(!gse.isEmpty(), 'Group Season Events should have been created from registrations.');
  }

  @isTest
  static void testFormSubmissionProcessingFailure() {
    Form_Submission__c fs = [
      SELECT Id, Group_Season__c
      FROM Form_Submission__c
      WHERE Zip_Postal_Code__c = '12345' LIMIT 1
    ];

    fs.Events_JSON__c = '[{"include_pluspass":true,"event_required":false,"event_price":300,"event_pluspass":100,"event_name":"Event Name 1",';
    update fs;

    Test.startTest();
    WGI_Directors_EvtRegProcessor processor = new WGI_Directors_EvtRegProcessor(fs.Id);
    processor.run();
    Test.stopTest();

    Form_Submission__c res = [
      SELECT Id, Errors__c, Has_Errors__c
      FROM Form_Submission__c
      WHERE Id = :fs.Id
      LIMIT 1
    ];
    Assert.isTrue(res.Has_Errors__c, 'The registration should not be completed with bad JSON.');
  }
}