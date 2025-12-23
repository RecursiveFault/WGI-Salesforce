public without sharing class WordpressFacilityImportBuilder extends WordpressImportBuilder {
  public WordpressFacilityImportBuilder(Map<Id, sObject> recordMap, Map<Id, sObject> oldRecordMap) {
    super(recordMap, oldRecordMap, 'venues');
  }

  public override String getExternalIdFieldName() {
    return Account.WP_Org_Id__c.getDescribe().getName();
  }

  public override String buildImportData() {
    Map<Id, Account> accountMap = (Map<Id, Account>) this.getRecordMap();
    Map<Id, Account> oldAccountMap = (Map<Id, Account>) this.getOldRecordMap();

    List<WordpressFacility> venueList = new List<WordpressFacility>();

    Id orgRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
      .get('Organization')
      .getRecordTypeId();

    for (Account acc : accountMap.values()) {
      Account oldAcc = oldAccountMap != null ? oldAccountMap.get(acc.Id) : null;
      if (
        (oldAcc == null && acc.RecordTypeId == orgRecordTypeId) ||
        (oldAcc != null &&
        oldAcc.RecordTypeId == orgRecordTypeId &&
        (acc.Name != oldAcc.Name ||
        acc.BillingStreet != oldAcc.BillingStreet ||
        acc.BillingCity != oldAcc.BillingCity ||
        acc.BillingState != oldAcc.BillingState ||
        acc.BillingPostalCode != oldAcc.BillingPostalCode ||
        acc.BillingCountry != oldAcc.BillingCountry ||
        acc.Notes__c != oldAcc.Notes__c))
      ) {
        WordpressFacility wf = new WordpressFacility();
        wf.sf_id = acc.Id;
        wf.fid = acc.WP_Org_Id__c;
        wf.facility_sitename = acc.Name;
        wf.facility_address = acc.BillingStreet;
        wf.facility_city = acc.BillingCity;
        wf.facility_state = acc.BillingState;
        wf.facility_zip = acc.BillingPostalCode;
        wf.facility_country = new WordpressCountries().getCountryCode(acc.BillingCountry);
        wf.international_einfo = acc.Notes__c;
        venueList.add(wf);
      }
    }

    if (!venueList.isEmpty()) {
      return JSON.serialize(venueList);
    } else {
      return null;
    }
  }
}