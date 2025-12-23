public without sharing class WordpressImportTriggerHandler extends TriggerHandler {
  public override void afterInsert() {
    WordpressImportService.handlePendingWordpressImports(Trigger.new, null);
  }

  public override void afterUpdate() {
    WordpressImportService.handlePendingWordpressImports(
      Trigger.new,
      (Map<Id, Wordpress_Import__c>) Trigger.oldMap
    );
  }
}