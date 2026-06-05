@isTest
public class CVA_RegisterCVABatchTest {
    public static Map<String, String> testResultMap = new Map<String, String>();
    @TestSetup
    private static void setup(){
        Database.DMLOptions dml = new Database.DMLOptions();
		dml.DuplicateRuleHeader.AllowSave = true;
                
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
        acct.Dealer_Code_del__c = '9000';
        acct.Repossession__c = false;
        acct.Customer_Division__c = 'Corporate Account';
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
        contr.CVA_Booking_Date__c = system.Today();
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
        asstList.add(asst1);
        /*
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
        asstList.add(asst2);
        
        Asset__c asst3 = new Asset__c(); 
        asst3.name = 'missingFieldsShouldFail_asst';
        asst3.SerialNumber__c = 'JKL33333';
        asst3.Product_Group__c = 'BCP Core';
        asst3.source__c = 'US_CFSC_OU';
        asst3.Effective_Date__c = Date.TODAY();
        asst3.RecordTypeId = aftermarketTypeId;
		asst3.CVA_Registration_ID__c = '';
		asst3.Convert_to_Managed__c = FALSE;        
        asst3.Disposition_Date__c = null;
        asst3.Expected_Termination_Date__c = null;
        asst3.CVA_Starting_Hours__c = null;
        asst3.Contract_Number__c = contr.Id;
        asstList.add(asst3);
        */
        Database.insert(asstList, dml);
        // end Assets
    }
    
    
    @isTest 
    static void successCVAReg_ShouldSetID(){
        Map<String, Boolean> inputMap = new Map<String, Boolean>();
        testResultMap = new Map<String, String>();
        inputMap.put('authTokenCall', TRUE);
        inputMap.put('createCVACall', TRUE);
        CVA_RegisterCVAController_TestMock mock = new CVA_RegisterCVAController_TestMock(inputMap);
        Test.setMock(HttpCalloutMock.class, mock);
        List<Asset__c> asstListBefore = [SELECT Id FROM Asset__c WHERE name = 'cvaIDShouldBecomeId_asst' LIMIT 1];
        Test.startTest();
        Database.executeBatch(new CVA_RegisterCVABatch());
        Test.stopTest();
        List<Asset__c> asstListAfter = [SELECT Id, CVA_Registration_ID__c FROM Asset__c WHERE name = 'cvaIDShouldBecomeId_asst' LIMIT 1];
        String expected = '36cfcdfd-4df7-4569-a360-327faf4bcbe5'; // real cva id format
        Assert.areEqual(expected, asstListAfter[0].CVA_Registration_ID__c, 'ID should match');
    }
    
   
    
    @isTest 
    static void regr_ShouldFailFieldValidation(){
        Map<String, Boolean> inputMap = new Map<String, Boolean>();
        testResultMap = new Map<String, String>();
        List<Asset__c> assts = [SELECT Id FROM Asset__c];
        for(Asset__c asst : assts){
            asst.name = 'missingFieldsShouldFail_asst';
            asst.Expected_Termination_Date__c = null;
        }
        Database.DMLOptions dml = new Database.DMLOptions();
		dml.DuplicateRuleHeader.AllowSave = true;
        Database.update(assts, dml);
        inputMap.put('authTokenCall', TRUE);
        inputMap.put('createCVACall', FALSE);
        CVA_RegisterCVAController_TestMock mock = new CVA_RegisterCVAController_TestMock(inputMap);
        Test.setMock(HttpCalloutMock.class, mock);
        List<Asset__c> asstListBefore = [SELECT Id FROM Asset__c WHERE name = 'missingFieldsShouldFail_asst' LIMIT 1];
        Test.startTest();
			Database.executeBatch(new CVA_RegisterCVABatch());       
        Test.stopTest();
        List<Asset__c> asstListAfter = [SELECT Id, CVA_Registration_ID__c FROM Asset__c WHERE name = 'missingFieldsShouldFail_asst' LIMIT 1];
        String expected = Label.CVA_Registration_Failed;
        Assert.areEqual(expected, testResultMap.get('resultTitle'), 'Error msg should match');
    }
    
    @isTest 
    static void existingCVA_ShouldBeExcludedFromBatch(){
        Map<String, Boolean> inputMap = new Map<String, Boolean>();
        testResultMap = new Map<String, String>();
        List<Asset__c> assts = [SELECT Id FROM Asset__c];
        for(Asset__c asst : assts){
            asst.name = 'existingCvaShouldFail_asst';
            asst.CVA_Registration_ID__c = '8675309';
        }
        Database.DMLOptions dml = new Database.DMLOptions();
		dml.DuplicateRuleHeader.AllowSave = true;
        Database.update(assts, dml);
        inputMap.put('authTokenCall', TRUE);
        inputMap.put('createCVACall', FALSE);
        CVA_RegisterCVAController_TestMock mock = new CVA_RegisterCVAController_TestMock(inputMap);
        Test.setMock(HttpCalloutMock.class, mock);
        Test.startTest();
		Database.executeBatch(new CVA_RegisterCVABatch());
        Test.stopTest();
        String expected; 
        Assert.areEqual(expected, testResultMap.get('resultTitle'), 'Should be null as batch should not get executed');
    }
    
    @IsTest
    static void scheduledBatchTest(){
        Test.startTest();
        CVA_RegisterCVABatchSchedule scheduler = new CVA_RegisterCVABatchSchedule();
        String sch = '0 48 * * * ?';
        String jobid =  System.schedule('Register CVA Batch',sch,scheduler);
        CronTrigger ct = [select id,CronExpression from CronTrigger where id =:jobid];
        Assert.areEqual(sch,ct.CronExpression);
        Test.stopTest();
    }
    
    @IsTest
    static void scheduledBatchTest2(){
        Test.startTest();
        CVA_RegisterCVABatch scheduler = new CVA_RegisterCVABatch();
        String sch = '0 48 * * * ?';
        String jobid =  System.schedule('Register CVA Batch',sch,scheduler);
        CronTrigger ct = [select id,CronExpression from CronTrigger where id =:jobid];
        Assert.areEqual(sch,ct.CronExpression);
        Test.stopTest();
    }

  /*  @isTest
    static void testWrapperConstructors(){
        CVA_RegisterCVAController.ErrorArrType type1 			= new CVA_RegisterCVAController.ErrorArrType();
        CVA_RegisterCVAController.CatQualificationStatus type2 	= new CVA_RegisterCVAController.CatQualificationStatus();
        CVA_RegisterCVAController.ConnectivityDetails type3 	= new CVA_RegisterCVAController.ConnectivityDetails();
        CVA_RegisterCVAController.AuditDetails type4			= new CVA_RegisterCVAController.AuditDetails();
        CVA_RegisterCVAController.WarningArrType type5 			= new CVA_RegisterCVAController.WarningArrType();
        CVA_RegisterCVAController.Agreement type6 				= new CVA_RegisterCVAController.Agreement();
        CVA_RegisterCVAController.cvaRegResponseWrapper type7 	= new CVA_RegisterCVAController.cvaRegResponseWrapper();
        CVA_RegisterCVAController.CvaRegReqWrapper type8 		= new CVA_RegisterCVAController.CvaRegReqWrapper();
    }*/

}