public class ShowPersonnelTriggerHandler extends TriggerManager {
  public override void beforeInsert() {
    ShowPersonnelService.validateContactIsJudge(Trigger.new);
  }

  public override void beforeUpdate() {
    ShowPersonnelService.validateContactIsJudge(Trigger.new);
  }

  public override void afterInsert() {
    ShowPersonnelService.populateShowJudges(Trigger.new, null);
    ShowPersonnelService.handleSharingOnInsert(Trigger.new);

    if (isTriggerContextActive('Show_Personnel__c')) {
      new WordpressShowPersonnelImportBuilder(Trigger.newMap, null).run();
    }
  }

  public override void afterUpdate() {
    ShowPersonnelService.populateShowJudges(
      Trigger.new,
      (Map<Id, Show_Personnel__c>) Trigger.oldMap
    );
    ShowPersonnelService.handleSharingOnUpdate(
      Trigger.new,
      (Map<Id, Show_Personnel__c>) Trigger.oldMap
    );

    if (isTriggerContextActive('Show_Personnel__c')) {
      new WordpressShowPersonnelImportBuilder(Trigger.newMap, Trigger.oldMap).run();
    }
  }

  public override void afterDelete() {
    ShowPersonnelService.populateShowJudges(Trigger.old, null);
    ShowPersonnelService.handleSharingOnDelete(Trigger.old);
  }

  public override void afterUndelete() {
    ShowPersonnelService.populateShowJudges(Trigger.new, null);
  }
}