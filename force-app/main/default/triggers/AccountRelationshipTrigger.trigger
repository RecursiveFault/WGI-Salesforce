trigger AccountRelationshipTrigger on Account_Relationship__c(
  before insert,
  before update,
  before delete,
  after insert,
  after update,
  after delete,
  after undelete
) {
  new AccountRelationshipTriggerHandler().run();
}