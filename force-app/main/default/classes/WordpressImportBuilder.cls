public abstract class WordpressImportBuilder {
  private Map<Id, SObject> originalRecordMap;
  private Map<Id, SObject> originalOldRecordMap;
  protected Map<Id, SObject> recordMap;
  protected Map<Id, SObject> oldRecordMap;
  protected String objectEndpoint;

  public WordpressImportBuilder(
    Map<Id, SObject> recordMap,
    Map<Id, SObject> oldRecordMap,
    String objectEndpoint
  ) {
    this.originalRecordMap = recordMap;
    this.originalOldRecordMap = oldRecordMap;
    this.objectEndpoint = objectEndpoint;
    setRecordMaps();
  }

  public Map<Id, SObject> getRecordMap() {
    return this.recordMap;
  }

  public Map<Id, SObject> getOldRecordMap() {
    return this.oldRecordMap;
  }

  public abstract String buildImportData();
  public abstract String getExternalIdFieldName();

  private void setRecordMaps() {
    String sObjectName = this.originalRecordMap.values()[0]
      .Id.getSObjectType()
      .getDescribe()
      .getName();
    Type mapClassType = Type.forName('Map<Id, ' + sObjectName + '>');

    this.recordMap = (Map<Id, sObject>) mapClassType.newInstance();
    this.oldRecordMap = (Map<Id, sObject>) mapClassType.newInstance();

    for (SObject sObj : this.originalRecordMap.values()) {
      SObject oldSObj = this.originalOldRecordMap != null
        ? this.originalOldRecordMap.get(sObj.Id)
        : null;

      // TODO: Figure out how to use Force Sync in this class to sync IMCs
      Boolean forceSync = WordpressUtilities.hasSObjectField('Force_Sync__c', sObj);

      if (
        !WordpressIntegration.exportProcessorRunning &&
        ((oldSObj == null && sObj.get('Last_Sync_Time__c') == null) ||
        (oldSObj != null &&
        oldSObj.get('Last_Sync_Time__c') == sObj.get('Last_Sync_Time__c')))
      ) {
        if (oldSObj != null) {
          this.oldRecordMap.put(oldSObj.Id, oldSObj);
        }
        this.recordMap.put(sObj.Id, sObj);
      }
    }
  }

  public void run() {
    if (!this.recordMap.isEmpty()) {
      Wordpress_Import__c wordpressImport = new Wordpress_Import__c();
      wordpressImport.Status__c = 'Pending';
      wordpressImport.Endpoint__c = this.objectEndpoint;
      wordpressImport.Data__c = buildImportData();
      wordpressImport.External_Id_Field_Name__c = getExternalIdFieldName();

      if (wordpressImport.Data__c != null) {
        insert wordpressImport;
      }
    }
  }
}