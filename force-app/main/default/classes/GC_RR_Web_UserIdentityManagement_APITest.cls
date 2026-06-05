@isTest
public with sharing class GC_RR_Web_UserIdentityManagement_APITest {
    @isTest static void TestCallout()
    {
        Test.startTest();
        try{
            Test.setMock(HttpCalloutMock.class, new GC_RR_Web_Enroll_CCID_APIMockTest());
            HttpResponse res = New HttpResponse();
            GC_RR_Web_UserIdentityManagement_API.WebResponse response = new GC_RR_Web_UserIdentityManagement_API.WebResponse();
            String owningPartyNumber = 'TD00'; //dealercode
            Boolean isSandBox = [SELECT IsSandbox FROM Organization LIMIT 1].isSandbox;
            String adminCatrecid;
            if(isSandBox){
                adminCatrecid = GC_RR_Cat_Vantage_Webservices__mdt.getInstance('RR_Admin_Catrec_ID').Non_Prod_Value__c;   //MCF login intergation user catrec id
            }
            else{
                adminCatrecid = GC_RR_Cat_Vantage_Webservices__mdt.getInstance('RR_Admin_Catrec_ID').RR_Value__c;
            }
            String loggedinUserCatrecid = 'QPS-0000FD64'; //logged in User Catrecid
            String customerPartyNumber = '2974356071'; //CCID of the loyalty account or Cat Card account
            response=GC_RR_Web_UserIdentityManagement_API.UserIdentityManagementAPI(customerPartyNumber,owningPartyNumber,adminCatrecid,loggedinUserCatrecid);
            System.assert(response !=null);
        }
        catch(Exception e){
            system.debug('Caught Exception');
        }
        Test.stopTest();
    }
    
    public class UserIdentityCalloutMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"catrecid":"PSP-0001","customerPartyNumber":"2974356071","topLevelPartyNumber":"TD00","customerPartyName":"Test Name"}');
            res.setStatusCode(200);
            return res;
        }
    }
    
    public class UserIdentityCalloutMockFail implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(500);
            res.setBody('{"message": "Internal Server Error"}');
            return res;
        }
    }
    public class GC_RR_UserManagement_SuccessMockFail implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(500);
            res.setBody(
                '{"catrecid":"1234","customerPartyNumber":"5678","topLevelPartyNumber":"9012","customerPartyName":"Test Name"}'
            );
            return res;
        }
    }
    
    
    @isTest
    static void testExecuteWithSuccessAPI() {
        
        GP_Properties__c dt = new GP_Properties__c(name = 'RR_UserManagementClientSecret_nonProd', Long_Value__c = 'testValue');
        insert dt;
         GP_Properties__c dtProd = new GP_Properties__c(name = 'RR_Helios_Customer_Master_ClientSecret', Long_Value__c = 'testValue');
        insert dtProd;
        User u = new User(
            Username = 'success' + DateTime.now().getTime() + '@test.com',
            Email = 'success@test.com',
            Alias = 'tuser',
            LastName = 'Success',
            FederationIdentifier = 'QPS-0000FD64',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/New_York',
            EmailEncodingKey = 'UTF-8',
            ProfileId = UserInfo.getProfileId(),
            Cat_Affiliation_Org_Code__c = '2974356071',
            RR_Owning_Dealer_Code__c = 'TD00',
            RR_UserManagement_Batch__c = true
        );
        insert u;
        
        
        Test.setMock(HttpCalloutMock.class, new GC_RR_UserManagement_SuccessMock());
        //Test.setMock(HttpCalloutMock.class, new GC_RR_HeliosTokenMock());
        
        Test.startTest();
        Database.executeBatch(new GC_RR_ONETIME_USERMANAGEMENT_BATCH('Test'));
        Test.stopTest();
        
        User updatedUser = [SELECT RR_UserManagement_Batch_Status__c FROM User WHERE Id = :u.Id];
        //System.assertEquals('true', updatedUser.RR_UserManagement_Batch_Status__c);
    }
    @isTest
    static void testExecuteWithFailAPI() {
        
        GP_Properties__c dt = new GP_Properties__c(name = 'RR_UserManagementClientSecret_nonProd', Long_Value__c = '9tQbb6EXjvIho3HkWfWoUPhmBOYqmymSkoWvB9L9mBW8um7QU');
        insert dt;
        GP_Properties__c dtProd = new GP_Properties__c(name = 'RR_Helios_Customer_Master_ClientSecret', Long_Value__c = 'testValue');
        insert dtProd;
        User u = new User(
            Username = 'success' + DateTime.now().getTime() + '@test.com',
            Email = 'success@test.com',
            Alias = 'tuser',
            LastName = 'Success',
            FederationIdentifier = 'QPS-0000FD64',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/New_York',
            EmailEncodingKey = 'UTF-8',
            ProfileId = UserInfo.getProfileId(),
            Cat_Affiliation_Org_Code__c = '2974356071',
            RR_Owning_Dealer_Code__c = 'TD00',
            RR_UserManagement_Batch__c = true
        );
        insert u;
        
        
        Test.setMock(HttpCalloutMock.class, new GC_RR_UserManagement_SuccessMockFail());
        
        Test.startTest();
        Database.executeBatch(new GC_RR_ONETIME_USERMANAGEMENT_BATCH('Test'));
        Test.stopTest();
        
        User updatedUser = [SELECT RR_UserManagement_Batch_Status__c FROM User WHERE Id = :u.Id];
        //System.assertEquals(null, updatedUser.RR_UserManagement_Batch_Status__c);
    }
}