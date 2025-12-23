public without sharing class WordpressGroupSeasonList extends WordpressBaseList implements WordpressListModel {
  public WordpressPagination pagination;
  public List<WordpressGroupSeason> data;

  public override WordpressPagination getPagination() {
    return pagination;
  }

  public override void processExportRecords() {
    Set<String> wpGroupSeasonIds = new Set<String>();
    Set<String> groupUnitIdsToQuery = new Set<String>();

    for (WordpressGroupSeason gs : data) {
      if (String.isNotBlank(gs.unitid)) {
        groupUnitIdsToQuery.add(gs.unitid);
      }
    }

    // Get all the Salesforce Accounts for lookups
    List<Account> accounts = [
      SELECT Name, Division_Class__c, WP_Org_Id__c, WP_Unit_Id__c, Wordpress_Id__c
      FROM Account
    ];

    // Get all the Salesforce Contacts for lookups
    List<Contact> contacts = [
      SELECT
        Name,
        Email,
        npe01__HomeEmail__c,
        npe01__AlternateEmail__c,
        npe01__WorkEmail__c,
        npe01__Preferred_Email__c,
        Phone,
        HomePhone,
        OtherPhone,
        npe01__WorkPhone__c,
        npe01__PreferredPhone__c,
        Wordpress_Id__c
      FROM Contact
    ];

    for (WordpressGroupSeason wgs : data) {
      wpGroupSeasonIds.add(wgs.unitid);
    }

    Season__c closestSeason = WordpressUtilities.getClosestSeason();
    Map<String, Group_Season__c> groupSeasonMap = new Map<String, Group_Season__c>();

    for (Group_Season__c groupSeason : [
      SELECT Group_Unit_Id__c, Name, Season__c, Wordpress_Id__c
      FROM Group_Season__c
      WHERE Group_Unit_Id__c IN :wpGroupSeasonIds
    ]) {
      groupSeasonMap.put(groupSeason.Wordpress_Id__c, groupSeason);
    }

    Map<String, Contact> unitIdToImContactsToInsertMap = new Map<String, Contact>();
    List<Contact> imContactsToUpdate = new List<Contact>();
    List<Group_Season__c> groupSeasonsToInsert = new List<Group_Season__c>();
    Map<Id, Group_Season__c> groupSeasonsToUpdate = new Map<Id, Group_Season__c>();

    for (WordpressGroupSeason wgs : data) {
      String tempWordpressId = closestSeason.Id + '_Group_' + wgs.unitid;
      Group_Season__c groupSeason = groupSeasonMap.get(tempWordpressId);

      if (groupSeason == null) {
        groupSeason = new Group_Season__c();
        groupSeasonsToInsert.add(groupSeason);
      } else {
        groupSeasonsToUpdate.put(groupSeason.Id, groupSeason);
      }

      // Set the Group Season Wordpress Id
      groupSeason.Wordpress_Id__c = tempWordpressId;

      groupSeason.Name = wgs.fullname;
      if (String.isBlank(groupSeason.Season__c)) {
        groupSeason.Season__c = closestSeason.Id;
      }

      groupSeason.Sponsors__c = String.isNotBlank(wgs.sponsors_vid) ? wgs.sponsors_vid : '';

      if (wgs.performer_release_form == '1') {
        groupSeason.Performer_Release_Form__c = true;
      } else {
        groupSeason.Performer_Release_Form__c = false;
      }

      if (wgs.accident_medical == '1') {
        groupSeason.Accident_Medical__c = true;
      } else {
        groupSeason.Accident_Medical__c = false;
      }
      if (
        String.isNotBlank(wgs.accident_medical_expiry) &&
        wgs.accident_medical_expiry != '0000-00-00'
      ) {
        groupSeason.Accident_Medical_Expiration__c = Date.valueOf(wgs.accident_medical_expiry);
      }

      if (wgs.advisory_board == '1' && groupSeason.Id != null) {
        groupSeason.Advisory_Board__c = true;
      } else {
        groupSeason.Advisory_Board__c = false;
      }

      if (wgs.audition_cost != null && wgs.audition_cost != 0.00) {
        groupSeason.Audition_Cost__c = wgs.audition_cost;
      }

      if (String.isNotBlank(wgs.audition_date) && wgs.audition_date != '0000-00-00') {
        groupSeason.Audition_Date__c = Date.valueOf(wgs.audition_date);
      }
      groupSeason.Audition_Location__c = wgs.audition_location;
      groupSeason.Championships_Contact__c = wgs.person_incharge;

      if (wgs.notes_or_comments != null) {
        groupSeason.Championships_Notes_and_Comments__c = wgs.notes_or_comments;
      }

      if (wgs.combined_schools == '1') {
        groupSeason.Combined_Schools__c = true;
      } else {
        groupSeason.Combined_Schools__c = false;
      }

      //groupSeason.Costume_Design__c = wgs.costume_design_vid;
      groupSeason.Description__c = wgs.notes;
      groupSeason.Director__c = wgs.director;
      groupSeason.Division_Type__c = String.isNotBlank(wgs.type) ? wgs.type : '';
      if (wgs.classname != null) {
        groupSeason.Division_Class__c = wgs.classname;
      }

      if (wgs.cell1 != null) {
        String phoneNumber = WordpressUtilities.formatPhoneNumber(wgs.cell1);
        groupSeason.Event_Cell_Phone_1__c = String.isNotBlank(phoneNumber) ? phoneNumber : '';
      }

      if (wgs.cell2 != null) {
        String phoneNumber = WordpressUtilities.formatPhoneNumber(wgs.cell2);
        groupSeason.Event_Cell_Phone_2__c = String.isNotBlank(phoneNumber) ? phoneNumber : '';
      }

      if (wgs.general_liability == '1') {
        groupSeason.General_Liability__c = true;
      } else {
        groupSeason.General_Liability__c = false;
      }

      if (String.isNotBlank(wgs.audition_additionalinfo)) {
        groupSeason.Additional_Audition_Information__c = wgs.audition_additionalinfo.left(255);
      }

      if (
        String.isNotBlank(wgs.general_liability_expiry) &&
        wgs.general_liability_expiry != '0000-00-00'
      ) {
        groupSeason.General_Liability_Expiration__c = Date.valueOf(wgs.general_liability_expiry);
      }

      // Set the primary contact lookup
      if (String.isNotBlank(wgs.primary_contact_id)) {
        for (Contact c : contacts) {
          if (c.Wordpress_Id__c == wgs.primary_contact_id) {
            groupSeason.Primary_Contact__c = c.Id;
          }
        }
      }

      // Set the secondary contact lookup
      if (String.isNotBlank(wgs.secondary_contact_id)) {
        for (Contact c : contacts) {
          if (c.Wordpress_Id__c == wgs.secondary_contact_id) {
            groupSeason.Secondary_Contact__c = c.Id;
          }
        }
      }

      // Set the financial contact lookup
      if (String.isNotBlank(wgs.financial_contact_id)) {
        for (Contact c : contacts) {
          if (c.Wordpress_Id__c == wgs.financial_contact_id) {
            groupSeason.Financial_Contact__c = c.Id;
          }
        }
      }

      if (String.isNotBlank(wgs.imc_first_name)) {
        // Check to see if this contact exists, create them otherwise
        Contact imContact = null;

        for (Contact sfContact : contacts) {
          if (
            sfContact.Name == wgs.imc_first_name.trim() &&
            (sfContact.Email == wgs.imc_first_email ||
            sfContact.npe01__HomeEmail__c == wgs.imc_first_email ||
            sfContact.npe01__AlternateEmail__c == wgs.imc_first_email ||
            sfContact.npe01__WorkEmail__c == wgs.imc_first_email)
          ) {
            imContact = sfContact;

            if (
              String.isBlank(imContact.Phone) &&
              String.isBlank(imContact.npe01__WorkPhone__c) &&
              String.isBlank(imContact.OtherPhone) &&
              String.isBlank(imContact.HomePhone) &&
              String.isNotBlank(wgs.imc_first_phone)
            ) {
              String phoneNumber = WordpressUtilities.formatPhoneNumber(wgs.imc_first_phone);
              imContact.Phone = phoneNumber;
              imContact.HomePhone = phoneNumber;
              imContact.npe01__PreferredPhone__c = 'Home';
              imContactsToUpdate.add(imContact);
              break;
            }
          }
        }

        if (imContact != null) {
          groupSeason.Independent_Management_Contact_1__c = imContact.Id;
        } else {
          List<String> names = wgs.imc_first_name.split(' ');
          String fName = '';
          String mName = '';
          String lName = '';
          String email = '';
          String phone = '';

          if (names == null || names.isEmpty()) {
            // Do nothing.
          } else if (names.size() == 2) {
            fName = names[0];
            lName = names[1];
          } else if (names.size() == 3) {
            fName = names[0];
            mName = names[1];
            lName = names[2];
          }

          if (String.isNotBlank(wgs.imc_first_email)) {
            email = wgs.imc_first_email;
          }

          if (String.isNotBlank(wgs.imc_first_phone)) {
            phone = WordpressUtilities.formatPhoneNumber(wgs.imc_first_phone);
          }

          // Contact must have a Last Name
          if (String.isNotBlank(lName) && String.isNotBlank(email)) {
            String wpId = 'IMC_1_' + wgs.unitid;
            Contact c = new Contact(
              FirstName = fname,
              LastName = lname,
              Email = email,
              npe01__HomeEmail__c = email,
              npe01__Preferred_Email__c = 'Personal',
              Phone = phone,
              HomePhone = phone,
              npe01__PreferredPhone__c = 'Home'
            );

            if (String.isNotBlank(mName)) {
              c.MiddleName = mName;
            }

            unitIdToImContactsToInsertMap.put(wpId, c);
          }
        }
      }

      if (String.isNotBlank(wgs.imc_second_name)) {
        // Check to see if this contact exists, create them otherwise
        Contact imContact = null;

        for (Contact sfContact : contacts) {
          if (
            sfContact.Name == wgs.imc_second_name.trim() &&
            (sfContact.Email == wgs.imc_second_email ||
            sfContact.npe01__HomeEmail__c == wgs.imc_second_email ||
            sfContact.npe01__AlternateEmail__c == wgs.imc_second_email ||
            sfContact.npe01__WorkEmail__c == wgs.imc_second_email)
          ) {
            imContact = sfContact;

            if (
              String.isBlank(imContact.Phone) &&
              String.isBlank(imContact.npe01__WorkPhone__c) &&
              String.isBlank(imContact.OtherPhone) &&
              String.isBlank(imContact.HomePhone) &&
              String.isNotBlank(wgs.imc_second_phone)
            ) {
              imContact.Phone = WordpressUtilities.formatPhoneNumber(wgs.imc_second_phone);
              imContact.HomePhone = WordpressUtilities.formatPhoneNumber(wgs.imc_second_phone);
              imContact.npe01__PreferredPhone__c = 'Home';
              imContactsToUpdate.add(imContact);
              break;
            }
          }
        }

        if (imContact != null) {
          groupSeason.Independent_Management_Contact_2__c = imContact.Id;
        } else {
          List<String> names = wgs.imc_second_name.split(' ');
          String fName = '';
          String mName = '';
          String lName = '';
          String email = '';
          String phone = '';

          if (names == null || names.isEmpty()) {
            // Do nothing.
          } else if (names.size() == 2) {
            fName = names[0];
            lName = names[1];
          } else if (names.size() == 3) {
            fName = names[0];
            mName = names[1];
            lName = names[2];
          }

          if (String.isNotBlank(wgs.imc_second_email)) {
            email = wgs.imc_second_email;
          }

          if (String.isNotBlank(wgs.imc_second_phone)) {
            phone = WordpressUtilities.formatPhoneNumber(wgs.imc_second_phone);
          }

          // Contact must have a Last Name
          if (String.isNotBlank(lName) && String.isNotBlank(email)) {
            String wpId = 'IMC_2_' + wgs.unitid;
            Contact c = new Contact(
              FirstName = fname,
              LastName = lname,
              Email = email,
              npe01__HomeEmail__c = email,
              npe01__Preferred_Email__c = 'Personal',
              Phone = phone,
              HomePhone = phone,
              npe01__PreferredPhone__c = 'Home'
            );

            if (String.isNotBlank(mName)) {
              c.MiddleName = mName;
            }

            unitIdToImContactsToInsertMap.put(wpId, c);
          }
        }
      }

      if (String.isNotBlank(wgs.imc_third_name)) {
        // Check to see if this contact exists, create them otherwise
        Contact imContact = null;

        for (Contact sfContact : contacts) {
          if (
            sfContact.Name == wgs.imc_third_name.trim() &&
            (sfContact.Email == wgs.imc_third_email ||
            sfContact.npe01__HomeEmail__c == wgs.imc_third_email ||
            sfContact.npe01__AlternateEmail__c == wgs.imc_third_email ||
            sfContact.npe01__WorkEmail__c == wgs.imc_third_email)
          ) {
            imContact = sfContact;

            if (
              String.isBlank(imContact.Phone) &&
              String.isBlank(imContact.npe01__WorkPhone__c) &&
              String.isBlank(imContact.OtherPhone) &&
              String.isBlank(imContact.HomePhone) &&
              String.isNotBlank(wgs.imc_third_phone)
            ) {
              imContact.Phone = WordpressUtilities.formatPhoneNumber(wgs.imc_third_phone);
              imContact.HomePhone = WordpressUtilities.formatPhoneNumber(wgs.imc_third_phone);
              imContact.npe01__PreferredPhone__c = 'Home';
              imContactsToUpdate.add(imContact);
              break;
            }
          }
        }

        if (imContact != null) {
          groupSeason.Independent_Management_Contact_3__c = imContact.Id;
        } else {
          List<String> names = wgs.imc_third_name.split(' ');
          String fName = '';
          String mName = '';
          String lName = '';
          String email = '';
          String phone = '';

          if (names == null || names.isEmpty()) {
            // Do nothing.
          } else if (names.size() == 2) {
            fName = names[0];
            lName = names[1];
          } else if (names.size() == 3) {
            fName = names[0];
            mName = names[1];
            lName = names[2];
          }

          if (String.isNotBlank(wgs.imc_third_email)) {
            email = wgs.imc_third_email;
          }

          if (String.isNotBlank(wgs.imc_third_phone)) {
            phone = WordpressUtilities.formatPhoneNumber(wgs.imc_third_phone);
          }

          // Contact must have a Last Name
          if (String.isNotBlank(lName) && String.isNotBlank(email)) {
            String wpId = 'IMC_3_' + wgs.unitid;
            Contact c = new Contact(
              FirstName = fname,
              LastName = lname,
              Email = email,
              npe01__HomeEmail__c = email,
              npe01__Preferred_Email__c = 'Personal',
              Phone = phone,
              HomePhone = phone,
              npe01__PreferredPhone__c = 'Home'
            );

            if (String.isNotBlank(mName)) {
              c.MiddleName = mName;
            }

            unitIdToImContactsToInsertMap.put(wpId, c);
          }
        }
      }

      if (wgs.insurance == '1') {
        groupSeason.Insurance__c = true;
      } else {
        groupSeason.Insurance__c = false;
      }
      if (String.isNotBlank(wgs.insurance_expiry) && wgs.insurance_expiry != '0000-00-00') {
        groupSeason.Insurance_Expiration__c = Date.valueOf(wgs.insurance_expiry);
      }
      groupSeason.Marching_Members__c = wgs.marching_member;

      // Set the Master Agreement checkbox
      if (
        (wgs.subtype == 'Independent' && wgs.liability_and_media_release_form == '1') ||
        (wgs.subtype == 'Scholastic' &&
        wgs.letter_received == '1')
      ) {
        groupSeason.Master_Agreement__c = true;
      } else {
        groupSeason.Master_Agreement__c = false;
      }

      if (wgs.avg_age != null) {
        groupSeason.Members_Average_Age__c = wgs.avg_age;
      } else {
        groupSeason.Members_Average_Age__c = null;
      }

      if (wgs.music_license_form == '1') { 
        groupSeason.Music_License_Form__c = true;
      } else {
        groupSeason.Music_License_Form__c = false;
      }

      if (wgs.show_description != null) {
        groupSeason.Notes_and_Comments__c = wgs.show_description;
      }

      groupSeason.Show_Title__c = String.isNotBlank(wgs.show_title) ? wgs.show_title : '';
      groupSeason.Number_of_Nights__c = Integer.valueOf(wgs.number_of_nights);
      groupSeason.Number_of_Rooms__c = Integer.valueOf(wgs.number_of_rooms);
      //groupSeason.Set_Design__c = wgs.set_design_vid;
      groupSeason.Staff__c = wgs.staff;
      if (wgs.membership_paid != null && wgs.membership_paid == '1') {
        groupSeason.Processing_Fee__c = 'Paid';
      } else {
        groupSeason.Processing_Fee__c = 'Not Paid';
      }
      groupSeason.Audition_Contact__c = wgs.audition_contact;
      if (wgs.transportation == 'fly') {
        groupSeason.Travel_Method__c = 'Fly';
      } else if (wgs.transportation == 'Drive') {
        groupSeason.Travel_Method__c = 'Drive';
      }

      if (wgs.is_university == '1') {
        groupSeason.University__c = true;
      } else {
        groupSeason.University__c = false;
      }

      groupSeason.Last_Sync_Time__c = Datetime.now();

      // Set the Group lookup
      if (String.isNotBlank(wgs.unitid)) {
        Account groupAccount = new Account();

        for (Account a : accounts) {
          if (a.WP_Unit_Id__c == wgs.unitid) {
            groupAccount = a;
            break;
          }
        }

        if (groupAccount != null) {
          groupSeason.Group__c = groupaccount.Id;
        }
      }

      // Set the Booster Group/Legal Name lookup
      if (String.isNotBlank(wgs.sponsoring_organization_name)) {
        Account boosterGroup = new Account();

        for (Account a : accounts) {
          if (a.Name == wgs.sponsoring_organization_name) {
            boosterGroup = a;
            break;
          }
        }

        if (boosterGroup != null) {
          groupSeason.Booster_Group_Legal_Name__c = boosterGroup.Id;
        }
      }
    }

    if (!unitIdToImContactsToInsertMap.isEmpty()) {
      List<Database.SaveResult> results = Database.insert(
        unitIdToImContactsToInsertMap.values(),
        false
      );

      List<Force_WordPress_Sync_Event__e> wordpressSyncEvents = new List<Force_WordPress_Sync_Event__e>();
      for (Integer i = 0; i < results.size(); i++) {
        Database.SaveResult res = results[i];
        Contact imContact = unitIdToImContactsToInsertMap.values()[i];

        if (!res.isSuccess()) {
          System.debug(
            'There was an error inserting the Independent Management Contact ' + imContact
          );
          System.debug('Error: ' + res.getErrors());
        } else {
          Force_WordPress_Sync_Event__e syncEvent = new Force_WordPress_Sync_Event__e(
            Object_Id__c = imContact.Id
          );
          wordpressSyncEvents.add(syncEvent);
        }
      }

      groupSeasonsToUpdate = setImcLookups(unitIdToImContactsToInsertMap, groupSeasonsToUpdate);
      groupSeasonsToInsert = setImcLookups(unitIdToImContactsToInsertMap, groupSeasonsToInsert);

      // Publish platform events.
      List<Database.SaveResult> platformEventResults = Eventbus.publish(wordpressSyncEvents);
      for (Integer i = 0; i < platformEventResults.size(); i++) {
        Database.SaveResult res = platformEventResults[i];
        Force_WordPress_Sync_Event__e platformEvent = wordpressSyncEvents[i];

        if (!res.isSuccess()) {
          System.debug('There was an error publishing a platform event: ' + platformEvent);
        }
      }
    }

    if (!imContactsToUpdate.isEmpty()) {
      update imContactsToUpdate;
    }

    if (!groupSeasonsToInsert.isEmpty()) {
      List<Database.SaveResult> results = Database.insert(groupSeasonsToInsert, false);
      List<Wordpress_Export__c> exportErrors = new List<Wordpress_Export__c>();

      for (Integer i = 0; i < results.size(); i++) {
        Database.SaveResult res = results[i];

        if (!res.isSuccess()) {
          List<Database.Error> dbErrs = res.getErrors();
          String errorString = '';
          for (Database.Error dbErr : dbErrs) {
            errorString +=
              dbErr.getStatusCode() +
              ': ' +
              dbErr.getMessage() +
              ' FIELDS: ' +
              dbErr.getFields() +
              '. \n';
          }

          Wordpress_Export__c wpExport = new Wordpress_Export__c();
          wpExport.Data__c = String.valueOf(data);
          wpExport.Error__c = errorString;
          wpExport.List_Model_Class__c = 'WordpressGroupSeasonList';
          wpExport.Status__c = 'Failed';

          exportErrors.add(wpExport);
        }
      }

      if (!exportErrors.isEmpty()) {
        insert exportErrors;
      }
    }

    if (!groupSeasonsToUpdate.isEmpty()) {
      update groupSeasonsToUpdate.values();
    }
  }

  private static Map<Id, Group_Season__c> setImcLookups(
    Map<String, Contact> imcMap,
    Map<Id, Group_Season__c> groupSeasonMap
  ) {
    if (!groupSeasonMap.isEmpty()) {
      for (String wpId : imcMap.keySet()) {
        Contact imc = imcMap.get(wpId);
        String groupUnitId = wpId.split('_')[2];
        String position = wpId.split('_')[1];

        for (Group_Season__c groupSeason : groupSeasonMap.values()) {
          if (groupSeason.Group_Unit_Id__c == groupUnitId) {
            switch on position {
              when '1' {
                groupSeason.Independent_Management_Contact_1__c = imc.Id;
              }
              when '2' {
                groupSeason.Independent_Management_Contact_2__c = imc.Id;
              }
              when '3' {
                groupSeason.Independent_Management_Contact_3__c = imc.Id;
              }
              when else {
                continue;
              }
            }
          }
        }
      }
    }
    return groupSeasonMap;
  }

  private static List<Group_Season__c> setImcLookups(
    Map<String, Contact> imcMap,
    List<Group_Season__c> groupSeasonList
  ) {
    if (!groupSeasonList.isEmpty()) {
      for (String wpId : imcMap.keySet()) {
        Contact imc = imcMap.get(wpId);
        String groupUnitId = wpId.split('_')[2];
        String position = wpId.split('_')[1];

        for (Group_Season__c groupSeason : groupSeasonList) {
          if (groupSeason.Group_Unit_Id__c == groupUnitId) {
            switch on position {
              when '1' {
                groupSeason.Independent_Management_Contact_1__c = imc.Id;
              }
              when '2' {
                groupSeason.Independent_Management_Contact_2__c = imc.Id;
              }
              when '3' {
                groupSeason.Independent_Management_Contact_3__c = imc.Id;
              }
              when else {
                continue;
              }
            }
          }
        }
      }
    }

    return groupSeasonList;
  }
}