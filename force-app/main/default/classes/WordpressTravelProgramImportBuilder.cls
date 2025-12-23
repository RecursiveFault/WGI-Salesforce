public without sharing class WordpressTravelProgramImportBuilder extends WordpressImportBuilder {
  public WordpressTravelProgramImportBuilder(
    Map<Id, sObject> recordMap,
    Map<Id, sObject> oldRecordMap
  ) {
    super(recordMap, oldRecordMap, 'frequent-fliers');
  }

  public override String getExternalIdFieldName() {
    return Travel_Program__c.Wordpress_Id__c.getDescribe().getName();
  }

  public override String buildImportData() {
    Map<Id, Travel_Program__c> travelProgramMap = (Map<Id, Travel_Program__c>) this.getRecordMap();
    Map<Id, Travel_Program__c> oldTravelProgramMap = (Map<Id, Travel_Program__c>) this.getOldRecordMap();
    List<WordpressTravelProgram> travelProgramList = new List<WordpressTravelProgram>();
    List<Id> contactIdsToQuery = new List<Id>();

    for (Travel_Program__c travelProgram : travelProgramMap.values()) {
      if (String.isNotBlank(travelProgram.Contact__c)) {
        contactIdsToQuery.add(travelProgram.Contact__c);
      }
    }

    Map<Id, Contact> contacts = new Map<Id, Contact>(
      [SELECT Id, Wordpress_Id__c FROM Contact WHERE Id IN :contactIdsToQuery]
    );

    for (Travel_Program__c travelProgram : travelProgramMap.values()) {
      Travel_Program__c oldTravelProgram = oldTravelProgramMap != null
        ? oldTravelProgramMap.get(TravelProgram.Id)
        : null;
      if (
        oldTravelProgram == null ||
        travelProgram.Type__c != oldTravelProgram.Type__c ||
        (travelProgram.Type__c == null &&
        travelProgram.Company__c != oldTravelProgram.Company__c) ||
        travelProgram.Number__c != oldTravelProgram.Number__c ||
        travelProgram.Contact__c != oldTravelProgram.Contact__c
      ) {
        WordpressTravelProgram wpTravelProgram = new WordpressTravelProgram();
        wpTravelProgram.sf_id = travelProgram.Id;
        wpTravelProgram.ffname = String.isNotBlank(travelProgram.Company__c)
          ? travelProgram.Company__c
          : '';
        wpTravelProgram.ffnumber = String.isNotBlank(travelProgram.Number__c)
          ? travelProgram.Number__c
          : '';
        wpTravelProgram.ffcontactid = contacts.get(travelProgram.Contact__c)
          .Wordpress_Id__c;
        wpTravelProgram.ffid = String.isNotBlank(travelProgram.Wordpress_Id__c)
          ? travelProgram.Wordpress_Id__c
          : '';

        if (String.isNotBlank(wpTravelProgram.ffcontactid)) {
          travelProgramList.add(wpTravelProgram);
        }
      }
    }

    if (!travelProgramList.isEmpty()) {
      return JSON.serialize(travelProgramList);
    } else {
      return null;
    }
  }
}