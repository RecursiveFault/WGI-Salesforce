@isTest
public without sharing class WGI_Test_BuildDataHelper {
  
  public static Contact buildContact(String firstName, String lastName) {
    Contact con = new Contact();
    con.FirstName = firstName;
    con.LastName = lastName;
    con.npe01__HomeEmail__c = firstName + '.' + lastName + '@example.com';
    con.Email = firstName + '.' + lastName + '@example.com';
    con.npe01__Preferred_Email__c = 'Personal';
    con.HomePhone = '(555)555-5555';
    con.npe01__PreferredPhone__c = 'Home';
    return con;
  }
  
  public static Account buildGroup(String name, String divisionType, String divisionClass) {
    Account acct = new Account();
    acct.Name = name;
    acct.Status__c = 'Active';
    acct.Short_Name__c = name;
    acct.Division_Type__c = divisionType;
    acct.Division_Class__c = divisionClass;
    acct.BillingCity = 'Annville';
    acct.BillingState = 'PA';
    acct.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Group').getRecordTypeId();
    return acct;
  }
  
  public static Season__c buildSeason(Integer year) {
    Season__c season = new Season__c();
    season.Name = String.valueOf(year) + ' Test Season';
    season.Start_Date__c = Date.newInstance(year, 1, 1);
    season.End_Date__c = Date.newInstance(year, 12, 31);
    return season;
  }

  public static Season_Requirement__c buildSeasonRequirementGroup(
    Id seasonId, String name, String divisionClass, String divisionType
  ) {
    Season_Requirement__c sr = new Season_Requirement__c();
    sr.Name = name;
    sr.Season__c = seasonId;
    sr.Division_Type__c = divisionType;
    sr.Division_Class__c = divisionClass;
    sr.Action__c = 'None';
    sr.Description__c = 'Lorem Ipsum...';
    sr.Is_Active__c = true;
    sr.Order__c = 1;
    sr.Required__c = true;
    sr.Requirement_Type__c = 'Group';
    sr.Requirement_Order_Type__c = 'a-Protection';
    return sr;
  }
  
  public static Season_Requirement__c buildSeasonRequirementJudge(Id seasonId, String name) {
    Season_Requirement__c sr = new Season_Requirement__c();
    sr.Name = name;
    sr.Season__c = seasonId;
    sr.Action__c = 'None';
    sr.Description__c = 'Lorem Ipsum...';
    sr.T_P_Judges__c = true;
    sr.Caption_Judges__c = true; 
    sr.Is_Active__c = true;
    sr.Order__c = 1;
    sr.Required__c = true;
    sr.Requirement_Type__c = 'Judge';
    sr.Requirement_Order_Type__c = 'a-Protection';
    return sr;
  }

  public static Group_Season__c buildGroupSeason(Id groupId, Id seasonId) {
    Group_Season__c gs = new Group_Season__c();
    gs.Season__c = seasonId;
    gs.Group__c = groupId;
    return gs;
  }

  public static Event__c buildEvent(Id seasonId, String name) {
    Event__c evt = new Event__c();
    evt.Name = name;
    evt.Start_Date__c = Date.today().addMonths(3);
    evt.Season__c = seasonId;
    evt.Status__c = 'Active';
    evt.Registration_Fee__c = 300;
    evt.Location__c = 'Annville, PA';
    evt.Late_Registration_Fee__c = 500;
    evt.e_Actual_Registration_Cutoff_Datetime__c = Datetime.now().addMonths(3).addDays(-14);
    evt.Number_of_Days__c = '1';
    evt.Show_Type__c = 'Color Guard, Percussion, and Winds';
    evt.Division_Type__c = 'Regional';
    evt.Plus_Pass_Price__c = 100;
    return evt;
  }

  public static Show__c buildShow(Id eventId, String name, Boolean isPrelims) {
    Show__c show = new Show__c();
    show.Name = name;
    show.Event__c = eventId;
    show.Show_Date__c = Date.today().addMonths(3);
    show.Status__c = 'Active';
    show.Type__c = 'Color Guard, Percussion, and Winds';
    show.Sub_Type__c = isPrelims ? 'Prelims' : 'Finals';
    show.Classes__c = 'Independent World;Independent Open;Independent A;Independent Regional A;Exhibition;Scholastic World;Scholastic Open;Scholastic A;Scholastic Regional A;Independent A Winds;Independent Marching World;Independent Marching A;Scholastic Marching A;Scholastic Concert World;Independent Open Winds;Independent Marching Open;Scholastic Concert A;Independent World Winds;Scholastic Marching World;Scholastic Concert Open;Scholastic A Winds;Scholastic Marching Open;Scholastic Open Winds;Scholastic World Winds;Junior;Scholastic Marching Junior;Scholastic Marching Regional A;Scholastic Concert Regional A;Independent Marching Regional A;Scholastic Junior Winds;Scholastic Regional A Winds;Concert Regional A Winds;Concert A Winds;Concert Open Winds;Concert World Winds;Independent Regional A Winds';
    show.Percussion_Capacity__c = 10;
    show.Winds_Capacity__c = 10;
    show.Color_Guard_Capacity__c = 10;
    return show;
  }

  public static Show_Personnel__c buildShowPersonnel(Id conId, Id showId) {
    Show_Personnel__c sp = new Show_Personnel__c();
    sp.Contact__c = conId;
    sp.Show__c = showId;
    sp.Status__c = 'Pending';
    sp.Type__c = 'Judge Personnel';
    return sp;
  }
  
  public static User buildUser(Contact contact, Id profileId) {
    String key = '.' + String.valueOf(Integer.valueOf(Math.random() * 10000));
    User u = new User(
    Alias = 'user',
    Email = contact.Email,
    EmailEncodingKey = 'UTF-8',
    FirstName = contact.FirstName,
    LastName = contact.LastName,
    LanguageLocaleKey = 'en_US',
    LocaleSidKey = 'en_US',
    ProfileId = profileId,
    TimeZoneSidKey = 'America/New_York',
    UserName = contact.Email + key,
    ContactId = contact.Id
    );
    return u;
  }

  // GETTERS - Used to retrieve records in the test classes

  public static User getUser(String email) {
    return [SELECT Id, ContactId FROM User WHERE Email = :email LIMIT 1];
  }

  public static Group_Season__c getGroupSeason(String groupName) {
    return [SELECT Id, Group__c, Season__c FROM Group_Season__c WHERE Group__r.Short_Name__c = :groupName LIMIT 1];
  }
  
  public static Account getGroup(String groupName) {
    return [SELECT Id FROM Account WHERE Short_Name__c = :groupName];
  }
  
  public static Season__c getSeason() {
    return [SELECT Id FROM Season__c LIMIT 1];
  }

  public static Event__c getEvent(String eventName) {
    return [SELECT Id FROM Event__c WHERE Name = :eventName LIMIT 1];
  }
  
  public static Show__c getShow(String showName) {
    return [SELECT Id FROM Show__c WHERE Name = :showName LIMIT 1];
  }
  
  public static Show_Personnel__c getShowPErsonnel(Id contactId) {
    return [SELECT Id FROM Show_Personnel__c WHERE Contact__c = :contactId LIMIT 1];
  }

  public static Contact getContact(String name) {
    return [SELECT Id FROM Contact WHERE Name = :name LIMIT 1];
  }

  // BUILD DATA COLLECTIONS - Season Data, Group Data, Judge Data

  public static void buildEventData() {
    WordpressTestHelper.createCustomSettings();
    WordpressTestHelper.turnOffIntegration();

    Season__c season = buildSeason(Date.today().year());
    insert season;

    Event__c evt1 = buildEvent(season.Id, 'Event Name 1');
    Event__c evt2 = buildEvent(season.Id, 'Event Name 2');
    insert new List<Event__c>{evt1, evt2};

    Show__c show1_prelims = buildShow(evt1.Id, 'Show Name 1 Prelims', true);
    Show__c show1_finals = buildShow(evt1.Id, 'Show Name 1 Finals', false);
    Show__c show2_prelims = buildShow(evt2.Id, 'Show Name 1 Finals', true);
    Show__c show2_finals = buildShow(evt2.Id, 'Show Name 2 Finals', false);
    insert new List<Show__c>{show1_prelims, show1_finals, show2_prelims, show2_finals};
  }
  
  public static void buildDirectorsData() {
    WordpressTestHelper.createCustomSettings();
    WordpressTestHelper.turnOffIntegration();

    Season__c season = buildSeason(Date.today().year());
    insert season;

    Event__c evt1 = buildEvent(season.Id, 'Event Name 1');
    Event__c evt2 = buildEvent(season.Id, 'Event Name 2');
    insert new List<Event__c>{evt1, evt2};

    Show__c show1_prelims = buildShow(evt1.Id, 'Show Name 1 Prelims', true);
    Show__c show1_finals = buildShow(evt1.Id, 'Show Name 1 Finals', false);
    Show__c show2_prelims = buildShow(evt2.Id, 'Show Name 1 Finals', true);
    Show__c show2_finals = buildShow(evt2.Id, 'Show Name 2 Finals', false);
    insert new List<Show__c>{show1_prelims, show1_finals, show2_prelims, show2_finals};

    Contact con1 = buildContact('Abby', 'Apple');
    Contact con2 = buildContact('Brian', 'Banana');
    insert new List<Contact>{con1, con2};

    Profile p = [SELECT Id FROM Profile WHERE Name = 'WGI Experience User (Partner Login)'];
    User u1 = buildUser(con1, p.Id);
    User u2 = buildUser(con2, p.Id);
    insert new List<User> {u1, u2};

    con1.Experience_Cloud_User__c = u1.Id;
    con2.Experience_Cloud_User__c = u2.Id;
    update new List<Contact>{con1, con2};
    
    Account perc_grp = buildGroup(
      'Percussion Ensemble', 'Percussion', 'Scholastic Marching A'
    );
    Account cg_grp = buildGroup(
      'Color Guard Group', 'Color Guard', 'Independent A'
    );
    Account winds_grp = buildGroup(
      'Winds Group', 'Winds', 'Independent Open Winds'
    );
    Account circ1 = new Account();
    circ1.Name = 'Circuit 1';
    circ1.Circuit_Type__c = 'Circuit';
    circ1.Supported_Divisions__c = 'Percussion';
    Account circ2 = new Account();
    circ2.Name = 'Circuit 2';
    circ2.Circuit_Type__c = 'Circuit';
    circ2.Supported_Divisions__c = 'Percussion';
    Account circ3 = new Account();
    circ3.Name = 'Circuit 3';
    circ3.Circuit_Type__c = 'Circuit';
    circ3.Supported_Divisions__c = 'Percussion';
    insert new List<Account>{perc_grp, cg_grp, winds_grp, circ1, circ2, circ3};

    Season_Requirement__c season_req = buildSeasonRequirementGroup(
      season.Id, 'Requirement', 'Independent and Scholastic', 'Color Guard, Percussion, and Winds'
    );
    insert season_req;
    
    Group_Season__c gs1 = buildGroupSeason(perc_grp.Id, season.Id);
    gs1.Division_Type__c = 'Percussion';
    gs1.Division_Class__c = 'Scholastic Marching A';
    gs1.Primary_Contact__c = con1.Id;
    gs1.Secondary_Contact__c = con2.Id;
    gs1.Staff_JSON__c = '[{"name":"Staff Person","email":"staff@example.com"}]';
    Group_Season__c gs2 = buildGroupSeason(cg_grp.Id, season.Id);
    gs2.Division_Type__c = 'Color Guard';
    gs2.Division_Class__c = 'Independent A';
    gs2.Primary_Contact__c = con2.Id;
    Group_Season__c gs3 = buildGroupSeason(winds_grp.Id, season.Id);
    gs3.Division_Type__c = 'Winds';
    gs3.Division_Class__c = 'Independent Open Winds';
    gs3.Primary_Contact__c = con1.Id;
    insert new List<Group_Season__c>{gs1, gs2, gs3};
  }
  
  public static void buildJudgesData() {
    WordpressTestHelper.createCustomSettings();
    WordpressTestHelper.turnOffIntegration();

    Season__c season = buildSeason(Date.today().year());
    insert season;

    Event__c evt1 = buildEvent(season.Id, 'Event Name 1');
    Event__c evt2 = buildEvent(season.Id, 'Event Name 2');
    insert new List<Event__c>{evt1, evt2};

    Show__c show1_prelims = buildShow(evt1.Id, 'Show 1 Prelims', true);
    Show__c show1_finals = buildShow(evt1.Id, 'Show 1 Finals', false);
    Show__c show2_prelims = buildShow(evt2.Id, 'Show 1 Finals', true);
    Show__c show2_finals = buildShow(evt2.Id, 'Show 2 Finals', false);
    insert new List<Show__c>{show1_prelims, show1_finals, show2_prelims, show2_finals};

    Contact con1 = buildContact('Charlie', 'Carrot');
    con1.WGI_Judge_Status__c = 'Working';
    insert new List<Contact>{con1};

    Profile p = [SELECT Id FROM Profile WHERE Name = 'WGI Experience User (Partner Login)'];
    User u1 = buildUser(con1, p.Id);
    insert new List<User> {u1};

    con1.Experience_Cloud_User__c = u1.Id;
    update new List<Contact>{con1};

    Show_Personnel__c sp1 = buildShowPersonnel(con1.Id, show1_prelims.Id);
    Show_Personnel__c sp2 = buildShowPersonnel(con1.Id, show1_finals.Id);
    Show_Personnel__c sp3 = buildShowPersonnel(con1.Id, show2_prelims.Id);
    Show_Personnel__c sp4 = buildShowPersonnel(con1.Id, show2_finals.Id);
    insert new List<Show_Personnel__c>{sp1, sp2, sp3, sp4};

    Season_Requirement__c season_req1 = buildSeasonRequirementJudge(season.Id, 'Background Check');
    Season_Requirement__c season_req2 = buildSeasonRequirementJudge(season.Id, 'Safe Sport Certification');
    insert new List<Season_Requirement__c>{season_req1, season_req2};

    Judge_Requirement__c jr1 = new Judge_Requirement__c();
    jr1.Judge__c = con1.Id;
    jr1.Name = 'Requirement';
    jr1.Requirement_Source__c = season_req1.Id;
    jr1.Status__c = 'Incomplete';
    jr1.Unique_Id__c = con1.Id + ':' + season_req1.Id;
    Judge_Requirement__c jr2 = new Judge_Requirement__c();
    jr2.Judge__c = con1.Id;
    jr2.Name = 'Requirement';
    jr2.Requirement_Source__c = season_req2.Id;
    jr2.Status__c = 'Incomplete';
    jr2.Unique_Id__c = con1.Id + ':' + season_req2.Id;
    upsert new List<Judge_Requirement__c>{jr1, jr2} Unique_Id__c;
  }
}