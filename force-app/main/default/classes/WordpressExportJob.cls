global without sharing class WordpressExportJob implements Schedulable {
  global void execute(SchedulableContext sc) {
    List<Wordpress_Export_Task__mdt> exportTasks = [
      SELECT
        Id,
        MasterLabel,
        DeveloperName,
        Endpoint_Name__c,
        Task_Processor_Class_Override__c,
        List_Model_Class_Name__c,
        Active__c,
        Order__c
      FROM Wordpress_Export_Task__mdt
      WHERE Active__c = true
      ORDER BY Order__c ASC
    ];

    if (!exportTasks.isEmpty()) {
      System.enqueueJob(new WordpressExportRunner(exportTasks));
    }
  }
}