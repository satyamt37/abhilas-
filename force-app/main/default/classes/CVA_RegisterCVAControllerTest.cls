@isTest
public class CVA_RegisterCVAControllerTest {
    public static Boolean testUpdateFail = false;
    
    @TestSetup
    private static void setup(){
        Database.DMLOptions dml = new Database.DMLOptions();
		dml.DuplicateRuleHeader.AllowSave = true;

        Schema.DescribeFieldResult fr = Asset__c.Additional_Asset_Description__c.getDescribe();
        String addnAsstDesc;
        for(Schema.PicklistEntry pe : fr.getPicklistValues()){
            if(addnAsstDesc == null){
                addnAsstDesc = pe.getValue();
                break;
            }
        }
                
        Map<String,Schema.RecordTypeInfo> recordTypes = new Map<String,Schema.RecordTypeInfo>();
        recordTypes = Asset__c.sObjectType.getDescribe().getRecordTypeInfosByName();
        Id aftermarketTypeId = recordTypes.get('Aftermarket').getRecordTypeId();
        
        // Set up Customer Accounts
        Account acct = new Account();
        List<Account> acctList = new List<Account>();
        
        acct = new Account();
        acct.Name = 'TestAcctCustomer1';
        acctList.add(acct);
        Database.insert(acctList, dml);
        // end Customer Accounts
        
        // Set up Dealer Accounts
        acctList = new List<Account>();
        
        acct = new Account();
        acct.Name = 'TestAcctDealer1';
        acct.RecordTypeId = UtilityCRMService.getRecordTypeBySobjAndDevName('Account', 'Dealer_Account_Type').Id;
        acct.Dealer_Code_del__c = '00XX110000';
        acct.Repossession__c = false;
        acct.Legal__c = false;
        acctList.add(acct);
        Database.insert(acctList, dml);
        // end Dealer Accounts
        
        // Set up Contracts
        Contract_c__c contr;
        List<Contract_c__c> contrList = new List<Contract_c__c>();
        
        contr = new Contract_c__c();
        Account cAcct = [SELECT id FROM Account WHERE name ='TestAcctCustomer1' LIMIT 1];
        Account dAcct = [SELECT id FROM Account WHERE name ='TestAcctDealer1' LIMIT 1];
        contr.Account__c = cAcct.Id;
        contr.Dealer_Name__c = dAcct.Id;
        contr.Reportable_Collection_Status__c = 'Current';
        contrList.add(contr);
        Database.insert(contrList, dml);
        // end Contracts
        
        // Set up Assets
        Asset__c asst;
        List<Asset__c> asstList = new List<Asset__c>();
        
        Asset__c asst1 = new Asset__c();
        asst1.name = 'cvaIDShouldBecomeId_asst';
        asst1.SerialNumber__c = 'JKL11111';
        asst1.source__c = 'US_CFSC_OU';
        asst1.Product_Group__c = 'BCP Core';
        asst1.RecordTypeId = aftermarketTypeId;
		asst1.CVA_Registration_ID__c = '';
        asst1.Convert_to_Managed__c = FALSE;        
        asst1.Disposition_Date__c = null;
        asst1.Effective_Date__c = Date.TODAY();
        asst1.Expected_Termination_Date__c = Date.TODAY() + 365;
		asst1.CVA_Starting_Hours__c = 0;       
        asst1.Contract_Number__c = contr.Id;
        asst1.Make__c = 'Caterpillar';
        asst1.Model__c = '289D3';
        asst1.CVA_CFAS_Contract_Number__c = '8675309';
        asst1.CVA_Branch__c = 'Testing';
        asst1.CVA_Customer_Equipment_Name__c = 'Really Big Backhoe';
        asst1.CVA_Customer_Equipment_Number__c = '24601';
        asst1.CVA_Hours__c = 1248.00;
        asst1.Additional_Asset_Description__c = addnAsstDesc;
        asstList.add(asst1);
        
        Asset__c asst2 = new Asset__c(); 
        asst2.name = 'existingCvaShouldFail_asst';
        asst2.SerialNumber__c = 'JKL22222';
        asst2.source__c = 'US_CFSC_OU';
        asst2.Product_Group__c = 'BCP Core';
        asst2.RecordTypeId = aftermarketTypeId;
		asst2.CVA_Registration_ID__c = '8675309';
		asst2.Convert_to_Managed__c = FALSE;        
        asst2.Disposition_Date__c = null;
        asst2.Effective_Date__c = Date.TODAY();
        asst2.Expected_Termination_Date__c = Date.TODAY() + 365;
		asst2.CVA_Starting_Hours__c = 0;       
        asst2.Contract_Number__c = contr.Id;
        asst2.Make__c = 'Caterpillar';
        asst2.Model__c = '289D3';
        asst2.CVA_CFAS_Contract_Number__c = '8675309';
        asst2.CVA_Branch__c = 'Testing';
        asst2.CVA_Customer_Equipment_Name__c = 'Really Big Backhoe';
        asst2.CVA_Customer_Equipment_Number__c = '24601';
        asst2.CVA_Hours__c = 1248.00;
        asst2.Additional_Asset_Description__c = addnAsstDesc;
        asstList.add(asst2);
        
        Asset__c asst3 = new Asset__c(); 
        asst3.name = 'missingFieldsShouldFail_asst';
        asst3.SerialNumber__c = 'JKL33333';
        asst3.Product_Group__c = 'BCP Core';
        asst3.source__c = 'US_CFSC_OU';
        asst3.RecordTypeId = aftermarketTypeId;
		asst3.CVA_Registration_ID__c = '';
		asst3.Convert_to_Managed__c = FALSE;        
        asst3.Disposition_Date__c = null;
        asst3.Expected_Termination_Date__c = null;
        asst3.CVA_Starting_Hours__c = null;       
        asst3.Contract_Number__c = contr.Id;
        asst3.Make__c = 'Caterpillar';
        asst3.Model__c = '289D3';
        asst3.CVA_CFAS_Contract_Number__c = '8675309';
        asst3.CVA_Branch__c = 'Testing';
        asst3.CVA_Customer_Equipment_Name__c = 'Really Big Backhoe';
        asst3.CVA_Customer_Equipment_Number__c = '24601';
        asst3.CVA_Hours__c = 1248.00;
        asst3.Additional_Asset_Description__c = addnAsstDesc;
        asstList.add(asst3);
        
        Database.insert(asstList, dml);
        // end Assets
    }
    
    
    @isTest 
    static void successCVAReg_ShouldSetID(){
        testUpdateFail = true; // for added coverage
        Map<String, Boolean> inputMap = new Map<String, Boolean>();
        inputMap.put('authTokenCall', TRUE);
        inputMap.put('createCVACall', TRUE);
        inputMap.put('throwCalloutException', FALSE);
        inputMap.put('throwGeneralException', FALSE);
        CVA_RegisterCVAController_TestMock mock = new CVA_RegisterCVAController_TestMock(inputMap);
        Test.setMock(HttpCalloutMock.class, mock);
        
        List<Asset__c> asstListBefore = [SELECT Id FROM Asset__c WHERE name = 'cvaIDShouldBecomeId_asst' LIMIT 1];
        Test.startTest();
        Map<String, String> resultMap = CVA_RegisterCVAController.handleRegisterCVA(asstListBefore[0].Id);
        Test.stopTest();
        List<Asset__c> asstListAfter = [SELECT Id, CVA_Registration_ID__c FROM Asset__c WHERE name = 'cvaIDShouldBecomeId_asst' LIMIT 1];
        String expected = '36cfcdfd-4df7-4569-a360-327faf4bcbe5'; // real cva id format
        Assert.areEqual(expected, asstListAfter[0].CVA_Registration_ID__c, 'ID should match');
    }
    
