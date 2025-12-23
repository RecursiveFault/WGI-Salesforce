@isTest
private class WGI_Judges_ModelsTest {

    // Utility method to create test data
    private static void createTestData() {
        WordpressTestHelper.turnOffIntegration();

        Date myDate = Date.newInstance(2011, 11, 18);
        Time myTime = Time.newInstance(3, 3, 3, 0);
        DateTime dt = DateTime.newInstance(myDate, myTime);
        
        Season__c season = new Season__c(
            // Set necessary fields
            Name = 'Test season',
            Start_Date__c = myDate,
            End_Date__c = myDate
        );
        insert season;

        // Create an event record
        Event__c event = new Event__c(
            // Set necessary fields
            Season__c = season.Id,
            Name = 'Test event',
            Status__c = 'Pending',
            Division_Type__c = 'Regional',
            Start_Date__c = myDate,
            Show_Type__c = 'Percussion',
            Registration_Cutoff_Date__c = myDate,
            e_Actual_Registration_Cutoff_Datetime__c = dt
            );
        insert event;
        
        // Create a show record
        Show__c show = new Show__c(
            Event__c = event.Id,
            Name = 'Test show',
            Show_Date__c = myDate
        );
        insert show;
        
        // Create an unapproved Invoice record
        Show_Personnel__c sp = new Show_Personnel__c(
            Show__c = show.Id
        );
        insert sp;

        // Create an unapproved Invoice record
        Season_Requirement__c sr = new Season_Requirement__c(
            Season__c = season.Id,
            Name = 'Test season requirement'
        );
        insert sr;

        // Create an unapproved Invoice record
        Contact c = new Contact(
            LastName = 'Test Contact',
            npe01__HomeEmail__c = 'test@test.com'
        );
        insert c;

        // Create an unapproved Invoice record
        Judge_Requirement__c jr = new Judge_Requirement__c(
            Requirement_Source__c = sr.Id,
            Name = 'Test requirement',
            Judge__c = c.Id
        );
        insert jr;
    }

    @isTest
    static void testWGIJudgesShow() {
        createTestData();
        Show__c show = [SELECT Id, Name, Show_Date__c, Event__c, Event__r.Name, Event__r.Start_Date__c, Event__r.Location__c, (SELECT Id, Type__c, Status__c, Contract_Signed_Date__c FROM Show_Personnel__r) FROM Show__c LIMIT 1];

        Test.startTest();
        //Create Show class instance
        WGI_Judges_Models.Show showModelFromRecord = new WGI_Judges_Models.Show(show);
        WGI_Judges_Models.Show showModel = new WGI_Judges_Models.Show();
        Test.stopTest();

        List<WGI_Judges_Models.Show> showList = new List<WGI_Judges_Models.Show>{showModel, showModelFromRecord};

        System.assertNotEquals(null, showList, 'Models should not be null');
    }

    @isTest
    static void testWGIJudgesJudge() {
        createTestData();
        Show_Personnel__c judge = [SELECT Id, Name, Show__r.Event__r.Name, Show__r.Event__r.Start_Date__c, Number_of_Days__c, Status__c, Judge_Name__c, Type__c, Special_Notes__c, Contract_Signed_Date__c FROM Show_Personnel__c LIMIT 1];

        Test.startTest();
        //Create Show class instance
        WGI_Judges_Models.Judge JudgeModelFromRecord = new WGI_Judges_Models.Judge(judge);
        WGI_Judges_Models.Judge JudgeModel = new WGI_Judges_Models.Judge();
        Test.stopTest();

        List<WGI_Judges_Models.Judge> JudgeList = new List<WGI_Judges_Models.Judge>{JudgeModel, JudgeModelFromRecord};

        System.assertNotEquals(null, JudgeList, 'Models should not be null');
        
        String numberOfDays = String.valueOf(judge.Number_of_Days__c);
        numberOfDays = numberOfDays != null ? numberOfDays : 'X';

        System.assertEquals(JudgeModelFromRecord.numDays, numberOfDays);
    }

    @isTest
    static void testWGIJudgesRequirement() {
        createTestData();
        Judge_Requirement__c rqrmnt = [SELECT Id, Name, Judge__c, Judge__r.Name,  Content_Document_Id__c, Unique_Id__c, Submitted_Date__c, Status__c, DocuSign_Recipient__c, Reason_Returned__c, Requirement_Source__r.Id, Requirement_Source__r.Name, Requirement_Source__r.Description__c, Requirement_Source__r.Action__c, Requirement_Source__r.DocuSign_Powerform_URL__c, Requirement_Source__r.Flow_API_Name__c, Requirement_Source__r.Required__c, Requirement_Source__r.Allow_Multiple_Submissions__c FROM Judge_Requirement__c LIMIT 1];

        Test.startTest();
        //Create Show class instance
        WGI_Judges_Models.Requirement RequirementModelFromRecord = new WGI_Judges_Models.Requirement(rqrmnt);
        Test.stopTest();

        System.assertNotEquals(null, RequirementModelFromRecord, 'Models should not be null');
    }
}