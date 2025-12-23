@isTest
private class UserChangeEventServiceTest {

    private static void createTestDate(Id conId) {
        
        // Create a test user
        User testUser = new User(
            FirstName = 'Test',
            LastName = 'User',
            Email = 'original@example.org',
            Username = 'username189@example.org',
            Alias = 'tuser',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            ProfileId = '00e4P000000vN8t',
            LanguageLocaleKey = 'en_US',
            ContactId = conId
        );
        insert testUser;
    }

    @isTest
    static void testUserSync() {
        WordpressTestHelper.turnOffIntegration();
        // Create test data
        Contact con = new Contact(FirstName = 'John', LastName = 'Doe', npe01__HomeEmail__c = 'unchanged@test.com');
        insert con;

        createTestDate(con.Id);

        // Test
        Test.enableChangeDataCapture();
        User testUser = [SELECT Id, Email FROM User WHERE Email = 'original@example.org'];
        // Simulate the user verifying their email address (update the email field)
        testUser.Email = 'newemail@example.org';
        System.runAs(testUser) {
            update testUser;
        }
        
        Test.getEventBus().deliver();
        UserChangeEventService.syncEmail(new List<String> {testUser.Id});

        //Get the records
        Contact updatedCont = [SELECT Id, Email FROM Contact WHERE Email = 'newemail@example.org' LIMIT 1];
        User updatedUser = [SELECT Id, Email FROM User WHERE Email = 'newemail@example.org'];
        
        Assert.areNotEqual(null, updatedCont);
        Assert.areNotEqual(null, updatedUser);
    }

    @isTest
    static void testService() {
        WordpressTestHelper.turnOffIntegration();
        // Create test data
        Contact con = new Contact(FirstName = 'John', LastName = 'Doe', npe01__HomeEmail__c = 'unchanged@test.com');
        insert con;

        createTestDate(con.Id);

        // Test
        User testUser = [SELECT Id, Email FROM User WHERE Email = 'original@example.org'];
        // Simulate the user verifying their email address (update the email field)
        testUser.Email = 'newemail@example.org';
        System.runAs(testUser) {
            update testUser;
        }

        UserChangeEventService.syncEmail(new List<String> {testUser.Id});

        //Get the records
        Contact updatedCont = [SELECT Id, Email FROM Contact WHERE Email = 'newemail@example.org'];
        User updatedUser = [SELECT Id, Email FROM User WHERE Email = 'newemail@example.org'];
        //Verify
        Assert.areNotEqual(null, updatedCont);
        Assert.areNotEqual(null, updatedUser);
    }
}