trigger SeasonRequirementTrigger on Season_Requirement__c(
  before insert,
  before update,
  before delete,
  after insert,
  after update,
  after delete,
  after undelete
) {
  new SeasonRequirementTriggerHandler().run();
}