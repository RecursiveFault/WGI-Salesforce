public inherited sharing class CreateSeasonAndCircuitsCtrl {
  public class Data {
    @AuraEnabled
    public List<Account_Relationship__c> circuits { get; set; }

    @AuraEnabled
    public Boolean hasPreviousSeason { get; set; }

    @AuraEnabled
    public Group_Season__c previousGroupSeason { get; set; }
  }

  @AuraEnabled
  public static Data getData(Id recordId) {
    Data d = new Data();

    // GET PREVIOUS SEASON
    String querySeason =
      'SELECT Id, Season__c, Insurance__c, Insurance_Expiration__c FROM Group_Season__c WHERE Group__c = \'' +
      recordId +
      '\' ORDER BY Season__r.End_Date__c DESC NULLS LAST LIMIT 1';
    Group_Season__c season = Database.query(querySeason);
    d.hasPreviousSeason = season != null ? true : false;

    if (d.hasPreviousSeason == true) {
      d.previousGroupSeason = season;
    }

    // GET PREVIOUS CIRCUITS
    String queryCircuits =
      'SELECT Id, Related_Account__c, Related_Account__r.Name FROM Account_Relationship__c WHERE Type__c = \'Circuit\' AND Account__c = \'' +
      recordId +
      '\'';
    queryCircuits += season != null &&
      season.Season__c != null
      ? ' AND Season__c = \'' + season.Season__c + '\''
      : '';
    queryCircuits += ' ORDER BY Related_Account__r.Name';
    List<Account_Relationship__c> circuits = Database.query(queryCircuits);
    d.circuits = !circuits.isEmpty() ? circuits : null;

    // RETURN RESULTS
    return d;
  }

  private static Boolean shouldCopyField(Boolean copyInsurance, String fieldApiName) {
    if (
      copyInsurance == false &&
      (fieldApiName == 'Accident_Medical__c' ||
      fieldApiName == 'Accident_Medical_Expiration__c' ||
      fieldApiName == 'General_Liability__c' ||
      fieldApiName == 'General_Liability_Expiration__c' ||
      fieldApiName == 'Insurance__c' ||
      fieldApiName == 'Insurance_Expiration__c')
    ) {
      return false;
    }

    return true;
  }

  @AuraEnabled
  public static string createRecords(
    Id recordId,
    List<String> circuitsList,
    Id seasonId,
    Boolean copyInsurance
  ) {
    Map<String, Object> fieldMap = new Map<String, Object>();

    // GET PREVIOUS SEASON
    String querySeason = 'SELECT Id, Season__c, Group__r.Name, Division_Type__c';
    for (New_Season_Field__mdt nsf : [SELECT API_Field_Name__c FROM New_Season_Field__mdt]) {
      if (
        !querySeason.contains(nsf.API_Field_Name__c) &&
        shouldCopyField(copyInsurance, nsf.API_Field_Name__c)
      ) {
        querySeason += ', ' + nsf.API_Field_Name__c;
        fieldMap.put(nsf.API_Field_Name__c, '');
      }
    }
    querySeason +=
      ' FROM Group_Season__c WHERE Group__c = \'' +
      recordId +
      '\' ORDER BY Season__r.End_Date__c DESC NULLS LAST LIMIT 1';

    Group_Season__c season = Database.query(querySeason);

    for (String key : fieldMap.keySet()) {
      fieldMap.put(key, season.get(key));
    }

    // CREATE GROUP SEASON
    Group_Season__c gs = new Group_Season__c(
      Name = season != null ? season.Group__r.Name : 'Autoname',
      Group__c = recordId,
      Division_Type__c = season != null ? season.Division_Type__c : null,
      Season__c = seasonId
    );

    if (!fieldMap.isEmpty()) {
      for (String field : fieldMap.keySet()) {
        gs.put(field, fieldMap.get(field));
      }
    }

    // CREATE ACCOUNT RELATIONSHIP RECORDS
    List<Account_Relationship__c> acctRltnToCreate = new List<Account_Relationship__c>();
    for (String circuitId : circuitsList) {
      Account_Relationship__c ar = new Account_Relationship__c(
        Season__c = seasonId,
        Account__c = recordId,
        Related_Account__c = circuitId,
        Type__c = 'Circuit'
      );
      acctRltnToCreate.add(ar);
    }

    // INSERT RECORDS
    insert gs;
    if (!acctRltnToCreate.isEmpty()) {
      insert acctRltnToCreate;
    }

    // RETURN SUCCESS MESSAGE
    return 'These records have been created successfully.';
  }
}