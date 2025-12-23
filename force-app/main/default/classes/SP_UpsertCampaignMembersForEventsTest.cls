@IsTest
public with sharing class SP_UpsertCampaignMembersForEventsTest {
    @TestSetup
    static void setupData() {
        WordpressTestHelper.createCustomSettings();
        WordpressTestHelper.turnOffIntegration();

        // Account + Contacts (Primary, Secondary, Financial)
        Account acc = new Account(Name = 'Test Account');
        insert acc;

        Contact primaryContact = new Contact(
            LastName = 'Primary Contact',
            AccountId = acc.Id,
            Email = 'primary-wgi@test.com',
            npe01__HomeEmail__c = 'primary-wgi@test.com'
        );
        Contact secondaryContact = new Contact(
            LastName = 'Secondary Contact',
            AccountId = acc.Id,
            Email = 'secondary-wgi@test.com',
            npe01__HomeEmail__c = 'secondary-wgi@test.com'
        );
        Contact financialContact = new Contact(
            LastName = 'Financial Contact',
            AccountId = acc.Id,
            Email = 'financial-wgi@test.com',
            npe01__HomeEmail__c = 'financial-wgi@test.com'
        );
        insert new List<Contact>{ primaryContact, secondaryContact, financialContact };

        // Get Campaign Record Type by DeveloperName
        Id campaignRtId = Schema.SObjectType.Campaign.getRecordTypeInfosByDeveloperName().get('List').getRecordTypeId();

        // Campaign
        Campaign camp = new Campaign(
            Name = 'Test Campaign 1',
            IsActive = true,
            RecordTypeId = campaignRtId
        );
        insert camp;

        // Season (active)
        Season__c season = new Season__c(
            Name = 'Active Season',
            Start_Date__c = Date.today(),
            End_Date__c = Date.today().addDays(30),
            SP_Active__c = true
        );
        insert season;

        // Events related to Campaign
        Event__c evt1 = new Event__c(
            Name = 'Event A',
            Campaign__c = camp.Id,
            Season__c = season.Id,
            Status__c = 'Active',
            Start_Date__c = Date.today().addDays(7),
            Division_Type__c = 'World Championships'
        );
        insert evt1;

        // Active Group Season with all three contacts
        Group_Season__c gsActive = new Group_Season__c(
            Season__c = season.Id,
            Group__c = acc.Id,
            Name = 'Active Season GS',
            Primary_Contact__c = primaryContact.Id,
            Secondary_Contact__c = secondaryContact.Id,
            Financial_Contact__c = financialContact.Id,
            SP_Requirements_Status__c = 'Complete',
            Division_Class__c = 'Independent A'
        );
        insert gsActive;

        // Create two Group Season Events for same Group Season + Events, with mixed registration requirement statuses
        // These map to SP_UpsertCampaignMembersForEvents.pickBestStatus priority:
        // 'Registered - Incomplete', 'Waitlisted - Incomplete', 'Registered - Complete', 'Waitlisted - Complete'
        Group_Season_Event__c gseForEvt1 = new Group_Season_Event__c(
            Group_Season__c = gsActive.Id,
            Event__c = evt1.Id,
            Postmark_Date__c = Date.today(),
            Registration_Status__c = 'Registered'
        );
        insert gseForEvt1;

        Season_Requirement__c seasonReqDef = new Season_Requirement__c(
            Name = 'Test Season Requirement Def',
            Season__c = season.Id,
            Requirement_Order_Type__c = 'c-6 Weeks'
        );
        insert seasonReqDef;

        Requirement__c seasonReq = new Requirement__c(
            Name = 'Test Requirement',
            Group_Season__c = gsActive.Id,
            Status__c = 'Complete',
            Requirement_Source__c = seasonReqDef.Id
        );

        // Pre-create CampaignMember for Primary only to validate update/upsert behavior.
        CampaignMember existingPrimary = new CampaignMember(
            CampaignId = camp.Id,
            ContactId = primaryContact.Id,
            Status = 'Sent'
        );
        insert existingPrimary;
    }

    @IsTest
    static void testUpsertForPrimarySecondaryFinancialAndStatusDerivation() {
        // Arrange
        List<Event__c> events = [
            SELECT Id, Campaign__c
            FROM Event__c
            WHERE Name IN ('Event A', 'Event B')
            ORDER BY Name
        ];
        System.assertEquals(1, events.size(), 'Expected one event from setup.');

        // Build request with both Event IDs
        SP_UpsertCampaignMembersForEvents.Request req = new SP_UpsertCampaignMembersForEvents.Request();
        req.eventId = events[0].Id;

        // Act
        Test.startTest();
        CampaignMemberStatus cms = new CampaignMemberStatus(
            CampaignId = events[0].Campaign__c,
            Label = 'Registered - Complete'
        );
        insert cms;

        SP_UpsertCampaignMembersForEvents.setCampaignMemberStatusForEvent(
            new List<SP_UpsertCampaignMembersForEvents.Request>{ req }
        );
        Test.stopTest();

        // Assert - derived status should be highest priority among the two GSEs: Registered - Complete
        // Primary, Secondary, and Financial contacts should each have a CampaignMember for the Campaign
        Campaign camp = [
            SELECT Id
            FROM Campaign
            WHERE Name = 'Test Campaign 1'
            LIMIT 1
        ];

        Map<Id, Contact> keyContacts = new Map<Id, Contact>([
            SELECT Id, Email FROM Contact WHERE Email IN ('primary-wgi@test.com','secondary-wgi@test.com','financial-wgi@test.com')
        ]);
        Set<Id> contactIds = keyContacts.keySet();

        List<CampaignMember> cmList = [
            SELECT Id, CampaignId, ContactId, Status, GroupSeasonEventID__c, Group_Season_Event__c
            FROM CampaignMember
            WHERE CampaignId = :camp.Id
              AND ContactId IN :contactIds
        ];
        System.assertEquals(3, cmList.size(), 'Primary, Secondary, and Financial should each have a CampaignMember.');

        for (CampaignMember cm : cmList) {
            System.assertEquals('Registered - Complete', cm.Status, 'All key contacts should get the derived highest priority status.');
            // Assert custom lookup fields were populated when inserted for those without pre-existing CM
            // Primary existed before; Secondary and Financial were inserted by invocable and should have GSE references.
            Contact c = keyContacts.get(cm.ContactId);
            Boolean isPrimary = c.Email == 'primary-wgi@test.com';
            if (isPrimary) {
                // Primary existed; implementation only sets GSE lookups when creating a new CM.
                // We assert nothing about GSE fields for existing record (they may be null).
                // Still validate record exists and status is correct.
                System.assertNotEquals(null, cm.Id, 'Existing primary CM should still exist.');
            } else {
                System.assertNotEquals(null, cm.Group_Season_Event__c, 'Inserted CMs should stamp Group_Season_Event__c.');
                System.assertNotEquals(null, cm.GroupSeasonEventID__c, 'Inserted CMs should stamp GroupSeasonEventID__c.');
            }
        }
    }

    @IsTest
    static void testSafeExitWhenNoEventsProvided() {
        Test.startTest();
        SP_UpsertCampaignMembersForEvents.setCampaignMemberStatusForEvent(
            new List<SP_UpsertCampaignMembersForEvents.Request>()
        );
        Test.stopTest();

        // Count CMs (should be exactly what setup created: 1 pre-existing + upsert not run here)
        Integer cmCount = [SELECT COUNT() FROM CampaignMember];
        System.assertEquals(1, cmCount, 'No new CampaignMembers should be created when no event Ids are passed.');
    }

    @IsTest
    static void testNoActiveSeasonsOrNoRelevantGSEsEarlyReturn() {
        // Create an Event with no active GSEs referencing it to exercise early-return paths
        Campaign camp = [
            SELECT Id FROM Campaign WHERE Name = 'Test Campaign 1' LIMIT 1
        ];
        Event__c evtNoGSE = new Event__c(Name = 'Event No GSE', Campaign__c = camp.Id);
        insert evtNoGSE;

        SP_UpsertCampaignMembersForEvents.Request req = new SP_UpsertCampaignMembersForEvents.Request();
        req.eventId = evtNoGSE.Id;

        Test.startTest();
        SP_UpsertCampaignMembersForEvents.setCampaignMemberStatusForEvent(
            new List<SP_UpsertCampaignMembersForEvents.Request>{ req }
        );
        Test.stopTest();

        // There should still be only the original CM from setup because no relevant GSEs map to this event
        Integer cmCount = [SELECT COUNT() FROM CampaignMember];
        System.assertEquals(1, cmCount, 'No additional CampaignMembers should be created when no relevant GSEs exist.');
    }
}