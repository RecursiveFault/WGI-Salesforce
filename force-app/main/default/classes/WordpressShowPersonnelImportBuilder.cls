public without sharing class WordpressShowPersonnelImportBuilder extends WordpressImportBuilder {
  public WordpressShowPersonnelImportBuilder(
    Map<Id, sObject> recordMap,
    Map<Id, sObject> oldRecordMap
  ) {
    super(recordMap, oldRecordMap, 'show-personnel');
  }

  public override String getExternalIdFieldName() {
    return Show_Personnel__c.Wordpress_Id__c.getDescribe().getName();
  }

  public override String buildImportData() {
    Map<Id, Show_Personnel__c> showPersonnelMap = (Map<Id, Show_Personnel__c>) this.getRecordMap();
    Map<Id, Show_Personnel__c> oldShowPersonnelMap = (Map<Id, Show_Personnel__c>) this.getOldRecordMap();
    List<WordpressShowPersonnel> showPersonnelList = new List<WordpressShowPersonnel>();
    List<Id> showIdsToQuery = new List<Id>();
    List<Id> contactIdsToQuery = new List<Id>();

    for (Show_Personnel__c showPersonnel : showPersonnelMap.values()) {
      showIdsToQuery.add(showPersonnel.Show__c);

      if (String.isNotBlank(showPersonnel.Contact__c)) {
        contactIdsToQuery.add(showPersonnel.Contact__c);
      }
    }

    Map<Id, Show__c> showMap = new Map<Id, Show__c>(
      [SELECT Event__r.Wordpress_Id__c, Wordpress_Id__c FROM Show__c WHERE Id IN :showIdsToQuery]
    );

    Map<Id, Contact> contactMap = new Map<Id, Contact>(
      [SELECT Wordpress_Id__c FROM Contact WHERE Id IN :contactIdsToQuery]
    );

    for (Show_Personnel__c showPersonnel : showPersonnelMap.values()) {
      Show_Personnel__c oldShowPersonnel = oldShowPersonnelMap != null
        ? oldShowPersonnelMap.get(showPersonnel.Id)
        : null;

      if (
        oldShowPersonnel == null ||
        showPersonnel.Contact__c != oldShowPersonnel.Contact__c ||
        showPersonnel.Status__c != oldShowPersonnel.Status__c
      ) {
        WordpressShowPersonnel wpShowPersonnel = new WordpressShowPersonnel();
        wpShowPersonnel.sf_id = showPersonnel.Id;

        if (showMap != null && !showMap.isEmpty()) {
          wpShowPersonnel.eventid = showMap.get(showPersonnel.Show__c).Event__r.Wordpress_Id__c;
          wpShowPersonnel.showid = showMap.get(showPersonnel.Show__c).Wordpress_Id__c;
        }

        if (!contactMap.isEmpty()) {
          wpShowPersonnel.wp_id = contactMap.get(showPersonnel.Contact__c).Wordpress_Id__c;
        }

        wpShowPersonnel.type = String.isNotBlank(showPersonnel.Type__c)
          ? showPersonnel.Type__c
          : '';

        if (String.isNotBlank(showPersonnel.Status__c) && showPersonnel.Status__c == 'Active') {
          wpShowPersonnel.isActive = '1';
        } else {
          wpShowPersonnel.isActive = '0';
        }

        // Only sync Show Personnel if they are of type Judge/TP Judge and are linked to an Event and Contact
        if (
          String.isNotBlank(wpShowPersonnel.type) &&
          String.isNotBlank(wpShowPersonnel.wp_id) &&
          String.isNotBlank(wpShowPersonnel.eventid) &&
          (wpShowPersonnel.type.contains('Judge Personnel') ||
          wpShowPersonnel.type.contains('TP Judge'))
        ) {
          showPersonnelList.add(wpShowPersonnel);
        }
      }
    }

    if (!showPersonnelList.isEmpty()) {
      return JSON.serialize(showPersonnelList);
    } else {
      return null;
    }
  }
}