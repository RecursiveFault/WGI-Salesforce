public inherited sharing class WordpressImportService {
  public static void handlePendingWordpressImports(
    List<Wordpress_Import__c> wordpressImports,
    Map<Id, Wordpress_Import__c> oldMap
  ) {
    Set<Id> wordpressImportIds = new Set<Id>();
    for (Wordpress_Import__c wordpressImport : wordpressImports) {
      Wordpress_Import__c oldWordpressImport = (oldMap != null)
        ? oldMap.get(wordpressImport.Id)
        : null;
      if (
        wordpressImport.Status__c == 'Pending' &&
        (oldMap == null ||
        wordpressImport.Status__c != oldWordpressImport.Status__c)
      ) {
        wordpressImportIds.add(wordpressImport.Id);
      }
    }
    if (!wordpressImportIds.isEmpty()) {
      System.enqueueJob(new WordpressImportRunner(wordpressImportIds));
    }
  }
}