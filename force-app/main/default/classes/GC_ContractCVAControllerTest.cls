/*<!--
- @author  CAT FI Perficient
- @date    02 JUN 2022
- @group 
-
- @description
- This is test class used for GC_ContractCVAController 
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 02 JUN 2022     CAT FI Perficient(Prajakta Themdeo)     Initial Creation 
-->*/
@isTest
public class GC_ContractCVAControllerTest {
    
    @testSetUp
    static void setupTestData() {
        Id aftermarketRecordType = Schema.SObjectType.Asset__c.getRecordTypeInfosByName().get('Aftermarket').getRecordTypeId();
        
        Account usAcc = new Account(
            Name = 'Test Portal Account',
            Cust_Type_of_Business__c  = 'C',
            ccan__c = '13245',
            dealer_code_del__c = '00140000',
            source__c = 'US',
            Account_Country__c = 'US'
        );
        insert usAcc;
        
         Contract_c__c contract = new Contract_c__c(
            Account__c = usAcc.Id,
            Name = '001-test-000',
            Branch__c = '11 Nashville',
            HOV_Invoices__c = '12345,678910',
            SHARING_CMF__c = true,
            Payment_Method__c = 'US001 JPMC USD LOCKBOX',
            Product_Name__c = 'CFAL.OL.FXD'
        );
        insert contract; 
        
        Asset__c asset = new Asset__c(
            Name = 'Asset',
            CVA_Status__c = 'Active',
            CVA_Years__c = '24',
            CVA_Hours__c = 2,
            Preventative_Maintenance__c = 'Preventative Maintenance',
            Digital_Services__c = 'Digital Services',
            EPP_Hours__c = 5,
            Contract_Number__c = contract.id,
            SerialNumber__c = '123456'
        );
        insert asset;
        
        Asset__c cvaAsset = new Asset__c(
            Name = 'CVA Asset',
            CVA_Status__c = 'Active',
            //CVA_Years__c = '24',
            CVA_Hours__c = 2,
            Preventative_Maintenance__c = 'Preventative Maintenance',
            Digital_Services__c = 'Digital Services',
            EPP_Hours__c = 5,
            Contract_Number__c = contract.id,
            SerialNumber__c = '123456',
            Model__c = '820JC23',
            RecordTypeId = aftermarketRecordType
        );
        insert cvaAsset;
        
        Preventative_Maintenance__c pm = new Preventative_Maintenance__c(
            Hours__c = 12,
            Interval_Sequence__c = 4,
            Completed__c = 'NO',
            Asset__c = cvaAsset.Id
        );
        insert pm;
      
    }
    
    static testMethod void getAssetsInfoForAdmin() {
         Id aftermarketRecordType = Schema.SObjectType.Asset__c.getRecordTypeInfosByName().get('Aftermarket').getRecordTypeId();
       
        List<Contract_c__c> contractList = [SELECT ID, Name FROM Contract_c__c];
        Asset__c cvaAsset = new Asset__c(
            Name = 'CVA Asset',
            CVA_Status__c = 'Active',
            //CVA_Years__c = '24',
            CVA_Hours__c = 2,
            Preventative_Maintenance__c = 'Preventative Maintenance',
            Digital_Services__c = 'Digital Services',
            EPP_Hours__c = 5,
            Contract_Number__c = contractList[0].id,
            SerialNumber__c = '123456',
            Model__c = '820JC23',
            RecordTypeId = aftermarketRecordType
        );
        insert cvaAsset;
        User thisUser = [SELECT Id, FirstName FROM User WHERE Id = :UserInfo.getUserId()];
        thisUser.Portal_Locale__c = 'en_US';
        thisUser.Portal_Country__c = 'US';
        thisUser.Country__c = 'US';
        update thisUser;
        List<GC_ContractCVAController.AssetsInfoWrapper> result;
        System.runAs (thisUser) {
            Test.startTest();
            result = GC_ContractCVAController.getAssetsForContract(contractList[0].id);
            
            Test.stopTest();
        }
        result.sort(); 
        Assert.isNotNull(result, 'Should retrieve Asset information');
    }
    
