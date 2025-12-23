public class TravelLogisticTriggerHandler extends TriggerHandler {
  public override void beforeInsert() {
    TravelLogisticService.setShowPersonnelOnInsert(Trigger.new);
  }
  public override void beforeUpdate() {
    TravelLogisticService.setShowPersonnelOnUpdate(
      Trigger.new,
      (Map<Id, Travel_Logistic__c>) Trigger.oldMap
    );
  }
}