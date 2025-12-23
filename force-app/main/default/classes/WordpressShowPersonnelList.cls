public without sharing class WordpressShowPersonnelList extends WordpressBaseList implements WordpressListModel {
  public WordpressPagination pagination;
  public List<WordpressShowPersonnel> data;

  public override WordpressPagination getPagination() {
    return pagination;
  }

  public override void processExportRecords() {
    List<String> contactWpIds = new List<String>();
    List<String> eventWpIds = new List<String>();
    for (WordpressShowPersonnel wsp : data) {
      if (wsp.wp_id != null) {
        contactWpIds.add(wsp.wp_id);
      }
      if (wsp.event_ids != null && !wsp.event_ids.isEmpty()) {
        eventWpIds.addAll(wsp.event_ids);
      }
    }

    Map<String, Contact> wpIdWithContactMap = new Map<String, Contact>();
    Map<String, Show__c> wpIdWithShowMap = new Map<String, Show__c>();

    for (Contact c : [
      SELECT Wordpress_Id__c
      FROM Contact
      WHERE Wordpress_Id__c IN :contactWpIds
    ]) {
      wpIdWithContactMap.put(c.Wordpress_Id__c, c);
    }

    for (Show__c s : [
      SELECT Wordpress_Id__c, Event__r.Wordpress_Id__c
      FROM Show__c
      WHERE Event__r.Wordpress_Id__c IN :eventWpIds
    ]) {
      wpIdWithShowMap.put(s.Event__r.Wordpress_Id__c, s);
    }

    Map<String, Show_Personnel__c> showPersonnelMap = new Map<String, Show_Personnel__c>();
    for (Show_Personnel__c showPersonnel : [
      SELECT
        Contact__c,
        Show__c,
        Show__r.Wordpress_Id__c,
        Type__c,
        Wordpress_Id__c
      FROM Show_Personnel__c
    ]) {
      showPersonnelMap.put(showPersonnel.Wordpress_Id__c, showPersonnel);
    }

    List<Show_Personnel__c> showPersonnelToInsert = new List<Show_Personnel__c>();
    Map<Id, Show_Personnel__c> showPersonnelToUpdate = new Map<Id, Show_Personnel__c>();

    for (WordpressShowPersonnel wsp : data) {
      if (
        wsp.event_ids != null && !wsp.event_ids.isEmpty() &&
        wsp.wp_id != null
      ) {
        for (String wpEventId : wsp.event_ids) {
          Contact relatedContact = wpIdWithContactMap.get(wsp.wp_id);
          Show__c relatedShow = wpIdWithShowMap.get(wpEventId);
          Show_Personnel__c showPersonnel = null;

          if (
            wsp.umeta_id != null &&
            relatedShow != null &&
            relatedContact != null
          ) {
            // Get the matching show personnel if one exists
            showPersonnel = showPersonnelMap.get(
              relatedShow.Id +
              '-' +
              wsp.umeta_id
            );
          }

          if (showPersonnel == null) {
            showPersonnel = new Show_Personnel__c();
            showPersonnelToInsert.add(showPersonnel);
          } else {
            showPersonnelToUpdate.put(showPersonnel.Id, showPersonnel);
          }

          showPersonnel.Wordpress_Id__c = wsp.umeta_id;
          showPersonnel.Contact__c = relatedContact.Id;
          showPersonnel.Show__c = relatedShow.Id;
          showPersonnel.Type__c = 'Judge Personnel';
          showPersonnel.Last_Sync_Time__c = Datetime.now();

          if (showPersonnel.Id == null && showPersonnel.Show__c == null) {
            // Remove from showPersonnelToInsert since required fields is missing.
            for (Integer i = 0; i < showPersonnelToInsert.size(); i++) {
              if (showPersonnelToInsert.get(i) == showPersonnel) {
                showPersonnelToInsert.remove(i);
                break;
              }
            }
          }
        }
      }
    }

    if (!showPersonnelToInsert.isEmpty()) {
      insert showPersonnelToInsert;
    }
    if (!showPersonnelToUpdate.isEmpty()) {
      update showPersonnelToUpdate.values();
    }
  }
}