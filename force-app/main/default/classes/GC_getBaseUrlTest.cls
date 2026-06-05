@isTest
public with sharing class GC_getBaseUrlTest {
    @isTest
    public static void testGetInstanceURL() {
        Test.startTest();
        List<String> result = GC_getBaseUrl.getInstanceURL();
        Test.stopTest();
        System.assertNotEquals(null, result, 'The result should not be null');
        System.assertEquals(1, result.size(), 'The result should contain exactly one URL');
        System.assert(result[0].startsWith('https://'), 'The URL should start with "https://"');
    }
}