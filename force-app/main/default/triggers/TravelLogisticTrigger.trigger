trigger TravelLogisticTrigger on Travel_Logistic__c(
  before insert, before update
) {
  new TravelLogisticTriggerHandler().run();
}