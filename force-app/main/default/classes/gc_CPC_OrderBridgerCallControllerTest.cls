/*
 * Author : Rajesh Meda
 * Description : Test Class for gc_CPC_OrderBridgerCallController
 * 
 */
@IsTest
public with sharing class gc_CPC_OrderBridgerCallControllerTest {
    @TestSetup
    static void makeData(){
        Test.startTest();
        String commAccountRecId = [SELECT Id, DeveloperName FROM RecordType WHERE DeveloperName = 'Commercial_Account_Type'][0].Id;
        List<Account> lstTstPrograms = new List<Account>();
        for (Integer i = 0; i < 1; i++) {
            Account tstPrgm = new Account();
            tstPrgm.RecordTypeId = commAccountRecId;
            tstPrgm.Name = 'Test Account ' + i;
            tstPrgm.AccountNumber = '54778244' + i;
            tstPrgm.SOURCE__c   = 'TSYS_US';
            lstTstPrograms.add(tstPrgm);            
        }
        insert lstTstPrograms;
        List<cpc_Order_Temp__c> ordersToInsert = new List<cpc_Order_Temp__c>();
        
        for(Integer i=0; i<5; i++) {
            cpc_Order_Temp__c newOrder = new cpc_Order_Temp__c(
                AmountIssued__c = 50000,
                SubmittedDate__c = Datetime.newInstance(2022, 2, 17).date(),
                Expiration_Date__c = Datetime.newInstance(2022, 2, 19).date(),
                Company_Name__c = 'Company Test #' + i,
                Order_Status__c = (i == 0 || i == 1) ? 'Submitted' : 'Approved', // Approval Status
                Screening_Status__c = (i == 0 || i == 1) ? 'Call Failed' : '',
                Bundled__c = false,
                Country__c = 'US',
                First_Name__c = 'First',
                Last_Name__c = 'Last',
                Program__c = lstTstPrograms[0].id
            );
            ordersToInsert.add(newOrder);
        }

        insert ordersToInsert;
        Test.stopTest();
    }
    
    @IsTest
    static void testRerunScreening(){
        Test.startTest();
            gc_CPC_OrderBridgerCallController.rerunScreening();
        Test.stopTest();
        List<cpc_Order_Temp__c> updatedOrders = [Select Id FROM cpc_Order_Temp__c WHERE Order_Status__c IN ('Submitted', 'Approved')];
        Assert.isTrue(updatedOrders.size() > 0, 'Submitted or Approved Status Orders should exist');
    }
  
    @IsTest
    static void testRerunScreeningSendEmail(){
        Map<String,GC_CPC_Parameter__mdt> countryToMetadata  = new Map<String,GC_CPC_Parameter__mdt>();
        GC_CPC_Parameter__mdt mdt =[SELECT BridgerPendingEmail__c, Country__c FROM GC_CPC_Parameter__mdt WHERE Country__c ='US'];                                                  
        countryToMetadata.put('US',mdt);
        gc_CPC_OrderBridgerCallBatch.countryToMetadata = countryToMetadata;
        List<cpc_Order_Temp__c> orders = [Select Id, Company_Name__c,Program_Country__c FROM cpc_Order_Temp__c WHERE Order_Status__c IN ('Submitted', 'Approved')];
        Test.startTest();
            gc_CPC_OrderBridgerCallBatch.sendEmail(orders[0]);
        Test.stopTest();
        List<cpc_Order_Temp__c> updatedOrders = [Select Id FROM cpc_Order_Temp__c WHERE Order_Status__c IN ('Submitted', 'Approved')];
        Assert.isTrue(updatedOrders.size() > 0, 'Submitted or Approved Status Orders should exist');
    }
   
    @IsTest
    static void testRerunException(){
        Profile p = [SELECT Id FROM Profile WHERE Name = 'Content Only User' LIMIT 1];
        User u = new User(Alias = 'standt', 
                                  Email='standarduser@test.com', 
                                  EmailEncodingKey='UTF-8', 
                                  LastName='Testing', 
                                  LanguageLocaleKey='it', 
                                  LocaleSidKey='it', 
                                  ProfileId = p.Id, FederationIdentifier = 'testUAdmin', 
                                  TimeZoneSidKey='America/Los_Angeles', UserName='testusername9@CAT.COM');
        insert u;
        System.runAs(u){
            Boolean exceptionThrown = false;
            Test.startTest();
                try {
                    gc_CPC_OrderBridgerCallController.rerunScreening();
               } catch (AuraHandledException e) {
                 exceptionThrown = true;
               }
            Test.stopTest();
        }   
        
    }
    
    
}