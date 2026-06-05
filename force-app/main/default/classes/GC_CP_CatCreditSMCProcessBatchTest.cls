@isTest
public class GC_CP_CatCreditSMCProcessBatchTest {
    @TestSetup
    static void setupTestData(){
        //Prepaid_Credit_Account_Type
        Id cpcRecdId = [select Id from recordtype where name = 'Cat Credit Account Type'].Id;
        Account cpcAcc = new Account(
            AccountNumber = '86753091170000',
            recordtypeId = cpcRecdId,
            CCAN__c = '1234478899871111',
            Available_Credit__c = 0,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_13222',
            Source__c='MX_CPC',
            Name='Johan World2',
            RR_CCID__c = '2974606145'
        );
        insert cpcAcc;
        
		CPC_Prepaid_Program__c prepaidProgram = new CPC_Prepaid_Program__c(
            Name = 'MX CPC Program',
            Source__c = 'MX_CPC',
            Country__c = 'MX',
            Program_Owner__c = 'Cat Financial',
            Facility_Code__c = 'SB',
            FPD_Legal_Entity__c = 'XYZ',
            //Distribution_Expense_Code_Fees__c = 'Test',
            Distribution_Expense_Code__c ='Test'
            
        );
        insert prepaidProgram;
        
        CPC_Prepaid_Credit__c catCredit = new CPC_Prepaid_Credit__c(
            Source__c = 'MX_CPC',
            Account__c = cpcAcc.Id,
            CPC_Prepaid_Program__c = prepaidProgram.Id,
            CPC_Status__c = 'Active',
            CPC_Email_Certificate_Status__c = null
        );
        insert catCredit;
        
    }
    
    static testMethod void testCatCreditSMCProcessBatch() {
        Account acc = [Select Id, AccountNumber From Account Where AccountNumber = '86753091170000'];
        
        contact con = new contact();
        con.AccountId = acc.Id;
        con.lastName = 'TestCon';
        con.Email = 'testotheruser@gmail.com';
        con.GC_MCF_Created_Contact__c = false;
        Insert con;
        
        Id cpcRecdId = [select Id from recordtype where name = 'Cat Credit Account Type'].Id;
        Account newAcc = new Account(
            AccountNumber = '86753091170011',
            recordtypeId = cpcRecdId,
            CCAN__c = '1234478899871100',
            Available_Credit__c = 0,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_13211',
            Source__c='MX_CPC',
            Name='Johan World3',
            RR_CCID__c = '2974606146'
        );
        insert newAcc;
        
        contact otherContact = new contact();
        otherContact.AccountId = newAcc.Id;
        otherContact.lastName = 'TestCon2';
        otherContact.Email = 'testotheruser@gmail.com';
        otherContact.GC_MCF_Created_Contact__c = true;
        Insert otherContact;
        
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        User user = new user(          
            username = 'testotheruser@gmail.com',
            CommunityNickname = 'john',
            alias = 'john',
            firstName = 'John',
            lastName = 'Doe',
            localesidkey = 'en_US',
            languagelocalekey = 'en_US',
            DefaultCurrencyIsoCode = 'MXN',
            CurrencyIsoCode = 'MXN',
            timeZoneSidKey = 'GMT',
            FederationIdentifier = 'PSP-7896',
            ContactId = otherContact.Id,
            Email = 'testotheruser@gmail.com',
            emailEncodingKey = 'UTF-8', //ISO-8859-1
            IsActive = true,
            Portal_Country__c = 'US',
            Portal_Language__c = 'en_US',
            Portal_Locale__c = 'en_US',
            profileId = profileId
        );
        insert user;
        
        Test.startTest();
        try{   
              Database.executeBatch(new GC_CP_CatCreditSMCProcessBatch('Cat Credit SMC Batch'));
           }catch(Exception e){
               System.debug('Test Class - Error Executing Batch');
           }
        Test.stopTest();
    }
    
    public static testMethod void testschedule() {
        Account acc = [Select Id, AccountNumber From Account Where AccountNumber = '86753091170000'];
        
        contact con = new contact();
        con.AccountId = acc.Id;
        con.lastName = 'TestContact';
        con.Email = 'test@t.com';
        con.GC_MCF_Created_Contact__c = true;
        Insert con;
        
        contact cpcCon = new contact();
        cpcCon.AccountId = acc.Id;
        cpcCon.lastName = 'TestConTwo';
        cpcCon.Email = 'testcontact@t.com';
        cpcCon.GC_MCF_Created_Contact__c = false;
        Insert cpcCon;
        
		Test.StartTest();
		System.schedule('Cat Credit SMC Batch', '0 30 0 1 JAN ? *', new GC_CP_CatCreditSMCProcessBatch_Schedule('Cat Credit SMC Batch', 100));
		Test.stopTest();
	}

}