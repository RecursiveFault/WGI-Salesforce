public without sharing class WordpressGroupSeasonShowImportBuilder extends WordpressImportBuilder {
  public WordpressGroupSeasonShowImportBuilder(
    Map<Id, sObject> recordMap,
    Map<Id, sObject> oldRecordMap
  ) {
    super(recordMap, oldRecordMap, 'group-season-shows');
  }

  public override String getExternalIdFieldName() {
    return Group_Season_Show__c.Wordpress_Id__c.getDescribe().getName();
  }

  public override String buildImportData() {
    Map<Id, Group_Season_Show__c> groupSeasonShowMap = (Map<Id, Group_Season_Show__c>) this.getRecordMap();
    Map<Id, Group_Season_Show__c> oldGroupSeasonShowMap = (Map<Id, Group_Season_Show__c>) this.getOldRecordMap();
    List<WordpressGroupSeasonShow> grpSeasonShowList = new List<WordpressGroupSeasonShow>();

    // Set of the Show Ids the SOQL query will need to pull out.
    Set<Id> showIdsToQuery = new Set<Id>();

    // Set of the Group Season Ids the SOQL query will need to pull out.
    Set<Id> groupSeasonsToQuery = new Set<Id>();

    for (Group_Season_Show__c gss : groupSeasonShowMap.values()) {
      if (String.isNotBlank(gss.Show__c)) {
        showIdsToQuery.add(gss.Show__c);
      }
      if (String.isNotBlank(gss.Group_Season__c)) {
        groupSeasonsToQuery.add(gss.Group_Season__c);
      }
    }

    // Query the relevant Shows for lookups.
    Map<Id, Show__c> showMap = new Map<Id, Show__c>(
      [SELECT Wordpress_Id__c FROM Show__c WHERE Id IN :showIdsToQuery]
    );

    // Query the relevant Group Seasons for lookups.
    Map<Id, Group_Season__c> groupSeasonMap = new Map<Id, Group_Season__c>(
      [
        SELECT Group_Unit_Id__c, Division_Type__c, Division_Class__c
        FROM Group_Season__c
        WHERE Id IN :groupSeasonsToQuery
      ]
    );

    // A set of Group Season Show Ids that have their Force Sync checbox checked.
    Set<Id> groupSeasonShowIdsToUpdate = new Set<Id>();

    for (Group_Season_Show__c grpSeasonShow : groupSeasonShowMap.values()) {
      Group_Season_Show__c oldGrpSeasonShow = oldGroupSeasonShowMap != null
        ? oldGroupSeasonShowMap.get(grpSeasonShow.Id)
        : null;

      if (
        oldGrpSeasonShow == null ||
        // grpSeasonShow.Force_Sync__c == true || NOTE: Force Sync is currently not in use for this object
        grpSeasonShow.Group_Season__c != oldGrpSeasonShow.Group_Season__c ||
        grpSeasonShow.Show__c != oldGrpSeasonShow.Show__c ||
        grpSeasonShow.Postmark_Date__c != oldGrpSeasonShow.Postmark_Date__c ||
        grpSeasonShow.Plus_Pass__c != oldGrpSeasonShow.Plus_Pass__c ||
        grpSeasonShow.Status__c != oldGrpSeasonShow.Status__c ||
        grpSeasonShow.Division_Class__c != oldGrpSeasonShow.Division_Class__c ||
        grpSeasonShow.No_Show__c != oldGrpSeasonShow.No_Show__c
      ) {
        WordpressGroupSeasonShow wordpressGss = new WordpressGroupSeasonShow();
        wordpressGss.sf_id = grpSeasonShow.Id;
        wordpressGss.id = grpSeasonShow.Wordpress_Id__c;

        if (String.isNotBlank(grpSeasonShow.Status__c) && grpSeasonShow.Status__c == 'Waitlisted') {
          wordpressGss.activestatus = 'Waiting List';
        } else if (
          String.isNotBlank(grpSeasonShow.Status__c) && grpSeasonShow.Status__c == 'Withdrawn'
        ) {
          wordpressGss.activestatus = 'Withdrawn';
          wordpressGss.withdraw_comment = String.isNotBlank(grpSeasonShow.Withdrawn_Comment__c)
            ? grpSeasonShow.Withdrawn_Comment__c
            : '';
          wordpressGss.withdraw_special_comments = String.isNotBlank(
              grpSeasonShow.Withdrawn_Special_Comments__c
            )
            ? grpSeasonShow.Withdrawn_Special_Comments__c
            : '';
        } else if (
          String.isNotBlank(grpSeasonShow.Status__c) && grpSeasonShow.Status__c == 'Transferred'
        ) {
          wordpressGss.activestatus = 'Transferred';
        } else {
          wordpressGss.activestatus = 'Withdrawn';
        }

        // NOTE: Not in use.
        // if (grpSeasonShow.Force_Sync__c == true) {
        //   groupSeasonShowIdsToUpdate.add(grpSeasonShow.Id);
        // }

        if (grpSeasonShow.Postmark_Date__c != null) {
          wordpressGss.postmarkdate = String.valueOf(grpSeasonShow.Postmark_Date__c.date());
        }

        if (grpSeasonShow.No_Show__c != null && grpSeasonShow.No_Show__c == true) {
          wordpressGss.no_show = '1';
        } else {
          wordpressGss.no_show = '0';
        }

        if (grpSeasonShow.Plus_Pass__c != null && grpSeasonShow.Plus_Pass__c == true) {
          wordpressGss.pluspass = '1';
        } else {
          wordpressGss.pluspass = '0';
        }

        // Send Division Type and Division Class
        wordpressGss.division_type = groupSeasonMap.get(grpSeasonShow.Group_Season__c)
          .Division_Type__c;
        wordpressGss.division_class = groupSeasonMap.get(grpSeasonShow.Group_Season__c)
          .Division_Class__c;

        String groupSeasonUnitId = groupSeasonMap.get(grpSeasonShow.Group_Season__c)
          .Group_Unit_Id__c;

        if (String.isNotBlank(groupSeasonUnitId)) {
          wordpressGss.unitid = groupSeasonUnitId;
        }

        String showId = showMap.get(grpSeasonShow.Show__c).Wordpress_Id__c;
        if (String.isNotBlank(showId)) {
          wordpressGss.showid = showId;
        }

        if (wordpressGss.showid != null && wordpressGss.unitid != null) {
          grpSeasonShowList.add(wordpressGss);
        }
      }
    }

    // Update the Force Sync field on Contacts to false. NOTE: Currently not in use.
    // if (groupSeasonShowIdsToUpdate.isEmpty()) {
    //   updateGroupSeasonShowForceSync(groupSeasonShowIdsToUpdate);
    // }

    if (!grpSeasonShowList.isEmpty()) {
      return JSON.serialize(grpSeasonShowList);
    } else {
      return null;
    }
  }

  /**
   * NOTE: Currently not in use.
   * Queries and updates Group Season Shows who were force updated to clear the Force Sync field.
   *
   * @param groupSeasonShowIds - A set of Group Season Show Ids to query.
   */
  // private static void updateGroupSeasonShowForceSync(Set<Id> groupSeasonShowIds) {
  //   List<Group_Season_Show__c> groupSeasonShowsToUpdate = [
  //     SELECT Force_Sync__c
  //     FROM Group_Season_Show__c
  //     WHERE Id IN :groupSeasonShowIds AND Force_Sync__c = TRUE
  //   ];

  //   for (Group_Season_Show__c gss : groupSeasonShowsToUpdate) {
  //     gss.Force_Sync__c = false;
  //   }

  //   if (!groupSeasonShowsToUpdate.isEmpty()) {
  //     update groupSeasonShowsToUpdate;
  //   }
  // }
}