({
  loadCampaignMemberStatuses: function(component, campaignId) {
    return new Promise(
      function(resolve, reject) {
        const action = component.get("c.loadCampaignMemberStatuses");
        action.setParams({
          campaignId: campaignId
        });
        action.setCallback(this, function(result) {
          if (result.getState() === "ERROR") {
            reject(result.getError());
          } else {
            resolve(result.getReturnValue());
          }
        });
        $A.enqueueAction(action);
      }.bind(this)
    );
  },

  searchForClosestGroups: function(component) {
    return new Promise(
      function(resolve, reject) {
        const action = component.get("c.searchForClosestGroups");
        const params = {
          accountId: component.get("v.recordId"),
          distance: component.get("v.distance")
        };
        if (component.get("v.selectedSeasonOption") === "Choose Specific") {
          params.seasonOnward = component.get("v.seasonOnward");
          const seasons = component.get("v.selectedSeasons");
          if (seasons && seasons.length) {
            params.seasonId = seasons[0].id;
          }
        }
        action.setParams(params);
        action.setCallback(this, function(result) {
          if (result.getState() === "ERROR") {
            reject(result.getError());
          } else {
            resolve(result.getReturnValue());
          }
        });
        $A.enqueueAction(action);
      }.bind(this)
    );
  },

  addCampaignMembers: function(component) {
    return new Promise(
      function(resolve, reject) {
        const action = component.get("c.addCampaignMembers");
        const params = {
          accountId: component.get("v.recordId"),
          distance: component.get("v.distance")
        };
        debugger;
        if (component.get("v.selectedSeasonOption") === "Choose Specific") {
          params.seasonOnward = component.get("v.seasonOnward");
          const seasons = component.get("v.selectedSeasons");
          if (seasons && seasons.length) {
            params.seasonId = seasons[0].id;
          }
        }
        if (component.get("v.selectedCampaignOption") === "New") {
          params.campaignName = component.get("v.newCampaignName");
        } else {
          const campaigns = component.get("v.selectedCampaigns");
          if (campaigns && campaigns.length) {
            params.campaignId = campaigns[0].id;
          }
          params.campaignMemberStatus = component.get("v.campaignMemberStatus");
        }
        action.setParams(params);
        action.setCallback(this, function(result) {
          if (result.getState() === "ERROR") {
            reject(result.getError());
          } else {
            resolve(result.getReturnValue());
          }
        });
        $A.enqueueAction(action);
      }.bind(this)
    );
  }
});