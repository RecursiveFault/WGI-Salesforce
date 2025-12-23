public class AccountRelationshipTriggerHandler extends TriggerManager {
  public override void beforeInsert() {
    Map<Id, Account_Relationship__c> emptyMap = null;
    AccountRelationshipService.setSponsorshipLookup(Trigger.new, emptyMap);
    AccountRelationshipService.validateCircuitListOnInsert(Trigger.new, emptyMap);
  }

  public override void beforeUpdate() {
    AccountRelationshipService.setSponsorshipLookup(
      Trigger.new,
      (Map<Id, Account_Relationship__c>) Trigger.oldMap
    );
  }

  public override void afterInsert() {
    AccountRelationshipService.handleInsert(Trigger.new);
    AccountRelationshipService.circuitRollupToGroup(Trigger.new, null);

    if (isTriggerContextActive('Account_Relationship__c')) {
      new WordpressAcctRelationshipImportBuilder(Trigger.newMap, null).run();
    }
  }

  public override void afterUpdate() {
    AccountRelationshipService.handleUpdate(
      Trigger.new,
      (Map<Id, Account_Relationship__c>) Trigger.oldMap
    );
    AccountRelationshipService.validateCircuitListOnUpdate(
      Trigger.new,
      (Map<Id, Account_Relationship__c>) Trigger.oldMap
    );
    AccountRelationshipService.circuitRollupToGroup(
      Trigger.new,
      (Map<Id, Account_Relationship__c>) Trigger.oldMap  
    );

    if (isTriggerContextActive('Account_Relationship__c')) {
      new WordpressAcctRelationshipImportBuilder(Trigger.newMap, Trigger.oldMap).run();
    }
  }

  public override void afterDelete() {
    AccountRelationshipService.handleDelete(Trigger.old);
    AccountRelationshipService.validateCircuitListOnDelete(Trigger.old);
    AccountRelationshipService.circuitRollupToGroup(Trigger.old, null);
  }
}