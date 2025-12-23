@isTest
private class ContactServiceTest {
  private class CountryValidationException extends Exception{}
  
  @TestSetup
  static void makeData() {
    WordpressTestHelper.createCustomSettings();
    WordpressTestHelper.turnOffIntegration();
  }

  @isTest
  static void countryFieldValidationTest(){

    Contact canada = new Contact(
      LastName = 'Test Contact',
      MailingCountry = 'Canada',
      Email = 'test@example.com',
      npe01__HomeEmail__c = 'test@example.com'
    );
    Contact badValue = new Contact(
      LastName = 'Test Contact',
      MailingCountry = 'badValue',
      Email = 'test@example.com',
      npe01__HomeEmail__c = 'test@example.com'
    );
    Contact countryless = new Contact(
      LastName = 'Test Contact',
      Email = 'test@example.com',
      npe01__HomeEmail__c = 'test@example.com'
    );

    Test.startTest();
      // TEST INSERT CONTACT WITH GOOD VALUE
      try {
        insert canada;
      } 
      catch(Exception e) {
        throw new CountryValidationException('An exception should NOT have been thrown by the trigger but was.'); 
      } 
      // TEST INSERT CONTACT WITH BLANK VALUE
      try {
        insert countryless;
      } 
      catch(Exception e) {
        throw new CountryValidationException('An exception should NOT have been thrown by the trigger but was.'); 
      } 

      // TEST INSERT CONTACT WITH BAD VALUE
      try {
        insert badValue;
        throw new CountryValidationException('An exception should have been thrown by the trigger but was not.'); 
      } 
      catch(Exception e) {
        Boolean expectedExceptionThrown =  e.getMessage().contains('This value is not allowed. Please use the full name of the country or check your spelling.') 
          ? true 
          : false;
        System.AssertEquals(expectedExceptionThrown, true);
      } 
      
      // TEST UPDATE CONTACT WITH BAD VALUE
      try {
        canada.MailingCountry = 'badValue';
        update canada;
        throw new CountryValidationException('An exception should have been thrown by the trigger but was not.'); 
      } 
      catch(Exception e) {
        Boolean expectedExceptionThrown =  e.getMessage().contains('This value is not allowed. Please use the full name of the country or check your spelling.') 
          ? true 
          : false;
        System.AssertEquals(expectedExceptionThrown, true);
      } 
    Test.stopTest();
  }
}