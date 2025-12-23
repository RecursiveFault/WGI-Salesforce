@isTest
public class GroupSeasonShowServiceTest {
  private static final Time TEST_TIME = Time.newInstance(0, 0, 0, 0);

  @IsTest
  private static void testRemoveCampaignMembers() {
    WordpressTestHelper.turnOffIntegration();
    Id groupRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
      .get('Group')
      .getRecordTypeId();

    List<Contact> testContacts = new List<Contact>();

    Contact testPrimaryContact = new Contact(
      FirstName = 'Test',
      LastName = 'Primary',
      npe01__HomeEmail__c = 'primary@test.com',
      npe01__Preferred_Email__c = 'Personal'
    );
    testContacts.add(testPrimaryContact);

    Contact testSecondaryContact = new Contact(
      FirstName = 'Test',
      LastName = 'Secondary',
      npe01__HomeEmail__c = 'secondary@test.com',
      npe01__Preferred_Email__c = 'Personal'
    );
    testContacts.add(testSecondaryContact);

    Contact testFinancialContact = new Contact(
      FirstName = 'Test',
      LastName = 'Financial',
      npe01__HomeEmail__c = 'financial@test.com',
      npe01__Preferred_Email__c = 'Personal'
    );
    testContacts.add(testFinancialContact);

    insert testContacts;

    Account testGroup = new Account(
      Name = 'Test Group',
      Short_Name__c = 'Test Group',
      RecordTypeId = groupRecordTypeId,
      Division_Type__c = 'Color Guard',
      Division_Class__c = 'Independent A'
    );
    insert testGroup;

    Season__c testSeason = new Season__c(
      Name = 'Test Season',
      Start_Date__c = Date.today().addMonths(-6),
      End_Date__c = Date.today().addMonths(6)
    );
    insert testSeason;

    Group_Season__c testGroupSeason = new Group_Season__c(
      Group__c = testGroup.Id,
      Season__c = testSeason.Id,
      Primary_Contact__c = testPrimaryContact.Id,
      Secondary_Contact__c = testSecondaryContact.Id,
      Financial_Contact__c = testFinancialContact.Id
    );
    insert testGroupSeason;

    Event__c testEvent = new Event__c(
      Name = 'Test Event',
      Season__c = testSeason.Id,
      Start_Date__c = Date.today()
    );
    insert testEvent;

    Show__c testShow = new Show__c(
      Name = 'Test Show',
      Status__c = 'Active',
      Show_Date__c = Date.today(),
      Event__c = testEvent.Id
    );
    insert testShow;

    Group_Season_Show__c testGroupSeasonShow = new Group_Season_Show__c(
      Group_Season__c = testGroupSeason.Id,
      Show__c = testShow.Id,
      Status__c = 'Registered',
      Participation_Type__c = 'Competing',
      Postmark_Date__c = Datetime.now(),
      Plus_Pass__c = true
    );

    Test.startTest();

    insert testGroupSeasonShow;

    List<Event__c> events = [
      SELECT Campaign__c
      FROM Event__c
      WHERE Id = :testEvent.Id
      LIMIT 1
    ];

    List<Campaign> campaigns = [
      SELECT Name
      FROM Campaign
      WHERE Id = :events[0].Campaign__c
    ];

    List<CampaignMember> campaignMembers = [
      SELECT CampaignId, ContactId, Status, Group_Season_Show__c
      FROM CampaignMember
      WHERE Group_Season_Show__c = :testGroupSeasonShow.Id
    ];

    System.assertEquals(3, campaignMembers.size());

    testGroupSeasonShow.Status__c = 'Transferred';
    update testGroupSeasonShow;

    Test.stopTest();

    campaignMembers = [
      SELECT CampaignId, ContactId, Status, Group_Season_Show__c
      FROM CampaignMember
      WHERE Group_Season_Show__c = :testGroupSeasonShow.Id
    ];

    System.assertEquals(1, campaigns.size());
    System.assertEquals(0, campaignMembers.size());
  }

