@isTest
public class GroupSeasonService_Test {
  @TestSetup
  private static void makeData() {
    WordpressTestHelper.turnOffIntegration();

    Account testAccount = new Account(Name = 'Test Account');
    insert testAccount;

    Season__c testSeason = new Season__c(
      Name = 'Test Season',
      Start_Date__c = Date.today().addMonths(-3),
      End_Date__c = Date.today().addMonths(3)
    );
    insert testSeason;

    Group_Season__c testGroupSeason = new Group_Season__c(
      Group__c = testAccount.Id,
      Division_Class__c = 'Independent World',
      Season__c = testSeason.Id
    );
    insert testGroupSeason;

    Event__c testEvent = new Event__c(Name = 'Test Event', Season__c = testSeason.Id);
    insert testEvent;

    Group_Season_Event__c testGroupSeasonEvent = new Group_Season_Event__c(
      Event__c = testEvent.Id,
      Group_Season__c = testGroupSeason.Id,
      Division_Class__c = 'Independent World',
      Group_Season_Event_Date__c = (Date.today() + 1),
      Postmark_Date__c = Datetime.now()
    );
    insert testGroupSeasonEvent;

    Group_Season_Event__c testGroupSeasonEvent_InPast = new Group_Season_Event__c(
      Event__c = testEvent.Id,
      Group_Season__c = testGroupSeason.Id,
      Division_Class__c = 'Independent World',
      Group_Season_Event_Date__c = (Date.today() - 1),
      Postmark_Date__c = Datetime.now()
    );
    insert testGroupSeasonEvent_InPast;
  }

  @isTest
  private static void testUpdateFutureEvents() {
    Group_Season__c groupSeason = [
      SELECT Id, Group__c, Division_Class__c
      FROM Group_Season__c
      LIMIT 1
    ];

    Test.startTest();

    groupSeason.Division_Class__c = 'Scholastic A';
    update groupSeason;

    List<Group_Season_Event__c> groupSeasonEvents = [
      SELECT Id, Event__c, Group_Season__c, Division_Class__c, Group_Season_Event_Date__c
      FROM Group_Season_Event__c
    ];

    for (Group_Season_Event__c groupSeasonEvent : groupSeasonEvents) {
      if (groupSeasonEvent.Group_Season_Event_Date__c >= Date.today()) {
        // Division Class should be updated here
        System.assertEquals('Scholastic A', groupSeasonEvent.Division_Class__c);
      } else {
        // Division Class should be unchanged here
        System.assertEquals('Independent World', groupSeasonEvent.Division_Class__c);
      }
    }

    Test.stopTest();
  }

  @isTest
  private static void testUpdatePrimaryContactOnAccount() {
    Contact con1 = new Contact(LastName = 'Test 1', npe01__HomeEmail__c = 'test@test.com');
    insert con1;

    Contact con2 = new Contact(LastName = 'Test 2', npe01__HomeEmail__c = 'test2@test.com');
    insert con2;

    Account grp = new Account(Name = 'Group');
    insert grp;

    Season__c s1 = new Season__c(
      Name = 'Season 1',
      Start_Date__c = Date.today().addYears(-2),
      End_Date__c = Date.today().addYears(-1)
    );
    insert s1;

    Season__c s2 = new Season__c(
      Name = 'Season 2',
      Start_Date__c = Date.today().addYears(-1),
      End_Date__c = Date.today()
    );
    insert s2;

    Season__c s3 = new Season__c(
      Name = 'Season 3',
      Start_Date__c = Date.today(),
      End_Date__c = Date.today().addYears(1)
    );
    insert s3;

    Group_Season__c gs1 = new Group_Season__c(
      Name = 'Group Season 1',
      Season__c = s1.Id,
      Group__c = grp.Id,
      Primary_Contact__c = con1.Id
    );
    insert gs1;

    Group_Season__c gs2 = new Group_Season__c(
      Name = 'Group Season 2',
      Season__c = s2.Id,
      Group__c = grp.Id,
      Primary_Contact__c = con2.Id
    );

    Test.startTest();
    //TEST INSERT
    insert gs2;

    Account res1 = [SELECT Id, npe01__One2OneContact__c FROM Account WHERE Id = :grp.Id];
    System.assertEquals(con2.Id, res1.npe01__One2OneContact__c);

    //TEST UPDATE SEASON
    gs1.Season__c = s3.Id;
    update gs1;

    Account res2 = [SELECT Id, npe01__One2OneContact__c FROM Account WHERE Id = :grp.Id];
    System.assertEquals(con1.Id, res2.npe01__One2OneContact__c);

    //TEST DELETE
    delete gs1;

    Account res3 = [SELECT Id, npe01__One2OneContact__c FROM Account WHERE Id = :grp.Id];
    System.assertEquals(con2.Id, res3.npe01__One2OneContact__c);

    //TEST UNDELETE
    undelete gs1;

    Account res4 = [SELECT Id, npe01__One2OneContact__c FROM Account WHERE Id = :grp.Id];
    System.assertEquals(con1.Id, res4.npe01__One2OneContact__c);

    //TEST UPDATE CONTACT
    gs1.Primary_Contact__c = null;
    update gs1;

    Account res5 = [SELECT Id, npe01__One2OneContact__c FROM Account WHERE Id = :grp.Id];
    System.assertEquals(con2.Id, res5.npe01__One2OneContact__c);
    Test.stopTest();
  }

