public with sharing class WordpressGroupAffiliationImportBuilder extends WordpressImportBuilder {
  public WordpressGroupAffiliationImportBuilder(
    Map<Id, sObject> recordMap,
    Map<Id, sObject> oldRecordMap
  ) {
    super(recordMap, oldRecordMap, 'group-to-contact');
  }

  public override String getExternalIdFieldName() {
    return npe5__Affiliation__c.Wordpress_Id__c.getDescribe().getName();
  }

  public override String buildImportData() {
    Map<Id, npe5__Affiliation__c> groupAffiliationMap = (Map<Id, npe5__Affiliation__c>) this.getRecordMap();
    Map<Id, npe5__Affiliation__c> oldGroupAffiliationMap = (Map<Id, npe5__Affiliation__c>) this.getOldRecordMap();
    List<WordpressGroupAffiliation> groupAffiliationList = new List<WordpressGroupAffiliation>();
    Id groupRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
      .get('Group')
      .getRecordTypeId();

    Map<Id, Account> groupAcctMap = new Map<Id, Account>(
      [
        SELECT Id, WP_Unit_Id__c
        FROM Account
        WHERE RecordTypeId = :groupRecordTypeId
      ]
    );

    Map<Id, Contact> contactMap = new Map<Id, Contact>(
      [SELECT Id, Wordpress_Id__c FROM Contact]
    );

    for (npe5__Affiliation__c groupAffiliation : groupAffiliationMap.values()) {
      npe5__Affiliation__c oldGroupAffiliation = oldGroupAffiliationMap != null
        ? oldGroupAffiliationMap.get(groupAffiliation.Id)
        : null;
      if (
        oldGroupAffiliation == null ||
        groupAffiliation.npe5__Organization__c !=
        oldGroupAffiliation.npe5__Organization__c ||
        groupAffiliation.npe5__Contact__c !=
        oldGroupAffiliation.npe5__Contact__c ||
        groupAffiliation.Role_Type__c != oldGroupAffiliation.Role_Type__c ||
        oldGroupAffiliation.npe5__Primary__c !=
        groupAffiliation.npe5__Primary__c
      ) {
        WordpressGroupAffiliation wga = new WordpressGroupAffiliation();
        wga.sf_id = groupAffiliation.Id;
        if (groupAffiliation.WP_Id__c != null) {
          wga.id = groupAffiliation.WP_Id__c;
        } else if (
          groupAffiliation.Wordpress_Id__c != null &&
          groupAffiliation.Wordpress_Id__c.contains('Group_Affiliation_')
        ) {
          wga.id = groupAffiliation.Wordpress_Id__c.replace(
            'Group_Affiliation_',
            ''
          );
        } else if (groupAffiliation.Wordpress_Id__c != null) {
          wga.id = groupAffiliation.Wordpress_Id__c;
        }
        wga.unitid = groupAcctMap.get(groupAffiliation.npe5__Organization__c)
          .WP_Unit_Id__c;
        wga.contactid = contactMap.get(groupAffiliation.npe5__Contact__c)
          .Wordpress_Id__c;

        if (
          groupAffiliation.npe5__Primary__c != null &&
          groupAffiliation.npe5__Primary__c
        ) {
          wga.contact_type = 'Primary';
        } else {
          wga.contact_type = groupAffiliation.Role_Type__c;
        }

        groupAffiliationList.add(wga);
      }
    }

    if (!groupAffiliationList.isEmpty()) {
      return JSON.serialize(groupAffiliationList);
    } else {
      return null;
    }
  }
}