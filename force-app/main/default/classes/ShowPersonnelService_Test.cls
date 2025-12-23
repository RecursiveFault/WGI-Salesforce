@isTest
public class ShowPersonnelService_Test {
  @TestSetup
  static void makeData() {
    // Turn off the integration triggers
    WordpressTestHelper.turnOffIntegration();
    List<Contact> testContacts = new List<Contact>();

    Account testAccount = new Account(Name = 'Test Acccount');
    insert testAccount;

    Contact replacement1 = new Contact(
      FirstName = 'Test',
      LastName = 'Replacement1',
      WGI_Judge_Status__c = 'Working',
      npe01__HomeEmail__c = 'test1@test.com'
    );
    testContacts.add(replacement1);

    Contact replacement2 = new Contact(
      FirstName = 'Test',
      LastName = 'Replacement2',
      WGI_Judge_Status__c = 'Working',
      npe01__HomeEmail__c = 'test2@test.com'
    );
    testContacts.add(replacement2);

    Contact regularJudge = new Contact(
      FirstName = 'Regular',
      LastName = 'Judge',
      AccountId = testAccount.Id,
      WGI_Judge_Status__c = 'Working',
      npe01__HomeEmail__c = 'test3@test.com'
    );
    testContacts.add(regularJudge);

    Contact anotherRegularJudge = new Contact(
      FirstName = 'Another',
      LastName = 'RegularJudge',
      AccountId = testAccount.Id,
      WGI_Judge_Status__c = 'Working',
      npe01__HomeEmail__c = 'test4@test.com'
    );
    testContacts.add(anotherRegularJudge);

    Contact tpJudge = new Contact(
      FirstName = 'TP',
      LastName = 'Judge',
      AccountId = testAccount.Id,
      WGI_Judge_Status__c = 'Working',
      npe01__HomeEmail__c = 'test5@test.com'
    );
    testContacts.add(tpJudge);

    Contact anotherTpJudge = new Contact(
      FirstName = 'Another',
      LastName = 'TPJudge',
      AccountId = testAccount.Id,
      WGI_Judge_Status__c = 'Working',
      npe01__HomeEmail__c = 'test6@test.com'
    );
    testContacts.add(anotherTpJudge);

    Contact randomTestContact = new Contact(
      LastName = 'Test',
      WGI_Judge_Status__c = 'Working',
      npe01__HomeEmail__c = 'test7@test.com'
    );
    testContacts.add(randomTestContact);

    insert testContacts;

    Season__c testSeason = new Season__c(
      Name = 'Holiday Season',
      Start_Date__c = Date.today(),
      End_Date__c = Date.today().addYears(1)
    );
    insert testSeason;

    Event__c testEvent = new Event__c(Name = 'Testing Event', Season__c = testSeason.Id);
    insert testEvent;

    Show__c testShow = new Show__c(
      Name = 'Test Show',
      Show_Date__c = date.today(),
      Event__c = testEvent.Id
    );
    insert testShow;

    Show_Personnel__c testRegularJudge = new Show_Personnel__c(
      Contact__c = regularJudge.Id,
      Show__c = testShow.Id,
      Type__c = 'Judge Personnel'
    );
    insert testRegularJudge;

    Show_Personnel__c testTPJudge = new Show_Personnel__c(
      Contact__c = tpJudge.Id,
      Show__c = testShow.Id,
      Type__c = 'TP Judge'
    );
    insert testTPJudge;

    Show_Personnel__c testAnotherRegularJudge = new Show_Personnel__c(
      Contact__c = anotherRegularJudge.Id,
      Show__c = testShow.Id,
      Type__c = 'Judge Personnel'
    );
    insert testAnotherRegularJudge;

    Show_Personnel__c testAnotherTPJudge = new Show_Personnel__c(
      Contact__c = anotherTpJudge.Id,
      Show__c = testShow.Id,
      Type__c = 'TP Judge'
    );
    insert testAnotherTPJudge;
  }

  @isTest
  public static void testPopulateShowJudges() {
    List<Show_Personnel__c> testPersonnel = [
      SELECT Id, Contact__c, Contact__r.Name, Show__c, Type__c
      FROM Show_Personnel__c
    ];

    String expectedRegularJudgeField = 'Regular Judge; Another RegularJudge';
    String expectedTpJudgeField = 'TP Judge; Another TPJudge';

    Show__c testShow = [
      SELECT Name, Show_Date__c, Event__c, Judge_s__c, TP_Judge_s__c
      FROM Show__c
    ];

    Test.startTest();

    for (Show_Personnel__c showPersonnel : testPersonnel) {
      switch on showPersonnel.Contact__r.Name {
        when 'Regular' {
          System.assertEquals(expectedRegularJudgeField, testShow.Judge_s__c);
        }
        when 'TP' {
          System.assertEquals(expectedTpJudgeField, testShow.TP_Judge_s__c);
        }
        when else {
          continue;
        }
      }
    }

    Test.stopTest();
  }