    @isTest 
    static void existingCVA_ShouldFailWithError(){
        Map<String, Boolean> inputMap = new Map<String, Boolean>();
        inputMap.put('authTokenCall', TRUE);
        inputMap.put('createCVACall', FALSE);
        inputMap.put('throwCalloutException', FALSE);
        inputMap.put('throwGeneralException', FALSE);
        CVA_RegisterCVAController_TestMock mock = new CVA_RegisterCVAController_TestMock(inputMap);
        Test.setMock(HttpCalloutMock.class, mock);
        
        List<Asset__c> asstListBefore = [SELECT Id FROM Asset__c WHERE name = 'existingCvaShouldFail_asst' LIMIT 1];
        Test.startTest();
        Map<String, String> resultMap = CVA_RegisterCVAController.handleRegisterCVA(asstListBefore[0].Id);
        Test.stopTest();
        List<Asset__c> asstListAfter = [SELECT Id, CVA_Registration_ID__c FROM Asset__c WHERE name = 'existingCvaShouldFail_asst' LIMIT 1];
        String expected = Label.CVA_Registration_Failed;
        Assert.areEqual(expected, resultMap.get('resultTitle'), 'Error msg should match');
    }
    
    @isTest 
    static void regr_ShouldFailFieldValidation(){
        Map<String, Boolean> inputMap = new Map<String, Boolean>();
        inputMap.put('authTokenCall', TRUE);
        inputMap.put('createCVACall', FALSE);
        inputMap.put('throwCalloutException', FALSE);
        inputMap.put('throwGeneralException', FALSE);
        CVA_RegisterCVAController_TestMock mock = new CVA_RegisterCVAController_TestMock(inputMap);
        Test.setMock(HttpCalloutMock.class, mock);
        
        List<Asset__c> asstListBefore = [SELECT Id FROM Asset__c WHERE name = 'missingFieldsShouldFail_asst' LIMIT 1];
        Test.startTest();
        Map<String, String> resultMap = CVA_RegisterCVAController.handleRegisterCVA(asstListBefore[0].Id);
        Test.stopTest();
        List<Asset__c> asstListAfter = [SELECT Id, CVA_Registration_ID__c FROM Asset__c WHERE name = 'missingFieldsShouldFail_asst' LIMIT 1];
        String expected = Label.CVA_Registration_Failed;
        Assert.areEqual(expected, resultMap.get('resultTitle'), 'Error msg should match');
    }
    
