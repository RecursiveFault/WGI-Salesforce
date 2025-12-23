@IsTest
public class LookupSearchResultTest {
  @IsTest
  static void testLookupSearchResult() {
    Id testId = Id.valueOf('001xa000003DIlo');
    LookupSearchResult searchResult = new LookupSearchResult(
      testId,
      'Foo__c',
      'Test Icon',
      'Test Title',
      'Test Subtitle'
    );

    Test.startTest();

    System.assertEquals('001xa000003DIlo', searchResult.getId());
    System.assertEquals('Foo__c', searchResult.getSObjectType());
    System.assertEquals('Test Icon', searchResult.getIcon());
    System.assertEquals('Test Title', searchResult.getTitle());
    System.assertEquals('Test Subtitle', searchResult.getSubtitle());

    Test.stopTest();
  }
}