public class GroupSeasonTriggerHandler extends TriggerManager {
  public override void afterInsert() {
    GroupSeasonService.updatePrimaryContactOnAccount(Trigger.new, null);
    GroupSeasonService.updateAccountDivisionClass(Trigger.new, null);
    GroupSeasonService.syncStaffMembers(Trigger.new, null);
    SeasonRequirementService.handleNewGroupSeasons(Trigger.new);

    if (isTriggerContextActive('Group_Season__c')) {
      new WordpressGroupSeasonImportBuilder(Trigger.newMap, null).run();
    }
  }
  public override void afterUpdate() {
    GroupSeasonService.updateFutureEvents(
      (Map<Id, Group_Season__c>) Trigger.newMap,
      (Map<Id, Group_Season__c>) Trigger.oldMap
    );
    GroupSeasonService.updatePrimaryContactOnAccount(
      Trigger.new,
      (Map<Id, Group_Season__c>) Trigger.oldMap
    );
    GroupSeasonService.updateAccountDivisionClass(
      Trigger.new,
      (Map<Id, Group_Season__c>) Trigger.oldMap
    );
    GroupSeasonService.syncStaffMembers(
      Trigger.new,
      (Map<Id, Group_Season__c>) Trigger.oldMap
    );

    if (isTriggerContextActive('Group_Season__c')) {
      new WordpressGroupSeasonImportBuilder(Trigger.newMap, Trigger.oldMap).run();
    }
  }
  public override void afterDelete() {
    GroupSeasonService.updatePrimaryContactOnAccount(Trigger.old, null);
  }
  public override void afterUndelete() {
    GroupSeasonService.updatePrimaryContactOnAccount(Trigger.new, null);
  }
}