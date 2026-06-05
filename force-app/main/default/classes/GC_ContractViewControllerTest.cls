@isTest
private class GC_ContractViewControllerTest {
    @isTest 
    static void getInitializationDataTest() {
        GP_TestData.createCountrySettingsForBrazil();
        User testUser = GP_TestData.createTestPortalUser_Brazil();
        Account acct = [SELECT Id FROM Account WHERE Id IN (SELECT AccountId FROM Contact WHERE Id = :testUser.ContactId)];
        Contract_c__c contract = GC_TestUtil.createContract(acct);
        TA_Country__c country = [Select Id, Off_Systems_Next_Invoice_Date__c from TA_Country__c LIMIT 1];
        country.Off_Systems_Next_Invoice_Date__c = false;
        country.GP_ContractView9__c = false;
        update country;
        Test.startTest();
        System.runAs(testUser) {
            Contract_c__c cont = new Contract_c__c(
                Account__c = acct.Id,
                Name = '999-999-999' + Math.random(),
                Branch__c = '11 Nashville',
                Commencement_Date__c = Date.newInstance(2010, 1, 1),
                Active_Assets__c = 1,
                Source__c = 'BR',
                Branch_Code__c = 'XXXX',
                Product_Name__c = 'CFAL.OL.FXD',
                Mandate_Number__c = '423234',
                Mandate_Status__c = 'Pending',
                Net_Investment__c = 1000,
                Balance_Remaining__c = 2000,
                Blocked_From_Portal__c = true,
                Next_Invoice_Date__c = Date.today().addMonths(6)
            );
            insert cont;
            
            GC_ContractViewController.InitDataWrapper response = GC_ContractViewController.getInitializationData(cont.Id);
            System.debug(response);
            System.assert(response != null);
        }
        Test.stopTest();
    }	
    
    @isTest 
    static void getInitializationDataTestWithContractView() {
        GP_TestData.createCountrySettingsForBrazil();
        User testUser = GP_TestData.createTestPortalUser_Brazil();
        Account acct = [SELECT Id FROM Account WHERE Id IN (SELECT AccountId FROM Contact WHERE Id = :testUser.ContactId)];
        Contract_c__c contract = GC_TestUtil.createContract(acct);
        TA_Country__c country = [Select Id, Off_Systems_Next_Invoice_Date__c from TA_Country__c LIMIT 1];
        country.Off_Systems_Next_Invoice_Date__c = false;
        country.GP_ContractView9__c = true;
        update country;
        Test.startTest();
        System.runAs(testUser) {
            Contract_c__c cont = new Contract_c__c(
                Account__c = acct.Id,
                Name = '999-999-999' + Math.random(),
                Branch__c = '11 Nashville',
                Commencement_Date__c = Date.newInstance(2010, 1, 1),
                Active_Assets__c = 1,
                Source__c = 'BR',
                Branch_Code__c = 'XXXX',
                Product_Name__c = 'CFAL.OL.FXD',
                Mandate_Number__c = '423234',
                Mandate_Status__c = 'Pending',
                Net_Investment__c = 1000,
                Balance_Remaining__c = 2000,
                Blocked_From_Portal__c = true,
                Next_Invoice_Date__c = Date.today().addMonths(6)
            );
            insert cont;
            
            GC_ContractViewController.InitDataWrapper response = GC_ContractViewController.getInitializationData(cont.Id);
            System.debug(response);
            System.assert(response != null);
        }
        Test.stopTest();
    }
    
    @isTest 
    static void getInitializationDataTestWithNextInvoiceDate() {
        GP_TestData.createCountrySettingsForBrazil();
        User testUser = GP_TestData.createTestPortalUser_Brazil();
        Account acct = [SELECT Id FROM Account WHERE Id IN (SELECT AccountId FROM Contact WHERE Id = :testUser.ContactId)];
        Contract_c__c contract = GC_TestUtil.createContract(acct);
        TA_Country__c country = [Select Id, Off_Systems_Next_Invoice_Date__c from TA_Country__c LIMIT 1];
        country.Off_Systems_Next_Invoice_Date__c = false;
        country.GP_ContractView9__c = false;
        country.Operating_Lease_Product_Codes__c = 'CFSL.TL.FXD';
        update country;
        Test.startTest();
        System.runAs(testUser) {
            Contract_c__c cont = new Contract_c__c(
                Account__c = acct.Id,
                Name = '999-999-999' + Math.random(),
                Branch__c = '11 Nashville',
                Commencement_Date__c = Date.newInstance(2010, 1, 1),
                Active_Assets__c = 1,
                Source__c = 'BR',
                Branch_Code__c = 'XXXX',
                Product_Name__c = 'CFAL.OL.FXD',
                Mandate_Number__c = '423234',
                Mandate_Status__c = 'Pending',
                Net_Investment__c = 1000,
                Balance_Remaining__c = 2000,
                Blocked_From_Portal__c = true
            );
            insert cont;
            
            GC_ContractViewController.InitDataWrapper response = GC_ContractViewController.getInitializationData(cont.Id);
            System.debug(response);
            System.assert(response != null);
        }
        Test.stopTest();
    }
    @isTest 
    static void getInitializationDataTestException() {
        GP_TestData.createCountrySettingsForBrazil();
        User testUser = GP_TestData.createTestPortalUser_Brazil();
        Account acct = [SELECT Id FROM Account WHERE Id IN (SELECT AccountId FROM Contact WHERE Id = :testUser.ContactId)];
        Contract_c__c contract = GC_TestUtil.createContract(acct);
        
        Test.startTest();
        System.runAs(testUser) {
            try {
                GC_ContractViewController.InitDataWrapper response = GC_ContractViewController.getInitializationData(contract.Id);
            } catch(Exception ex) {
                System.debug(ex.getMessage());
            }
        }
        Test.stopTest();
    }	
    
