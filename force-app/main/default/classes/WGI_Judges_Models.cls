public without sharing class WGI_Judges_Models {

  public class Show {
    @AuraEnabled
    public Id id;
    @AuraEnabled
    public String name;
    @AuraEnabled
    public Id event_id;
    @AuraEnabled
    public String event_name;
    @AuraEnabled
    public Date event_date;
    @AuraEnabled
    public String event_location;
    @AuraEnabled
    public String judge_type;
    @AuraEnabled
    public String judge_status;
    @AuraEnabled
    public Date judge_contract;
    
    public Show() {}
    public Show(Show__c show) {
      this.id = show.Id;
      this.name = show.Name;
      this.event_id = show.Event__c;
      this.event_name = show.Event__r.Name;
      this.event_date = show.Event__r.Start_Date__c;
      this.event_location = show.Event__r.Location__c;
      this.judge_type = show.Show_Personnel__r[0]?.Type__c;
      this.judge_status = show.Show_Personnel__r[0]?.Status__c;

      List<String> nonContractTypes = new List<String>{'Administrator', 'Medical', 'Other', 'WC Contractor', 'Media Team'};

      //if judge_type is in the list above, then set judge_contract to a placeholder date, otherwise use Contract_Signed_Date
      for(String contractType : nonContractTypes) {
        if(show.Show_Personnel__r[0]?.Type__c == contractType) {
          Date placeHolder = date.newInstance(2020, 20, 20);
          this.judge_contract = placeHolder;
          break;
        } else {
          this.judge_contract = show.Show_Personnel__r[0]?.Contract_Signed_Date__c;
        }
      }
    }
  }

  public class Judge {
    @AuraEnabled
    public Id id;
    @AuraEnabled
    public String name;
    @AuraEnabled
    public String full_name;
    @AuraEnabled
    public String type;
    @AuraEnabled
    public String notes;
    @AuraEnabled
    public String status;
    @AuraEnabled
    public Date contract_signed;
    @AuraEnabled
    public String event_name;
    @AuraEnabled
    public String event_date;
    @AuraEnabled
    public String tp_contract;
    @AuraEnabled
    public String caption_contract;
    @AuraEnabled
    public String siteManager_contract;
    @AuraEnabled
    public String asstSiteManager_contract;
    @AuraEnabled
    public String announcer_contract;
    @AuraEnabled
    public String commentator_contract;
    @AuraEnabled
    public String sound_contract;
    @AuraEnabled
    public String regionalSocial_contract;
    @AuraEnabled
    public String other_contract;
    @AuraEnabled
    public String photo_contract;
    @AuraEnabled
    public String contestAdmin_contract;
    @AuraEnabled
    public String tabulator_contract;
    @AuraEnabled
    public String foh_contract;
    @AuraEnabled
    public String boh_contract;
    @AuraEnabled
    public Boolean is_active;
    @AuraEnabled
    public String numDays;
    
    public Judge() {}
    public Judge(Show_Personnel__c sp) {
      this.id = sp.Id;
      String numberOfDays = String.valueOf(sp.Number_of_Days__c);
      this.numDays = numberOfDays != null ? numberOfDays : 'X';
      this.name = sp.Name;
      this.full_name = sp.Judge_Name__c;
      this.type = sp.Type__c;
      this.notes = sp.Special_Notes__c;
      this.status = sp.Status__c;
      this.contract_signed = sp.Contract_Signed_Date__c;
      this.event_name = sp.Show__r?.Event__r?.Name;
      this.event_date = sp.Show__r?.Event__r?.Start_Date__c != null 
        ? String.valueOf(sp.Show__r?.Event__r?.Start_Date__c)
        : 'TBD';
      this.is_active = sp.Status__c == 'Active';
    }
  }

  public class Requirement {
    @AuraEnabled
    public Id related_to_id;
    @AuraEnabled
    public String related_to_name;
    @AuraEnabled
    public String object_api_name;
    @AuraEnabled
    public Id requirement_id;
    @AuraEnabled
    public Id content_document_id;
    @AuraEnabled
    public String unique_id;
    @AuraEnabled
    public String status;
    @AuraEnabled
    public Date submitted_date;
    @AuraEnabled
    public String submitted_date_formatted;
    @AuraEnabled
    public String submitted_by;
    @AuraEnabled
    public String reason_returned;
    @AuraEnabled
    public String name;
    @AuraEnabled
    public String description;
    @AuraEnabled
    public String action;
    @AuraEnabled
    public String docusign_url;
    @AuraEnabled
    public String flow_api_name;
    @AuraEnabled
    public Boolean is_required;
    @AuraEnabled
    public Boolean allow_multiple_submissions;

    public Requirement(Judge_Requirement__c req) {
      this.related_to_id = req.Judge__c;
      this.related_to_name = req.Judge__r.Name;
      this.object_api_name = 'Contact';
      this.requirement_id = req.Id;
      this.content_document_id = req.Content_Document_Id__c;
      this.unique_id = req.Unique_Id__c;
      this.status = req.Status__c;
      this.submitted_date = req.Submitted_Date__c;
      if (req.Submitted_Date__c != null) {
        this.submitted_date_formatted = Datetime.newInstance(
          req.Submitted_Date__c, 
          Datetime.now().time()).format('MMM-d-yyyy');
      }
      this.submitted_by = req.DocuSign_Recipient__c;
      this.reason_returned = req.Reason_Returned__c;
      this.name = req.Requirement_Source__r.Name;
      this.description = req.Requirement_Source__r.Description__c;
      this.action = req.Requirement_Source__r.Action__c;
      this.docusign_url = req.Requirement_Source__r.DocuSign_Powerform_URL__c;
      this.flow_api_name = req.Requirement_Source__r.Flow_API_Name__c;
      this.is_required = req.Requirement_Source__r.Required__c;
      this.allow_multiple_submissions = req.Requirement_Source__r.Allow_Multiple_Submissions__c;
    }
  }
}