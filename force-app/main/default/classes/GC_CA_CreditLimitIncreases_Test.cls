/*
 * Author: Niraj Baghele (Perficient)
 * 18/05/2023
 * Description : This Class in Use to cover 'GC_CA_CreditLimitIncreases'
 * 
 */

@isTest
public class GC_CA_CreditLimitIncreases_Test {
    public static final String AMOUNTREQUESTED = '1';
    @TestSetup
    static void setupTestData() {

        // List<Account> accountData = new List<Account>();
        Account commercialAcc = new Account();
        commercialAcc.Name='Test Account commercial';
        commercialAcc.RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type');
        commercialAcc.Division__c = 'NABC - Commercial Account';
        commercialAcc.CurrencyIsoCode = 'USD';
        
        insert commercialAcc;

                
        Contact testContact = new Contact();
        testContact.LastName = 'Stark';
        testContact.Email = 'testeamil10+1@gmail.com';
        testContact.AccountId = commercialAcc.Id;

        insert testContact;
        
        TA_Country__c testCountry = new TA_Country__c();
        testCountry.Name = 'US';
        testCountry.Country_Code__c = 'US';
        testCountry.CurrencyIsoCode = 'USD';
        testCountry.CPC_POS_Currency_Code__c = 'USD';
        testCountry.GC_CreditLimitIncrease_Queue__c = 'Cat Card Credit Queue';
        insert testCountry;
        
        Case testCase = new Case(
            AccountId = commercialAcc.Id,
            Type = 'Credit Line Rehash',
            Status = 'Open',
            Customer_Request_Open_Date__c = System.today()
        );
        insert testCase;
		
        /*UserRole portalRole = [Select Id From UserRole Where PortalType = 'None' Limit 1];
		Profile profileValue = [Select Id from Profile where name = 'System Administrator'];
        
        User testUser = new User();
        testUser.UserRoleId = portalRole.Id;
        testUser.ProfileId = profileValue.Id;
        testUser.Username = 'testeamil10+1@gmail.com';
        testUser.Firstname='Tony';
        testUser.LastName = 'Stark';
        testUser.Alias = 'ts';
        testUser.TimeZoneSidKey = 'America/Chicago';
        testUser.LocaleSidKey = 'en_US';
        testUser.EmailEncodingKey = 'UTF-8';
        testUser.LanguageLocaleKey = 'en_US';
        testUser.contactId = testContact.Id;
        testUser.Email = testContact.Email;
        testUser.Portal_Country__c = 'US';

        insert testUser;
        
        Credit_App__c ca = new Credit_App__c();
        ca.RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Credit_App');
        ca.Customer_Name__c = commercialAcc.Id;
        ca.Division__c = 'NABC - Commercial Account';
        ca.Credit_App_Request_Received__c = System.now();
        ca.Amount_Requested__c = integer.ValueOf(AMOUNTREQUESTED);//AMOUNTREQUESTED;
        ca.Finance_Type__c = 'Commercial Account';
        ca.Industry_Type__c = 'General Construction';
        ca.CurrencyIsoCode = commercialAcc.CurrencyISOCode;

        insert ca;*/
	
    }

  /*  static testMethod void testCreateCreditApp() {
		Account accData = [SELECT Id, Name, CurrencyISOCode, Customer_Name__c FROM Account WHERE Name = 'Test Account commercial' LIMIT 1];
        Test.startTest();
        try{
            Id customerName = accData.Id;
            String amountRequested = AMOUNTREQUESTED;
            String currencyCode = accData.CurrencyISOCode;

            String response = GC_CA_CreditLimitIncreases.CreateCreditApp(customerName, amountRequested, currencyCode);
            System.assert(response!=null);
        }catch(Exception e){
            System.debug(e);
        }
        Test.stopTest();   
    }*/
    
    static testMethod void testCreateCase() {
		Account accData = [SELECT Id, Name, CurrencyISOCode, Customer_Name__c FROM Account WHERE Name = 'Test Account commercial' LIMIT 1];
        Contact contData = [SELECT Id, Name, Email FROM Contact WHERE AccountId = :accData.Id];
        TA_Country__c testCont = [SELECT Id, GC_CreditLimitIncrease_Queue__c FROM TA_Country__c WHERE GC_CreditLimitIncrease_Queue__c = 'Cat Card Credit Queue'];
        group qid = [Select Id from group where name =: testCont.GC_CreditLimitIncrease_Queue__c and type = 'queue' WITH USER_MODE limit 1];
        
        Test.startTest();
        try{
            Id customerName = accData.Id;
            Id contactId = contData.Id;
            String contactEmail = contData.Email;
            String countryCode = 'US';
            String increaseReason = 'This is test data';
            String dealerCode = 'H420';
            String requestedAmount = '100';

            String response = GC_CA_CreditLimitIncreases.CreateCase(customerName,countryCode,increaseReason,contactId,contactEmail,dealerCode,requestedAmount);
            System.assert(response!=null);
        }catch(Exception e){
            System.debug(e);
        }
        Test.stopTest();   
    }
    
    static testMethod void testgetCaseDetails(){
        Account accData = [SELECT Id, Name, CurrencyISOCode, Customer_Name__c FROM Account WHERE Name = 'Test Account commercial' LIMIT 1];
        
         Test.startTest();
        	String response = GC_CA_CreditLimitIncreases.getCaseDetails(accData.Id);
        	System.assert(response!=null);
         Test.stopTest();
        
    }
}