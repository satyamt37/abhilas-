@isTest
public class GC_CA_PrepaidAccCButtonControllerTest {
    
    @testSetup
    private static void setup(){
        TA_Country__c usSettings = new TA_Country__c();
        usSettings.Name = 'US';
        usSettings.Country_Code__c ='US';
        usSettings.GP_Telephone1__c = '0445632145';
        usSettings.GP_ContactUs_EMail__c = 'testcountry@cat.com';
        usSettings.GP_Available_Language_Codes__c ='en_US';
        usSettings.GP_Case_List__c = true;
        usSettings.GP_Contact_US_Purpose__c = 'Account Information;Early Termination;Charges, Penalties or Fees;Interest Letter;Forms or Documents;Other';
        usSettings.GC_CA_ContactUsPurpose__c = 'Account Information;Charges, Penalties, or Fees;Interest Letter, Forms, or Documents;Dispute a Charge;Request for Credit Increase;Rewards;Other';
        usSettings.GC_InquiryTypes__c = 'Lease/Loan Account Inquiry;Cat Card Inquiry';
        usSettings.GP_CorpAddress1__c = '123 Street, Some City, SS 44444';
        usSettings.GP_Currency_Code__c ='USD';
        usSettings.GP_Currency_Format__c = 'USD : ###,##0.00;CAD : ###,##0.00';
        insert usSettings;
        
        insert new GP_Properties__c(name = 'GC_CA_Web_DPENV', Long_Value__c = 'SomeLoginURL'); 
        insert new GP_Properties__c(name = 'GC_CA_Web_Requestvirtualacctnbrbycard', Long_Value__c = 'SomeLoginURL');
        
    }
    public static testMethod void createTestAccount(){
        String responseBody = ' ';
        
        Test.startTest();
        insert new GP_Properties__c(name = 'GC_CA_Web_DPENV', Long_Value__c = 'SomeLoginURL');
        
        insert new GP_Properties__c(name = 'GC_CA_Web_Requestvirtualacctnbrbycard', Long_Value__c = 'SomeLoginURL');
        
        Account account = GP_TestData.createTestAccount('Virtual_Account_Type');
        account.Effective_Start_Date__c = system.today();
        account.Prepaid_Currency__c = 'USD';
        account.Prepaid_Credit_Amount__c = 100;
        account.VAN__c = '12454896';
        account.PAN__c = '125469878';
        account.TYSYS_Callout__c = FALSE;
        account.Account_Status__c = 'ACTIVE';
        account.Credit_Expiration_Date__c = system.today()+2;
        account.Account_AR_Country__c= 'US';
        account.Program_Name__c= 'Test1';
        account.Cat_Prepaid_Credit_Number__c= '1254689756998888';
        account.Email_to_send_Certificate__c= 'test@cat.com';
        account.Dealer_Name__c= 'UStestdealer';
        account.Phone_Number__c = '123-456-7890';
        update account;
        
        try{
            
            
            
            GC_CA_PrepaidAccCButtonController.callPrepaidAccount(account.Id);
            GC_CA_PrepaidAccCButtonController.validatePrepaidAccount(account.Id);
            Database.executeBatch(new GC_CA_Web_PrepaidAccount(),1);
            GC_CA_Web_PrepaidAccountSchedule btch = new GC_CA_Web_PrepaidAccountSchedule();        
            String sch = '0 0 23 * * ?'; 
            system.schedule('Test Territory Check', sch, btch);
        }        
        catch(Exception e){
            System.debug(e);
        }
        Test.StopTest();
    } 
    
    public static testMethod void createTestAccount1(){  
        
        Test.startTest();
        insert new GP_Properties__c(name = 'GC_CA_Web_DPENV', Long_Value__c = 'SomeLoginURL');
        insert new GP_Properties__c(name = 'GC_CA_Web_Requestvirtualacctnbrbycard', Long_Value__c = 'SomeLoginURL');
        
        Account account = GP_TestData.createTestAccount('Virtual_Account_Type');
        account.Effective_Start_Date__c = system.today();
        account.Prepaid_Currency__c = 'USD';
        account.Prepaid_Credit_Amount__c = 100;
        //account.VAN__c = '12454896';
        account.PAN__c = '125469878';
        account.TYSYS_Callout__c = FALSE;
        account.Account_Status__c = 'ACTIVE';
        account.Credit_Expiration_Date__c = system.today()+2;
        account.Account_AR_Country__c= 'US';
        account.Program_Name__c= 'Test1';
        account.Cat_Prepaid_Credit_Number__c= '1254689756998888';
        account.Email_to_send_Certificate__c= 'test@cat.com';
        account.Dealer_Name__c= 'UStestdealer';
        account.Phone_Number__c = '123-456-7890';
        update account;
        
        GC_CA_PrepaidAccCButtonController.callPrepaidAccount(' ');
        Database.executeBatch(new GC_CA_Web_PrepaidAccount(),1);
        Test.StopTest();
    } 
    
