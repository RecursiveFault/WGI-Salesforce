public inherited sharing class GroupSeasonEventService {
  public static void updateGroupSeasonEventDate(List<Group_Season_Event__c> groupSeasonEvents) {
    // Get a set of Event Ids to query.
    Set<Id> eventIds = new Set<Id>();
    for (Group_Season_Event__c groupSeasonEvent : groupSeasonEvents) {
      eventIds.add(groupSeasonEvent.Event__c);
    }

    Map<Id, Event__c> eventMap = new Map<Id, Event__c>(
      [SELECT Start_Date__c FROM Event__c WHERE Id IN :eventIds]
    );

    // Loop through Group Season Events and update their date based on the Event's date.
    for (Group_Season_Event__c groupSeasonEvent : groupSeasonEvents) {
      Event__c evt = eventMap.get(groupSeasonEvent.Event__c);
      if (evt.Start_Date__c != null) {
        groupSeasonEvent.Group_Season_Event_Date__c = evt.Start_Date__c;
      }
    }
  }

  public static void checkAttendingChampionshipsOnGroupSeason(
    List<Group_Season_Event__c> groupSeasonEvents,
    Map<Id, Group_Season_Event__c> oldMap
  ) {
    Set<Id> grpSeasonIds = new Set<Id>();
    for (Group_Season_Event__c gse : groupSeasonEvents) {
      Group_Season_Event__c old = oldMap != null && !oldMap.isEmpty() ? oldMap.get(gse.Id) : null;
      if (
        old == null ||
        (old != null &&
        (old.Event__c != gse.Event__c ||
        old.Registration_Status__c != gse.Registration_Status__c))
      ) {
        grpSeasonIds.add(gse.Group_Season__c);
      }
    }

    List<Group_Season__c> groupSeasons = [
      SELECT
        Id,
        Attending_Championships__c,
        (
          SELECT Id
          FROM Group_Season_Events__r
          WHERE
            Event__r.Division_Type__c = 'World Championships'
            AND (Registration_Status__c = 'Waitlisted'
            OR Registration_Status__c = 'Registered')
        )
      FROM Group_Season__c
      WHERE Id IN :grpSeasonIds
    ];

    List<Group_Season__c> groupSeasonsToUpdate = new List<Group_Season__c>();
    for (Group_Season__c gs : groupSeasons) {
      if (!gs.Group_Season_Events__r.isEmpty() && gs.Attending_Championships__c != true) {
        gs.Attending_Championships__c = true;
        groupSeasonsToUpdate.add(gs);
      } else if (gs.Group_Season_Events__r.isEmpty() && gs.Attending_Championships__c != false) {
        gs.Attending_Championships__c = false;
        groupSeasonsToUpdate.add(gs);
      }
    }

    if (!groupSeasonsToUpdate.isEmpty()) {
      update groupSeasonsToUpdate;
    }
  }

  public static void keepGroupSeasonShowFieldsInSync(
    Map<Id, Group_Season_Event__c> newMap,
    Map<Id, Group_Season_Event__c> oldMap
  ) {
    Set<Id> gseIds = new Set<Id>();

    for (Group_Season_Event__c gse : newMap.values()) {
      Group_Season_Event__c oldgse = !oldMap.isEmpty() ? oldMap.get(gse.Id) : null;
      if (
        oldgse != null &&
        (gse.Postmark_Date__c != oldgse.Postmark_Date__c ||
        gse.Plus_Pass__c != oldgse.Plus_Pass__c ||
        gse.Registration_Status__c != oldgse.Registration_Status__c ||
        gse.Division_Class__c != oldgse.Division_Class__c)
      ) {
        gseIds.add(gse.Id);
      }
    }

    if (!gseIds.isEmpty()) {
      List<Group_Season_Show__c> groupSeasonShowToUpdate = new List<Group_Season_Show__c>();
      List<Group_Season_Show__c> groupSeasonShows = [
        SELECT
          Deleted_Time__c,
          Division_Class__c,
          Postmark_Date__c,
          Plus_Pass__c,
          Group_Season_Event__c,
          Status__c,
          Withdrawn_Comment__c,
          Withdrawn_Special_Comments__c
        FROM Group_Season_Show__c
        WHERE Group_Season_Event__c IN :gseIds
      ];

      String withdrawnComment = '';
      String withdrawnSpecialComments = '';
      Datetime deletedTime = null;
      for (Group_Season_Show__c gss : groupSeasonShows) {
        if (gss.Status__c == 'Withdrawn') {
          withdrawnComment = gss.Withdrawn_Comment__c;
          withdrawnSpecialComments = gss.Withdrawn_Special_Comments__c;
          deletedTime = gss.Deleted_Time__c;
        }
      }

      Set<Id> groupSeasonShowsToSync = new Set<Id>();
      for (Group_Season_Show__c gss : groupSeasonShows) {
        Group_Season_Event__c gse = newMap.get(gss.Group_Season_Event__c);
        if (
          gse.Postmark_Date__c != gss.Postmark_Date__c ||
          gse.Plus_Pass__c != gss.Plus_Pass__c ||
          gse.Registration_Status__c != gss.Status__c ||
          gse.Division_Class__c != gss.Division_Class__c
        ) {
          gss.Postmark_Date__c = gse.Postmark_Date__c;
          gss.Plus_Pass__c = gse.Plus_Pass__c;
          gss.Status__c = gse.Registration_Status__c;

          if (gse.Division_Class__c != gss.Division_Class__c) {
            gss.Division_Class__c = gse.Division_Class__c;
            groupSeasonShowsToSync.add(gss.Id);
          }

          if (gse.Registration_Status__c == 'Withdrawn' && String.isNotBlank(withdrawnComment)) {
            gss.Withdrawn_Comment__c = withdrawnComment;

            if (String.isNotBlank(withdrawnSpecialComments)) {
              gss.Withdrawn_Special_Comments__c = withdrawnSpecialComments;
            }

            if (deletedTime != null) {
              gss.Deleted_Time__c = deletedTime;
            }
          }
          groupSeasonShowToUpdate.add(gss);
        }
      }

      if (!groupSeasonShowToUpdate.isEmpty()) {
        List<Database.SaveResult> results = Database.update(groupSeasonShowToUpdate);

        // Publish platform event to sync band director back to WP
        List<Force_WordPress_Sync_Event__e> wordpressSyncEvents = new List<Force_WordPress_Sync_Event__e>();

        for (Integer i = 0; i < results.size(); i++) {
          Database.SaveResult res = results[i];
          Group_Season_Show__c updatedGroupSeasonShow = groupSeasonShowToUpdate[i];

          if (!res.isSuccess()) {
            System.debug('Error updating Group Season Show: ' + updatedGroupSeasonShow);
            System.debug('Error: ' + res.getErrors());
          } else {
            System.debug('Successfully updated Group Season Show: ' + updatedGroupSeasonShow);
            Force_WordPress_Sync_Event__e syncEvent = new Force_WordPress_Sync_Event__e(
              Object_Id__c = updatedGroupSeasonShow.Id
            );
            wordpressSyncEvents.add(syncEvent);
          }
        }

        // Publish platform events.
        List<Database.SaveResult> platformEventResults = Eventbus.publish(wordpressSyncEvents);
        for (Integer i = 0; i < platformEventResults.size(); i++) {
          Database.SaveResult res = platformEventResults[i];
          Force_WordPress_Sync_Event__e platformEvent = wordpressSyncEvents[i];

          if (!res.isSuccess()) {
            System.debug('There was an error publishing a platform event: ' + platformEvent);
          } else {
            System.debug('Platform event sucessfully published: ' + platformEvent);
          }
        }
      }
    }
  }
}