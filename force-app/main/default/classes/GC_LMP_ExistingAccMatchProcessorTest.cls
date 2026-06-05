/*
<!--
- @author : CAT FI Perficient
- @File Name : GC_LMP_ExistingAccMatchProcessorTest.cls
- @date : 25 MAR 2026
- @Last Modified By :  
- @Last Modified On :
- @Modification Log :
-
- @description
- This is test class used for GC_LMP_ExistingAccMatchProcessor
- @log
- =======================================================================================
- Date            Developer                            Description
- =======================================================================================
- 25 MAR 2026     CAT FI Perficient (Sakshi Sayre)     Initial Creation
-->
*/
@isTest
public with sharing class GC_LMP_ExistingAccMatchProcessorTest {
    @TestSetup
    static void setupData() {
        // Create sample Accounts with CCID and Business Entity Id
        Account acc1 = new Account(
            Name = 'Test Account 1',
            RR_CCID__c = '12345',
            Business_Entity_ID__c = 'BE-001',
            AccountNumber = '566363258',
            RR_Loyalty_Account_Status__c = 'Active',
            RecordTypeID = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
            Source__c = 'MX_LTY'
        );
        Account acc2 = new Account(
            Name = 'Test Account 2',
            RR_CCID__c = '67890',
            Business_Entity_ID__c = 'BE-002',
            AccountNumber = '566363258',
            RR_Loyalty_Account_Status__c = 'Active',
            RecordTypeID = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
            Source__c = 'MX_LTY'
        );
        insert new List<Account>{ acc1, acc2 };
            
        // Cat Credit Program
        CPC_Prepaid_Program__c catCreditProgram = new CPC_Prepaid_Program__c(
            Name = 'MX CPC Program',
            Source__c = 'MX_CPC',
            Country__c = 'MX',
            Program_Owner__c = 'Cat Financial',
            Facility_Code__c = 'SB',
            FPD_Legal_Entity__c = 'XYZ',
            Distribution_Expense_Code__c ='Test'
            
        );
        insert catCreditProgram;
            
        // Order
        cpc_Order_Temp__c newOrder1 = new cpc_Order_Temp__c(
                AmountIssued__c = 50000,
                SubmittedDate__c = System.today(),
				Expiration_Date__c = System.today().addDays(2),
                Company_Name__c = 'Company Test 1',
                Order_Status__c = 'Submitted',
                Bundled__c = false,
                Country__c = 'MX',
                First_Name__c = 'First 1',
                Last_Name__c = 'Last 1',
            	RR_CCID__c = '12345',
            	Business_Entity__c = 'BE-001',
                Cat_Credit_Program_ID__c = catCreditProgram.Id
            );
        cpc_Order_Temp__c newOrder2 = new cpc_Order_Temp__c(
                AmountIssued__c = 50000,
                SubmittedDate__c = System.today(),
				Expiration_Date__c = System.today().addDays(2),
                Company_Name__c = 'Company Test 2',
                Order_Status__c = 'Submitted',
                Bundled__c = false,
                Country__c = 'MX',
                First_Name__c = 'First 2',
                Last_Name__c = 'Last 2',
            	RR_CCID__c = '67800',
            	Business_Entity__c = 'BE-002',
                Cat_Credit_Program_ID__c = catCreditProgram.Id
            );
        cpc_Order_Temp__c newOrder3 = new cpc_Order_Temp__c(
                AmountIssued__c = 50000,
                SubmittedDate__c = System.today(),
				Expiration_Date__c = System.today().addDays(2),
                Company_Name__c = 'Company Test 3',
                Order_Status__c = 'Submitted',
                Bundled__c = false,
                Country__c = 'MX',
                First_Name__c = 'First 3',
                Last_Name__c = 'Last 3',
            	RR_CCID__c = '67899',
            	Business_Entity__c = 'BE-000',
                Cat_Credit_Program_ID__c = catCreditProgram.Id
            );
        insert new List<cpc_Order_Temp__c>{ newOrder1, newOrder2, newOrder3 };
    }

    @IsTest
    static void testCcidMatch() {
        // Input wrappers that should match account for CCID
        Map<String, GC_LMP_ExistingAccMatchProcessor.AccountRequest> inputMap = new Map<String, GC_LMP_ExistingAccMatchProcessor.AccountRequest>();
        cpc_Order_Temp__c order = [SELECT Id, RR_CCID__c, Business_Entity__c, Company_Name__c FROM cpc_Order_Temp__c WHERE Company_Name__c = 'Company Test 1' LIMIT 1];
        
        GC_LMP_ExistingAccMatchProcessor.AccountRequest req = new GC_LMP_ExistingAccMatchProcessor.AccountRequest();
        req.ccid = order.RR_CCID__c;
        req.businessEntityId = order.Business_Entity__c;
        
		inputMap.put(order.Id, req);
        
        Map<String, Account> results = GC_LMP_ExistingAccMatchProcessor.getMatchingAccounts(inputMap);

        System.assertEquals(1, results.size(), 'inputs should match accounts');
    }
	/*
    @IsTest
    static void testPartialMatch() {
        // One CCID matches, one does not
        Map<String, String> inputs = new Map<String, String>{
            '12345' => 'BE-001',
            '99999' => 'BE-999'
        };

         Map<GC_LMP_ExistingAccMatchProcessor.AccountRequest, Account> results = GC_LMP_ExistingAccMatchProcessor.getMatchingAccounts(inputs);

        System.assertEquals(1, results.size(), 'Only one input should match');
    }*/

    @IsTest
    static void testBusinessEntityMatch() {
        // Input wrappers that should match account for CCID
		Map<String, GC_LMP_ExistingAccMatchProcessor.AccountRequest> inputMap = new Map<String, GC_LMP_ExistingAccMatchProcessor.AccountRequest>();
        cpc_Order_Temp__c order = [SELECT Id, RR_CCID__c, Business_Entity__c, Company_Name__c FROM cpc_Order_Temp__c WHERE Company_Name__c = 'Company Test 2' LIMIT 1];
                
        GC_LMP_ExistingAccMatchProcessor.AccountRequest req = new GC_LMP_ExistingAccMatchProcessor.AccountRequest();
        req.ccid = '';
        req.businessEntityId = order.Business_Entity__c;
        
        inputMap.put(order.Id, req);
        
        Map<String, Account> results = GC_LMP_ExistingAccMatchProcessor.getMatchingAccounts(inputMap);

        System.assertEquals(1, results.size(), 'inputs should match Account');
    }

    @IsTest
    static void testEmptyInput() {
        // Empty list should return empty results
		Map<String, GC_LMP_ExistingAccMatchProcessor.AccountRequest> inputMap = new Map<String, GC_LMP_ExistingAccMatchProcessor.AccountRequest>();
		cpc_Order_Temp__c order = [SELECT Id, RR_CCID__c, Business_Entity__c, Company_Name__c FROM cpc_Order_Temp__c WHERE Company_Name__c = 'Company Test 3' LIMIT 1];

        GC_LMP_ExistingAccMatchProcessor.AccountRequest req = new GC_LMP_ExistingAccMatchProcessor.AccountRequest();
       	req.ccid = '';
        req.businessEntityId = '';
        inputMap.put(order.Id, req);
        
        Map<String, Account> results = GC_LMP_ExistingAccMatchProcessor.getMatchingAccounts(inputMap);

        System.assertEquals(null, results.get(order.Id), 'Empty input should return empty results');
    }
}