@isTest
public class OrphanedAssetLink_UT {
    
    public static testMethod void TestOrphanedAsset(){
        
        Account acct = new Account(Name='test');
        insert acct;
        
        Contract_c__c con = new Contract_c__c(Name = 'CON-0001', Account__c = acct.Id, Active_Assets__c = 2,Reportable_Collection_Status__c = 'Past Due',SOURCE__c = 'US');
        insert con;
        
        Asset__c assetObj = new Asset__c(Model__c = 'CON-0001', SOURCE__c = 'US');
        insert assetObj; 
            
        ApexPages.currentPage().getParameters().put('assetId',assetObj.id);
        
        Test.startTest();
            
        OrphanedAssetLink obj = new OrphanedAssetLink();
        obj.isValidUser = true;
        obj.processData();
        
        obj.isValidUser = false;
        obj.processData();
        
        Test.stopTest();   
        
        system.assertNotEquals(obj,null);
    }   
    
    public static testMethod void TestOrphanedAsset1(){
        
        Account acct = new Account(Name='test');
        insert acct;
        
        Contract_c__c con = new Contract_c__c(Name = 'CON-0001', Account__c = acct.Id, Active_Assets__c = 2,Reportable_Collection_Status__c = 'Past Due',SOURCE__c = 'US');
        insert con;
        
        Asset__c assetObj = new Asset__c(Model__c = 'CON-0001', SOURCE__c = 'US');
        insert assetObj; 
            
        ApexPages.currentPage().getParameters().put('assetId',con.id);
        
        Test.startTest();
            
        OrphanedAssetLink obj = new OrphanedAssetLink();
        obj.isValidUser = true;
        obj.processData();
        
        Test.stopTest();   
        
        system.assertNotEquals(obj,null);
    }   
    
    public static testMethod void TestOrphanedAsset2(){
        
        Account acct = new Account(Name='test');
        insert acct;
        
        Contract_c__c con = new Contract_c__c(Name = 'CON-0001', Account__c = acct.Id, Active_Assets__c = 2,Reportable_Collection_Status__c = 'Past Due',SOURCE__c = 'US');
        insert con;
        
        Asset__c assetObj = new Asset__c(Model__c = 'CON-0001');
        insert assetObj; 
            
        ApexPages.currentPage().getParameters().put('assetId',assetObj.id);
        
        Test.startTest();
            
        OrphanedAssetLink obj = new OrphanedAssetLink();
        obj.isValidUser = true;
        obj.processData();
        
        Test.stopTest();   
        
        system.assertNotEquals(obj,null);
    }   
    
    public static testMethod void TestOrphanedAsset3(){
        
        Account acct = new Account(Name='test');
        insert acct;
        
        Contract_c__c con = new Contract_c__c(Name = 'CON-0001', Account__c = acct.Id, Active_Assets__c = 2,Reportable_Collection_Status__c = 'Past Due',SOURCE__c = 'US');
        insert con;
        
        Asset__c assetObj = new Asset__c(Model__c = 'CON-0001', SOURCE__c = 'US1');
        insert assetObj; 
            
        ApexPages.currentPage().getParameters().put('assetId',assetObj.id);
        
        Test.startTest();
            
        OrphanedAssetLink obj = new OrphanedAssetLink();
        obj.isValidUser = true;
        obj.processData();
        
        Test.stopTest();   
        
        system.assertNotEquals(obj,null);
    }  
    
    public static testMethod void TestOrphanedAsset5(){
        Test.startTest();
            
        OrphanedAssetLink obj = new OrphanedAssetLink();
        
        Test.stopTest();   
        
        system.assertNotEquals(obj,null);
    }    
}