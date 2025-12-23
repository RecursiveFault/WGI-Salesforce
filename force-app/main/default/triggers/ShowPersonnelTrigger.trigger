trigger ShowPersonnelTrigger on Show_Personnel__c(
  before insert,
  before update,
  before delete,
  after insert,
  after update,
  after delete,
  after undelete
) {
  new ShowPersonnelTriggerHandler().run();
}