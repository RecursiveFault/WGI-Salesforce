public without sharing class WordpressContactList extends WordpressBaseList implements WordpressListModel {
  public WordpressPagination pagination;
  public List<WordpressContact> data;

  public override WordpressPagination getPagination() {
    return pagination;
  }

  public override void processExportRecords() {
    Set<String> wpContactIds = new Set<String>();
    for (WordpressContact wc : data) {
      wpContactIds.add(wc.wp_id);
    }

    Map<String, Contact> contactMap = new Map<String, Contact>();
    for (Contact contact : [
      SELECT
        Id,
        Wordpress_Id__c,
        Birthdate,
        Email,
        Fax,
        FirstName,
        Gender__c,
        LastName,
        MailingCity,
        MailingCountry,
        MailingPostalCode,
        MailingState,
        MailingStreet,
        MiddleName,
        MobilePhone,
        npe01__AlternateEmail__c,
        OtherPhone,
        Phone
      FROM Contact
      WHERE Wordpress_Id__c IN :wpContactIds
    ]) {
      contactMap.put(contact.Wordpress_Id__c, contact);
    }

    List<Contact> contactsToInsert = new List<Contact>();
    Map<Id, Contact> contactsToUpdate = new Map<Id, Contact>();
    for (WordpressContact wc : data) {
      Contact contact = contactMap.get(wc.wp_id);
      if (contact == null) {
        contact = new Contact();
        if (String.isNotBlank(wc.LastName)) {
          contactsToInsert.add(contact);
        }
      } else {
        if (String.isNotBlank(wc.LastName)) {
          contactsToUpdate.put(contact.Id, contact);
        }
      }
      contact.Wordpress_Id__c = wc.wp_id != null ? wc.wp_id : '';
      if (String.isNotBlank(wc.Dob) && wc.Dob != '0000-00-00') {
        contact.Birthdate = Date.valueOf(wc.Dob);
      }
      contact.TSA_Precheck_Number__c = wc.TSA_precheckNO != null
        ? wc.TSA_precheckNO
        : '';
      contact.Judge_Bio__c = wc.judge_bio != null ? wc.judge_bio : '';
      contact.npe01__HomeEmail__c = wc.Email != null ? wc.Email : '';
      contact.Fax = wc.Fax != null ? wc.Fax : '';
      contact.FirstName = wc.FirstName != null ? wc.FirstName.left(40) : '';
      contact.Gender__c = wc.Gender != null ? wc.Gender : '';
      contact.LastName = wc.LastName.left(80);
      contact.MailingCity = wc.City != null ? wc.City : '';

      if (String.isNotBlank(wc.Country)) {
        contact.MailingCountry = new WordpressCountries()
          .getCountryName(wc.Country);
      }

      contact.MailingPostalCode = wc.Zip != null ? wc.Zip : '';
      contact.MailingState = wc.State != null ? wc.State : '';
      contact.MiddleName = wc.MiddleName != null ? wc.MiddleName.left(40) : '';
      contact.MobilePhone = wc.Cellphone != null
        ? WordpressUtilities.formatPhoneNumber(wc.CellPhone)
        : '';
      contact.npe01__AlternateEmail__c = wc.alternate_email != null
        ? wc.alternate_email
        : '';
      contact.OtherPhone = wc.EveningPhone != null
        ? WordpressUtilities.formatPhoneNumber(wc.EveningPhone)
        : '';
      contact.HomePhone = wc.DayPhone != null
        ? WordpressUtilities.formatPhoneNumber(wc.DayPhone)
        : '';
      contact.Emergency_Contact_Name__c = wc.EmergencyContact != null
        ? wc.EmergencyContact
        : '';
      contact.Emergency_Contact_Phone_Number__c = wc.EmergencyContactPhone !=
        null
        ? wc.EmergencyContactPhone
        : '';
      contact.Emergency_Contact_Relationship__c = wc.EmergencyRelationship !=
        null
        ? wc.EmergencyRelationship
        : '';
      contact.Last_Sync_Time__c = Datetime.now();

      if (String.isNotBlank(wc.judgestatus) && wc.judgestatus == 'working') {
        contact.WGI_Judge_Status__c = 'Working';
      } else if (
        String.isNotBlank(wc.judgestatus) && wc.judgestatus == 'non-working'
      ) {
        contact.WGI_Judge_Status__c = 'Non-Working';
      } else {
        contact.WGI_Judge_Status__c = 'None';
      }

      if (
        String.isNotBlank(wc.circuit_judgestatus) &&
        wc.circuit_judgestatus == 'circuit_certified'
      ) {
        contact.Circuit_Judge_Status__c = 'Active';
      } else if (
        String.isNotBlank(wc.circuit_judgestatus) &&
        String.isNotBlank(wc.circuit_judgestatus)
      ) {
        contact.Circuit_Judge_Status__c = 'Inactive';
      } else {
        contact.Circuit_Judge_Status__c = 'None';
      }

      // Set preferred phone
      if (String.isNotBlank(wc.DayPhone)) {
        contact.npe01__PreferredPhone__c = 'Home';
      } else if (String.isNotBlank(wc.CellPhone)) {
        contact.npe01__PreferredPhone__c = 'Mobile';
      } else if (String.isNotBlank(wc.EveningPhone)) {
        contact.npe01__PreferredPhone__c = 'Other';
      }

      // Set preferred Email
      if (String.isNotBlank(wc.Email)) {
        contact.npe01__Preferred_Email__c = 'Personal';
      } else if (String.isNotBlank(wc.alternate_email)) {
        contact.npe01__Preferred_Email__c = 'Alternate';
      }

      // Account for extra apartment/unit data in the Address2 field
      if (
        String.isNotBlank(wc.Address) &&
        String.isNotBlank(wc.Address2) &&
        !wc.Address2.equals(wc.Address) &&
        (wc.Address2.containsIgnoreCase('apt') ||
        wc.Address2.containsIgnoreCase('#') ||
        wc.Address2.containsIgnoreCase('apartment') ||
        wc.Address2.containsIgnoreCase('po') ||
        wc.Address2.containsIgnoreCase('p.o') ||
        wc.Address2.containsIgnoreCase('unit') ||
        wc.Address2.containsIgnoreCase('lot') ||
        wc.Address2.containsIgnoreCase('suite'))
      ) {
        contact.MailingStreet = (wc.Address + ' ' + wc.Address2);
      } else if (String.isNotBlank(wc.Address)) {
        contact.MailingStreet = (wc.Address);
      } else if (String.isBlank(wc.Address)) {
        contact.MailingStreet = '';
      }

      if (String.isNotBlank(wc.captiongroupname)) {
        List<String> captions = wc.captiongroupname.split(';');
        contact.Judge_Colorguard__c = getCaptions(
          captions,
          'wgi',
          'Colorguard'
        );
        contact.Judge_Percussion__c = getCaptions(
          captions,
          'wgi',
          'Percussion'
        );
        contact.Judge_Winds__c = getCaptions(captions, 'wgi', 'Winds');
        contact.Circuit_Colorguard__c = getCaptions(
          captions,
          'circuit',
          'Colorguard'
        );
        contact.Circuit_Percussion__c = getCaptions(
          captions,
          'circuit',
          'Percussion'
        );
        contact.Circuit_Winds__c = getCaptions(captions, 'circuit', 'Winds');
      }

      if (String.isNotBlank(wc.contact_cat_name)) {
        if (wc.contact_cat_name.containsIgnoreCase('Announcer')) {
          contact.Announcer__c = true;
        } else {
          contact.Announcer__c = false;
        }

        if (wc.contact_cat_name.containsIgnoreCase('CG Event Partner')) {
          contact.CG_Event_Partner__c = true;
        } else {
          contact.CG_Event_Partner__c = false;
        }

        if (wc.contact_cat_name.containsIgnoreCase('CG Steering Committee')) {
          contact.CG_Steering_Committee__c = true;
        } else {
          contact.CG_Steering_Committee__c = false;
        }

        if (wc.contact_cat_name.containsIgnoreCase('Contest Administrator')) {
          contact.Contest_Administrator__c = true;
        } else {
          contact.Contest_Administrator__c = false;
        }

        if (wc.contact_cat_name.containsIgnoreCase('Tabulator')) {
          contact.Tabulator__c = true;
        } else {
          contact.Tabulator__c = false;
        }
      }

      contact.GW_Volunteers__Volunteer_Status__c = String.isNotBlank(
          wc.is_volunteer
        ) && wc.is_volunteer == '1'
        ? 'Active'
        : null;
    }
    if (!contactsToInsert.isEmpty()) {
      insert contactsToInsert;
    }
    if (!contactsToUpdate.isEmpty()) {
      update contactsToUpdate.values();
    }
  }

  private String getCaptions(
    List<String> captions,
    String captionType,
    String divisionType
  ) {
    Set<String> captionSet = new Set<String>();
    for (String caption : captions) {
      if (caption.contains(captionType) && caption.contains(divisionType)) {
        captionSet.add(caption.split(',')[2]);
      }
    }
    return String.join(new List<String>(captionSet), ';');
  }
}