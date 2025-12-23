public class TravelProgramTriggerHandler extends TriggerManager {
  public override void afterInsert() {
    if (isTriggerContextActive('Travel_Program__c')) {
      new WordpressTravelProgramImportBuilder(Trigger.newMap, null).run();
    }
  }

  public override void afterUpdate() {
    if (isTriggerContextActive('Travel_Program__c')) {
      new WordpressTravelProgramImportBuilder(Trigger.newMap, Trigger.oldMap)
        .run();
    }
  }
}