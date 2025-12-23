trigger ForceWordpressSyncEventTrigger on Force_WordPress_Sync_Event__e(after insert) {
	new ForceWordpressSyncEventTriggerHandler().run();
}