  @IsTest
  private static void testRemoveCampaignMembersWithAdditionalGroups() {
    WordpressTestHelper.turnOffIntegration();
    Id groupRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
      .get('Group')
      .getRecordTypeId();

    List<Contact> testContacts = new List<Contact>();

    Contact testPrimaryContact = new Contact(
      FirstName = 'Test',
      LastName = 'Primary',
      npe01__HomeEmail__c = 'primary@test.com',
      npe01__Preferred_Email__c = 'Personal'
    );
    testContacts.add(testPrimaryContact);

    Contact testSecondaryContact = new Contact(
      FirstName = 'Test',
      LastName = 'Secondary',
      npe01__HomeEmail__c = 'secondary@test.com',
      npe01__Preferred_Email__c = 'Personal'
    );
    testContacts.add(testSecondaryContact);

    Contact testFinancialContact = new Contact(
      FirstName = 'Test',
      LastName = 'Financial',
      npe01__HomeEmail__c = 'financial@test.com',
      npe01__Preferred_Email__c = 'Personal'
    );
    testContacts.add(testFinancialContact);

    insert testContacts;

    List<Account> testAccounts = new List<Account>();

    Account testGroup1 = new Account(
      Name = 'Test Group 1',
      Short_Name__c = 'Test Group 1',
      RecordTypeId = groupRecordTypeId,
      Division_Type__c = 'Color Guard',
      Division_Class__c = 'Independent A'
    );
    testAccounts.add(testGroup1);

    Account testGroup2 = new Account(
      Name = 'Test Group 2',
      Short_Name__c = 'Test Group 2',
      RecordTypeId = groupRecordTypeId,
      Division_Type__c = 'Color Guard',
      Division_Class__c = 'Independent A'
    );
    testAccounts.add(testGroup2);

    insert testAccounts;

    Season__c testSeason = new Season__c(
      Name = 'Test Season',
      Start_Date__c = Date.today().addMonths(-6),
      End_Date__c = Date.today().addMonths(6)
    );
    insert testSeason;

    List<Group_Season__c> testGroupSeasons = new List<Group_Season__c>();

    Group_Season__c testGroupSeason1 = new Group_Season__c(
      Group__c = testGroup1.Id,
      Season__c = testSeason.Id,
      Primary_Contact__c = testPrimaryContact.Id,
      Secondary_Contact__c = testSecondaryContact.Id,
      Financial_Contact__c = testFinancialContact.Id
    );
    testGroupSeasons.add(testGroupSeason1);

    Group_Season__c testGroupSeason2 = new Group_Season__c(
      Group__c = testGroup2.Id,
      Season__c = testSeason.Id,
      Primary_Contact__c = testPrimaryContact.Id,
      Secondary_Contact__c = testSecondaryContact.Id,
      Financial_Contact__c = testFinancialContact.Id
    );
    testGroupSeasons.add(testGroupSeason2);

    insert testGroupSeasons;

    List<Event__c> testEvents = new List<Event__c>();

    Event__c testEvent1 = new Event__c(
      Name = 'Test Event 1',
      Season__c = testSeason.Id,
      Start_Date__c = Date.today()
    );
    testEvents.add(testEvent1);

    insert testEvents;

    List<Show__c> testShows = new List<Show__c>();

    Show__c testShow1 = new Show__c(
      Name = 'Test Show 1',
      Status__c = 'Active',
      Show_Date__c = Date.today(),
      Event__c = testEvent1.Id
    );
    testShows.add(testShow1);

    insert testShows;

    List<Group_Season_Show__c> testGroupSeasonShows = new List<Group_Season_Show__c>();

    Group_Season_Show__c testGroupSeasonShow1 = new Group_Season_Show__c(
      Group_Season__c = testGroupSeason1.Id,
      Show__c = testShow1.Id,
      Status__c = 'Registered',
      Participation_Type__c = 'Competing',
      Postmark_Date__c = Datetime.now(),
      Plus_Pass__c = true
    );
    testGroupSeasonShows.add(testGroupSeasonShow1);

    Group_Season_Show__c testGroupSeasonShow2 = new Group_Season_Show__c(
      Group_Season__c = testGroupSeason2.Id,
      Show__c = testShow1.Id,
      Status__c = 'Registered',
      Participation_Type__c = 'Competing',
      Postmark_Date__c = Datetime.now(),
      Plus_Pass__c = true
    );
    testGroupSeasonShows.add(testGroupSeasonShow2);

    Test.startTest();

    insert testGroupSeasonShows;

    List<Campaign> campaigns = [SELECT Name FROM Campaign];

    List<CampaignMember> campaignMembers = [
      SELECT CampaignId, ContactId, Status, Group_Season_Show__c
      FROM CampaignMember
      WHERE Group_Season_Show__c = :testGroupSeasonShows
    ];

    System.assertEquals(3, campaignMembers.size());

    testGroupSeasonShow1.Status__c = 'Transferred';
    update testGroupSeasonShow1;

    Test.stopTest();

    campaignMembers = [
      SELECT Contact.Name, CampaignId, ContactId, Status, Group_Season_Show__c
      FROM CampaignMember
      WHERE Group_Season_Show__c IN :testGroupSeasonShows
    ];

    List<Group_Season_Show__c> updatedGss = [
      SELECT Id, Status__c, Group_Season__r.Primary_Contact__c, Name
      FROM Group_Season_Show__c
    ];

    System.debug('UPDATED: ' + updatedGss);

    System.assertEquals(1, campaigns.size());
    System.assertEquals(3, campaignMembers.size());
  }

