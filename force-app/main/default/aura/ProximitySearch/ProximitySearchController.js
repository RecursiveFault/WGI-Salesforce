({
  doInit: function(component, event, helper) {},

  campaignLookupSearch: function(component, event, helper) {
    const lookupComponent = event.getSource();
    const serverSearchAction = component.get("c.searchCampaigns");
    lookupComponent.search(serverSearchAction);
  },

  onCampaignSelected: function(component, event, helper) {
    const selectedCampaigns = component.get("v.selectedCampaigns");
    if (selectedCampaigns && selectedCampaigns.length) {
      component.set("v.showSpinner", true);
      helper
        .loadCampaignMemberStatuses(component, selectedCampaigns[0].id)
        .then(
          $A.getCallback(function(campaignMemberStatuses) {
            component.set("v.showSpinner", false);
            component.set("v.campaignMemberStatuses", campaignMemberStatuses);
            if (campaignMemberStatuses && campaignMemberStatuses.length) {
              component.set("v.campaignMemberStatus", campaignMemberStatuses[0].value);
            }
          })
        )
        .catch(
          $A.getCallback(function(err) {
            component.set("v.showSpinner", false);
            component.find("notifLib").showToast({
              title: "Error loading campaign member statuses",
              message: err && err.length ? err[0].message : err,
              variant: "error"
            });
          })
        );
    } else {
      component.set("v.campaignMemberStatuses", []);
      component.set("v.campaignMemberStatus", null);
    }
  },

  seasonLookupSearch: function(component, event, helper) {
    const lookupComponent = event.getSource();
    const serverSearchAction = component.get("c.searchSeasons");
    lookupComponent.search(serverSearchAction);
  },

  onCancel: function(component, event, helper) {
    $A.get("e.force:closeQuickAction").fire();
  },

  onSearch: function(component, event, helper) {
    const formEl = component.find("proximitySearchForm").getElement();
    const noCampaignSelected =
      component.get("v.selectedCampaignOption") === "Existing" &&
      (!component.get("v.selectedCampaigns") || !component.get("v.selectedCampaigns").length);

    if (!formEl.checkValidity() || noCampaignSelected) {
      component.find("notifLib").showToast({
        title: "Action Required",
        message: "Please complete all required fields before clicking Submit.",
        variant: "error"
      });
      return;
    }

    component.set("v.showSpinner", true);
    helper
      .searchForClosestGroups(component)
      .then(
        $A.getCallback(function(numberOfGroupSeasons) {
          const selectedCampaignOption = component.get("v.selectedCampaignOption");
          let message =
            numberOfGroupSeasons + " group seasons(s) were found for your search criteria.";
          if (numberOfGroupSeasons > 0) {
            if (selectedCampaignOption === "New") {
              message += " Do you want to create the campaign and members?";
            } else {
              message += " Do you want to add members to the existing campaign?";
            }
          }
          const messageRes = confirm(message);
          if (numberOfGroupSeasons > 0 && messageRes) {
            let successMessage;
            if (selectedCampaignOption === "New") {
              successMessage = "Your campaign and members were created successfully!";
            } else {
              successMessage = "Your campaign members were created successfully!";
            }

            helper
              .addCampaignMembers(component)
              .then(
                $A.getCallback(function(campaignId) {
                  component.set("v.showSpinner", false);
                  component.find("notifLib").showToast({
                    variant: "success",
                    header: "Success",
                    message: successMessage
                  });
                  var navEvt = $A.get("e.force:navigateToSObject");
                  navEvt.setParams({
                    recordId: campaignId,
                    slideDevName: "detail"
                  });
                  navEvt.fire();
                })
              )
              .catch(
                $A.getCallback(function(err) {
                  component.set("v.showSpinner", false);
                  component.find("notifLib").showToast({
                    title: "Error",
                    message: err && err.length ? err[0].message : err,
                    variant: "error"
                  });
                })
              );
          } else {
            component.set("v.showSpinner", false);
          }
        })
      )
      .catch(
        $A.getCallback(function(err) {
          component.set("v.showSpinner", false);
          component.find("notifLib").showToast({
            title: "Error",
            message: err && err.length ? err[0].message : err,
            variant: "error"
          });
        })
      );
  }
});