    @isTest 
    static void regr_ShouldFailWithNullId(){
        Map<String, Boolean> inputMap = new Map<String, Boolean>();
        inputMap.put('authTokenCall', FALSE);
        inputMap.put('createCVACall', FALSE);
        inputMap.put('throwCalloutException', FALSE);
        inputMap.put('throwGeneralException', FALSE);
        CVA_RegisterCVAController_TestMock mock = new CVA_RegisterCVAController_TestMock(inputMap);
        Test.setMock(HttpCalloutMock.class, mock);
        Test.startTest();
        Map<String, String> resultMap = CVA_RegisterCVAController.handleRegisterCVA(null);
        Test.stopTest();
        String expected = 'asstID was not provided';
        Assert.areEqual(expected, resultMap.get('resultMsg'), 'Error msg should match');
    }
    
    @isTest 
    static void regr_ShouldFailWithBadId(){
        Map<String, Boolean> inputMap = new Map<String, Boolean>();
        inputMap.put('authTokenCall', FALSE);
        inputMap.put('createCVACall', FALSE);
        inputMap.put('throwCalloutException', FALSE);
        inputMap.put('throwGeneralException', FALSE);
        List<Asset__c> asstListBefore = [SELECT Id FROM Asset__c WHERE name = 'missingFieldsShouldFail_asst' LIMIT 1];
        String badAsstId = String.valueOf(asstListBefore[0].Id).replaceFirst('a0d', '001');
        CVA_RegisterCVAController_TestMock mock = new CVA_RegisterCVAController_TestMock(inputMap);
        Test.setMock(HttpCalloutMock.class, mock);
        Test.startTest();
        Map<String, String> resultMap = CVA_RegisterCVAController.handleRegisterCVA(badAsstId);
        Test.stopTest();
        String expected = 'please provide a valid asstID';
        Assert.areEqual(expected, resultMap.get('resultMsg'), 'Error msg should match');
    }
    
