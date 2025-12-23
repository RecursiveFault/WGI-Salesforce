public class SelectOpt implements Comparable {
  @AuraEnabled
  public String label;
  @AuraEnabled
  public String value;

  public SelectOpt(String label, String value) {
    this.label = label;
    this.value = value;
  }

  public Integer compareTo(Object compareToObject) {
    SelectOpt compareToSelectOpt = (SelectOpt) compareToObject;
    if (label == compareToSelectOpt.label) {
      return 0;
    }
    if (label > compareToSelectOpt.label) {
      return 1;
    }
    return -1;
  }
}