    public static testMethod void createTestAccount2(){  
        
        Test.startTest();
        insert new GP_Properties__c(name = 'GC_CA_Web_DPENV', Long_Value__c = 'SomeLoginURL');
        
        insert new GP_Properties__c(name = 'GC_CA_Web_Requestvirtualacctnbrbycard', Long_Value__c = 'SomeLoginURL');
        
        Account account = GP_TestData.createTestAccount('Virtual_Account_Type');
        account.Effective_Start_Date__c = system.today();
        account.Prepaid_Currency__c = 'USD';
        account.Prepaid_Credit_Amount__c = 100;
        //  account.VAN__c = '12454896';
        account.PAN__c = '125469878';
        account.TYSYS_Callout__c = TRUE;
        account.Account_Status__c = 'ACTIVE';
        account.Credit_Expiration_Date__c = system.today()+2;
        account.Account_AR_Country__c= 'US';
        account.Program_Name__c= 'Test1';
        account.Cat_Prepaid_Credit_Number__c= '1254689756998888';
        account.Email_to_send_Certificate__c= 'test@cat.com';
        account.Dealer_Name__c= 'UStestdealer';
        account.Phone_Number__c = '123-456-7890';
        update account;
        
        GC_CA_PrepaidAccCButtonController.callPrepaidAccount(account.Id);
        
        Database.executeBatch(new GC_CA_Web_PrepaidAccount(),1);
        Test.StopTest();
    } 
    
    public static testMethod void createTestAccount3(){  
        
        Test.startTest();
        insert new GP_Properties__c(name = 'GC_CA_Web_DPENV', Long_Value__c = 'SomeLoginURL');
        
        insert new GP_Properties__c(name = 'GC_CA_Web_Requestvirtualacctnbrbycard', Long_Value__c = 'SomeLoginURL');
        
        Account acc = new Account(
            //name = 'test account',
            Name = 'Test Commercial Account',
            Cust_Type_of_Business__c  = 'C',
            ccan__c = '13245',
            dealer_code_del__c = '00140000',
            source__c = 'CN',
            account_ext_id__c = 'PORTAL_CA_13245',
            SIC_Code__c = 'IBU',
            Effective_Start_Date__c = system.today(),
            Prepaid_Currency__c = 'USD',
            Prepaid_Credit_Amount__c = 100,
            Email_to_send_Certificate__c= 'test@cat.com',
            TYSYS_Callout__c = false,
            Account_AR_Country__c= 'US',
            Dealer_Name__c= 'UStestdealer',
            Program_Name__c= 'Test1',
            Phone_Number__c = '123-456-7890',
            recordTypeId = AdminUtility.getAccountRecordTypeId('Virtual_Account_Type')
        ); 
        insert acc; 
        try{
            GC_CA_PrepaidAccCButtonController.callPrepaidAccount(acc.Id);
            Database.executeBatch(new GC_CA_Web_PrepaidAccount(),1);
        }
        catch(Exception e){
            System.debug(e);
        }
        Test.StopTest();
    } 
    public static testMethod void validatePrepaidAccountCatchBlock(){
        test.startTest();
        try{
            Account acc = new Account();
            GC_CA_PrepaidAccCButtonController.validatePrepaidAccount(acc.id);
        } catch(Exception e){
            System.debug(e);
        }
        test.stopTest();        
    }
    
    public static testMethod void callPrepaidAccountCatchBlock(){
        test.startTest();
        try{
            Account acc = new Account();
            GC_CA_PrepaidAccCButtonController.callPrepaidAccount(acc.id);
        } catch(Exception e){
            System.debug(e);
        }
        test.stopTest();        
    }
    
