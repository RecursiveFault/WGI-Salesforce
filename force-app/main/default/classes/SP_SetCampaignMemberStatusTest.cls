@IsTest
public with sharing class SP_SetCampaignMemberStatusTest {
    @TestSetup
    static void setupData() {
        WordpressTestHelper.turnOffIntegration();

        // Basic Account + Contact
        Account acc = new Account(
            Name = 'Test Account'
        );
        insert acc;

        Contact primaryContact = new Contact(
            LastName = 'Contact One',
            AccountId = acc.Id,
            Email = 'contactone-wgi@test.com',
            npe01__HomeEmail__c = 'contactone-wgi@test.com'
        );
        insert primaryContact;

        // Campaign
        Campaign camp = new Campaign(
            Name = 'Test Campaign 1',
            IsActive = true
        );
        insert camp;

        // Event__c (custom object) related to Campaign
        Event__c evt = new Event__c(
            Name = 'Test Event 1',
            Campaign__c = camp.Id
        );
        insert evt;

        Season__c season = new Season__c(
            Name = 'Test Season 1',
            Start_Date__c = Date.today(),
            End_Date__c = Date.today().addDays(10),
            SP_Active__c = true
        );
        insert season;

        Season_Requirement__c seasonReqDef = new Season_Requirement__c(
            Name = 'Test Season Requirement Def',
            Season__c = season.Id,
            Requirement_Order_Type__c = 'c-6 Weeks'
        );
        insert seasonReqDef;

        // Active Group_Season__c for the contact
        Group_Season__c groupSeason = new Group_Season__c(
            Season__c = season.Id,
            Group__c = acc.Id,
            Name = 'Test Season 1',
            Primary_Contact__c = primaryContact.Id,
            SP_Requirements_Status__c = 'Complete'
        );
        insert groupSeason;

        Requirement__c seasonReq = new Requirement__c(
            Name = 'Test Requirement',
            Group_Season__c = groupSeason.Id,
            Status__c = 'Complete',
            Requirement_Source__c = seasonReqDef.Id
        );
        insert seasonReq;

        Group_Season_Event__c gse1 = new Group_Season_Event__c(
            Group_Season__c = groupSeason.Id,
            Event__c = evt.Id,
            Postmark_Date__c = Date.today(),
            Registration_Status__c = 'Registered'
        );

        Group_Season_Event__c gse2 = new Group_Season_Event__c(
            Group_Season__c = groupSeason.Id,
            Event__c = evt.Id,
            Postmark_Date__c = Date.today(),
            Registration_Status__c = 'Waitlisted'
        );

        insert new List<Group_Season_Event__c>{ gse1, gse2 };

        // CampaignMember for the Campaign + Contact
        CampaignMember cm = new CampaignMember(
            CampaignId = camp.Id,
            ContactId = primaryContact.Id,
            Status = 'Sent'
        );
        insert cm;
    }

    @IsTest
    static void testPriorityStatusAndStatusInsert() {
        // Get the GSEs created in test setup
        List<Group_Season_Event__c> gses = [
            SELECT Id, Name
            FROM Group_Season_Event__c
        ];
        System.assertEquals(2, gses.size(), 'Expected two test GSE records.');

        // Build the invocable request
        SP_SetCampaignMemberStatus.Request req = new SP_SetCampaignMemberStatus.Request();
        req.groupSeasonEventIds = new List<Id>{
            gses[0].Id,
            gses[1].Id
        };

        Test.startTest();
        SP_SetCampaignMemberStatus.setCampaignMemberStatus(
            new List<SP_SetCampaignMemberStatus.Request>{ req }
        );
        Test.stopTest();

        // Assert CampaignMember status was updated
        CampaignMember updatedCm = [
            SELECT Status, CampaignId, ContactId
            FROM CampaignMember
            WHERE Campaign.Name = 'Test Campaign 1'
            LIMIT 1
        ];
        System.assertEquals(
            'Registered - Complete',
            updatedCm.Status,
            'CampaignMember should get highest priority status.'
        );

        // Assert a CampaignMemberStatus was created with the correct label
        List<CampaignMemberStatus> cmsList = [
            SELECT Id, Label
            FROM CampaignMemberStatus
            WHERE CampaignId = :updatedCm.CampaignId
        ];
        System.assertEquals(1, cmsList.size(), 'Exactly one CampaignMemberStatus should have been created.');
        System.assertEquals(
            'Registered - Complete',
            cmsList[0].Label,
            'Created CampaignMemberStatus should match derived status.'
        );
    }

    @IsTest
    static void testExistingCampaignMemberStatusReused() {
        // Reuse baseline data from @TestSetup
        Campaign camp = [
            SELECT Id
            FROM Campaign
            WHERE Name = 'Test Campaign 1'
            LIMIT 1
        ];

        Group_Season_Event__c gse1 = [
            SELECT Id
            FROM Group_Season_Event__c
            WHERE Registration_Status__c = 'Registered'
            LIMIT 1
        ];
        Group_Season_Event__c gse2 = [
            SELECT Id
            FROM Group_Season_Event__c
            WHERE Registration_Status__c = 'Waitlisted'
            LIMIT 1
        ];

        // Pre-create a CampaignMemberStatus for the same label
        CampaignMemberStatus existing = new CampaignMemberStatus(
            CampaignId = camp.Id,
            Label = 'Registered - Complete'
        );
        insert existing;

        // Build request
        SP_SetCampaignMemberStatus.Request req = new SP_SetCampaignMemberStatus.Request();
        req.groupSeasonEventIds = new List<Id>{ gse1.Id, gse2.Id };

        Test.startTest();
        SP_SetCampaignMemberStatus.setCampaignMemberStatus(
            new List<SP_SetCampaignMemberStatus.Request>{ req }
        );
        Test.stopTest();

        // Make sure we did NOT create a duplicate CampaignMemberStatus for that label
        List<CampaignMemberStatus> cmsList = [
            SELECT Id, Label
            FROM CampaignMemberStatus
            WHERE CampaignId = :camp.Id
              AND Label = 'Registered - Complete'
        ];
        System.assertEquals(
            1,
            cmsList.size(),
            'Should not create a duplicate CampaignMemberStatus when one already exists.'
        );

        // CampaignMember should still have correct status
        CampaignMember updatedCm = [
            SELECT Status
            FROM CampaignMember
            WHERE CampaignId = :camp.Id
            LIMIT 1
        ];
        System.assertEquals(
            'Registered - Complete',
            updatedCm.Status,
            'CampaignMember should still be updated to the derived status.'
        );
    }

    @IsTest
    static void testNoIdsSafeExit() {
        // Call with an empty list of requests – should just exit quietly.
        Test.startTest();
        SP_SetCampaignMemberStatus.setCampaignMemberStatus(
            new List<SP_SetCampaignMemberStatus.Request>()
        );
        Test.stopTest();

        // There should be no CampaignMemberStatus records yet
        Integer statusCount = [
            SELECT COUNT()
            FROM CampaignMemberStatus
        ];
        System.assertEquals(
            0,
            statusCount,
            'No CampaignMemberStatus records should be created when no GSE Ids are passed.'
        );
    }

}