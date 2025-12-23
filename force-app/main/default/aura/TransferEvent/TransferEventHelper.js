({
  transferEventHelper : function(component, recordId, newShowId, modContact) {
    var action = component.get("c.transferEvent");       
    action.setParams({
      oldId : recordId,
      newShowId : newShowId,
      mc : modContact
    });
    action.setCallback(this, function(res) {
      
      if(res.getState() === "ERROR") {
        console.log("Error getting alerts", res.getError());
      } else {
        var results = res.getReturnValue();
        var toastEvent = $A.get("e.force:showToast");
    
        component.set('v.transferSuccessful', true);
      
        if(toastEvent) {
          toastEvent.setParams({
            "title": "Success!",
            "type": "success",
            "message": results
          });
          toastEvent.fire();
        }
        var refreshEvent = $A.get('e.force:refreshView');
        if(refreshEvent) { refreshEvent.fire(); }
        
        var closeEvent = $A.get("e.force:closeQuickAction");
        if(closeEvent) { closeEvent.fire(); }
      }
      component.set('v.wantToTransfer', false);
      component.set('v.transferInProgress', false);
    });
    $A.enqueueAction(action);
  }
})