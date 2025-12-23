public without sharing class WordpressExportRunner implements System.Queueable, Database.AllowsCallouts {
  private Wordpress_Integration_Settings__c integrationSettings;
  private Wordpress_API_Settings__c apiSettings;
  private List<WordpressExportTaskConfig> taskConfigs;
  private WordpressExportTaskConfig currentTaskConfig;

  public WordpressExportRunner(List<Wordpress_Export_Task__mdt> tasks) {
    if (tasks == null || tasks.isEmpty()) {
      throw new WordpressIntegrationException(
        'WordpressExportRunner requires at least one task to run!'
      );
    }
    this.integrationSettings = Wordpress_Integration_Settings__c.getOrgDefaults();
    this.apiSettings = Wordpress_API_Settings__c.getInstance(integrationSettings.Mode__c);

    taskConfigs = new List<WordpressExportTaskConfig>();
    for (Wordpress_Export_Task__mdt exportTask : tasks) {
      WordpressExportTaskConfig taskConfig = new WordpressExportTaskConfig();
      taskConfig.endpointName = exportTask.Endpoint_Name__c;
      taskConfig.taskProcessorClassOverride = exportTask.Task_Processor_Class_Override__c;
      taskConfig.listModelClassName = exportTask.List_Model_Class_Name__c;

      String startDateTimeStringGMT = String.valueOf(
        DateTime.now()
          .addMinutes(Integer.valueOf(integrationSettings.Check_Time_Minutes__c) * -1)
          .formatGmt('yyyy-MM-dd\'%20\'HH:mm:ss')
      );
      taskConfig.startDate = startDateTimeStringGMT;
      taskConfig.endDate = Datetime.now();
      taskConfig.recordLimit = Integer.valueOf(integrationSettings.Export_Limit__c);
      taskConfig.recordOffset = 0;
      taskConfigs.add(taskConfig);
    }
    this.currentTaskConfig = taskConfigs.remove(0);
  }

  public WordpressExportRunner(List<WordpressExportTaskConfig> taskConfigs) {
    this.taskConfigs = taskConfigs;
    if (taskConfigs == null || taskConfigs.isEmpty()) {
      throw new WordpressIntegrationException(
        'WordpressExportRunner requires at least one task config to run!'
      );
    }
    this.currentTaskConfig = taskConfigs.remove(0);
    this.integrationSettings = Wordpress_Integration_Settings__c.getOrgDefaults();
    this.apiSettings = Wordpress_API_Settings__c.getInstance(integrationSettings.Mode__c);
  }

  public void execute(QueueableContext qc) {
    // TODO: refactor to just save records to the database
    // WordpressExportTaskProcessor processor = new WordpressExportTaskProcessor();
    // if (String.isNotEmpty(currentTaskConfig.taskProcessorClassOverride)) {
    //   processor = (WordpressExportTaskProcessor) Type.forName(
    //       currentTaskConfig.taskProcessorClassOverride
    //     )
    //     .newInstance();
    // }
    // processor.setAPI(new WordpressAPI(apiSettings));
    // processor.setTaskConfig(currentTaskConfig);
    // WordpressPagination pagination = processor.run();

    WordpressAPI api = new WordpressAPI(apiSettings);
    String jsonRes = api.sendExportRequest(
      currentTaskConfig.endpointName,
      currentTaskConfig.startDate,
      currentTaskConfig.endDate,
      currentTaskConfig.recordLimit,
      currentTaskConfig.recordOffset
    );

    WordpressListModel listModel = (WordpressListModel) JSON.deserialize(
      jsonRes,
      Type.forName(currentTaskConfig.listModelClassName)
    );

    Wordpress_Export__c wordpressExport = new Wordpress_Export__c();
    wordpressExport.Data__c = jsonRes;
    wordpressExport.Status__c = 'Pending';
    wordpressExport.List_Model_Class__c = currentTaskConfig.listModelClassName;

    if (
      String.isNotBlank(wordpressExport.Data__c) &&
      !wordpressExport.Data__c.contains('"record_total":0')
    ) {
      insert wordpressExport;
    } else {
      System.debug(
        'Export received without data for list model class ' +
        currentTaskConfig.listModelClassName +
        '.'
      );
    }

    // if more records exist for the current API call, re-queue the same task and pass along the pagination information
    if (listModel.getPagination() != null && listModel.getPagination().hasMore()) {
      currentTaskConfig.recordLimit = listModel.getPagination().record_limit;
      currentTaskConfig.recordOffset += currentTaskConfig.recordLimit;
      if (taskConfigs.isEmpty()) {
        taskConfigs.add(currentTaskConfig);
      } else {
        taskConfigs.add(0, currentTaskConfig);
      }
    }

    if (!taskConfigs.isEmpty()) {
      System.enqueueJob(new WordpressExportRunner(taskConfigs));
    } else {
      System.enqueueJob(new WordpressExportProcessor());
    }
  }
}