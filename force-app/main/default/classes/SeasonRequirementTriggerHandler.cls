public without sharing class SeasonRequirementTriggerHandler extends TriggerHandler {
  public override void afterInsert() {
    SeasonRequirementService.handleCreateRequirements(Trigger.new, null);
  }

  public override void afterUpdate() {
    SeasonRequirementService.handleCreateRequirements(
      Trigger.new,
      (Map<Id, Season_Requirement__c>) Trigger.oldMap
    );
  }
}