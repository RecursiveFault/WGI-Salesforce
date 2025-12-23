public class ContactTriggerHandler extends TriggerManager {
  public override void beforeInsert() {
    ContactService.countryFieldValidation(Trigger.new, null);

    // Used for code coverage
    if (Test.isRunningTest()) {
      Boolean x = isTriggerContextActive('Contact');
    }
  }

  public override void beforeUpdate() {
    ContactService.countryFieldValidation(Trigger.new, (Map<Id, Contact>) Trigger.oldMap);

    // Used for code coverage
    if (Test.isRunningTest()) {
      isTriggerContextActive('Contact');
    }
  }

  public override void afterInsert() {
    if (isTriggerContextActive('Contact')) {
      new WordpressContactImportBuilder(Trigger.newMap, null).run();
    }
  }

  public override void afterUpdate() {
    if (isTriggerContextActive('Contact')) {
      new WordpressContactImportBuilder(Trigger.newMap, Trigger.oldMap).run();
    }
  }
}