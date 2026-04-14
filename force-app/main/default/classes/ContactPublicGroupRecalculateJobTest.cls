@IsTest
private class ContactPublicGroupRecalculateJobTest{
  
  @TestSetup
  static void makeData() {
    WordpressTestHelper.createCustomSettings();
    WordpressTestHelper.turnOffIntegration();
    
    Contact con1 = WGI_Test_BuildDataHelper.buildContact('Abby', 'Apple');
    con1.Recalculate_Public_Group__c = true;
    Contact con2 = WGI_Test_BuildDataHelper.buildContact('Brian', 'Banana');
    con2.Recalculate_Public_Group__c = true;
    con2.Judge_Colorguard__c = 'Equipment';
    con2.WGI_Judge_Status__c = 'Working';
    insert new List<Contact>{con1, con2};

    Profile p = [SELECT Id FROM Profile WHERE Name = 'WGI Experience User (Partner Login)'];
    User u1 = WGI_Test_BuildDataHelper.buildUser(con1, p.Id);
    User u2 = WGI_Test_BuildDataHelper.buildUser(con2, p.Id);
    insert new List<User> {u1, u2};

    con1.Experience_Cloud_User__c = u1.Id;
    con2.Experience_Cloud_User__c = u2.Id;
    update new List<Contact>{con1, con2};
    
    Account perc_grp = WGI_Test_BuildDataHelper.buildGroup(
      'Percussion Ensemble', 'Percussion', 'Scholastic Marching A'
    );
    Account cg_grp = WGI_Test_BuildDataHelper.buildGroup(
      'Color Guard Group', 'Color Guard', 'Independent A'
    );
    Account winds_grp = WGI_Test_BuildDataHelper.buildGroup(
      'Winds Group', 'Winds', 'Independent Open Winds'
    );
    insert new List<Account>{perc_grp, cg_grp, winds_grp};
    
    Season__c season = WGI_Test_BuildDataHelper.buildSeason(Date.today().year());
    insert season;
    
    Group_Season__c gs1 = WGI_Test_BuildDataHelper.buildGroupSeason(perc_grp.Id, season.Id);
    gs1.Division_Type__c = 'Percussion';
    gs1.Primary_Contact__c = con1.Id;
    gs1.Secondary_Contact__c = con2.Id;
    Group_Season__c gs2 = WGI_Test_BuildDataHelper.buildGroupSeason(cg_grp.Id, season.Id);
    gs2.Division_Type__c = 'Color Guard';
    gs2.Primary_Contact__c = con2.Id;
    Group_Season__c gs3 = WGI_Test_BuildDataHelper.buildGroupSeason(winds_grp.Id, season.Id);
    gs3.Division_Type__c = 'Winds';
    gs3.Primary_Contact__c = con1.Id;
    insert new List<Group_Season__c>{gs1, gs2, gs3};   
  }
  
  @IsTest  
  private static void testPublicGroupRecalculationJobInsert() {
    User user1 = [SELECT Id, ContactId FROM User WHERE LastName = 'Apple'];
    User user2 = [SELECT Id, ContactId FROM User WHERE LastName = 'Banana'];
    
    Test.startTest();   
    Database.executeBatch(new ContactPublicGroupRecalculateServiceJob());
    Test.stopTest();
    
    List<GroupMember> res1 = [
      SELECT Id, GroupId, UserOrGroupId, Group.DeveloperName 
      FROM GroupMember 
      WHERE UserOrGroupId = :user1.Id
      ORDER BY Group.DeveloperName ASC
    ];
    List<GroupMember> res2 = [
      SELECT Id, GroupId, UserOrGroupId, Group.DeveloperName 
      FROM GroupMember 
      WHERE UserOrGroupId = :user2.Id
      ORDER BY Group.DeveloperName ASC
    ];
    List<Contact> res3 = [SELECT Id, Name FROM Contact WHERE Recalculate_Public_Group__c = true ];
    
    // Assertions
    System.assertEquals(2, res1.size());
    System.assertEquals('Directors_Percussion',res1[0].Group.DeveloperName);
    System.assertEquals(3, res2.size());
    System.assertEquals('Directors_Color_Guard',res2[0].Group.DeveloperName);
    System.assertEquals(0, res3.size());
  }
  
  @IsTest  
  private static void testPublicGroupRecalculationJobDelete() {       
    User u = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
    User user1 = [SELECT Id, ContactId FROM User WHERE LastName = 'Apple'];
    User user2 = [SELECT Id, ContactId FROM User WHERE LastName = 'Banana'];
    
    Group grp1 = [SELECT Id FROM Group WHERE DeveloperName = 'Directors_Percussion'];
    Group grp2 = [SELECT Id FROM Group WHERE DeveloperName = 'Directors_Winds'];

    GroupMember gm1 = new GroupMember();
    gm1.UserOrGroupId = user1.Id;
    gm1.GroupId = grp1.Id;
    GroupMember gm2 = new GroupMember();
    gm2.UserOrGroupId = user1.Id;
    gm2.GroupId = grp2.Id;
    insert new List<GroupMember>{gm1, gm2};
    
    System.runAs(u) {
      Group_Season__c gs = [
        SELECT Id, Division_Type__c, Primary_Contact__c, Secondary_Contact__c 
        FROM Group_Season__c 
        WHERE Division_Type__c = 'Percussion'
        LIMIT 1
      ]; 
      gs.Primary_Contact__c = null; 
      update gs;  
    }
    
    Test.startTest();   
    Database.executeBatch(new ContactPublicGroupRecalculateServiceJob('WHERE Recalculate_Public_Group__c = TRUE AND Experience_Cloud_User__c != NULL'));     
    Test.stopTest();
    
    List<GroupMember> res1 = [
      SELECT Id, GroupId, UserOrGroupId, Group.DeveloperName 
      FROM GroupMember 
      WHERE UserOrGroupId = :user1.Id
      ORDER BY Group.DeveloperName ASC
    ];
    List<GroupMember> res2 = [
      SELECT Id, GroupId, UserOrGroupId, Group.DeveloperName 
      FROM GroupMember 
      WHERE UserOrGroupId = :user2.Id
      ORDER BY Group.DeveloperName ASC
    ];
    
    // Assertions
    System.assertEquals(1, res1.size());
    System.assertEquals('Directors_Winds',res1[0].Group.DeveloperName);
    System.assertEquals(3, res2.size());
    System.assertEquals('Directors_Color_Guard',res2[0].Group.DeveloperName);    
  }
  
  
  @isTest
  private static void testScheduling() {
    ContactPublicGroupRecalculateServiceJob.unschedule();
    ContactPublicGroupRecalculateServiceJob.schedule(null);
    
    // Test scheduling and unscheduling a job.
    
    List<CronTrigger> scheduledJobs = [
    SELECT Id, CronJobDetail.Name
    FROM CronTrigger
    WHERE CronJobDetail.Name = :ContactPublicGroupRecalculateServiceJob.JOB_NAME
    ];
    
    System.assertEquals(1, scheduledJobs.size(), 'There should only be one job scheduled.');
    
    Test.startTest();
    ContactPublicGroupRecalculateServiceJob.unschedule();
    Test.stopTest();
    
    scheduledJobs = [
    SELECT Id, CronJobDetail.Name
    FROM CronTrigger
    WHERE CronJobDetail.Name = :ContactPublicGroupRecalculateServiceJob.JOB_NAME
    ];
    
    System.assertEquals(0, scheduledJobs.size(), 'There should no longer be any jobs scheduled.');
  }
}