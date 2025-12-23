public without sharing class WordpressOrganizationImportBuilder extends WordpressImportBuilder {
  public WordpressOrganizationImportBuilder(
    Map<Id, sObject> recordMap,
    Map<Id, sObject> oldRecordMap
  ) {
    super(recordMap, oldRecordMap, 'organizations');
  }

  public override String getExternalIdFieldName() {
    return Account.WP_Org_Id__c.getDescribe().getName();
  }

  public override String buildImportData() {
    Map<Id, Account> accountMap = (Map<Id, Account>) this.getRecordMap();
    Map<Id, Account> oldAccountMap = (Map<Id, Account>) this.getOldRecordMap();

    Map<Id, Account> newVenueMap = getVenueAccounts(accountMap);
    Map<Id, Account> oldVenueMap = getVenueAccounts(oldAccountMap);

    if (newVenueMap != null && !newVenueMap.isEmpty()) {
      new WordpressFacilityImportBuilder(newVenueMap, oldVenueMap).run();
    }

    // A list of primary Contact Ids used to filter the Contact SOQL query.
    List<Id> primaryContactIds = new List<Id>();
    for (Account acct : accountMap.values()) {
      if (
        acct.npe01__One2OneContact__c != null && String.isNotBlank(acct.npe01__One2OneContact__c)
      ) {
        primaryContactIds.add(acct.npe01__One2OneContact__c);
      }
    }

    Map<Id, Contact> primaryContacts = new Map<Id, Contact>(
      [SELECT Id, Wordpress_Id__c FROM Contact WHERE Id IN :primaryContactIds]
    );

    List<WordpressOrganization> orgList = new List<WordpressOrganization>();

    Id orgRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
      .get('Organization')
      .getRecordTypeId();
    for (Account acc : accountMap.values()) {
      Account oldAcc = oldAccountMap != null ? oldAccountMap.get(acc.Id) : null;
      if (
        (oldAcc == null && acc.RecordTypeId == orgRecordTypeId && acc.Venue__c == false) ||
        (oldAcc != null && (acc.Venue__c == false || acc.Venue__c == null) &&
        oldAcc.RecordTypeId == orgRecordTypeId &&
        (acc.Name != oldAcc.Name ||
        acc.BillingCity != oldAcc.BillingCity ||
        acc.BillingState != oldAcc.BillingState ||
        acc.BillingPostalCode != oldAcc.BillingPostalCode ||
        acc.BillingCountry != oldAcc.BillingCountry ||
        acc.Website != oldAcc.Website ||
        acc.Notes__c != oldAcc.Notes__c ||
        acc.International_Information__c != oldAcc.International_Information__c ||
        acc.Advertiser__c != oldAcc.Advertiser__c ||
        acc.Marketing_Vendor__c != oldAcc.Marketing_Vendor__c ||
        acc.Judges_Association__c != oldAcc.Judges_Association__c ||
        acc.Supported_Divisions__c != oldAcc.Supported_Divisions__c ||
        acc.Email__c != oldAcc.Email__c ||
        acc.npe01__One2OneContact__c != oldAcc.npe01__One2OneContact__c ||
        acc.Status__c != oldAcc.Status__c ||
        acc.Circuit_Type__c != oldAcc.Circuit_Type__c))
      ) {
        WordpressOrganization wo = new WordpressOrganization();
        wo.sf_id = acc.Id;
        wo.organization_id = acc.WP_Org_Id__c;
        wo.organization_name = acc.Name;
        wo.organization_city = acc.BillingCity;
        wo.organization_state = acc.BillingState;
        wo.organization_zip = acc.BillingPostalCode;
        wo.organization_country = new WordpressCountries().getCountryCode(acc.BillingCountry);
        wo.organization_website = acc.Website;

        wo.organization_notes = acc.Notes__c;
        wo.organization_international = acc.International_Information__c;
        wo.organization_email = acc.Email__c;
        if (acc.Status__c == 'Active') {
          wo.organization_status = '1';
        } else if (acc.Status__c == 'Pending') {
          wo.organization_status = '2';
        } else {
          wo.organization_status = '3';
        }
        if (String.isNotBlank(acc.npe01__One2OneContact__c)) {
          wo.primary_contact_id = primaryContacts.get(acc.npe01__One2OneContact__c).Wordpress_Id__c;
        }
        if (acc.Advertiser__c != null && acc.Advertiser__c) {
          wo.organization_cat_name_advertiser = 'Advertisers';
        }
        if (acc.Marketing_Vendor__c != null && acc.Marketing_Vendor__c) {
          wo.organization_cat_name_marketing_vendor = 'Marketing Vendor';
        }
        if (acc.Judges_Association__c != null && acc.Judges_Association__c) {
          wo.organization_cat_name_judges_association = 'Judges Association';
        }
        if (
          String.isNotBlank(acc.Supported_Divisions__c) &&
          acc.Supported_Divisions__c.contains('Color Guard')
        ) {
          wo.organization_cat_name_color_guard = 'Color Guard';
        }
        if (
          String.isNotBlank(acc.Supported_Divisions__c) &&
          acc.Supported_Divisions__c.contains('Percussion')
        ) {
          wo.organization_cat_name_percussion = 'Percussion';
        }
        if (
          String.isNotBlank(acc.Supported_Divisions__c) &&
          acc.Supported_Divisions__c.contains('Winds')
        ) {
          wo.organization_cat_name_winds = 'Winds';
        }
        if (String.isNotBlank(acc.Circuit_Type__c) && acc.Circuit_Type__c == 'Circuit') {
          wo.organization_cat_name_circuit = 'Circuit';
        }
        if (
          String.isNotBlank(acc.Circuit_Type__c) && acc.Circuit_Type__c == 'International Circuit'
        ) {
          wo.organization_cat_name_international_circuit = 'International Circuit';
        }

        orgList.add(wo);
      }
    }

    if (!orgList.isEmpty()) {
      return JSON.serialize(orgList);
    } else {
      return null;
    }
  }

  private static Map<Id, Account> getVenueAccounts(Map<Id, Account> accts) {
    Map<Id, Account> venueAccts = new Map<Id, Account>();
    if (accts != null) {
      for (Account acct : accts.values()) {
        if (acct.Venue__c == true) {
          venueAccts.put(acct.Id, accts.get(acct.Id));
        }
      }
      return venueAccts;
    }

    return null;
  }
}