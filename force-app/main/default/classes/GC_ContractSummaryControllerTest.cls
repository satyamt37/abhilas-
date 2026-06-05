@IsTest
global class GC_ContractSummaryControllerTest {
    
    static testMethod void testGetEquipmentList() {
        Test.startTest();
        System.Runas(new User(Id = Userinfo.getUserId())) {
            
            // Create data
            Account acct = GC_TestUtil.createTestAccount('Commercial_Account_Type');
            Contract_c__c contract = GC_TestUtil.createContract(acct);
            Asset__c asset1 = GC_TestUtil.createAsset(contract);
            Asset__c asset2 = GC_TestUtil.createAsset(contract);
            Asset__c asset3 = GC_TestUtil.createAsset(contract);
            
            // Retrieve the equipment pagination object
            List<Asset__c> assetList = GC_ContractSummaryController.getEquipmentList(contract.Id);
            
            System.assertEquals(3, assetList.size(), 'List size should be 2'); 
            
        }
        Test.stopTest();
    }
    
    
    static testMethod void testGetEquipmentListWithOtherUser() {
        Test.startTest();
        User testUser = GP_TestData.createTestPortalUser_Brazil();
        List<Id> assetList = new List<Id>();
        Id aftermarketTypeId = Asset__c.sObjectType.getDescribe().getRecordTypeInfosByName().get('VisionLink').getRecordTypeId();
   		
        Profile p = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1];
        User assetOwner = new User(
            Username = 'assetowner@example.com',
            Email = 'assetowner@example.com',
            Alias = 'aowner',
            FirstName = 'owner',
            LastName = 'Test',
            ProfileId = p.Id,
            TimeZoneSidKey = 'Asia/Kolkata',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US'
        );
        insert assetOwner;
        
         // Create data

        System.Runas(testUser) {
        
            Account acct = GC_TestUtil.createTestAccount('Commercial_Account_Type');
        	Contract_c__c contract = GC_TestUtil.createContract(acct);
            Asset__c asset1 = GC_TestUtil.createAsset(contract);
            Asset__c asset2 = GC_TestUtil.createAsset(contract);
            Asset__c asset3 = GC_TestUtil.createAsset(contract);
                        
        }
        Contract_c__c contract = [Select Id from Contract_c__c LIMIT 1];
        System.Runas(new User(Id = Userinfo.getUserId())) {
            List<Asset__c> assetListData = GC_ContractSummaryController.getEquipmentList(contract.Id);
            System.assertEquals(3, assetListData.size(), 'List size should be 2'); 
            Test.stopTest();
        }
        
    }
    
    static testMethod void testGetUserInfo() {
        Test.startTest();
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.createCountrySettingsForChina();
        User testDealerUser = GP_TestData.createTestDealerUser();
        GC_Utility.userInfoWrapper wrapper;
        try {
            System.runAs(testDealerUser) {
                wrapper = GC_ContractSummaryController.getUserInfo();
                System.assert(wrapper != null);
            }
        } catch (Exception ex) {}
        Test.stopTest();
    }
    
}