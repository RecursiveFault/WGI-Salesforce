public without sharing class StaffMemberTriggerHandler extends TriggerHandler {

  public override void afterInsert() {
    SeasonRequirementService.syncLmsRequirements(groupSeasonIds(Trigger.new));
  }

  public override void afterUpdate() {
    List<Staff_Members__c> changed = new List<Staff_Members__c>();
    Map<Id, Staff_Members__c> oldMap = (Map<Id, Staff_Members__c>) Trigger.oldMap;
    for (Staff_Members__c sm : (List<Staff_Members__c>) Trigger.new) {
      Staff_Members__c old = oldMap.get(sm.Id);
      if (sm.Learning_Status__c != old.Learning_Status__c
          || sm.Group_Approval__c != old.Group_Approval__c
          || sm.Removed__c != old.Removed__c) {
        changed.add(sm);
      }
    }
    if (!changed.isEmpty()) {
      SeasonRequirementService.syncLmsRequirements(groupSeasonIds(changed));
    }
  }

  public override void afterDelete() {
    SeasonRequirementService.syncLmsRequirements(groupSeasonIds(Trigger.old));
  }

  public override void afterUndelete() {
    SeasonRequirementService.syncLmsRequirements(groupSeasonIds(Trigger.new));
  }

  private static Set<Id> groupSeasonIds(List<SObject> records) {
    Set<Id> ids = new Set<Id>();
    for (SObject r : records) {
      Id gsId = (Id) r.get('Group_Season__c');
      if (gsId != null) ids.add(gsId);
    }
    return ids;
  }
}
