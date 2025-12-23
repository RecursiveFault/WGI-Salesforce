public without sharing class WordpressTravelProgramList extends WordpressBaseList implements WordpressListModel {
  public WordpressPagination pagination;
  public List<WordpressTravelProgram> data;

  public override WordpressPagination getPagination() {
    return pagination;
  }

  public override void processExportRecords() {
    Set<String> wpTravelProgramIds = new Set<String>();
    for (WordpressTravelProgram wtp : data) {
      wpTravelProgramIds.add(wtp.ffid);
    }

    Map<String, Travel_Program__c> travelProgramMap = new Map<String, Travel_Program__c>();
    for (Travel_Program__c travelProgram : [
      SELECT Id, Type__c, Company__c, Number__c, Contact__c, Wordpress_Id__c
      FROM Travel_Program__c
    ]) {
      travelProgramMap.put(travelProgram.Wordpress_Id__c, travelProgram);
    }

    List<Travel_Program__c> travelProgramsToInsert = new List<Travel_Program__c>();
    Map<Id, Travel_Program__c> travelProgramsToUpdate = new Map<Id, Travel_Program__c>();
    List<Contact> contacts = [SELECT Id, Wordpress_Id__c FROM Contact];

    for (WordpressTravelProgram wtp : data) {
      Travel_Program__c travelProgram = travelProgramMap.get(wtp.ffid);
      if (travelProgram == null) {
        travelProgram = new Travel_Program__c();
        travelProgramsToInsert.add(travelProgram);
      } else {
        travelProgramsToUpdate.put(travelProgram.Id, travelProgram);
      }

      travelProgram.Wordpress_Id__c = wtp.ffid;
      travelProgram.Company__c = String.isNotBlank(wtp.ffname)
        ? wtp.ffname
        : '';

      travelProgram.Number__c = String.isNotBlank(wtp.ffnumber)
        ? wtp.ffnumber
        : '';

      if (String.isNotBlank(wtp.ffname) && wtp.ffname != 'Known Traveler') {
        travelProgram.Type__c = 'Airline';
      }

      for (Contact c : contacts) {
        if (c.Wordpress_Id__c == wtp.ffcontactid) {
          travelProgram.Contact__c = c.Id;
          break;
        }
      }

      travelProgram.Last_Sync_Time__c = Datetime.now();

      if (
        travelProgram.Id == null && String.isBlank(travelProgram.Contact__c)
      ) {
        // Remove from travelProgramsToInsert since required field is missing.
        for (Integer i = 0; i < travelProgramsToInsert.size(); i++) {
          if (travelProgramsToInsert.get(i) == travelProgram) {
            travelProgramsToInsert.remove(i);
            break;
          }
        }
      }
    }

    if (!travelProgramsToInsert.isEmpty()) {
      insert travelProgramsToInsert;
    }
    if (!travelProgramsToUpdate.isEmpty()) {
      update travelProgramsToUpdate.values();
    }
  }
}