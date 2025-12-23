trigger EventTicketTrigger on Event_Ticket__c(
  before insert,
  before update,
  before delete,
  after insert,
  after update,
  after delete,
  after undelete
) {
  new EventTicketTriggerHandler().run();
}