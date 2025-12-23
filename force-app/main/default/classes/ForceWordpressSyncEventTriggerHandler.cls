public class ForceWordpressSyncEventTriggerHandler extends TriggerHandler {
  public override void afterInsert() {
    ForceWordpressSyncEventService.causeSync(Trigger.new);
  }
}