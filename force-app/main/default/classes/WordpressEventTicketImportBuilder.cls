public without sharing class WordpressEventTicketImportBuilder extends WordpressImportBuilder {
  public WordpressEventTicketImportBuilder(
    Map<Id, sObject> recordMap,
    Map<Id, sObject> oldRecordMap
  ) {
    super(recordMap, oldRecordMap, 'event-tickets');
  }

  public override String getExternalIdFieldName() {
    return Event_Ticket__c.Wordpress_Id__c.getDescribe().getName();
  }

  public override String buildImportData() {
    Map<Id, Event_Ticket__c> eventTicketMap = (Map<Id, Event_Ticket__c>) this.getRecordMap();
    Map<Id, Event_Ticket__c> oldEventTicketMap = (Map<Id, Event_Ticket__c>) this.getOldRecordMap();

    Set<Id> eventIdsToQuery = new Set<Id>();
    for (Event_Ticket__c evt : eventTicketMap.values()) {
      eventIdsToQuery.add(evt.Event__c);
    }

    List<WordpressEventTicket> eventTicketList = new List<WordpressEventTicket>();
    Map<Id, Event__c> events = new Map<Id, Event__c>(
      [SELECT Ticket_Comments__c, Wordpress_Id__c FROM Event__c WHERE Id IN :eventIdsToQuery]
    );

    for (Event_Ticket__c eventTicket : eventTicketMap.values()) {
      Event_Ticket__c oldEventTicket = oldEventTicketMap != null
        ? oldEventTicketMap.get(eventTicket.Id)
        : null;
      if (
        oldEventTicket == null ||
        eventTicket.Amount__c != oldEventTicket.Amount__c ||
        eventTicket.Event__c != oldEventTicket.Event__c ||
        eventTicket.Name != oldEventTicket.Name
      ) {
        Event__c relatedEvent = events.get(eventTicket.Event__c);
        WordpressEventTicket wpEventTicket = new WordpressEventTicket();
        wpEventTicket.sf_id = eventTicket.Id;
        wpEventTicket.ticket_price = eventTicket.Amount__c != null
          ? String.valueOf(eventTicket.Amount__c)
          : null;
        wpEventTicket.ticket_name = eventTicket.Name;
        wpEventTicket.id = eventTicket.Wordpress_Id__c != null ? eventTicket.Wordpress_Id__c : null;

        if (relatedEvent != null && String.isNotBlank(relatedEvent.Ticket_Comments__c)) {
          wpEventTicket.ticket_comment = relatedEvent.Ticket_Comments__c;
        }

        if (relatedEvent != null && String.isNotBlank(relatedEvent.Wordpress_Id__c)) {
          wpEventTicket.eventid = relatedEvent.Wordpress_Id__c;
        }

        eventTicketList.add(wpEventTicket);
      }
    }

    if (!eventTicketList.isEmpty()) {
      return JSON.serialize(eventTicketList);
    } else {
      return null;
    }
  }
}