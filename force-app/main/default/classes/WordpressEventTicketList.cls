public without sharing class WordpressEventTicketList extends WordpressBaseList implements WordpressListModel {
  public WordpressPagination pagination;
  public List<WordpressEventTicket> data;

  public override WordpressPagination getPagination() {
    return pagination;
  }

  private Decimal calculateAmount(String amtString) {
    String beforeString = amtString.substringBefore('plus a');
    String afterString = amtString.substringAfter('plus a');
    Decimal beforeAmount = Decimal.valueOf(
      beforeString.replaceAll('[^\\d.]', '')
    );
    Decimal afterAmount = Decimal.valueOf(
      // Replace all non-numeric and decimal characters
      afterString.replaceAll('[^\\d.]', '')
    );

    return (beforeAmount + afterAmount);
  }

  public override void processExportRecords() {
    Set<String> wpEventTicketIds = new Set<String>();
    for (WordpressEventTicket we : data) {
      wpEventTicketIds.add(we.id);
    }

    Map<String, Event_Ticket__c> eventTicketMap = new Map<String, Event_Ticket__c>();
    for (Event_Ticket__c eventTicket : [
      SELECT Id, Amount__c, Event__c, Name, Wordpress_Id__c
      FROM Event_Ticket__c
      WHERE Wordpress_Id__c IN :wpEventTicketIds
    ]) {
      eventTicketMap.put(eventTicket.Wordpress_Id__c, eventTicket);
    }

    List<String> relatedEventIds = new List<String>();
    for (WordpressEventTicket evtTicket : data) {
      if (String.isNotBlank(evtTicket.eventid)) {
        relatedEventIds.add(evtTicket.eventid);
      }
    }

    List<Event__c> eventsToUpdate = new List<Event__c>();
    List<Event_Ticket__c> eventTicketsToInsert = new List<Event_Ticket__c>();
    Map<Id, Event_Ticket__c> eventTicketsToUpdate = new Map<Id, Event_Ticket__c>();
    List<Event__c> events = [
      SELECT Id, Ticket_Comments__c, Wordpress_Id__c
      FROM Event__c
      WHERE Wordpress_Id__c IN :relatedEventIds
    ];

    for (WordpressEventTicket wpEventTicket : data) {
      Event_Ticket__c eventTicket = eventTicketMap.get(wpEventTicket.id);
      if (eventTicket == null) {
        eventTicket = new Event_Ticket__c();
        eventTicketsToInsert.add(eventTicket);
      } else {
        eventTicketsToUpdate.put(eventTicket.Id, eventTicket);
      }

      eventTicket.Wordpress_Id__c = wpEventTicket.id;
      eventTicket.Name = wpEventTicket.ticket_name;
      eventTicket.Last_Sync_Time__c = Datetime.now();

      if (wpEventTicket.ticket_price.contains('plus a')) {
        eventTicket.Amount__c = calculateAmount(wpEventTicket.ticket_price);
      } else if (String.isNotBlank(wpEventTicket.ticket_price)) {
        eventTicket.Amount__c = Decimal.valueOf(wpEventTicket.ticket_price);
      }

      for (Event__c evt : events) {
        if (wpEventTicket.eventid == evt.Wordpress_Id__c) {
          if (String.isBlank(eventTicket.Event__c)) {
            eventTicket.Event__c = evt.Id;
          }

          if (
            String.isBlank(evt.Ticket_Comments__c) ||
            wpEventTicket.ticket_comment != evt.Ticket_Comments__c
          ) {
            evt.Ticket_Comments__c = wpEventTicket.ticket_comment;
            // Update the related Event's ticket comments field if it does not
            // match incoming changes from Wordpress
            eventsToUpdate.add(evt);
          }
          break;
        }
      }

      if (
        eventTicket.Id == null &&
        (eventTicket.Name == null ||
        eventTicket.Amount__c == null ||
        eventTicket.Event__c == null)
      ) {
        // This event ticket is missing required fields, do not add it.
        for (Integer i = 0; i < eventTicketsToInsert.size(); i++) {
          if (eventTicketsToInsert.get(i) == eventTicket) {
            eventTicketsToInsert.remove(i);
            break;
          }
        }
      }
    }

    if (!eventTicketsToInsert.isEmpty()) {
      insert eventTicketsToInsert;
    }
    if (!eventTicketsToUpdate.isEmpty()) {
      update eventTicketsToUpdate.values();
    }
    if (!eventsToUpdate.isEmpty()) {
      update eventsToUpdate;
    }
  }
}