@isTest
public class GC_CA_PaymentOptionsController_Test extends GC_CA_DomainLayer {
	@TestSetup
    static void setupTestData() { 
        Account acct1 = new Account(
            AccountNumber = '86753091175309',
            CCAN__c = '5614550028969260',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_13249',
            Cust_Type_of_Business__c='F',
            Source__c='TSYS_US',
            Name='Johan World',
            Legal__c=false,
            SIC_Code__c = 'IBU'
        );
        insert acct1;
    } 
    static testMethod void testGetAccountData() {
        List<Account> accList=[Select Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account WHERE Name='Johan World' LIMIT 1];
        System.debug('Account List'+accList);
        List<Account> accountList = new List<Account>();
        Test.startTest();
        if(accList.size()>0){
        accountList = GC_CA_PaymentOptionsController.getAccountData(accList[0].id);
        }
        System.assert(accountList!=null);
        Test.stopTest();
    }
    static testMethod void testGetAccountDataWithNullAccId() {
        List<Account> accList=[Select Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account WHERE Name='Johan World' LIMIT 1];
        List<Account> accountList = new List<Account>();
        Test.startTest();
        try{  
            accountList = GC_CA_PaymentOptionsController.getAccountData(null);
            System.assert(accountList==null);
        }catch(Exception e){
            System.debug(e);
        }
        Test.stopTest();
    }
    static testMethod void testgetCatCardWireInstructions() {
        List<Account> accList=[Select Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c, SOURCE__c FROM Account WHERE Name='Johan World' LIMIT 1];
        List<GC_WireInstruction_Mapping__mdt> wireInstructions = [Select Id, CPF__c, CMF__c, Product_Name__c, Contract_Type__c, Payment_Method__c, Account_Source_DB__c,Payment_Instructions__c, isCatCard__c, Country_Name__c From GC_WireInstruction_Mapping__mdt Where isCatCard__c = true ];  
        User thisUser = [SELECT Id, FirstName FROM User WHERE Id = :UserInfo.getUserId()];
        thisUser.Portal_Locale__c = 'en_US';
        thisUser.Portal_Country__c = 'US';
        thisUser.Country__c = 'US';
        update thisUser;
        
        Test.startTest();
        System.runAs(thisUser) {
            list<GC_CA_PaymentOptionsController.MappingWrapper> mw = new list<GC_CA_PaymentOptionsController.MappingWrapper>();
        	mw = GC_CA_PaymentOptionsController.getCatCardWireInstructions(accList[0].SOURCE__c);
        	System.assert(mw !=null);
        }
        Test.stopTest();
    }   
}