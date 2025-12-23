trigger UserChangeEventTrigger on UserChangeEvent (after insert) {

    for (UserChangeEvent event : Trigger.New) {
 
          EventBus.ChangeEventHeader header = event.ChangeEventHeader; 
 
          if(header.changedFields.contains('Email') && header.changeType == 'Update'){
 
             UserChangeEventService.syncEmail(header.recordids);
       } 
   }
}