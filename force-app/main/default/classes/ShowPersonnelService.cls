public class ShowPersonnelService {
  private static void addPersonnelToShowJudgeField(
    Show__c show,
    String fieldAPIName,
    String contactName
  ) {
    String unsplitJudges = (String) show.get(fieldAPIName);
    Set<String> judges = show.get(fieldAPIName) != null
      ? new Set<String>(unsplitJudges.split('; '))
      : new Set<String>();
    judges.add(contactName);
    show.put(fieldAPIName, String.join(new List<String>(judges), '; '));
  }

  public static void validateContactIsJudge(List<Show_Personnel__c> showPersonnelList) {
    Set<String> contactIds = new Set<String>();
    for (Show_Personnel__c showPersonnel : showPersonnelList) {
      contactIds.add(showPersonnel.Contact__c);
    }

    Map<Id, Contact> contactMap = new Map<Id, Contact>(
      [SELECT WGI_Judge_Status__c, Circuit_Judge_Status__c FROM Contact WHERE Id IN :contactIds]
    );

    for (Show_Personnel__c showPersonnel : showPersonnelList) {
      if (
        (showPersonnel.Type__c == 'Judge Personnel' || showPersonnel.Type__c == 'TP Judge') &&
        (contactMap.get(showPersonnel.Contact__c).WGI_Judge_Status__c == null ||
        contactMap.get(showPersonnel.Contact__c).WGI_Judge_Status__c == 'None')
      ) {
        showPersonnel.addError('The selected Contact is not defined as a Judge.');
      }
    }
  }

  // Description: Runs when a Show Personnel record is inserted, updated, deleted, or undeleted.
  // This method will populate the judge fields on the associated Show object with the names of the
  // Contacts that are related to the Show Personnel records
  // Assumptions: None.
  public static void populateShowJudges(
    List<Show_Personnel__c> showPersonnelList,
    Map<Id, Show_Personnel__c> oldMap
  ) {
    Set<Id> showIdsToUpdate = new Set<Id>();

    for (Show_Personnel__c showPersonnel : showPersonnelList) {
      Show_Personnel__c oldPersonnel = (oldMap != null ? oldMap.get(showPersonnel.Id) : null);
      if (
        oldPersonnel == null ||
        showPersonnel.Type__c != oldPersonnel.Type__c ||
        showPersonnel.Contact__c != oldPersonnel.Contact__c
      ) {
        showIdsToUpdate.add(showPersonnel.Show__c);
      }
    }

    List<Show__c> showsToUpdate = [
      SELECT
        Id,
        Name,
        Judge_s__c,
        TP_Judge_s__c,
        (SELECT Id, Type__c, Contact__r.Name FROM Show_Personnel__r)
      FROM Show__c
      WHERE Id IN :showIdsToUpdate
    ];

    if (showsToUpdate != null && !showsToUpdate.isEmpty()) {
      for (Show__c show : showsToUpdate) {
        // Clear out judge rollup fields
        show.Judge_s__c = null;
        show.TP_Judge_s__c = null;
        for (Show_Personnel__c currentPersonnel : show.Show_Personnel__r) {
          String contactName = currentPersonnel.Contact__r.Name;

          if (currentPersonnel.Type__c != null && currentPersonnel.Type__c != '') {
            // Split this Show Personnel's types into a list to iterate over.
            List<String> currentPersonnelTypes = currentPersonnel.Type__c.split(';');

            for (String showPersonnelType : currentPersonnelTypes) {
              switch on showPersonnelType {
                when 'Judge Personnel' {
                  addPersonnelToShowJudgeField(show, 'Judge_s__c', contactName);
                }
                when 'TP Judge' {
                  addPersonnelToShowJudgeField(show, 'TP_Judge_s__c', contactName);
                }
                when else {
                  continue;
                }
              }
            }
          }
        }
      }

      try {
        // UPDATE :: Show__c
        update showsToUpdate;
      } catch (DmlException e) {
      }
    }
  }

  public static void handleSharingOnInsert(List<Show_Personnel__c> personnel) {
    Set<Id> personnelIds = new Set<Id>();

    for (Show_Personnel__c sp : personnel) {
      if (sp.Contact__c != null) {
        personnelIds.add(sp.Id);
      }
    }

    List<Event__Share> shareRecordsToInsert = new List<Event__Share>();
    for (Show_Personnel__c sp : [
      SELECT Id, Contact__r.Experience_Cloud_User__c, Show__r.Event__c
      FROM Show_Personnel__c
      WHERE Id IN :personnelIds
    ]) {
      if (sp.Contact__r.Experience_Cloud_User__c != null) {
        Event__Share shareRec = new Event__Share();
        shareRec.AccessLevel = 'Read';
        shareRec.ParentId = sp.Show__r.Event__c;
        shareRec.RowCause = Schema.Event__Share.rowCause.Contest_Administrator__c;
        shareRec.UserOrGroupId = sp.Contact__r.Experience_Cloud_User__c;
        shareRecordsToInsert.add(shareRec);
      }
    }
    if (!shareRecordsToInsert.isEmpty()) {
      insert shareRecordsToInsert;
    }
  }

  public static void handleSharingOnUpdate(
    List<Show_Personnel__c> personnel,
    Map<Id, Show_Personnel__c> oldMap
  ) {
    List<Show_Personnel__c> newPersonnelRecords = new List<Show_Personnel__c>();
    List<Show_Personnel__c> oldPersonnelRecords = new List<Show_Personnel__c>();

    for (Show_Personnel__c sp : personnel) {
      Show_Personnel__c old = oldMap.get(sp.Id);
      if (old.Show__c != sp.Show__c || old.Contact__c != sp.Contact__c) {
        newPersonnelRecords.add(sp);
        oldPersonnelRecords.add(old);
      }
    }

    if (!newPersonnelRecords.isEmpty()) {
      handleSharingOnInsert(newPersonnelRecords);
    }
    if (!oldPersonnelRecords.isEmpty()) {
      handleSharingOnDelete(oldPersonnelRecords);
    }
  }

  public static void handleSharingOnDelete(List<Show_Personnel__c> personnel) {
    Set<Id> conIds = new Set<Id>();
    Set<Id> showIds = new Set<Id>();
    Set<Id> userIds = new Set<Id>();
    Set<Id> eventIds = new Set<Id>();
    Map<Id, Id> conIdToUserId = new Map<Id, Id>();
    Map<Id, Id> showIdToEventId = new Map<Id, Id>();

    for (Show_Personnel__c sp : personnel) {
      conIds.add(sp.Contact__c);
      showIds.add(sp.Show__c);
    }

    for (Contact con : [
      SELECT Id, Experience_Cloud_User__c
      FROM Contact 
      WHERE Id IN :conIds
      AND Experience_Cloud_User__c != null
    ]) {
      conIdToUserId.put(con.Id, con.Experience_Cloud_User__c);
      userIds.add(con.Experience_Cloud_User__c);
    }

    for (Show__c show : [
      SELECT Id, Event__c
      FROM Show__c 
      WHERE Id IN :showIds
      AND Event__c != null
    ]) {
      showIdToEventId.put(show.Id, show.Event__c);
      eventIds.add(show.Event__c);
    }

    // put together an list of existing pairings of user ids and event ids 
    Map<Id, Set<Id>> userIdToEventIds = new Map<Id, Set<Id>>();
    for (Show_Personnel__c sp : personnel) {
      Id userId = conIdToUserId.get(sp.Contact__c);
      Id eventId = showIdToEventId.get(sp.Show__c);
      if (userId != null && eventId != null) {
        Set<Id> eventSet = userIdToEventIds.get(userId);
        if (eventSet == null) {
          eventSet = new Set<Id>();
        }
        eventSet.add(eventId);
        userIdToEventIds.put(userId, eventSet);
      }
    }
    
    List<Event__Share> sharesToDelete = new List<Event__share>();
    for (Event__share es : [
      SELECT Id, UserOrGroupId, RowCause, ParentId
      FROM Event__share
      WHERE
        UserOrGroupId IN :userIds
        AND ParentId IN :eventIds
        AND RowCause = :Schema.Event__Share.rowCause.Contest_Administrator__c
    ]) {
      if (!userIdToEventIds.isEmpty()) {
        Set<Id> tempSet = userIdToEventIds.get(es.UserOrGroupId);
        if (tempSet.contains(es.ParentId)) {
          sharesToDelete.add(es);
        }
      } else {
        sharesToDelete.add(es);
      }
    }
    
    if (!sharesToDelete.isEmpty()) {
      delete sharesToDelete;
    }
  }
}