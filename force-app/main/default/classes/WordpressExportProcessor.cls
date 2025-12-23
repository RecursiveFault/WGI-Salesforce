public without sharing class WordpressExportProcessor implements System.Queueable {
  private Id wordpressExportId;
  private Wordpress_Export__c wordpressExport;
  private Boolean processAllPending = false;

  public WordpressExportProcessor() {
    this.processAllPending = true;
    List<Wordpress_Export__c> exports = [
      SELECT Id, Data__c, Status__c, List_Model_Class__c
      FROM Wordpress_Export__c
      WHERE Status__c = 'Pending'
      ORDER BY CreatedDate ASC, Name ASC
      LIMIT 1
    ];
    if (exports.isEmpty()) {
      exports = [
        SELECT Id, Data__c, Status__c, List_Model_Class__c
        FROM Wordpress_Export__c
        WHERE Status__c = 'Need to Reprocess'
        ORDER BY LastModifiedDate ASC
        LIMIT 1
      ];
    }
    if (!exports.isEmpty()) {
      wordpressExport = exports[0];
    }
  }

  public WordpressExportProcessor(Id wordpressExportId) {
    this.wordpressExportId = wordpressExportId;
    this.wordpressExport = queryWordpressExport(wordpressExportId);
  }

  public WordpressExportProcessor(Wordpress_Export__c wordpressExport) {
    this.wordpressExport = wordpressExport;
  }

  private Wordpress_Export__c queryWordpressExport(Id wordpressExportId) {
    return [
      SELECT Id, Data__c, Status__c, List_Model_Class__c
      FROM Wordpress_Export__c
      WHERE Id = :wordpressExportId
    ];
  }

  public void execute(System.QueueableContext qc) {
    if (wordpressExport == null) {
      return;
    }

    WordpressIntegration.exportProcessorRunning = true;

    wordpressExport.Error__c = null;
    wordpressExport.Status__c = 'Processing';
    update wordpressExport;

    try {
      WordpressListModel listModel = (WordpressListModel) JSON.deserialize(
        wordpressExport.Data__c,
        Type.forName(wordpressExport.List_Model_Class__c)
      );
      listModel.processExportRecords();
      wordpressExport.Status__c = listModel.getStatus();
    } catch (Exception ex) {
      wordpressExport.Error__c = ex.getMessage();
      wordpressExport.Stack_Trace__c = ex.getStackTraceString();
      wordpressExport.Status__c = 'Failed';
    }

    update wordpressExport;
    WordpressIntegration.exportProcessorRunning = false;

    if (
      processAllPending &&
      wordpressExport.Status__c != 'Failed' &&
      wordpressExport.Status__c != 'Need to Reprocess'
    ) {
      System.enqueueJob(new WordpressExportProcessor());
    }
  }
}