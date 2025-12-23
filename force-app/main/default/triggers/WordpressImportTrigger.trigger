trigger WordpressImportTrigger on Wordpress_Import__c(
  after insert,
  after update
) {
  new WordpressImportTriggerHandler().run();
}