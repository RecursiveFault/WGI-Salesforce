public class AccountTriggerHandler extends TriggerManager {
  public override void beforeInsert() {
    AccountService.countryFieldValidation(Trigger.new, null);
  }

  public override void beforeUpdate() {
    AccountService.countryFieldValidation(Trigger.new, (Map<Id, Account>) Trigger.oldMap);
  }

  public override void afterInsert() {
    if (isTriggerContextActive('Account')) {
      new WordpressOrganizationImportBuilder(Trigger.newMap, null).run();
      new WordpressGroupImportBuilder(Trigger.newMap, null).run();
    }
  }

  public override void afterUpdate() {
    if (isTriggerContextActive('Account')) {
      new WordpressOrganizationImportBuilder(Trigger.newMap, Trigger.oldMap).run();
      new WordpressGroupImportBuilder(Trigger.newMap, Trigger.oldMap).run();
    }
  }
}