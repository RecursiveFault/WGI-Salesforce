public interface WordpressExportModel {
  WordpressLookupField getPrimaryLookup();
  List<WordpressLookupField> getSecondaryLookups();
  void mapSObject(sObject sobj);
}