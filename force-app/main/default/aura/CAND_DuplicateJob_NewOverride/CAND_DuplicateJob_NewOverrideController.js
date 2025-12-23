({
  doInit: function(component, event, helper) {
    helper.loadSObjectTypeOptions(component);
  },

  onSObjectTypeChange: function(component, event, helper) {
    helper.loadDuplicateRuleOptions(component);
    helper.loadJobMappingOptions(component);
  },

  onCancel: function(component, event, helper) {
    helper.navigateHome(component);
  },

  onSubmit: function(component, event, helper) {
    helper.createDuplicateJob(component);
  }
})