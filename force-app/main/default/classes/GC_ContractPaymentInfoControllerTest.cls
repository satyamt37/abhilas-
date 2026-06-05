/*
<!--
- @author  Perficient
- @date    20 April 2022
- @group 
-
- @description
- This is test class for GC_ContractPaymentInfoController
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 20 April 2022    Perficient (Leo Andrie)               Initial Creation 
-->
*/

@isTest
public class GC_ContractPaymentInfoControllerTest {
    @TestSetup
    static void setupTestData(){
      
        TA_Country__c unitedStatesSettings = new TA_Country__c(
            Name = 'US',
        	Country_Code__c ='US',
        	GP_Currency_Code__c ='USD'
        );
        insert unitedStatesSettings;
        
        TA_Country__c caSettings = new TA_Country__c(
            Name = 'CA',
        	Country_Code__c ='CA',
        	GP_Currency_Code__c ='CAD'
        );
        insert caSettings;
        
         Account acct = new Account(
            Name = 'Test Portal Account',
            recordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
            Cust_Type_of_Business__c  = 'C',
            ccan__c = '13245',
            dealer_code_del__c = '00140000',
            source__c = 'CA',
            Account_Country__c = 'CA'
        );
        insert acct;
        
        Account usAcc = new Account(
            Name = 'Test Portal Account',
            //recordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
            Cust_Type_of_Business__c  = 'C',
            ccan__c = '13245',
            dealer_code_del__c = '00140000',
            source__c = 'US',
            Account_Country__c = 'US'
        );
        insert usAcc;
        
         Account caAcc = new Account(
            Name = 'Test Portal Account',
            //recordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
            Cust_Type_of_Business__c  = 'C',
            ccan__c = '13245',
            dealer_code_del__c = '00140000',
            source__c = 'CA',
            Account_Country__c = 'CA'
        );
        insert caAcc;
        
        
        Contact contact = new Contact(
            AccountId = acct.Id,
            FirstName = 'Test', 
            LastName = 'Contact',
            Email = 'testemail@cat.com',
            Reason_for_No_Email__c ='Does not have email address',
            Reason_for_No_Mobile_Number__c ='Does not have mobile number.',
            Contact_Type__c ='Customer',
            Country_of_Residence__c ='United States',
            Contact_Source__c ='Online'      
        );
        insert contact;
        
        Contract_c__c cmfContract = new Contract_c__c(
            Account__c = usAcc.Id,
            Name = '001-test-000',
            //Source__c = 'US',
            Branch__c = '11 Nashville',
            HOV_Invoices__c = '12345,678910',
            //Country_Code__c = 'US',
            SHARING_CMF__c = true,
            Payment_Method__c = 'US001 JPMC USD LOCKBOX',
            Product_Name__c = 'CFAL.OL.FXD'
        );
        insert cmfContract; 
        
        Contract_c__c cmfContractTwo = new Contract_c__c(
            Account__c = usAcc.Id,
            Name = '001-test-000',
            Branch__c = '11 Nashville',
            HOV_Invoices__c = '12345,678910',
            SHARING_CMF__c = true,
            //Payment_Method__c = 'US001 JPMC USD LOCKBOX',
            Product_Name__c = 'CFAL.OL.FXD'
        );
        insert cmfContractTwo; 
        
        Contract_c__c cpfContract = new Contract_c__c(
            Account__c = usAcc.Id,
            Name = '001-test-000',
            //Source__c = 'US',
            Branch__c = '11 Nashville',
            HOV_Invoices__c = '12345,678910',
            //Country_Code__c = 'US',
            SHARING_CPF__c = true,
            Payment_Method__c = 'US001 JPMC EURO WIRE',
            Product_Name__c = 'CFAL.OL.FXD'
        );
        insert cpfContract;
        
        Contract_c__c cpfContractTwo = new Contract_c__c(
            Account__c = usAcc.Id,
            Name = '001-test-000',
            Branch__c = '11 Nashville',
            HOV_Invoices__c = '12345,678910',
            SHARING_CPF__c = true,
            //Payment_Method__c = 'US001 JPMC USD LOCKBOX',
            Product_Name__c = 'CFAL.OL.FXD'
        );
        insert cpfContractTwo;
        
        Contract_c__c leaseContract = new Contract_c__c(
            Account__c = usAcc.Id,
            Name = '001-test-000',
            Branch__c = '11 Nashville',
            HOV_Invoices__c = '12345,678910',
            //SHARING_CPF__c = true,
            Payment_Method__c = 'US001 JPMC USD LOCKBOX',
            Product_Name__c = 'CFAL.OL.FXD'
        );
        insert leaseContract;
        
        Contract_c__c caContract = new Contract_c__c(
            Account__c = caAcc.Id,
            Name = '001-test-000',
            Branch__c = '11 Nashville',
            HOV_Invoices__c = '12345,678910',
            //SHARING_CPF__c = true,
            Payment_Method__c = 'CA104 TD BK CAD LOCKBOX',
            Product_Name__c = 'CFAL.OL.FXD'
        );
        insert caContract;
        
        String username = 'a' + Math.random() + '@example.com';
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        User user = new User(
            ContactId = contact.Id,
            Username = username,
            Email = 'bob1@example.com',
            FederationIdentifier = username,
            FirstName = 'bob',
            LastName = 'example',
            Alias = 'Bob',
            CommunityNickname = username,
            ProfileID = profileId,
            PortalRole = 'Manager',
            LocaleSidKey = 'en_CA',
            LanguageLocaleKey = 'en_CA',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            Portal_Country__c = 'CA',
            Portal_Locale__c = 'en_CA',
            FPD_Division__c = 'Support',
            FPD_Office__c = 'Support',
            Business_Division__c = 'Support',
            Country__c = 'CA'
        );
        insert user; 
        
    }
        