  @isTest
  private static void updateAccountDivisionClassTest() {
    Account grp = new Account(
      Name = 'Group',
      Division_Type__c = 'Color Guard',
      Division_Class__c = 'Independent A'
    );
    insert grp;

    Season__c pastSeason = new Season__c(
      Name = 'Past',
      Start_Date__c = Date.today().addYears(-2),
      End_Date__c = Date.today().addYears(-1)
    );
    Season__c currentSeason = new Season__c(
      Name = 'Current',
      Start_Date__c = Date.today().addMonths(-6),
      End_Date__c = Date.today().addMonths(6)
    );
    Season__c futureSeason = new Season__c(
      Name = 'Future',
      Start_Date__c = Date.today().addYears(1),
      End_Date__c = Date.today().addYears(2)
    );
    insert new List<Season__c>{ pastSeason, currentSeason, futureSeason };

    Group_Season__c pastGrpSsn = new Group_Season__c(
      Name = 'Group Season 1',
      Season__c = pastSeason.Id,
      Group__c = grp.Id,
      Division_Type__c = 'Color Guard',
      Division_Class__c = 'Independent A'
    );
    Group_Season__c currentGrpSsn = new Group_Season__c(
      Name = 'Group Season 2',
      Season__c = currentSeason.Id,
      Group__c = grp.Id,
      Division_Type__c = 'Color Guard',
      Division_Class__c = 'Independent Open'
    );
    Group_Season__c futureGrpSsn = new Group_Season__c(
      Name = 'Group Season 2',
      Season__c = futureSeason.Id,
      Group__c = grp.Id,
      Division_Type__c = 'Color Guard',
      Division_Class__c = 'Independent Open'
    );

    Test.startTest();

    //INSERT OF CURRENT SEASON SHOULD UPDATE ACCOUNT DIVISION CLASS
    insert currentGrpSsn;
    Account res1 = [SELECT Id, Division_Class__c FROM Account WHERE Id = :grp.Id];
    System.assertEquals('Independent Open', res1.Division_Class__c);

    //INSERT OF PAST SEASON SHOULD NOT UPDATE ACCOUNT DIVISION CLASS
    insert pastGrpSsn;
    Account res2 = [SELECT Id, Division_Class__c FROM Account WHERE Id = :grp.Id];
    System.assertEquals('Independent Open', res2.Division_Class__c);

    //UPDATE OF FUTURE SEASON SHOULD UPDATE DIVISION CLASS
    insert futureGrpSsn;
    Account res3 = [SELECT Id, Division_Class__c FROM Account WHERE Id = :grp.Id];
    System.assertEquals('Independent Open', res3.Division_Class__c);

    futureGrpSsn.Division_Class__c = 'Independent World';
    update futureGrpSsn;
    Account res4 = [SELECT Id, Division_Class__c FROM Account WHERE Id = :grp.Id];
    System.assertEquals('Independent World', res4.Division_Class__c);

    //UPDATE OF CURRENT SEASON SHOULD UPDATE DIVISION CLASS
    currentGrpSsn.Division_Class__c = 'Independent A';
    update currentGrpSsn;
    Account res5 = [SELECT Id, Division_Class__c FROM Account WHERE Id = :grp.Id];
    System.assertEquals('Independent A', res5.Division_Class__c);

    //UPDATE OF PAST SEASON SHOULD NOT UPDATE DIVISION CLASS
    pastGrpSsn.Division_Class__c = 'Independent Regional A';
    update pastGrpSsn;
    Account res6 = [SELECT Id, Division_Class__c FROM Account WHERE Id = :grp.Id];
    System.assertEquals('Independent A', res6.Division_Class__c);

    Test.stopTest();
  }

//  @isTest
//  private static void testNameInsert() {
//    WordpressTestHelper.turnOffIntegration();
//
//    Id groupRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
//      .get('Group')
//      .getRecordTypeId();
//
//    Account testAccount = new Account(
//      Name = 'Test Account',
//      RecordTypeId = groupRecordTypeId,
//      Short_Name__c = 'Short Name'
//    );
//    insert testAccount;
//
//    Season__c testSeason = new Season__c(
//      Name = 'Test Season',
//      Start_Date__c = Date.today().addMonths(-3),
//      End_Date__c = Date.today().addMonths(3),
//      Group_Season_Name__c = '2021'
//    );
//    insert testSeason;
//
//    Group_Season__c gs = new Group_Season__c(
//      Name = 'Before insert',
//      Division_Class__c = 'Independent Marching A',
//      Division_Type__c = 'Color Guard',
//      Season__c = testSeason.Id,
//      Group__c = testAccount.Id
//    );
//
//    Test.startTest();
//
//    insert gs;
//
//    Test.stopTest();
//
//    gs = [SELECT Name FROM Group_Season__c WHERE Id = :gs.Id];
//
//    System.assertEquals('Short Name Color Guard Independent Marching A - 2021', gs.Name);
//  }

  @isTest
  private static void testNameUpdate() {
    WordpressTestHelper.turnOffIntegration();

    Id groupRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
      .get('Group')
      .getRecordTypeId();

    Account testAccount = new Account(
      Name = 'Test Account',
      RecordTypeId = groupRecordTypeId,
      Short_Name__c = 'Short Name'
    );
    insert testAccount;

    Season__c testSeason = new Season__c(
      Name = 'Test Season',
      Start_Date__c = Date.today().addMonths(-3),
      End_Date__c = Date.today().addMonths(3),
      Group_Season_Name__c = '2021'
    );
    insert testSeason;

    Group_Season__c gs = new Group_Season__c(
      Name = 'Before insert',
      Division_Class__c = 'Independent Marching A',
      Division_Type__c = 'Color Guard',
      Season__c = testSeason.Id,
      Group__c = testAccount.Id
    );
    insert gs;

    Test.startTest();

    gs.Name = 'CHANGED';
    update gs;

    Test.stopTest();

    gs = [SELECT Name FROM Group_Season__c WHERE Id = :gs.Id];

    System.assertEquals('Short Name Color Guard Independent Marching A - 2021', gs.Name);
  }
}