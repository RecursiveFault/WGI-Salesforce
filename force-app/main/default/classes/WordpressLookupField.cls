public without sharing class WordpressLookupField {
  public String modelFieldName;
  public String modelFieldValue;
  public String sObjectAPIName;
  public String externalIdFieldAPIName;
  public String lookupFieldName;

  public WordpressLookupField(
    String modelFieldName,
    String modelFieldValue,
    String sObjectAPIName,
    String externalIdFieldAPIName,
    String lookupFieldName
  ) {
    this.modelFieldName = modelFieldName;
    this.modelFieldValue = modelFieldValue;
    this.sObjectAPIName = sObjectAPIName;
    this.externalIdFieldAPIName = externalIdFieldAPIName;
    this.lookupFieldName = lookupFieldName;
  }

  public static Map<String, sObject> queryLookup(List<WordpressLookupField> wordpressLookupFields) {
    Map<String, sObject> sObjectMap = new Map<String, sObject>();
    Set<String> modelFieldValues = new Set<String>();
    WordpressLookupField lookupField;
    for (WordpressLookupField lf : wordpressLookupFields) {
      if (lookupField == null) {
        lookupField = lf;
      }
      if (String.isNotBlank(lf.modelFieldValue)) {
        modelFieldValues.add(lf.modelFieldValue);
      }
    }
    if (!modelFieldValues.isEmpty()) {
      String query =
        'SELECT Id, ' +
        lookupField.externalIdFieldAPIName +
        ' FROM ' +
        lookupField.sObjectAPIName +
        ' WHERE ' +
        lookupField.externalIdFieldAPIName +
        ' IN :modelFieldValues';

      for (sObject sobj : Database.query(query)) {
        sObjectMap.put((String) sobj.get(lookupField.externalIdFieldAPIName), sobj);
      }
    }
    return sObjectMap;
  }
}