    static testMethod void getPaymentInstructionsTestTwo() {
       
        List<GC_WireInstruction_Mapping__mdt> wireInstructions = [Select Id, CPF__c, CMF__c, Product_Name__c, Contract_Type__c, Payment_Method__c From GC_WireInstruction_Mapping__mdt];
        List<User> userList = [SELECT ID FROM User WHERE Email = 'bob1@example.com'];
        List<Contract_c__c> contractList = [SELECT ID, Name FROM Contract_c__c];
        
        User thisUser = [SELECT Id, FirstName FROM User WHERE Id = :UserInfo.getUserId()];
        thisUser.Portal_Locale__c = 'en_US';
        thisUser.Portal_Country__c = 'US';
        thisUser.Country__c = 'US';
        update thisUser;
        
        Test.startTest();
        System.runAs(thisUser) {
            List<GC_ContractPaymentInfoController.PaymentInfoWrapper> result = GC_ContractPaymentInfoController.getPaymentInstructions(contractList[0].Id, 'Make a Payment');
            List<GC_ContractPaymentInfoController.PaymentInfoWrapper> result1 = GC_ContractPaymentInfoController.getPaymentInstructions(contractList[1].Id, 'Make a Payment');    
            List<GC_ContractPaymentInfoController.PaymentInfoWrapper> result2 = GC_ContractPaymentInfoController.getPaymentInstructions(contractList[2].Id, 'Make a Payment');    
            List<GC_ContractPaymentInfoController.PaymentInfoWrapper> result3 = GC_ContractPaymentInfoController.getPaymentInstructions(contractList[3].Id, 'Make a Payment');            
            List<GC_ContractPaymentInfoController.PaymentInfoWrapper> result4 = GC_ContractPaymentInfoController.getPaymentInstructions(contractList[4].Id, 'Make a Payment');            
            System.assert(result!=null);
         	System.assert(result1!=null);
            System.assert(result2!=null);
            System.assert(result3!=null);
            System.assert(result4!=null);
        }
        Test.stopTest();
    }
    
    static testMethod void getPaymentInstructionsTestOne() {
        List<GC_WireInstruction_Mapping__mdt> wireInstructions = [Select Id, CPF__c, CMF__c, Product_Name__c, Contract_Type__c, Payment_Method__c From GC_WireInstruction_Mapping__mdt];
        List<User> userList = [SELECT ID FROM User WHERE Email = 'bob1@example.com'];
        List<Contract_c__c> contractList = [SELECT ID, Name FROM Contract_c__c];
        User thisUser = [SELECT Id, FirstName FROM User WHERE Id = :UserInfo.getUserId()];
        thisUser.Portal_Locale__c = 'en_CA';
        thisUser.Portal_Country__c = 'CA';
        thisUser.Country__c = 'CA';
        update thisUser;
        
        Test.startTest();
        System.runAs(thisUser) {
        	List<GC_ContractPaymentInfoController.PaymentInfoWrapper> result = GC_ContractPaymentInfoController.getPaymentInstructions(contractList[5].Id, 'Invoice');   
        	List<GC_ContractPaymentInfoController.PaymentInfoWrapper> result1 = GC_ContractPaymentInfoController.getPaymentInstructions(contractList[4].Id, 'Invoice');   
        	System.assert(result!=null);
         	System.assert(result1!=null);
        }
        Test.stopTest();
    }
    
    static testMethod void getPaymentInstructionsTestThree() {
        List<GC_WireInstruction_Mapping__mdt> wireInstructions = [Select Id, CPF__c, CMF__c, Product_Name__c, Contract_Type__c, Payment_Method__c From GC_WireInstruction_Mapping__mdt];
        List<User> userList = [SELECT ID FROM User WHERE Email = 'bob1@example.com'];
        
        List<Contract_c__c> contractList = [SELECT ID, Name FROM Contract_c__c];
        User thisUser = [SELECT Id, FirstName FROM User WHERE Id = :UserInfo.getUserId()];
        thisUser.Portal_Locale__c = 'en_CA';
        thisUser.Portal_Country__c = 'CA';
        thisUser.Country__c = 'CA';
        update thisUser;
        
        Test.startTest();
        System.runAs(thisUser) {
        	List<GC_ContractPaymentInfoController.PaymentInfoWrapper> result = GC_ContractPaymentInfoController.getPaymentInstructions(contractList[5].Id, 'Payment Option');   
        	System.assert(result!=null);
        }
        Test.stopTest();
    }
    
    static testMethod void getPaymentInstructionsTestFour() {
        List<GC_WireInstruction_Mapping__mdt> wireInstructions = [Select Id, CPF__c, CMF__c, Product_Name__c, Contract_Type__c, Payment_Method__c From GC_WireInstruction_Mapping__mdt];
        List<User> userList = [SELECT ID FROM User WHERE Email = 'bob1@example.com'];
        
        List<Contract_c__c> contractList = [SELECT ID, Name FROM Contract_c__c];
        User thisUser = [SELECT Id, FirstName FROM User WHERE Id = :UserInfo.getUserId()];
        thisUser.Portal_Locale__c = 'en_CA';
        thisUser.Portal_Country__c = 'CA';
        thisUser.Country__c = 'CA';
        update thisUser;
        
        Test.startTest();
        System.runAs(thisUser) {
        	List<GC_ContractPaymentInfoController.PaymentInfoWrapper> result = GC_ContractPaymentInfoController.getPaymentInstructions(contractList[5].Id, '');   
        	System.assert(result!=null);
        }
        Test.stopTest();
    }
    
}