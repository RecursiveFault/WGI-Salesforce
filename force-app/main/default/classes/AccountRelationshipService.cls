public class AccountRelationshipService {
  public static void validateCircuitListOnInsert(
    List<Account_Relationship__c> acctRels,
    Map<Id, Account_Relationship__c> oldMap
  ) {
    Set<Id> acctIds = new Set<Id>();
    Set<Id> seasonIds = new Set<Id>();

    List<Account_Relationship__c> acctRlspToCheck = new List<Account_Relationship__c>();

    if (oldMap == null) {
      for (Account_Relationship__c ar : acctRels) {
        if (ar.Type__c == 'Circuit' && ar.Account_Record_Type__c == 'Group') {
          acctIds.add(ar.Account__c);
          seasonIds.add(ar.Season__c);
          acctRlspToCheck.add(ar);
        }
      }
    }

    if (!acctRlspToCheck.isEmpty()) {
      Map<Id, Account> acctMap = new Map<Id, Account>(
        [
          SELECT
            Id,
            (
              SELECT Id, Related_Account__c, Season__c, Circuit_Number__c
              FROM Account_Relationships__r
              WHERE
                Type__c = 'Circuit'
                AND Status__c = 'Current'
                AND Season__c IN :seasonIds
              ORDER BY Season__c, Circuit_Number__c
            )
          FROM Account
          WHERE Id IN :acctIds AND RecordType.Name = 'Group'
        ]
      );

      for (Account_Relationship__c ar : acctRlspToCheck) {
        Account acct = acctMap.get(ar.Account__c);
        if (acct.Account_Relationships__r.isEmpty()) {
          ar.Circuit_Number__c = '1';
        } else {
          Integer ct = 1;
          for (Account_Relationship__c temp : acct.Account_Relationships__r) {
            if (temp.Season__c == ar.Season__c) {
              ct++;
              if (temp.Related_Account__c == ar.Related_Account__c) {
                ar.Related_Account__c.addError(
                  'This group already is competing within this circuit.'
                );
              }
            }
          }
          if (ct <= 3) {
            ar.Circuit_Number__c = ct.format();
          } else {
            ar.Account__c.addError(
              'This group already has three circuits this season.'
            );
          }
        }
      }
    }
  }

  public static void validateCircuitListOnUpdate(
    List<Account_Relationship__c> acctRels,
    Map<Id, Account_Relationship__c> oldMap
  ) {
    Map<Id, Account_Relationship__c> acctIdsMap = new Map<Id, Account_Relationship__c>();
    Set<Id> seasonIds = new Set<Id>();

    for (Account_Relationship__c ar : acctRels) {
      Account_Relationship__c arOld = oldMap.get(ar.Id);
      if (
        ar.Account_Record_Type__c == 'Group' &&
        (((ar.Type__c == 'Circuit' || arOld.Type__c == 'Circuit') &&
        (ar.Type__c != arOld.Type__c)) ||
        (ar.Related_Account__c != arOld.Related_Account__c) ||
        (ar.Status__c != arOld.Status__c) ||
        (ar.Season__c != arOld.Season__c))
      ) {
        acctIdsMap.put(ar.Account__c, ar);
        seasonIds.add(ar.Season__c);
        if (ar.Season__c != arOld.Season__c) {
          seasonIds.add(arOld.Season__c);
        }
      }
    }

    if (!acctIdsMap.isEmpty() && !seasonIds.isEmpty()) {
      List<Account_Relationship__c> acctRlspToUpdate = new List<Account_Relationship__c>();
      Map<Id, Account> acctMap = new Map<Id, Account>(
        [
          SELECT
            Id,
            (
              SELECT
                Id,
                Related_Account__c,
                Season__c,
                Circuit_Number__c,
                Related_Account__r.Name
              FROM Account_Relationships__r
              WHERE
                Type__c = 'Circuit'
                AND Status__c = 'Current'
                AND Season__c IN :seasonIds
              ORDER BY Season__c, Circuit_Number__c
            )
          FROM Account
          WHERE Id IN :acctIdsMap.keySet() AND RecordType.Name = 'Group'
        ]
      );

      for (Account a : acctMap.values()) {
        Map<Id, List<Account_Relationship__c>> seasonMap = new Map<Id, List<Account_Relationship__c>>();
        Account_Relationship__c ar = acctIdsMap.get(a.Id);
        if (!a.Account_Relationships__r.isEmpty()) {
          for (Account_Relationship__c temp : a.Account_Relationships__r) {
            List<Account_Relationship__c> tempList = seasonMap.get(
                temp.Season__c
              ) != null
              ? seasonMap.get(temp.Season__c)
              : new List<Account_Relationship__c>();
            tempList.add(temp);
            seasonMap.put(temp.Season__c, tempList);
          }

          Map<Id, List<Account_Relationship__c>> relAcctMap = new Map<Id, List<Account_Relationship__c>>();
          for (Id seasonId : seasonMap.keySet()) {
            Set<Id> circuitIds = new Set<Id>();
            List<Account_Relationship__c> tempList = seasonMap.get(seasonId);
            for (Account_Relationship__c temp : tempList) {
              circuitIds.add(temp.Related_Account__c);
            }
            if (circuitIds.size() != tempList.size()) {
              ar.addError(
                'This group is already competing as a member of this circuit.'
              );
            } else {
              if (tempList.size() == 1) {
                tempList[0].Circuit_Number__c = '1';
                acctRlspToUpdate.addAll(tempList);
              } else if (tempList.size() == 2) {
                tempList[0].Circuit_Number__c = '1';
                tempList[1].Circuit_Number__c = '2';
                acctRlspToUpdate.addAll(tempList);
              } else if (tempList.size() == 3) {
                tempList[0].Circuit_Number__c = '1';
                tempList[1].Circuit_Number__c = '2';
                tempList[2].Circuit_Number__c = '3';
                acctRlspToUpdate.addAll(tempList);
              } else {
                ar.addError(
                  'This group cannot compete in more than three circuits per season.'
                );
              }
            }
          }
        }
      }
      if (!acctRlspToUpdate.isEmpty()) {
        update acctRlspToUpdate;
      }
    }
  }

  public static void validateCircuitListOnDelete(
    List<Account_Relationship__c> acctRels
  ) {
    Set<Id> acctIds = new Set<Id>();
    Set<Id> seasonIds = new Set<Id>();

    List<Account_Relationship__c> acctRlspToCheck = new List<Account_Relationship__c>();

    for (Account_Relationship__c ar : acctRels) {
      if (
        ar.Type__c == 'Circuit' &&
        ar.Account_Record_Type__c == 'Group' &&
        ar.Status__c == 'Current' &&
        ar.Circuit_Number__c != '3'
      ) {
        acctIds.add(ar.Account__c);
        seasonIds.add(ar.Season__c);
        acctRlspToCheck.add(ar);
      }
    }

    if (!acctIds.isEmpty() && !seasonIds.isEmpty()) {
      Map<Id, Account> acctMap = new Map<Id, Account>(
        [
          SELECT
            Id,
            (
              SELECT Id, Related_Account__c, Season__c, Circuit_Number__c
              FROM Account_Relationships__r
              WHERE
                Type__c = 'Circuit'
                AND Status__c = 'Current'
                AND Season__c IN :seasonIds
              ORDER BY Season__c, Circuit_Number__c
            )
          FROM Account
          WHERE Id IN :acctIds AND RecordType.Name = 'Group'
        ]
      );

      List<Account_Relationship__c> acctRlspToUpdate = new List<Account_Relationship__c>();
      for (Account_Relationship__c ar : acctRlspToCheck) {
        Account a = acctMap.get(ar.Account__c);
        if (!a.Account_Relationships__r.isEmpty()) {
          List<Account_Relationship__c> tempList = new List<Account_Relationship__c>();
          for (Account_Relationship__c temp : a.Account_Relationships__r) {
            if (temp.Season__c == ar.Season__c) {
              tempList.add(temp);
            }
          }
          if (!tempList.isEmpty()) {
            if (tempList.size() == 1) {
              tempList[0].Circuit_Number__c = '1';
              acctRlspToUpdate.add(tempList[0]);
            } else if (tempList.size() == 2) {
              tempList[0].Circuit_Number__c = '1';
              tempList[1].Circuit_Number__c = '2';
              acctRlspToUpdate.add(tempList[0]);
              acctRlspToUpdate.add(tempList[1]);
            } else {
              ar.addError('This group has too many circuits.');
            }
          }
        }
        if (!acctRlspToUpdate.isEmpty()) {
          update acctRlspToUpdate;
        }
      }
    }
  }

  public static void circuitRollupToGroup(List<Account_Relationship__c> acctRlsps, Map<Id, Account_Relationship__c> oldMap) {
    Map<Id, Account> acctMap = new Map<Id, Account>();

    for (Account_Relationship__c ar : acctRlsps){
      Account_Relationship__c old = oldMap != null 
        ? oldMap.get(ar.Id)
        : null;
      if (
        old == null ||
        (old != null && ar.Account_Record_Type__c == 'Group' &&
        (((ar.Type__c == 'Circuit' || old.Type__c == 'Circuit') &&
        (ar.Type__c != old.Type__c)) ||
        (ar.Related_Account__c != old.Related_Account__c) ||
        (ar.Status__c != old.Status__c) ||
        (ar.Season__c != old.Season__c)))
      ){
        if (ar.Account__c != null){
          Account acct = new Account(
            Id = ar.Account__c,
            Circuits__c = null
          );
          acctMap.put(ar.Account__c, acct);  
        }  
      } 
    }

    if (!acctMap.isEmpty()) {
      for (Account acct : 
        [SELECT Id, Circuits__c,
          (SELECT Id, Related_Account__c, Season__c, Circuit_Number__c, Related_Account__r.Name
           FROM Account_Relationships__r
           WHERE Type__c = 'Circuit' AND Status__c = 'Current' AND Season__r.End_Date__c > :Date.today()
           ORDER BY Related_Account__r.Name ASC)
        FROM Account
        WHERE Id IN :acctMap.keySet() AND RecordType.Name = 'Group']
      ){
        Set<String> tempCircuitSet = new Set<String>();
        if (!acct.Account_Relationships__r.isEmpty()){
          for (Integer i = 0; i < acct.Account_Relationships__r.size(); i++){
            tempCircuitSet.add(acct.Account_Relationships__r[i].Related_Account__r.Name);
          }
        }
        acct.Circuits__c = !tempCircuitSet.isEmpty()
          ? String.join((Iterable<String>)tempCircuitSet, '; ')
          : null;
        acctMap.put(acct.Id, acct);
      }
    }

    if (!acctMap.isEmpty()){
      update acctMap.values();
    }
  }

  //  Description: Handles before inserts and before updates for Account Relationships. Will check
  //    to see if there are already existing primary sponsor relationships associated with the
  //    account and if the new Account Relationship being inserted/updated is going to be primary,
  //    this method will deactivate others as primary and update the one being inserted/updated and
  //    will set the Primary Sponsor lookup on the record.
  //  Assumptions: None.
  public static void setSponsorshipLookup(
    List<Account_Relationship__c> acctRelsToBeInserted,
    Map<Id, Account_Relationship__c> oldAcctRels
  ) {
    Boolean primarySponsorDetected = false;
    Boolean isUpdate = false;

    // Check to see if this is being run from a beforeUpdate
    if (oldAcctRels != null) {
      isUpdate = true;
    }

    for (Account_Relationship__c accountRelationship : acctRelsToBeInserted) {
      if (
        accountRelationship.Primary__c &&
        accountRelationship.Type__c == 'Sponsorship'
      ) {
        primarySponsorDetected = true;
        break;
      }
    }

    // Only execute the code below if a primary sponsor is being inserted/updated
    List<Account_Relationship__c> otherAccountRelationships = new List<Account_Relationship__c>();
    if (isUpdate) {
      // Get all of this accounts' primary relationships
      otherAccountRelationships = [
        SELECT Id, Primary__c, Type__c
        FROM Account_Relationship__c
        WHERE
          Account__c = :acctRelsToBeInserted.get(0).Account__c
          AND Primary__c = true
          AND Id NOT IN :oldAcctRels.keySet()
      ];
    } else {
      otherAccountRelationships = [
        SELECT Id, Primary__c, Type__c
        FROM Account_Relationship__c
        WHERE
          Account__c = :acctRelsToBeInserted.get(0).Account__c
          AND Primary__c = true
      ];
    }

    // Check if there is already a primary account relationship for this account. Deativate them
    // as primary if the new relationship being inserted is marked as a primary sponsor
    if (
      otherAccountRelationships != null && !otherAccountRelationships.isEmpty()
    ) {
      for (
        Account_Relationship__c otherAccountRelationship : otherAccountRelationships
      ) {
        otherAccountRelationship.Primary__c = false;
        otherAccountRelationship.Primary_Sponsor__c = null;
      }

      // UPDATE :: Account_Relationship__c
      update otherAccountRelationships;
    }

    if (isUpdate) {
      for (Account_Relationship__c acctRelToInsert : acctRelsToBeInserted) {
        if (
          oldAcctRels.get(acctRelToInsert.Id).Primary__c &&
          !acctRelToInsert.Primary__c
        ) {
          // The Primary checkbox was changed from checked to unchecked
          acctRelToInsert.Primary_Sponsor__c = null;
        } else if (
          !oldAcctRels.get(acctRelToInsert.Id).Primary__c &&
          acctRelToInsert.Primary__c &&
          oldAcctRels.get(acctRelToInsert.Id).Related_Account__c != null
        ) {
          // The Primary checkbox was updated from unchecked to checked, set the lookup
          acctRelToInsert.Primary_Sponsor__c = oldAcctRels.get(
              acctRelToInsert.Id
            )
            .Related_Account__c;
        }
      }
    } else {
      for (Account_Relationship__c acctRelToInsert : acctRelsToBeInserted) {
        if (
          acctRelToInsert.Related_Account__c != null &&
          acctRelToInsert.Primary__c == true
        ) {
          // Update the primary sponsor lookup
          acctRelToInsert.Primary_Sponsor__c = acctRelToInsert.Related_Account__c;
        }
      }
    }
  }

  public static void handleInsert(List<Account_Relationship__c> relationships) {
    List<Account_Relationship__c> relationshipsToCreate = new List<Account_Relationship__c>();
    List<Account_Relationship__c> reciprocalsToUpdate = new List<Account_Relationship__c>();

    for (Account_Relationship__c rel : relationships) {
      if (rel.Reciprocal_Relationship__c == null) {
        relationshipsToCreate.add(
          new Account_Relationship__c(
            Account__c = rel.Related_Account__c,
            Related_Account__c = rel.Account__c,
            Status__c = rel.Status__c,
            Type__c = rel.Type__c,
            Reciprocal_Relationship__c = rel.Id,
            Description__c = rel.Description__c,
            Start_Date__c = rel.Start_Date__c,
            End_Date__c = rel.End_Date__c,
            Season__c = rel.Season__c,
            System_Created__c = true
          )
        );
      }

      if (rel.Reciprocal_Relationship__c != null) {
        reciprocalsToUpdate.add(
          new Account_Relationship__c(
            Id = rel.Reciprocal_Relationship__c,
            Reciprocal_Relationship__c = rel.Id
          )
        );
      }
    }

    if (relationshipsToCreate.size() > 0) {
      insert relationshipsToCreate;
    }

    if (reciprocalsToUpdate.size() > 0) {
      update reciprocalsToUpdate;
    }
  }

  public static void handleUpdate(
    List<Account_Relationship__c> relationships,
    Map<Id, Account_Relationship__c> oldRelationshipsMap
  ) {
    List<Account_Relationship__c> relationshipsToUpdate = new List<Account_Relationship__c>();
    List<Account_Relationship__c> relationshipsToDelete = new List<Account_Relationship__c>();

    for (Account_Relationship__c rel : relationships) {
      Account_Relationship__c oldRel = oldRelationshipsMap.get(rel.Id);

      if (
        rel.Reciprocal_Relationship__c == oldRel.Reciprocal_Relationship__c &&
        rel.Related_Account__c != null
      ) {
        if (
          (rel.Status__c != oldRel.Status__c ||
          rel.Type__c != oldRel.Type__c ||
          rel.Description__c != oldRel.Description__c ||
          rel.Start_Date__c != oldRel.Start_Date__c ||
          rel.End_Date__c != oldRel.End_Date__c) &&
          rel.Reciprocal_Relationship__c != null
        ) {
          Account_Relationship__c updatedRel = new Account_Relationship__c(
            Id = rel.Reciprocal_Relationship__c
          );
          if (oldRel.Related_Account__c != rel.Related_Account__c) {
            updatedRel.Account__c = rel.Related_Account__c;
          }
          updatedRel.Status__c = rel.Status__c;
          updatedRel.Description__c = rel.Description__c;
          updatedRel.Type__c = rel.Type__c;
          updatedRel.Start_Date__c = rel.Start_Date__c;
          updatedRel.End_Date__c = rel.End_Date__c;
          updatedRel.Season__c = rel.Season__c;
          relationshipsToUpdate.add(updatedRel);
        }
      }

      if (rel.Related_Account__c == null) {
        if (rel.Reciprocal_Relationship__c != null) {
          relationshipsToDelete.add(
            new Account_Relationship__c(Id = rel.Reciprocal_Relationship__c)
          );
        } else if (rel.Related_Account__c == null) {
          relationshipsToDelete.add(new Account_Relationship__c(Id = rel.Id));
        }
      }
    }

    if (relationshipsToUpdate.size() > 0) {
      update relationshipsToUpdate;
    }

    if (relationshipsToDelete.size() > 0) {
      delete relationshipsToDelete;
    }
  }

  public static void handleDelete(List<Account_Relationship__c> relationships) {
    List<Account_Relationship__c> reciprocalsToDelete = new List<Account_Relationship__c>();

    for (Account_Relationship__c rel : relationships) {
      if (rel.Reciprocal_Relationship__c != null) {
        if (rel.Related_Account__c == null) {
          reciprocalsToDelete.add(new Account_Relationship__c(Id = rel.Id));
        } else {
          reciprocalsToDelete.add(
            new Account_Relationship__c(Id = rel.Reciprocal_Relationship__c)
          );
        }
      }
    }

    if (reciprocalsToDelete.size() > 0) {
      delete reciprocalsToDelete;
    }
  }
}