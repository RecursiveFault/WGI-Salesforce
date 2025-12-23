public without sharing class WordpressPagination {
  public Integer record_limit;
  public Integer record_offset;
  public Integer record_total;

  public Boolean hasMore() {
    return record_limit + record_offset < record_total;
  }
}