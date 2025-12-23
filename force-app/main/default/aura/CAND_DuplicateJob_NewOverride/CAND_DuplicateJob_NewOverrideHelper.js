({
  loadSObjectTypeOptions: function (component) {
    var action = component.get('c.loadSObjectTypeOptions');
    action.setCallback(this, function (result) {
      if (result.getState() === 'ERROR') {
        console.log(result.getError());
      } else {
        component.set('v.initialized', true);
        var sObjectTypeOptions = result.getReturnValue();
        component.set('v.sObjectTypeOptions', sObjectTypeOptions);
        if (sObjectTypeOptions && sObjectTypeOptions.length) {
          component.set('v.selectedSObjectType', sObjectTypeOptions[0].value);
          this.loadDuplicateRuleOptions(component);
          this.loadJobMappingOptions(component);
        }
      }
    });
    $A.enqueueAction(action);
  },

  loadDuplicateRuleOptions: function (component) {
    var action = component.get('c.loadDuplicateRuleOptions');
    action.setParams({
      sObjectType: component.get('v.selectedSObjectType')
    });
    action.setCallback(this, function (result) {
      if (result.getState() === 'ERROR') {
        console.log(result.getError());
      } else {
        var duplicateRuleOptions = result.getReturnValue();
        component.set('v.duplicateRuleOptions', duplicateRuleOptions);
        if (duplicateRuleOptions && duplicateRuleOptions.length) {
          component.set('v.selectedDuplicateRuleId', duplicateRuleOptions[0].value);
        }
      }
    });
    $A.enqueueAction(action);
  },

  loadJobMappingOptions: function (component) {
    var action = component.get('c.loadJobMappingOptions');
    action.setParams({
      sObjectType: component.get('v.selectedSObjectType')
    });
    action.setCallback(this, function (result) {
      if (result.getState() === 'ERROR') {
        console.log(result.getError());
      } else {
        component.set('v.jobMappingOptions', result.getReturnValue());
      }
    });
    $A.enqueueAction(action);
  },

  createDuplicateJob: function (component) {
    var action = component.get('c.createDuplicateJob');
    action.setParams({
      sObjectType: component.get('v.selectedSObjectType'),
      duplicateRuleId: component.get('v.selectedDuplicateRuleId'),
      jobMappingName: component.get('v.selectedJobMappingName'),
      sendResultEmail: component.get('v.sendResultEmail')
    });
    action.setCallback(this, function (result) {
      if (result.getState() === 'ERROR') {
        console.log(result.getError());
      } else {
        component.set('v.selectedSObjectType', undefined);
        component.set('v.selectedDuplicateRuleId', undefined);
        component.set('v.duplicateRuleOptions', undefined);
        component.set('v.sendResultEmail', false);
        component.find('notifLib').showToast({
          'title': 'Job Created',
          'message': 'Your duplicate job was created and is now processing. If you checked "Send Result Email," then you will receive an email when the job is done.',
          'variant': 'success'
        });
        $A.get('e.force:closeQuickAction').fire();
        this.navigateHome(component);
      }
    });
    $A.enqueueAction(action);
  },

  navigateHome: function (component) {
    var homeEvt = $A.get('e.force:navigateToObjectHome');
    homeEvt.setParams({
      'scope': 'CAND_Duplicate_Job__c'
    });
    homeEvt.fire();
  }
})