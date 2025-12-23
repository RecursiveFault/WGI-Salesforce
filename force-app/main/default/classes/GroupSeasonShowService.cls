public inherited sharing class GroupSeasonShowService {
  /**
   * Loops through a Group Season's Group Season Shows to see if there are any that have a status of Registered.
   *
   * @param groupSeason - A Group Season to be analyzed.
   * @param groupSeasonEvents - A map of Group Season Events for the Group Season
   * @param eventToRemoveFrom - An Event Id
   * @return A true if the Group Season at least one Group Season Show with a Status of Registered. False otherwise.
   */
  @TestVisible
  private static Boolean keepCampaignMember(
    Group_Season__c groupSeason,
    Map<Id, Group_Season_Event__c> groupSeasonEvents,
    Id eventToRemoveFrom
  ) {
    if (!groupSeason.Group_Season_Shows__r.isEmpty()) {
      // Check to see if the Group Season has any registered Group Season Shows.
      for (Group_Season_Show__c tempGss : groupSeason.Group_Season_Shows__r) {
        Group_Season_Event__c relatedGroupSeasonEvent = groupSeasonEvents.get(
          tempGss.Group_Season_Event__c
        );

        if (
          tempGss.Status__c == 'Registered' &&
          relatedGroupSeasonEvent?.Event__c == eventToRemoveFrom
        ) {
          return true;
        }
      }
    }

    return false;
  }

  /**
   * Deletes Campaign Members for Group Season Shows that have their status updated to transferred, withdrawn, or cancelled.
   *
   * @param groupSeasonShows - An updated Group Season Show list to process.
   * @param oldMap - A map of old Group Season Show values
   * @param groupSeasonShowIds - A set of Group Season Show Ids to be used in a SOQL query filter.
   */
  public static void removeCampaignMembers(
    List<Group_Season_Show__c> groupSeasonShows,
    Map<Id, Group_Season_Show__c> oldMap,
    Set<Id> groupSeasonShowIds
  ) {
    List<CampaignMember> campMembers = [
      SELECT ContactId, Group_Season_Show__c
      FROM CampaignMember
      WHERE Group_Season_Show__c IN :groupSeasonShowIds
    ];

    // Get a set of Contact Ids for the Campaign Members
    Set<Id> campMemberContactIds = new Set<Id>();
    for (CampaignMember campMem : campMembers) {
      campMemberContactIds.add(campMem.ContactId);
    }

    // Query Group Seasons that have similar primary, secondary, or financial contacts.
    Map<Id, Group_Season__c> groupSeasons = new Map<Id, Group_Season__c>(
      [
        SELECT
          Primary_Contact__c,
          Secondary_Contact__c,
          Financial_Contact__c,
          (SELECT Status__c, Group_Season_Event__c FROM Group_Season_Shows__r)
        FROM Group_Season__c
        WHERE
          Primary_Contact__c IN :campMemberContactIds
          OR Secondary_Contact__c IN :campMemberContactIds
          OR Financial_Contact__c IN :campMemberContactIds
      ]
    );

    // Get a set of Group Season Event Ids to query.
    Set<Id> groupSeasonEventIds = new Set<Id>();
    for (Group_Season__c groupSeason : groupSeasons.values()) {
      if (!groupSeason.Group_Season_Shows__r.isEmpty()) {
        for (Group_Season_Show__c gss : groupSeason.Group_Season_Shows__r) {
          groupSeasonEventIds.add(gss.Group_Season_Event__c);
        }
      }
    }

    Map<Id, Group_Season_Event__c> groupSeasonEventMap = new Map<Id, Group_Season_Event__c>(
      [
        SELECT Event__c
        FROM Group_Season_Event__c
        WHERE Id IN :groupSeasonEventIds
      ]
    );

    List<CampaignMember> campaignMembersToDelete = new List<CampaignMember>();

    for (Group_Season_Show__c groupSeasonShow : groupSeasonShows) {
      Group_Season_Show__c oldGroupSeasonShow = oldMap.get(groupSeasonShow.Id);
      Group_Season_Event__c relatedGroupSeasonEvent = groupSeasonEventMap.get(
        groupSeasonShow.Group_Season_Event__c
      );

      if (
        oldGroupSeasonShow != null &&
        oldGroupSeasonShow.Status__c == 'Registered' &&
        (groupSeasonShow.Status__c == 'Transferred' ||
        groupSeasonShow.Status__c == 'Withdrawn' ||
        groupSeasonShow.Status__c == 'Waitlisted' ||
        groupSeasonShow.Status__c == 'Cancelled')
      ) {
        Boolean doNotDelete = false;

        // Remove related Campaign Members
        for (CampaignMember campMember : campMembers) {
          if (campMember.Group_Season_Show__c == groupSeasonShow.Id) {
            for (Group_Season__c groupSeason : groupSeasons.values()) {
              // Check to see if the Campaign Member exists in another active group.
              // Only check if the Campaign Member exists on another Group Season than the one they
              // are trying to be removed from.
              if (groupSeason.Id != groupSeasonShow.Group_Season__c) {
                if (groupSeason.Primary_Contact__c == campMember.ContactId) {
                  doNotDelete = keepCampaignMember(
                    groupSeason,
                    groupSeasonEventMap,
                    relatedGroupSeasonEvent.Event__c
                  );
                } else if (
                  groupSeason.Secondary_Contact__c == campMember.ContactId
                ) {
                  doNotDelete = keepCampaignMember(
                    groupSeason,
                    groupSeasonEventMap,
                    relatedGroupSeasonEvent.Event__c
                  );
                } else if (
                  groupSeason.Financial_Contact__c == campMember.ContactId
                ) {
                  doNotDelete = keepCampaignMember(
                    groupSeason,
                    groupSeasonEventMap,
                    relatedGroupSeasonEvent.Event__c
                  );
                }
              }
            }
            System.debug('DO NOT DELETE: ' + doNotDelete);
            if (doNotDelete == false) {
              campaignMembersToDelete.add(campMember);
            }
          }
        }
      }
    }

    if (!campaignMembersToDelete.isEmpty()) {
      delete campaignMembersToDelete;
    }
  }

  /**
   * This method creates a Campaign Member for the Primary Contact, Secondary Contact, and Financial on the related Group Season record.
   * This will also link the Campaign Member to the Campaign that was created by the associated Event.
   * If the Group Season Show was updated, a call is made to another method to see if any Campaign Members need to be removed from a Campaign.
   *
   * @param groupSeasonShows - A list of newly inserted Group Season Shows.
   * @param oldMap - A map of old Group Season Shows.
   */
  public static void createCampaignMembers(
    List<Group_Season_Show__c> groupSeasonShows,
    Map<Id, Group_Season_Show__c> oldMap
  ) {
    Set<Id> groupSeasonShowIds = new Set<Id>();
    for (Group_Season_Show__c gss : groupSeasonShows) {
      groupSeasonShowIds.add(gss.Id);
    }

    // Query the existing Camapign Members/.
    List<CampaignMember> campMembers = [
      SELECT CampaignId, ContactId, Group_Season_Show__c
      FROM CampaignMember
      WHERE Group_Season_Show__c IN :groupSeasonShowIds
    ];

    // Query Group Season Shows in order to get the related Group Season Events.
    List<Group_Season_Show__c> updatedGroupSeasonShows = [
      SELECT Group_Season__c, Group_Season_Event__c, Status__c
      FROM Group_Season_Show__c
      WHERE Id IN :groupSeasonShowIds
    ];

    Set<Id> groupSeasonsToQuery = new Set<Id>();
    Set<Id> groupSeasonEventsToQuery = new Set<Id>();
    for (Group_Season_Show__c gss : updatedGroupSeasonShows) {
      groupSeasonsToQuery.add(gss.Group_Season__c);
      groupSeasonEventsToQuery.add(gss.Group_Season_Event__c);
    }

    Map<Id, Group_Season_Event__c> groupSeasonEventMap = new Map<Id, Group_Season_Event__c>(
      [
        SELECT Event__c
        FROM Group_Season_Event__c
        WHERE Id IN :groupSeasonEventsToQuery
      ]
    );

    Set<Id> eventsToQuery = new Set<Id>();
    for (Group_Season_Event__c gse : groupSeasonEventMap.values()) {
      eventsToQuery.add(gse.Event__c);
    }

    // Query the related Events.
    Map<Id, Event__c> eventMap = new Map<Id, Event__c>(
      [SELECT Campaign__c FROM Event__c WHERE Id IN :eventsToQuery]
    );

    // Query the necessary Contacts from Group Seasons.
    Map<Id, Group_Season__c> groupSeasonMap = new Map<Id, Group_Season__c>(
      [
        SELECT Primary_Contact__c, Secondary_Contact__c, Financial_Contact__c
        FROM Group_Season__c
        WHERE Id IN :groupSeasonsToQuery
      ]
    );

    List<CampaignMember> campaignMembersToInsert = new List<CampaignMember>();

    for (Group_Season_Show__c groupSeasonShow : updatedGroupSeasonShows) {
      // Only create Campaign Members if the Group Season Show status is Registered or Waitlisted.
      if (
        groupSeasonShow.Status__c == 'Registered' ||
        groupSeasonShow.Status__c == 'Waitlisted'
      ) {
        Group_Season__c relatedGroupSeason = groupSeasonMap.get(
          groupSeasonShow.Group_Season__c
        );
        Group_Season_Event__c relatedGroupSeasonEvent = groupSeasonEventMap.get(
          groupSeasonShow.Group_Season_Event__c
        );
        Event__c relatedEvent = eventMap.get(relatedGroupSeasonEvent.Event__c);

        if (String.isNotBlank(relatedGroupSeason.Primary_Contact__c)) {
          CampaignMember campMember = new CampaignMember(
            ContactId = relatedGroupSeason.Primary_Contact__c,
            CampaignId = relatedEvent.Campaign__c,
            Status = 'Responded',
            Group_Season_Show__c = groupSeasonShow.Id
          );

          // Do not add duplicate Campaign Members
          Boolean doNotAdd = false;
          for (CampaignMember existingCampMem : campMembers) {
            if (
              campMember.ContactId == existingCampMem.ContactId &&
              campMember.CampaignId == existingCampMem.CampaignId &&
              campMember.Group_Season_Show__c ==
              existingCampMem.Group_Season_Show__c
            ) {
              doNotAdd = true;
              break;
            }
          }

          if (doNotAdd == false) {
            campaignMembersToInsert.add(campMember);
          }
        }

        if (String.isNotBlank(relatedGroupSeason.Secondary_Contact__c)) {
          CampaignMember campMember = new CampaignMember(
            ContactId = relatedGroupSeason.Secondary_Contact__c,
            CampaignId = relatedEvent.Campaign__c,
            Status = 'Responded',
            Group_Season_Show__c = groupSeasonShow.Id
          );

          // Do not add duplicate Campaign Members
          Boolean doNotAdd = false;
          for (CampaignMember existingCampMem : campMembers) {
            if (
              campMember.ContactId == existingCampMem.ContactId &&
              campMember.CampaignId == existingCampMem.CampaignId &&
              campMember.Group_Season_Show__c ==
              existingCampMem.Group_Season_Show__c
            ) {
              doNotAdd = true;
              break;
            }
          }

          if (doNotAdd == false) {
            campaignMembersToInsert.add(campMember);
          }
        }

        if (String.isNotBlank(relatedGroupSeason.Financial_Contact__c)) {
          CampaignMember campMember = new CampaignMember(
            ContactId = relatedGroupSeason.Financial_Contact__c,
            CampaignId = relatedEvent.Campaign__c,
            Status = 'Responded',
            Group_Season_Show__c = groupSeasonShow.Id
          );

          // Do not add duplicate Campaign Members
          Boolean doNotAdd = false;
          for (CampaignMember existingCampMem : campMembers) {
            if (
              campMember.ContactId == existingCampMem.ContactId &&
              campMember.CampaignId == existingCampMem.CampaignId &&
              campMember.Group_Season_Show__c ==
              existingCampMem.Group_Season_Show__c
            ) {
              doNotAdd = true;
              break;
            }
          }

          if (doNotAdd == false) {
            campaignMembersToInsert.add(campMember);
          }
        }
      }
    }

    if (!campaignMembersToInsert.isEmpty()) {
      List<Database.SaveResult> results = Database.insert(
        campaignMembersToInsert,
        false
      );

      for (Database.SaveResult res : results) {
        if (!res.isSuccess()) {
          System.debug('ERROR INSERTING CAMPAIGN MEMBER: ' + res.getErrors());
        }
      }
    }

    if (oldMap != null) {
      removeCampaignMembers(groupSeasonShows, oldMap, groupSeasonShowIds);
    }
  }

  public static void createGroupSeasonEvent(
    List<Group_Season_Show__c> gssList
  ) {
    Set<Id> gssIds = new Set<Id>();
    Set<Id> eventIds = new Set<Id>();
    Set<Id> groupSeasonIds = new Set<Id>();
    Map<Id, Group_Season_Show__c> groupSeasonShowMap = new Map<Id, Group_Season_Show__c>();

    for (Group_Season_Show__c gss : gssList) {
      gssIds.add(gss.Id);
    }

    if (!gssIds.isEmpty()) {
      for (Group_Season_Show__c gss : [
        SELECT
          Id,
          Name,
          Group_Season__c,
          Show__r.Event__c,
          Participation_Type__c,
          Group_Season__r.Division_Class__c,
          Plus_Pass__c,
          Postmark_Date__c,
          Status__c
        FROM Group_Season_Show__c
        WHERE Id IN :gssIds
      ]) {
        groupSeasonShowMap.put(gss.Id, gss);
        eventIds.add(gss.Show__r.Event__c);
        groupSeasonIds.add(gss.Group_Season__c);
      }

      Map<String, Group_Season_Event__c> eventsToGroupSeasonMap = new Map<String, Group_Season_Event__c>();
      for (Group_Season_Event__c gse : [
        SELECT
          Id,
          Event__c,
          Group_Season__c,
          Plus_Pass__c,
          Postmark_Date__c,
          Registration_Status__c
        FROM Group_Season_Event__c
        WHERE Event__c IN :eventIds AND Group_Season__c IN :groupSeasonIds
      ]) {
        eventsToGroupSeasonMap.put(
          String.valueOf(gse.Event__c) +
          '-' +
          String.valueOf(gse.Group_Season__c),
          gse
        );
      }

      Map<Id, Event__c> eventMap = new Map<Id, Event__c>(
        [SELECT Start_Date__c FROM Event__c]
      );

      Map<Group_Season_Show__c, Group_Season_Event__c> gseToInsert = new Map<Group_Season_Show__c, Group_Season_Event__c>();
      List<Group_Season_Show__c> gssToUpdate = new List<Group_Season_Show__c>();
      List<Group_Season_Event__c> gseToUpdate = new List<Group_Season_Event__c>();
      for (Group_Season_Show__c gss : groupSeasonShowMap.values()) {
        if (
          !eventsToGroupSeasonMap.isEmpty() &&
          eventsToGroupSeasonMap.get(
            gss.Show__r.Event__c +
            '-' +
            gss.Group_Season__c
          ) != null
        ) {
          Group_Season_Event__c gse = eventsToGroupSeasonMap.get(
            gss.Show__r.Event__c +
            '-' +
            gss.Group_Season__c
          );
          gss.Group_Season_Event__c = gse.Id;
          gss.Postmark_Date__c = gss.Postmark_Date__c != null
            ? gss.Postmark_Date__c
            : gse.Postmark_Date__c;
          gss.Plus_Pass__c = gss.Plus_Pass__c == true
            ? gss.Plus_Pass__c
            : gse.Plus_Pass__c;
          gss.Status__c = gss.Status__c != null
            ? gss.Status__c
            : gse.Registration_Status__c;

          if (
            (gss.Postmark_Date__c != null &&
            gss.Postmark_Date__c != gse.Postmark_Date__c) ||
            (gss.Plus_Pass__c == true &&
            gss.Plus_Pass__c != gse.Plus_Pass__c) ||
            (gss.Status__c != null &&
            gss.Status__c != gse.Registration_Status__c)
          ) {
            gse.Postmark_Date__c = gss.Postmark_Date__c != null
              ? gss.Postmark_Date__c
              : gse.Postmark_Date__c;
            gse.Plus_Pass__c = gss.Plus_Pass__c == true
              ? gss.Plus_Pass__c
              : gse.Plus_Pass__c;
            gse.Registration_Status__c = gss.Status__c != null
              ? gss.Status__c
              : gse.Registration_Status__c;
            gseToUpdate.add(gse);
          }
          gssToUpdate.add(gss);
        } else {
          Event__c evt = eventMap.get(gss.Show__r.Event__c);
          Group_Season_Event__c gse = new Group_Season_Event__c(
            Group_Season__c = gss.Group_Season__c,
            Event__c = gss.Show__r.Event__c,
            Registration_Status__c = gss.Status__c != null
              ? gss.Status__c
              : 'Registered',
            Registration_Date__c = Date.today(),
            Participant_Type__c = gss.Participation_Type__c,
            Division_Class__c = gss.Group_Season__r.Division_Class__c,
            Payment_Status__c = 'Pending',
            Plus_Pass__c = gss.Plus_Pass__c,
            Postmark_Date__c = gss.Postmark_Date__c,
            Group_Season_Event_Date__c = evt.Start_Date__c
          );
          gseToInsert.put(gss, gse);
        }
      }

      if (!gseToInsert.isEmpty()) {
        insert gseToInsert.values();

        for (Group_Season_Show__c gss : gseToInsert.keySet()) {
          gss.Group_Season_Event__c = gseToInsert.get(gss).Id;
          gssToUpdate.add(gss);
        }
      }
      if (!gssToUpdate.isEmpty()) {
        update gssToUpdate;
      }
      if (!gseToUpdate.isEmpty()) {
        update gseToUpdate;
      }
    }
  }

  /**
   * Creates an empty Performance record for each inserted Group Season Show and update's the Group Season Show's Performance lookup.
   *
   * @param groupSeasonShowMap - A map of newly inserted Group Season Shows.
   */
  public static void createPerformance(
    Map<Id, Group_Season_Show__c> groupSeasonShowMap
  ) {
    List<Performance__c> performances = new List<Performance__c>();
    List<Title__c> titlesToInsert = new List<Title__c>();
    List<Group_Season_Show__c> groupSeasonShowsToUpdate = new List<Group_Season_Show__c>();
    Set<Id> groupSeasonIds = new Set<Id>();

    // A map to track which Group Season Show causes a Performance to be created.
    Map<Id, Group_Season_Show__c> perfToGroupSeasonShowMap = new Map<Id, Group_Season_Show__c>();

    // A map to track which Group Season Show causes a Title to be created.
    Map<Id, List<Title__c>> groupSeasonToTitleMap = new Map<Id, List<Title__c>>();

    for (Group_Season_Show__c groupSeasonShow : groupSeasonShowMap.values()) {
      groupSeasonIds.add(groupSeasonShow.Group_Season__c);
    }

    // Get all existing Performances along with their song list and most recent Group Season Show.
    List<Performance__c> existingPerformances = [
      SELECT
        Group_Season__c,
        Locked__c,
        Show_Title__c,
        Status__c,
        Type__c,
        Wordpress_Id__c,
        Year__c,
        (
          SELECT
            Artist__c,
            CD_Title__c,
            Composer__c,
            Copyright_Owner__c,
            Length_Used__c,
            Licensing_Organization__c,
            Name,
            Original_Composition__c,
            Permission_to_Arrange__c,
            Public_Domain__c,
            Publisher_Arranger__c,
            Wordpress_Id__c,
            Music_Id__c
          FROM Songs__r
        ),
        (
          SELECT Group_Season__c, Performance__c, Show__c, Show_Date__c
          FROM Group_Season_Shows__r
          WHERE Show_Date__c <= TODAY
          ORDER BY Show_Date__c DESC
          LIMIT 1
        )
      FROM Performance__c
      WHERE Group_Season__c IN :groupSeasonIds
    ];

    for (Group_Season_Show__c groupSeasonShow : groupSeasonShowMap.values()) {
      // Find the most recent Group Season Show in the past and clone its Performance/Song data for this Group Season Show.
      Performance__c perf = new Performance__c();
      Performance__c mostRecentPerformance = getMostRecentPerformance(
        existingPerformances,
        groupSeasonShow
      );

      if (mostRecentPerformance != null) {
        perf = mostRecentPerformance.clone(false, true, false, false);
        if (!mostRecentPerformance.Songs__r.isEmpty()) {
          perf.Wordpress_Id__c = mostRecentPerformance.Songs__r[0].Music_Id__c;

          for (Title__c title : mostRecentPerformance.Songs__r) {
            Title__c clonedTitle = cloneTitleData(title);

            // The Titles will still need their lookup to the new Performance set.
            titlesToInsert.add(clonedTitle);
          }
          groupSeasonToTitleMap.put(
            mostRecentPerformance.Group_Season__c,
            titlesToInsert
          );
        }
      } else {
        perf.Group_Season__c = groupSeasonShow.Group_Season__c;
        perf.Status__c = 'Active';
        perf.Year__c = String.valueOf(Date.today().year());
      }

      performances.add(perf);
      perfToGroupSeasonShowMap.put(perf.Group_Season__c, groupSeasonShow);
    }

    if (!performances.isEmpty()) {
      insert performances;

      for (Performance__c perf : performances) {
        // The Group Season Show in this map cannot be updated. It is read only.
        Group_Season_Show__c readOnlyGroupSeasonShow = perfToGroupSeasonShowMap.get(
          perf.Group_Season__c
        );

        // Create a Group Season Show to update.
        Group_Season_Show__c groupSeasonShow = new Group_Season_Show__c(
          Id = readOnlyGroupSeasonShow.Id,
          Performance__c = perf.Id
        );

        if (!groupSeasonShowsToUpdate.isEmpty()) {
          Boolean doNotAdd = false;
          for (Group_Season_Show__c gss : groupSeasonShowsToUpdate) {
            if (gss.Id == groupSeasonShow.Id) {
              doNotAdd = true;
            }
          }
          if (doNotAdd == false) {
            groupSeasonShowsToUpdate.add(groupSeasonShow);
          }
        } else {
          groupSeasonShowsToUpdate.add(groupSeasonShow);
        }

        List<Title__c> titlesWithIdsToUpdate = groupSeasonToTitleMap.get(
          perf.Group_Season__c
        );

        if (titlesWithIdsToUpdate != null) {
          for (Title__c title : titlesWithIdsToUpdate) {
            title.Performance__c = perf.Id;
          }
        }
      }

      if (!groupSeasonShowsToUpdate.isEmpty()) {
        update groupSeasonShowsToUpdate;
      }

      if (!groupSeasonToTitleMap.isEmpty()) {
        List<Title__c> allTitlesToInsert = new List<Title__c>();
        for (List<Title__c> titleList : groupSeasonToTitleMap.values()) {
          for (Title__c title : titleList) {
            allTitlesToInsert.add(title);
          }
        }

        insert allTitlesToInsert;
      }
    }
  }

  public static void keepGroupSeasonShowFieldsInSync(
    Map<Id, Group_Season_Show__c> newMap,
    Map<Id, Group_Season_Show__c> oldMap
  ) {
    Map<Id, Group_Season_Show__c> gseIdsMap = new Map<Id, Group_Season_Show__c>();

    for (Group_Season_Show__c gss : newMap.values()) {
      Group_Season_Show__c oldgss = !oldMap.isEmpty()
        ? oldMap.get(gss.Id)
        : null;
      if (
        oldgss != null &&
        (gss.Postmark_Date__c != oldgss.Postmark_Date__c ||
        gss.Plus_Pass__c != oldgss.Plus_Pass__c ||
        gss.Status__c != oldgss.Status__c)
      ) {
        gseIdsMap.put(gss.Group_Season_Event__c, gss);
      }
    }

    if (!gseIdsMap.isEmpty()) {
      List<Group_Season_Event__c> groupSeasonEventsToUpdate = new List<Group_Season_Event__c>();
      for (Group_Season_Event__c gse : [
        SELECT Id, Postmark_Date__c, Plus_Pass__c, Registration_Status__c
        FROM Group_Season_Event__c
        WHERE Id IN :gseIdsMap.keySet()
      ]) {
        Group_Season_Show__c gss = gseIdsMap.get(gse.Id);
        if (
          gse.Postmark_Date__c != gss.Postmark_Date__c ||
          gse.Plus_Pass__c != gss.Plus_Pass__c ||
          gse.Registration_Status__c != gss.Status__c
        ) {
          gse.Postmark_Date__c = gss.Postmark_Date__c;
          gse.Plus_Pass__c = gss.Plus_Pass__c;
          gse.Registration_Status__c = gss.Status__c;
          groupSeasonEventsToUpdate.add(gse);
        }
      }

      if (!groupSeasonEventsToUpdate.isEmpty()) {
        update groupSeasonEventsToUpdate;
      }
    }
  }

  private static Performance__c getMostRecentPerformance(
    List<Performance__c> performances,
    Group_Season_Show__c groupSeasonShow
  ) {
    if (performances.isEmpty()) {
      return null;
    }

    Performance__c mostRecentPerformance = null;
    for (Performance__c perf : performances) {
      if (
        mostRecentPerformance == null &&
        perf.Group_Season__c == groupSeasonShow.Group_Season__c
      ) {
        mostRecentPerformance = perf;
      } else if (
        perf.Group_Season__c == groupSeasonShow.Group_Season__c &&
        !perf.Group_Season_Shows__r.isEmpty() &&
        !mostRecentPerformance.Group_Season_Shows__r.isEmpty() &&
        mostRecentPerformance.Group_Season_Shows__r[0].Show_Date__c <
        perf.Group_Season_Shows__r[0].Show_Date__c
      ) {
        mostRecentPerformance = perf;
      }
    }

    return mostRecentPerformance;
  }

  private static Title__c cloneTitleData(Title__c title) {
    Title__c clonedTitle = new Title__c();
    clonedTitle.Artist__c = title.Artist__c;
    clonedTitle.CD_Title__c = title.CD_Title__c;
    clonedTitle.Composer__c = title.Composer__c;
    clonedTitle.Copyright_Owner__c = title.Copyright_Owner__c;
    clonedTitle.Length_Used__c = title.Length_Used__c;
    clonedTitle.Licensing_Organization__c = title.Licensing_Organization__c;
    clonedTitle.Original_Composition__c = title.Original_Composition__c;
    clonedTitle.Permission_to_Arrange__c = title.Permission_to_Arrange__c;
    clonedTitle.Public_Domain__c = title.Public_Domain__c;
    clonedTitle.Publisher_Arranger__c = title.Publisher_Arranger__c;
    clonedTitle.Wordpress_Id__c = title.Wordpress_Id__c;
    clonedTitle.Music_Id__c = title.Music_Id__c;
    clonedTitle.Name = title.Name;
    return clonedTitle;
  }
}