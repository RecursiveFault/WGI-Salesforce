({
  doInit: function (component, event, helper) {
    var recordId = component.get("v.recordId");
    var action = component.get("c.getData");
    action.setParams({
      recordId: recordId
    });
    action.setCallback(this, function (res) {
      if (res.getState() === "ERROR") {
        console.log("Error getting alerts", res.getError());
      } else {
        var hasPreviousSeason = res.getReturnValue().hasPreviousSeason;
        component.set("v.hasPreviousSeason", hasPreviousSeason);

        if (hasPreviousSeason) {
          var previousGroupSeason = res.getReturnValue().previousGroupSeason;

          if (previousGroupSeason.Insurance__c && previousGroupSeason.Insurance_Expiration__c) {
            component.set("v.hasInsuranceInfo", true);
            component.set("v.copyInsuranceInfo", false);
            component.set("v.insuranceExpiration", previousGroupSeason.Insurance_Expiration__c);
          }
        }

        var temp = res.getReturnValue().circuits;
        var circuits = [];
        for (var i = 0; i < temp.length; i++) {
          circuits.push({
            label: temp[i].Related_Account__r.Name,
            value: temp[i].Related_Account__c
          });
        }
        component.set("v.circuits", circuits);
      }
    });
    $A.enqueueAction(action);
  },

  handleOnChangeLookup: function (component, event, helper) {
    component.set("v.selectedSeasonId", event.getParams("fields").value);
  },

  handleCheckboxChange: function (component, event, helper) {
    component.set("v.selectedCircuits", event.getParams("fields").value);
  },

  handleInsuranceInfoChange: function (component, event, helper) {
    var insuranceCheckbox = component.find("insurance-checkbox");
    component.set("v.copyInsuranceInfo", insuranceCheckbox.get("v.value"));
  },

  handleCreateNewSeason: function (component, event, helper) {
    var recordId = component.get("v.recordId");
    var selectedCircuits = component.get("v.selectedCircuits");
    var selectedSeasonId = component.get("v.selectedSeasonId");
    var copyInsuranceInfo = component.get("v.copyInsuranceInfo");

    if (selectedSeasonId != null && selectedSeasonId.length > 0) {
      component.set("v.showError", false);
      var action = component.get("c.createRecords");
      action.setParams({
        recordId: recordId,
        circuitsList: selectedCircuits,
        seasonId: selectedSeasonId,
        copyInsurance: copyInsuranceInfo
      });
      action.setCallback(this, function (res) {
        if (res.getState() === "ERROR") {
          console.log("Error getting alerts", res.getError());
        } else {
          var results = res.getReturnValue();
          var toastEvent = $A.get("e.force:showToast");

          component.set("v.transferSuccessful", true);

          if (toastEvent) {
            toastEvent.setParams({
              title: "Success!",
              type: "success",
              message: results
            });
            toastEvent.fire();
          }
          var refreshEvent = $A.get("e.force:refreshView");
          if (refreshEvent) {
            refreshEvent.fire();
          }

          var closeEvent = $A.get("e.force:closeQuickAction");
          if (closeEvent) {
            closeEvent.fire();
          }
        }
      });
      $A.enqueueAction(action);
    } else {
      component.set("v.showError", true);
    }
  }
});