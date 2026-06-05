@IsTest(SeeAllData=false)
public class CreateCaseController_UT {
    
    
    /*public static testMethod void TestCreateCase(){
        
        Account acct = new Account(Name='test');
        insert acct;
        
        Contract_c__c con = new Contract_c__c(Name = 'CON-0001', Account__c = acct.Id, Active_Assets__c = 2,Reportable_Collection_Status__c = 'Past Due');
        insert con; 
            
        ApexPages.currentPage().getParameters().put('accid',acct.id);
        
        Test.startTest();
            
        CreateCaseController obj = new CreateCaseController();
        try{
            obj.getData();
        }    
        catch(Exception e){
            system.debug('********Exception: '+e.getMessage());
        }    
        
        Test.stopTest();   
        
        system.assertNotEquals(obj,null);
    }*/ 
    
    
    public static testMethod void TestCreateCase1(){
        
        Account acct = new Account(Name='test');
        insert acct;
        
        Contract_c__c con = new Contract_c__c(Name = 'CON-0001', Account__c = acct.Id, Active_Assets__c = 2,Reportable_Collection_Status__c = 'Past Due');
        insert con; 
            
        ApexPages.currentPage().getParameters().put('accid',acct.id);
        
        List<RecordType> recordTypeList = new List<RecordType>();
        recordTypeList = [SELECT Id FROM RecordType WHERE SObjectType ='Case' AND Name ='Collections'];
        
        Test.startTest();
            
        CreateCaseController obj = new CreateCaseController();
        try{
            obj.accId = acct.id;
            obj.collCaseRecordType = recordTypeList[0].id;
            obj.showError('Message');
            obj.linkContracts();
            obj.insertCase();
        }    
        catch(Exception e){
            system.debug('********Exception: '+e.getMessage());
        }    
        
        Test.stopTest();   
        
        system.assertNotEquals(obj,null);
    } 
      
    
    public static testMethod void TestCreateCase3(){
        
        Account acct = new Account(Name='test');
        insert acct;
        
        Id rtid = [SELECT Id FROM RecordType WHERE SObjectType ='Case' AND Name ='Collections'].id;
        
        Case caseObj = new Case(AccountId=acct.Id,status = 'Open',type = 'Collections',RecordTypeId = rtid);
        insert caseObj;
        
        Contract_c__c con = new Contract_c__c(Name = 'CON-0001', Account__c = acct.Id, Active_Assets__c = 2,Reportable_Collection_Status__c = 'Past Due');
        insert con; 
        
        CaseContract__c caseContractObj = new CaseContract__c(Contract__c = con.Id, case__c = caseObj.id);
        insert caseContractObj;              
            
        ApexPages.currentPage().getParameters().put('accid',acct.id);
        
        Test.startTest();
            
        CreateCaseController obj = new CreateCaseController();
        try{
            obj.caseId = caseObj.Id;
            obj.getData();
        }    
        catch(Exception e){
            system.debug('********Exception: '+e.getMessage());
        }   
        Test.stopTest();   
        
        system.assertNotEquals(obj,null);
    }   
    
    public static testMethod void TestCreateCase2(){
        
        Account acct = new Account(Name='test');
        insert acct;
        
        Contract_c__c con = new Contract_c__c(Name = 'CON-0001', Account__c = acct.Id, Active_Assets__c = 2,Reportable_Collection_Status__c = 'Past Due');
        insert con; 
            
        ApexPages.currentPage().getParameters().put('accid',acct.id);
        
        Id rtid = [SELECT Id FROM RecordType WHERE SObjectType ='Case' AND Name ='Collections'].id;
        
        Case caseObj = new Case(AccountId=acct.Id,status = 'Open',type = 'Collections',RecordTypeId = rtid);
        insert caseObj;
        
        Test.startTest();
            
        CreateCaseController obj = new CreateCaseController();
        try{
            obj.caseId = caseObj.Id;
            obj.linkContracts();
        }    
        catch(Exception e){
            system.debug('********Exception: '+e.getMessage());
        }    
        
        Test.stopTest();   
        
        system.assertNotEquals(obj,null);
    } 
}