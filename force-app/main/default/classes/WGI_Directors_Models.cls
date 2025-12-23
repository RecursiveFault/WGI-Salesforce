public inherited sharing class WGI_Directors_Models {

  public class WGIGroup {
    @AuraEnabled
    public Id group_id;
    @AuraEnabled
    public Id group_season_id;
    @AuraEnabled
    public Id season_id;
    @AuraEnabled
    public String group_name;
    @AuraEnabled
    public String group_division;
    @AuraEnabled
    public String group_class;
    @AuraEnabled
    public String school_name;
    @AuraEnabled
    public String group_tier;
    @AuraEnabled
    public String css_class;
    @AuraEnabled
    public Boolean isPending;

    public WGIGroup(Group_Season__c gs) {
      this.group_id = gs.Group__c;
      this.season_id = gs.Season__c;
      this.group_season_id = gs.Id;
      this.group_name = gs.Group__r.Short_Name__c;
      this.group_division = gs.Division_Type__c;
      this.group_class = gs.Division_Class__c;
      this.group_tier = gs.Division_Class__c.contains('Junior') || gs.Division_Class__c.contains('Regional A') ? 'Tier 3' : 'Tier 1';
      this.css_class = gs.Division_Type__c.toLowerCase().replaceAll(' ', '-');
    }
    public WGIGroup(Director_Request__c dr) {
      this.isPending = true;
      this.group_season_id = dr.Id;
      this.group_id = dr.Group__c;
      this.group_name = dr.Group_Name__c;
      this.group_division = dr.Division__c;
      this.group_class = dr.Class__c;
      this.school_name = dr.School_Name__c;
      this.css_class = dr.Division__c.toLowerCase().replaceAll(' ', '-');
    }
  }
  
  public class EventRegistration {
    // Important Registration Dates
    @AuraEnabled
    public Datetime tier_one_opens;
    @AuraEnabled
    public Datetime tier_two_opens;
    @AuraEnabled
    public Datetime tier_three_opens;
    @AuraEnabled
    public Datetime registration_closes;
    @AuraEnabled
    public Date rate_change_date;
    @AuraEnabled
    public String current_tier;
    
    // Group Information
    @AuraEnabled
    public WGIGroup grp;
    
    // Form Details
    @AuraEnabled
    public Boolean registration_open;
    @AuraEnabled
    public Boolean include_one_time_fee;
    @AuraEnabled
    public Decimal one_time_fee;
    
    // Group Events by Week
    @AuraEnabled
    public List<EventGroup> all_events;

    @AuraEnabled
    public List<EventTerms> terms_and_conditions;
  }

  public class EventGroup {
    @AuraEnabled
    public String weekend;
    @AuraEnabled
    public List<EventInfo> weekend_events;
  }

  // Information About the Event
  public class EventInfo {
    @AuraEnabled
    public Id event_id;
    @AuraEnabled
    public String event_name;
    @AuraEnabled
    public String division_type; 
    @AuraEnabled
    public String event_location;
    @AuraEnabled
    public String event_date_formatted;
    @AuraEnabled
    public Date event_date;
    @AuraEnabled
    public Decimal event_price; // Registration Fee | Check Date for Event Price
    @AuraEnabled
    public Decimal event_pluspass; // Plus Pass Price
    @AuraEnabled
    public Boolean event_required; // Used for championships in tier 1
    @AuraEnabled
    public Boolean event_disabled; // Used if event has already been purchased
    @AuraEnabled
    public Boolean event_capacity; // Used if capacity for show is full
    @AuraEnabled
    public Long event_late_registration; // Used if registration cutoff is in the next 14 days
    @AuraEnabled
    public Long datetime_of_registration; // Used to note day and time of reg
    @AuraEnabled
    public String event_css; // Default CSS for the event
    @AuraEnabled
    public Boolean include_pluspass; // Passed back as a parameter on event for form submission

    public EventInfo (Event__c evt) {
      this.event_id = evt.Id;
      this.event_name = evt.Name;
      this.division_type = evt.Division_Type__c;
      this.event_location = evt.Location__c;
      this.event_date_formatted = Datetime.newInstance(evt.Start_Date__c, Datetime.now().time()).format('MMM d');
      this.event_date = evt.Start_Date__c;
      this.event_price = evt.Registration_Fee__c;
      this.event_pluspass = evt.Plus_Pass_Price__c;
      this.event_required = false;
      this.event_disabled = false;
      this.event_capacity = false;
      this.event_late_registration = Datetime.newInstanceGmt(evt.e_Actual_Registration_Cutoff_Datetime__c.date().addDays(-14), Time.newInstance(8, 0, 0, 0)).getTime();
            //Datetime now = Datetime.now();
      this.datetime_of_registration = Datetime.now().getTime();
      this.event_css = 'event-card ';
    }
  }

  public class EventTerms {
    @AuraEnabled
    public String statement;
    @AuraEnabled
    public String link_url;
    @AuraEnabled
    public String link_label;

    public EventTerms (Event_Registration_Terms_Conditions__mdt tc) {
      this.statement = tc.Terms_Conditions__c;
      this.link_url = tc.Link_URL__c;
      this.link_label = tc.Link_Label__c;
    }
  }

  public class FormSubmission {
    @AuraEnabled
    public Id contact_id;
    @AuraEnabled
    public Id group_season_id;
    @AuraEnabled
    public Id group_id;
    @AuraEnabled
    public Id season_id;
    @AuraEnabled
    public Boolean test_mode;
    @AuraEnabled
    public String first_name;
    @AuraEnabled
    public String last_name;
    @AuraEnabled
    public String email;
    @AuraEnabled
    public String phone_number;
    @AuraEnabled
    public String address;
    @AuraEnabled
    public String city;
    @AuraEnabled
    public String zip_postal_code;
    @AuraEnabled
    public String country;
    @AuraEnabled
    public String state_province;
    @AuraEnabled
    public String payment_method;
    @AuraEnabled
    public Double one_time_fee;
    @AuraEnabled
    public Double event_price;
    @AuraEnabled
    public Double plus_pass_price;
    @AuraEnabled
    public Double donation_amount;
    @AuraEnabled
    public Double total_price;
    @AuraEnabled
    public List<EventInfo> events;
  }

  public class FormData {
    public Id campaignId { get; set; }
    public String stripePublicKey { get; set; }
    public Campaign campaign { get; set; }
    public Map<String, List<Schema.PicklistEntry>> selectOptions { get; set; }
  }

  public class EventRegistrationSubmission {
    public Id campaignId { get; set; }
    public Form_Submission__c fs { get; set; }
    public String stripeToken { get; set; }
    public String stripeAccountNumber { get; set; }
    public String stripeRoutingNumber { get; set; }
    public String accountType { get; set; }
    public String nameOnAccount { get; set; }
    public String stripeSourceId { get; set; }
    public Long submissionTimestamp { get; set; }
    public String internal { get; set; }
    public Boolean capture { get; set; }
  }

  public class FormResponse {
    public Boolean success { get; set; }
    public String error { get; set; }
    public Id formSubmissionId { get; set; }
    public String paypalPlanId { get; set; }
  }

  public class PaymentResponse {
    public Boolean success { get; set; }
    public String error { get; set; }
    public String type { get; set; }
    public String transactionId { get; set; }
    public String subscriptionId { get; set; }
    public String subscriptionScheduleId { get; set; }
    public String customerId { get; set; }
    public String paymentMethodId { get; set; }
    public String paymentMethodType { get; set; }
    public String last4 { get; set; }
    public String brand { get; set; }
    public String routingNumber { get; set; }
    public String status { get; set; }
    public Datetime createTime { get; set; }
    public Decimal convertedAmount { get; set; }
  }

  public class GroupSeasonDetails {
    @AuraEnabled
    public Id group_season_id;
    @AuraEnabled
    public Id group_id;
    @AuraEnabled
    public Id season_id;
    @AuraEnabled
    public String group_name;
    @AuraEnabled
    public String group_division;
    @AuraEnabled
    public String group_class;
    @AuraEnabled
    public String group_facebook_url;
    @AuraEnabled
    public String group_instagram_url;
    @AuraEnabled
    public String group_twitter_url;
    @AuraEnabled
    public String group_tiktok_profile;
    @AuraEnabled
    public String group_website;
    @AuraEnabled
    public String group_snapchat;
    @AuraEnabled
    public String group_band_director_name;
    @AuraEnabled
    public String group_band_director_email;
    @AuraEnabled
    public ContactDetails primary_contact;
    @AuraEnabled
    public ContactDetails secondary_contact;
    @AuraEnabled
    public ContactDetails financial_contact;
    @AuraEnabled
    public String audition_info;
    @AuraEnabled
    public String audition_contact;
    @AuraEnabled
    public Double audition_cost;
    @AuraEnabled
    public Date audition_date;
    @AuraEnabled
    public String audition_date_formatted;
    @AuraEnabled
    public String audition_location;
    @AuraEnabled
    public String event_cell_1;
    @AuraEnabled
    public String event_cell_2;
    @AuraEnabled
    public String sponsors;
    @AuraEnabled
    public String independent_contact_1_name;
    @AuraEnabled
    public String independent_contact_1_email;
    @AuraEnabled
    public String independent_contact_2_name;
    @AuraEnabled
    public String independent_contact_2_email;
    @AuraEnabled
    public String independent_contact_3_name;
    @AuraEnabled
    public String independent_contact_3_email;
    @AuraEnabled
    public Circuit circuit_1;
    @AuraEnabled
    public Circuit circuit_2;
    @AuraEnabled
    public Circuit circuit_3;
    @AuraEnabled
    public List<Circuit> circuits;
    @AuraEnabled
    public String show_release_desc;

    public GroupSeasonDetails(Group_Season__c gs, List<Account> circuits, List<Account_Relationship__c> my_circuits) {
      this.group_season_id = gs.Id;
      this.group_id = gs.Group__c;
      this.season_id = gs.Season__c;
      this.group_name = gs.Group__r.Short_Name__c;
      this.group_division = gs.Division_Type__c;
      this.group_class = gs.Division_Class__c;
      this.group_facebook_url = gs.Group__r.Facebook_URL__c;
      this.group_instagram_url = gs.Group__r.Instagram_URL__c;
      this.group_twitter_url = gs.Group__r.Twitter_URL__c;
      this.group_tiktok_profile = gs.Group__r.Tiktok_Profile__c;
      this.group_website = gs.Group__r.Website;
      this.group_snapchat = gs.Group__r.Snapchat_Username__c;
      this.group_band_director_name = gs.Group__r.Band_Director_Name__c;
      this.group_band_director_email = gs.Group__r.Band_Director_Email__c;
      this.audition_info = gs.Additional_Audition_Information__c;
      this.audition_contact = gs.Audition_Contact__c;
      this.audition_cost = gs.Audition_Cost__c;
      this.audition_date = gs.Audition_Date__c;
      this.audition_date_formatted = gs.Audition_Date__c != null
        ? Datetime.newInstance(gs.Audition_Date__c, Datetime.now().time()).format('MMMM d, yyyy')
        : null;
      this.audition_location = gs.Audition_Location__c;
      this.event_cell_1 = gs.Event_Cell_Phone_1__c;
      this.event_cell_2 = gs.Event_Cell_Phone_2__c;
      this.sponsors = gs.Sponsors__c;
      this.primary_contact = gs.Primary_Contact__c != null
        ? new ContactDetails(gs.Primary_Contact__r)
        : new ContactDetails();
      this.secondary_contact = gs.Secondary_Contact__c != null
        ? new ContactDetails(gs.Secondary_Contact__r)
        : new ContactDetails();
      this.financial_contact = gs.Financial_Contact__c != null
        ? new ContactDetails(gs.Financial_Contact__r)
        : new ContactDetails();
      this.independent_contact_1_name = gs.Independent_Management_Contact_1_Name__c;
      this.independent_contact_1_email = gs.Independent_Management_Contact_1_Email__c;
      this.independent_contact_2_name = gs.Independent_Management_Contact_2_Name__c;
      this.independent_contact_2_email = gs.Independent_Management_Contact_2_Email__c;
      this.independent_contact_3_name = gs.Independent_Management_Contact_3_Name__c;
      this.independent_contact_3_email = gs.Independent_Management_Contact_3_Email__c;
      this.show_release_desc = gs.gs_show_release_desc__c;
      this.circuits = new List<Circuit>();
      this.circuit_1 = new Circuit();
      this.circuit_2 = new Circuit();
      this.circuit_3 = new Circuit();

      for (Account circuit : circuits) {
        this.circuits.add(new Circuit(circuit));
      }

      for (Account_Relationship__c circuit : my_circuits) {
        Circuit circ = new Circuit(circuit);
        if (circ.circuit_number == '1') {
          this.circuit_1 = circ;
        }
        if (circ.circuit_number == '2') {
          this.circuit_2 = circ;
        }
        if (circ.circuit_number == '3') {
          this.circuit_3 = circ;
        }
      }
    }
  }
  
  public class ContactDetails {
    @AuraEnabled
    public Id contact_id;
    @AuraEnabled
    public String first_name;
    @AuraEnabled
    public String last_name;
    @AuraEnabled
    public String name;
    @AuraEnabled
    public String email;
    @AuraEnabled
    public Boolean different_person;
      
    public ContactDetails() {}
    public ContactDetails(Contact con) {
      this.contact_id = con.Id;
      this.first_name = con.FirstName;
      this.last_name = con.LastName;
      this.name = con.FirstName + ' ' + con.LastName;
      this.email = con.Email;
      this.different_person = false;
    }
  }

  public class Circuit {
    @AuraEnabled
    public Id circuit_id;
    @AuraEnabled
    public String circuit_name;
    @AuraEnabled
    public String circuit_type;
    @AuraEnabled
    public String circuit_number;
    @AuraEnabled
    public Id group_id;
    @AuraEnabled
    public Id acct_relationship_id;
    @AuraEnabled
    public String label;
    @AuraEnabled
    public String value;

    public Circuit() {}
    public Circuit(Account_Relationship__c ar) {
      this.circuit_id = ar.Related_Account__c;
      this.circuit_name = ar.Related_Account__r.Name;
      this.circuit_type = ar.Related_Account__r.Circuit_Type__c;
      this.circuit_number = ar.Circuit_Number__c;
      this.group_id = ar.Account__c;
      this.acct_relationship_id = ar.Id;
    }
    public Circuit(Account acct) {
      this.circuit_id = acct.Id;
      this.circuit_name = acct.Name;
      this.circuit_type = acct.Circuit_Type__c;
      this.circuit_number = null;
      this.group_id = null;
      this.acct_relationship_id = null;
      this.label = acct.Name;
      this.value = acct.Id;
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
    @AuraEnabled
    public Boolean performer_release;
    @AuraEnabled
    public String performer_release_18_en;
    @AuraEnabled
    public String performer_release_18_es;
    @AuraEnabled
    public String performer_release_minor_en;
    @AuraEnabled
    public String performer_release_minor_es;

    public Requirement(Requirement__c req) {
      this.related_to_id = req.Group_Season__c;
      this.related_to_name = req.Group_Season__r.Group__r.Short_Name__c + ' | ' + req.Group_Season__r.Division_Type__c + ' - ' + req.Group_Season__r.Division_Class__c;
      this.object_api_name = 'Group_Season__c';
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
      this.submitted_by = req.Form_Completed_By__c;
      this.reason_returned = req.Reason_Returned__c;
      this.name = req.Requirement_Source__r.Name;
      this.description = req.Requirement_Source__r.Description__c;
      this.action = req.Requirement_Source__r.Action__c;
      this.docusign_url = req.Requirement_Source__r.DocuSign_Powerform_URL__c;
      this.flow_api_name = req.Requirement_Source__r.Flow_API_Name__c;
      this.is_required = req.Requirement_Source__r.Required__c;
      this.allow_multiple_submissions = req.Requirement_Source__r.Allow_Multiple_Submissions__c;
      this.performer_release_minor_es = req.Requirement_Source__r.Performer_Release_Minor_ES__c;
      this.performer_release_minor_en = req.Requirement_Source__r.Performer_Release_Minor_EN__c;
      this.performer_release_18_es = req.Requirement_Source__r.Performer_Release_18_ES__c;
      this.performer_release_18_en = req.Requirement_Source__r.Performer_Release_18_EN__c;
    }
  }

  public class Staff {
    @AuraEnabled
    public String name;
    @AuraEnabled
    public String email;
  }
}