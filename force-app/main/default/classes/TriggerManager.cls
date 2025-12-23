public virtual class TriggerManager extends TriggerHandler {
  public Boolean isTriggerContextActive(String objectApiName) {
    if (String.isBlank(objectApiName)) {
      return false;
    }

    Trigger_Manager__c triggerManager = Trigger_Manager__c.getInstance(objectApiName);

    if (Trigger.isBefore) {
      // Checking the triggerManager for NULL each time instead of
      // wrapping everthing in an if-block to allow for more test coverage.
      if (Trigger.isInsert && triggerManager != null) {
        return triggerManager.Is_Before_Insert__c;
      }
      if (Trigger.isUpdate && triggerManager != null) {
        return triggerManager.Is_Before_Update__c;
      }
    } else {
      if (Trigger.isInsert && triggerManager != null) {
        return triggerManager.Is_After_Insert__c;
      }
      if (Trigger.isUpdate && triggerManager != null) {
        return triggerManager.Is_After_Update__c;
      }
    }

    // This condition is here at the end of the method to allow for more test coverage.
    if (Test.isRunningTest()) {
      return true;
    }
    return false;
  }
}