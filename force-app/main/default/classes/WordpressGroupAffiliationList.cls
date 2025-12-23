public without sharing class WordpressGroupAffiliationList extends WordpressBaseList implements WordpressListModel {
  public WordpressPagination pagination;
  public List<WordpressGroupAffiliation> data;

  public override WordpressPagination getPagination() {
    return pagination;
  }

  public override void processExportRecords() {
    Set<String> wpGroupAffiliationIds = new Set<String>();
    List<String> groupWpIds = new List<String>();
    List<String> contactWpIds = new List<String>();
    Map<String, Account> groupAccountMap = new Map<String, Account>();
    Map<String, Contact> contactMap = new Map<String, Contact>();
    Map<String, npe5__Affiliation__c> groupAffiliationMap = new Map<String, npe5__Affiliation__c>();
    String groupRecordtypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
      .get('Group')
      .getRecordTypeId();

    // Get the relevant Account and Contact Ids for our SOQL query
    for (WordpressGroupAffiliation wga : data) {
      groupWpIds.add(wga.unitid);
      contactWpIds.add(wga.contactid);
      wpGroupAffiliationIds.add('Group_Affiliation_' + wga.id);
    }

    // Populate the groupAccountMap
    for (Account a : [
      SELECT Id, WP_Unit_Id__c
      FROM Account
      WHERE RecordTypeId = :groupRecordTypeId AND Id IN :groupWpIds
    ]) {
      groupAccountMap.put(a.WP_Unit_Id__c, a);
    }

    // Populate the contactMap
    for (Contact c : [
      SELECT Id, Wordpress_Id__c
      FROM Contact
      WHERE Wordpress_Id__c IN :contactWpIds
    ]) {
      contactMap.put(c.Wordpress_Id__c, c);
    }

    // Populate the groupAffiliationMap
    for (npe5__Affiliation__c groupAffiliation : [
      SELECT Id, Wordpress_Id__c
      FROM npe5__Affiliation__c
      WHERE Wordpress_Id__c IN :wpGroupAffiliationIds
    ]) {
      groupAffiliationMap.put(
        groupAffiliation.Wordpress_Id__c,
        groupAffiliation
      );
    }

    List<npe5__Affiliation__c> groupAffiliationsToInsert = new List<npe5__Affiliation__c>();
    Map<Id, npe5__Affiliation__c> groupAffiliationsToUpdate = new Map<Id, npe5__Affiliation__c>();

    for (WordpressGroupAffiliation wga : data) {
      npe5__Affiliation__c groupAffiliation = null;
      groupAffiliation = groupAffiliationMap.get('Group_Affiliation_' + wga.id);

      // Check if the group affiliation exists in the map without the prefix
      if (groupAffiliation == null) {
        groupAffiliation = groupAffiliationMap.get(wga.id);
      }

      if (groupAffiliation == null) {
        groupAffiliation = new npe5__Affiliation__c();
        groupAffiliationsToInsert.add(groupAffiliation);
      } else {
        groupAffiliationsToUpdate.put(groupAffiliation.Id, groupAffiliation);
      }

      groupAffiliation.npe5__Organization__c = groupAccountMap.get(wga.unitid)
        .Id;
      groupAffiliation.npe5__Contact__c = contactMap.get(wga.contactid).Id;
      if (wga.contact_type.containsIgnoreCase('Graphic')) {
        groupAffiliation.Role_Type__c = 'Graphics Contact';
      }

      if (
        groupAffiliation.Wordpress_Id__c == null &&
        groupAffiliation.Wordpress_Id__c.contains('Group_Affiliation_')
      ) {
        groupAffiliation.Wordpress_Id__c = 'Group_Affiliation_' + wga.id;
      } else if (groupAffiliation.Wordpress_Id__c == null) {
        groupAffiliation.Wordpress_Id__c = wga.id;
      }

      groupAffiliation.WP_Id__c = wga.id;
      groupAffiliation.Last_Sync_Time__c = Datetime.now();

      // Do not try to insert Affiliations with missing required fields.
      if (
        groupAffiliation.Id == null &&
        (groupAffiliation.npe5__Organization__c == null ||
        groupAffiliation.npe5__Contact__c == null)
      ) {
        for (Integer i = 0; i < groupAffiliationsToInsert.size(); i++) {
          if (groupAffiliationsToInsert.get(i) == groupAffiliation) {
            groupAffiliationsToInsert.remove(i);
            break;
          }
        }
      }
    }

    if (!groupAffiliationsToInsert.isEmpty()) {
      insert groupAffiliationsToInsert;
    }
    if (!groupAffiliationsToUpdate.isEmpty()) {
      update groupAffiliationsToUpdate.values();
    }
  }
}