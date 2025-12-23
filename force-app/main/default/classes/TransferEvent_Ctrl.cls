global class TransferEvent_Ctrl {
  @AuraEnabled
  global static String transferEvent(String oldId, String newShowId, String mc) {
    Group_Season_Show__c old_gss = [
      SELECT
        Id,
        Show__c,
        Show__r.Event__c,
        Group_Season__c,
        Performance__c,
        Status__c,
        Participation_Type__c,
        Postmark_Date__c,
        Division_Class__c
      FROM Group_Season_Show__c
      WHERE Id = :oldId
      LIMIT 1
    ];
    old_gss.Status__c = 'Transferred';
    old_gss.Event_Modification_Contact__c = mc;
    update old_gss;

    List<Group_Season_Event__c> gseToUpdate = new List<Group_Season_Event__c>();
    for (Group_Season_Event__c gse : [
      SELECT Id, Registration_Status__c
      FROM Group_Season_Event__c
      WHERE Group_Season__c = :old_gss.Group_Season__c AND Event__c = :old_gss.Show__r.Event__c
    ]) {
      gse.Registration_Status__c = 'Transferred';
      gse.Event_Modification_Contact__c = mc;
      gseToUpdate.add(gse);
    }
    if (!gseToUpdate.isEmpty()) {
      update gseToUpdate;
    }

    List<Group_Season_Show__c> gssToUpdate = new List<Group_Season_Show__c>();
    for (Group_Season_Show__c gss : [
      SELECT Id, Status__c
      FROM Group_Season_Show__c
      WHERE
        Group_Season__c = :old_gss.Group_Season__c
        AND Show__c = :old_gss.Show__c
        AND Id != :oldId
    ]) {
      gss.Status__c = 'Transferred';
      gss.Event_Modification_Contact__c = mc;
      gssToUpdate.add(gss);
    }
    if (!gssToUpdate.isEmpty()) {
      update gssToUpdate;
    }

    Group_Season_Show__c new_gss = new Group_Season_Show__c();
    new_gss.Show__c = newShowId;
    new_gss.Group_Season__c = String.isBlank(old_gss.Group_Season__c)
      ? null
      : old_gss.Group_Season__c;
    new_gss.Participation_Type__c = String.isBlank(old_gss.Participation_Type__c)
      ? null
      : old_gss.Participation_Type__c;
    new_gss.Performance__c = String.isBlank(old_gss.Performance__c) ? null : old_gss.Performance__c;
    new_gss.Division_Class__c = old_gss.Division_Class__c;
    new_gss.Status__c = 'Registered';
    if (old_gss != null && old_gss.Postmark_Date__c != null) {
      new_gss.Postmark_Date__c = old_gss.Postmark_Date__c;
    }
    insert new_gss;

    return 'Group Season Show transferred successfully.';
  }
}