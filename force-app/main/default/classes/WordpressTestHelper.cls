@IsTest
public class WordpressTestHelper {
  private static final List<String> INTEGRATION_OBJECTS = new List<String>{
    'Account',
    'Account_Relationship__c',
    'Contact',
    'Event_Ticket__c',
    'Event__c',
    'Group_Season_Event__c',
    'Group_Season_Show__c',
    'Group_Season__c',
    'npe5__Affiliation__c',
    'Show_Personnel__c',
    'Show__c',
    'Travel_Program__c'
  };

  public static void createCustomSettings() {
    Wordpress_Integration_Settings__c integrationSettings = new Wordpress_Integration_Settings__c();
    integrationSettings.Mode__c = 'test';
    insert integrationSettings;

    Wordpress_API_Settings__c apiSettings = new Wordpress_API_Settings__c();
    apiSettings.Name = 'test';
    apiSettings.Username__c = 'testuser';
    apiSettings.Password__c = '123';
    apiSettings.Base_URL__c = 'https://nu-candoris-wgiorg.pantheonsite.io/wp-json/wgi-salesforce-api/v1/';
    apiSettings.Event_Base_URL__c = 'https://nu-candoris-wgiorg.pantheonsite.io/individual-events/?single_event=';
    insert apiSettings;
  }

  public static String toTitleCase(String str) {
    if (str.trim().length() == 0) {
      return str;
    }

    List<String> unchangedWords = new List<String>{ 'and', 'the' };

    String titleCaseWord = '';
    List<String> words = str.toLowerCase().normalizeSpace().split(' ');
    titleCaseWord = words[0].capitalize();
    for (Integer i = 1; i < words.size(); i++) {
      if (unchangedWords.contains(words[i])) {
        titleCaseWord += (' ' + words[i]);
      } else {
        titleCaseWord += (' ' + words[i].capitalize());
      }
    }

    return titleCaseWord;
  }

  /**
   * A helper method that adds custom settings for specified SObjects so they do not integrate and
   * make callouts.
   *
   * @param objectApiNames - A list of API name strings.
   */
  public static void integrationTriggers(List<String> objectApiNames, String setTo) {
    List<Trigger_Manager__c> existingTriggerManagers = [
      SELECT
        Name,
        Is_After_Delete__c,
        Is_After_Undelete__c,
        Is_After_Insert__c,
        Is_After_Update__c,
        Is_Before_Delete__c,
        Is_Before_Insert__c,
        Is_Before_Update__c
      FROM Trigger_Manager__c
    ];

    if (
      (existingTriggerManagers == null || existingTriggerManagers.isEmpty()) &&
      !objectApiNames.isEmpty() &&
      setTo == 'off'
    ) {
      List<Trigger_Manager__c> triggerManagers = new List<Trigger_Manager__c>();
      for (String apiName : objectApiNames) {
        if (INTEGRATION_OBJECTS.contains(apiName)) {
          triggerManagers.add(
            new Trigger_Manager__c(
              Name = apiName,
              Is_After_Delete__c = false,
              Is_After_Undelete__c = false,
              Is_After_Insert__c = false,
              Is_After_Update__c = false,
              Is_Before_Delete__c = false,
              Is_Before_Insert__c = false,
              Is_Before_Update__c = false
            )
          );
        }
      }
      insert triggerManagers;
    } else if (
      existingTriggerManagers != null && !existingTriggerManagers.isEmpty() &&
      !objectApiNames.isEmpty() &&
      setTo == 'on'
    ) {
      List<Trigger_Manager__c> triggerManagers = new List<Trigger_Manager__c>();
      for (Trigger_Manager__c activeTriggerManager : existingTriggerManagers) {
        for (String apiName : objectApiNames) {
          if (INTEGRATION_OBJECTS.contains(apiName)) {
            activeTriggerManager.Is_After_Delete__c = true;
            activeTriggerManager.Is_After_Undelete__c = true;
            activeTriggerManager.Is_After_Insert__c = true;
            activeTriggerManager.Is_After_Update__c = true;
            activeTriggerManager.Is_Before_Delete__c = true;
            activeTriggerManager.Is_Before_Insert__c = true;
            activeTriggerManager.Is_Before_Update__c = true;
          }
        }
        triggerManagers.add(activeTriggerManager);
      }
      update triggerManagers;
    }
  }

  /**
   * A method that sets all objects part of integration to not sync.
   */
  public static void turnOffIntegration() {
    integrationTriggers(INTEGRATION_OBJECTS, 'off');
  }

  /**
   * A method that sets all objects part of integration to sync.
   */
  public static void turnOnIntegration() {
    integrationTriggers(INTEGRATION_OBJECTS, 'on');
  }
}