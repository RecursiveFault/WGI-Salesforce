global class CAND_DuplicateJob_RunBatchable implements Database.Batchable<sObject>, Database.Stateful {
  private Id duplicateJobId;
  private CAND_Duplicate_Job__c duplicateJob;
  private CAND_Duplicate_Job_Mapping__mdt duplicateJobMapping;
  private Boolean sendResultEmail;
  private Integer totalDuplicateRecordSets;
  private Integer totalDuplicateRecordItems;
  private Integer totalRecordsScanned;
  private Map<String, Boolean> existingDuplicateSetsMap;

  global CAND_DuplicateJob_RunBatchable(
    Id duplicateJobId,
    Boolean sendResultEmail
  ) {
    if (String.isEmpty(duplicateJobId)) {
      // throw exception
    }
    this.duplicateJobId = duplicateJobId;
    this.duplicateJob = queryDuplicateJob(duplicateJobId);
    if (duplicateJob == null) {
      // throw exception
    }
    if (String.isNotEmpty(this.duplicateJob.Job_Mapping_Name__c)) {
      this.duplicateJobMapping = queryMapping(
        this.duplicateJob.Job_Mapping_Name__c
      );
      validateJobFieldMappings(this.duplicateJobMapping);
    }
    this.sendResultEmail = sendResultEmail != null ? sendResultEmail : false;
    this.totalDuplicateRecordSets = 0;
    this.totalDuplicateRecordItems = 0;
    this.totalRecordsScanned = 0;
    this.existingDuplicateSetsMap = new Map<String, Boolean>();
  }

  private CAND_Duplicate_Job__c queryDuplicateJob(Id duplicateJobId) {
    return [
      SELECT
        Id,
        Duplicate_Rule_API_Name__c,
        Duplicate_Rule_Id__c,
        Job_Mapping_Name__c,
        SObject_Type__c
      FROM CAND_Duplicate_Job__c
      WHERE Id = :duplicateJobId
    ];
  }

  private CAND_Duplicate_Job_Mapping__mdt queryMapping(String jobMappingName) {
    return [
      SELECT
        Id,
        SObject_Type__c,
        (
          SELECT Duplicate_Record_Item_Field__c, SObject_Field_Name__c
          FROM Duplicate_Job_Field_Mappings__r
        )
      FROM CAND_Duplicate_Job_Mapping__mdt
      WHERE DeveloperName = :jobMappingName
    ];
  }

  private void validateJobFieldMappings(
    CAND_Duplicate_Job_Mapping__mdt jobMapping
  ) {
    for (
      CAND_Duplicate_Job_Field_Mapping__mdt fieldMapping : jobMapping.Duplicate_Job_Field_Mappings__r
    ) {
      if (
        !CAND_DuplicateJob_Util.validateFieldChainExists(
          jobMapping.SObject_Type__c,
          fieldMapping.SObject_Field_Name__c
        )
      ) {
        throw new CAND_DuplicateJob_Exception(
          'The merge field ' +
          fieldMapping.SObject_Field_Name__c +
          ' is not a valid field or relationship field on the ' +
          jobMapping.SObject_Type__c +
          ' object.'
        );
      }
      if (
        !CAND_DuplicateJob_Util.validateFieldChainExists(
          'DuplicateRecordItem',
          fieldMapping.Duplicate_Record_Item_Field__c
        )
      ) {
        throw new CAND_DuplicateJob_Exception(
          'The field ' +
          fieldMapping.Duplicate_Record_Item_Field__c +
          ' is not a valid field on the DuplicateRecordItem object.'
        );
      }
    }
  }

  private Map<Id, sObject> querySObjectFieldMappingMap(
    String sObjectType,
    Set<Id> sObjectIds,
    CAND_Duplicate_Job_Mapping__mdt jobMapping
  ) {
    Set<String> sObjectFieldNames = new Set<String>{'Id'};
    for (
      CAND_Duplicate_Job_Field_Mapping__mdt fieldMapping : jobMapping.Duplicate_Job_Field_Mappings__r
    ) {
      sObjectFieldNames.add(fieldMapping.SObject_Field_Name__c);
    }
    return new Map<Id, sObject>(
      Database.query(
        'SELECT ' +
        String.join(new List<String>(sObjectFieldNames), ',') +
        ' FROM ' +
        sObjectType +
        ' WHERE Id IN :sObjectIds'
      )
    );
  }

  private void mapDuplicateRecordItem(
    DuplicateRecordItem dri,
    sObject sObj,
    CAND_Duplicate_Job_Mapping__mdt jobMapping
  ) {
    for (
      CAND_Duplicate_Job_Field_Mapping__mdt fieldMapping : jobMapping.Duplicate_Job_Field_Mappings__r
    ) {
      Object fieldValue = sObj.get(fieldMapping.SObject_Field_Name__c);
      if (fieldValue != null) {
        dri.put(fieldMapping.Duplicate_Record_Item_Field__c, fieldValue);
      }
    }
  }

  global Database.QueryLocator start(Database.BatchableContext bc) {
    this.duplicateJob.Status__c = 'In Progress';
    this.duplicateJob.Start_Date_Time__c = Datetime.now();
    update this.duplicateJob;

    String query = 'SELECT Id FROM ' + duplicateJob.SObject_Type__c;
    if (duplicateJob.SObject_Type__c == 'Lead') {
      query += ' WHERE IsConverted = false';
    }
    return Database.getQueryLocator(query);
  }

  global void execute(Database.BatchableContext bc, List<sObject> sObjects) {
    List<Id> sobjIds = new List<Id>();
    for (sObject sobj : sObjects) {
      sobjIds.add(sobj.Id);
    }

    Set<Id> duplicateRecordItemSObjectIds = new Set<Id>();
    Map<Id, DuplicateRecordSet> sObjectIdToDuplicateRecordSetMap = new Map<Id, DuplicateRecordSet>();
    Map<Id, List<DuplicateRecordItem>> sObjectIdToDuplicateRecordItemsMap = new Map<Id, List<DuplicateRecordItem>>();
    List<DuplicateRecordSet> duplicateRecordSetsToCreate = new List<DuplicateRecordSet>();
    List<DuplicateRecordItem> duplicateRecordItemsToCreate = new List<DuplicateRecordItem>();

    List<Datacloud.FindDuplicatesResult> findDupeResults = Datacloud.FindDuplicatesByIds.findDuplicatesByIds(
      sobjIds
    );
    for (Integer i = 0; i < findDupeResults.size(); i++) {
      Id sobjId = sobjIds[i];
      for (
        Datacloud.DuplicateResult dupeResult : findDupeResults[i]
          .getDuplicateResults()
      ) {
        if (
          dupeResult.getDuplicateRule() ==
          this.duplicateJob.Duplicate_Rule_API_Name__c
        ) {
          DuplicateRecordSet drs = new DuplicateRecordSet();
          drs.DuplicateRuleId = this.duplicateJob.Duplicate_Rule_Id__c;
          drs.Duplicate_Job__c = this.duplicateJob.Id;
          sObjectIdToDuplicateRecordSetMap.put(sobjId, drs);
          List<DuplicateRecordItem> duplicateRecordItems = new List<DuplicateRecordItem>();
          List<String> duplicateRecordIds = new List<String>();
          for (
            Datacloud.MatchResult matchResult : dupeResult.getMatchResults()
          ) {
            for (
              Datacloud.MatchRecord matchRecord : matchResult.getMatchRecords()
            ) {
              duplicateRecordItems.add(
                new DuplicateRecordItem(RecordId = matchRecord.getRecord().Id)
              );
              duplicateRecordIds.add(matchRecord.getRecord().Id);
              duplicateRecordItemSObjectIds.add(matchRecord.getRecord().Id);
            }
          }
          if (!duplicateRecordItems.isEmpty()) {
            duplicateRecordItems.add(
              new DuplicateRecordItem(RecordId = sobjId)
            );
            duplicateRecordIds.add(sobjId);
            duplicateRecordItemSObjectIds.add(sobjId);
            duplicateRecordIds.sort();
            String idsKey = String.join(duplicateRecordIds, '_');
            if (!existingDuplicateSetsMap.containsKey(idsKey)) {
              existingDuplicateSetsMap.put(idsKey, false);
            }
          }
          sObjectIdToDuplicateRecordItemsMap.put(sobjId, duplicateRecordItems);
        }
      }
    }

    for (Id sObjId : sObjectIdToDuplicateRecordSetMap.keySet()) {
      List<DuplicateRecordItem> duplicateRecordItems = sObjectIdToDuplicateRecordItemsMap.get(
        sObjId
      );
      if (!duplicateRecordItems.isEmpty()) {
        List<String> duplicateRecordIds = new List<String>();
        for (DuplicateRecordItem dri : duplicateRecordItems) {
          duplicateRecordIds.add(dri.RecordId);
        }
        duplicateRecordIds.sort();
        String idsKey = String.join(duplicateRecordIds, '_');
        if (existingDuplicateSetsMap.get(idsKey) == false) {
          duplicateRecordSetsToCreate.add(
            sObjectIdToDuplicateRecordSetMap.get(sObjId)
          );
          existingDuplicateSetsMap.put(idsKey, true);
        }
      }
    }
    insert duplicateRecordSetsToCreate;

    // Query for all sobjects with field mappings
    Map<Id, sObject> sObjectFieldMappingMap;
    if (this.duplicateJobMapping != null) {
      sObjectFieldMappingMap = this
        .querySObjectFieldMappingMap(
          this.duplicateJob.SObject_Type__c,
          duplicateRecordItemSObjectIds,
          this.duplicateJobMapping
        );
    }

    for (Id sObjId : sObjectIdToDuplicateRecordSetMap.keySet()) {
      DuplicateRecordSet drs = sObjectIdToDuplicateRecordSetMap.get(sObjId);
      List<DuplicateRecordItem> duplicateRecordItems = sObjectIdToDuplicateRecordItemsMap.get(
        sObjId
      );
      if (drs.Id != null && !duplicateRecordItems.isEmpty()) {
        for (DuplicateRecordItem dri : duplicateRecordItems) {
          dri.DuplicateRecordSetId = drs.Id;
          if (sObjectFieldMappingMap != null) {
            this
              .mapDuplicateRecordItem(
                dri,
                sObjectFieldMappingMap.get(dri.RecordId),
                this.duplicateJobMapping
              );
          }
          duplicateRecordItemsToCreate.add(dri);
        }
      }
    }
    insert duplicateRecordItemsToCreate;

    this.totalRecordsScanned += sObjects.size();
    this.totalDuplicateRecordSets += duplicateRecordSetsToCreate.size();
    this.totalDuplicateRecordItems += duplicateRecordItemsToCreate.size();
  }

  global void finish(Database.BatchableContext bc) {
    this.duplicateJob.Status__c = 'Completed';
    this.duplicateJob.End_Date_Time__c = Datetime.now();
    this.duplicateJob.Number_of_Duplicate_Record_Sets__c = this
      .totalDuplicateRecordSets;
    this.duplicateJob.Number_of_Duplicate_Record_Items__c = this
      .totalDuplicateRecordItems;
    this.duplicateJob.Number_of_Records_Scanned__c = this.totalRecordsScanned;
    update this.duplicateJob;

    if (this.sendResultEmail) {
      Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
      mail.setToAddresses(new List<String>{UserInfo.getUserEmail()});
      mail.setSubject('Duplicate Job Completed');
      String body = 'Your duplicate job has completed.\r\n';
      body += 'Click the link below to view the results.\r\n';
      body +=
        URL.getSalesforceBaseUrl().toExternalForm() +
        '/' +
        this.duplicateJob.Id;
      mail.setPlainTextBody(body);
      if (!Test.isRunningTest())
        Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{mail});
    }
  }
}