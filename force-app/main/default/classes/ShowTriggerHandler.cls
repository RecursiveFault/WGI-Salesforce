public class ShowTriggerHandler extends TriggerManager {
  public override void afterInsert() {
    if (isTriggerContextActive('Show__c')) {
      new WordpressShowImportBuilder(Trigger.newMap, null).run();
    }
  }

  public override void afterUpdate() {
    if (isTriggerContextActive('Show__c')) {
      new WordpressShowImportBuilder(Trigger.newMap, Trigger.oldMap).run();
    }
  }
}