    @isTest 
    static void regr_ShouldFailWithBadId2(){
        Map<String, Boolean> inputMap = new Map<String, Boolean>();
        inputMap.put('authTokenCall', FALSE);
        inputMap.put('createCVACall', FALSE);
        inputMap.put('throwCalloutException', FALSE);
        inputMap.put('throwGeneralException', FALSE);
        List<Asset__c> asstListBefore = [SELECT Id FROM Asset__c WHERE name = 'missingFieldsShouldFail_asst' LIMIT 1];
        String badAsstId = String.valueOf(asstListBefore[0].Id).replaceFirst('a0d', '001');
        CVA_RegisterCVAController_TestMock mock = new CVA_RegisterCVAController_TestMock(inputMap);
        Test.setMock(HttpCalloutMock.class, mock);
        Test.startTest();
        Map<String, String> resultMap = CVA_RegisterCVAController.makeCVARegistrationCall(new List<Id>{badAsstId});
        Test.stopTest();
        String expected = 'please provide a valid asstID';
        Assert.areEqual(expected, resultMap.get('resultMsg'), 'Error msg should match');
    }
    
    @isTest 
    static void regr_ShouldFailWithCalloutException(){
        Map<String, Boolean> inputMap = new Map<String, Boolean>();
        inputMap.put('authTokenCall', FALSE);
        inputMap.put('createCVACall', FALSE);
        inputMap.put('throwCalloutException', TRUE);
        inputMap.put('throwGeneralException', FALSE);
        CVA_RegisterCVAController_TestMock mock = new CVA_RegisterCVAController_TestMock(inputMap);
        Test.setMock(HttpCalloutMock.class, mock);
        List<Asset__c> asstListBefore = [SELECT Id FROM Asset__c WHERE name = 'cvaIDShouldBecomeId_asst' LIMIT 1];
        Test.startTest();
        Map<String, String> resultMap = CVA_RegisterCVAController.handleRegisterCVA(asstListBefore[0].Id);
        Test.stopTest();
        Assert.areEqual('failure', resultMap.get('resultStatus'));
    }
    
    @isTest 
    static void regr_ShouldFailWithGeneralException(){
        Map<String, Boolean> inputMap = new Map<String, Boolean>();
        inputMap.put('authTokenCall', FALSE);
        inputMap.put('createCVACall', FALSE);
        inputMap.put('throwCalloutException', FALSE);
        inputMap.put('throwGeneralException', TRUE);
        CVA_RegisterCVAController_TestMock mock = new CVA_RegisterCVAController_TestMock(inputMap);
        Test.setMock(HttpCalloutMock.class, mock);
        List<Asset__c> asstListBefore = [SELECT Id FROM Asset__c WHERE name = 'cvaIDShouldBecomeId_asst' LIMIT 1];
        Test.startTest();
        Map<String, String> resultMap = CVA_RegisterCVAController.handleRegisterCVA(asstListBefore[0].Id);
        Test.stopTest();
        Assert.areEqual('failure', resultMap.get('resultStatus'));
    }

    @isTest
    static void testWrapperConstructors(){
        CVA_RegisterCVAController.ErrorArrType type1 			= new CVA_RegisterCVAController.ErrorArrType();
        CVA_RegisterCVAController.CatQualificationStatus type2 	= new CVA_RegisterCVAController.CatQualificationStatus();
        CVA_RegisterCVAController.ConnectivityDetails type3 	= new CVA_RegisterCVAController.ConnectivityDetails();
        CVA_RegisterCVAController.AuditDetails type4			= new CVA_RegisterCVAController.AuditDetails();
        CVA_RegisterCVAController.WarningArrType type5 			= new CVA_RegisterCVAController.WarningArrType();
        CVA_RegisterCVAController.Agreement type6 				= new CVA_RegisterCVAController.Agreement();
        CVA_RegisterCVAController.cvaRegResponseWrapper type7 	= new CVA_RegisterCVAController.cvaRegResponseWrapper();
        CVA_RegisterCVAController.CvaRegReqWrapper type8 		= new CVA_RegisterCVAController.CvaRegReqWrapper();
    }

}