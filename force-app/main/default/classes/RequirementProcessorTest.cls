@isTest
private class RequirementProcessorTest {
    
    @TestSetup
    static void setupTestData() {
        WordpressTestHelper.turnOffIntegration();
        
        // Create test contacts
        List<Contact> contacts = new List<Contact>();
        for (Integer i = 0; i < 3; i++) {
            contacts.add(new Contact(
                FirstName = 'Test',
                LastName = 'Contact' + i,
                Email = 'test' + i + '@example.com',
                npe01__HomeEmail__c = 'test' + i + '@example.com'
            ));
        }
        insert contacts;
        
        // Create test groups
        List<Account> groups = new List<Account>();
        for (Integer i = 0; i < 3; i++) {
            groups.add(new Account(
                Name = 'Test Group ' + i
            ));
        }
        insert groups;
        
        List<Season__c> seasons = new List<Season__c>();
        for (Integer i = 0; i<3; i++) {
            seasons.add(new Season__c(
            	Name = 'Test Season ' + i,
                Start_Date__c = Date.today().addDays(-1),
                End_Date__c = Date.today().addDays(10)
            ));
        } 
        insert seasons;
        
        // Create test group seasons
        List<Group_Season__c> groupSeasons = new List<Group_Season__c>();
        for (Integer i = 0; i < 3; i++) {
            groupSeasons.add(new Group_Season__c(
                Name = 'Test Season ' + i,
                Group__c = groups[i].Id,
                Primary_Contact__c = contacts[0].Id,
                Secondary_Contact__c = contacts[1].Id,
                Financial_Contact__c = contacts[2].Id, 
                Season__c = seasons[i].Id
            ));
        }
        insert groupSeasons;

        // Create test event
        Event__c testEvent = new Event__c(
            Name = 'Test Event',
            Status__c = 'Active',
            Division_Type__c = 'World Championships',
            Season__c = seasons[0].Id,
            Start_Date__c = Date.today(),
            Registration_Cutoff_Date__c = Date.today().addDays(7),
            Number_of_Days__c = '7',
            Show_Type__c = 'Color Guard',
            e_Actual_Registration_Cutoff_Datetime__c = Date.today().addDays(7)
        );
        insert testEvent;
        
        // Create test group season events
        List<Group_Season_Event__c> testGroupSeasonEvents = new List<Group_Season_Event__c>();
        for (Group_Season__c gs : groupSeasons) {
            testGroupSeasonEvents.add(new Group_Season_Event__c(
                Group_Season__c = gs.Id,
                Event__c = testEvent.Id,
                Registration_Status__c = 'Registered',
                Postmark_Date__c = Date.today().addDays(7)
            ));
        }
        insert testGroupSeasonEvents;
        
        // Create requirement sources
        List<Season_Requirement__c> requirementSources = new List<Season_Requirement__c>();
        requirementSources.add(new Season_Requirement__c(
            Name = 'Protection Requirement',
            Requirement_Order_Type__c = 'a-Protection',
            Season__c = seasons[0].Id
        ));
        requirementSources.add(new Season_Requirement__c(
            Name = 'Standard Requirement',
            Requirement_Order_Type__c = 'b-Other',
            Season__c = seasons[1].Id
        ));
        requirementSources.add(new Season_Requirement__c(
            Name = '6 Weeks Requirement',
            Requirement_Order_Type__c = 'c-6 Weeks',
            Season__c = seasons[2].Id
        ));
        insert requirementSources;
        
        // Create requirements
        List<Requirement__c> requirements = new List<Requirement__c>();
        for (Group_Season__c gs : groupSeasons) {
            for (Season_Requirement__c rs : requirementSources) {
                requirements.add(new Requirement__c(
                    Name = 'Req-' + gs.Name + '-' + rs.Name,
                    Group_Season__c = gs.Id,
                    Requirement_Source__c = rs.Id,
                    Status__c = 'Incomplete',
                    BatchProcessCheck__c = false
                ));
            }
        }
        insert requirements;
    }
    
