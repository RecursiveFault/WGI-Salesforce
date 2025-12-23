@isTest
private class CAND_DuplicateJob_UtilTest {
  @isTest
  static void testValidateSObjectType() {
    Test.startTest();
    Boolean isValid = CAND_DuplicateJob_Util.validateSObjectType('Contact');
    System.assertEquals(true, isValid);

    isValid = CAND_DuplicateJob_Util.validateSObjectType('InvalidObjectName');
    System.assertEquals(false, isValid);
    Test.stopTest();
  }

  @isTest
  static void testValidateFieldChainExists() {
    Test.startTest();
    Boolean exists = CAND_DuplicateJob_Util.validateFieldChainExists(
      'Contact',
      'Account.Name'
    );
    System.assertEquals(true, exists);
    Test.stopTest();
  }

  @isTest
  static void testValidateFieldChainType() {
    Test.startTest();
    Boolean isValid = CAND_DuplicateJob_Util.validateFieldChainType(
      'Contact',
      'Name',
      new List<String>{'string'}
    );
    System.assertEquals(true, isValid);

    isValid = CAND_DuplicateJob_Util.validateFieldChainType(
      'Contact',
      'Account.Name',
      new List<String>{'string'}
    );
    System.assertEquals(true, isValid);
    Test.stopTest();
  }
}