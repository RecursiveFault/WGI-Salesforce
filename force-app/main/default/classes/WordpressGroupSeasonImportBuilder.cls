public without sharing class WordpressGroupSeasonImportBuilder extends WordpressImportBuilder {
  private void updateGroupSeasonEventClass(
    Map<Id, Group_Season__c> groupSeasonsWithEventClassesToUpdate
  ) {
    List<Group_Season_Event__c> groupSeasonEvents = [
      SELECT Id, Division_Class__c, Group_Season__c
      FROM Group_Season_Event__c
      WHERE
        Group_Season__c IN :groupSeasonsWithEventClassesToUpdate.keySet()
        AND Group_Season_Event_Date__c > :Date.today()
      ORDER BY Group_Season__c
    ];

    Map<Id, List<Group_Season_Event__c>> groupSeasonIdToGroupSeasonEvents = new Map<Id, List<Group_Season_Event__c>>();
    for (Group_Season_Event__c gse : groupSeasonEvents) {
      List<Group_Season_Event__c> tempGses = groupSeasonIdToGroupSeasonEvents.get(
        gse.Group_Season__c
      );

      if (tempGses == null) {
        groupSeasonIdToGroupSeasonEvents.put(
          gse.Group_Season__c,
          new List<Group_Season_Event__c>{ gse }
        );
      } else {
        tempGses.add(gse);
        groupSeasonIdToGroupSeasonEvents.put(gse.Group_Season__c, tempGses);
      }
    }

    if (!groupSeasonIdToGroupSeasonEvents.isEmpty()) {
      List<Group_Season_Event__c> groupSeasonEventsToUpdate = new List<Group_Season_Event__c>();
      for (Group_Season__c groupSeason : groupSeasonsWithEventClassesToUpdate.values()) {
        List<Group_Season_Event__c> relatedGses = groupSeasonIdToGroupSeasonEvents.get(
          groupSeason.Id
        );

        for (Group_Season_Event__c gse : relatedGses) {
          if (gse.Division_Class__c != groupSeason.Division_Class__c) {
            gse.Division_Class__c = groupSeason.Division_Class__c;
            groupSeasonEventsToUpdate.add(gse);
          }
        }
      }

      if (!groupSeasonEventsToUpdate.isEmpty()) {
        update groupSeasonEventsToUpdate;
      }
    }
  }

  public WordpressGroupSeasonImportBuilder(
    Map<Id, sObject> recordMap,
    Map<Id, sObject> oldRecordMap
  ) {
    super(recordMap, oldRecordMap, 'group-seasons');
  }

  public override String getExternalIdFieldName() {
    return Group_Season__c.Wordpress_Id__c.getDescribe().getName();
  }

  public override String buildImportData() {
    Map<Id, Group_Season__c> groupSeasonMap = (Map<Id, Group_Season__c>) this.getRecordMap();
    Map<Id, Group_Season__c> oldGroupSeasonMap = (Map<Id, Group_Season__c>) this.getOldRecordMap();

    List<WordpressGroupSeason> grpSznList = new List<WordpressGroupSeason>();

    // Set to hold Account Ids to filter the SOQL query for Accounts.
    Set<Id> accountIdsForLookups = new Set<Id>();

    // Set to hold Contact Ids to filter the SOQL query for Contacts.
    Set<Id> relatedContactIds = new Set<Id>();

    for (Group_Season__c grpSzn : groupSeasonMap.values()) {
      if (String.isNotBlank(grpSzn.Group__c)) {
        accountIdsForLookups.add(grpSzn.Group__c);
      }
      if (String.isNotBlank(grpSzn.Booster_Group_Legal_Name__c)) {
        accountIdsForLookups.add(grpSzn.Booster_Group_Legal_Name__c);
      }
      if (String.isNotBlank(grpSzn.Independent_Management_Contact_1__c)) {
        relatedContactIds.add(grpSzn.Independent_Management_Contact_1__c);
      }
      if (String.isNotBlank(grpSzn.Independent_Management_Contact_2__c)) {
        relatedContactIds.add(grpSzn.Independent_Management_Contact_2__c);
      }
      if (String.isNotBlank(grpSzn.Independent_Management_Contact_3__c)) {
        relatedContactIds.add(grpSzn.Independent_Management_Contact_3__c);
      }
      if (String.isNotBlank(grpSzn.Financial_Contact__c)) {
        relatedContactIds.add(grpSzn.Financial_Contact__c);
      }
      if (String.isNotBlank(grpSzn.Primary_Contact__c)) {
        relatedContactIds.add(grpSzn.Primary_Contact__c);
      }
      if (String.isNotBlank(grpSzn.Secondary_Contact__c)) {
        relatedContactIds.add(grpSzn.Secondary_Contact__c);
      }
    }

    // Salesforce Accounts for lookups
    Map<Id, Account> accounts = new Map<Id, Account>(
      [
        SELECT Id, Name, Division_Type__c, Division_Subtype__c, WP_Unit_Id__c
        FROM Account
        WHERE Id IN :accountIdsForLookups
      ]
    );

    // Salesforce Contacts for lookups
    Map<Id, Contact> contacts = new Map<Id, Contact>(
      [
        SELECT Id, Name, Email, Phone, MailingCity, MailingState, MailingPostalCode, Wordpress_Id__c
        FROM Contact
        WHERE Id IN :relatedContactIds
      ]
    );

    Map<Id, Group_Season__c> groupSeasonsWithEventClassesToUpdate = new Map<Id, Group_Season__c>();
    for (Group_Season__c grpSzn : groupSeasonMap.values()) {
      Group_Season__c oldGrpSzn = oldGroupSeasonMap != null
        ? oldGroupSeasonMap.get(grpSzn.Id)
        : null;

      if (
        oldGrpSzn == null ||
        grpSzn.Accident_Medical__c != oldGrpSzn.Accident_Medical__c ||
        grpSzn.Accident_Medical_Expiration__c != oldGrpSzn.Accident_Medical_Expiration__c ||
        grpSzn.Advisory_Board__c != oldGrpSzn.Advisory_Board__c ||
        grpSzn.Audition_Contact__c != oldGrpSzn.Audition_Contact__c ||
        grpSzn.Audition_Cost__c != oldGrpSzn.Audition_Cost__c ||
        grpSzn.Audition_Date__c != oldGrpSzn.Audition_Date__c ||
        grpSzn.Audition_Location__c != oldGrpSzn.Audition_Location__c ||
        grpSzn.Championships_Contact__c != oldGrpSzn.Championships_Contact__c ||
        grpSzn.Championships_Notes_and_Comments__c !=
        oldGrpSzn.Championships_Notes_and_Comments__c ||
        grpSzn.Combined_Schools__c != oldGrpSzn.Combined_Schools__c ||
        //grpSzn.Costume_Design__c != oldGrpSzn.Costume_Design__c ||
        grpSzn.Description__c != oldGrpSzn.Description__c ||
        grpSzn.Director__c != oldGrpSzn.Director__c ||
        grpSzn.Division_Class__c != oldGrpSzn.Division_Class__c ||
        grpSzn.Event_Cell_Phone_1__c != oldGrpSzn.Event_Cell_Phone_1__c ||
        grpSzn.Event_Cell_Phone_2__c != oldGrpSzn.Event_Cell_Phone_2__c ||
        grpSzn.General_Liability__c != oldGrpSzn.General_Liability__c ||
        grpSzn.General_Liability_Expiration__c != oldGrpSzn.General_Liability_Expiration__c ||
        grpSzn.Insurance__c != oldGrpSzn.Insurance__c ||
        grpSzn.Insurance_Expiration__c != oldGrpSzn.Insurance_Expiration__c ||
        grpSzn.Marching_Members__c != oldGrpSzn.Marching_Members__c ||
        grpSzn.Members_Average_Age__c != oldGrpSzn.Members_Average_Age__c ||
        grpSzn.Music_License_Form__c != oldGrpSzn.Music_License_Form__c ||
        grpSzn.Notes_and_Comments__c != oldGrpSzn.Notes_and_Comments__c ||
        grpSzn.Number_of_Nights__c != oldGrpSzn.Number_of_Nights__c ||
        grpSzn.Number_of_Rooms__c != oldGrpSzn.Number_of_Rooms__c ||
        grpSzn.Processing_Fee__c != oldGrpSzn.Processing_Fee__c ||
        //grpSzn.Set_Design__c != oldGrpSzn.Set_Design__c ||
        grpSzn.Show_Title__c != oldGrpSzn.Show_Title__c ||
        grpSzn.Staff__c != oldGrpSzn.Staff__c ||
        grpSzn.Travel_Method__c != oldGrpSzn.Travel_Method__c ||
        grpSzn.University__c != oldGrpSzn.University__c ||
        grpSzn.Group__c != oldGrpSzn.Group__c ||
        grpSzn.Independent_Management_Contact_1__c !=
        oldGrpSzn.Independent_Management_Contact_1__c ||
        grpSzn.Independent_Management_Contact_2__c !=
        oldGrpSzn.Independent_Management_Contact_2__c ||
        grpSzn.Independent_Management_Contact_3__c !=
        oldGrpSzn.Independent_Management_Contact_3__c ||
        grpSzn.Financial_Contact__c != oldGrpSzn.Financial_Contact__c ||
        grpSzn.Booster_Group_Legal_Name__c != oldGrpSzn.Booster_Group_Legal_Name__c ||
        grpSzn.Primary_Contact__c != oldGrpSzn.Primary_Contact__c ||
        grpSzn.Additional_Audition_Information__c != oldGrpSzn.Additional_Audition_Information__c ||
        grpSzn.Secondary_Contact__c != oldGrpSzn.Secondary_Contact__c ||
        grpSzn.Sponsors__c != oldGrpSzn.Sponsors__c ||
        grpSzn.Master_Agreement__c != oldGrpSzn.Master_Agreement__c
      ) {
        WordpressGroupSeason wpGrpSzn = new WordpressGroupSeason();
        wpGrpSzn.sf_id = grpSzn.Id;

        if (grpSzn.Accident_Medical__c != null && grpSzn.Accident_Medical__c == true) {
          wpGrpSzn.accident_medical = '1';
        } else {
          wpGrpSzn.accident_medical = '0';
        }
        wpGrpSzn.accident_medical_expiry = String.valueOf(grpSzn.Accident_Medical_Expiration__c);
        wpGrpSzn.audition_additionalinfo = grpSzn.Additional_Audition_Information__c;

        if (String.isNotBlank(grpSzn.Sponsors__c)) {
          wpGrpSzn.sponsors_vid = grpSzn.Sponsors__c;
        }

        if (grpSzn.Advisory_Board__c != null && grpSzn.Advisory_Board__c == true) {
          wpGrpSzn.advisory_board = '1';
        } else {
          wpGrpSzn.advisory_board = '0';
        }
        wpGrpSzn.audition_contact = grpSzn.Audition_Contact__c;
        wpGrpSzn.audition_cost = grpSzn.Audition_Cost__c;
        wpGrpSzn.audition_date = String.valueOf(grpSzn.Audition_Date__c);
        wpGrpSzn.audition_location = grpSzn.Audition_Location__c;
        wpGrpSzn.person_incharge = grpSzn.Championships_Contact__c;
        wpGrpSzn.notes_or_comments = grpSzn.Championships_Notes_and_Comments__c;

        if (grpSzn.Combined_Schools__c != null && grpSzn.Combined_Schools__c == true) {
          wpGrpSzn.combined_schools = '1';
        } else {
          wpGrpSzn.combined_schools = '0';
        }
        //wpGrpSzn.costume_design_vid = grpSzn.Costume_Design__c;
        wpGrpSzn.notes = grpSzn.Description__c;
        wpGrpSzn.director = grpSzn.Director__c;
        wpGrpSzn.classname = grpSzn.Division_Class__c;
        wpGrpSzn.cell1 = grpSzn.Event_Cell_Phone_1__c;
        wpGrpSzn.cell2 = grpSzn.Event_Cell_Phone_2__c;

        if (grpSzn.General_Liability__c != null && grpSzn.General_Liability__c == true) {
          wpGrpSzn.general_liability = '1';
        } else {
          wpGrpSzn.general_liability = '0';
        }
        wpGrpSzn.general_liability_expiry = String.valueOf(grpSzn.General_Liability_Expiration__c);

        if (grpSzn.Insurance__c != null && grpSzn.Insurance__c == true) {
          wpGrpSzn.insurance = '1';
        } else {
          wpGrpSzn.insurance = '0';
        }
        wpGrpSzn.insurance_expiry = String.valueOf(grpSzn.Insurance_Expiration__c);
        wpGrpSzn.marching_member = grpSzn.Marching_Members__c;
        wpGrpSzn.avg_age = grpSzn.Members_Average_Age__c;

        if (grpSzn.Music_License_Form__c != null && grpSzn.Music_License_Form__c == true) {
          wpGrpSzn.music_license_form = '1';
        } else {
          wpGrpSzn.music_license_form = '0';
        }
        wpGrpSzn.fullname = grpSzn.Group_Name__c;
        wpGrpSzn.show_description = grpSzn.Notes_and_Comments__c;
        wpGrpSzn.number_of_nights = Integer.valueOf(grpSzn.Number_of_Nights__c);
        wpGrpSzn.number_of_rooms = Integer.valueOf(grpSzn.Number_of_Rooms__c);

        if (grpSzn.Processing_Fee__c != null && grpSzn.Processing_Fee__c == 'Paid') {
          wpGrpSzn.membership_paid = '1';
        } else {
          wpGrpSzn.membership_paid = '0';
        }
        //wpGrpSzn.set_design_vid = grpSzn.Set_Design__c;
        wpGrpSzn.show_title = grpSzn.Show_Title__c;
        wpGrpSzn.staff = grpSzn.Staff__c;
        wpGrpSzn.transportation = grpSzn.Travel_Method__c;
        if (grpSzn.University__c != null) {
          wpGrpSzn.is_university = grpSzn.University__c ? '1' : '0';
        }

        Account groupAccount = accounts.get(grpSzn.Group__c);
        if (groupAccount != null) {
          wpGrpSzn.unitid = groupAccount.WP_Unit_Id__c;
        }

        if (String.isNotBlank(grpSzn.Independent_Management_Contact_1__c)) {
          Contact imcContact = contacts.get(grpSzn.Independent_Management_Contact_1__c);

          if (imcContact != null) {
            wpGrpSzn.imc_first_name = imcContact.Name;
            wpGrpSzn.imc_first_email = imcContact.Email;
            wpGrpSzn.imc_first_phone = imcContact.Phone;
          }
        }

        if (String.isNotBlank(grpSzn.Independent_Management_Contact_2__c)) {
          Contact imcContact = contacts.get(grpSzn.Independent_Management_Contact_2__c);

          if (imcContact != null) {
            wpGrpSzn.imc_second_name = imcContact.Name;
            wpGrpSzn.imc_second_email = imcContact.Email;
            wpGrpSzn.imc_second_phone = imcContact.Phone;
          }
        }
        if (String.isNotBlank(grpSzn.Independent_Management_Contact_3__c)) {
          Contact imcContact = contacts.get(grpSzn.Independent_Management_Contact_3__c);

          if (imcContact != null) {
            wpGrpSzn.imc_third_name = imcContact.Name;
            wpGrpSzn.imc_third_email = imcContact.Email;
            wpGrpSzn.imc_third_phone = imcContact.Phone;
          }
        }

        if (String.isNotBlank(grpSzn.Financial_Contact__c)) {
          Contact financialContact = contacts.get(grpSzn.Financial_Contact__c);

          if (financialContact != null) {
            wpGrpSzn.financial_contact_id = financialContact.Wordpress_Id__c;
            wpGrpSzn.financial_contact_name = financialContact.Name;
            wpGrpSzn.financial_contact_email = financialContact.Email;
            wpGrpSzn.financial_contact_city = financialContact.MailingCity;
            wpGrpSzn.financial_contact_state = financialContact.MailingState;
            wpGrpSzn.financial_contact_zip = financialContact.MailingPostalCode;
          }
        }

        if (String.isNotBlank(grpSzn.Booster_Group_Legal_Name__c)) {
          Account boosterAccount = accounts.get(grpSzn.Booster_Group_Legal_Name__c);

          if (boosterAccount != null) {
            wpGrpSzn.sponsoring_organization_name = boosterAccount.Name;
          }
        }

        if (String.isNotBlank(grpSzn.Primary_Contact__c)) {
          wpGrpSzn.primary_contact_id = contacts.get(grpSzn.Primary_Contact__c).Wordpress_Id__c;
        }
        if (String.isNotBlank(grpSzn.Secondary_Contact__c)) {
          wpGrpSzn.secondary_contact_id = contacts.get(grpSzn.Secondary_Contact__c).Wordpress_Id__c;
        }

        if (grpSzn.Master_Agreement__c != null && grpSzn.Master_Agreement__c == true) {
          if (
            String.isNotBlank(grpSzn.Division_Class__c) &&
            grpSzn.Division_Class__c.containsIgnoreCase('independent')
          ) {
            wpGrpSzn.liability_and_media_release_form = '1';
            wpGrpSzn.letter_received = '0';
          } else if (
            String.isNotBlank(grpSzn.Division_Class__c) &&
            grpSzn.Division_Class__c.containsIgnoreCase('scholastic')
          ) {
            wpGrpSzn.letter_received = '1';
            wpGrpSzn.liability_and_media_release_form = '0';
          }
        } else {
          if (
            String.isNotBlank(grpSzn.Division_Class__c) &&
            grpSzn.Division_Class__c.containsIgnoreCase('independent')
          ) {
            wpGrpSzn.liability_and_media_release_form = '0';
          } else if (
            String.isNotBlank(grpSzn.Division_Class__c) &&
            grpSzn.Division_Class__c.containsIgnoreCase('scholastic')
          ) {
            wpGrpSzn.letter_received = '0';
          }
        }

        if (oldGrpSzn != null && grpSzn.Division_Class__c != oldGrpSzn.Division_Class__c) {
          groupSeasonsWithEventClassesToUpdate.put(grpSzn.Id, grpSzn);
        }

        grpSznList.add(wpGrpSzn);
      }
    }

    // Outside for loop
    if (!groupSeasonsWithEventClassesToUpdate.isEmpty()) {
      updateGroupSeasonEventClass(groupSeasonsWithEventClassesToUpdate);
    }

    if (!grpSznList.isEmpty()) {
      return JSON.serialize(grpSznList);
    } else {
      return null;
    }
  }
}