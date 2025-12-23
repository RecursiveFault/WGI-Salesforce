public without sharing class WGI_Judges_Controller {
    
  @AuraEnabled
  public static List<WGI_Judges_Models.Show> getShows(Integer maxResults){
    List<WGI_Judges_Models.Show> shows = new List<WGI_Judges_Models.Show>();
    Id contactId = WGI_Portal_Utils.getContactId();

    for (Show__c show : [
      SELECT Id, Name, Event__c, Event__r.Name, Event__r.Start_Date__c, Event__r.Location__c,
        (SELECT Type__c, Status__c, Contract_Signed_Date__c FROM Show_Personnel__r WHERE Contact__c = :contactId LIMIT 1)
      FROM Show__c 
      WHERE Event__r.Season__r.Start_Date__c <= :Date.today() AND Event__r.Season__r.End_Date__c > :Date.today()
        AND Id IN (SELECT Show__c FROM Show_Personnel__c WHERE Contact__c = :contactId AND Status__c != 'Inactive')
        AND Show_Date__c >= :Date.today().addDays(-4)
      ORDER BY Event__r.Start_Date__c ASC
    ]) {
      shows.add(new WGI_Judges_Models.Show(show));
    }

    // Handle Limit
    if (maxResults != null && maxResults < shows.size()) {
      List<WGI_Judges_Models.Show> tempShows = new List<WGI_Judges_Models.Show>();
      for (Integer i = 0; i < maxResults; i++){
        tempShows.add(shows[i]);
      }
      shows = tempShows;
    }

    return shows;
  }
  
  @AuraEnabled
  public static WGI_Judges_Models.Judge getMyPersonnelRecord(Id showId){
    Id contactId = WGI_Portal_Utils.getContactId();
    List<String> contractTypes = new List<String>{'Judge Personnel', 'TP Judge', 'Tabulator', 'Site Manager', 'Assistant Site Manager', 'Announcer', 'Commentator', 'Sound Technician', 'Photographer', 'Regional Social', 'Contest Administrator', 'Front of House Manager', 'Back of House Manager'};

    List<Show_Personnel__c> judges = [
      SELECT Id, Name, Status__c, Type__c, Special_Notes__c, Contract_Signed_Date__c, Judge_Name__c, Show__r.Event__r.Name, Show__r.Event__r.Start_Date__c, Number_of_Days__c
      FROM Show_Personnel__c
      WHERE Contact__c = :contactId AND Show__c = :showId AND Type__c IN :contractTypes
      LIMIT 1
    ];

    //Create Judge class instance
    WGI_Judges_Models.Judge judge = judges.size() > 0 ? new WGI_Judges_Models.Judge(judges[0]) : null;

    if(judge != null){
      //Setting the contract powerform links:
      //TP Contract
      judge.tp_contract = Judges_Show_Contracts__c.getOrgDefaults()?.T_P_Show_Contract_URL__c;
      //Caption Contract
      judge.caption_contract = Judges_Show_Contracts__c.getOrgDefaults().Caption_Show_Contract_URL__c;
      //Site Manager
      judge.siteManager_contract = Judges_Show_Contracts__c.getOrgDefaults().Site_Manager__c;
      //Assistant Site Manager
      judge.asstSiteManager_contract = Judges_Show_Contracts__c.getOrgDefaults().Assistant_Site_Manager__c;
      //Announcer
      judge.announcer_contract = Judges_Show_Contracts__c.getOrgDefaults().Announcer__c;
      //Commentator
      judge.commentator_contract = Judges_Show_Contracts__c.getOrgDefaults().Commentator__c;
      //Sound
      judge.sound_contract = Judges_Show_Contracts__c.getOrgDefaults().Sound__c;
      //Regional Social
      judge.regionalSocial_contract = Judges_Show_Contracts__c.getOrgDefaults().Regional_Social__c;
      //Other
      judge.other_contract = Judges_Show_Contracts__c.getOrgDefaults().OtherStaff__c;
      //Photographer
      judge.photo_contract = Judges_Show_Contracts__c.getOrgDefaults().Photographer__c;
      //Contest Administrator
      judge.contestAdmin_contract = Judges_Show_Contracts__c.getOrgDefaults().Contest_Administrator__c;
      //Tabulator
      judge.tabulator_contract = Judges_Show_Contracts__c.getOrgDefaults().Tabulator__c;
      //Front of House Manager
      judge.foh_contract = Judges_Show_Contracts__c.getOrgDefaults().Front_of_House_Manager__c;
      //Back of House Manager
      judge.boh_contract = Judges_Show_Contracts__c.getOrgDefaults().Back_of_House_Manager__c;
    }
    

    return judge;
  }
  
  @AuraEnabled
  public static void updateShowPersonnelRecord(Id recordId, String status){
    Show_Personnel__c sp = new Show_Personnel__c();
    sp.Id = recordId;
    sp.Status__c = status;
    update sp;
  }

  @AuraEnabled
  public static List<WGI_Judges_Models.Requirement> getRequirements(){
    Id contactId = WGI_Portal_Utils.getContactId();
    List<WGI_Judges_Models.Requirement> results = new List<WGI_Judges_Models.Requirement>();

    for (Judge_Requirement__c req : [
      SELECT Id,
        Judge__c,
        Judge__r.Name,
        Content_Document_Id__c,
        Unique_Id__c,
        Status__c,
        Submitted_Date__c,
        Reason_Returned__c,
        DocuSign_Recipient__c,
        Requirement_Source__r.Name,
        Requirement_Source__r.Description__c,
        Requirement_Source__r.Action__c,
        Requirement_Source__r.DocuSign_Powerform_URL__c,
        Requirement_Source__r.Flow_API_Name__c,
        Requirement_Source__r.Required__c,
        Requirement_Source__r.Allow_Multiple_Submissions__c
      FROM Judge_Requirement__c
      WHERE Judge__c = :contactId
      AND Requirement_Source__r.Is_Active__c = true
      ORDER BY Requirement_Source__r.Order__c ASC
    ]) {
      results.add(new WGI_Judges_Models.Requirement(req));
    }

    return results;
  }
}