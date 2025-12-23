@isTest
private class ProximitySearchControllerTest {
  @testSetup
  private static void setupData() {
    WordpressTestHelper.turnOffIntegration();

    Campaign camp = new Campaign();
    camp.Name = 'Test Campaign';
    insert camp;

    Account org = new Account();
    org.Name = 'Test Org';
    org.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
      .get('Organization')
      .getRecordTypeId();
    org.BillingStreet = '501 N 3rd St';
    org.BillingCity = 'Harrisburg';
    org.BillingState = 'Pennsylvania';
    org.BillingPostalCode = '17120';
    org.BillingCountry = 'United States';
    org.BillingLatitude = 40.265060;
    org.BillingLongitude = -76.885710;
    insert org;

    Account grp = new Account();
    grp.Name = 'Test Group';
    grp.Short_Name__c = 'Test Group';
    grp.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
      .get('Group')
      .getRecordTypeId();
    grp.BillingStreet = '9 E Main St.';
    grp.BillingCity = 'Annville';
    grp.BillingState = 'Pennsylvania';
    grp.BillingPostalCode = '17003';
    grp.BillingCountry = 'United States';
    grp.BillingLatitude = 40.329710;
    grp.BillingLongitude = -76.515310;
    insert grp;

    Season__c s = new Season__c();
    s.Name = 'Current Season';
    s.Start_Date__c = Date.today();
    s.End_Date__c = Date.today().addYears(1);
    insert s;

    Contact primaryContact = new Contact();
    primaryContact.FirstName = 'Bill';
    primaryContact.LastName = 'Jones';
    primaryContact.npe01__HomeEmail__c = 'bjones@test.test';
    primaryContact.npe01__Preferred_Email__c = 'Personal';
    insert primaryContact;

    Contact secondaryContact = new Contact();
    secondaryContact.FirstName = 'Barry';
    secondaryContact.LastName = 'Maguire';
    secondaryContact.npe01__HomeEmail__c = 'bmaguire@test.test';
    secondaryContact.npe01__Preferred_Email__c = 'Personal';
    insert secondaryContact;

    Group_Season__c gs = new Group_Season__c();
    gs.Name = grp.Name + ' Current Season';
    gs.Group__c = grp.Id;
    gs.Season__c = s.Id;
    gs.Primary_Contact__c = primaryContact.Id;
    gs.Secondary_Contact__c = secondaryContact.Id;
    insert gs;
  }

  @isTest
  static void testSearchSeasons() {
    WordpressTestHelper.turnOffIntegration();

    Season__c season = [SELECT Id FROM Season__c WHERE Name = 'Current Season'];
    Test.setFixedSearchResults(new List<Id>{ season.Id });
    Test.startTest();

    List<LookupSearchResult> results = ProximitySearchController.searchSeasons(
      'Test',
      new List<String>()
    );
    System.assert(!results.isEmpty());
    System.assertEquals(season.Id, results[0].getId());
  }

  @isTest
  static void testLoadCampaignMemberStatuses() {
    WordpressTestHelper.turnOffIntegration();

    Campaign camp = [SELECT Id FROM Campaign WHERE Name = 'Test Campaign'];
    Test.startTest();

    List<SelectOpt> opts = ProximitySearchController.loadCampaignMemberStatuses(camp.Id);
  }

  @isTest
  static void testSearchCampaigns() {
    WordpressTestHelper.turnOffIntegration();

    Campaign camp = [SELECT Id FROM Campaign WHERE Name = 'Test Campaign'];
    Test.setFixedSearchResults(new List<Id>{ camp.Id });
    Test.startTest();

    List<LookupSearchResult> results = ProximitySearchController.searchCampaigns(
      'Test',
      new List<String>()
    );
    System.assert(!results.isEmpty());
    System.assertEquals(camp.Id, results[0].getId());
  }

  @isTest
  static void testSearchForClosestGroups() {
    WordpressTestHelper.turnOffIntegration();

    Account org = [SELECT Id FROM Account WHERE Name = 'Test Org'];
    Test.startTest();

    Integer count = ProximitySearchController.searchForClosestGroups(org.Id, 50, null, false);
    System.assertEquals(1, count);
  }

  @isTest
  static void testAddCampaignMembers() {
    WordpressTestHelper.turnOffIntegration();

    Account org = [SELECT Id FROM Account WHERE Name = 'Test Org'];
    Test.startTest();

    Id campaignId = ProximitySearchController.addCampaignMembers(
      org.Id,
      50,
      null,
      false,
      'Test Campaign',
      null,
      null
    );
    System.assertNotEquals(null, campaignId);

    Map<Id, CampaignMember> contactIdToCampaignMemberMap = new Map<Id, CampaignMember>();
    for (CampaignMember cm : [
      SELECT Id, ContactId
      FROM CampaignMember
      WHERE CampaignId = :campaignId
    ]) {
      contactIdToCampaignMemberMap.put(cm.ContactId, cm);
    }

    Contact barry = [SELECT Id FROM Contact WHERE LastName = 'Maguire'];
    Contact bill = [SELECT Id FROM Contact WHERE LastName = 'Jones'];
    System.assert(contactIdToCampaignMemberMap.containsKey(barry.Id));
    System.assert(contactIdToCampaignMemberMap.containsKey(bill.Id));
  }
}