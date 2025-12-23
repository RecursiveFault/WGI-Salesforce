public without sharing class WordpressGroupSeasonShowList extends WordpressBaseList implements WordpressListModel {
  public WordpressPagination pagination;
  public List<WordpressGroupSeasonShow> data;

  public override WordpressPagination getPagination() {
    return pagination;
  }

  public override void processExportRecords() {
    Set<String> groupUnitIdsSeen = new Set<String>();
    Set<String> perforamnceIdsSeen = new Set<String>();
    Set<String> songIdsSeen = new Set<String>();
    List<WordpressGroupSeason> groupSeasonDataList = new List<WordpressGroupSeason>();
    List<WordpressPerformance> performanceDataList = new List<WordpressPerformance>();
    List<WordpressTitle> titleDataList = new List<WordpressTitle>();
    String musicYear;

    for (WordpressGroupSeasonShow wgss : data) {
      if (wgss.groupSeason != null) {
        if (!groupUnitIdsSeen.contains(wgss.groupSeason.unitid)) {
          groupSeasonDataList.add(wgss.groupSeason);
          groupUnitIdsSeen.add(wgss.groupSeason.unitid);
        }
      }

      if (wgss.performance != null && !wgss.performance.isEmpty()) {
        for (WordpressPerformance performance : wgss.performance) {
          if (!perforamnceIdsSeen.contains(performance.id)) {
            if (String.isBlank(musicYear)) {
              musicYear = performance.music_year;
            }

            performanceDataList.add(performance);
            perforamnceIdsSeen.add(performance.id);
          }
        }
      }

      if (wgss.titles != null && !wgss.titles.isEmpty()) {
        for (WordpressTitle title : wgss.titles) {
          if (
            !songIdsSeen.contains(title.song_id) &&
            String.isNotBlank(musicYear) &&
            (title.sLastUpdated.left(4) == musicYear ||
            title.sLastUpdated.left(4) ==
            String.valueOf(Integer.valueOf(musicYear) - 1))
          ) {
            titleDataList.add(title);
            songIdsSeen.add(title.song_id);
          }
        }
      }
    }

    if (!groupSeasonDataList.isEmpty()) {
      WordpressGroupSeasonList groupSeasonListClass = new WordpressGroupSeasonList();
      groupSeasonListClass.data = groupSeasonDataList;
      groupSeasonListClass.processExportRecords();
    }

    Set<String> wpGrpSeasonShowIds = new Set<String>();
    List<String> wgssUnitIds = new List<String>();
    List<String> wgssShowIds = new List<String>();
    for (WordpressGroupSeasonShow wgss : data) {
      wpGrpSeasonShowIds.add(wgss.id);
      wgssUnitIds.add(wgss.unitid);
      wgssShowIds.add(wgss.showid);
    }

    Season__c closestSeason = WordpressUtilities.getClosestSeason();
    List<Group_Season__c> groupSeasons = new List<Group_Season__c>();
    if (closestSeason != null) {
      // Get all the releated Group Seasons for the current season
      groupSeasons = [
        SELECT Id, Group_Unit_Id__c
        FROM Group_Season__c
        WHERE Group_Unit_Id__c IN :wgssUnitIds AND Season__c = :closestSeason.Id
      ];
    }

    // Get all the related Shows
    List<Show__c> shows = [
      SELECT Id, Wordpress_Id__c
      FROM Show__c
      WHERE Wordpress_Id__c IN :wgssShowIds
    ];

    Map<String, Group_Season_Show__c> grpSeasonShowMap = new Map<String, Group_Season_Show__c>();
    for (Group_Season_Show__c grpSeasonShow : [
      SELECT Id, Wordpress_Id__c
      FROM Group_Season_Show__c
      WHERE Wordpress_Id__c IN :wpGrpSeasonShowIds
    ]) {
      grpSeasonShowMap.put(grpSeasonShow.Wordpress_Id__c, grpSeasonShow);
    }

    List<Group_Season_Show__c> grpSeasonShowsToInsert = new List<Group_Season_Show__c>();
    Map<Id, Group_Season_Show__c> grpSeasonShowsToUpdate = new Map<Id, Group_Season_Show__c>();

    for (WordpressGroupSeasonShow wgss : data) {
      Group_Season_Show__c grpSeasonShow = grpSeasonShowMap.get(wgss.id);
      if (grpSeasonShow == null) {
        grpSeasonShow = new Group_Season_Show__c();
        grpSeasonShowsToInsert.add(grpSeasonShow);
      } else {
        grpSeasonShowsToUpdate.put(grpSeasonShow.Id, grpSeasonShow);
      }
      grpSeasonShow.Wordpress_Id__c = wgss.id;

      if (
        String.isNotBlank(wgss.postmarkdate) &&
        wgss.postmarkdate != '0000-00-00' &&
        grpSeasonShow.Id == null
      ) {
        // Only set this field if the Group Season Show is being created from WP, not updated.
        grpSeasonShow.Postmark_Date__c = Datetime.newInstance(
          Date.valueOf(wgss.postmarkdate),
          Time.newInstance(0, 0, 0, 0)
        );
      }

      if (wgss.pluspass != null && wgss.pluspass == '1') {
        grpSeasonShow.Plus_Pass__c = true;
      } else {
        grpSeasonShow.Plus_Pass__c = false;
      }

      if (
        String.isNotBlank(wgss.activestatus) &&
        wgss.activestatus == 'Waiting List'
      ) {
        grpSeasonShow.Status__c = 'Waitlisted';
      } else {
        grpSeasonShow.Status__c = 'Registered';
      }

      if (groupSeasons != null && !groupSeasons.isEmpty()) {
        for (Group_Season__c groupSeason : groupSeasons) {
          if (groupSeason.Group_Unit_Id__c == wgss.unitid) {
            grpSeasonShow.Group_Season__c = groupSeason.Id;
            break;
          }
        }
      }

      if (shows != null) {
        for (Show__c show : shows) {
          if (show.Wordpress_Id__c == wgss.showid) {
            grpSeasonShow.Show__c = show.Id;
            break;
          }
        }
      }

      if (String.isNotBlank(wgss.no_show) && wgss.no_show == '1') {
        grpSeasonShow.No_Show__c = true;
      } else {
        grpSeasonShow.No_Show__c = false;
      }

      grpSeasonShow.Last_Sync_Time__c = Datetime.now();

      if (
        grpSeasonShow.Id == null &&
        (grpSeasonShow.Group_Season__c == null ||
        grpSeasonShow.Show__c == null)
      ) {
        // Group Season and Show are required fields on Group Season Shows, so
        // if either is null, remove this Group Season Show from the Group
        // Season Shows to insert.
        for (Integer i = 0; i < grpSeasonShowsToInsert.size(); i++) {
          if (grpSeasonShowsToInsert.get(i) == grpSeasonShow) {
            grpSeasonShowsToInsert.remove(i);
            break;
          }
        }
      }
    }
    if (!grpSeasonShowsToInsert.isEmpty()) {
      insert grpSeasonShowsToInsert;
    }
    if (!grpSeasonShowsToUpdate.isEmpty()) {
      update grpSeasonShowsToUpdate.values();
    }

    if (!performanceDataList.isEmpty()) {
      WordpressPerformanceList performanceListClass = new WordpressPerformanceList();
      performanceListClass.data = performanceDataList;
      performanceListClass.processExportRecords();
    }

    if (!titleDataList.isEmpty()) {
      WordpressTitleList titleListClass = new WordpressTitleList();
      titleListClass.data = titleDataList;
      titleListClass.processExportRecords();
    }
  }
}