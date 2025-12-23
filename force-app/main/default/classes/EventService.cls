public class EventService {
  /**
   * Updates an Event's related Group Season Events with the Event's Start Date.
   *
   * @param eventMap - A map of updated Events.
   */
  public static void updateGroupSeasonEvents(Map<Id, Event__c> eventMap) {
    List<Group_Season_Event__c> groupSeasonEventsToUpdate = new List<Group_Season_Event__c>();

    for (Group_Season_Event__c groupSeasonEvent : [
      SELECT Event__c, Group_Season_Event_Date__c
      FROM Group_Season_Event__c
      WHERE Event__c IN :eventMap.keySet()
    ]) {
      Event__c currentEvent = eventMap.get(groupSeasonEvent.Event__c);
      if (currentEvent.Start_Date__c != groupSeasonEvent.Group_Season_Event_Date__c) {
        groupSeasonEvent.Group_Season_Event_Date__c = currentEvent.Start_Date__c;
        groupSeasonEventsToUpdate.add(groupSeasonEvent);
      }
    }

    if (!groupSeasonEventsToUpdate.isEmpty()) {
      update groupSeasonEventsToUpdate;
    }
  }

  public static void updateGroupSeasonAttendingChampionship(List<Event__c> events, Map<Id, Event__c> oldMap) {
    Set<Id> eventIds = new Set<Id>();
    for (Event__c evt : events){
      Event__c old = oldMap != null && !oldMap.isEmpty() ? oldMap.get(evt.Id) : null;
      if (old == null || (old != null && old.Division_Type__c != evt.Division_Type__c && 
        (old.Division_Type__c == 'World Championships' || evt.Division_Type__c == 'World Championships')))
      {
        eventIds.add(evt.Id);
      } 
    }

    List<Group_Season__c> groupSeasons = [
      SELECT Id, Attending_Championships__c, 
        (SELECT Id 
         FROM Group_Season_Events__r 
         WHERE Event__r.Division_Type__c = 'World Championships' AND
          (Registration_Status__c = 'Waitlisted' OR Registration_Status__c = 'Registered'))
      FROM Group_Season__c 
      WHERE Id IN (SELECT Group_Season__c FROM Group_Season_Event__c WHERE Event__c IN :eventIds)
    ];
    
    List<Group_Season__c> groupSeasonsToUpdate = new List<Group_Season__c>();
    for ( Group_Season__c gs : groupSeasons){
      if (!gs.Group_Season_Events__r.isEmpty() && gs.Attending_Championships__c != true){
        gs.Attending_Championships__c = true;
        groupSeasonsToUpdate.add(gs);
      } else if (gs.Group_Season_Events__r.isEmpty() && gs.Attending_Championships__c != false) {
        gs.Attending_Championships__c = false;
        groupSeasonsToUpdate.add(gs);
      }
    }

    if (!groupSeasonsToUpdate.isEmpty()){
      update groupSeasonsToUpdate;
    }
  }

  // Description: Creates a Campaign before the creation of an Event record. The Campaign will have
  //  the same name as the Event and will be marked as active based on the Status of the Event.
  //  After the Campaigns have been created, their Ids will be used to set the Campaign lookup field
  //  on the related Event.
  // Assumptions: None.
  public static void createCampaigns(List<Event__c> eventList) {
    if (eventList != null && !eventList.isEmpty()) {
      List<Campaign> campaignsToInsert = new List<Campaign>();
      Id eventRecordTypeId = [SELECT Id FROM RecordType WHERE Name = 'Event' LIMIT 1].Id;

      for (Event__c event : eventList) {
        Campaign camp = new Campaign(
          RecordTypeId = eventRecordTypeId,
          Name = event.Name,
          IsActive = event.Status__c == 'Active' ? true : false
        );
        campaignsToInsert.add(camp);
      }

      if (campaignsToInsert != null && !campaignsToInsert.isEmpty()) {
        try {
          // INSERT :: Campaign
          insert campaignsToInsert;

          for (Campaign campaign : campaignsToInsert) {
            for (Event__c event : eventList) {
              if (campaign.Name == event.Name) {
                // Set the Campaign lookup on the related Event record.
                event.Campaign__c = campaign.Id;
              }
            }
          }
        } catch (DmlException e) {
          System.debug('DML ERROR: ' + e.getMessage());
        }
      }
    }
  }

  // Description: This method will update the Campaign IsActive status according to the related,
  //  updated Event.
  // Assumptions: None.
  public static void updateRelatedCampaignIsActive(
    Map<Id, Event__c> updatedEventMap,
    Map<Id, Event__c> oldEventMap
  ) {
    if (updatedEventMap != null && !updatedEventMap.isEmpty()) {
      Map<Id, Boolean> campaignsToUpdate = new Map<Id, Boolean>();

      for (Id key : updatedEventMap.keySet()) {
        if (
          oldEventMap.get(key).Status__c != 'Active' &&
          updatedEventMap.get(key).Status__c == 'Active' &&
          updatedEventMap.get(key).Campaign__c != null
        ) {
          campaignsToUpdate.put(updatedEventMap.get(key).Campaign__c, true);
        } else if (
          oldEventMap.get(key).Status__c == 'Active' &&
          updatedEventMap.get(key).Status__c != 'Active' &&
          updatedEventMap.get(key).Campaign__c != null
        ) {
          campaignsToUpdate.put(updatedEventMap.get(key).Campaign__c, false);
        }
      }

      if (campaignsToUpdate != null && !campaignsToUpdate.isEmpty()) {
        Boolean doUpdate = false;

        List<Campaign> relatedCampaigns = [
          SELECT Id, IsActive
          FROM Campaign
          WHERE Id IN :campaignsToUpdate.keySet()
        ];

        for (Campaign relatedCampaign : relatedCampaigns) {
          for (Id campIdToUpdate : campaignsToUpdate.keySet()) {
            if (relatedCampaign.Id == campIdToUpdate) {
              doUpdate = true;
              relatedCampaign.IsActive = campaignsToUpdate.get(campIdToUpdate);
            }
          }
        }

        if (doUpdate) {
          try {
            // UPDATE :: Campaign
            update relatedCampaigns;
          } catch (DmlException e) {
            System.debug('DML ERROR: ' + e.getMessage());
          }
        }
      }
    }
  }

  // Description: This method will set the Event URL field on an Event after it
  //  has been synced with Wordpress. All Event URLs have the same base url and
  //  path. The only difference between Event URLs are the query parameters
  //  which consists of the Event's name, all lowercase, and underscores for
  //  replacing spaces with the Wordpress Id appended on the end.
  // Assumptions: None.
  public static void setEventUrl(Map<Id, Event__c> updatedEventMap, Map<Id, Event__c> oldEventMap) {
    Wordpress_API_Settings__c apiSettings = Wordpress_API_Settings__c.getInstance(
      Wordpress_Integration_Settings__c.getOrgDefaults().Mode__c
    );

    String eventBaseUrl = '';
    if (apiSettings != null) {
      // The base event URL
      eventBaseUrl = apiSettings.Event_Base_URL__c;
    }

    // Query all events for updating
    Map<Id, Event__c> allEvents = new Map<Id, Event__c>(
      [SELECT Id, Event_URL__c, Wordpress_Id__c FROM Event__c]
    );

    List<Event__c> eventsToUpdate = new List<Event__c>();
    if (updatedEventMap != null && !updatedEventMap.isEmpty()) {
      for (Event__c e : updatedEventMap.values()) {
        // Get the Event we will actually be updating.
        Event__c evtToUpdate = allEvents.get(e.Id);

        // Lowercase Event Name and replace spaces with underscores.
        String eventNameForUrl = e.Name.toLowerCase().replace(' ', '_');

        // Get the old Event.
        Event__c oldEvent = oldEventMap.get(e.Id) != null ? oldEventMap.get(e.Id) : null;

        if (String.isNotBlank(e.Wordpress_Id__c) && String.isBlank(e.Event_URL__c)) {
          // The Event has a Wordpress Id and does not yet have the Event URL
          // set. Update the Event.
          evtToUpdate.Event_URL__c = eventBaseUrl + eventNameForUrl + '_' + e.Wordpress_Id__c;
          eventsToUpdate.add(evtToUpdate);
        } else if (
          oldEvent != null && String.isNotBlank(oldEvent.Wordpress_Id__c) &&
          oldEvent.Wordpress_Id__c != e.Wordpress_Id__c
        ) {
          // The Event's Wordpress Id has been updated so the Event URL will
          // also need to be updated.
          evtToUpdate.Event_URL__c = eventBaseUrl + eventNameForUrl + '_' + e.Wordpress_Id__c;
          eventsToUpdate.add(evtToUpdate);
        } else if (String.isBlank(e.Wordpress_Id__c) && String.isNotBlank(e.Event_URL__c)) {
          // The Wordpress Id is blank so an Event URL cannot exist. Clear it.
          evtToUpdate.Event_URL__c = '';
          eventsToUpdate.add(evtToUpdate);
        }
      }

      if (!eventsToUpdate.isEmpty()) {
        // UPDATE :: Event__c
        update eventsToUpdate;
      }
    }
  }
}