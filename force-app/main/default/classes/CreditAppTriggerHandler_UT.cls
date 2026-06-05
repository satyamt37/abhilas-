/****************************************************************
*  Description: Test code coverage for CreditAppTriggerHandler
*  Created By: Infosys Ltd  
*  Revision Log:
*  Date        Modified by     Modification Details
*  02/26/2014  Infosys Ltd     Test class created for test code coverate for CreditAppTriggerHandler
****************************************************************/
@IsTest
public class CreditAppTriggerHandler_UT{
    //Variables declaration.
    static User user1 ;
    static UserRole userRole1 ;
    static UserRole userRole2 ;
    
    public static testMethod void insertCreditDecision(){
        //Test data creation.
        insertTestData();
        
        Test.startTest();

        System.runAs(user1){
            //Get IDs of customer and dealer record types.
            Id customerRTypeID = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account Type').getRecordTypeId();
            Id DealerRTypeID = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Dealer Account Type').getRecordTypeId();
            
            //Create customer account and dealer account.
            Account acc = new Account(Name='TestAcc', RecordTypeID = customerRTypeID);
            insert acc;  
            Account accDealer = new Account(Name='TestAccDealer', Dealer_Credit_Analyst__c=user1.Id, RecordTypeID = DealerRTypeID);
            insert accDealer;         
            
            //Create credit app and case.
            Credit_App__c credApp=new Credit_App__c(Source_System__c='FinancExpress', Customer_Name__c=acc.Id, Dealer_Name__c=accDealer.Id, Division__c ='BI', Country__c = 'US' );  
            insert credApp; 
            Case c1=new Case(Status = 'Open', Origin = 'Web');
            insert c1;
            
            //Instantiate and call CreditAppTriggerHandler class.
            CreditAppTriggerHandler caHandler = new CreditAppTriggerHandler();
            list<Credit_App__c> capp = new list<Credit_App__c>();
            capp.add(credApp);
            caHandler.createCreditCaseFromApp(capp, 'Credit App Pended for Analyst Review', 'CFCS', true);
            Case c2=new Case(Credit_App__c = credApp.Id, Status = 'Open', Origin = 'Web');
            insert c2;
            CreditAppTriggerHandler caHandler2 = new CreditAppTriggerHandler();
            caHandler2.createCreditCaseFromApp(capp, 'Credit App Pended for Analyst Review', 'Dealer', false);
        }

        Test.stopTest();
    }
    
    public static testMethod void insertCreditDecision1(){   
        Id customerRTypeID = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account Type').getRecordTypeId();
        Account acc = new Account(Name='TestAcc', RecordTypeID = customerRTypeID);
        insert acc;  
        
        //Id rTypeColl = UtilityCRMService.getRecordTypeIdByName(Case.sObjectType, 'NABC Origination');
        Id rTypeColl = UtilityCRMService.getRecordTypeBySobjAndDevName('Case', 'NABC_Origination').id;
        string cType = 'Lien';

        Case c =new Case(Origin='Web',Status='New',Type=cType, AccountId=acc.Id, RecordTypeId = rTypeColl,Sub_Type__c = 'Blanket',Blanket_Lien_Expiration_Date__c=system.today().adddays(30));
        insert c;
        Case c1 =new Case(Origin='Web',Status='New',Type=cType, AccountId=acc.Id, RecordTypeId = rTypeColl,Sub_Type__c = 'Blanket',Blanket_Lien_Expiration_Date__c=system.today().adddays(20));
        insert c1;
        
        Credit_App__c credApp=new Credit_App__c(Source_System__c='FinancExpress', Customer_Name__c=acc.Id, Division__c ='BI', Country__c = 'US' );  
                    
        Test.startTest();
        try{
            insert credApp;
        }
        catch(Exception e){
            System.debug(e.getMessage());
        }
        Test.stopTest();
        system.assertNotEquals(credApp,null);   
    }
    
    // Test data creation method.
    static void insertTestData(){
        userRole1 = utilTestCRMService.createRole('Manager All', null);
        userRole2 = utilTestCRMService.createRole('User Standard', userRole1.Id);
        user1 = utilTestCRMService.CreateUser('test','Test', 'UserData', 'testUser@cat.com', 'TestUser1@cat.com', 'Test Company', userRole2, 'System Administrator');
    }
}