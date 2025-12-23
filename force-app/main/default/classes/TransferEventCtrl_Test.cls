@isTest
public class TransferEventCtrl_Test {
  @TestSetup
  static void makeData() {
    WordpressTestHelper.turnOffIntegration();
  }

  @isTest
  public static void testTransferEvent() {
    Account grp = new Account(Name = 'Test Guard');
    insert grp;

    Season__c s = new Season__c(
      Name = '2020',
      Season_Type__c = 'Winter',
      Start_Date__c = Date.today().addMonths(-3),
      End_Date__c = Date.today().addMonths(3)
    );
    insert s;

    Group_Season__c gs = new Group_Season__c(
      Group__c = grp.Id,
      Season__c = s.Id,
      Division_Type__c = 'Color Guard',
      Division_Class__c = 'Independent A'
    );
    insert gs;

    Event__c evt = new Event__c(
      Name = 'Original Event',
      Season__c = s.Id,
      Show_Type__c = 'Color Guard'
    );
    insert evt;

    Show__c show = new Show__c(
      Name = 'Test Show',
      Show_Date__c = Date.today().addDays(14),
      Event__c = evt.Id
    );
    insert show;

    Group_Season_Show__c old_gss = new Group_Season_Show__c(
      Group_Season__c = gs.Id,
      Show__c = show.Id,
      Status__c = 'Registered',
      Postmark_Date__c = Datetime.now()
    );
    insert old_gss;

    Event__c new_evt = new Event__c(
      Name = 'New Event',
      Season__c = s.Id,
      Show_Type__c = 'Color Guard'
    );
    insert new_evt;

    Show__c new_show = new Show__c(
      Name = 'New Show',
      Event__c = new_evt.Id,
      Show_Date__c = Date.today()
    );
    insert new_show;

    Test.startTest();
    String tr = TransferEvent_Ctrl.transferEvent(old_gss.Id, new_show.Id, 'Test Contact');
    Test.stopTest();

    List<Group_Season_Event__c> old_gse = [
      SELECT Id, Registration_Status__c
      FROM Group_Season_Event__c
      WHERE Registration_Status__c = 'Transferred'
      LIMIT 1
    ];
    if (!old_gse.isEmpty()) {
      System.AssertEquals(
        old_gse[0].Registration_Status__c,
        'Transferred',
        'The status of old group season shows should be cancelled.'
      );
    }

    List<Group_Season_Show__c> gssList = [
      SELECT Id, Group_Season__c, Show__c, Status__c, Event_Modification_Contact__c
      FROM Group_Season_Show__c
    ];
    for (Group_Season_Show__c gss : gssList) {
      if (gss.Id == old_gss.Id) {
        System.AssertEquals(
          gss.Status__c,
          'Transferred',
          'The old group season event should now be marked transferred.'
        );
        System.AssertEquals(
          gss.Event_Modification_Contact__c,
          'Test Contact',
          'The event modification contact should now be set'
        );
      } else {
        System.AssertEquals(
          gss.Status__c,
          'Registered',
          'The new group season event should have a status of registered.'
        );
        System.AssertEquals(
          gss.Group_Season__c,
          gs.Id,
          'The new group season event should be related to the same group season.'
        );
        System.AssertEquals(
          gss.Show__c,
          new_show.Id,
          'The new group season event should be related to the new event.'
        );
      }
    }
  }
}