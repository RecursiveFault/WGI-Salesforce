@isTest
private class CreateOpportunityFromJSON_SeeAllDataTest {

    @isTest(SeeAllData=true)
    static void testCreateOpportunityExpandedCoverage() {
        // Pull existing records
        Account acct = [SELECT Id FROM Account LIMIT 1];
        Contact contact = [SELECT Id FROM Contact WHERE npe01__HomeEmail__c != null LIMIT 1];

        // Create dummy Products with fixed unique names
        Product2 plusLate = new Product2(Name = 'Test Winds Plus! Late ABC123', IsActive = true, Family = 'Winds');
        Product2 plusNoLate = new Product2(Name = 'Test Winds Plus! XYZ789', IsActive = true, Family = 'Winds');
        Product2 noPlusLate = new Product2(Name = 'Test Winds Late LMN456', IsActive = true, Family = 'Winds');
        Product2 noPlusNoLate = new Product2(Name = 'Test Winds Basic UVW321', IsActive = true, Family = 'Winds');
        insert new List<Product2>{ plusLate, plusNoLate, noPlusLate, noPlusNoLate };

        // Create PricebookEntries
        Id stdPricebookId = Test.getStandardPricebookId();
        List<PricebookEntry> pricebookEntries = new List<PricebookEntry>{
            new PricebookEntry(Product2Id = plusLate.Id, Pricebook2Id = stdPricebookId, UnitPrice = 100, IsActive = true),
            new PricebookEntry(Product2Id = plusNoLate.Id, Pricebook2Id = stdPricebookId, UnitPrice = 90, IsActive = true),
            new PricebookEntry(Product2Id = noPlusLate.Id, Pricebook2Id = stdPricebookId, UnitPrice = 80, IsActive = true),
            new PricebookEntry(Product2Id = noPlusNoLate.Id, Pricebook2Id = stdPricebookId, UnitPrice = 70, IsActive = true)
        };
        insert pricebookEntries;

        // Create Event__c
        Event__c evt = new Event__c(Name = 'Test Event for Coverage');
        insert evt;

        // Create Event_Product__c linking Event to Products
        List<Event_Product__c> eventProducts = new List<Event_Product__c>{
            new Event_Product__c(Event__c = evt.Id, Product__c = plusLate.Id),
            new Event_Product__c(Event__c = evt.Id, Product__c = plusNoLate.Id),
            new Event_Product__c(Event__c = evt.Id, Product__c = noPlusLate.Id),
            new Event_Product__c(Event__c = evt.Id, Product__c = noPlusNoLate.Id)
        };
        insert eventProducts;

        // Force late registration for the test
        Event_Registration_Settings__c setting = Event_Registration_Settings__c.getOrgDefaults();
        if (setting == null) {
            setting = new Event_Registration_Settings__c();
        }
        setting.Rate_Change_Date__c = Date.today().addDays(-1);
        upsert setting;

        // Set a registration date in the future (so it counts as late)
        Long regMillis = (Date.today().addDays(1).daysBetween(Date.newInstance(1970, 1, 1))) * 86400000;

        // Build various JSON inputs to cover matching paths
        String json1 = JSON.serialize(new Map<String, Object>{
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
            'one_time_fee' => 50.00,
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

        String json2 = JSON.serialize(new Map<String, Object>{
            'group_id' => acct.Id,
            'contact_id' => contact.Id,
            'first_name' => 'John',
            'last_name' => 'Smith',
            'total_price' => 200.00,
            'payment_method' => 'Purchase Order',
            'address' => '456 Another St',
            'city' => 'Kailua',
            'state_province' => 'HI',
            'zip_postal_code' => '96734',
            'country' => 'USA',
            'events' => new List<Object>{
                new Map<String, Object>{
                    'event_id' => evt.Id,
                    'include_pluspass' => false,
                    'event_css' => 'Percussion',
                    'event_late_registration' => regMillis,
                    'event_price' => 200.00
                }
            }
        });

        String json3 = JSON.serialize(new Map<String, Object>{
            'group_id' => acct.Id,
            'contact_id' => contact.Id,
            'first_name' => 'Empty',
            'last_name' => 'NoEvents',
            'total_price' => 100.00,
            'payment_method' => 'Credit Card',
            'address' => '789 Missing Event St',
            'city' => 'Hilo',
            'state_province' => 'HI',
            'zip_postal_code' => '96720',
            'country' => 'USA'
        });

        String json4 = JSON.serialize(new Map<String, Object>{
            'group_id' => acct.Id,
            'contact_id' => contact.Id,
            'first_name' => 'Mystery',
            'last_name' => 'CSSGroup',
            'total_price' => 300.00,
            'payment_method' => 'Credit Card',
            'address' => 'Mystery St',
            'city' => 'Unknownville',
            'state_province' => 'HI',
            'zip_postal_code' => '96799',
            'country' => 'USA',
            'events' => new List<Object>{
                new Map<String, Object>{
                    'event_id' => evt.Id,
                    'include_pluspass' => true,
                    'event_css' => 'UnknownCSS',
                    'event_late_registration' => regMillis,
                    'event_price' => 300.00
                }
            }
        });

        String json5 = JSON.serialize(new Map<String, Object>{
            'group_id' => acct.Id,
            'contact_id' => contact.Id,
            'first_name' => 'Fallback',
            'last_name' => 'NoPaymentMethod',
            'total_price' => 120.00,
            'address' => 'Fallback Lane',
            'city' => 'DefaultTown',
            'state_province' => 'HI',
            'zip_postal_code' => '96800',
            'country' => 'USA',
            'events' => new List<Object>{
                new Map<String, Object>{
                    'event_id' => evt.Id,
                    'include_pluspass' => false,
                    'event_css' => 'Color Guard',
                    'event_late_registration' => regMillis,
                    'event_price' => 120.00
                }
            }
        });

        // Intentionally bad JSON input to trigger catch (Exception e)
        String badJson = 'this is not valid JSON at all!';

        List<String> jsonInputs = new List<String>{ json1, json2, json3, json4, json5, badJson };

        Test.startTest();
        List<CreateOpportunityFromJSON.OpportunityOutput> results = CreateOpportunityFromJSON.createOpportunity(jsonInputs);
        Test.stopTest();

        // We expect 5 good Opportunities (the bad JSON will be skipped)
        System.assertEquals(5, results.size(), 'Expected five OpportunityOutputs');

        for (CreateOpportunityFromJSON.OpportunityOutput output : results) {
            System.assertNotEquals(null, output.opportunityId, 'Opportunity ID should not be null');
        }
    }
}