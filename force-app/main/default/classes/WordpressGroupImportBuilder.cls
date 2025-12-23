public without sharing class WordpressGroupImportBuilder extends WordpressImportBuilder {
  public WordpressGroupImportBuilder(Map<Id, sObject> recordMap, Map<Id, sObject> oldRecordMap) {
    super(recordMap, oldRecordMap, 'groups');
  }

  public override String getExternalIdFieldName() {
    return Account.WP_Unit_Id__c.getDescribe().getName();
  }

  public override String buildImportData() {
    Map<Id, Account> accountMap = (Map<Id, Account>) this.getRecordMap();
    Map<Id, Account> oldAccountMap = (Map<Id, Account>) this.getOldRecordMap();
    List<WordpressGroup> groupList = new List<WordpressGroup>();

    // List used in our WHERE clause for getting contacts.
    List<Id> bandDirectorContactIds = new List<Id>();
    for (Account acct : accountMap.values()) {
      if (acct.Band_Director__c != null && String.isNotBlank(acct.Band_Director__c)) {
        bandDirectorContactIds.add(acct.Band_Director__c);
      }
    }

    Map<Id, Contact> contacts = new Map<Id, Contact>(
      [SELECT Id, Name, Email FROM Contact WHERE Id IN :bandDirectorContactIds]
    );
    List<Account> groupAcctWithAcctRels = [
      SELECT
        Id,
        (
          SELECT
            Id,
            Account__c,
            Circuit_WP_Org_Id__c,
            Related_Account__c,
            Season__c,
            Wordpress_Id__c
          FROM Account_Relationships__r
          WHERE Type__c = 'Circuit'
        )
      FROM Account
      WHERE Id IN :accountMap.keySet()
    ];

    List<Account_Relationship__c> acctRels = new List<Account_Relationship__c>();
    for (Account groupAcct : groupAcctWithAcctRels) {
      if (
        groupAcct.Account_Relationships__r != null && !groupAcct.Account_Relationships__r.isEmpty()
      ) {
        acctRels.addAll(groupAcct.Account_Relationships__r);
      }
    }

    Id groupRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
      .get('Group')
      .getRecordTypeId();
    for (Account acc : accountMap.values()) {
      List<String> circuitOrgAffiliations = new List<String>();
      String circuitAffiliation = null;
      Account oldAcc = oldAccountMap != null ? oldAccountMap.get(acc.Id) : null;
      if (
        (oldAcc == null && acc.RecordTypeId == groupRecordTypeId) ||
        (oldAcc != null &&
        oldAcc.RecordTypeId == groupRecordTypeId &&
        (acc.Short_Name__c != oldAcc.Short_Name__c ||
        acc.BillingCity != oldAcc.BillingCity ||
        acc.BillingState != oldAcc.BillingState ||
        acc.BillingStreet != oldAcc.BillingStreet ||
        acc.BillingPostalCode != oldAcc.BillingPostalCode ||
        acc.BillingCountry != oldAcc.BillingCountry ||
        acc.Division_Class__c != oldAcc.Division_Class__c ||
        acc.Phone != oldAcc.Phone ||
        acc.Website != oldAcc.Website ||
        acc.Facebook_URL__c != oldAcc.Facebook_URL__c ||
        acc.Status__c != oldAcc.Status__c ||
        acc.Instagram_URL__c != oldAcc.Instagram_URL__c ||
        acc.International_Information__c != oldAcc.International_Information__c ||
        acc.Snapchat_Username__c != oldAcc.Snapchat_Username__c ||
        acc.Division_Subtype__c != oldAcc.Division_Subtype__c ||
        acc.Division_Type__c != oldAcc.Division_Type__c ||
        acc.School_District_Name__c != oldAcc.School_District_Name__c ||
        acc.Band_Director__c != oldAcc.Band_Director__c ||
        acc.School_City__c != oldAcc.School_City__c ||
        acc.School_State__c != oldAcc.School_State__c ||
        acc.School_Street__c != oldAcc.School_Street__c ||
        acc.School_Postal_Code__c != oldAcc.School_Postal_Code__c ||
        acc.School_Name__c != oldAcc.School_Name__c ||
        acc.Twitter_URL__c != oldAcc.Twitter_URL__c))
      ) {
        WordpressGroup wg = new WordpressGroup();
        wg.sf_id = acc.Id;
        wg.unitid = acc.WP_Unit_Id__c;
        wg.classname = acc.Division_Class__c;
        wg.fullname = acc.Short_Name__c;
        wg.city = acc.BillingCity;
        wg.state = acc.BillingState;
        wg.zip = acc.BillingPostalCode;
        wg.school_city = String.isNotBlank(acc.School_City__c) ? acc.School_City__c : '';
        wg.school_state = String.isNotBlank(acc.School_State__c) ? acc.School_State__c : '';
        wg.school_address = String.isNotBlank(acc.School_Street__c) ? acc.School_Street__c : '';
        wg.school_zip = String.isNotBlank(acc.School_Postal_Code__c)
          ? acc.School_Postal_Code__c
          : '';
        wg.school_name = String.isNotBlank(acc.School_Name__c) ? acc.School_Name__c : '';
        if (String.isNotBlank(acc.BillingCountry)) {
          wg.country = new WordpressCountries().getCountryCode(acc.BillingCountry);
        }
        wg.school_phone = String.isNotBlank(acc.School_Phone__c) ? acc.School_Phone__c : '';
        wg.website = acc.Website;
        wg.facebookaddress = acc.Facebook_URL__c;
        wg.status = acc.Status__c;
        wg.instagramhandle = acc.Instagram_URL__c;
        wg.internationalinformation = acc.International_Information__c;
        wg.snapchatusername = acc.Snapchat_Username__c;
        wg.subtype = acc.Division_Subtype__c;
        wg.twitteraddress = acc.Twitter_URL__c;
        wg.type = acc.Division_Type__c;
        wg.school_district_name = acc.School_District_Name__c;
        if (String.isNotBlank(acc.Band_Director__c)) {
          Contact c = contacts.get(acc.Band_Director__c);
          wg.school_bdn = c.Name;
          wg.school_bde = c.Email;
        }

        for (Account_Relationship__c acctRel : acctRels) {
          if (acc.Id == acctRel.Account__c) {
            circuitOrgAffiliations.add(acctRel.Circuit_WP_Org_Id__c);
          }
        }

        if (!circuitOrgAffiliations.isEmpty()) {
          // Set the circuit affiliation string to send back to Wordpress
          circuitAffiliation = String.join(circuitOrgAffiliations, ',');
          if (circuitOrgAffiliations.size() == 1) {
            circuitAffiliation += ',,';
          } else if (circuitOrgAffiliations.size() == 2) {
            circuitAffiliation += ',';
          }
          wg.circuit_affiliation = circuitAffiliation;
        }

        if (wg.fullname != null) {
          groupList.add(wg);
        }
      }
    }

    if (!groupList.isEmpty()) {
      return JSON.serialize(groupList);
    } else {
      return null;
    }
  }
}