trigger StaffMemberTrigger on Staff_Members__c (
  after insert,
  after update,
  after delete,
  after undelete
) {
  new StaffMemberTriggerHandler().run();
}