  @isTest
  public static void testUpdateShowPersonnel() {
    List<Show_Personnel__c> testPersonnel = [
      SELECT Id, Contact__c, Contact__r.Name, Show__c, Type__c
      FROM Show_Personnel__c
    ];

    Show__c testShow = [
      SELECT Id, Name, Show_Date__c, Event__c, Judge_s__c, TP_Judge_s__c
      FROM Show__c
      LIMIT 1
    ];

    Test.startTest();

    System.assertEquals(true, testShow.TP_Judge_s__c.contains('TP Judge'));
    System.assertEquals(true, testShow.TP_Judge_s__c.contains('Another TPJudge'));
    System.assertEquals(true, testShow.Judge_s__c.contains('Regular Judge'));
    System.assertEquals(true, testShow.Judge_s__c.contains('Another RegularJudge'));

    for (Show_Personnel__c showPersonnel : testPersonnel) {
      if (showPersonnel.Type__c == 'TP Judge') {
        showPersonnel.Type__c = 'Judge Personnel';
        update showPersonnel;
      }
    }

    testShow = [
      SELECT Id, Name, Show_Date__c, Event__c, Judge_s__c, TP_Judge_s__c
      FROM Show__c
      LIMIT 1
    ];

    System.assertEquals(null, testShow.TP_Judge_s__c);
    System.assertEquals(true, testShow.Judge_s__c.contains('TP Judge'));
    System.assertEquals(true, testShow.Judge_s__c.contains('Another TPJudge'));
    System.assertEquals(true, testShow.Judge_s__c.contains('Regular Judge'));
    System.assertEquals(true, testShow.Judge_s__c.contains('Another RegularJudge'));

    for (Show_Personnel__c showPersonnel : testPersonnel) {
      if (showPersonnel.Type__c == 'Judge Personnel') {
        showPersonnel.Type__c = 'TP Judge';
        update showPersonnel;
      }
    }

    testShow = [
      SELECT Id, Name, Show_Date__c, Event__c, Judge_s__c, TP_Judge_s__c
      FROM Show__c
      LIMIT 1
    ];

    System.assertEquals(null, testShow.Judge_s__c);
    System.assertEquals(true, testShow.TP_Judge_s__c.contains('Regular Judge'));
    System.assertEquals(true, testShow.TP_Judge_s__c.contains('Another RegularJudge'));
    System.assertEquals(true, testShow.TP_Judge_s__c.contains('TP Judge'));
    System.assertEquals(true, testShow.TP_Judge_s__c.contains('Another TPJudge'));

    Test.stopTest();
  }

  @isTest
  public static void testUpdateShowPersonnelContact() {
    List<Show_Personnel__c> testPersonnel = [
      SELECT Id, Contact__c, Contact__r.Name, Show__c, Type__c
      FROM Show_Personnel__c
    ];

    List<Contact> testContacts = [
      SELECT Id, Name, LastName
      FROM Contact
      WHERE FirstName LIKE '%Test%'
    ];

    Contact replacement1;
    Contact replacement2;
    Boolean oneRegularSet = false;
    Boolean oneTpSet = false;

    for (Contact c : testContacts) {
      if (c.LastName == 'Replacement1') {
        replacement1 = c;
      } else {
        replacement2 = c;
      }
    }

    String expectedRegularJudgeField = 'Regular Judge; Another RegularJudge';
    String expectedTpJudgeField = 'TP Judge; Another TPJudge';

    Show__c testShow = [
      SELECT Id, Name, Show_Date__c, Event__c, Judge_s__c, TP_Judge_s__c
      FROM Show__c
      LIMIT 1
    ];

    Test.startTest();

    System.assertEquals(expectedRegularJudgeField, testShow.Judge_s__c);
    System.assertEquals(expectedTpJudgeField, testShow.TP_Judge_s__c);

    for (Show_Personnel__c showPersonnel : testPersonnel) {
      if (showPersonnel.Type__c == 'Judge Personnel') {
        if (oneRegularSet) {
          showPersonnel.Contact__c = replacement2.Id;
        } else if (!oneRegularSet) {
          showPersonnel.Contact__c = replacement1.Id;
          oneRegularSet = true;
        }
      }
      if (showPersonnel.Type__c == 'TP Judge') {
        if (oneTpSet) {
          showPersonnel.Contact__c = replacement2.Id;
        } else if (!oneTpSet) {
          showPersonnel.Contact__c = replacement1.Id;
          oneTpSet = true;
        }
      }
      update showPersonnel;
    }

    expectedRegularJudgeField = 'Test Replacement1; Test Replacement2';
    expectedTpJudgeField = 'Test Replacement1; Test Replacement2';

    testShow = [
      SELECT Id, Name, Show_Date__c, Event__c, Judge_s__c, TP_Judge_s__c
      FROM Show__c
      LIMIT 1
    ];

    System.assertEquals(expectedRegularJudgeField, testShow.Judge_s__c);
    System.assertEquals(expectedTpJudgeField, testShow.TP_Judge_s__c);

    Test.stopTest();
  }

