@isTest
public with sharing class gc_CPC_LookupControllerTest {
    @isTest
    public static void getTestData() {
        List<Account> tstAccLst = GC_TestUtil.createCPCProgramsList(5);
        String tstSearch = 'Test Program';
        String tstFilter = 'US';
        String tstFilter2 = 'CA';
        String tstSearch2 = '';
        Test.startTest();
        List<Account> tstResult = gc_CPC_LookupController.search(tstSearch, tstFilter);
        List<Account> tstResult2 = gc_CPC_LookupController.search(tstSearch2, tstFilter);
        List<Account> tstResult3 = gc_CPC_LookupController.search(tstSearch, tstFilter2);
        Test.stopTest();
    }
    @isTest
    public static void testSearch_ExceptionHandling() {
        String badSearchTerm = 'FailTest';
        String countryWithoutMetadata = 'ZZ'; 
        
        Test.startTest();
        try {
            List<Account> results = gc_CPC_LookupController.search(badSearchTerm, countryWithoutMetadata);
            System.assert(false, 'Expected exception not thrown');
        } catch (Exception e) {
            System.assert(e.getMessage() != null, 'Expected error message');
        }
        Test.stopTest();
    }
    @isTest
    public static void testSearch_InitialExceptionHandling() {
        String nullSearchTerm = null;
        String validCountry = 'US';
        
        Test.startTest();
        Boolean exceptionThrown = false;
        try {
            gc_CPC_LookupController.search(nullSearchTerm, validCountry);
        } catch (Exception e) {
            exceptionThrown = true;
            System.assert(e instanceof NullPointerException, 'Expected a NullPointerException');
        }
        Test.stopTest();
        
        System.assert(exceptionThrown, 'Expected an exception to be thrown for null searchTerm');
    }
}