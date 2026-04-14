@isTest
private class SeasonRequirementServiceTest {
  
  @TestSetup
  static void makeData(){
    WGI_Test_BuildDataHelper.buildDirectorsData();

    Season_Requirement__c groupSeasonRequirement = [SELECT Id, Is_Active__c, Season__c FROM Season_Requirement__c WHERE Requirement_Type__c = 'Group' LIMIT 1];

    Season_Requirement__c judgeSeasonReuirement = WGI_Test_BuildDataHelper.buildSeasonRequirementJudge(groupSeasonRequirement.Season__c, 'Test Judge Requirement');
    insert judgeSeasonReuirement;

    List<Contact> staffContacts = new List<Contact>();

    Contact judgeCon = WGI_Test_BuildDataHelper.buildContact('Charlie', 'Carrot');
    judgeCon.WGI_Judge_Status__c = 'Working';
    staffContacts.add(judgeCon);

    Contact announcerCon = WGI_Test_BuildDataHelper.buildContact('Bugs', 'Bunny');
    announcerCon.Announcer_Status__c = 'Working';
    announcerCon.Announcer__c = true;
    staffContacts.add(announcerCon);

    Contact tabulatorCon = WGI_Test_BuildDataHelper.buildContact('Daffy', 'Duck');
    tabulatorCon.Tabulator_Status__c = 'Working';
    tabulatorCon.Tabulator__c = true;
    staffContacts.add(tabulatorCon);

    Contact contestAdminCon = WGI_Test_BuildDataHelper.buildContact('Elmer', 'Fudd');
    contestAdminCon.Contest_Administrator_Status__c = 'Working';
    contestAdminCon.Contest_Administrator__c = true;
    staffContacts.add(contestAdminCon);

    Contact wcContractorCon = WGI_Test_BuildDataHelper.buildContact('Tazmanian', 'Devil');
    wcContractorCon.WC_Contractor_Status__c = 'Working';
    wcContractorCon.WC_Contractor__c = true;
    staffContacts.add(wcContractorCon);

    Contact wcMedaCon = WGI_Test_BuildDataHelper.buildContact('Wile', 'Coyotoe');
    wcMedaCon.Media_Status__c = 'Working';
    wcMedaCon.Media__c = true;
    staffContacts.add(wcMedaCon);

    Contact regSocialCon = WGI_Test_BuildDataHelper.buildContact('Road', 'Runner');
    regSocialCon.Regional_Social_Status__c = 'Working';
    regSocialCon.Regional_Social__c = true;
    staffContacts.add(regSocialCon);

    Contact regOther = WGI_Test_BuildDataHelper.buildContact('John', 'Sales');
    regSocialCon.Other_Status__c = 'Working';
    regSocialCon.OtherStaff__c = true;
    staffContacts.add(regOther);

    insert staffContacts;
  }

  @isTest
  static void testNewGroupSeasonReceivesActiveRequirements() {
    Season__c season = WGI_Test_BuildDataHelper.getSeason();

    Account newGroup = WGI_Test_BuildDataHelper.buildGroup('New Perc Group', 'Percussion', 'Scholastic Marching A');
    insert newGroup;

    Test.startTest();
    Group_Season__c newGs = WGI_Test_BuildDataHelper.buildGroupSeason(newGroup.Id, season.Id);
    newGs.Division_Type__c = 'Percussion';
    newGs.Division_Class__c = 'Scholastic Marching A';
    insert newGs;
    Test.stopTest();

    List<Requirement__c> reqs = [SELECT Id FROM Requirement__c WHERE Group_Season__c = :newGs.Id];
    System.assert(!reqs.isEmpty(), 'New Group_Season should receive at least one already-active Season Requirement.');
  }

  @isTest
  static void testUpdate() {
    Season_Requirement__c srGroup = [SELECT Id, Is_Active__c FROM Season_Requirement__c WHERE Requirement_Type__c = 'Group' LIMIT 1];
    srGroup.Is_Active__c = false;
    update srGroup;

    Season_Requirement__c srJudge = [SELECT Id, Is_Active__c FROM Season_Requirement__c WHERE Requirement_Type__c = 'Judge' LIMIT 1];
    srJudge.Is_Active__c = false;
    srJudge.Announcer__c = true;
    srJudge.Tabulator__c = true;
    srJudge.Contest_Administrator__c = true;
    srJudge.WC_Contractor__c = true;
    srJudge.Regional_Social__c = true;
    srJudge.WC_Media_Team__c = true;
    srJudge.OtherStaff__c = true;
    update srJudge;

    Test.startTest();
    srGroup.Is_Active__c = true;
    update srGroup;

    srJudge.Is_Active__c = true;
    update srJudge;
    Test.stopTest();
  }
}