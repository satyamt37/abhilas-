/*
<!--
- @author  Perficient
- @date    07 July 2021
- @group 
-
- @description
- This is test class for  trigger GC_CA_TransactionHistoryTrigger and helper GC_CA_TransactionHistoryTriggerHelper
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 07 July 2021    Perficient Assignment (Amit Behere, Amol Gawali)          Initial Creation 
-->
*/
@isTest
public class GC_CA_TransactionHistoryTrigHelperTest {
    public static final string CERTIFICATE_SEND='Certificate Send';
    public static final string ACCOUNT_CLASSIFICATION_CORPORATE_TYPE='Corporate';
    public static final string ACCOUNT_CLASSIFICATION_VIRTUAL_TYPE='Virtual';
    public static final String INDIVIDUALACCOUNT = 'Individual';
    @TestSetup
    static void setupTestData() {
        List<Account> accList=new List<Account>();
        Account acctCorp = new Account(
            AccountNumber = '86753091175309',
            Account_Classification_TSYS__c = ACCOUNT_CLASSIFICATION_CORPORATE_TYPE,
            CCAN__c = '1234478899874566',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_13249',
            Cust_Type_of_Business__c='F',
            Source__c='US',
            Name='Johan Sha',
            Legal__c=false,
            SIC_Code__c = 'IBU',
            GC_CA_Email_Certificate_Status__c=CERTIFICATE_SEND,
            recordTypeId= AdminUtility.getAccountRecordTypeId('Commercial_Account_Type')
        );
        
        
        Account virtualAcct = new Account(
            AccountNumber = '67753091175005',
            Account_Classification_TSYS__c = ACCOUNT_CLASSIFICATION_VIRTUAL_TYPE,
            ParentId = acctCorp.Id,
            CCAN__c = '67753091175005',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_94213',
            VAN__c = '123456',
            PAN__c = '1234567',
            Cust_Type_of_Business__c='F',
            Source__c='US',
            Name='Joye World',
            Legal__c=false,
            SIC_Code__c = 'IBU',
            GC_CA_Email_Certificate_Status__c=CERTIFICATE_SEND,
            recordTypeId= AdminUtility.getAccountRecordTypeId('Virtual_Account_Type')
        );
        
        Account virtualAcctNoVAN = new Account(
            AccountNumber = '67753091175088',
            Account_Classification_TSYS__c = ACCOUNT_CLASSIFICATION_VIRTUAL_TYPE,
            ParentId = acctCorp.Id,
            CCAN__c = '67753091175088',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_94218',
            VAN__c = null,
            PAN__c = '1234567',
            Cust_Type_of_Business__c='F',
            Source__c='US',
            Name='World',
            Legal__c=false,
            SIC_Code__c = 'IBU',
            GC_CA_Email_Certificate_Status__c=CERTIFICATE_SEND,
            recordTypeId= AdminUtility.getAccountRecordTypeId('Virtual_Account_Type')
        );
        Account virtualAcctWithVAN = new Account(
            AccountNumber = '67753091175089',
            Account_Classification_TSYS__c = ACCOUNT_CLASSIFICATION_VIRTUAL_TYPE,
            ParentId = acctCorp.Id,
            CCAN__c = '67753091175089',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_94219',
            VAN__c = '3546573',
            PAN__c = '1234567',
            Cust_Type_of_Business__c='F',
            Source__c='US',
            Name='World',
            Legal__c=false,
            SIC_Code__c = 'IBU',
            GC_CA_Email_Certificate_Status__c=CERTIFICATE_SEND,
            recordTypeId= AdminUtility.getAccountRecordTypeId('Virtual_Account_Type')
        );
        Account acctIndividual = new Account(
            AccountNumber = '86753091175301',
            Account_Classification_TSYS__c = INDIVIDUALACCOUNT,
            CCAN__c = '1234478899874566',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_13241',
            Cust_Type_of_Business__c='F',
            Source__c='US',
            Name='Johan Sha new',
            Legal__c=false,
            SIC_Code__c = 'IBU',
            GC_CA_Email_Certificate_Status__c=CERTIFICATE_SEND,
            recordTypeId= AdminUtility.getAccountRecordTypeId('Commercial_Account_Type')
        );
        accList.add(acctCorp);
        accList.add(virtualAcct);
        accList.add(virtualAcctNoVAN);
        accList.add(virtualAcctWithVAN);
        accList.add(acctIndividual);
        insert accList;
        //  insert virtualAcct; 
    }
    //to cover afterInsert
    static testMethod void afterInsert() {
        List<Account> accList=[SELECT Id, Name,AccountNumber,VAN__c,PAN__c FROM Account];
        List<Transaction_History__c> transactionHistoryList=new List<Transaction_History__c>();
        Transaction_History__c transactionHistory = new Transaction_History__c(
            Account__c=accList[4].Id,
            //Virtual_Account__c = accList[0].Id,
            VAN__c = accList[3].VAN__c,
            Transacting_Account_Number_TSYS__c=accList[3].PAN__c
        );
        
        Test.startTest();
        insert transactionHistory;
        
        Test.stopTest();
        GC_CA_TransactionHistoryTriggerHelper.afterInsert(new List<Transaction_History__c>{transactionHistory});
        transactionHistoryList=[SELECT id,Virtual_Account__c,VAN__c,Transacting_Account_Number_TSYS__c FROM Transaction_History__c WHERE Account__r.Account_Classification_TSYS__c =: INDIVIDUALACCOUNT];
        System.assert(transactionHistoryList[0].Virtual_Account__c == accList[3].Id);
    }
    //to cover afterInsert
    static testMethod void afterUpdateForNullVAN() {
        List<Account> accList=[SELECT Id, Name,AccountNumber,VAN__c,PAN__c FROM Account];
        List<Transaction_History__c> transactionHistoryList=new List<Transaction_History__c>();
        Transaction_History__c transactionHistory = new Transaction_History__c(
            Account__c=accList[4].Id,
            VAN__c = accList[1].VAN__c,
            Transacting_Account_Number_TSYS__c=accList[1].PAN__c
        );
        insert transactionHistory;
        Test.startTest();
        
        transactionHistory.VAN__c=accList[2].VAN__c;
        Update transactionHistory;
        
        transactionHistoryList=[SELECT id,Virtual_Account__c,VAN__c,Transacting_Account_Number_TSYS__c FROM Transaction_History__c WHERE Account__r.Account_Classification_TSYS__c =: INDIVIDUALACCOUNT];
        
        Test.stopTest();
        System.assert(transactionHistoryList[0].Virtual_Account__c == null);
    }
    //to cover afterInsert
    static testMethod void afterUpdateForWithVAN() {
        List<Account> accList=[SELECT Id, Name,AccountNumber,VAN__c,PAN__c FROM Account];
        List<Transaction_History__c> transactionHistoryList=new List<Transaction_History__c>();
        Transaction_History__c transactionHistory = new Transaction_History__c(
            Account__c=accList[4].Id,
            VAN__c = '108080',
            Transacting_Account_Number_TSYS__c=accList[2].PAN__c
        );
        Test.startTest();
        insert transactionHistory;
        
        transactionHistory.VAN__c=accList[3].VAN__c;
        transactionHistory.Virtual_Account__c=accList[3].Id;
        Update transactionHistory;
        
        
        transactionHistoryList=[SELECT id,Virtual_Account__c,VAN__c,Transacting_Account_Number_TSYS__c FROM Transaction_History__c WHERE Account__r.Account_Classification_TSYS__c =: INDIVIDUALACCOUNT];
        System.assert(transactionHistoryList[0].Virtual_Account__c == accList[3].Id);
        Test.stopTest();
        
        
    }
    //to cover afterInsert
    static testMethod void afterUpdateForDifferentVAN() {
        List<Account> accList=[SELECT Id, Name,AccountNumber,VAN__c,PAN__c FROM Account];
        List<Transaction_History__c> transactionHistoryList=new List<Transaction_History__c>();
        Transaction_History__c transactionHistory = new Transaction_History__c(
            Account__c=accList[4].Id,
            VAN__c = accList[1].VAN__c,
            Transacting_Account_Number_TSYS__c=accList[1].PAN__c
        );
        insert transactionHistory;
        Test.startTest();
        
        transactionHistory.VAN__c=accList[3].VAN__c;
        transactionHistory.Virtual_Account__c=accList[3].Id;
        Update transactionHistory;
        
        transactionHistoryList=[SELECT id,Virtual_Account__c,VAN__c,Transacting_Account_Number_TSYS__c FROM Transaction_History__c WHERE Account__r.Account_Classification_TSYS__c =: INDIVIDUALACCOUNT];
        
        Test.stopTest();
        System.assert(transactionHistoryList[0].Virtual_Account__c == accList[3].Id);
    }
}