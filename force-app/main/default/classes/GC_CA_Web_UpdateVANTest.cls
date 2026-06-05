@isTest
private class GC_CA_Web_UpdateVANTest {

    @isTest
    static void testUpdateVAN() {
        List<Account> accList=new List<Account>();
        Id recdId = [select Id from recordtype where name = 'Virtual Account Type'].Id;
        Account acct1 = new Account(
            AccountNumber = '86753091175309',
            Account_Classification_TSYS__c = 'Corporate',
            CCAN__c = '1234478899874566',
            recordtypeId = recdId,
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            Cust_Type_of_Business__c='F',
            Actual_Days_Past_Due_TSYS__c = 0,
            Rewards_Balance__c = 150 ,
            Source__c='TSYS_VPP_US',
            Name='Test Account',
            VAN__c = '123456',
            Account_Status__c = 'ACTIVE',
            Credit_Expiration_Date__c = System.today().toStartOfMonth().addDays(-10),
            Available_Amount__c = 100,
            Credit_Type__c = 'Misc. Prepaids'
        );
        insert acct1;
        List<GP_Properties__c> gpProperties = new List<GP_Properties__c>();
        gpProperties.add(new GP_Properties__c(Name = 'GC_CA_Web_DPENV', Long_Value__c = 'https://mcURLSTRINGWEDECIDE.auth.marketingcloudapis.com/v2/token'));        
        gpProperties.add(new GP_Properties__c(Name = 'GC_CA_Web_Maintainvirtualacctnbrbycard', Long_Value__c = '/interaction/v1/events'));
          
        insert gpProperties;

        acct1.VAN__c = '654321';
    	String response =JSON.serialize(acct1);
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(response,200));
        Test.startTest();
        GC_CA_Web_UpdateVAN batch = new GC_CA_Web_UpdateVAN();
        Database.executeBatch(batch, 1);
        Test.stopTest();
        Account updatedAcc = [select Id, VAN__c from Account where Id =: acct1.Id];
        System.assertEquals('123456', updatedAcc.VAN__c);
    }
}