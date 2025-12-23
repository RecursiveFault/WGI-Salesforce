public without sharing class WordpressEventImportBuilder extends WordpressImportBuilder {
  public WordpressEventImportBuilder(Map<Id, sObject> recordMap, Map<Id, sObject> oldRecordMap) {
    super(recordMap, oldRecordMap, 'events');
  }

  public override String getExternalIdFieldName() {
    return Event__c.Wordpress_Id__c.getDescribe().getName();
  }

  /**
   * Return the correct WordPress show type string based on what is passed in.
   *
   * @param showType - The type of show.
   * @return A string that represents the Wordpress show type.
   */
  private static String getWordpressShowType(String showType) {
    if (String.isNotBlank(showType)) {
      switch on showType {
        when 'Color Guard' {
          return 'Color Guard';
        }
        when 'Percussion' {
          return 'Percussion';
        }
        when 'Winds' {
          return 'Winds';
        }
        when 'Percussion and Winds' {
          return 'PercWinds';
        }
        when 'Color Guard and Winds' {
          return 'GuardWinds';
        }
        when 'Color Guard, Percussion, and Winds' {
          return 'All';
        }
        when else {
          return null;
        }
      }
    }
    return null;
  }

  public override String buildImportData() {
    Wordpress_API_Settings__c apiSettings = Wordpress_API_Settings__c.getInstance(
      Wordpress_Integration_Settings__c.getOrgDefaults().Mode__c
    );
    Map<Id, Event__c> eventMap = (Map<Id, Event__c>) this.getRecordMap();
    Map<Id, Event__c> oldEventMap = (Map<Id, Event__c>) this.getOldRecordMap();

    List<WordpressEvent> eventList = new List<WordpressEvent>();

    for (Event__c event : eventMap.values()) {
      Event__c oldEvent = oldEventMap != null ? oldEventMap.get(event.Id) : null;
      if (
        oldEvent == null ||
        event.Registration_Cutoff_Date__c != oldEvent.Registration_Cutoff_Date__c ||
        event.Name != oldEvent.Name ||
        event.Facebook_Event_Url__c != oldEvent.Facebook_Event_Url__c ||
        event.Location__c != oldEvent.Location__c ||
        event.Number_of_Days__c != oldEvent.Number_of_Days__c ||
        event.Division_Type__c != oldEvent.Division_Type__c ||
        event.Start_Date__c != oldEvent.Start_Date__c ||
        (event.Start_Date__c == null &&
        event.Event_Date__c != oldEvent.Event_Date__c) ||
        event.Status__c != oldEvent.Status__c ||
        event.Event_URL__c != oldEvent.Event_URL__c ||
        event.Show_Type__c != oldEvent.Show_Type__c ||
        event.Ticket_Comments__c != oldEvent.Ticket_Comments__c
      ) {
        WordpressEvent wpEvent = new WordpressEvent();
        if (String.isNotBlank(event.Event_URL__c)) {
          wpEvent.event_slug = event.Event_URL__c;
        }
        wpEvent.cutoff_date = event.Registration_Cutoff_Date__c;
        wpEvent.event_name = event.Name;
        wpEvent.eventid = String.isNotBlank(event.Wordpress_Id__c) ? event.Wordpress_Id__c : null;
        wpEvent.fb_event_url = event.Facebook_Event_Url__c;
        wpEvent.location = event.Location__c;
        wpEvent.status = event.Status__c;
        wpEvent.ticket_comment = event.Ticket_Comments__c;
        wpEvent.sf_id = event.Id;
        wpEvent.number_days = String.isNotBlank(event.Number_of_Days__c)
          ? Integer.valueOf(event.Number_of_Days__c)
          : null;
        wpEvent.show_type = getWordpressShowType(event.Show_Type__c);

        // Use Start_Date__c unless it's blank, then use Event_Date__c
        wpEvent.start_date = event.Start_Date__c != null
          ? event.Start_Date__c
          : event.Event_Date__c;

        // Set Event Type to match the options in the WordPress database.
        if (String.isNotBlank(event.Division_Type__c)) {
          switch on event.Division_Type__c {
            when 'Regional' {
              wpEvent.event_type = 'regional';
            }
            when 'Power Regionals' {
              wpEvent.event_type = 'power_regional';
            }
            when 'World Championships' {
              wpEvent.event_type = 'world_championships';
            }
            when 'International' {
              wpEvent.event_type = 'international';
            }
            when 'Virtual' {
              wpEvent.event_type = 'virtual';
            }
            when 'eShowcase' {
              wpEvent.event_type = 'eShowcase';
            }
            when else {
              wpEvent.event_type = '';
            }
          }
        }
        eventList.add(wpEvent);
      }
    }

    if (!eventList.isEmpty()) {
      return JSON.serialize(eventList);
    } else {
      return null;
    }
  }
}