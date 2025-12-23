public without sharing abstract class WordpressBaseList {
  public abstract WordpressPagination getPagination();

  public abstract void processExportRecords();

  public virtual String getStatus() {
    return 'Completed';
  }
}