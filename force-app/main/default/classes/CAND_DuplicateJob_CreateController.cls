public class CAND_DuplicateJob_CreateController {
  public class SelectOpt implements Comparable {
    @AuraEnabled
    public String label;
    @AuraEnabled
    public String value;

    public SelectOpt(String label, String value) {
      this.label = label;
      this.value = value;
    }

    public Integer compareTo(Object compareToObject) {
      SelectOpt compareToSelectOpt = (SelectOpt) compareToObject;
      if (label == compareToSelectOpt.label) {
        return 0;
      }
      if (label > compareToSelectOpt.label) {
        return 1;
      }
      return -1;
    }
  }

  private static Map<String, String> querySObjectTypesWithActiveDuplicateRules(

  ) {
    Map<String, Schema.SObjectType> sObjectTypeMap = Schema.getGlobalDescribe();
    Map<String, String> validSObjectMap = new Map<String, String>();
    Set<String> sObjectTypes = new Set<String>();
    for (DuplicateRule dr : [
      SELECT sObjectType
      FROM DuplicateRule
      WHERE IsActive = true
    ]) {
      String label = sObjectTypeMap.get(dr.sObjectType)
        .getDescribe()
        .getLabel();
      if (dr.sObjectType != 'CAND_Duplicate_Job_Unit_Test__c') {
        validSObjectMap.put(dr.sObjectType, label);
      }
    }
    return validSObjectMap;
  }

  @AuraEnabled
  public static List<SelectOpt> loadSObjectTypeOptions() {
    List<SelectOpt> options = new List<SelectOpt>();
    Map<String, String> sObjectMap = querySObjectTypesWithActiveDuplicateRules();
    for (String sObjectAPIName : sObjectMap.keySet()) {
      options.add(
        new SelectOpt(sObjectMap.get(sObjectAPIName), sObjectAPIName)
      );
    }
    options.sort();
    return options;
  }

  @AuraEnabled
  public static List<SelectOpt> loadDuplicateRuleOptions(String sObjectType) {
    List<DuplicateRule> duplicateRules = [
      SELECT Id, MasterLabel
      FROM DuplicateRule
      WHERE sobjectType = :sObjectType AND IsActive = true
      ORDER BY MasterLabel ASC
    ];
    List<SelectOpt> options = new List<SelectOpt>();
    for (DuplicateRule dr : duplicateRules) {
      options.add(new SelectOpt(dr.MasterLabel, dr.Id));
    }
    return options;
  }

  @AuraEnabled
  public static List<SelectOpt> loadJobMappingOptions(String sObjectType) {
    List<CAND_Duplicate_Job_Mapping__mdt> mappings = [
      SELECT Id, MasterLabel, DeveloperName
      FROM CAND_Duplicate_Job_Mapping__mdt
      WHERE SObject_Type__c = :sObjectType
      ORDER BY MasterLabel ASC
    ];
    List<SelectOpt> options = new List<SelectOpt>();
    for (CAND_Duplicate_Job_Mapping__mdt mapping : mappings) {
      options.add(new SelectOpt(mapping.MasterLabel, mapping.DeveloperName));
    }
    return options;
  }

  @AuraEnabled
  public static void createDuplicateJob(
    String sObjectType,
    String duplicateRuleId,
    String jobMappingName,
    Boolean sendResultEmail
  ) {
    DuplicateRule dr = [
      SELECT DeveloperName
      FROM DuplicateRule
      WHERE Id = :duplicateRuleId
    ];
    CAND_Duplicate_Job__c duplicateJob = new CAND_Duplicate_Job__c();
    duplicateJob.SObject_Type__c = sObjectType;
    duplicateJob.Duplicate_Rule_Id__c = duplicateRuleId;
    duplicateJob.Duplicate_Rule_API_Name__c = dr.DeveloperName;
    duplicateJob.Job_Mapping_Name__c = jobMappingName;
    insert duplicateJob;
    if (!Test.isRunningTest())
      Database.executeBatch(
        new CAND_DuplicateJob_RunBatchable(duplicateJob.Id, sendResultEmail),
        50
      );
  }
}