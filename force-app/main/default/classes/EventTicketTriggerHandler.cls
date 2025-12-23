public without sharing class EventTicketTriggerHandler extends TriggerManager {
  public override void afterInsert() {
    if (isTriggerContextActive('Event_Ticket__c')) {
      new WordpressEventTicketImportBuilder(Trigger.newMap, null).run();
    }
  }

  public override void afterUpdate() {
    if (isTriggerContextActive('Event_Ticket__c')) {
      new WordpressEventTicketImportBuilder(Trigger.newMap, Trigger.oldMap).run();
    }
  }
}