public class WordpressAcctRelationshipImportBuilder extends WordpressImportBuilder {
  public WordpressAcctRelationshipImportBuilder(
    Map<Id, sObject> recordMap,
    Map<Id, sObject> oldRecordMap
  ) {
    super(recordMap, oldRecordMap, 'group-to-organization');
  }

  public override String getExternalIdFieldName() {
    return Account_Relationship__c.Wordpress_Id__c.getDescribe().getName();
  }

  public override String buildImportData() {
    Map<Id, Account_Relationship__c> acctRelMap = (Map<Id, Account_Relationship__c>) this.getRecordMap();
    Map<Id, Account_Relationship__c> oldAcctRelMap = (Map<Id, Account_Relationship__c>) this.getOldRecordMap();
    List<WordpressAccountRelationship> acctRelList = new List<WordpressAccountRelationship>();
    List<Account_Relationship__c> existingAccountRels = new List<Account_Relationship__c>();

    // Query all Accounts with Group Record Type and get their Circuit Account
    // Relationships from the current season, if they exist.
    List<Account> allGroupAccts = [
      SELECT
        Id,
        (
          SELECT Id, Account__c, Related_Account__c, Circuit_WP_Org_Id__c, Season__c
          FROM Account_Relationships__r
          WHERE
            Type__c = 'Circuit'
            AND Season__r.Start_Date__c <= TODAY
            AND Season__r.End_Date__c >= TODAY
            AND System_Created__c = false
            AND Status__c = 'Current'
        )
      FROM Account
      WHERE RecordType.Name = 'Group'
    ];
    // Populate a list of all existing Account Relationships
    for (Account groupAcct : allGroupAccts) {
      if (
        groupAcct.Account_Relationships__r != null && !groupAcct.Account_Relationships__r.isEmpty()
      ) {
        existingAccountRels.addAll(groupAcct.Account_Relationships__r);
      }
    }

    for (Account_Relationship__c acctRel : acctRelMap.values()) {
      Account_Relationship__c oldAcctRel = oldAcctRelMap != null
        ? oldAcctRelMap.get(acctRel.Id)
        : null;

      // Only run for non-system/integration created, circuit, Account Relationships
      if (
        (oldAcctRel == null &&
        acctRel.Status__c == 'Current' &&
        acctRel.Type__c == 'Circuit' &&
        acctRel.System_Created__c == false &&
        acctRel.Integration_Created__c == false) ||
        (oldAcctRel != null &&
        oldAcctRel.Related_Account__c != acctRel.Related_Account__c &&
        acctRel.System_Created__c == false)
      ) {
        String circuitAffiliations = '';
        WordpressAccountRelationship war = new WordpressAccountRelationship();
        war.sf_id = acctRel.Id;
        war.unitid = acctRel.Group_WP_Unit_Id__c;

        for (Account_Relationship__c existingAcctRel : existingAccountRels) {
          if (existingAcctRel.Account__c == acctRel.Account__c) {
            // The existing Account Relationship matched the current Account
            // Relationship. Get the Organization Id from the existing
            // relationship.
            circuitAffiliations = addToCircuitAffiliation(
              circuitAffiliations,
              existingAcctRel.Circuit_WP_Org_Id__c
            );
          }
        }

        war.circuit_affiliation = String.isNotBlank(circuitAffiliations) ? circuitAffiliations : '';

        if (String.isBlank(war.circuit_affiliation)) {
          war.circuit_affiliation = ',,';
        }

        acctRelList.add(war);
      }
    }

    if (!acctRelList.isEmpty()) {
      return JSON.serialize(acctRelList);
    } else {
      return null;
    }
  }

  // Build the circuit affiliation string to send back to Wordpress.
  private static String addToCircuitAffiliation(String currentString, String orgIdToAdd) {
    if (String.isNotBlank(orgIdToAdd)) {
      List<String> orgIds = new List<String>();
      // If the string is blank, do not split on it because this will add a
      // blank string to the array which we do not want!
      if (String.isNotBlank(currentString)) {
        orgIds = currentString.split(',');
      }

      // Set currentString equal to the org id to add along with trailing commas
      if (orgIds.isEmpty()) {
        currentString += orgIdToAdd + ',,';
      } else if (!orgIds.isEmpty() && orgIds.size() == 1) {
        orgIds.add(orgIdToAdd);
        // Add the organization id to the list, prepended and appended with a
        // comma.
        currentString = String.join(orgIds, ',') + ',';
      } else if (!orgIds.isEmpty() && orgIds.size() == 2) {
        orgIds.add(orgIdToAdd);
        // Add the organization id to the list, prepended with a comma.
        currentString = String.join(orgIds, ',');
      } else if (!orgIds.isEmpty() && orgIds.size() == 3) {
        // There are already three circuit affiliations, do not add another.
        return currentString;
      }
      return currentString;
    }
    return currentString;
  }
}