public class GroupSeasonShowTriggerHandler extends TriggerManager {
  public override void afterInsert() {
    GroupSeasonShowService.createGroupSeasonEvent(Trigger.new);
    GroupSeasonShowService.createPerformance((Map<Id, Group_Season_Show__c>) Trigger.newMap);
    //GroupSeasonShowService.createCampaignMembers(Trigger.new, null);

    if (isTriggerContextActive('Group_Season_Show__c')) {
      new WordpressGroupSeasonShowImportBuilder(Trigger.newMap, null).run();
    }
  }

  public override void afterUpdate() {
    GroupSeasonShowService.keepGroupSeasonShowFieldsInSync(
      (Map<Id, Group_Season_Show__c>) Trigger.newMap,
      (Map<Id, Group_Season_Show__c>) Trigger.oldMap
    );
    //GroupSeasonShowService.createCampaignMembers(
    //  Trigger.new,
    //  (Map<Id, Group_Season_Show__c>) Trigger.oldMap
    //);

    if (isTriggerContextActive('Group_Season_Show__c')) {
      new WordpressGroupSeasonShowImportBuilder(Trigger.newMap, Trigger.oldMap).run();
    }
  }
}