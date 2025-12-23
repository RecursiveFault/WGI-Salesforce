public class GroupSeasonService {
  /**
   * @description - Generates Group Season name.
   *
   * @param groupSeason - The Group Season to be named.
   * @param groupAcct - The Group Season's related Group Account.
   * @param season - The Group Season's related Season.
   * @return A string representing the Group Season name.
   */
  private static String generateGroupSeasonName(
    Group_Season__c groupSeason,
    Account groupAcct,
    Season__c season
  ) {
    if (groupAcct == null) {
      return null;
    }

    String name =
      groupAcct.Short_Name__c +
      ' ' +
      groupSeason.Division_Type__c +
      ' ' +
      groupSeason.Division_Class__c;

    if (season != null) {
      name += ' - ' + season.Group_Season_Name__c;
    }

    return name.left(80);
  }

  /**
   * @description Sets Group Season name to be a combination of the related Group's Short Name,
   * the Group Season's Division Type, the Group Season's Division Class, and the related Season's
   * Group Season Name.
   *
   * @param groupSeasons - A list of Group Seasons being inserted or updated.
   */
/*  public static void setName(List<Group_Season__c> groupSeasons) {
    Set<Id> groupIds = new Set<Id>();
    Set<Id> seasonIds = new Set<Id>();
    for (Group_Season__c gs : groupSeasons) {
      groupIds.add(gs.Group__c);
      seasonIds.add(gs.Season__c);
    }

    Map<Id, Account> groupMap;
    Map<Id, Season__c> seasonMap;
    if (!groupIds.isEmpty()) {
      groupMap = new Map<Id, Account>(
        [SELECT Id, Short_Name__c FROM Account WHERE Id IN :groupIds]
      );
    }

    if (!seasonIds.isEmpty()) {
      seasonMap = new Map<Id, Season__c>(
        [SELECT Id, Group_Season_Name__c FROM Season__c WHERE Id IN :seasonIds]
      );
    }

    for (Group_Season__c gs : groupSeasons) {
      Account relatedGroup = groupMap.get(gs.Group__c);
      Season__c relatedSeason = seasonMap.get(gs.Season__c);
      String generatedName = generateGroupSeasonName(gs, relatedGroup, relatedSeason);

      if (generatedName == null) {
        return;
      }

      if (gs.Name != generatedName) {
        gs.Name = generatedName;
      }
    }
  }
*/

  // Description: Update all Group Season Event's Division Class field with the updated value if it
  //  was changed and the Group Season Event is a child of the updated Group Season.
  // Assumptions: None.
  public static void updateFutureEvents(
    Map<Id, Group_Season__c> updatedGroupSeasons,
    Map<Id, Group_Season__c> oldGroupSeasons
  ) {
    Map<Id, Group_Season__c> groupSeasonsWithUpdatedClasses = new Map<Id, Group_Season__c>();
    for (Id key : updatedGroupSeasons.keySet()) {
      // Check if division class field has been updated
      if (
        updatedGroupSeasons.get(key).Division_Class__c != oldGroupSeasons.get(key).Division_Class__c
      ) {
        groupSeasonsWithUpdatedClasses.put(key, updatedGroupSeasons.get(key));
      }
    }

    // The class field was not updated, do nothing
    if (groupSeasonsWithUpdatedClasses.isEmpty()) {
      return;
    }

    // Query out the future group season events that will need updating
    List<Group_Season_Event__c> eventsToUpdate = [
      SELECT Id, Group_Season_Event_Date__c, Group_Season__c, Division_Class__c
      FROM Group_Season_Event__c
      WHERE
        Group_Season_Event_Date__c >= :Date.today()
        AND Group_Season__c IN :groupSeasonsWithUpdatedClasses.keySet()
    ];

    if (!eventsToUpdate.isEmpty()) {
      // Go through all the Group Season Events and update their Divison Class field to match the
      // Group Season's Division Class field
      for (Group_Season_Event__c groupSeasonEvent : eventsToUpdate) {
        Group_Season__c groupSeason = groupSeasonsWithUpdatedClasses.get(
          groupSeasonEvent.Group_Season__c
        );
        if (groupSeason != null) {
          groupSeasonEvent.Division_Class__c = groupSeason.Division_Class__c;
        }
      }

      update eventsToUpdate;
    }
  }

  public static void updatePrimaryContactOnAccount(
    List<Group_Season__c> groupSeasons,
    Map<Id, Group_Season__c> oldMap
  ) {
    Set<Id> acctIds = new Set<Id>();

    for (Group_Season__c gs : groupSeasons) {
      Group_Season__c old = oldMap != null ? oldMap.get(gs.Id) : null;
      if (
        old == null ||
        (old != null &&
        (old.Primary_Contact__c != gs.Primary_Contact__c ||
        old.Season__c != gs.Season__c ||
        old.Group__c != gs.Group__c))
      ) {
        acctIds.add(gs.Group__c);
        if (old != null && old.Group__c != null && old.Group__c != gs.Group__c) {
          acctIds.add(old.Group__c);
        }
      }
    }

    List<Account> acctsToUpdate = new List<Account>();
    if (!acctIds.isEmpty()) {
      for (Account acct : [
        SELECT
          Id,
          npe01__One2OneContact__c,
          (
            SELECT Id, Season__r.Start_Date__c, Primary_Contact__c
            FROM Group_Seasons__r
            WHERE Primary_Contact__c != NULL
            ORDER BY Season__r.Start_Date__c DESC
            LIMIT 1
          )
        FROM Account
        WHERE Id IN :acctIds
      ]) {
        if (
          !acct.Group_Seasons__r.isEmpty() &&
          acct.Group_Seasons__r[0].Primary_Contact__c != null &&
          acct.Group_Seasons__r[0].Primary_Contact__c != acct.npe01__One2OneContact__c
        ) {
          acct.npe01__One2OneContact__c = acct.Group_Seasons__r[0].Primary_Contact__c;
          acctsToUpdate.add(acct);
        } else if (acct.Group_Seasons__r.isEmpty()) {
          acct.npe01__One2OneContact__c = null;
          acctsToUpdate.add(acct);
        }
      }

      if (!acctsToUpdate.isEmpty()) {
        update acctsToUpdate;
      }
    }
  }

  // Description: Update account if Group Season's Division Class field is updated but only for Group Season's
  // that are current or in the future.
  // Assumptions: None.
  public static void updateAccountDivisionClass(
    List<Group_Season__c> groupSeasons,
    Map<Id, Group_Season__c> oldMap
  ) {
    Set<Id> grpSeasonIds = new Set<Id>();
    Set<Id> acctIds = new Set<Id>();

    // Check if division class field has been changed
    for (Group_Season__c gs : groupSeasons) {
      Group_Season__c old = oldMap != null && oldMap.get(gs.Id) != null ? oldMap.get(gs.Id) : null;
      if (old == null || (old != null && gs.Division_Class__c != old.Division_Class__c)) {
        grpSeasonIds.add(gs.Id);
        acctIds.add(gs.Group__c);
      }
    }

    if (!grpSeasonIds.isEmpty()) {
      List<Account> grpsToUpdate = new List<Account>();
      Map<Id, Group_Season__c> grpSeasonMap = new Map<Id, Group_Season__c>(
        [
          SELECT
            Id,
            Division_Class__c,
            Group__r.Division_Class__c,
            Season__r.Start_Date__c,
            Season__r.End_Date__c
          FROM Group_Season__c
          WHERE Id IN :grpSeasonIds
        ]
      );

      for (Group_Season__c gs : grpSeasonMap.values()) {
        // check the division class on grp is different than grp season
        if (gs.Division_Class__c != gs.Group__r.Division_Class__c) {
          // check the grp season that was changed is a current season or the future
          if (
            (gs.Season__r.Start_Date__c != null &&
            gs.Season__r.Start_Date__c <= Date.today() &&
            gs.Season__r.End_Date__c != null &&
            gs.Season__r.End_Date__c >= Date.today()) ||
            (gs.Season__r.Start_Date__c != null &&
            gs.Season__r.Start_Date__c >= Date.today())
          ) {
            Account grp = new Account(Id = gs.Group__c, Division_Class__c = gs.Division_Class__c);
            if (!grpsToUpdate.isEmpty()) {
              Boolean doNotAdd = false;
              for (Account groupToUpdate : grpsToUpdate) {
                if (groupToUpdate.Id == grp.Id) {
                  doNotAdd = true;
                }
              }
              if (doNotAdd == false) {
                grpsToUpdate.add(grp);
              }
            } else {
              grpsToUpdate.add(grp);
            }
          }
        }
      }

      if (!grpsToUpdate.isEmpty()) {
        update grpsToUpdate;
      }
    }
  }
}