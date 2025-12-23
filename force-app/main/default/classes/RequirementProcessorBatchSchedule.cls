global class RequirementProcessorBatchSchedule implements Schedulable{

    global void execute(SchedulableContext sc) {
        RequirementProcessorBatch batchJob = new RequirementProcessorBatch();
        Database.executeBatch(batchJob, 5);
    }
    
}