  @isTest
  public static void testDeleteShowPersonnel() {
    List<Show_Personnel__c> testPersonnel = [
      SELECT Id, Contact__c, Contact__r.Name, Show__c, Type__c
      FROM Show_Personnel__c
    ];

    String expectedRegularJudgeField = 'Regular Judge; Another RegularJudge';
    String expectedTpJudgeField = 'TP Judge; Another TPJudge';

    Test.startTest();

    Show__c testShow = [
      SELECT Id, Name, Show_Date__c, Event__c, Judge_s__c, TP_Judge_s__c
      FROM Show__c
      LIMIT 1
    ];

    System.assertEquals(expectedRegularJudgeField, testShow.Judge_s__c);

    for (Show_Personnel__c showPersonnel : testPersonnel) {
      if (showPersonnel.Type__c == 'Judge Personnel') {
        delete showPersonnel;
      }
    }

    expectedRegularJudgeField = null;

    testShow = [
      SELECT Id, Name, Show_Date__c, Event__c, Judge_s__c, TP_Judge_s__c
      FROM Show__c
      LIMIT 1
    ];

    System.assertEquals(expectedRegularJudgeField, testShow.Judge_s__c);

    System.assertEquals(expectedTpJudgeField, testShow.TP_Judge_s__c);

    for (Show_Personnel__c showPersonnel : testPersonnel) {
      if (showPersonnel.Type__c == 'TP Judge') {
        delete showPersonnel;
      }
    }

    expectedTpJudgeField = null;

    testShow = [
      SELECT Id, Name, Show_Date__c, Event__c, Judge_s__c, TP_Judge_s__c
      FROM Show__c
      LIMIT 1
    ];

    System.assertEquals(expectedTpJudgeField, testShow.TP_Judge_s__c);

    Test.stopTest();
  }

  @isTest
  static void testSharingRecords() {
    //INSERT USERS
    User u1 = new User(
      ProfileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator']
      .Id,
      LastName = 'LastName',
      Email = 'user1@example.com',
      Username = 'user1@example.com1234567890',
      CompanyName = 'Candoris',
      Title = 'title',
      Alias = 'alias',
      TimeZoneSidKey = 'America/New_York',
      EmailEncodingKey = 'UTF-8',
      LanguageLocaleKey = 'en_US',
      LocaleSidKey = 'en_US'
    );
    insert u1;
    User u2 = new User(
      ProfileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator']
      .Id,
      LastName = 'LastName',
      Email = 'user2@example.com',
      Username = 'user2@example.com1234567890',
      CompanyName = 'Candoris',
      Title = 'title',
      Alias = 'alias',
      TimeZoneSidKey = 'America/New_York',
      EmailEncodingKey = 'UTF-8',
      LanguageLocaleKey = 'en_US',
      LocaleSidKey = 'en_US'
    );
    insert u2;
    //INSERT CONTACTS
    Contact c1 = new Contact(
      LastName = 'Con1',
      Email = 'user1@example.com',
      WGI_Judge_Status__c = 'Working',
      npe01__HomeEmail__c = 'user1@example.com',
      Experience_Cloud_User__c = u1.Id
    );
    insert c1;
    Contact c2 = new Contact(
      LastName = 'Con2',
      Email = 'user2@example.com',
      WGI_Judge_Status__c = 'Working',
      npe01__HomeEmail__c = 'user2@example.com',
      Experience_Cloud_User__c = u2.Id
    );
    insert c2;
    //GET THE SHOW FROM THE TEST DATA
    Show__c testShow = [
      SELECT Name, Show_Date__c, Event__c, Judge_s__c, TP_Judge_s__c
      FROM Show__c
    ];
    Show__c testShow2 = new Show__c(
      Name = 'test',
      Show_Date__c = Date.today().addDays(3),
      Event__c = testShow.Event__c
    );
    insert testshow2;
    //CREATE SHOW PERSONNEL RECORDS
    Show_Personnel__c sp = new Show_Personnel__c(Show__c = testShow.Id, Contact__c = c1.Id);
    insert sp;
    Show_Personnel__c sp2 = new Show_Personnel__c(Show__c = testShow2.Id, Contact__c = c1.Id);
    insert sp2;

    Test.startTest();
    //TEST INSERT
    List<Event__Share> res1 = [
      SELECT Id, UserOrGroupId, RowCause, ParentId
      FROM Event__share
      WHERE
        UserOrGroupId = :u1.Id
        AND RowCause = :Schema.Event__Share.rowCause.Contest_Administrator__c
    ];
    System.assertEquals(1, res1.size());
    System.assertEquals(testShow.Event__c, res1[0].ParentId);
    //TEST UPDATE
    sp.Contact__c = c2.Id;
    update sp;
    List<Event__Share> res2 = [
      SELECT Id, UserOrGroupId, RowCause, ParentId
      FROM Event__share
      WHERE RowCause = :Schema.Event__Share.rowCause.Contest_Administrator__c
    ];
    System.assertEquals(1, res2.size());
    //TEST DELETE
    delete sp;
    List<Event__Share> res3 = [
      SELECT Id, UserOrGroupId, RowCause, ParentId
      FROM Event__share
      WHERE RowCause = :Schema.Event__Share.rowCause.Contest_Administrator__c
    ];
    System.assertEquals(0, res3.size());
    Test.stopTest();
  }
}