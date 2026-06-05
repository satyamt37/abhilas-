@isTest
public class GC_CA_RewardsRedeemBatchTest {
    public static final string CERTIFICATE_SEND='Certificate Send';
    public static final string CERTIFICATE_RESEND='Certificate Resend';
    @TestSetup
    static void setupTestData() {
        List<Account> accList=new List<Account>();
        Id recdId = [select Id from recordtype where name = 'Commercial Account Type'].Id;
        Account acct1 = new Account(
            AccountNumber = '86753091175309',
            Account_Classification_TSYS__c = 'Corporate',
            CCAN__c = '1234478899874566',
            recordtypeId = recdId,
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_13249',
            Cust_Type_of_Business__c='F',
            Actual_Days_Past_Due_TSYS__c = 0,
            Rewards_Balance__c = 150 ,
            Source__c='TSYS_US',
            Name='Johan World',
            Legal__c=false,
            SIC_Code__c = 'IBU',
            GC_CA_Email_Certificate_Status__c=CERTIFICATE_SEND
        );
        accList.add(acct1);
                
        Account acct2 = new Account(
            AccountNumber = '86753091175308',
            Account_Classification_TSYS__c = 'Individual',
            CCAN__c = '1234478899874565',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_13248',
            Cust_Type_of_Business__c='F',
            Source__c='US',
            Name='Johan World2',
            Legal__c=false,
            SIC_Code__c = 'IBU',
            GC_CA_Email_Certificate_Status__c=CERTIFICATE_SEND
        );
        accList.add(acct2);
        insert accList;
        
        contact con = new contact();
        con.AccountId = acct1.Id;
        con.lastName = 'TestCon';
        con.Role__c = 'Rewards';
        con.Email = 'test@t.com';
        Insert con;
        
        Account virtualAcct = new Account(
            AccountNumber = '67753091175005',
            Account_Classification_TSYS__c = 'Virtual',
            ParentId = acct1.Id,
            CCAN__c = '67753091175005',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_94213',
            VAN__c = '123456',
            PAN__c = '123456',
            Cust_Type_of_Business__c='F',
            Source__c='US',
            Name='Joye World',
            Legal__c=false,
            SIC_Code__c = 'IBU',
            GC_CA_Email_Certificate_Status__c=CERTIFICATE_SEND
        );
        insert virtualAcct; 
        
        Transaction_History__c transactionHistory1 = new Transaction_History__c(
            Account__c = acct2.Id,
            VAN__c = '123456',
            Transacting_Account_Number_TSYS__c='123456'
        );
        insert transactionHistory1;
    }
    static testMethod void testGetAccountData() {
        List<Account> accList=[Select Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account WHERE Name='Johan World' LIMIT 1];
        List<Account> accountList = new List<Account>();
        Test.startTest();
       // Database.executeBatch(new GC_CA_RewardRedeemBatch());
        Test.stopTest();
    }
   
    //Rewards Balance Web Method
    static testMethod void testgetRewardsBalAndAccountDetailsTestCaseOne() {
        List<Account> accountList = new List<Account>();
        List<GP_Properties__c> propLst = new List<GP_Properties__c>();
        
        GP_Properties__c prop1 = new GP_Properties__c();
        prop1.Name = 'GC_CA_Web_DPENV';
        prop1.Long_Value__c = '/TST';
        
        GP_Properties__c prop2 = new GP_Properties__c();
        prop2.Name = 'GC_CA_Web_SubmitRedemptionURL';
        prop2.Long_Value__c = '/externallyfulfilledredemptionbycard';
        
        propLst.add(prop1);
        propLst.add(prop2);
        insert propLst;
        
        String rewardsBalance ='{"transactionId":"Test1234","status":"Success","confirmationNumber" : "123"}';
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(rewardsBalance,200));
        Test.startTest();
       GC_CA_RewardsRedeem__mdt GCR = [select Id,Account_Days_Past_Due__c,Reward_Balance__c from GC_CA_RewardsRedeem__mdt where DeveloperName = 'AutoRedeem'];
        try{   
            //string str = 'Select Id, Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account LIMIT 1';
              Database.executeBatch(new GC_CA_RewardRedeemBatch());
           }catch(Exception e){
               System.debug(e);
           }
        Test.stopTest();
        list<Account> parentAcc = [select Id from account where accountNumber = '86753091175309'];
        list<Account> lstVpp = [select Id from account where parentId =: parentAcc[0].Id ];
        //system.assertEquals(lstVpp.size(), 2);
    }
    
     static testMethod void testFailRewardsBalAndAccountDetailsTestCaseOne() {
        List<Account> accountList = new List<Account>();
        List<GP_Properties__c> propLst = new List<GP_Properties__c>();
        
        GP_Properties__c prop1 = new GP_Properties__c();
        prop1.Name = 'GC_CA_Web_DPENV';
        prop1.Long_Value__c = '/TST';
        
        GP_Properties__c prop2 = new GP_Properties__c();
        prop2.Name = 'GC_CA_Web_SubmitRedemptionURL';
        prop2.Long_Value__c = '/externallyfulfilledredemptionbycard';
        
        propLst.add(prop1);
        propLst.add(prop2);
        insert propLst;
        
        String rewardsBalance ='[{"transactionId":"Test1234","status":"Success","confirmationNumber" : "123"}]';
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(rewardsBalance,200));
        Test.startTest();
        try{
            GC_CA_RewardsRedeem__mdt GCR = [select Id,Account_Days_Past_Due__c,Reward_Balance__c from GC_CA_RewardsRedeem__mdt where DeveloperName = 'AutoRedeem'];
            //string str = 'Select Id, Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account LIMIT 1';
              Database.executeBatch(new GC_CA_RewardRedeemBatch());
           }catch(Exception e){
               System.debug(e);
           }
        Test.stopTest();
        list<Account> parentAcc = [select Id from account where accountNumber = '86753091175309'];
        list<Account> lstVpp = [select Id from account where parentId =: parentAcc[0].Id ];
        system.assertEquals(lstVpp.size(), 1);
    }
   
    
}