  @IsTest
  private static void testCreateCampaignMembers() {
    WordpressTestHelper.turnOffIntegration();
    Id groupRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
      .get('Group')
      .getRecordTypeId();

    List<Contact> testContacts = new List<Contact>();

    Contact testPrimaryContact = new Contact(
      FirstName = 'Test',
      LastName = 'Primary',
      npe01__HomeEmail__c = 'primary@test.com',
      npe01__Preferred_Email__c = 'Personal'
    );
    testContacts.add(testPrimaryContact);

    Contact testSecondaryContact = new Contact(
      FirstName = 'Test',
      LastName = 'Secondary',
      npe01__HomeEmail__c = 'secondary@test.com',
      npe01__Preferred_Email__c = 'Personal'
    );
    testContacts.add(testSecondaryContact);

    Contact testFinancialContact = new Contact(
      FirstName = 'Test',
      LastName = 'Financial',
      npe01__HomeEmail__c = 'financial@test.com',
      npe01__Preferred_Email__c = 'Personal'
    );
    testContacts.add(testFinancialContact);

    insert testContacts;

    Account testGroup = new Account(
      Name = 'Test Group',
      Short_Name__c = 'Test Group',
      RecordTypeId = groupRecordTypeId,
      Division_Type__c = 'Color Guard',
      Division_Class__c = 'Independent A'
    );
    insert testGroup;

    Season__c testSeason = new Season__c(
      Name = 'Test Season',
      Start_Date__c = Date.today().addMonths(-6),
      End_Date__c = Date.today().addMonths(6)
    );
    insert testSeason;

    Group_Season__c testGroupSeason = new Group_Season__c(
      Group__c = testGroup.Id,
      Season__c = testSeason.Id,
      Primary_Contact__c = testPrimaryContact.Id,
      Secondary_Contact__c = testSecondaryContact.Id,
      Financial_Contact__c = testFinancialContact.Id
    );
    insert testGroupSeason;

    Event__c testEvent = new Event__c(
      Name = 'Test Event',
      Season__c = testSeason.Id,
      Start_Date__c = Date.today()
    );
    insert testEvent;

    Show__c testShow = new Show__c(
      Name = 'Test Show',
      Status__c = 'Active',
      Show_Date__c = Date.today(),
      Event__c = testEvent.Id
    );
    insert testShow;

    Group_Season_Show__c testGroupSeasonShow = new Group_Season_Show__c(
      Group_Season__c = testGroupSeason.Id,
      Show__c = testShow.Id,
      Status__c = 'Registered',
      Participation_Type__c = 'Competing',
      Postmark_Date__c = Datetime.now(),
      Plus_Pass__c = true
    );

    Test.startTest();

    insert testGroupSeasonShow;

    List<Event__c> events = [
      SELECT Campaign__c
      FROM Event__c
      WHERE Id = :testEvent.Id
      LIMIT 1
    ];

    List<Campaign> campaigns = [
      SELECT Name
      FROM Campaign
      WHERE Id = :events[0].Campaign__c
    ];

    List<CampaignMember> campaignMembers = [
      SELECT CampaignId, ContactId, Status, Group_Season_Show__c
      FROM CampaignMember
      WHERE Group_Season_Show__c = :testGroupSeasonShow.Id
    ];

    System.assertNotEquals(null, campaigns);
    System.assertEquals(1, campaigns.size());

    System.assertEquals(3, campaignMembers.size());
    for (CampaignMember campMem : campaignMembers) {
      System.assertEquals(testGroupSeasonShow.Id, campMem.Group_Season_Show__c);
      System.assertEquals(campaigns[0].Id, campMem.CampaignId);
      System.assertEquals('Responded', campMem.Status);
      System.assertNotEquals(null, campMem.ContactId);
    }

    Test.stopTest();
  }

