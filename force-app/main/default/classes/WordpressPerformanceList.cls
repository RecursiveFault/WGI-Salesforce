public without sharing class WordpressPerformanceList extends WordpressBaseList implements WordpressListModel {
  public WordpressPagination pagination;
  public List<WordpressPerformance> data;
  private String status;

  public override WordpressPagination getPagination() {
    return pagination;
  }

  // This method should only update existing Performances created from the Group Season Show trigger.
  public override void processExportRecords() {
    status = 'Completed';
    WordpressUtilities.lockPastPerformances();

    Set<String> groupUnitIdsSeen = new Set<String>();
    List<WordpressGroupSeason> groupSeasonDataList = new List<WordpressGroupSeason>();
    for (WordpressPerformance wpp : data) {
      if (wpp.groupSeason != null) {
        if (!groupUnitIdsSeen.contains(wpp.groupSeason.unitid)) {
          groupSeasonDataList.add(wpp.groupSeason);
          groupUnitIdsSeen.add(wpp.groupSeason.unitid);
        }
      }
    }

    if (!groupSeasonDataList.isEmpty()) {
      WordpressGroupSeasonList groupSeasonListClass = new WordpressGroupSeasonList();
      groupSeasonListClass.data = groupSeasonDataList;
      groupSeasonListClass.processExportRecords();
    }

    Set<String> wpPerformanceIds = new Set<String>();
    Set<String> groupIdsToQuery = new Set<String>();

    // Get the Wordpress Ids needed for the SOQL queries.
    for (WordpressPerformance wp : data) {
      wpPerformanceIds.add(wp.id);
      groupIdsToQuery.add(wp.unitid);
    }

    Season__c closestSeason = WordpressUtilities.getClosestSeason();

    List<Performance__c> perfList = [
      SELECT
        Name,
        Group_Season__c,
        Group_Season__r.Season__c,
        Group_Season__r.Group_Unit_Id__c,
        Show_Title__c,
        Status__c,
        Locked__c,
        Type__c,
        Wordpress_Id__c,
        Year__c,
        (SELECT Show_Date__c FROM Group_Season_Shows__r)
      FROM Performance__c
      WHERE Locked__c != true AND Group_Season__r.Season__c = :closestSeason.Id
    ];

    Map<Id, Performance__c> perfsToUpdate = new Map<Id, Performance__c>();
    List<Group_Season_Show__c> groupSeasonShowsToUpdate = new List<Group_Season_Show__c>();

    List<Group_Season__c> groupSeasons = [
      SELECT
        Group_Unit_Id__c,
        Wordpress_Id__c,
        (
          SELECT Show_Date__c, Group_Season__c, Performance__c, Wordpress_Id__c
          FROM Group_Season_Shows__r
        )
      FROM Group_Season__c
      WHERE Group_Unit_Id__c IN :groupIdsToQuery
    ];

    List<Group_Season_Show__c> groupSeasonShows = new List<Group_Season_Show__c>();
    if (groupSeasons != null && !groupSeasons.isEmpty()) {
      for (Group_Season__c gs : groupSeasons) {
        if (!gs.Group_Season_Shows__r.isEmpty()) {
          groupSeasonShows.addAll(gs.Group_Season_Shows__r);
        }
      }
    }

    for (WordpressPerformance wp : data) {
      Performance__c perf = null;

      for (Performance__c existingPerf : perfList) {
        if (
          existingPerf.Group_Season__r.Group_Unit_Id__c == wp.unitid &&
          !existingPerf.Group_Season_Shows__r.isEmpty() &&
          existingPerf.Group_Season_Shows__r.size() == 1 &&
          existingPerf.Group_Season_Shows__r[0].Show_Date__c >= Date.today()
        ) {
          perf = existingPerf;
          break;
        }
      }

      if (
        perf != null && String.isNotBlank(perf.Id) &&
        perf.Locked__c == false
      ) {
        // Do not update locked Performances.
        perfsToUpdate.put(perf.Id, perf);

        perf.Wordpress_Id__c = wp.id;
        perf.Show_Title__c = wp.music_show_title;
        perf.Type__c = wp.type;
        perf.Year__c = String.isNotBlank(wp.music_year) ? wp.music_year : '';
        perf.Status__c = String.isNotBlank(wp.music_status)
          ? wp.music_status
          : '';
        perf.Last_Sync_Time__c = Datetime.now();
      } else {
        status = 'Need to Reprocess';
      }
    }

    if (!perfsToUpdate.isEmpty()) {
      update perfsToUpdate.values();

      updateFuturePerformances(perfsToUpdate.values(), perfList);
    }
  }

  /**
   * Update all future Performances on the same Group Seasons with the one that was just inserted/updated.
   *
   * @param updatedPerfs - A list of Performances that were just inserted or updated.
   * @param existingPerfs - A list of all existing Performances with a start date greater than or equal to today.
   */
  private static void updateFuturePerformances(
    List<Performance__c> updatedPerfs,
    List<Performance__c> existingPerfs
  ) {
    List<Performance__c> existingPerfsToUpdate = new List<Performance__c>();
    for (Performance__c existingPerf : existingPerfs) {
      for (Performance__c updatedPerf : updatedPerfs) {
        if (
          updatedPerf.Group_Season__c == existingPerf.Group_Season__c &&
          updatedPerf.Id != existingPerf.Id &&
          !existingPerf.Group_Season_Shows__r.isEmpty() &&
          existingPerf.Group_Season_Shows__r.size() == 1 &&
          existingPerf.Group_Season_Shows__r[0].Show_Date__c >= Date.today()
        ) {
          Performance__c tempPerf = new Performance__c();
          tempPerf.Id = existingPerf.Id;
          tempPerf.Wordpress_Id__c = updatedPerf.Wordpress_Id__c;
          tempPerf.Show_Title__c = updatedPerf.Show_Title__c;
          tempPerf.Status__c = updatedPerf.Status__c;
          tempPerf.Type__c = updatedPerf.Type__c;
          tempPerf.Year__c = updatedPerf.Year__c;
          tempPerf.Last_Sync_Time__c = Datetime.now();
          existingPerfsToUpdate.add(tempPerf);
        }
      }
    }

    if (!existingPerfsToUpdate.isEmpty()) {
      update existingPerfsToUpdate;
    }
  }

  public override String getStatus() {
    return status;
  }
}