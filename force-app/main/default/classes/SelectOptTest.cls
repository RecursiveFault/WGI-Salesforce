@IsTest
public class SelectOptTest {
  @IsTest
  static void testSelectOpt() {
    SelectOpt opt1 = new SelectOpt('ABCDE', 'Test Value 1');
    SelectOpt opt2 = new SelectOpt('ABCDEF', 'Test Value 2');
    SelectOpt opt3 = new SelectOpt('ABCDE', 'Test Value 3');
    SelectOpt opt4 = new SelectOpt('ABCD', 'Test Value 4');

    Integer res1 = opt1.compareTo(opt2);
    Integer res2 = opt1.compareTo(opt3);
    Integer res3 = opt1.compareTo(opt4);

    Test.startTest();

    System.assertEquals(-1, res1);
    System.assertEquals(0, res2);
    System.assertEquals(1, res3);

    Test.stopTest();
  }
}