  @isTest
  private static void testCreateGroupSeasonEvent() {
    WordpressTestHelper.turnOffIntegration();

    Account grp = new Account(Name = 'Group', BillingCountry = 'United States');
    insert grp;

    Season__c s = new Season__c(
      Name = 'Season',
      Start_Date__c = Date.today().addYears(-2),
      End_Date__c = Date.today().addYears(1)
    );
    insert s;

    Group_Season__c gs = new Group_Season__c(
      Name = 'Group Season',
      Season__c = s.Id,
      Group__c = grp.Id
    );
    insert gs;

    Event__c evt = new Event__c(
      Name = 'Event',
      Season__c = s.Id,
      Start_Date__c = Date.today()
    );
    insert evt;

    Show__c show1 = new Show__c(
      Status__c = 'Active',
      Name = 'Prelims',
      Show_Date__c = Date.today(),
      Event__c = evt.Id
    );
    insert show1;

    Show__c show2 = new Show__c(
      Status__c = 'Active',
      Name = 'Finals',
      Show_Date__c = Date.today(),
      Event__c = evt.Id
    );
    insert show2;

    Group_Season_Show__c gss1 = new Group_Season_Show__c(
      Show__c = show1.Id,
      Participation_Type__c = 'Competing',
      Group_Season__c = gs.Id,
      Status__c = 'Registered',
      Plus_Pass__c = true,
      Postmark_Date__c = Datetime.newInstance(
        Date.today().addDays(-3),
        TEST_TIME
      )
    );

    Group_Season_Show__c gss2 = new Group_Season_Show__c(
      Show__c = show1.Id,
      Participation_Type__c = 'Competing',
      Group_Season__c = gs.Id,
      Status__c = 'Registered',
      Plus_Pass__c = true,
      Postmark_Date__c = Datetime.newInstance(
        Date.today().addDays(3),
        TEST_TIME
      )
    );

    List<Group_Season_Event__c> res = [
      SELECT Id
      FROM Group_Season_Event__c
      WHERE Event__c = :evt.Id AND Group_Season__c = :gs.Id
    ];

    System.assertEquals(0, res.size());

    Test.startTest();
    insert gss1;
    List<Group_Season_Event__c> res1 = [
      SELECT Id, Plus_Pass__c, Postmark_Date__c
      FROM Group_Season_Event__c
      WHERE Event__c = :evt.Id AND Group_Season__c = :gs.Id
    ];
    System.assertEquals(1, res1.size());
    System.assertEquals(true, res1[0].Plus_Pass__c);
    System.assertEquals(
      Datetime.newInstance(Date.today().addDays(-3), TEST_TIME),
      res1[0].Postmark_Date__c
    );

    insert gss2;
    List<Group_Season_Event__c> res2 = [
      SELECT Id, Plus_Pass__c, Postmark_Date__c
      FROM Group_Season_Event__c
      WHERE Event__c = :evt.Id AND Group_Season__c = :gs.Id
    ];
    System.assertEquals(1, res2.size());
    System.assertEquals(true, res2[0].Plus_Pass__c);
    System.assertEquals(
      Datetime.newInstance(Date.today().addDays(3), TEST_TIME),
      res2[0].Postmark_Date__c
    );

    Group_Season_Show__c res3 = [
      SELECT Id, Plus_Pass__c, Postmark_Date__c, Group_Season_Event__c
      FROM Group_Season_Show__c
      WHERE Id = :gss1.Id
    ];
    System.assertEquals(res2[0].Id, res3.Group_Season_Event__c);
    System.assertEquals(true, res3.Plus_Pass__c);
    System.assertEquals(
      Datetime.newInstance(Date.today().addDays(3), TEST_TIME),
      res3.Postmark_Date__c
    );

    Group_Season_Show__c res4 = [
      SELECT Id, Plus_Pass__c, Postmark_Date__c, Group_Season_Event__c
      FROM Group_Season_Show__c
      WHERE Id = :gss2.Id
    ];
    System.assertEquals(res2[0].Id, res4.Group_Season_Event__c);
    System.assertEquals(true, res4.Plus_Pass__c);
    System.assertEquals(
      Datetime.newInstance(Date.today().addDays(3), TEST_TIME),
      res4.Postmark_Date__c
    );
    Test.stopTest();
  }

