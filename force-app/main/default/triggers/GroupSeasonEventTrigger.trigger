trigger GroupSeasonEventTrigger on Group_Season_Event__c (
  before insert,
  before update,
  before delete,
  after insert,
  after update,
  after delete,
  after undelete
) {
  new GroupSeasonEventTriggerHandler().run();
}