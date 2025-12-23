public class TravelLogisticService {
  public static Map<String, Id> validateTravelLogistic(
    Travel_Logistic__c travelLogistic
  ) {
    Map<String, Id> validatedTravelLogistic = new Map<String, Id>();
    Id contactId;
    Id eventId;
    try {
      contactId = Id.valueOf(travelLogistic.Contact__c);
      eventId = Id.valueOf(travelLogistic.Event__c);
    } catch (NullPointerException e) {
      return null;
    } catch (Exception e) {
      System.debug(
        LoggingLevel.WARN,
        'Invalid contactId or eventId for ' +
        travelLogistic.Id +
        ', Message: ' +
        e.getMessage()
      );
      return null;
    }
    validatedTravelLogistic.put('contactId', contactId);
    validatedTravelLogistic.put('eventId', eventId);
    return validatedTravelLogistic;
  }

  public static void setShowPersonnelOnUpdate(
    List<Travel_Logistic__c> travelLogistics,
    Map<Id, Travel_Logistic__c> oldtravelLogistics
  ) {
    setShowPersonnelOnInsert(travelLogistics);
  }

  public static void setShowPersonnelOnInsert(
    List<Travel_Logistic__c> travelLogistics
  ) {
    // Save contactIds and eventIds to a list
    List<Id> contactIds = new List<Id>();
    List<Id> eventIds = new List<Id>();
    for (Travel_Logistic__c travelLogistic : travelLogistics) {
      Map<String, Id> validatedTravelLogistic = validateTravelLogistic(
        travelLogistic
      );
      if (validatedTravelLogistic == null) {
        continue;
      }
      contactIds.add(validatedTravelLogistic.get('contactId'));
      eventIds.add(validatedTravelLogistic.get('eventId'));
    }

    // Query shows where eventId IN eventIds
    List<Show__c> shows = [
      SELECT Id, Event__c, Sub_Type__c
      FROM Show__c
      WHERE Event__c IN :eventIds
    ];

    // Save shows to a (eventId -> show list) map
    // Save showIds to a list
    Map<Id, List<Show__C>> eventShowListMap = new Map<Id, List<Show__C>>();
    List<Id> showIds = new List<Id>();
    for (Show__c show : shows) {
      if (eventShowListMap.get(show.Event__c) == null) {
        eventShowListMap.put(show.Event__c, new List<Show__c>());
      }
      eventShowListMap.get(show.Event__c).add(show);
      showIds.add(show.Id);
    }

    // Query showPersonnel where contactId IN contactIds and showId IN showIds
    List<Show_Personnel__c> showPersonnels = [
      SELECT Id, Show__c, Contact__c
      FROM Show_Personnel__c
      WHERE Contact__c IN :contactIds AND Show__c IN :showIds
    ];

    // Save showPersonnel to a (showId -> showPersonnel list) map
    Map<Id, List<Show_Personnel__c>> showShowPersonnelListMap = new Map<Id, List<Show_Personnel__c>>();
    for (Show_Personnel__c showPersonnel : showPersonnels) {
      if (showShowPersonnelListMap.get(showPersonnel.Show__c) == null) {
        showShowPersonnelListMap.put(
          showPersonnel.Show__c,
          new List<Show_Personnel__c>()
        );
      }
      showShowPersonnelListMap.get(showPersonnel.Show__c).add(showPersonnel);
    }

    for (Travel_Logistic__c travelLogistic : travelLogistics) {
      Map<String, Id> validatedTravelLogistic = validateTravelLogistic(
        travelLogistic
      );
      if (validatedTravelLogistic == null) {
        continue;
      }
      // Get list of shows from travel logistic's event
      List<Show__C> showsForLogistic = eventShowListMap.get(
        validatedTravelLogistic.get('eventId')
      );

      for (Show__C showForLogistic : showsForLogistic) {
        // Get list of show personnel from show
        List<Show_Personnel__c> showPersonnelsForShow = showShowPersonnelListMap.get(
          showForLogistic.Id
        );
        if (showPersonnelsForShow == null) {
          continue;
        }
        // Filter for when when Id matches
        for (Show_Personnel__c showPersonnelForShow : showPersonnelsForShow) {
          if (
            showPersonnelForShow.Contact__c ==
            validatedTravelLogistic.get('contactId')
          ) {
            if (
              travelLogistic.Show_Personnel__c == null ||
              showForLogistic.Sub_Type__c == 'Prelims'
            ) {
              travelLogistic.Show_Personnel__c = showPersonnelForShow.Id;
            }
          }
        }
      }
    }
  }
}