  @isTest
  private static void testKeepGroupSeasonEventFieldsInSync() {
    WordpressTestHelper.turnOffIntegration();

    Account grp = new Account(Name = 'Group', BillingCountry = 'United States');
    insert grp;

    Season__c s = new Season__c(
      Name = 'Season',
      Start_Date__c = Date.today().addYears(-2),
      End_Date__c = Date.today().addYears(1)
    );
    insert s;

    Group_Season__c gs = new Group_Season__c(
      Name = 'Group Season',
      Season__c = s.Id,
      Group__c = grp.Id
    );
    insert gs;

    Event__c evt = new Event__c(
      Name = 'Event',
      Season__c = s.Id,
      Start_Date__c = Date.today()
    );
    insert evt;

    Show__c show1 = new Show__c(
      Status__c = 'Active',
      Name = 'Prelims',
      Show_Date__c = Date.today(),
      Event__c = evt.Id
    );
    insert show1;

    Show__c show2 = new Show__c(
      Status__c = 'Active',
      Name = 'Finals',
      Show_Date__c = Date.today(),
      Event__c = evt.Id
    );
    insert show2;

    Group_Season_Show__c gss1 = new Group_Season_Show__c(
      Show__c = show1.Id,
      Participation_Type__c = 'Competing',
      Group_Season__c = gs.Id,
      Status__c = 'Registered',
      Plus_Pass__c = true,
      Postmark_Date__c = Datetime.newInstance(
        Date.today().addDays(-3),
        TEST_TIME
      )
    );

    Group_Season_Show__c gss2 = new Group_Season_Show__c(
      // Name = 'Finals',
      Show__c = show1.Id,
      Participation_Type__c = 'Competing',
      Group_Season__c = gs.Id,
      Status__c = 'Registered',
      Plus_Pass__c = true,
      Postmark_Date__c = Datetime.newInstance(
        Date.today().addDays(-3),
        TEST_TIME
      )
    );

    List<Group_Season_Event__c> res = [
      SELECT Id
      FROM Group_Season_Event__c
      WHERE Event__c = :evt.Id AND Group_Season__c = :gs.Id
    ];
    System.assertEquals(0, res.size());

    Test.startTest();
    insert gss1;
    List<Group_Season_Event__c> res1 = [
      SELECT Id, Plus_Pass__c, Postmark_Date__c
      FROM Group_Season_Event__c
      WHERE Event__c = :evt.Id AND Group_Season__c = :gs.Id
    ];
    System.assertEquals(1, res1.size());
    System.assertEquals(true, res1[0].Plus_Pass__c);

    insert gss2;
    List<Group_Season_Event__c> res2 = [
      SELECT Id, Plus_Pass__c, Postmark_Date__c
      FROM Group_Season_Event__c
      WHERE Event__c = :evt.Id AND Group_Season__c = :gs.Id
    ];
    System.assertEquals(1, res2.size());
    System.assertEquals(true, res2[0].Plus_Pass__c);

    gss1.Plus_Pass__c = false;
    update gss1;
    List<Group_Season_Event__c> res3 = [
      SELECT Id, Plus_Pass__c, Postmark_Date__c
      FROM Group_Season_Event__c
      WHERE Event__c = :evt.Id AND Group_Season__c = :gs.Id
    ];
    System.assertEquals(false, res3[0].Plus_Pass__c);

    Group_Season_Show__c res4 = [
      SELECT Id, Plus_Pass__c, Postmark_Date__c, Group_Season_Event__c
      FROM Group_Season_Show__c
      WHERE Id = :gss1.Id
    ];
    System.assertEquals(false, res4.Plus_Pass__c);

    Group_Season_Show__c res5 = [
      SELECT Id, Plus_Pass__c, Postmark_Date__c, Group_Season_Event__c
      FROM Group_Season_Show__c
      WHERE Id = :gss2.Id
    ];
    System.assertEquals(false, res5.Plus_Pass__c);
    Test.stopTest();
  }