    @isTest 
    static void getInitializationDataWithEmptyResponse() {
        GP_TestData.createCountrySettingsForBrazil();
        User testUser = GP_TestData.createTestPortalUser_Brazil();
        Account acct = [SELECT Id FROM Account WHERE Id IN (SELECT AccountId FROM Contact WHERE Id = :testUser.ContactId)];
        Contract_c__c contract = GC_TestUtil.createContract(acct);
        
        Test.startTest();
        System.runAs(testUser) {
            
            Contract_c__c cont = new Contract_c__c(
                Account__c = acct.Id,
                Name = '999-999-999' + Math.random(),
                Branch__c = '11 Nashville',
                Commencement_Date__c = Date.newInstance(2010, 1, 1),
                Active_Assets__c = 1,
                Source__c = 'BR',
                Branch_Code__c = 'XXXX',
                Product_Name__c = 'CFAL.OL.FXD',
                Mandate_Number__c = '423234',
                Mandate_Status__c = 'Pending',
                Net_Investment__c = 1000,
                Balance_Remaining__c = 2000
            );
            insert cont;
            
            GC_ContractViewController.InitDataWrapper response = GC_ContractViewController.getInitializationData(cont.Id);
            System.assert(response != null);       
        }
        Test.stopTest();
    }
    
    static testMethod void getContractDetailsTest() {
        GP_TestData.createCountrySettingsForBrazil();
        User testUser = GP_TestData.createTestPortalUser_Brazil();
        Account acct = [SELECT Id FROM Account WHERE Id IN (SELECT AccountId FROM Contact WHERE Id = :testUser.ContactId)];
        Contract_c__c contract = GC_TestUtil.createContract(acct);
        
        Test.startTest();
        System.runAs(testUser) {
            Contract_c__c cont = new Contract_c__c(
                Account__c = acct.Id,
                Name = '999-999-999' + Math.random(),
                Branch__c = '11 Nashville',
                Commencement_Date__c = Date.newInstance(2010, 1, 1),
                Active_Assets__c = 1,
                Source__c = 'BR',
                Branch_Code__c = 'XXXX',
                Product_Name__c = 'CFAL.OL.FXD',
                Mandate_Number__c = '423234',
                Mandate_Status__c = 'Pending',
                Net_Investment__c = 1000,
                Balance_Remaining__c = 2000
            );
            insert cont;
            
            Contract_c__c response = GC_ContractViewController.getContractDetails(cont.Id);
            System.assert(response != null);
        }
    }
    
    static testMethod void updateContractInfoTest() {
        GP_TestData.createCountrySettingsForBrazil();
        User testUser = GP_TestData.createTestPortalUser_Brazil();
        Account acct = [SELECT Id FROM Account WHERE Id IN (SELECT AccountId FROM Contact WHERE Id = :testUser.ContactId)];
        Contract_c__c contract = GC_TestUtil.createContract(acct);
        
        Test.startTest();
        System.runAs(testUser) {
            Contract_c__c cont = new Contract_c__c(
                Account__c = acct.Id,
                Name = '999-999-999' + Math.random(),
                Branch__c = '11 Nashville',
                Commencement_Date__c = Date.newInstance(2010, 1, 1),
                Active_Assets__c = 1,
                Source__c = 'BR',
                Branch_Code__c = 'XXXX',
                Product_Name__c = 'CFAL.OL.FXD',
                Mandate_Number__c = '423234',
                Mandate_Status__c = 'Pending',
                Net_Investment__c = 1000,
                Balance_Remaining__c = 2000,
                Blocked_From_Portal__c = true
            );
            insert cont;
            
            GC_Utility.DetailedResponse response = GC_ContractViewController.updateContractInfo('contractTitle', cont.Id);
            System.assert(response != null);
        }
    }
    
    
    static testMethod void updateContractInfoTestException() {
        GP_TestData.createCountrySettingsForBrazil();
        User testUser = GP_TestData.createTestPortalUser_Brazil();
        Account acct = [SELECT Id FROM Account WHERE Id IN (SELECT AccountId FROM Contact WHERE Id = :testUser.ContactId)];
        Contract_c__c contract = GC_TestUtil.createContract(acct);
        
        Test.startTest();
        System.runAs(testUser) {
            GC_Utility.DetailedResponse response = GC_ContractViewController.updateContractInfo('contractTitle', contract.Id);
            System.assert(response != null);
        }
    }
}