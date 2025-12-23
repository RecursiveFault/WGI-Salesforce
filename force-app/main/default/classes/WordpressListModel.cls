public interface WordpressListModel {
  WordpressPagination getPagination();
  void processExportRecords();
  String getStatus();
}