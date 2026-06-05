@isTest
public class THelper_FPDAsset_RollUpSumCollateral_UT {
   	private static List<Asset__c> aList = new List<Asset__c>();
    
    @testSetup
    private static void setup() {
        Account account = new Account(Name = 'Test Account RUSC', CurrencyIsoCode = 'USD') ;
        insert account;
        Contract_c__c c = new Contract_c__c(Name = 'CON-0001', Account__c = account.Id);
        insert c;
        
        for(Integer i = 0; i < 200; i++) {
            Asset__c a = new Asset__c(Contract_Number__c = c.Id, Account__c = account.Id, Name = 'Asset ' + i, Collateral_Value__c = 0);
            aList.add(a);
        }
        insert aList;
    }
    
    @isTest
    private static void testUpdate() {
		Test.startTest();
        Account account = [
            SELECT id
            FROM Account
            WHERE Name = 'Test Account RUSC'
        ];
        
        aList = [
            SELECT id, Collateral_Value__c
            FROM Asset__c
            WHERE account__c =: account.id
        ];
        
        for (Asset__c a : aList) {
            a.Collateral_Value__c = 1000;
        }
        update aList;
        Test.stopTest();
    }
    
    @isTest
    private static void testDelete() {
        Test.startTest();
        Account account = [
            SELECT id
            FROM Account
            WHERE Name = 'Test Account RUSC'
        ];
        
        aList = [
            SELECT id, Collateral_Value__c
            FROM Asset__c
            WHERE account__c =: account.id
        ];
        
        delete aList;
        Test.stopTest();
    }
}