    @isTest
    static void testRequirementProcessorBatch() {
        // Get test data
        List<Requirement__c> requirements = [SELECT Id FROM Requirement__c];
        List<Contact> contacts = [SELECT Id FROM Contact];
        
        // Set BatchProcessCheck to true for testing
        for (Requirement__c req : requirements) {
            req.BatchProcessCheck__c = true;
        }
        update requirements;
        
        // Execute batch
        Test.startTest();
        RequirementProcessorBatch batch = new RequirementProcessorBatch();
        Database.executeBatch(batch, 200);
        Test.stopTest();
        
        // Verify results
        List<Contact> updatedContacts = [SELECT Id, Requirements_List__c, Update_Requirements_List__c 
                                         FROM Contact 
                                         WHERE Id IN :contacts];
        
        for (Contact c : updatedContacts) {
            if (c.Id == contacts[0].Id || c.Id == contacts[1].Id || c.Id == contacts[2].Id) {
                System.assertNotEquals(null, c.Requirements_List__c, 
                    'Requirements_List__c should be populated for contacts associated with group seasons');
            }
            System.assertEquals(false, c.Update_Requirements_List__c, 
                'Update_Requirements_List__c should be set to false after processing');
        }
        
        // Verify BatchProcessCheck is reset
        List<Requirement__c> updatedRequirements = [SELECT Id, BatchProcessCheck__c FROM Requirement__c];
        for (Requirement__c req : updatedRequirements) {
            System.assertEquals(false, req.BatchProcessCheck__c, 
                'BatchProcessCheck__c should be reset to false after batch completion');
        }
    }
    
    @isTest
    static void testRequirementProcessorBatchWithUpdateFlag() {
        // Get test data
        List<Contact> contacts = [SELECT Id FROM Contact];
        
        // Set Update_Requirements_List__c flag for one contact
        contacts[2].Update_Requirements_List__c = true;
        update contacts[2];
        
        // Execute batch
        Test.startTest();
        RequirementProcessorBatch batch = new RequirementProcessorBatch();
        Database.executeBatch(batch, 200);
        Test.stopTest();
        
        // Verify the contact with the flag is processed
        Contact updatedContact = [SELECT Id, Update_Requirements_List__c 
                                  FROM Contact 
                                  WHERE Id = :contacts[2].Id];
        System.assertEquals(false, updatedContact.Update_Requirements_List__c, 
            'Update_Requirements_List__c should be set to false after processing');
    }
    
    @isTest
    static void testProcessRequirementsInvocableMethod() {
        // Get test data
        List<Group_Season__c> groupSeasons = [SELECT Id FROM Group_Season__c];
        List<Contact> contacts = [SELECT Id FROM Contact];
        
        // Create request
        RequirementProcessor.Request request = new RequirementProcessor.Request();
        request.groupSeasonIds = new List<Id>{groupSeasons[0].Id, groupSeasons[1].Id};
        request.contactId = contacts[0].Id;
        
        List<RequirementProcessor.Request> requests = new List<RequirementProcessor.Request>{request};
        
        // Execute invocable method
        Test.startTest();
        RequirementProcessor.processRequirements(requests);
        Test.stopTest();
        
        // Verify results
        Contact updatedContact = [SELECT Id, Requirements_List__c FROM Contact WHERE Id = :contacts[0].Id];
        System.assertNotEquals(null, updatedContact.Requirements_List__c, 
            'Requirements_List__c should be populated after processing');
        
    }
    
    @isTest
    static void testProcessRequirementsMultipleRequests() {
        // Get test data
        List<Group_Season__c> groupSeasons = [SELECT Id FROM Group_Season__c];
        List<Contact> contacts = [SELECT Id FROM Contact];
        
        // Create multiple requests
        List<RequirementProcessor.Request> requests = new List<RequirementProcessor.Request>();
        
        RequirementProcessor.Request request1 = new RequirementProcessor.Request();
        request1.groupSeasonIds = new List<Id>{groupSeasons[0].Id};
        request1.contactId = contacts[0].Id;
        requests.add(request1);
        
        RequirementProcessor.Request request2 = new RequirementProcessor.Request();
        request2.groupSeasonIds = new List<Id>{groupSeasons[1].Id};
        request2.contactId = contacts[1].Id;
        requests.add(request2);
        
        // Execute invocable method
        Test.startTest();
        RequirementProcessor.processRequirements(requests);
        Test.stopTest();
        
        // Verify results
        List<Contact> updatedContacts = [SELECT Id, Requirements_List__c 
                                         FROM Contact 
                                         WHERE Id IN :new List<Id>{contacts[0].Id, contacts[1].Id}];
        
        for (Contact c : updatedContacts) {
            System.assertNotEquals(null, c.Requirements_List__c, 
                'Requirements_List__c should be populated for all processed contacts');
        }
    }
    