  @IsTest
  private static void testCreatePerformances() {
    WordpressTestHelper.turnOffIntegration();

    Id groupRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName()
      .get('Group')
      .getRecordTypeId();

    Season__c testSeason = new Season__c(
      Name = 'Season',
      Start_Date__c = Date.today().addMonths(-6),
      End_Date__c = Date.today().addMonths(6)
    );
    insert testSeason;

    Account testGroup = new Account(
      Name = 'Test Group',
      Short_Name__c = 'Test Group',
      Division_Type__c = 'Color Guard',
      Division_Class__c = 'Independent A',
      BillingCountry = 'United States',
      RecordTypeId = groupRecordTypeId
    );
    insert testGroup;

    Group_Season__c testGroupSeason = new Group_Season__c(
      Season__c = testSeason.Id,
      Name = 'Test Group Season',
      Group__c = testGroup.Id
    );
    insert testGroupSeason;

    Event__c testEvent = new Event__c(
      Name = 'Test Event',
      Status__c = 'Active',
      Season__c = testSeason.Id
    );
    insert testEvent;

    Show__c testShow = new Show__c(
      Name = 'Test Show',
      Event__c = testEvent.Id,
      Show_Date__c = Date.today().addDays(1)
    );
    insert testShow;

    Group_Season_Show__c testGroupSeasonShow = new Group_Season_Show__c(
      Show__c = testShow.Id,
      Group_Season__c = testGroupSeason.Id,
      Postmark_Date__c = Datetime.now()
    );
    insert testGroupSeasonShow;

    Test.startTest();

    List<Group_Season_Show__c> groupSeasonShows = [
      SELECT Id, Show__c, Group_Season__c, Postmark_Date__c, Performance__c
      FROM Group_Season_Show__c
    ];

    List<Performance__c> performances = [
      SELECT Id, Group_Season__c, Status__c
      FROM Performance__c
    ];

    System.assertEquals(1, performances.size());
    System.assertEquals(1, groupSeasonShows.size());
    System.assertEquals(testGroupSeason.Id, performances[0].Group_Season__c);
    System.assertEquals(groupSeasonShows[0].Performance__c, performances[0].Id);

    Test.stopTest();
  }

