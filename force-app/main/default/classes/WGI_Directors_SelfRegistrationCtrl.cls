public without sharing class WGI_Directors_SelfRegistrationCtrl {

  public class ValueSet {
    @AuraEnabled
    public String label;
    @AuraEnabled
    public String value;

    public ValueSet() {}
    public ValueSet(Account acct){
      this.label = acct.Short_Name__c;
      this.value = String.valueOf(acct.Id);

      // Add Billing City and State to Picklist
      if (acct.BillingCity != null && acct.BillingState != null) {
        this.label += ' (' + acct.BillingCity + ', ' + acct.BillingState + ')';
      } else if (acct.BillingCity != null || acct.BillingState != null) {
        this.label += acct.BillingCity != null 
          ? ' (' + acct.BillingCity + ')'
          : ' (' + acct.BillingState + ')';
      } 
    }
  }
  
  @AuraEnabled
  public static List<ValueSet> loadGroups(String division_type, String division_class){
    List<ValueSet> groups = new List<ValueSet>();
    
    ValueSet vs = new ValueSet();
    vs.label = 'Create New Group';
    vs.value = 'new_group';
    groups.add(vs);

    for (Account acct : [
      SELECT Id, Short_Name__c, BillingCity, BillingState
      FROM Account 
      WHERE Division_Type__c = :division_type 
        AND Division_Class__C = :division_class
        AND RecordType.DeveloperName = 'Group'
      ORDER BY Name ASC
    ]) {
      groups.add(new ValueSet(acct));
    }

    return groups;
  }

  public class RegistrationForm {
    @AuraEnabled 
    public Id contact_id;
    @AuraEnabled 
    public String first_name;
    @AuraEnabled 
    public String last_name;
    @AuraEnabled 
    public String email;
    @AuraEnabled 
    public String phone;
    @AuraEnabled 
    public String con_street1;
    @AuraEnabled 
    public String con_street2;
    @AuraEnabled 
    public String con_city;
    @AuraEnabled 
    public String con_state_province;
    @AuraEnabled 
    public String con_postal_code;
    @AuraEnabled 
    public String con_country;
    @AuraEnabled 
    public String contact_type;
    @AuraEnabled 
    public String division_type;
    @AuraEnabled 
    public String division_class;
    @AuraEnabled 
    public String grp_id;
    @AuraEnabled 
    public String grp_name;
    @AuraEnabled 
    public String grp_city;
    @AuraEnabled 
    public String grp_country;
    @AuraEnabled 
    public String grp_state_province;
    @AuraEnabled 
    public String school_name;
    @AuraEnabled 
    public String school_district;
    @AuraEnabled 
    public String school_street;
    @AuraEnabled 
    public String school_phone;
    @AuraEnabled 
    public String banddirector;
    @AuraEnabled 
    public String banddirector_email;
    @AuraEnabled 
    public String imc1;
    @AuraEnabled 
    public String imc1_email;
    @AuraEnabled 
    public String imc2;
    @AuraEnabled 
    public String imc2_email;
    @AuraEnabled 
    public String imc3;
    @AuraEnabled 
    public String imc3_email;
    @AuraEnabled
    public String affiliatedWithSchool;
    @AuraEnabled
    public String grpphone;
  }

  @AuraEnabled
  public static void createAccessRequestRecord(String regFormJSON, String origin) {
    RegistrationForm regForm = (RegistrationForm) JSON.deserialize(regFormJSON, RegistrationForm.class);

    Id contactId;
    if (String.isNotBlank(regForm.contact_id)) {
      contactId = regForm.contact_id;
    } else {
      Contact con = new Contact();
      con.FirstName = regForm.first_name;
      con.LastName = regForm.last_name;
      con.Email = regForm.email;
      con.Phone = regForm.phone;
      con.MailingStreet = regForm.con_street1;
      con.MailingStreet += String.isNotBlank(regForm.con_street2) ? regForm.con_street2 : '';
      con.MailingCity = regForm.con_city;
      con.MailingState = regForm.con_state_province;
      con.MailingPostalCode = regForm.con_postal_code;
      con.MailingCountry = regForm.con_country;
      contactId = WGI_Portal_Utils.findExistingContact(con);
    }
    
    Account grp = new Account();
    grp.Name = regForm.grp_name;
    grp.Short_Name__c = regForm.grp_name;
    grp.Division_Type__c = regForm.division_type;
    grp.Division_Class__c = regForm.division_class != null ? regForm.division_class : 'Exhibition';
    grp.BillingCity = regForm.grp_city;
    grp.BillingState = regForm.grp_state_province;
    grp.BillingCountry = regForm.grp_country;
    if (regForm.school_name != null) {
      grp.School_Name__c = regForm.school_name;
      grp.School_District_Name__c = regForm.school_district;
      grp.School_Phone__c = regForm.school_phone;
      grp.School_Street__c = regForm.school_street;
      grp.School_City__c = regForm.grp_city;
      grp.School_State__c = regForm.grp_state_province;

    }
    Id groupId = WGI_Portal_Utils.findExistingAccount(grp);

    Director_Request__c dr = new Director_Request__c();
    dr.Status__c = 'Requested';
    dr.Request_Origin__c = origin;
    dr.Contact__c = contactId;
    dr.First_Name__c = regForm.first_name;
    dr.Last_Name__c = regForm.last_name;
    dr.Email__c = regForm.email;
    if (regForm.email != null) {
      dr.Username__c = regForm.email.substringBefore('@') + '@wgiportal.com';
    }
    dr.Phone__c = regForm.phone;
    dr.grpphone__c = regForm.grpphone;
    dr.Mailing_Street__c = regForm.con_street1;
    dr.Mailing_Street_2__c = regForm.con_street2;
    dr.City__c = regForm.con_city;
    dr.State__c = regForm.con_state_province;
    dr.Postal_Code__c = regForm.con_postal_code;
    dr.Country__c = regForm.con_country;
    dr.Contact_Type__c = regForm.contact_type;
    dr.Division__c = regForm.division_type;
    dr.Class__c = regForm.division_type != 'Exhibition' ? regForm.division_class : 'Exhibition';
    dr.Group__c = regForm.grp_id != 'new_group' ? regForm.grp_id : groupId;
    dr.School_Name__c = String.isNotBlank(regForm.school_name) ? regForm.school_name : null;
    dr.School_District__c = String.isNotBlank(regForm.school_district) ? regForm.school_district : null;
    dr.School_Phone__c = String.isNotBlank(regForm.school_phone) ? regForm.school_phone : null;
    dr.School_Street__c = String.isNotBlank(regForm.school_street) ? regForm.school_street : null;
    dr.Group_Name__c = String.isNotBlank(regForm.grp_name) ? regForm.grp_name : null;
    dr.Group_City__c = String.isNotBlank(regForm.grp_city) ? regForm.grp_city : null;
    dr.Group_State__c = String.isNotBlank(regForm.grp_state_province) ? regForm.grp_state_province : null;
    dr.Group_Country__c = String.isNotBlank(regForm.grp_country) ? regForm.grp_country : null;

    dr.Band_Director_Name__c = String.isNotBlank(regForm.banddirector) ? regForm.banddirector : null;
    dr.Band_Director_Email__c = regForm.banddirector_email;
    dr.imc1__c = String.isNotBlank(regForm.imc1) ? regForm.imc1 : null;
    dr.imc1_email__c = String.isNotBlank(regForm.imc1_email) ? regForm.imc1_email : null;
    dr.imc2__c = String.isNotBlank(regForm.imc2) ? regForm.imc2 : null;
    dr.imc2_email__c = String.isNotBlank(regForm.imc2_email) ? regForm.imc2_email : null;
    dr.imc3__c = String.isNotBlank(regForm.imc3) ? regForm.imc3 : null;
    dr.imc3_email__c = String.isNotBlank(regForm.imc3_email) ? regForm.imc3_email : null;
    dr.UniversityInput__c = String.isNotBlank(regForm.affiliatedWithSchool) ? regForm.affiliatedWithSchool : null;

    insert dr;
  }
}