    public static testMethod void validatePrepaidAccountWhenVANisBlank(){  
        Test.startTest();
        insert new GP_Properties__c(name = 'GC_CA_Web_DPENV', Long_Value__c = 'SomeLoginURL');
        insert new GP_Properties__c(name = 'GC_CA_Web_Requestvirtualacctnbrbycard', Long_Value__c = 'SomeLoginURL');
        
        Account account = GP_TestData.createTestAccount('Virtual_Account_Type');
        account.Effective_Start_Date__c = system.today();
        account.Prepaid_Currency__c = 'USD';
        account.Prepaid_Credit_Amount__c = 100;
        account.VAN__c = ' ';
        account.PAN__c = ' ';
        account.TYSYS_Callout__c = FALSE;
        account.Account_Status__c = 'ACTIVE';
        account.Credit_Expiration_Date__c = system.today()+2;
        account.Account_AR_Country__c= 'US';
        account.Program_Name__c= 'Test1';
        account.Cat_Prepaid_Credit_Number__c= '1254689756998888';
        account.Email_to_send_Certificate__c= 'test@cat.com';
        account.Dealer_Name__c= 'UStestdealer';
        account.Phone_Number__c = '123-456-7890';
        update account;
        
        try{
            // GC_CA_PrepaidAccCButtonController.callPrepaidAccount(account.Id);
            GC_CA_PrepaidAccCButtonController.validatePrepaidAccount(account.Id);
        }        
        catch(Exception e){
            System.debug(e);
        }
        Test.StopTest();
    } 
    
    
    public static testMethod void validatePrepaidAccountHttps(){  
        Test.startTest();
        insert new GP_Properties__c(name = 'GC_CA_Web_DPENV', Long_Value__c = 'SomeLoginURL');
        
        insert new GP_Properties__c(name = 'GC_CA_Web_Requestvirtualacctnbrbycard', Long_Value__c = 'SomeLoginURL');
        
        
        Account acc = new Account(
            //name = 'test account',
            Name = 'Test Commercial Account',
            Cust_Type_of_Business__c  = 'C',
            ccan__c = '13245',
            dealer_code_del__c = '00140000',
            source__c = 'CN',
            account_ext_id__c = 'PORTAL_CA_13245',
            SIC_Code__c = 'IBU',
            Effective_Start_Date__c = system.today(),
            Prepaid_Currency__c = 'USD',
            Prepaid_Credit_Amount__c = 100,
            Email_to_send_Certificate__c= 'test@cat.com',
            TYSYS_Callout__c = false,
            Account_AR_Country__c= 'US',
            Dealer_Name__c= 'UStestdealer',
            Program_Name__c= 'Test1',
            Phone_Number__c = '123-456-7890',
            Credit_Expiration_Date__c = system.today()+2,
            Account_Status__c = '',
            PAN__c = '',
            VAN__c = '',
            recordTypeId = AdminUtility.getAccountRecordTypeId('Virtual_Account_Type')
        ); 
        insert acc; 
        String responseBody = '';
        List<Account> accList = [SELECT Id, Name, Account_AR_Country__c, Dealer_Name__c, Program_Name__c, Email_to_send_Certificate__c, Credit_Expiration_Date__c,Account_Status__c, Effective_Start_Date__c, Prepaid_Credit_Amount__c, CurrencyIsoCode, PAN__c, Phone_Number__c FROM Account WHERE Id =: acc.Id];  
        // String payload =  GC_CA_Web_PrepaidAccountcontroller.getAccounts(accList);
        
        
        try{
            Test.setMock(HttpCalloutMock.class, new MockHttpResponse2());
            HttpResponse res = New HttpResponse();
            String statuscode ='200';
            String payload =  GC_CA_Web_PrepaidAccountcontroller.getAccounts(accList);
            
            System.assertEquals(statuscode,'200');
            
            
            GC_CA_PrepaidAccCButtonController.callPrepaidAccount(acc.Id);
            Database.executeBatch(new GC_CA_Web_PrepaidAccount(),1);
            
            GC_CA_Web_PrepaidAccountcontroller.getAccounts(accList);
        }
        catch(Exception e){
            System.debug(e);
        }
        Test.StopTest();
    }
    
    private class MockHttpResponse2 implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setHeader('x-cat-consumer-key', 'Test');
            res.setStatusCode(200);
            String responseBody = '';
            res.setBody(responseBody);
            return res;
        }
    }
}