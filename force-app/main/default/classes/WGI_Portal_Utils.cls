public without sharing class WGI_Portal_Utils {

  @AuraEnabled(cacheable=true)
  public static Id getContactId() {
    Id userId = UserInfo.getUserId();
    User u = [SELECT Id, ContactId FROM User WHERE Id = :userId];
    return u.ContactId != null ? u.ContactId : null;
  } 

  @AuraEnabled
  public static void findUsername(String email) {
    if (email != null) {
      List<String> usernames = new List<String>();
      for (User u : [SELECT Username FROM User WHERE Email = :email]) {
        usernames.add(u.username);
      }

      if (!usernames.isEmpty()) {
        Forgot_Username_Email__e forgotUserEmailEvent = new Forgot_Username_Email__e();
        forgotUserEmailEvent.Email_Address__c = email;
        forgotUserEmailEvent.Usernames__c = String.join(usernames, '; ');

        if (!Test.isRunningTest()) {
          EventBus.publish(forgotUserEmailEvent);
        }
      }
    }
  }

  public static Id findExistingContact(Contact con) {
    Id existingContactId = null;
    List<Datacloud.FindDuplicatesResult> results = Datacloud.FindDuplicates.findDuplicates(
      new List<Contact>{ con }
    );
    for (Datacloud.FindDuplicatesResult findDupeResult : results) {
      for (Datacloud.DuplicateResult dupeResult : findDupeResult.getDuplicateResults()) {
        for (Datacloud.MatchResult matchResult : dupeResult.getMatchResults()) {
          for (Datacloud.MatchRecord matchRecord : matchResult.getMatchRecords()) {
            System.debug(matchRecord);
            System.debug(matchRecord.getRecord());
            existingContactId = matchRecord.getRecord().Id;
          }
        }
      }
    }
    return existingContactId;
  }

  public static Id findExistingAccount(Account acc) {
    Id existingAccountId = null;
    List<Datacloud.FindDuplicatesResult> results = Datacloud.FindDuplicates.findDuplicates(
      new List<Account>{ acc }
    );
    for (Datacloud.FindDuplicatesResult findDupeResult : results) {
      for (Datacloud.DuplicateResult dupeResult : findDupeResult.getDuplicateResults()) {
        for (Datacloud.MatchResult matchResult : dupeResult.getMatchResults()) {
          for (Datacloud.MatchRecord matchRecord : matchResult.getMatchRecords()) {
            System.debug(matchRecord);
            System.debug(matchRecord.getRecord());
            existingAccountId = matchRecord.getRecord().Id;
          }
        }
      }
    }
    return existingAccountId;
  }
}