  @IsTest
  private static void testCreateDuplicatePerformance() {
    WordpressTestHelper.turnOffIntegration();

    Id groupRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName()
      .get('Group')
      .getRecordTypeId();

    Season__c testSeason = new Season__c(
      Name = 'Season',
      Start_Date__c = Date.today().addMonths(-6),
      End_Date__c = Date.today().addMonths(6)
    );
    insert testSeason;

    Account testGroup = new Account(
      Name = 'Test Group',
      Short_Name__c = 'Test Group',
      Division_Type__c = 'Color Guard',
      Division_Class__c = 'Independent A',
      RecordTypeId = groupRecordTypeId
    );
    insert testGroup;

    Group_Season__c testGroupSeason = new Group_Season__c(
      Season__c = testSeason.Id,
      Name = 'Test Group Season',
      Group__c = testGroup.Id
    );
    insert testGroupSeason;

    Event__c testEvent = new Event__c(
      Name = 'Test Event',
      Status__c = 'Active',
      Season__c = testSeason.Id
    );
    insert testEvent;

    List<Show__c> showsToInsert = new List<Show__c>();

    Show__c testShow1 = new Show__c(
      Name = 'Test Show 1',
      Event__c = testEvent.Id,
      Show_Date__c = Date.today().addDays(1)
    );
    showsToInsert.add(testShow1);

    Show__c testShow2 = new Show__c(
      Name = 'Test Show 2',
      Event__c = testEvent.Id,
      Show_Date__c = Date.today().addDays(7)
    );
    showsToInsert.add(testShow2);

    insert showsToInsert;

    Group_Season_Show__c testGroupSeasonShow1 = new Group_Season_Show__c(
      Show__c = testShow1.Id,
      Group_Season__c = testGroupSeason.Id,
      Postmark_Date__c = Datetime.now()
    );
    insert testGroupSeasonShow1;

    List<Performance__c> performances = [
      SELECT Id, Group_Season__c, Status__c
      FROM Performance__c
    ];

    System.assertEquals(1, performances.size());

    Title__c testTitle = new Title__c(
      Artist__c = 'Test Artist',
      CD_Title__c = 'Test CD Title',
      Composer__c = 'Test Composer',
      Copyright_Owner__c = 'Test Copyright Owner',
      Length_Used__c = 'Test Length Used',
      Licensing_Organization__c = 'Unknown',
      Original_Composition__c = true,
      Permission_to_Arrange__c = true,
      Public_Domain__c = true,
      Publisher_Arranger__c = 'Test Publisher Arranger',
      Wordpress_Id__c = 'Test Wordpress Id',
      Name = 'Test Title',
      Performance__c = performances[0].Id
    );
    insert testTitle;

    Group_Season_Show__c testGroupSeasonShow2 = new Group_Season_Show__c(
      Show__c = testShow2.Id,
      Group_Season__c = testGroupSeason.Id,
      Postmark_Date__c = Datetime.now()
    );
    insert testGroupSeasonShow2;

    Test.startTest();

    List<Group_Season_Show__c> groupSeasonShows = [
      SELECT Id, Show__c, Group_Season__c, Postmark_Date__c, Performance__c
      FROM Group_Season_Show__c
    ];

    performances = [SELECT Id, Group_Season__c, Status__c FROM Performance__c];

    List<Title__c> titles = [
      SELECT
        Id,
        Artist__c,
        CD_Title__c,
        Composer__c,
        Copyright_Owner__c,
        Length_Used__c,
        Licensing_Organization__c,
        Original_Composition__c,
        Performance__c,
        Permission_to_Arrange__c,
        Public_Domain__c,
        Publisher_Arranger__c,
        Wordpress_Id__c,
        Name
      FROM Title__c
    ];

    System.assertEquals(2, groupSeasonShows.size());
    System.assertEquals(2, performances.size());
    System.assertEquals(2, titles.size());
    System.assertEquals(titles[0].Artist__c, titles[1].Artist__c);
    System.assertEquals(titles[0].CD_Title__c, titles[1].CD_Title__c);
    System.assertEquals(titles[0].Composer__c, titles[1].Composer__c);
    System.assertEquals(
      titles[0].Copyright_Owner__c,
      titles[1].Copyright_Owner__c
    );
    System.assertEquals(titles[0].Length_Used__c, titles[1].Length_Used__c);
    System.assertEquals(
      titles[0].Licensing_Organization__c,
      titles[1].Licensing_Organization__c
    );
    System.assertEquals(
      titles[0].Original_Composition__c,
      titles[1].Original_Composition__c
    );
    System.assertEquals(
      titles[0].Permission_to_Arrange__c,
      titles[1].Permission_to_Arrange__c
    );
    System.assertEquals(titles[0].Public_Domain__c, titles[1].Public_Domain__c);
    System.assertEquals(
      titles[0].Publisher_Arranger__c,
      titles[1].Publisher_Arranger__c
    );
    System.assertEquals(titles[0].Wordpress_Id__c, titles[1].Wordpress_Id__c);
    System.assertEquals(titles[0].Name, titles[1].Name);
    System.assertNotEquals(titles[0].Performance__c, titles[1].Performance__c);

    Test.stopTest();
  }

