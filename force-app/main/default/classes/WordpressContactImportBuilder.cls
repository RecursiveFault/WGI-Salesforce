public without sharing class WordpressContactImportBuilder extends WordpressImportBuilder {
  public WordpressContactImportBuilder(Map<Id, sObject> recordMap, Map<Id, sObject> oldRecordMap) {
    super(recordMap, oldRecordMap, 'contacts');
  }

  public override String getExternalIdFieldName() {
    return Contact.Wordpress_Id__c.getDescribe().getName();
  }

  // TODO: There is an issue when syncing Contacts from SF to WP when a Contact is created without and email address and then updated to have one. This will end up sending two of the same Contact to sync with WP.
  public override String buildImportData() {
    Map<Id, Contact> contactMap = (Map<Id, Contact>) this.getRecordMap();
    Map<Id, Contact> oldContactMap = (Map<Id, Contact>) this.getOldRecordMap();

    List<WordpressContact> contactList = new List<WordpressContact>();
    List<Contact> contactsToUpdate = new List<Contact>();
    Set<Id> contactIdsToUpdate = new Set<Id>();

    // TODO: When a user updates the Contact's preferred email address, this seems to cause two import records to be created but this should not happen. Figure out how to only create only one import to sync.
    for (Contact contact : contactMap.values()) {
      Contact oldContact = oldContactMap != null ? oldContactMap.get(contact.Id) : null;
      if (
        oldContact == null ||
        contact.Force_Sync__c == true ||
        ((contact.FirstName != oldContact.FirstName ||
        contact.Birthdate != oldContact.Birthdate ||
        contact.Emergency_Contact_Relationship__c != oldContact.Emergency_Contact_Relationship__c ||
        contact.Fax != oldContact.Fax ||
        contact.Gender__c != oldContact.Gender__c ||
        contact.LastName != oldContact.LastName ||
        contact.MailingCity != oldContact.MailingCity ||
        contact.MailingCountry != oldContact.MailingCountry ||
        contact.MailingPostalCode != oldContact.MailingPostalCode ||
        contact.MailingState != oldContact.MailingState ||
        contact.MailingStreet != oldContact.MailingStreet ||
        contact.MiddleName != oldContact.MiddleName ||
        contact.MobilePhone != oldContact.MobilePhone ||
        contact.npe01__AlternateEmail__c != oldContact.npe01__AlternateEmail__c ||
        contact.npe01__HomeEmail__c != oldContact.npe01__HomeEmail__c ||
        contact.OtherPhone != oldContact.OtherPhone ||
        contact.Emergency_Contact_Phone_Number__c != oldContact.Emergency_Contact_Phone_Number__c ||
        contact.Emergency_Contact_Name__c != oldContact.Emergency_Contact_Name__c ||
        contact.WGI_Judge_Status__c != oldContact.WGI_Judge_Status__c ||
        contact.Circuit_Judge_Status__c != oldContact.Circuit_Judge_Status__c ||
        contact.Judge_Bio__c != oldContact.Judge_Bio__c ||
        contact.TSA_Precheck_Number__c != oldContact.TSA_Precheck_Number__c ||
        contact.Judge_Colorguard__c != oldContact.Judge_Colorguard__c ||
        contact.Judge_Percussion__c != oldContact.Judge_Percussion__c ||
        contact.Judge_Winds__c != oldContact.Judge_Winds__c ||
        contact.Circuit_Colorguard__c != oldContact.Circuit_Colorguard__c ||
        contact.Circuit_Percussion__c != oldContact.Circuit_Percussion__c ||
        contact.Circuit_Winds__c != oldContact.Circuit_Winds__c ||
        contact.Announcer__c != oldContact.Announcer__c ||
        contact.CG_Event_Partner__c != oldContact.CG_Event_Partner__c ||
        contact.CG_Steering_Committee__c != oldContact.CG_Steering_Committee__c ||
        contact.Contest_Administrator__c != oldContact.Contest_Administrator__c ||
        contact.Tabulator__c != oldContact.Tabulator__c ||
        contact.GW_Volunteers__Volunteer_Status__c !=
        oldContact.GW_Volunteers__Volunteer_Status__c ||
        contact.Caption__c != oldContact.Caption__c) &&
        (String.isBlank(contact.Wordpress_Id__c) || !contact.Wordpress_Id__c.contains('IMC')) &&
        (String.isBlank(contact.Wordpress_Id__c) || !contact.Wordpress_Id__c.contains('BD')))
      ) {
        WordpressContact wpContact = new WordpressContact();
        wpContact.sf_id = contact.Id;
        wpContact.wp_id = contact.Wordpress_Id__c;
        wpContact.Dob = String.valueOf(contact.Birthdate);
        wpContact.Email = contact.npe01__HomeEmail__c;
        wpContact.Fax = contact.Fax;
        wpContact.FirstName = contact.FirstName;
        wpContact.Gender = contact.Gender__c;
        wpContact.LastName = contact.LastName;
        wpContact.City = contact.MailingCity;

        if (String.isNotBlank(contact.MailingCountry)) {
          wpContact.Country = new WordpressCountries().getCountryCode(contact.MailingCountry);
        }

        wpContact.Zip = contact.MailingPostalCode;
        wpContact.State = contact.MailingState;
        wpContact.Address = contact.MailingStreet;
        wpContact.MiddleName = contact.MiddleName;
        wpContact.CellPhone = contact.MobilePhone;
        wpContact.alternate_email = contact.npe01__AlternateEmail__c;
        wpContact.EveningPhone = contact.OtherPhone;
        wpContact.DayPhone = contact.HomePhone;
        wpContact.EmergencyContactPhone = contact.Emergency_Contact_Phone_Number__c;
        wpContact.EmergencyContact = contact.Emergency_Contact_Name__c;
        wpContact.EmergencyRelationship = contact.Emergency_Contact_Relationship__c;
        wpContact.judge_bio = contact.Judge_Bio__c != null ? contact.Judge_Bio__c : '';

        if (contact.Announcer__c == true) {
        }

        if (contact.CG_Event_Partner__c == true) {
          wpContact.contact_cat_name_cg_event_partner = 'CG Event Partner';
        }

        if (contact.CG_Steering_Committee__c == true) {
          wpContact.contact_cat_name_cg_steering_commitee = 'CG Steering Committee';
        }

        if (contact.Contest_Administrator__c == true) {
          wpContact.contact_cat_name_contest_administrator = 'Contest Administrator';
        }

        if (contact.Tabulator__c == true) {
          wpContact.contact_cat_name_tabulator = 'Tabulator';
        }

        List<Map<String, Object>> allCaptions = new List<Map<String, Object>>();

        if (String.isNotBlank(contact.Judge_Colorguard__c)) {
          allCaptions.add(getCaptions('Judge Colorguard', contact.Judge_Colorguard__c));
        }
        if (String.isNotBlank(contact.Judge_Percussion__c)) {
          allCaptions.add(getCaptions('Judge Percussion', contact.Judge_Percussion__c));
        }
        if (String.isNotBlank(contact.Judge_Winds__c)) {
          allCaptions.add(getCaptions('Judge Winds', contact.Judge_Winds__c));
        }
        if (String.isNotBlank(contact.Circuit_Colorguard__c)) {
          allCaptions.add(getCaptions('Circuit Colorguard', contact.Circuit_Colorguard__c));
        }
        if (String.isNotBlank(contact.Circuit_Percussion__c)) {
          allCaptions.add(getCaptions('Circuit Percussion', contact.Circuit_Percussion__c));
        }
        if (String.isNotBlank(contact.Circuit_Winds__c)) {
          allCaptions.add(getCaptions('Circuit Winds', contact.Circuit_Winds__c));
        }

        wpContact.captionInfo = JSON.serialize(allCaptions);

        if (String.isNotBlank(contact.WGI_Judge_Status__c)) {
          if (contact.WGI_Judge_Status__c == 'Working') {
            wpContact.judgestatus = 'working';
          } else if (contact.WGI_Judge_Status__c == 'Non-Working') {
            wpContact.judgestatus = 'non-working';
          }
        } else {
          wpContact.judgestatus = 'None';
        }

        if (contact.Circuit_Judge_Status__c == 'Active') {
          wpContact.circuit_judgestatus = 'circuit_certified';
        } else {
          wpContact.circuit_judgestatus = 'None';
        }
        wpContact.TSA_precheckNO = contact.TSA_Precheck_Number__c != null
          ? contact.TSA_Precheck_Number__c
          : '';

        if (contact.GW_Volunteers__Volunteer_Status__c == 'Active') {
          wpContact.is_volunteer = '1';
        } else {
          wpContact.is_volunteer = '0';
        }

        if (String.isNotBlank(wpContact.Email)) {
          contactList.add(wpContact);
        }

        if (contact.Force_Sync__c == true) {
          contactIdsToUpdate.add(contact.Id);
        }
      }
    }

    // Update the Force Sync field on Contacts to false.
    if (!contactIdsToUpdate.isEmpty()) {
      updateContactForceSync(contactIdsToUpdate);
    }

    if (!contactList.isEmpty()) {
      return JSON.serialize(contactList);
    } else {
      return null;
    }
  }

  /**
   * Queries and updates Contacts who were force updated to clear the Force Sync field.
   *
   * @param contactIds - A set of Contact Ids to query.
   */
  private static void updateContactForceSync(Set<Id> contactIds) {
    List<Contact> contactsToUpdate = [
      SELECT Force_Sync__c
      FROM Contact
      WHERE Id IN :contactIds AND Force_Sync__c = TRUE
    ];

    for (Contact contact : contactsToUpdate) {
      contact.Force_Sync__c = false;
    }

    if (!contactsToUpdate.isEmpty()) {
      update contactsToUpdate;
    }
  }

  private Map<String, Object> getCaptions(String captionName, String captionsToCheck) {
    Map<String, Object> contactCapMap = new Map<String, Object>();
    if (captionName.contains('Judge')) {
      contactCapMap.put('contact_type', 'wgi');
    } else if (captionName.contains('Circuit')) {
      contactCapMap.put('contact_type', 'circuit');
    }

    if (captionName.contains('Colorguard')) {
      contactCapMap.put('captiongroupname', 'Colorguard');
    } else if (captionName.contains('Percussion')) {
      contactCapMap.put('captiongroupname', 'Percussion');
    } else if (captionName.contains('Winds')) {
      contactCapMap.put('captiongroupname', 'Winds');
    }

    List<String> captions = captionsToCheck.split(';');
    if (captions != null && !captions.isEmpty()) {
      contactCapMap.put('captionname', captions);
    }

    return contactCapMap;
  }
}