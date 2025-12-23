public class CAND_DuplicateJob_Util {
  public static Boolean validateSObjectType(String sObjectAPIName) {
    return Schema.getGlobalDescribe().get(sObjectAPIName) != null;
  }

  /*
    Given a starting sObject type and a field or field chain
    this will validate if that field exists on the related sObject

    Example: Contact, Account.Name
    This will validate that a Name field exists on the Account object
  */
  public static Boolean validateFieldChainExists(
    String sObjectAPIName,
    String fieldChain
  ) {
    return validateFieldChain(sObjectAPIName, fieldChain, false, null);
  }

  /*
    Given a starting sObject type and a field or field chain
    this will validate if that field type on the related sObject is in the list of types supplied

    Example: Contact, Account.Name, Types => [string]
    This will validate that a Name field type for Account matches one in the given types array
  */
  public static Boolean validateFieldChainType(
    String sObjectAPIName,
    String fieldChain,
    List<String> types
  ) {
    return validateFieldChain(sObjectAPIName, fieldChain, true, types);
  }

  private static Boolean validateFieldChain(
    String sObjectAPIName,
    String fieldChain,
    Boolean validateType,
    List<String> types
  ) {
    Schema.SObjectType objectType = Schema.getGlobalDescribe()
      .get(sObjectAPIName);
    if (objectType == null) {
      return false;
    }

    List<String> fieldParts = fieldChain.split('\\.');
    if (fieldParts.size() == 1) {
      if (!validateType) {
        return objectType.getDescribe().fields.getMap().get(fieldChain) != null;
      } else {
        return validateFieldType(objectType, fieldChain, types);
      }
    }
    Schema.SObjectType currentSObjectType = objectType;
    for (Integer i = 0; i < fieldParts.size(); i++) {
      String fieldPart = fieldParts[i];
      Map<String, Schema.SObjectField> fieldMap = currentSObjectType.getDescribe()
        .fields.getMap();
      if (i == fieldParts.size() - 1) {
        if (!validateType) {
          return currentSObjectType.getDescribe()
              .fields.getMap()
              .get(fieldPart) != null;
        } else {
          return validateFieldType(currentSObjectType, fieldPart, types);
        }
      } else {
        Boolean foundRelationship = false;
        for (Schema.sObjectField sObjField : fieldMap.values()) {
          if (sObjField.getDescribe().getRelationshipName() == fieldPart) {
            currentSObjectType = sObjField.getDescribe().getReferenceTo()[0];
            foundRelationship = true;
          }
        }
        if (!foundRelationship)
          return false;
      }
    }
    return false;
  }

  private static Boolean validateFieldType(
    Schema.SObjectType objectType,
    String fieldAPIName,
    List<String> types
  ) {
    Map<String, Schema.SObjectField> fieldMap = objectType.getDescribe()
      .fields.getMap();
    Schema.SObjectField field = fieldMap.get(fieldAPIName);
    if (field == null || types == null)
      return false;

    for (String t : types) {
      if (
        t.toLowerCase().equalsIgnoreCase(field.getDescribe().getType().name())
      ) {
        return true;
      }
    }
    return false;
  }
}