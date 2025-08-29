@isTest(isParallel=true)
public class advisr_LookupSearchResultTests {
  @isTest
  static void compareTo_should_work_with_two_null_titles() {
    advisr_LookupSearchResult r1 = getSearchResult(null);
    advisr_LookupSearchResult r2 = getSearchResult(null);

    Integer compareResult = r1.compareTo(r2);

    System.assertEquals(0, compareResult);
  }

  @isTest
  static void compareTo_should_work_with_this_null_title() {
    advisr_LookupSearchResult r1 = getSearchResult(null);
    advisr_LookupSearchResult r2 = getSearchResult('a');

    Integer compareResult = r1.compareTo(r2);

    System.assertEquals(1, compareResult);
  }

  @isTest
  static void compareTo_should_work_with_other_null_title() {
    advisr_LookupSearchResult r1 = getSearchResult('a');
    advisr_LookupSearchResult r2 = getSearchResult(null);

    Integer compareResult = r1.compareTo(r2);

    System.assertEquals(-1, compareResult);
  }

  @isTest
  static void compareTo_should_work_with_non_null_titles() {
    advisr_LookupSearchResult r1 = getSearchResult('a');
    advisr_LookupSearchResult r2 = getSearchResult('b');

    Integer compareResult = r1.compareTo(r2);

    System.assertEquals(-1, compareResult);
  }

  @isTest
  static void getters_should_work() {
    // For the sake of code coverage
    advisr_LookupSearchResult r = new advisr_LookupSearchResult(
      '0010R00000yvEyRQAU',
      'type',
      'icon',
      'title',
      'subtitle'
    );

    System.assertEquals('0010R00000yvEyRQAU', r.getId());
    System.assertEquals('type', r.getSObjectType());
    System.assertEquals('icon', r.getIcon());
    System.assertEquals('title', r.getTitle());
    System.assertEquals('subtitle', r.getSubtitle());
  }

  private static advisr_LookupSearchResult getSearchResult(String title) {
    return new advisr_LookupSearchResult(null, null, null, title, null);
  }
}