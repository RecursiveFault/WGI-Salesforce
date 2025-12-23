trigger EventRegistrationPlatformEventTrigger on Process_Event_Registration_Form__e (after insert) {
    Set<Id> fsIds = new Set<Id>();
    for (Process_Event_Registration_Form__e event : Trigger.new) {
        if (String.isNotBlank(event.FS_Record_Id__c)) {
            fsIds.add(event.FS_Record_Id__c);
        }
    }
    if (!fsIds.isEmpty()) {
        WGI_Directors_EvtRegProcessor.QueueableHandler processor = new WGI_Directors_EvtRegProcessor.QueueableHandler(new List<Id>(fsIds));
        System.enqueueJob(processor);
    }
}