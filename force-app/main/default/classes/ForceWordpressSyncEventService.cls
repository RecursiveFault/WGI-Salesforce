public class ForceWordpressSyncEventService {
  public static void causeSync(List<Force_WordPress_Sync_Event__e> wordpressSyncRecords) {
    Set<String> objectIds = new Set<String>();
    Set<String> uniqueObjectTypes = new Set<String>();
    for (Force_WordPress_Sync_Event__e wordpressSyncRecord : wordpressSyncRecords) {
      objectIds.add(wordpressSyncRecord.Object_Id__c);

      uniqueObjectTypes.add(
        Id.valueOf(wordpressSyncRecord.Object_Id__c).getSObjectType().getDescribe().getName()
      );
    }

    // Convert the set of objects to a list so it can be indexed.
    List<String> objectTypes = new List<String>();
    objectTypes.addAll(uniqueObjectTypes);

    List<SObject> sObjects = Database.query(
      'SELECT Id, Force_Sync__c FROM ' +
      objectTypes[0] +
      ' WHERE Id IN :objectIds'
    );

    for (SObject sObj : sObjects) {
      sObj.put('Force_Sync__c', true);
    }

    update sObjects;
  }
}