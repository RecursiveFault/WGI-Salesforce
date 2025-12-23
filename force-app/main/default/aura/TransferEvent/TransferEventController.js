({
    doInit : function(component, event, helper) {
        var recordId = component.get('v.recordId');
    },

    handleOnChangeLookup : function(component, event, helper) {
        component.set( "v.selectedRecordId", event.getParams("fields").value);
    },

    handleOnChangeText : function(component, event, helper) {
        component.set( "v.modContact", event.getParams("fields").value);
    },

    handleWantToTransferClick : function(component, event, helper) {
        component.set('v.wantToTransfer', true);
    },

    cancelTransferClick : function(component, event, helper) {
        component.set('v.wantToTransfer', false);
    },

    handleTransferClick : function(component, event, helper) {
        debugger;
        component.set('v.transferInProgress', true);
        
        var recordId = component.get("v.recordId");
        var newShowId = component.get('v.selectedRecordId')[0];
        var modContact = component.get("v.modContact");

        console.log(newShowId);
        
        helper.transferEventHelper(component, recordId, newShowId, modContact);
    }
})