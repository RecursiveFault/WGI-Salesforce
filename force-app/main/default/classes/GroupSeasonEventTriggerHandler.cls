public class GroupSeasonEventTriggerHandler extends TriggerManager {
  public override void beforeInsert() {
    GroupSeasonEventService.updateGroupSeasonEventDate(Trigger.new);
  }

  public override void afterInsert() {
    GroupSeasonEventService.checkAttendingChampionshipsOnGroupSeason(Trigger.new, null);
  }
  
  public override void afterUpdate() {
    GroupSeasonEventService.keepGroupSeasonShowFieldsInSync(
      (Map<Id, Group_Season_Event__c>) Trigger.newMap,
      (Map<Id, Group_Season_Event__c>) Trigger.oldMap
    );
    GroupSeasonEventService.checkAttendingChampionshipsOnGroupSeason(
      Trigger.new, 
      (Map<Id, Group_Season_Event__c>) Trigger.oldMap
    );
  }

  public override void afterDelete() {
    GroupSeasonEventService.checkAttendingChampionshipsOnGroupSeason(Trigger.old, null);
  }
}