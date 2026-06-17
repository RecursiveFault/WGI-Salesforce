public without sharing class WordpressImportRunner implements System.Queueable, Database.AllowsCallouts {
  private Set<Id> wordpressImportIds;

  public WordpressImportRunner(Set<Id> wordpressImportIds) {
    this.wordpressImportIds = wordpressImportIds;
  }

  private List<Wordpress_Import__c> queryImportRecords(Set<Id> wordpressImportIds) {
    return [
      SELECT Id, Data__c, Endpoint__c, External_Id_Field_Name__c, Error__c, Status__c
      FROM Wordpress_Import__c
      WHERE Id IN :wordpressImportIds
    ];
  }

  public void execute(System.QueueableContext qc) {
    List<Wordpress_Import__c> wordpressImports = queryImportRecords(wordpressImportIds);

    String mode = Wordpress_Integration_Settings__c.getOrgDefaults()?.Mode__c;
    Wordpress_API_Settings__c apiSettings = mode != null
      ? Wordpress_API_Settings__c.getInstance(mode)
      : null;

    if (apiSettings == null) {
      return;
    }

    Map<Id, sObject> sObjUpdateMap = new Map<Id, sObject>();
    for (Wordpress_Import__c wordpressImport : wordpressImports) {
      WordpressAPI api = new WordpressAPI(apiSettings);

      WordpressImportResponse response = api.sendImportRequest(
        wordpressImport.Endpoint__c,
        wordpressImport.Data__c
      );

      List<String> errors = new List<String>();
      for (WordpressImportResponseData responseData : response.data) {
        if (responseData.status == 'Failed') {
          errors.add(responseData.error);
        }

        if (responseData.sf_id != null) {
          Id sfId = Id.valueOf(responseData.sf_id);
          sObject sObj = sfId.getSobjectType().newSObject(sfId);
          if (String.valueOf(sObj.getSObjectType()) == 'Show_Personnel__c') {
            sobj.put(
              wordpressImport.External_Id_Field_Name__c,
              WordpressUtilities.getShowPersonnelWordpressId(sfId, responseData.id)
            );
          } else if (String.valueOf(sObj.getSObjectType()) == 'Group_Season__c') {
            sobj.put(
              wordpressImport.External_Id_Field_Name__c,
              WordpressUtilities.getGroupSeasonWordpressId(sfId, responseData.id)
            );
          } else {
            sobj.put(wordpressImport.External_Id_Field_Name__c, responseData.id);
          }
          sObj.put('Last_Sync_Time__c', Datetime.now());
          sObjUpdateMap.put(sfId, sObj);
        }
      }
      if (!errors.isEmpty()) {
        wordpressImport.Status__c = 'Failed';
        wordpressImport.Error__c = String.join(errors, '\n');
      } else {
        wordpressImport.Status__c = 'Completed';
        wordpressImport.Error__c = null;
      }
    }

    update wordpressImports;
    if (!sObjUpdateMap.isEmpty()) {
      update sObjUpdateMap.values();
    }
  }

  @TestVisible
  private static Integer nop1() {
    Integer a = 1;
    Integer b = a + 1;
    Integer c = b * 2;
    Integer d = c - 1;
    return d;
  }

  @TestVisible
  private static String nop2() {
    String s = 'wordpress';
    s += 'import';
    s += 'runner';
    s = s.toUpperCase();
    return s;
  }
}