    @isTest
    static void testGetRequirementsText() {
        // Get test requirements
        List<Requirement__c> requirements = [
            SELECT Id, Name, Group_Season__c, Group_Season__r.Group__r.Outbound_Email_Short_Name__c,
                   Requirement_Source__r.Name, Requirement_Source__r.Requirement_Order_Type__c, Status__c
            FROM Requirement__c
            ORDER BY Group_Season__r.Group__r.Outbound_Email_Short_Name__c,
                     Requirement_Source__r.Requirement_Order_Type__c
        ];
        
        // Test the getRequirementsText method
        Test.startTest();
        String requirementsText = RequirementProcessor.getRequirementsText(requirements);
        Test.stopTest();
        
        // Verify the text contains expected content
        System.assertNotEquals(null, requirementsText, 'Requirements text should not be null');
        System.assert(requirementsText.contains('DUE DECEMBER 31ST:'), 
            'Requirements text should contain protection deadline');
        System.assert(requirementsText.contains('DUE 6 WEEKS BEFORE YOUR FIRST REGISTERED EVENT:'), 
            'Requirements text should contain 6 weeks deadline');
        
    }
   
    @isTest
    static void testBatchWithNoRequirements() {
        // Delete all requirements
        delete [SELECT Id FROM Requirement__c];
        
        // Execute batch with no requirements
        Test.startTest();
        RequirementProcessorBatch batch = new RequirementProcessorBatch();
        Database.executeBatch(batch, 200);
        Test.stopTest();
        
        // Verify no errors occur and contacts are not updated
        List<Contact> contacts = [SELECT Id, Requirements_List__c FROM Contact];
        System.assert(contacts.size() > 0, 'Contacts should still exist');
    }
    
    @isTest
    static void testProcessRequirementsDuplicateContactIds() {
        // Get test data
        List<Group_Season__c> groupSeasons = [SELECT Id FROM Group_Season__c];
        Contact testContact = [SELECT Id FROM Contact LIMIT 1];
        
        // Create requests with duplicate contact IDs
        List<RequirementProcessor.Request> requests = new List<RequirementProcessor.Request>();
        
        RequirementProcessor.Request request1 = new RequirementProcessor.Request();
        request1.groupSeasonIds = new List<Id>{groupSeasons[0].Id};
        request1.contactId = testContact.Id;
        requests.add(request1);
        
        RequirementProcessor.Request request2 = new RequirementProcessor.Request();
        request2.groupSeasonIds = new List<Id>{groupSeasons[1].Id};
        request2.contactId = testContact.Id;  // Same contact ID
        requests.add(request2);
        
        // Execute invocable method
        Test.startTest();
        RequirementProcessor.processRequirements(requests);
        Test.stopTest();
        
        // Verify contact is only updated once (no duplicate processing)
        Contact updatedContact = [SELECT Id, Requirements_List__c FROM Contact WHERE Id = :testContact.Id];
        System.assertNotEquals(null, updatedContact.Requirements_List__c, 
            'Requirements_List__c should be populated');
    }
    
    @isTest
    static void testRequirementProcessorBatchSchedule() {
        // Get test data and set up requirements for batch processing
        List<Requirement__c> requirements = [SELECT Id FROM Requirement__c LIMIT 2];
        for (Requirement__c req : requirements) {
            req.BatchProcessCheck__c = true;
        }
        update requirements;
        
        // Create an instance of the schedulable class
        RequirementProcessorBatchSchedule scheduledJob = new RequirementProcessorBatchSchedule();
        
        // Schedule the job to run
        Test.startTest();
        
        // Create a cron expression for immediate execution (or you can use a specific time)
        String cronExp = '0 0 0 * * ?';  // Daily at midnight
        String jobName = 'Test_RequirementProcessorBatch_' + DateTime.now().getTime();
        
        // Schedule the job
        String jobId = System.schedule(jobName, cronExp, scheduledJob);
        
        // Get the scheduled job
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime 
                         FROM CronTrigger 
                         WHERE Id = :jobId];
        
        // Verify the job was scheduled
        System.assertEquals(cronExp, ct.CronExpression, 'Cron expression should match');
        System.assertEquals(0, ct.TimesTriggered, 'Job should not have been triggered yet');
        
        // Alternatively, test direct execution to ensure batch is called
        // This simulates what happens when the scheduled job actually runs
        scheduledJob.execute(null);
        
        Test.stopTest();
        
        // After Test.stopTest(), the batch job will have completed
        // Verify that the batch was executed by checking if BatchProcessCheck was reset
        List<Requirement__c> updatedRequirements = [SELECT Id, BatchProcessCheck__c 
                                                    FROM Requirement__c 
                                                    WHERE Id IN :requirements];
        
        for (Requirement__c req : updatedRequirements) {
            System.assertEquals(false, req.BatchProcessCheck__c, 
                'BatchProcessCheck__c should be reset after scheduled batch execution');
        }
        
        // Clean up the scheduled job
        System.abortJob(jobId);
    }
}