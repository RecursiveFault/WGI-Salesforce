public without sharing class WordpressOrganizationList extends WordpressBaseList implements WordpressListModel {
  public WordpressPagination pagination;
  public List<WordpressOrganization> data;

  public override WordpressPagination getPagination() {
    return pagination;
  }

  public override void processExportRecords() {
    // List of primary Contacts used to set lookups.
    List<Contact> primaryContacts = new List<Contact>();
    Set<String> wpOrgIds = new Set<String>();
    Set<String> primaryContactWpIds = new Set<String>();

    for (WordpressOrganization wo : data) {
      wpOrgIds.add(wo.organization_id);
      if (String.isNotBlank(wo.primary_contact_id)) {
        primaryContactWpIds.add(wo.primary_contact_id);
      }
    }

    if (!primaryContactWpIds.isEmpty()) {
      primaryContacts = [
        SELECT Id, Wordpress_Id__c
        FROM Contact
        WHERE Wordpress_Id__c IN :primaryContactWpIds
      ];
    }

    Map<String, Account> orgMap = new Map<String, Account>();
    for (Account org : [
      SELECT Id, WP_Org_Id__c
      FROM Account
      WHERE WP_Org_Id__c IN :wpOrgIds
    ]) {
      orgMap.put(org.WP_Org_Id__c, org);
    }

    List<Account> orgsToInsert = new List<Account>();
    Map<Id, Account> orgsToUpdate = new Map<Id, Account>();
    for (WordpressOrganization wo : data) {
      Account org = orgMap.get(wo.organization_id);
      if (org == null) {
        org = new Account();
        orgsToInsert.add(org);
      } else {
        orgsToUpdate.put(org.Id, org);
      }
      org.WP_Org_Id__c = wo.organization_id;
      org.Name = wo.organization_name;
      org.BillingCity = wo.organization_city;
      org.BillingState = wo.organization_state;
      org.BillingPostalCode = wo.organization_zip;
      org.BillingCountry = new WordpressCountries()
        .getCountryName(wo.organization_country);
      org.Website = wo.organization_website;
      org.Notes__c = wo.organization_notes;
      org.International_Information__c = wo.organization_international;
      org.Email__c = wo.organization_email;

      if (String.isNotBlank(wo.organization_status)) {
        if (wo.organization_status == '1') {
          org.Status__c = 'Active';
        } else if (wo.organization_status == '2') {
          org.Status__c = 'Pending';
        } else {
          org.Status__c = 'Inactive';
        }
      }

      // Populate the primary contact lookup
      if (String.isNotBlank(wo.primary_contact_id)) {
        Contact primaryContact = new Contact();
        for (Contact c : primaryContacts) {
          if (c.Wordpress_Id__c == wo.primary_contact_id) {
            primaryContact = c;
          }
        }

        if (
          primaryContact.Id != null &&
          primaryContact.Wordpress_Id__c == wo.primary_contact_id
        ) {
          org.npe01__One2OneContact__c = primaryContact.Id;
        }
      }

      // Blank of falsify these fields and update them with the most up-to-date
      // data from Wordpress.
      org.Supported_Divisions__c = '';
      org.Advertiser__c = false;
      org.Judges_Association__c = false;
      org.Marketing_Vendor__c = false;
      org.Circuit_Type__c = '';

      if (
        String.isNotBlank(wo.organization_cat_name) &&
        wo.organization_cat_name.contains(';')
      ) {
        List<String> catNames = wo.organization_cat_name.split(';');
        for (String catName : catNames) {
          if (catName == 'Color Guard') {
            if (String.isBlank(org.Supported_Divisions__c)) {
              org.Supported_Divisions__c = 'Color Guard';
            } else if (!org.Supported_Divisions__c.contains('Color Guard')) {
              org.Supported_Divisions__c += ';Color Guard';
            }
          } else if (catName == 'Percussion') {
            if (String.isBlank(org.Supported_Divisions__c)) {
              org.Supported_Divisions__c = 'Percussion';
            } else if (!org.Supported_Divisions__c.contains('Percussion')) {
              org.Supported_Divisions__c += ';Percussion';
            }
          } else if (catName == 'Winds') {
            if (String.isBlank(org.Supported_Divisions__c)) {
              org.Supported_Divisions__c = 'Winds';
            } else if (!org.Supported_Divisions__c.contains('Winds')) {
              org.Supported_Divisions__c += ';Winds';
            }
          } else if (catName.contains('Advertiser')) {
            org.Advertiser__c = true;
          } else if (catName.contains('Judges Association')) {
            org.Judges_Association__c = true;
          } else if (catName == 'International Circuit') {
            org.Circuit_Type__c = catName;
          } else if (catName == 'Circuit') {
            org.Circuit_Type__c = catName;
          } else if (
            catName.contains('Marketing') || catName.contains('Vendor')
          ) {
            org.Marketing_Vendor__c = true;
          }
        }
      } else if (String.isNotBlank(wo.organization_cat_name)) {
        if (wo.organization_cat_name == 'Color Guard') {
          org.Supported_Divisions__c = wo.organization_cat_name;
        } else if (wo.organization_cat_name == 'Percussion') {
          org.Supported_Divisions__c = wo.organization_cat_name;
        } else if (wo.organization_cat_name == 'Winds') {
          org.Supported_Divisions__c = wo.organization_cat_name;
        } else if (wo.organization_cat_name.contains('Advertiser')) {
          org.Advertiser__c = true;
        } else if (wo.organization_cat_name.contains('Judges Association')) {
          org.Judges_Association__c = true;
        } else if (wo.organization_cat_name == 'International Circuit') {
          org.Circuit_Type__c = wo.organization_cat_name;
        } else if (wo.organization_cat_name == 'Circuit') {
          org.Circuit_Type__c = wo.organization_cat_name;
        } else if (
          wo.organization_cat_name.contains('Marketing') ||
          wo.organization_cat_name.contains('Vendor')
        ) {
          org.Marketing_Vendor__c = true;
        }
      }
      org.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
        .get('Organization')
        .getRecordTypeId();
      org.Last_Sync_Time__c = Datetime.now();
    }
    if (!orgsToInsert.isEmpty()) {
      insert orgsToInsert;
    }
    if (!orgsToUpdate.isEmpty()) {
      update orgsToUpdate.values();
    }
  }
}