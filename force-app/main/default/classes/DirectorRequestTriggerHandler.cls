public without sharing class DirectorRequestTriggerHandler extends TriggerManager {
  
  public override void afterUpdate() {
    DirectorRequestService.processApprovedDirectorRequests(
      (Map<Id, Director_Request__c>)Trigger.newMap, 
      (Map<Id, Director_Request__c>)Trigger.oldMap
    );
  }
}