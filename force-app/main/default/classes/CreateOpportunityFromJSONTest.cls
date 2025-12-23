@isTest
public class CreateOpportunityFromJSONTest {

    @testSetup
    static void setupTestData() {
        // Account
        Account acct = new Account(Name = 'Test Group');
        insert acct;

        // Contact - includes Home Email for validation rule
        Contact contact = new Contact(
            FirstName = 'Test',
            LastName = 'User',
            Email = 'test@example.com',
            npe01__HomeEmail__c = 'home@example.com',
            AccountId = acct.Id
        );
        insert contact;

        // Product and Pricebook Entry
        Product2 prod = new Product2(Name = 'Winds - Plus! Late', IsActive = true, Family = 'Winds');
        insert prod;

        Id stdPricebookId = Test.getStandardPricebookId();
        PricebookEntry pbe = new PricebookEntry(
            Product2Id = prod.Id,
            Pricebook2Id = stdPricebookId,
            UnitPrice = 150,
            IsActive = true
        );
        insert pbe;

        // Event and Event Product
        Event__c evt = new Event__c(Name = 'Spring Event');
        insert evt;

        Event_Product__c ep = new Event_Product__c(
            Name = 'Test EP',
            Event__c = evt.Id,
            Product__c = prod.Id
        );
        insert ep;

        // Required custom setting
        Event_Registration_Settings__c setting = new Event_Registration_Settings__c(Rate_Change_Date__c = Date.today().addDays(-1));
        insert setting;
    }

    @isTest
    static void testCreateOpportunityFromJSON() {
        Account acct = [SELECT Id FROM Account LIMIT 1];
        Contact contact = [SELECT Id FROM Contact LIMIT 1];
        Event__c evt = [SELECT Id FROM Event__c LIMIT 1];

        // Safely get Record Type Id (fallback if not found)
        Id agreementRTId;
        try {
            agreementRTId = [
                SELECT Id FROM RecordType 
                WHERE SObjectType = 'Opportunity' 
                AND DeveloperName = 'Agreement' 
                LIMIT 1
            ].Id;
        } catch (Exception e) {
            System.debug('⚠ Record Type "Agreement" not found. Proceeding without setting RecordTypeId.');
            agreementRTId = null;
        }

        Long regMillis = (Date.today().addDays(1).daysBetween(Date.newInstance(1970, 1, 1))) * 86400000;

        String json = JSON.serialize(new Map<String, Object>{
            'group_id' => acct.Id,
            'contact_id' => contact.Id,
            'first_name' => 'Jane',
            'last_name' => 'Doe',
            'total_price' => 150.00,
            'payment_method' => 'Credit Card',
            'address' => '123 Main St',
            'city' => 'Honolulu',
            'state_province' => 'HI',
            'zip_postal_code' => '96815',
            'country' => 'USA',
            'events' => new List<Object>{
                new Map<String, Object>{
                    'event_id' => evt.Id,
                    'include_pluspass' => true,
                    'event_css' => 'Winds',
                    'event_late_registration' => regMillis,
                    'event_price' => 150.00
                }
            }
        });

        Test.startTest();
        List<CreateOpportunityFromJSON.OpportunityOutput> results = CreateOpportunityFromJSON.createOpportunity(new List<String>{ json });
        Test.stopTest();

        System.assertEquals(1, results.size(), 'Expected one OpportunityOutput');

        Opportunity createdOpp = [
            SELECT Id, Name, StageName, Amount, Payment_Method__c, AVSFQB__Generate_Object__c 
            FROM Opportunity 
            WHERE Id = :results[0].opportunityId
        ];

        System.assertEquals('Posted', createdOpp.StageName);
        System.assertEquals('Credit Card', createdOpp.Payment_Method__c);
        System.assertEquals('SalesReceipt', createdOpp.AVSFQB__Generate_Object__c);

        List<OpportunityLineItem> olis = [SELECT Id, TotalPrice FROM OpportunityLineItem WHERE OpportunityId = :createdOpp.Id];
        System.assertEquals(1, olis.size(), 'Should have created one OLI');
    }
}