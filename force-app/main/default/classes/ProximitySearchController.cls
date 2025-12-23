public with sharing class ProximitySearchController {
  @AuraEnabled(cacheable=true)
  public static List<LookupSearchResult> searchSeasons(
    String searchTerm,
    List<String> selectedIds
  ) {
    searchTerm += '*';

    List<LookupSearchResult> results = new List<LookupSearchResult>();
    List<List<sObject>> searchResults = [
      FIND :searchTerm
      IN NAME FIELDS
      RETURNING Season__c(Id, Name WHERE Id NOT IN :selectedIds ORDER BY Name DESC LIMIT 50)
    ];
    for (Season__c season : (List<Season__c>) searchResults[0]) {
      results.add(
        new LookupSearchResult(season.Id, 'Season', 'custom:custom48', season.Name, null)
      );
    }

    return results;
  }

  @AuraEnabled
  public static List<SelectOpt> loadCampaignMemberStatuses(Id campaignId) {
    List<SelectOpt> opts = new List<SelectOpt>();

    for (CampaignMemberStatus cms : [
      SELECT Id, Label
      FROM CampaignMemberStatus
      WHERE CampaignId = :campaignId
    ]) {
      opts.add(new SelectOpt(cms.Label, cms.Label));
    }
    return opts;
  }

  @AuraEnabled(cacheable=true)
  public static List<LookupSearchResult> searchCampaigns(
    String searchTerm,
    List<String> selectedIds
  ) {
    searchTerm += '*';

    List<LookupSearchResult> results = new List<LookupSearchResult>();
    List<List<sObject>> searchResults = [
      FIND :searchTerm
      IN ALL FIELDS
      RETURNING Campaign(Id, Name WHERE Id NOT IN :selectedIds LIMIT 50)
    ];
    for (Campaign camp : (List<Campaign>) searchResults[0]) {
      results.add(
        new LookupSearchResult(camp.Id, 'Campaign', 'standard:campaign', camp.Name, null)
      );
    }

    return results;
  }

  private static List<Account> queryClosestGroups(
    Decimal latitude,
    Decimal longitude,
    Decimal distance
  ) {
    return [
      SELECT Id, BillingAddress
      FROM Account
      WHERE
        DISTANCE(BillingAddress, GEOLOCATION(:latitude, :longitude), 'mi') < :distance
        AND RecordType.DeveloperName = 'Group'
      ORDER BY DISTANCE(BillingAddress, GEOLOCATION(:latitude, :longitude), 'mi')
    ];
  }

  private static List<Group_Season__c> queryGroupSeasons(
    List<Account> closestGroups,
    Id seasonId,
    Boolean seasonOnward
  ) {
    Date startDate;
    String query = 'SELECT Id, Group__c, Primary_Contact__c, Secondary_Contact__c FROM Group_Season__c WHERE Group__c IN :closestGroups';
    if (seasonId != null && seasonOnward != true) {
      query += ' AND Season__c = :seasonId';
    } else if (seasonId != null && seasonOnward == true) {
      List<Season__c> seasons = [
        SELECT Id, Start_Date__c
        FROM Season__c
        WHERE Id = :seasonId AND Start_Date__c != null
      ];
      if (!seasons.isEmpty()) {
        startDate = seasons[0].Start_Date__c;
        query += ' AND Season__r.Start_Date__c >= :startDate';
      } else {
        query += ' AND Season__c = :seasonId';
      }
    }
    return Database.query(query);
  }

  private static Account queryAccount(Id accountId) {
    return [SELECT BillingLatitude, BillingLongitude FROM Account WHERE Id = :accountId];
  }

  @AuraEnabled
  public static Integer searchForClosestGroups(
    Id accountId,
    Decimal distance,
    Id seasonId,
    Boolean seasonOnward
  ) {
    Account acc = queryAccount(accountId);
    System.debug(acc);
    if (acc.BillingLatitude == null || acc.BillingLongitude == null) {
      throw new AuraHandledException(
        'This account does not had a valid latitude or longitude. Please ensure this account has a valid address.'
      );
    }
    List<Account> closestGroups = queryClosestGroups(
      acc.BillingLatitude,
      acc.BillingLongitude,
      distance
    );
    System.debug(closestGroups);
    List<Group_Season__c> groupSeasons = queryGroupSeasons(closestGroups, seasonId, seasonOnward);
    System.debug(groupSeasons);
    return groupSeasons.size();
  }

  private static Map<Id, CampaignMember> getCampaignMemberMap(Id campaignId) {
    Map<Id, CampaignMember> cmMap = new Map<Id, CampaignMember>();
    for (CampaignMember cm : [
      SELECT Id, CampaignId, ContactId
      FROM CampaignMember
      WHERE CampaignId = :campaignId
    ]) {
      cmMap.put(cm.ContactId, cm);
    }
    return cmMap;
  }

  private static CampaignMember buildCampaignMember(Id campaignId, Id contactId, String status) {
    return new CampaignMember(CampaignId = campaignId, ContactId = contactId, Status = status);
  }

  @AuraEnabled
  public static Id addCampaignMembers(
    Id accountId,
    Decimal distance,
    Id seasonId,
    Boolean seasonOnward,
    String campaignName,
    Id campaignId,
    String campaignMemberStatus
  ) {
    Account acc = queryAccount(accountId);

    if (campaignId == null) {
      Campaign camp = new Campaign(Name = campaignName);
      insert camp;
      campaignId = camp.Id;
    }

    List<Account> closestGroups = queryClosestGroups(
      acc.BillingLatitude,
      acc.BillingLongitude,
      distance
    );
    System.debug(closestGroups);
    List<Group_Season__c> groupSeasons = queryGroupSeasons(closestGroups, seasonId, seasonOnward);
    System.debug(groupSeasons);

    Map<Id, CampaignMember> cmMap = getCampaignMemberMap(campaignId);
    List<CampaignMember> membersToCreate = new List<CampaignMember>();

    for (Group_Season__c gs : groupSeasons) {
      if (gs.Primary_Contact__c != null && !cmMap.containsKey(gs.Primary_Contact__c)) {
        CampaignMember cm = buildCampaignMember(
          campaignId,
          gs.Primary_Contact__c,
          campaignMemberStatus
        );
        cmMap.put(gs.Primary_Contact__c, cm);
        membersToCreate.add(cm);
      }

      if (gs.Secondary_Contact__c != null && !cmMap.containsKey(gs.Secondary_Contact__c)) {
        CampaignMember cm = buildCampaignMember(
          campaignId,
          gs.Secondary_Contact__c,
          campaignMemberStatus
        );
        cmMap.put(gs.Secondary_Contact__c, cm);
        membersToCreate.add(cm);
      }
    }

    if (!membersToCreate.isEmpty()) {
      insert membersToCreate;
    }

    return campaignId;
  }
}