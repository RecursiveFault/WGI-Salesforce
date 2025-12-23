public without sharing class WGI_Directors_RegistrationCtrl {
  
  /**
   * Description: getContactFromUser returns a user record with all the contact fields needed for the
   * registration form.
  **/
  @AuraEnabled(cacheable=true)
  public static User getContactFromUser(){
    Id userId = UserInfo.getUserId();
    return [SELECT Id, ContactId, Contact.FirstName, Contact.LastName, Contact.Email, Contact.Phone, Contact.MailingCountry, Contact.MailingStreet, Contact.MailingCity, Contact.MailingState, Contact.MailingPostalCode FROM User WHERE Id = :userId];
  }

  /**
   * Description: Returns a list of groups that are eligible for event registration.
   */
  @AuraEnabled(cacheable=true)
  public static List<WGI_Directors_Models.WGIGroup> getMyGroups(){
    List<WGI_Directors_Models.WGIGroup> groups = new List<WGI_Directors_Models.WGIGroup>();
    Id contactId = WGI_Portal_Utils.getContactId();

    for (Group_Season__c gs : [
      SELECT Id, Name, Division_Class__c, Division_Type__c, Group__c, Group__r.Short_Name__c, Season__c
      FROM Group_Season__c 
      WHERE (Primary_Contact__c = :contactId OR Financial_Contact__c = :contactId)
        AND Season__r.Start_Date__c <= :Date.today() 
        AND Season__r.End_Date__c > :Date.today()
        AND Group__r.Status__c = 'Active'
        AND ((Division_Class__c LIKE '%Independent%' 
              AND Independent_Management_Contact_1_Name__c != null 
              AND Independent_Management_Contact_1_Email__c != null
              AND Independent_Management_Contact_2_Name__c != null 
              AND Independent_Management_Contact_2_Email__c != null
              AND Independent_Management_Contact_3_Name__c != null 
              AND Independent_Management_Contact_3_Email__c != null 
              )
        OR((Division_Class__c LIKE '%Scholastic%' OR Division_Class__c LIKE '%Junior%')
              AND Group__r.Band_Director_Name__c != null
              AND Group__r.Band_Director_Email__c != null
          ))
      ORDER BY Division_Type__c ASC, Name ASC
    ]) {
      groups.add(new WGI_Directors_Models.WGIGroup(gs));
    }

    return groups;
  }

  /**
   * Description: isRegistrationClose returns a boolean indicating whether Event Registration is available
   * for the current season.
   * Registration_Closed__c -> is an override that will close registration whenever checked
   * Close_Registration_for_Season__c -> if close date less than or equal to today then registration is closed
  **/
  @AuraEnabled(cacheable=true)
  public static Boolean isRegistrationClosed(){
    Event_Registration_Settings__c evtRegSettings = Event_Registration_Settings__c.getOrgDefaults();
    return evtRegSettings.Registration_Closed__c;
  }

  /**
   * Description: getEventRegistrationInfo returns a list of all the settings and data needed for the event reg page
   * Info about the current tier that's open for registration
   * All events group by weekend and ordered alphabetically including pricing
   *
   **/
  @AuraEnabled
  public static WGI_Directors_Models.EventRegistration getEventRegistrationInfo(Id groupSeasonId){
    WGI_Directors_Models.EventRegistration evtRegInfo = new WGI_Directors_Models.EventRegistration();
    
    Event_Registration_Settings__c evtRegSettings = Event_Registration_Settings__c.getOrgDefaults();

    evtRegInfo = handleGroup(evtRegInfo, groupSeasonId);
    if (evtRegInfo.grp != null) {
      evtRegInfo = handleSettings(evtRegInfo, evtRegSettings);
      if (evtRegInfo.registration_open) {
        evtRegInfo = handleEvents(evtRegInfo);
        evtRegInfo = handleTermsAndConditions(evtRegInfo);
      }
    }

    return evtRegInfo;
  }

 /** Updated: handleSettings  **/

  private static WGI_Directors_Models.EventRegistration handleSettings(
    WGI_Directors_Models.EventRegistration evtRegInfo,
    Event_Registration_Settings__c evtRegSettings
){
    evtRegInfo.registration_open = false;
    evtRegInfo.all_events = new List<WGI_Directors_Models.EventGroup>();
    evtRegInfo.one_time_fee = evtRegInfo.include_one_time_fee ? evtRegSettings.One_Time_Registration_Fee__c : 0;

    // Division & Class (normalize class for tier timing)
    String division  = evtRegInfo.grp.group_division;   // "Color Guard" | "Percussion" | "Winds"
    String rawClass  = evtRegInfo.grp.group_class;      // e.g., "Independent Marching World"
    String baseClass = normalizeBaseClass(division, rawClass); // "World" | "Open" | "A" | "Regional A" | "Junior" | null

    // Tier windows (per division + class)
    Datetime tier1Open;
    Datetime tier2Open;
    Datetime tier3Open;

    Boolean isCG        = (division == 'Color Guard');
    Boolean isPercWinds = (division == 'Percussion' || division == 'Winds');

    // Tier 1
    if (isCG) {
        if      (baseClass == 'World')  tier1Open = evtRegSettings.Tier_1_Color_Guard_World__c;
        else if (baseClass == 'Open')   tier1Open = evtRegSettings.Tier_1_Color_Guard_Open__c;
        else if (baseClass == 'A')      tier1Open = evtRegSettings.Tier_1_Color_Guard_A__c;
        else                            tier1Open = null; // Regional A / Junior not opened by Tier 1
    } else if (isPercWinds) {
        if      (baseClass == 'World')  tier1Open = evtRegSettings.Tier_1_Perc_World__c;
        else if (baseClass == 'Open')   tier1Open = evtRegSettings.Tier_1_Perc_Open__c;
        else if (baseClass == 'A')      tier1Open = evtRegSettings.Tier_1_Perc_A__c;
        else                            tier1Open = null; // Regional A / Junior not opened by Tier 1
    }

    // Tier 2
    if (isCG) {
        if      (baseClass == 'World')  tier2Open = evtRegSettings.Tier_2_Color_Guard_World__c;
        else if (baseClass == 'Open')   tier2Open = evtRegSettings.Tier_2_Color_Guard_Open__c;
        else if (baseClass == 'A')      tier2Open = evtRegSettings.Tier_2_Color_Guard_A__c;
        else                            tier2Open = null; // Regional A / Junior not opened by Tier 2
    } else if (isPercWinds) {
        if      (baseClass == 'World')  tier2Open = evtRegSettings.Tier_2_Perc_World__c;
        else if (baseClass == 'Open')   tier2Open = evtRegSettings.Tier_2_Perc_Open__c;
        else if (baseClass == 'A')      tier2Open = evtRegSettings.Tier_2_Perc_A__c;
        else                            tier2Open = null; // Regional A / Junior not opened by Tier 2
    }

    // Tier 3 (currently Color Guard all-classes)
    if (isCG) {
        tier3Open = evtRegSettings.Tier_3_Color_Guard_All__c;
    }

    // Close + rate change
    evtRegInfo.registration_closes = isCG
        ? evtRegSettings.Close_Registration_for_Color_Guard__c
        : evtRegSettings.Close_Registration_for_Perc_Winds__c;
    evtRegInfo.rate_change_date = evtRegSettings.Rate_Change_Date__c;
    evtRegInfo.tier_one_opens   = tier1Open;
    evtRegInfo.tier_two_opens   = tier2Open;
    evtRegInfo.tier_three_opens = tier3Open;

    // Which tier are we in now? (respect close date first)
    Datetime nowTs = Datetime.now();
    if (evtRegInfo.registration_closes == null || nowTs >= evtRegInfo.registration_closes) {
        evtRegInfo.current_tier = 'Closed';
        evtRegInfo.registration_open = false;
        return evtRegInfo;
    }

    if (tier1Open != null && tier1Open <= nowTs && (tier2Open == null || nowTs < tier2Open)) {
        evtRegInfo.current_tier = 'Tier 1';
    } else if (tier2Open != null && tier2Open <= nowTs
            && ((tier3Open == null && nowTs < evtRegInfo.registration_closes) || (tier3Open != null && nowTs < tier3Open))) {
        evtRegInfo.current_tier = 'Tier 2';
    } else if (tier3Open != null && tier3Open <= nowTs && nowTs < evtRegInfo.registration_closes) {
        evtRegInfo.current_tier = 'Tier 3';
    } else {
        evtRegInfo.current_tier = 'Closed';
        evtRegInfo.registration_open = false;
    }
    
    // Can this group register now?

    if (evtRegInfo.current_tier != 'Closed') {
      Integer grp_tier = Integer.valueOf(evtRegInfo.grp.group_tier.substringAfter('Tier '));
      Integer cur_tier = Integer.valueOf(evtRegInfo.current_tier.substringAfter('Tier '));
      evtRegInfo.registration_open = evtRegInfo.current_tier != 'Closed' && cur_tier >= grp_tier;
    }

    return evtRegInfo;
  }

  private static WGI_Directors_Models.EventRegistration handleGroup(
    WGI_Directors_Models.EventRegistration evtRegInfo,
    Id groupSeasonId
  ) {
    List<Group_Season__c> grpSeasons = [
      SELECT Id, Season__c, Group__c, Group__r.Short_Name__c, Division_Class__c, Division_Type__c, Processing_Fee__c
      FROM Group_Season__c
      WHERE Id = :groupSeasonId
    ];

    if (!grpSeasons.isEmpty()) {
      evtRegInfo.grp = new WGI_Directors_Models.WGIGroup(grpSeasons[0]);
      evtRegInfo.include_one_time_fee = grpSeasons[0].Processing_Fee__c != 'Paid' && grpSeasons[0].Processing_Fee__c != 'Pending';
    }

    return evtRegInfo;
  }

  private static WGI_Directors_Models.EventRegistration handleTermsAndConditions(
    WGI_Directors_Models.EventRegistration evtRegInfo
  ) {
    evtRegInfo.terms_and_conditions = new List<WGI_Directors_Models.EventTerms>();

    for (Event_Registration_Terms_Conditions__mdt tc : [
      SELECT Terms_Conditions__c, Link_URL__c, Link_Label__c
      FROM Event_Registration_Terms_Conditions__mdt
      ORDER BY Order__c ASC NULLS LAST
    ]) {
      evtRegInfo.terms_and_conditions.add(new WGI_Directors_Models.EventTerms(tc));
    }

    return evtRegInfo;
  }

  private static WGI_Directors_Models.EventRegistration handleEvents(
    WGI_Directors_Models.EventRegistration evtRegInfo
  ) {
    Id seasonId = evtRegInfo.grp.season_id;
    Id groupSeasonId = evtRegInfo.grp.group_season_id;
    String groupDivision = '%' + evtRegInfo.grp.group_division + '%';
    String groupClass = evtRegInfo.grp.group_class;

    // Step 1: Pull existing registrations for the current group season
    Map<Id, Group_Season_Event__c> registeredEvents = new Map<Id, Group_Season_Event__c>();
    for (Group_Season_Event__c gse : [
      SELECT Id, Event__c, Registration_Status__c
      FROM Group_Season_Event__c
      WHERE Group_Season__c = :groupSeasonId
    ]) {
      registeredEvents.put(gse.Event__c, gse);
    }

    // Step 2: Find the capacity for events and eligibility based on division and class
    Map<Id, Boolean> eventCapacityMap = new Map<Id, Boolean>();
    for (Show__c show : [
      SELECT Id,
        Event__c,
        Color_Guard_Has_Capacity__c,
        Percussion_Has_Capacity__c,
        Winds_Has_Capacity__c,
        show_Closed_Entries__c,
        Name
      FROM Show__c
      WHERE Event__r.Season__c = :seasonId
        AND Status__c = 'Active'
        AND Classes__c INCLUDES (:groupClass)
        AND show_Closed_Entries__c = false
        AND Type__c LIKE :groupDivision
        AND Sub_Type__c = 'Prelims'
    ]) {
      Boolean showCapacity = false; // Default Value
      if (evtRegInfo.grp.group_division == 'Color Guard') {
        showCapacity = show.Color_Guard_Has_Capacity__c;
      } else if (evtRegInfo.grp.group_division == 'Percussion') {
        showCapacity = show.Percussion_Has_Capacity__c;
      } else if (evtRegInfo.grp.group_division == 'Winds') {
        showCapacity = show.Winds_Has_Capacity__c;
      }


      if (eventCapacityMap.containsKey(show.Event__c)) {
        Boolean evtCapacity = eventCapacityMap.get(show.Event__c);
        showCapacity = showCapacity || evtCapacity;
      }
      if (show.show_Closed_Entries__c == true) { // Override and set capacity to False if show is marked closed
        showCapacity = false;
      }
      eventCapacityMap.put(show.Event__c, showCapacity);
    }

    System.debug(eventCapacityMap);
    // Step 3: Pull the events that meet the above criteria
    Map<String, List<WGI_Directors_Models.EventInfo>> availableEvents = new Map<String, List<WGI_Directors_Models.EventInfo>>();
    for (Event__c evt : [
      SELECT
        Id,
        Name,
        Location__c,
        Start_Date__c,
        Number_of_Days__c,
        Registration_Fee__c,
        Late_Registration_Fee__c,
        Plus_Pass_Price__c,
        Division_Type__c,
        e_Actual_Registration_Cutoff_Datetime__c
      FROM Event__c
      WHERE Id IN :eventCapacityMap.keySet()
        AND e_Actual_Registration_Cutoff_Datetime__c > :Datetime.now()
      ORDER BY Start_Date__c ASC, Name ASC
    ]) {
      WGI_Directors_Models.EventInfo evtInfo = new WGI_Directors_Models.EventInfo(evt);
      evtInfo.event_price = evtRegInfo.rate_change_date > Date.today()
        ? evt.Registration_Fee__c
        : evt.Late_Registration_Fee__c;
      evtInfo.event_required = evtRegInfo.current_tier == 'Tier 1' && evt.Division_Type__c == 'World Championships';
      evtInfo.event_disabled = registeredEvents.containsKey(evt.Id);
      evtInfo.event_capacity = eventCapacityMap.get(evt.Id);
      evtInfo.event_css += evtInfo.event_disabled ? 'evt-disabled ' : '';
      evtInfo.event_css += evtInfo.event_required ? 'evt-required evt-selected ' : '';
      evtInfo.event_css += evtRegInfo.grp.css_class;

      String weekend = evt.Start_Date__c != null ? formatWeekend(evt.Start_Date__c) : 'TBD';
      List<WGI_Directors_Models.EventInfo> weekendEvents = availableEvents.containsKey(weekend)
        ? availableEvents.get(weekend)
        : new List<WGI_Directors_Models.EventInfo>();
      weekendEvents.add(evtInfo);
      availableEvents.put(weekend, weekendEvents);
    }
    // Step 4: Group for UI
    if (!availableEvents.isEmpty()) {
      for (String weekend : availableEvents.keySet()) {
        WGI_Directors_Models.EventGroup evtGrp = new WGI_Directors_Models.EventGroup();
        evtGrp.weekend = weekend;
        evtGrp.weekend_events = availableEvents.get(weekend);
        evtRegInfo.all_events.add(evtGrp);
      }
    }

    return evtRegInfo;
  }

  private static String formatWeekend(Date d) {
    Datetime sat = Datetime.newInstance(d.toStartOfWeek().addDays(6), Datetime.now().time());
    Datetime sun = Datetime.newInstance(d.toStartOfWeek().addDays(7), Datetime.now().time());
    return sat.format('MMM d') + ' - ' + sun.format('d');
  }

  @AuraEnabled
  public static void deleteFile(String Id) {
    ContentDocument contentDoc = [SELECT Id FROM ContentDocument WHERE Id = :Id LIMIT 1];
    delete contentDoc;
  }

  @AuraEnabled
  public static Id createFormSubmission(String formJSON, Id fsRecordId){
    WGI_Directors_Models.FormSubmission info = (WGI_Directors_Models.FormSubmission) JSON.deserialize(formJSON, WGI_Directors_Models.FormSubmission.class);

    Form_Submission__c fs = new Form_Submission__c();
    fs.Id = fsRecordId != null ? fsRecordId : null;
    fs.Test_Mode__c = info.test_mode;
    fs.Processing_Status__c = 'Inserted';
    fs.Submitted_On__c = Datetime.now();
    fs.Terms_Conditions__c = true;

    fs.Contact__c = info.contact_id;
    fs.Group__c = info.group_id;
    fs.Group_Season__c = info.group_season_id;

    fs.First_Name__c = info.first_name;
    fs.Last_Name__c = info.last_name;
    fs.Email__c = info.email;
    fs.Phone__c = info.phone_number;

    fs.Street__c = info.address;
    fs.City__c = info.city;
    fs.State_Province__c = info.state_province;
    fs.Zip_Postal_Code__c = info.zip_postal_code;
    fs.Country__c = info.country;

    fs.Payment_Method__c = info.payment_method;
    fs.One_Time_Fee__c = info.one_time_fee;
    fs.Event_Fees__c = info.event_price;
    fs.Plus_Pass_Fees__c = info.plus_pass_price;
    fs.Donation_Amount__c = info.donation_amount != null ? info.donation_amount : 0;
    fs.Total_Registration_Cost__c = info.total_price;

    fs.Form_Submission_JSON__c = JSON.serialize(info);
    fs.Events_JSON__c = JSON.serialize(info.events);

    String emailBody = '<table style="width: 450px;">';
    emailBody += '<tr><td><b>Item Description</b></td><td style="text-align: right;"><b>Cost</b></td></tr>';

    for (WGI_Directors_Models.EventInfo evt : info.events) {
      emailBody += '<tr><td style="min-width: 300px">';
      emailBody += '<b><i>' + Datetime.newInstance(evt.event_date, Datetime.now().time()).format('MMMM d, yyyy') + '</i></b><br/>';
      emailBody += evt.event_name;
      emailBody += evt.include_pluspass == true ? '<b> (PLUS pass)</b><br/>' : '<br/>';
      emailBody += '</td><td style="text-align: right;">';
      emailBody += evt.include_pluspass == true
      ? '$' + getCurrencyFormatting(Double.valueOf(evt.event_price) + Double.valueOf(evt.event_pluspass))
      : '$' + getCurrencyFormatting(Double.valueOf(evt.event_price));
      emailBody += '</td></tr>';
    }
    emailBody += '<tr><td>One-Time Fee: <br/>Event Fees: <br/>Scholarship Donation Amount: <br/><b>Grand Total: </b><br/></td><td style="text-align: right;">';
    emailBody += '$' + getCurrencyFormatting(info.one_time_fee) + '<br/>';
    emailBody += '$' + getCurrencyFormatting(info.event_price + info.plus_pass_price) + '<br/>';
    emailBody += '$' + getCurrencyFormatting(info.donation_amount) + '<br/>';
    emailBody += '<b>$' + getCurrencyFormatting(info.total_price) + '</b><br/>';
    emailBody += '</td></tr></table';

    fs.Email_Body_HTML__c = emailBody;

    upsert fs;

    return fs.Id;

  }

  private static String getCurrencyFormatting(Double amt) {
    String amt_formatted = String.valueOf(amt);
    if (amt_formatted.contains('.')) {
      return amt_formatted.substringBefore('.') + '.' + amt_formatted.substringAfter('.').rightPad(2, '0');
    } 
    return amt_formatted + '.00';
  }
  


  @AuraEnabled
  public static String chargePaymentMethod(Id fsRecordId) {
    Form_Submission__c fs = fetchFormSubmission(fsRecordId);
    submitPaymentAndProcessRegistration(fs);
    return fs.Name;
  }

  @AuraEnabled
  public static void handleCharge(Id fsRecordId){
    Form_Submission__c fs = fetchFormSubmission(fsRecordId);
    submitPaymentAndProcessRegistration(fs);
  }

  private static void submitPaymentAndProcessRegistration(Form_Submission__c fs) {
    if (fs.Payment_Method__c == 'Credit Card') {
      WGI_Directors_Models.EventRegistrationSubmission sub = new WGI_Directors_Models.EventRegistrationSubmission();
      sub.fs = fs;

      WGI_Directors_Models.PaymentResponse res = WGI_Directors_EvtRegController.submitPayment(sub);
      if (res.success) {
        WGI_Directors_EvtRegController.processRegistration(fs.Id);
      } else {
        fs.Has_Errors__c = true;
        fs.Errors__c = res.error;
        fs.Processing_Status__c = 'Errored';
        update fs;
        throw new System.AuraHandledException(res.error);
      }
    } else {
      try {
        WGI_Directors_EvtRegController.processRegistration(fs.Id);
      } catch (Exception e) {
        System.debug(e.getMessage());
        fs.Has_Errors__c = true;
        fs.Errors__c = e.getMessage();
        fs.Processing_Status__c = 'Errored';
        update fs;
      }
    }
  }

  private static Form_Submission__c fetchFormSubmission(Id fsRecordId) {
    String fsQuery =
      'SELECT ' +
      getQueryFields() +
      ' FROM Form_Submission__c WHERE Id = \'' +
      fsRecordId +
      '\'';
    List<Form_Submission__c> fsRecords = Database.query(fsQuery);

    Form_Submission__c fs = fsRecords.isEmpty() ? null : fsRecords[0];

    if (fs == null || fsRecordId == null) {
      throw new System.AuraHandledException(
        'Unable to find Form Submission: ' + fsRecordId
      );
    }

    return fs;
  }

  private static String getQueryFields() {
    Map<String, Schema.SObjectField> fieldMap = Schema.SObjectType.Form_Submission__c.fields.getMap();
    List<String> fields = new List<String>();
    for (Schema.SObjectField sObjField : fieldMap.values()) {
      Schema.DescribeFieldResult dfr = sObjField.getDescribe();
      fields.add(dfr.getName());
    }
    return String.join(fields, ',');
  }

  @AuraEnabled
  public static Check_Registration__mdt getCheckRegistrationMetadata() {
    return Check_Registration__mdt.getInstance('Default');
  }

// -------------------------------------------
// Helper: Division-aware base class parser
// -------------------------------------------
// Returns: "World" | "Open" | "A" | "Regional A" | "Junior" | null
private static String normalizeBaseClass(String divisionType, String divisionClass) {
    if (String.isBlank(divisionClass)) return null;

    String s = divisionClass.trim();
    // Strip org-type prefixes
    s = s.replaceAll('(?i)^Scholastic\\s+', '')
         .replaceAll('(?i)^Independent\\s+', '')
         .trim();

    // Division-specific decorations
    if (!String.isBlank(divisionType)) {
        if (divisionType.equalsIgnoreCase('Percussion')) {
            // “Independent Marching Open”, “Scholastic Concert World”, etc.
            s = s.replaceAll('(?i)^Marching\\s+', '')
                 .replaceAll('(?i)^Concert\\s+', '')
                 .trim();
        } else if (divisionType.equalsIgnoreCase('Winds')) {
            // “Independent Open Winds”, “Scholastic World Winds”, etc.
            s = s.replaceAll('(?i)\\s+Winds$', '').trim();
        }
        // Color Guard has no extra token to strip
    }

    // Canonical map
    if      (s.equalsIgnoreCase('World'))      return 'World';
    if      (s.equalsIgnoreCase('Open'))       return 'Open';
    if      (s.equalsIgnoreCase('A'))          return 'A';
    if      (s.equalsIgnoreCase('Regional A')) return 'Regional A';
    if      (s.equalsIgnoreCase('Junior'))     return 'Junior';
    if      (s.equalsIgnoreCase('Exhibition')) return null; // treat Exhibition as N/A
    return s; // fallback
}
}