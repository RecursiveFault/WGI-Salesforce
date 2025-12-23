public without sharing class WordpressShowImportBuilder extends WordpressImportBuilder {
  public WordpressShowImportBuilder(Map<Id, sObject> recordMap, Map<Id, sObject> oldRecordMap) {
    super(recordMap, oldRecordMap, 'shows');
  }

  public override String getExternalIdFieldName() {
    return Show__c.Wordpress_Id__c.getDescribe().getName();
  }

  public override String buildImportData() {
    Map<Id, Show__c> showMap = (Map<Id, Show__c>) this.getRecordMap();
    Map<Id, Show__c> oldShowMap = (Map<Id, Show__c>) this.getOldRecordMap();
    List<WordpressShow> showList = new List<WordpressShow>();
    List<Id> eventIdsToQuery = new List<Id>();
    Set<Id> facilitiesToQuery = new Set<Id>();

    for (Show__c show : showMap.values()) {
      if (String.isNotBlank(show.Event__c)) {
        eventIdsToQuery.add(show.Event__c);
      }
      if (String.isNotBlank(show.Venue__c)) {
        facilitiesToQuery.add(show.Venue__c);
      }
    }

    List<Event__c> events = [SELECT Id, Wordpress_Id__c FROM Event__c WHERE Id IN :eventIdsToQuery];

    Map<Id, Account> venues = new Map<Id, Account>(
      [
        SELECT Id, Name, WP_Org_Id__c, Wordpress_Id__c
        FROM Account
        WHERE Id IN :facilitiesToQuery AND Venue__c = true
      ]
    );

    for (Show__c show : showMap.values()) {
      Show__c oldShow = oldShowMap != null ? oldShowMap.get(show.Id) : null;
      if (
        oldShow == null ||
        show.Classes__c != oldShow.Classes__c ||
        show.Venue__c != oldShow.Venue__c ||
        show.Judges_Panel__c != oldShow.Judges_Panel__c ||
        show.Except_for_SA_Units__c != oldShow.Except_for_SA_Units__c ||
        show.Start_Time__c != oldShow.Start_Time__c ||
        show.Show_Date__c != oldShow.Show_Date__c ||
        show.Name != oldShow.Name ||
        show.Sub_Type__c != oldShow.Sub_Type__c ||
        show.Type__c != oldShow.Type__c ||
        show.Status__c != oldShow.Status__c ||
        show.Capacity__c != oldShow.Capacity__c
      ) {
        WordpressShow wpShow = new WordpressShow();

        if (String.isNotBlank(show.Classes__c)) {
          wpShow.classes = semiColonToCommaDelimited(show.Classes__c);
        }

        if (String.isNotBlank(show.Venue__c) && venues.containsKey(show.Venue__c)) {
          String venueName = venues.get(show.Venue__c).Name;
          wpShow.facility_sitename = String.isNotBlank(venueName) ? venueName : '';

          if (String.isNotBlank(venues.get(show.Venue__c).WP_Org_Id__c)) {
            wpShow.fid = venues.get(show.Venue__c).WP_Org_Id__c;
          } else if (
            String.isNotBlank(venues.get(show.Venue__c).Wordpress_Id__c) &&
            venues.get(show.Venue__c).Wordpress_Id__c.contains('Facility')
          ) {
            String facilityId = venues.get(show.Venue__c).Wordpress_Id__c.split('_')[1];
            wpShow.fid = facilityId;
          }
        }
        wpShow.judge_panel = show.Judges_Panel__c != null ? show.Judges_Panel__c : '';
        wpShow.limit_units = show.Capacity__c != null ? Integer.valueOf(show.Capacity__c) : null;
        wpShow.SAException = show.Except_for_SA_Units__c ? 1 : 0;
        wpShow.schedule_time = show.Start_Time__c;
        wpShow.sf_id = show.Id;
        wpShow.show_date = show.Show_Date__c;
        wpShow.show_name = show.Name;
        if (String.isNotBlank(show.Sub_Type__c)) {
          if (show.Sub_Type__c == 'Prelims') {
            wpShow.show_subtype = '0';
          } else if (show.Sub_Type__c == 'Semis') {
            wpShow.show_subtype = '1';
          } else if (show.Sub_Type__c == 'Finals') {
            wpShow.show_subtype = '2';
          }
        }
        wpShow.show_type = String.isNotBlank(show.Type__c) ? show.Type__c : '';
        wpShow.showid = String.isNotBlank(show.Wordpress_Id__c)
          ? Integer.valueOf(show.wordpress_Id__c)
          : null;
        wpShow.status = String.isNotBlank(show.Status__c) ? show.Status__c : '';

        for (Event__c evt : events) {
          if (show.Event__c == evt.Id) {
            wpShow.eventid = evt.Wordpress_Id__c;
            break;
          }
        }

        if (String.isNotBlank(wpShow.eventid)) {
          showList.add(wpShow);
        }
      }
    }

    if (!showList.isEmpty()) {
      return JSON.serialize(showList);
    } else {
      return null;
    }
  }

  /**
   * Returns a comma-delimited string of class names to be stored in Wordpress.
   *
   * @param classes - A string of class names delimited by semi-colons
   * @return A string of classes delimited by commas.
   */
  private static String semiColonToCommaDelimited(String classes) {
    String commaDelimitedString = ',';
    if (classes.contains(';')) {
      List<String> classList = classes.split(';');
      commaDelimitedString += String.join(classList, ',');
      commaDelimitedString += ',';
    } else {
      commaDelimitedString += classes + ',';
    }

    return commaDelimitedString;
  }
}