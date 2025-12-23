public without sharing class WordpressOrgAffiliationList extends WordpressBaseList implements WordpressListModel {
  public WordpressPagination pagination;
  public List<WordpressOrgAffiliation> data;

  public override WordpressPagination getPagination() {
    return pagination;
  }

  public override void processExportRecords() {
    Set<String> wpOrgAffiliationIds = new Set<String>();
    List<String> orgWpIds = new List<String>();
    List<String> contactWpIds = new List<String>();
    Map<String, Account> orgAccountMap = new Map<String, Account>();
    Map<String, Contact> contactMap = new Map<String, Contact>();
    Map<String, npe5__Affiliation__c> orgAffiliationMap = new Map<String, npe5__Affiliation__c>();
    String orgRecordtypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
      .get('Organization')
      .getRecordTypeId();

    // Get the relevant Account and Contact Ids for our SOQL query
    for (WordpressOrgAffiliation woa : data) {
      orgWpIds.add(woa.organization_id);
      contactWpIds.add(woa.contactid);
      wpOrgAffiliationIds.add('Org_Affiliation_' + woa.id);
    }

    // Populate the orgAccountMap
    for (Account a : [
      SELECT Id, WP_Org_Id__c
      FROM Account
      WHERE RecordTypeId = :orgRecordTypeId AND Id IN :orgWpIds
    ]) {
      orgAccountMap.put(a.WP_Org_Id__c, a);
    }

    // Populate the contactMap
    for (Contact c : [
      SELECT Id, Wordpress_Id__c
      FROM Contact
      WHERE Wordpress_Id__c IN :contactWpIds
    ]) {
      contactMap.put(c.Wordpress_Id__c, c);
    }

    // Populate the orgAffiliationMap
    for (npe5__Affiliation__c orgAffiliation : [
      SELECT Id, Wordpress_Id__c
      FROM npe5__Affiliation__c
      WHERE Wordpress_Id__c IN :wpOrgAffiliationIds
    ]) {
      orgAffiliationMap.put(orgAffiliation.Wordpress_Id__c, orgAffiliation);
    }

    List<npe5__Affiliation__c> orgAffiliationsToInsert = new List<npe5__Affiliation__c>();
    Map<Id, npe5__Affiliation__c> orgAffiliationsToUpdate = new Map<Id, npe5__Affiliation__c>();

    for (WordpressOrgAffiliation woa : data) {
      npe5__Affiliation__c orgAffiliation = orgAffiliationMap.get(
        'Org_Affiliation_' + woa.id
      );
      if (orgAffiliation == null) {
        orgAffiliation = new npe5__Affiliation__c();
        orgAffiliationsToInsert.add(orgAffiliation);
      } else {
        orgAffiliationsToUpdate.put(orgAffiliation.Id, orgAffiliation);
      }

      orgAffiliation.npe5__Organization__c = orgAccountMap.get(
          woa.organization_id
        )
        .Id;
      orgAffiliation.npe5__Contact__c = contactMap.get(woa.contactid).Id;

      orgAffiliation.Last_Sync_Time__c = Datetime.now();

      // Do not try to insert Affiliations with missing required fields.
      if (
        orgAffiliation.Id == null &&
        (orgAffiliation.npe5__Organization__c == null ||
        orgAffiliation.npe5__Contact__c == null)
      ) {
        for (Integer i = 0; i < orgAffiliationsToInsert.size(); i++) {
          if (orgAffiliationsToInsert.get(i) == orgAffiliation) {
            orgAffiliationsToInsert.remove(i);
            break;
          }
        }
      }
    }

    if (!orgAffiliationsToInsert.isEmpty()) {
      insert orgAffiliationsToInsert;
    }
    if (!orgAffiliationsToUpdate.isEmpty()) {
      update orgAffiliationsToUpdate.values();
    }
  }
}