  @IsTest
  private static void testKeepCampaignMember() {
    WordpressTestHelper.turnOffIntegration();

    Test.startTest();
    Id groupRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
      .get('Group')
      .getRecordTypeId();

    List<Contact> testContacts = new List<Contact>();

    Contact testPrimaryContact = new Contact(
      FirstName = 'Test',
      LastName = 'Primary',
      npe01__HomeEmail__c = 'primary@test.com',
      npe01__Preferred_Email__c = 'Personal'
    );
    testContacts.add(testPrimaryContact);

    Contact testSecondaryContact = new Contact(
      FirstName = 'Test',
      LastName = 'Secondary',
      npe01__HomeEmail__c = 'secondary@test.com',
      npe01__Preferred_Email__c = 'Personal'
    );
    testContacts.add(testSecondaryContact);

    Contact testFinancialContact = new Contact(
      FirstName = 'Test',
      LastName = 'Financial',
      npe01__HomeEmail__c = 'financial@test.com',
      npe01__Preferred_Email__c = 'Personal'
    );
    testContacts.add(testFinancialContact);

    insert testContacts;

    Account testGroup = new Account(
      Name = 'Test Group',
      Short_Name__c = 'Test Group',
      RecordTypeId = groupRecordTypeId,
      Division_Type__c = 'Color Guard',
      Division_Class__c = 'Independent A'
    );
    insert testGroup;

    Season__c testSeason = new Season__c(
      Name = 'Test Season',
      Start_Date__c = Date.today().addMonths(-6),
      End_Date__c = Date.today().addMonths(6)
    );
    insert testSeason;

    Group_Season__c testGroupSeason = new Group_Season__c(
      Group__c = testGroup.Id,
      Season__c = testSeason.Id,
      Primary_Contact__c = testPrimaryContact.Id,
      Secondary_Contact__c = testSecondaryContact.Id,
      Financial_Contact__c = testFinancialContact.Id
    );
    insert testGroupSeason;

    Event__c testEvent = new Event__c(
      Name = 'Test Event',
      Season__c = testSeason.Id,
      Start_Date__c = Date.today()
    );
    insert testEvent;

    Show__c testShow = new Show__c(
      Name = 'Test Show',
      Status__c = 'Active',
      Show_Date__c = Date.today(),
      Event__c = testEvent.Id
    );
    insert testShow;

    Group_Season_Show__c testGroupSeasonShow = new Group_Season_Show__c(
      Group_Season__c = testGroupSeason.Id,
      Show__c = testShow.Id,
      Status__c = 'Registered',
      Participation_Type__c = 'Competing',
      Postmark_Date__c = Datetime.now(),
      Plus_Pass__c = true
    );
    insert testGroupSeasonShow;

    Test.stopTest();

    Map<Id, Group_Season_Event__c> testGseMap = new Map<Id, Group_Season_Event__c>(
      [SELECT Id, Event__c FROM Group_Season_Event__c]
    );

    Group_Season__c updatedGroupSeason = [
      SELECT
        Id,
        (SELECT Id, Group_Season_Event__c, Status__c FROM Group_Season_Shows__r)
      FROM Group_Season__c
      WHERE Id = :testGroupSeason.Id
      LIMIT 1
    ];

    System.assertEquals(
      true,
      GroupSeasonShowService.keepCampaignMember(
        updatedGroupSeason,
        testGseMap,
        testEvent.Id
      )
    );

    testGseMap = new Map<Id, Group_Season_Event__c>();

    System.assertEquals(
      false,
      GroupSeasonShowService.keepCampaignMember(
        updatedGroupSeason,
        testGseMap,
        testEvent.Id
      )
    );
  }
}