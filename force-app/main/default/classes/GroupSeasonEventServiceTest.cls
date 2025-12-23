@isTest
public class GroupSeasonEventServiceTest {
  @isTest
  private static void testKeepGroupSeasonShowFieldsInSync() {
    WordpressTestHelper.turnOffIntegration();

    Time testTime = Time.newInstance(0, 0, 0, 0);

    Account grp = new Account(Name = 'Group');
    insert grp;

    Season__c s = new Season__c(
      Name = 'Season',
      Start_Date__c = Date.today().addYears(-2),
      End_Date__c = Date.today().addMonths(1)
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
      Start_Date__c = Date.today(),
      Division_Type__c = 'World Championships'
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
      // Name = 'Prelims',
      Show__c = show1.Id,
      Participation_Type__c = 'Competing',
      Group_Season__c = gs.Id,
      Status__c = 'Registered',
      Plus_Pass__c = true,
      Postmark_Date__c = Datetime.newInstance(Date.today().addDays(-3), testTime)
    );

    Group_Season_Show__c gss2 = new Group_Season_Show__c(
      // Name = 'Prelims',
      Show__c = show1.Id,
      Participation_Type__c = 'Competing',
      Group_Season__c = gs.Id,
      Status__c = 'Registered',
      Plus_Pass__c = true,
      Postmark_Date__c = Datetime.newInstance(Date.today().addDays(3), testTime)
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
      Datetime.newInstance(Date.today().addDays(-3), testTime),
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
      Datetime.newInstance(Date.today().addDays(3), testTime),
      res2[0].Postmark_Date__c
    );

    Group_Season_Show__c res3 = [
      SELECT Id, Plus_Pass__c, Postmark_Date__c, Group_Season_Event__c
      FROM Group_Season_Show__c
      WHERE Id = :gss1.Id
    ];
    System.assertEquals(res2[0].Id, res3.Group_Season_Event__c);
    System.assertEquals(true, res3.Plus_Pass__c);
    System.assertEquals(Date.today().addDays(3), res3.Postmark_Date__c.date());

    Group_Season_Show__c res4 = [
      SELECT Id, Plus_Pass__c, Postmark_Date__c, Group_Season_Event__c
      FROM Group_Season_Show__c
      WHERE Id = :gss2.Id
    ];
    System.assertEquals(res2[0].Id, res4.Group_Season_Event__c);
    System.assertEquals(true, res4.Plus_Pass__c);
    System.assertEquals(
      Datetime.newInstance(Date.today().addDays(3), testTime),
      res4.Postmark_Date__c
    );
    Test.stopTest();
  }
}