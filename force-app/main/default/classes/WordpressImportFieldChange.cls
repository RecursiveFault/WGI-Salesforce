public class WordpressImportFieldChange {
  private String fieldName;
  private Object oldValue;
  private Object newValue;

  public WordpressImportFieldChange(
    String fieldName,
    Object oldValue,
    Object newValue
  ) {
    this.fieldName = fieldName;
    this.oldValue = oldValue;
    this.newValue = newValue;
  }
}