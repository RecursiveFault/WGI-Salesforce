// Scheduled job 
public inherited sharing class ContactPublicGroupRecalculateServiceJob implements Database.Batchable<sObject>, Schedulable, Database.Stateful {
  /**
   * @description The name for this scheduled batch job
   */
  public static final String JOB_NAME = 'Recalculate Contact Public Group Access';
  
  public String query;
  public String selectStatement = 'SELECT Id, Recalculate_Public_Group__c, Experience_Cloud_User__c, Judge_Public_Group_Access__c FROM Contact ';
  public Set<Id> contactIds = new Set<Id>();
  
  // Process a list of Contacts where the Recalculate_Public_Group__c field is set to true.
  public ContactPublicGroupRecalculateServiceJob(){
    this.query = this.selectStatement + 'WHERE Recalculate_Public_Group__c = TRUE AND Experience_Cloud_User__c != NULL';
  }

  // Optional where clause parameter
  public ContactPublicGroupRecalculateServiceJob(String whereClause){
    this.query = this.selectStatement;
    if (!String.isBlank(whereClause)){
      this.query += whereClause.contains('WHERE') ? whereClause : 'WHERE ' + whereClause;
    }   
  }

  /**
   * @description Queries and returns Contact records that are 'Ready to Process'
   *
   * @param bc - A Database.BatchableContext   
   * @return A list of Contacts who have an existing Experience Cloud User and have their Recalculate_Public_Group__c field set to true
   */
  public Database.QueryLocator start(Database.BatchableContext bc) {
    return Database.getQueryLocator(query);
  }

  /**
   * @description Schedules the ContactPublicGroupRecalculateServiceJob for execution.
   *
   * @param sc - A SchedulableContext
   */
  public void execute(SchedulableContext sc) {
    Database.executeBatch(new ContactPublicGroupRecalculateServiceJob());
  }

  public void execute(Database.BatchableContext bc, List<Contact> contacts) {
    for (Contact con : contacts) {
      this.contactIds.add(con.Id);
    }

    ContactPublicGroupRecalculateService.processPublicGroups(contacts);
  }
  
  public void finish(Database.BatchableContext bc) {
    System.debug(this.contactIds);
    ContactPublicGroupRecalculateService.setContactPublicGroupFlags(this.contactIds); 
    // Check batch status 
    // AsyncApexJob a = [
    //   SELECT Id, Status, NumberOfErrors, JobItemsProcessed, TotalJobItems, CreatedBy.Email, ExtendedStatus
    //   FROM AsyncApexJob 
    //   WHERE Id = :bc.getJobId()
    // ]; 

    // if(a.Status == 'Completed') {  
    //   List<Contact> contactsToUpdate = [
    //     SELECT Id, Recalculate_Public_Group__c, Experience_Cloud_User__c
    //     FROM Contact 
    //     WHERE Recalculate_Public_Group__c = true 
    //       AND Experience_Cloud_User__C != null
    //   ];

    //   try {
        
    //   } catch (Exception e) {
    //     System.debug(e);
    //   }
    // }
  }
  
  /**
   * @description Schedules the ContactPublicGroupRecalculateService for execution according to the specified
   * Cron Expression.
   *
   * @param cronExp - A Cron Expression used to schedule the job
   */
  public static void schedule(String cronExp) {
    cronExp = cronExp != null ? cronExp : '0 0 22 1/1 * ? *';
    System.schedule(JOB_NAME, cronExp, new ContactPublicGroupRecalculateServiceJob());
  }

  /**
   * @description Unschedules the ContactPublicGroupRecalculateService if any are currently scheduled.
   */
  public static void unschedule() {
    List<CronTrigger> scheduledJobs = [
      SELECT Id, CronJobDetail.Name
      FROM CronTrigger
      WHERE CronJobDetail.Name = :JOB_NAME
    ];

    if (!scheduledJobs.isEmpty()) {
      System.abortJob(scheduledJobs[0].Id);
    }
  }
}