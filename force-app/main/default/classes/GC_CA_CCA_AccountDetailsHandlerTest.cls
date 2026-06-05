@isTest
public class GC_CA_CCA_AccountDetailsHandlerTest {
    @TestSetup
    static void setupTestData() {
        Account acct1 = new Account(
            AccountNumber = '86753091175309',
            CCAN__c = '1234478899874566',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_136649',
            Cust_Type_of_Business__c='F',
            Source__c='US',
            Name='Johan World 2',
            Legal__c=false,
            SIC_Code__c = '',
            OwnerId = UserInfo.getUserId()
        );
        insert acct1;
    }
    private static GC_MCF_API_Utility.UserContext buildUserContext(Id accountId, Id currentuserId) {
        User runningUser = [
            SELECT Id, ProfileId, LanguageLocaleKey
            FROM User
            WHERE Id = :currentuserId
            LIMIT 1
        ];
        String currentUserId1=runningUser.Id;
        return new GC_MCF_API_Utility.UserContext(runningUser, null, (String)accountId,null );
    }
    
    @isTest
    static void testHandle_AccountDetailsSuccess() {
        Account acc = [ SELECT Id,Name, AccountSource ,CurrencyIsoCode,Current_Balance_Amount__c,Comm_Acct_Num__c,Outstanding_Balance__c,Past_Due_Total__c,
                       Minimum_Payment_Due__c,Minimum_Payment_Date__c,Previous_Balance__c,SIC_Code__c,Direct_Debit__c, Available_Credit__c, Credit_Limit__c,
                       AccountNumber,SOURCE__c,Next_Due_Date__c,OwnerId,Next_Payment_Due_Amount__c,Account_Classification_TSYS__c,Type, Past_Due_TSYS__c
                       FROM Account  LIMIT 1];
        
        Test.startTest();
        GC_MCF_API_Utility.ApiResponse response =
            GC_CA_CCA_AccountDetailsHandler.handle(new RestRequest(), buildUserContext(acc.Id,acc.OwnerId));
        Test.stopTest();
        
        System.assertEquals(200, response.statusCode);
    }
    @isTest
    static void testHandle_AccountDetailsRecordAccessFailure() {
        Account acc = [ SELECT Id,Name, AccountSource ,CurrencyIsoCode,Current_Balance_Amount__c,Comm_Acct_Num__c,Outstanding_Balance__c,Past_Due_Total__c,
                       Minimum_Payment_Due__c,Minimum_Payment_Date__c,Previous_Balance__c,SIC_Code__c,Direct_Debit__c, Available_Credit__c, Credit_Limit__c,
                       AccountNumber,SOURCE__c,Next_Due_Date__c,OwnerId,Next_Payment_Due_Amount__c,Account_Classification_TSYS__c,Type, Past_Due_TSYS__c
                       FROM Account  LIMIT 1];
        Id accid = '001000000000000AAA';
        
        Test.startTest();
        GC_MCF_API_Utility.ApiResponse response =
            GC_CA_CCA_AccountDetailsHandler.handle(new RestRequest(), buildUserContext(accid,acc.OwnerId));
        Test.stopTest();
        
        System.assertEquals(GC_MCF_API_Constants.HTTP_403, response.statusCode);
    }
    
    
}