    static testMethod void getAssetsInfoException() {
       
        List<Contract_c__c> contractList = [SELECT ID, Name FROM Contract_c__c];
        
        User thisUser = [SELECT Id, FirstName FROM User WHERE Id = :UserInfo.getUserId()];
        thisUser.Portal_Locale__c = 'en_US';
        thisUser.Portal_Country__c = 'US';
        thisUser.Country__c = 'US';
        update thisUser;
        List<GC_ContractCVAController.AssetsInfoWrapper> result;
        System.runAs (thisUser) {
            Test.startTest();
            try {
            	result = GC_ContractCVAController.getAssetsForContract(null);
            } catch(Exception ex) {
                Assert.isNotNull(ex.getMessage(), 'Should get an exeption');
            }
            Test.stopTest();
        }
    }
    
    static testMethod void getAssetsSharingException() {
        
        Id aftermarketRecordType = Schema.SObjectType.Asset__c.getRecordTypeInfosByName().get('Aftermarket').getRecordTypeId();
        
        List<Asset__c> assetList = [SELECT ID, Name, SerialNumber__c FROM Asset__c];
        Set<String> assetIds = new Set<String>();
        for (Asset__c a: assetList) {
            assetIds.add(a.SerialNumber__c);
        }
        
        Profile p = [Select Id from Profile where Name='Standard User' LIMIT 1];
        
        User testUser = new User();
		testUser.LastName = 'tester';
		testUser.email = 'test.user@cat.com';
		testUser.alias = 'test';
		testUser.TimeZoneSidKey = 'America/Chicago';
		testUser.EmailEncodingKey = 'ISO-8859-1';
		testUser.ProfileId = p.Id;
		testUser.LanguageLocaleKey = 'en_US';
		testUser.LocaleSidKey = 'en_US';
		testUser.username = 'test.user@cat.com';
		testUser.FederationIdentifier = 'test.user@cat.com';
		insert testUser;
        
        Integer result;
        System.runAs (testUser) {
            Test.startTest();
            try {
            	result = GC_ContractCVAController.getAssetsCountForSharedRecords(assetIds, aftermarketRecordType);
            } catch(Exception ex) {
                Assert.isNotNull(ex.getMessage(), 'Should get an exeption');
            }
            Test.stopTest();
        } 
    }
    
    static testMethod void getAssetsInfoForExternalUser() {
        
        List<Contract_c__c> contractList = [SELECT ID, Name FROM Contract_c__c];
        Preventative_Maintenance__c pm = [SELECT Id FROM Preventative_Maintenance__c  WHERE Completed__c = 'NO'];
        Account acc = [SELECT ID, Name FROM Account limit 1];
        User user = GC_TestUtil.createUSUser(acc);
        insert new Contract_c__Share (ParentId = contractList[0].id, UserOrGroupId = user.Id, AccessLevel = 'Read');
        List<GC_ContractCVAController.AssetsInfoWrapper> result;
        System.runAs (user) {
            Test.startTest();
            result = GC_ContractCVAController.getAssetsForContract(contractList[0].id);
            Test.stopTest();
        }
        if (!result.isEmpty()) {
            Boolean hasZeroHours = result[0].hasZeroHours;
            
        }
        Assert.isNotNull(result, 'Should retrieve Asset information');
    }
    
    static testMethod void getAssetsInfoForExternalUser_Negative() {
        //List<Contract_c__c> contractList = [SELECT ID, Name FROM Contract_c__c]; 
        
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
        
        Contract_c__c contract = new Contract_c__c(
            Account__c = usAcc.Id,
            Name = '001-test-000',
            Branch__c = '11 Nashville',
            HOV_Invoices__c = '12345,678910',
            SHARING_CMF__c = true,
            Payment_Method__c = 'US001 JPMC USD LOCKBOX',
            Product_Name__c = 'CFAL.OL.FXD'
        );
        insert contract; 
        
        User user = GC_TestUtil.createUSUser(usAcc);
        insert new Contract_c__Share (ParentId = contract.id, UserOrGroupId = user.Id, AccessLevel = 'Read');
        List<GC_ContractCVAController.AssetsInfoWrapper> result;
        System.runAs (user) {
            Test.startTest();
            result = GC_ContractCVAController.getAssetsForContract(contract.Id);
            Test.stopTest();
        }
        
        Assert.isNotNull(result, 'Should retrieve Asset information');
    }

}