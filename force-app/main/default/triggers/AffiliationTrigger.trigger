trigger AffiliationTrigger on npe5__Affiliation__c(
  before insert,
  before update,
  before delete,
  after insert,
  after update,
  after delete,
  after undelete
) {
  new AffiliationTriggerHandler().run();
}