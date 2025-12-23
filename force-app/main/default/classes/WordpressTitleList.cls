public without sharing class WordpressTitleList extends WordpressBaseList implements WordpressListModel {
  public WordpressPagination pagination;
  public List<WordpressTitle> data;
  private String status;

  public override WordpressPagination getPagination() {
    return pagination;
  }

  public override void processExportRecords() {
    Set<String> wpTitleIds = new Set<String>();
    status = 'Completed';
    for (WordpressTitle wt : data) {
      wpTitleIds.add(wt.song_id);
    }

    Season__c closestSeason = WordpressUtilities.getClosestSeason();

    Map<String, Title__c> titleMap = new Map<String, Title__c>();
    List<Title__c> titleList = new List<Title__c>();
    for (Title__c title : [
      SELECT
        Id,
        Artist__c,
        CD_Title__c,
        Composer__c,
        Copyright_Owner__c,
        Length_Used__c,
        Licensing_Organization__c,
        Name,
        Original_Composition__c,
        Performance__c,
        Public_Domain__c,
        Publisher_Arranger__c,
        Wordpress_Id__c
      FROM Title__c
      WHERE Wordpress_Id__c IN :wpTitleIds AND Performance__r.Locked__c != true
    ]) {
      titleMap.put(title.Wordpress_Id__c, title);
      titleList.add(title);
    }

    List<Title__c> titlesToInsert = new List<Title__c>();
    Map<Id, Title__c> titlesToUpdate = new Map<Id, Title__c>();
    Map<String, String> wpSongIdToMusicId = new Map<String, String>();
    List<String> licensingOrgs = getLicensingOrgPicklistValues();

    List<Performance__c> performances = [
      SELECT Group_Season__c, Group_Season__r.Group_Unit_Id__c, Wordpress_Id__c
      FROM Performance__c
      WHERE Locked__c != true AND Group_Season__r.Season__c = :closestSeason.Id
    ];

    for (WordpressTitle wt : data) {
      Title__c title = titleMap.get(wt.song_id);
      if (title == null) {
        title = new Title__c();
        titlesToInsert.add(title);
      } else {
        titlesToUpdate.put(title.Id, title);
      }
      wpSongIdToMusicId.put(wt.song_id, wt.music_id);
      title.Wordpress_Id__c = wt.song_id;
      title.Artist__c = wt.artist;
      title.CD_Title__c = wt.cdtitle;
      title.Composer__c = wt.composer;
      title.Length_Used__c = wt.length_used;
      if (licensingOrgs.contains(wt.licensing_organization)) {
        title.Licensing_Organization__c = wt.licensing_organization;
      } else {
        title.Licensing_Organization__c = 'Unknown';
      }
      title.Name = wt.song_title;
      if (
        String.isNotBlank(wt.original_composition) &&
        wt.original_composition == 'yes'
      ) {
        title.Original_Composition__c = true;
      } else {
        title.Original_Composition__c = false;
      }

      for (Performance__c p : performances) {
        if (
          p.Wordpress_Id__c == wt.music_id &&
          String.isBlank(title.Performance__c)
        ) {
          title.Performance__c = p.Id;
          break;
        }
      }

      if (String.isNotBlank(wt.public_domain) && wt.public_domain == '1') {
        title.Public_Domain__c = true;
      } else {
        title.Public_Domain__c = false;
      }

      title.Publisher_Arranger__c = wt.publisher_arranger;

      if (wt.arrange_permission == 'yes') {
        title.Permission_to_Arrange__c = true;
      } else {
        title.Permission_to_Arrange__c = false;
      }

      title.Copyright_Owner__c = String.isNotBlank(wt.copyright_owner)
        ? wt.copyright_owner
        : '';
      title.Last_Sync_Time__c = Datetime.now();
      for (Integer i = 0; i < titlesToInsert.size(); i++) {
        if (String.isBlank(titlesToInsert[i].Performance__c)) {
          // Missing a required field, do not insert.

          titlesToInsert.remove(i);
          status = 'Need to Reprocess';
          break;
        }
      }
    }

    if (!titlesToInsert.isEmpty()) {
      insert titlesToInsert;

      addTitlesToRelatedPerformances(
        titlesToInsert,
        performances,
        wpSongIdToMusicId
      );
    }

    if (!titlesToUpdate.isEmpty()) {
      List<Title__c> allTitlesToUpdate = new List<Title__c>();
      // Update all Titles with the same Wordpress Id
      for (Title__c updatedTitle : titlesToUpdate.values()) {
        for (Title__c existingTitle : titleList) {
          if (
            updatedTitle.Wordpress_Id__c == existingTitle.Wordpress_Id__c &&
            updatedTitle.Id != existingTitle.Id
          ) {
            Title__c updatedExistingTitle = updateTitleFields(
              existingTitle,
              updatedTitle
            );
            allTitlesToUpdate.add(updatedExistingTitle);
          }
        }
        allTitlesToUpdate.add(updatedTitle);
      }

      update allTitlesToUpdate;
    }
  }

  private static void addTitlesToRelatedPerformances(
    List<Title__c> insertedTitles,
    List<Performance__c> performances,
    Map<String, String> wpSongIdToMusicId
  ) {
    List<Title__c> newTitlesToInsert = new List<Title__c>();

    for (Performance__c perf : performances) {
      for (Title__c insertedTitle : insertedTitles) {
        Title__c newTitle = updateTitleFields(null, insertedTitle);
        if (
          perf.Id != insertedTitle.Performance__c &&
          perf.Wordpress_Id__c ==
          wpSongIdToMusicId.get(newTitle.Wordpress_Id__c)
        ) {
          newTitle.Performance__c = perf.Id;
          newTitlesToInsert.add(newTitle);
        }
      }
    }

    if (!newTitlesToInsert.isEmpty()) {
      insert newTitlesToInsert;
    }
  }

  private static Title__c updateTitleFields(
    Title__c originalTitle,
    Title__c titleToUpdateFrom
  ) {
    Title__c tempTitle = new Title__c();

    if (originalTitle != null) {
      tempTitle.Id = originalTitle.Id;
    } else {
      tempTitle.Wordpress_Id__c = titleToUpdateFrom.Wordpress_Id__c;
    }

    tempTitle.Artist__c = titleToUpdateFrom.Artist__c;
    tempTitle.CD_Title__c = titleToUpdateFrom.CD_Title__c;
    tempTitle.Composer__c = titleToUpdateFrom.Composer__c;
    tempTitle.Copyright_Owner__c = titleToUpdateFrom.Copyright_Owner__c;
    tempTitle.Length_Used__c = titleToUpdateFrom.Length_Used__c;
    tempTitle.Licensing_Organization__c = titleToUpdateFrom.Licensing_Organization__c;
    tempTitle.Name = titleToUpdateFrom.Name;
    tempTitle.Original_Composition__c = titleToUpdateFrom.Original_Composition__c;
    tempTitle.Public_Domain__c = titleToUpdateFrom.Public_Domain__c;
    tempTitle.Publisher_Arranger__c = titleToUpdateFrom.Publisher_Arranger__c;
    tempTitle.Permission_to_Arrange__c = titleToUpdateFrom.Permission_to_Arrange__c;
    return tempTitle;
  }

  private List<String> getLicensingOrgPicklistValues() {
    List<String> picklistValuesList = new List<String>();
    Schema.DescribeFieldResult fieldResult = Title__c.Licensing_Organization__c.getDescribe();
    List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
    for (Schema.PicklistEntry pickListVal : ple) {
      picklistValuesList.add(pickListVal.getLabel());
    }
    return picklistValuesList;
  }

  public override String getStatus() {
    return status;
  }
}