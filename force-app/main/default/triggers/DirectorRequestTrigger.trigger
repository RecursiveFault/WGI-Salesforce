trigger DirectorRequestTrigger on Director_Request__c(
  after update
) {
  new DirectorRequestTriggerHandler().run();
}