@isTest
private class AccountServiceTest {
  private class CountryValidationException extends Exception{}
  
  @TestSetup
  static void makeData() {
    WordpressTestHelper.createCustomSettings();
    WordpressTestHelper.turnOffIntegration();
  }

  @isTest
  static void countryFieldValidationTest(){

    Account canada = new Account(
      Name = 'Test Account',
      BillingCountry = 'Canada'
    );
    Account badValue = new Account(
      Name = 'Test Account',
      BillingCountry = 'badValue'
    );
    Account countryless = new Account(
      Name = 'Test Account'
    );

    Test.startTest();
      // TEST INSERT ACCOUNT WITH GOOD VALUE
      try {
        insert canada;
      } 
      catch(Exception e) {
        throw new CountryValidationException('An exception should NOT have been thrown by the trigger but was.'); 
      } 
      // TEST INSERT ACCOUNT WITH GOOD VALUE
      try {
        insert countryless;
      } 
      catch(Exception e) {
        throw new CountryValidationException('An exception should NOT have been thrown by the trigger but was.'); 
      } 

      // TEST INSERT ACCOUNT WITH BAD VALUE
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
      
      // TEST UPDATE ACCOUNT WITH BAD VALUE
      try {
        canada.BillingCountry = 'badValue';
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