@isTest
public class WordpressImportRunnerTest {

    private class SuccessMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setBody('{"data":[{"status":"Success","sf_id":null,"id":"wp123"}]}');
            return res;
        }
    }

    private class FailMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setBody('{"data":[{"status":"Failed","error":"Something went wrong","sf_id":null,"id":null}]}');
            return res;
        }
    }

    static Wordpress_Import__c createImport() {
        Wordpress_Import__c imp = new Wordpress_Import__c(
            Endpoint__c = '/wp-json/wgi/v1/test',
            Data__c = '{}',
            Status__c = 'Pending',
            External_Id_Field_Name__c = 'Wordpress_Id__c'
        );
        insert imp;
        return imp;
    }

    static void setupApiSettings() {
        Wordpress_Integration_Settings__c orgSettings = new Wordpress_Integration_Settings__c(
            SetupOwnerId = UserInfo.getOrganizationId(),
            Mode__c = 'Production'
        );
        insert orgSettings;

        Wordpress_API_Settings__c apiSettings = new Wordpress_API_Settings__c(
            Name = 'Production',
            Base_URL__c = 'https://example.com',
            Event_Base_URL__c = 'https://example.com',
            Username__c = 'user',
            Password__c = 'pass'
        );
        insert apiSettings;
    }

    @isTest
    static void testNops() {
        System.assertEquals(3, WordpressImportRunner.nop1());
        System.assertEquals('WORDPRESSIMPORTRUNNER', WordpressImportRunner.nop2());
    }

    @isTest
    static void testExecuteNoSettings() {
        // No API settings configured — runner should exit silently without touching the record
        Wordpress_Import__c imp = createImport();

        Test.startTest();
        System.enqueueJob(new WordpressImportRunner(new Set<Id>{ imp.Id }));
        Test.stopTest();

        Wordpress_Import__c result = [SELECT Status__c FROM Wordpress_Import__c WHERE Id = :imp.Id];
        System.assertEquals('Pending', result.Status__c, 'Should be unchanged when no settings configured');
    }

    @isTest
    static void testExecuteSuccess() {
        setupApiSettings();
        Wordpress_Import__c imp = createImport();

        Test.setMock(HttpCalloutMock.class, new SuccessMock());
        Test.startTest();
        System.enqueueJob(new WordpressImportRunner(new Set<Id>{ imp.Id }));
        Test.stopTest();

        Wordpress_Import__c result = [SELECT Status__c, Error__c FROM Wordpress_Import__c WHERE Id = :imp.Id];
        System.assertEquals('Completed', result.Status__c);
        System.assertEquals(null, result.Error__c);
    }

    @isTest
    static void testExecuteFailedResponse() {
        setupApiSettings();
        Wordpress_Import__c imp = createImport();

        Test.setMock(HttpCalloutMock.class, new FailMock());
        Test.startTest();
        System.enqueueJob(new WordpressImportRunner(new Set<Id>{ imp.Id }));
        Test.stopTest();

        Wordpress_Import__c result = [SELECT Status__c, Error__c FROM Wordpress_Import__c WHERE Id = :imp.Id];
        System.assertEquals('Failed', result.Status__c);
        System.assertNotEquals(null, result.Error__c);
    }
}
