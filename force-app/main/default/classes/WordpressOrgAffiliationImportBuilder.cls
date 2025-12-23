public with sharing class WordpressOrgAffiliationImportBuilder extends WordpressImportBuilder {
  public WordpressOrgAffiliationImportBuilder(
    Map<Id, sObject> recordMap,
    Map<Id, sObject> oldRecordMap
  ) {
    super(recordMap, oldRecordMap, 'organization-to-contact');
  }

  public override String getExternalIdFieldName() {
    return npe5__Affiliation__c.Wordpress_Id__c.getDescribe().getName();
  }

  public override String buildImportData() {
    Map<Id, npe5__Affiliation__c> orgAffiliationMap = (Map<Id, npe5__Affiliation__c>) this.getRecordMap();
    Map<Id, npe5__Affiliation__c> oldOrgAffiliationMap = (Map<Id, npe5__Affiliation__c>) this.getOldRecordMap();
    List<WordpressOrgAffiliation> orgAffiliationList = new List<WordpressOrgAffiliation>();
    Id orgRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
      .get('Organization')
      .getRecordTypeId();

    Map<Id, Account> orgAcctMap = new Map<Id, Account>(
      [
        SELECT Id, WP_Org_Id__c
        FROM Account
        WHERE RecordTypeId = :orgRecordTypeId
      ]
    );

    Map<Id, Contact> contactMap = new Map<Id, Contact>(
      [SELECT Id, Wordpress_Id__c FROM Contact]
    );

    for (npe5__Affiliation__c orgAffiliation : orgAffiliationMap.values()) {
      npe5__Affiliation__c oldOrgAffiliation = oldOrgAffiliationMap != null
        ? oldOrgAffiliationMap.get(orgAffiliation.Id)
        : null;
      if (
        oldOrgAffiliation == null ||
        orgAffiliation.npe5__Organization__c !=
        oldOrgAffiliation.npe5__Organization__c ||
        orgAffiliation.npe5__Contact__c != oldOrgAffiliation.npe5__Contact__c
      ) {
        WordpressOrgAffiliation woa = new WordpressOrgAffiliation();
        woa.organization_id = orgAcctMap.get(
            orgAffiliation.npe5__Organization__c
          )
          .WP_Org_Id__c;
        woa.contactid = contactMap.get(orgAffiliation.npe5__Contact__c)
          .Wordpress_Id__c;
        orgAffiliationList.add(woa);
      }
    }

    if (!orgAffiliationList.isEmpty()) {
      return JSON.serialize(orgAffiliationList);
    } else {
      return null;
    }
  }
}