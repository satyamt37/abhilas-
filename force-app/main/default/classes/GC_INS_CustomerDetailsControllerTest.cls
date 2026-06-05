@isTest
public with sharing class GC_INS_CustomerDetailsControllerTest {
    @TestSetup
    static void setupTestData() {
        GC_TestUtil.createTestDataCountry();
        GC_TestUtil.createGPProperties();
        GC_INS_TestUtility.buildTestRequest();
    }

    @isTest
    static void testCustomerSearch() {
        GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.getTestRequest();
        System.debug(wrapper);
        List<Account> results = new List<Account>();
        Test.setFixedSearchResults(new List<String>{wrapper.acc.Id});
        System.runAs(wrapper.testDealer){
            Test.startTest();
            results = GC_INS_CustomerDetailsController.getCustomerSearchResults('test');
            Test.stopTest();
        }
        Assert.areEqual(1, results.size());
    }
    
    @isTest
    static void testCustomerSearchException() {
        GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.getTestRequest();
        GC_INS_CustomerDetailsController.throwException = true;
        System.debug(wrapper);
        List<Account> results = new List<Account>();
        Test.setFixedSearchResults(new List<String>{wrapper.acc.Id});
        System.runAs(wrapper.testDealer){
            Test.startTest();
            try{
                results = GC_INS_CustomerDetailsController.getCustomerSearchResults('test');
            } catch(Exception e){
                results = null;
            }
            Test.stopTest();
        }
        Assert.isNull(results, 'should throw an exception');
    }

    @isTest
    static void testCustomerfetch() {
        GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.getTestRequest();
        User testUser = GC_INS_TestUtility.generateTestUserForCountry('US');
        String encryptedAccountId = encryptAccountId(wrapper.acc.Id);
        List<Account> accL;
        List<Contact> ConL;
        Account acc2;
        Test.startTest();
        System.runAs(testUser){
            accL = GC_INS_CustomerDetailsController.searchByDealerName(wrapper.dealacc.Name);
            ConL = GC_INS_CustomerDetailsController.getContacts(encryptedAccountId);
            acc2 = GC_INS_CustomerDetailsController.getCustomerDetails(wrapper.acc.Id);
        }
        Test.stopTest();
        Assert.areEqual(wrapper.dealacc.Id, accL[0].Id);
        Assert.areEqual(wrapper.cont.Id, ConL[0].Id);
        Assert.areEqual(wrapper.acc.Id, acc2.Id);
    }

    @isTest
    static void testSearchByDealerNameException() {
        GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.getTestRequest();
        User testUser = GC_INS_TestUtility.generateTestUserForCountry('US');
        GC_INS_CustomerDetailsController.throwException = true;
        List<Account> accL;
        Test.startTest();
        System.runAs(testUser){
            try{
                accL = GC_INS_CustomerDetailsController.searchByDealerName(wrapper.dealacc.Name);
            } catch(Exception e){
                accL = null;
            }
        }
        Test.stopTest();
        Assert.isNull(accL, 'should throw an exception');
    }
    
    @isTest
    static void testGetCustomerDetailsException() {
        GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.getTestRequest();
        User testUser = GC_INS_TestUtility.generateTestUserForCountry('US');
        GC_INS_CustomerDetailsController.throwException = true;
        Account acc2;
        Test.startTest();
        System.runAs(testUser){
            try{
                acc2 = GC_INS_CustomerDetailsController.getCustomerDetails(wrapper.acc.Id);
            } catch(Exception e){
                acc2 = null;
            }
        }
        Test.stopTest();
        Assert.isNull(acc2, 'should throw an exception');
    }

    @isTest
    static void testGetContactsException() {
        GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.getTestRequest();
        User testUser = GC_INS_TestUtility.generateTestUserForCountry('US');
        String encryptedAccountId = encryptAccountId(wrapper.acc.Id);
        GC_INS_CustomerDetailsController.throwException = true;
        Boolean hasException = false;
        List<Contact> ConL;
        Test.startTest();
        System.runAs(testUser){
            try{
                ConL = GC_INS_CustomerDetailsController.getContacts(encryptedAccountId);
            } catch(Exception e){
                ConL = null;
                hasException = true;
            }
        }
        Test.stopTest();
        Assert.isNull(ConL, 'should throw an exception');
        Assert.isTrue(hasException, 'should throw an exception');
    }

    @IsTest 
    static void testInaccessibleIdAsCustomerOnGetContactsSearch(){
        B2CRegistrationHandler handler = new B2CRegistrationHandler();
        GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.getTestRequest();
        String encryptedAccountId = encryptAccountId(wrapper.acc.Id);
        Auth.UserData sampleData = new Auth.UserData('testId2', 'testFirst2', 'testLast2',
        'testFirst2 testLast2', 'testuser2@example.org', null, 'testuserlong2', 'en_US', 'facebook',
        null, new Map < String, String > {
            'language' => 'en',
            'catloginid' => 'testuserlong2@salesforce.com',
            'email' => 'testuserlong2@salesforce.com',
            'catrecid' => 'fun2test',
            'sfdc_networkid' => 'test2',
            'preferredLanguage' => 'en',
            'company' => 'en',
            'country' => 'US',
            'family_name' => 'testLast2',
            'given_name' => 'testFirst2'
        });
        User cust = handler.createUser(null, sampleData);
        if(cust.Id==null){
            System.runAs(new User(Id = UserInfo.getUserId())){
                insert cust;
            }
        }
        GC_INS_TestUtility.assignCeDirectPermissionSet(cust.Id);
        List<Contact> result;
        Boolean hasException = false;
        Test.startTest();
        System.runAs(cust){
            try{
                result = GC_INS_CustomerDetailsController.getContacts(encryptedAccountId);
            } catch(Exception e){
                result = null;
                hasException = true;
            }
        }
        Test.stopTest();
        Assert.isNull(result, 'we should not get a result');
        Assert.isTrue(hasException, 'should throw an exception');
    }

    @IsTest 
    static void testBogusIdOnGetContactsSearch(){
        GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.getTestRequest();
        User testUser = GC_INS_TestUtility.generateTestUserForCountry('US');
        String realId = (string) wrapper.acc.Id;
        String bogusId = realId.replaceFirst('001', '005'); // make this a user Id instead of an account Id
        String encryptedAccountId = encryptAccountId(bogusId);
        List<Contact> result;
        Boolean hasException = false;
        Test.startTest();
        System.runAs(testUser){
            try{
                result = GC_INS_CustomerDetailsController.getContacts(encryptedAccountId);
            } catch(Exception e){
                result = null;
                hasException = true;
            }
        }
        Test.stopTest();
        Assert.isNull(result, 'we should not get a result');
        Assert.isTrue(hasException, 'should throw an exception');
    }
    
    @IsTest 
    static void throwExceptionOnCustomerDetailsSearch(){
        GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.getTestRequest();
        User testUser = GC_INS_TestUtility.generateTestUserForCountry('US');
        String realId = (string) wrapper.acc.Id;
        String bogusId = realId.replaceFirst('001', '005'); // make this a user Id instead of an account Id
        Test.startTest();
        System.runAs(testUser){
            try{
                GC_INS_CustomerDetailsController.getCustomerDetails((id) bogusId);
                Assert.isTrue(false, 'should throw an exception');
            } catch(Exception e){
                Assert.isTrue(true, 'should throw an exception');
            }
        }
        Test.stopTest();
    }

    private static String encryptAccountId(Id accId){
        String token = '{"accId":"' + accId + '"}';
        String base64Token = EncodingUtil.base64Encode(Blob.valueOf(token));
        return MCF_EncryptionUtility.getsignedEncryption(base64Token);
    }
}