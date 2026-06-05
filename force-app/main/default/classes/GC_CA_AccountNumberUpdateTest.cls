@isTest
public class GC_CA_AccountNumberUpdateTest {

    @testSetup
    static void setup() {
        Account acct3 = new Account(
				Name = 'secret',
				RecordTypeId = AdminUtility.getAccountRecordTypeId('Customer_Account_Type'),
				Source__c = 'CN_CCFL_OU',
				CCAN__c = '9876'
		);
		
        INSERT acct3;
    }
    
    static testMethod void testDoPost(){
        Account accountRec = [SELECT Id, Name FROM Account LIMIT 1];
        System.assertNotEquals(null, accountRec);
        
		GC_CA_AccountNumberUpdate.accountWrapper acc = new GC_CA_AccountNumberUpdate.accountWrapper();
		acc.accountId = accountRec.Id;
		acc.accountNumber = '123456789';
		acc.detail = 'Details';
        acc.title = 'Title';        
        
        Test.startTest();
        RestRequest req = new RestRequest();
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(JSON.serialize(acc));
        RestContext.request = req;
        
        GC_CA_AccountNumberUpdate.ResponseClass response = GC_CA_AccountNumberUpdate.doPost();
        System.assertEquals('SUCCESS', response.RequestStatus);
        Test.stopTest();
        Account ResultAccount = [SELECT Id, Name, VAN__c FROM Account LIMIT 1];
        System.assertEquals('123456789', ResultAccount.VAN__c);
    }
    
    static testMethod void testDoPost1(){
        Account accountRec = [SELECT Id, Name FROM Account LIMIT 1];
        System.assertNotEquals(null, accountRec);
        
		GC_CA_AccountNumberUpdate.accountWrapper acc = new GC_CA_AccountNumberUpdate.accountWrapper();
		acc.accountId = accountRec.Id;
		acc.accountNumber = '';
		acc.detail = 'Details';
        acc.title = 'Title';        
        
        Test.startTest();
        RestRequest req = new RestRequest();
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(JSON.serialize(acc));
        RestContext.request = req;
        
        GC_CA_AccountNumberUpdate.ResponseClass response = GC_CA_AccountNumberUpdate.doPost();
        System.assertEquals('FAILED', response.RequestStatus);
        Test.stopTest();
        Account ResultAccount = [SELECT Id, Name, VAN__c FROM Account LIMIT 1];
        System.assertEquals(null, ResultAccount.VAN__c);
    }
}