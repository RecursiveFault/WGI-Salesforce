public without sharing class AffiliationTriggerHandler extends TriggerManager {
  public override void afterInsert() {
    // new WordpressGroupAffiliationImportBuilder(Trigger.newMap, null).run();
  }

  public override void afterUpdate() {
    // new WordpressGroupAffiliationImportBuilder(Trigger.newMap, Trigger.oldMap)
    //   .run();
  }
}