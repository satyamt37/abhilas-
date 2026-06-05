@IsTest(seealldata=false)
public class AddActiveContracts_UT {
    
    static testmethod void testInit0(){
        Account acc = new Account();
        acc.Name = 'Test Account';
        insert acc;
        CP_TestData.addPortalManagerOverageIDForTests();
        user testAdminUser = CP_TestData.createTestInternalUser();
        System.runAs(testAdminUser){
            Id rTypeColl = UtilityCRMService.getRecordTypeBySobjAndDevName('Case','Portfolio_Management').Id;
            Case newCase = new Case(Type = 'Repossession', Origin = 'Web', AccountId = acc.Id, RecordTypeId = rTypeColl,status='Closed');
            insert newCase;
        
        
            Test.StartTest();
                ApexPages.currentPage().getParameters().put('caseId', newCase.Id);
                ApexPages.standardController sc = new ApexPages.standardController(newCase);
                AddActiveContracts obj = new AddActiveContracts(sc); 
                obj.init();
            Test.StopTest();
            system.assertNotEquals(obj,null);
        }
    }
    
    static testmethod void testInit1(){
        Account acc = new Account();
        acc.Name = 'Test Account';
        insert acc;
        
        Id rTypeColl = UtilityCRMService.getRecordTypeBySobjAndDevName('Case','Portfolio_Management').Id;
        Case newCase = new Case(status = 'Open', Type = 'Collections', Origin = 'Web', AccountId = acc.Id, RecordTypeId = rTypeColl);
        insert newCase;
        
        Test.StartTest();
            ApexPages.currentPage().getParameters().put('caseId', newCase.Id);
            ApexPages.standardController sc = new ApexPages.standardController(newCase);
            AddActiveContracts obj = new AddActiveContracts(sc); 
            obj.init();
        Test.StopTest();
        system.assertNotEquals(obj,null);
    }
    
    static testmethod void testInit3(){
        Account acc = new Account();
        acc.Name = 'Test Account';
        insert acc;
        
        Id rTypeColl = UtilityCRMService.getRecordTypeBySobjAndDevName('Case','Portfolio_Management').Id;
        Case newCase = new Case(status = 'Open', Type = 'Repossession', Origin = 'Web', AccountId = acc.Id, RecordTypeId = rTypeColl);
        insert newCase;
        
        Contract_c__c cont = new Contract_c__c();
        cont.Account__c = acc.id;
        cont.Name = 'test';
        cont.Active_Assets__c = 2;
        insert cont;
        
        CaseContract__c cc = new CaseContract__c(contract__c = cont.id, case__c = newCase.Id);
        insert cc;
        
        Test.StartTest();
            ApexPages.currentPage().getParameters().put('caseId', newCase.Id);
            ApexPages.standardController sc = new ApexPages.standardController(newCase);
            AddActiveContracts obj = new AddActiveContracts(sc); 
            obj.init();
        Test.StopTest();
        system.assertNotEquals(obj,null);
    }
    
    static testmethod void testInit4(){
        Account acc = new Account();
        acc.Name = 'Test Account';
        insert acc;
        
        Id rTypeColl = UtilityCRMService.getRecordTypeBySobjAndDevName('Case','Portfolio_Management').Id;
        Case newCase = new Case(status = 'Open', Type = 'Repossession', Origin = 'Web', AccountId = acc.Id, RecordTypeId = rTypeColl);
        insert newCase;
        
        Test.StartTest();
            ApexPages.currentPage().getParameters().put('caseId', acc.id);
            ApexPages.standardController sc = new ApexPages.standardController(newCase);
            AddActiveContracts obj = new AddActiveContracts(sc); 
            obj.init();
        Test.StopTest();
        system.assertNotEquals(obj,null);
    }
    
    static testmethod void testInit5(){
        Account acc = new Account();
        acc.Name = 'Test Account';
        insert acc;
        
        Id rTypeColl = UtilityCRMService.getRecordTypeBySobjAndDevName('Case','Portfolio_Management').Id;
        Case newCase = new Case(status = 'Open', Type = 'Repossession', Origin = 'Web', AccountId = acc.Id, RecordTypeId = rTypeColl);
        insert newCase;
        
        Contract_c__c cont = new Contract_c__c();
        cont.Account__c = acc.id;
        cont.Name = 'test';
        cont.Active_Assets__c = 2;
        insert cont;

        Test.StartTest();
            ApexPages.currentPage().getParameters().put('caseId', newCase.Id);
            ApexPages.standardController sc = new ApexPages.standardController(newCase);
            AddActiveContracts obj = new AddActiveContracts(sc); 
            obj.init();
        Test.StopTest();
        system.assertNotEquals(obj,null);
    }
    
    static testmethod void testInit6(){
        Account acc = new Account();
        acc.Name = 'Test Account';
        insert acc;
        
        Id rTypeColl = UtilityCRMService.getRecordTypeBySobjAndDevName('Case','Portfolio_Management').Id;
        Case newCase = new Case(status = 'Open', Type = 'Repossession', Origin = 'Web', AccountId = acc.Id, RecordTypeId = rTypeColl);
        insert newCase;
        
        Contract_c__c cont = new Contract_c__c();
        cont.Account__c = acc.id;
        cont.Name = 'test';
        cont.Active_Assets__c = 2;
        insert cont;

        Test.StartTest();
            ApexPages.standardController sc = new ApexPages.standardController(newCase);
            AddActiveContracts obj = new AddActiveContracts(sc); 
            obj.init();
        Test.StopTest();
        system.assertNotEquals(obj,null);
    }
   
}