public class EventTriggerHandler extends TriggerManager {
  public override void beforeInsert() {
    EventService.createCampaigns(Trigger.new);
  }

  public override void afterInsert() {
    if (isTriggerContextActive('Event__c')) {
      new WordpressEventImportBuilder(Trigger.newMap, null).run();
    }
  }

  public override void afterUpdate() {
    EventService.updateGroupSeasonEvents((Map<Id, Event__c>) Trigger.newMap);
    EventService.updateGroupSeasonAttendingChampionship(Trigger.new, (Map<Id, Event__c>)Trigger.oldMap);

    EventService.updateRelatedCampaignIsActive(
      (Map<Id, Event__c>) Trigger.newMap,
      (Map<Id, Event__c>) Trigger.oldMap
    );
    EventService.setEventUrl(
      (Map<Id, Event__c>) Trigger.newMap,
      (Map<Id, Event__c>) Trigger.oldMap
    );
    if (isTriggerContextActive('Event__c')) {
      new WordpressEventImportBuilder(Trigger.newMap, Trigger.oldMap).run();
    }
  }
}