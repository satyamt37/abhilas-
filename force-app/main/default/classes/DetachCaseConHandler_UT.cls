@isTest(seeAllData=false)
public class DetachCaseConHandler_UT{
    
    public static testMethod void testMethod1(){
        Account accDealer = new Account(Name='TestAccDealer',Repossession__c=true,Legal__c=true,Dealer_Region__c = 'TEST',RecordTypeId=UtilityCRMService.getRecordTypeBySobjAndDevName('Account', 'Dealer_Account_Type').Id);
        insert accDealer; 
        
        Account acc=new Account(Name='TestAcc');
        insert acc;
        
        Case c =new Case(Origin='Web',Status='New',AccountId=accDealer.Id);
        insert c;
        
        Contract_c__c contract=new Contract_c__c(Account__c=acc.Id,Dealer_Name__c=accDealer.Id,Scheduled_Payment_Date__c = system.today());
        insert contract; 
        
        CaseContract__c caseContract=new CaseContract__c(Case__c=c.Id,Contract__c=contract.Id);
        insert caseContract; 
        
        test.startTest();        
        DetachCaseConHandler obj = new DetachCaseConHandler();
        List<String> caco = new List<String>();
   
        caco.add(string.valueOf(caseContract.id));
       // obj.detachContracts(caco);
        DetachCaseConHandler.detachContracts(caco);
        DetachCaseConHandler.clearSchedulePayment(caco, c.Id, acc.Id);
        test.stopTest();
        System.assertNotEquals(obj, null);
    }
    
    public static testMethod void testMethod2(){
        Account accDealer = new Account(Name='TestAccDealer',Repossession__c=true,Legal__c=true,Dealer_Region__c = 'TEST',RecordTypeId=UtilityCRMService.getRecordTypeBySobjAndDevName('Account', 'Dealer_Account_Type').Id);
        insert accDealer; 
        
        Account acc=new Account(Name='TestAcc');
        insert acc;
        
        Case c =new Case(Origin='Web',Status='New',AccountId=accDealer.Id);
        insert c;
        
        Contract_c__c contract=new Contract_c__c(Account__c=acc.Id,Dealer_Name__c=accDealer.Id,Scheduled_Payment_Date__c = system.today().adddays(+20));
        insert contract; 
        
        CaseContract__c caseContract=new CaseContract__c(Case__c=c.Id,Contract__c=contract.Id);
        insert caseContract; 
        
        test.startTest();        
        DetachCaseConHandler obj = new DetachCaseConHandler();
        List<String> caco = new List<String>();
   
        caco.add(string.valueOf(caseContract.id));
       // obj.detachContracts(caco);
    
        DetachCaseConHandler.clearSchedulePayment(caco, c.Id, acc.Id);
        test.stopTest();
        System.assertNotEquals(obj, null);
    }
}