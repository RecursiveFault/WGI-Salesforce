@isTest
public class CreateSeasonAndCircuitsCtrlTest {
  @TestSetup
  static void makeData() {
    WordpressTestHelper.turnOffIntegration();

    Account grp = new Account(Name = 'Test Guard');
    insert grp;

    Account crt = new Account(Name = 'Test Circuit');
    insert crt;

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

    Account_Relationship__c ar = new Account_Relationship__c(
      Account__c = grp.Id,
      Related_Account__c = crt.Id,
      Season__c = s.Id,
      Type__c = 'Circuit'
    );
    insert ar;
  }

  @isTest
  static void testGetData() {
    Id grpId = [SELECT Id FROM Account WHERE Name = 'Test Guard' LIMIT 1].Id;

    Test.startTest();
    CreateSeasonAndCircuitsCtrl.Data res = CreateSeasonAndCircuitsCtrl.getData(grpId);
    System.assertNotEquals(res.previousGroupSeason, null);
    System.assertNotEquals(res.circuits, null);
    System.assertEquals(res.circuits.size(), 1);

    List<String> circuitIds = new List<String>();
    circuitIds.add(res.circuits[0].Related_Account__c);

    Season__c ns = new Season__c(
      Name = '2021',
      Season_Type__c = 'Winter',
      Start_Date__c = Date.today().addYears(1).addMonths(-3),
      End_Date__c = Date.today().addYears(1).addMonths(3)
    );
    insert ns;

    String res2 = CreateSeasonAndCircuitsCtrl.createRecords(grpId, circuitIds, ns.Id, true);
    System.assertEquals('These records have been created successfully.', res2);
    List<Account_Relationship__c> res3 = [
      SELECT Id, Season__c
      FROM Account_Relationship__c
      WHERE Season__c = :ns.Id AND Account__c = :grpId
    ];
    System.assertEquals(1, res3.size());
    List<Group_Season__c> res4 = [
      SELECT Id, Season__c
      FROM Group_Season__c
      WHERE Season__c = :ns.Id
    ];
    System.assertEquals(1, res4.size());
    Test.stopTest();
  }

  @isTest
  private static void testGetDataWithoutInsurance() {
    Id grpId = [SELECT Id FROM Account WHERE Name = 'Test Guard' LIMIT 1].Id;

    Test.startTest();
    CreateSeasonAndCircuitsCtrl.Data res = CreateSeasonAndCircuitsCtrl.getData(grpId);
    System.assertNotEquals(res.previousGroupSeason, null);
    System.assertNotEquals(res.circuits, null);
    System.assertEquals(res.circuits.size(), 1);

    List<String> circuitIds = new List<String>();
    circuitIds.add(res.circuits[0].Related_Account__c);

    Season__c ns = new Season__c(
      Name = '2021',
      Season_Type__c = 'Winter',
      Start_Date__c = Date.today().addYears(1).addMonths(-3),
      End_Date__c = Date.today().addYears(1).addMonths(3)
    );
    insert ns;

    String res2 = CreateSeasonAndCircuitsCtrl.createRecords(grpId, circuitIds, ns.Id, false);
    System.assertEquals('These records have been created successfully.', res2);
    List<Account_Relationship__c> res3 = [
      SELECT Id, Season__c
      FROM Account_Relationship__c
      WHERE Season__c = :ns.Id AND Account__c = :grpId
    ];
    System.assertEquals(1, res3.size());
    List<Group_Season__c> res4 = [
      SELECT Id, Season__c
      FROM Group_Season__c
      WHERE Season__c = :ns.Id
    ];
    System.assertEquals(1, res4.size());
    Test.stopTest();
  }
}