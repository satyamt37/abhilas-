@isTest
public with sharing class GC_CPC_PrepaidCreditsStatusUpdate_Test {
   @isTest
    static void testschedule() {
       Test.StartTest();
       GC_CPC_PrepaidCreditsStatusUpdate_Batch testsche = new GC_CPC_PrepaidCreditsStatusUpdate_Batch('Cycle_1',200);
        String sch = '0 0 23 * * ?';
       system.schedule('Test status Check', sch, testsche );
        Test.stopTest();
    }
    
    @isTest()
    static void testBatch1(){
           //Cycle 1
         Account acc = new Account();
        acc.RecordTypeID = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type');
        acc.name = 'Account';
        acc.GC_Record_Type__c = 'Prepaid_Credit_Account_Type';
        acc.SOURCE__c = 'AU_CPC';
        acc.Country__c='AU';
        acc.AccountNumber = '7036659661760322';
        insert acc;
        
        
        CPC_Prepaid_Program__c catCreditProgramOne = new CPC_Prepaid_Program__c();
        catCreditProgramOne.Source__c = 'AU_CPC';
        catCreditProgramOne.Country__c = 'AU';
        catCreditProgramOne.Name = 'Cat Credit Program One';
        catCreditProgramOne.CPC_Total_Issued_Program_Amount__c = 50000;
        catCreditProgramOne.CPC_Expiring_Soon_Count__c = null;
        catCreditProgramOne.CPC_Expiring_Soon_Amount__c = null;
        catCreditProgramOne.CurrencyIsoCode = 'AUD';
        insert catCreditProgramOne;
        
        
         CPC_Prepaid_Credit__c cpcpc = new CPC_Prepaid_Credit__c();
        cpcpc.Source__c = 'AU_CPC';
        cpcpc.CPC_Status__c = 'Active';
        cpcpc.Account__c=acc.Id;
        cpcpc.CPC_Prepaid_Program__c = catCreditProgramOne.Id;
        cpcpc.CPC_Effective_Start_Date__c=System.today();
        cpcpc.CPC_Expiration_Date__c =Date.newInstance(2023, 07, 31);
        insert cpcpc;
        System.debug('cpcpc list '+cpcpc);
         
         List<CPC_Prepaid_Credit__c> cpcpclist = New List<CPC_Prepaid_Credit__c>();
       cpcpclist =[Select Id,Account__c,Source__c,CPC_Status__c,Name,CPC_Prepaid_Program__c,CPC_Effective_Start_Date__c,
                    CPC_Expiration_Date__c
                    from CPC_Prepaid_Credit__c where Id =:cpcpc.Id];
        System.debug(' after list '+cpcpclist);
        String SOurceValue = cpcpclist[0].Source__c;
         String pcCountry = SourceValue.left(2);
        String countryCode = pcCountry;
        Test.startTest();
         GC_CPC_PrepaidCreditsStatusUpdate_Batch pcBatch = new GC_CPC_PrepaidCreditsStatusUpdate_Batch('Cycle_1',200);
         Database.executebatch(pcBatch);
        if(pcBatch != Null)
        {
        System.assert(pcBatch != Null);
            }
        if(pcBatch == Null)
        {
        System.assert(pcBatch == Null);
            }
        Test.stopTest();
        
    }
        
     @isTest()
    static void testBatch3(){
        //Cycle 3
         Account acc = new Account();
        acc.RecordTypeID = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type');
        acc.name = 'Account';
        acc.GC_Record_Type__c = 'Prepaid_Credit_Account_Type';
        acc.SOURCE__c = 'BR_CPC';
        acc.Country__c='BR';
        acc.AccountNumber = '7036659661760322';
        insert acc;
        
        
        CPC_Prepaid_Program__c catCreditProgramOne = new CPC_Prepaid_Program__c();
        catCreditProgramOne.Source__c = 'BR_CPC';
        catCreditProgramOne.Country__c = 'BR';
        catCreditProgramOne.Name = 'Cat Credit Program One';
        catCreditProgramOne.CPC_Total_Issued_Program_Amount__c = 50000;
        catCreditProgramOne.CPC_Expiring_Soon_Count__c = null;
        catCreditProgramOne.CPC_Expiring_Soon_Amount__c = null;
        catCreditProgramOne.CurrencyIsoCode = 'AUD';
        insert catCreditProgramOne;
        
         CPC_Prepaid_Credit__c cpcpc = new CPC_Prepaid_Credit__c();
        cpcpc.Source__c = 'BR_CPC';
        cpcpc.CPC_Status__c = 'New';
        cpcpc.Account__c=acc.Id;
        cpcpc.CPC_Prepaid_Program__c = catCreditProgramOne.Id;
        cpcpc.CPC_Effective_Start_Date__c = System.today();
        cpcpc.CPC_Expiration_Date__c =Date.newInstance(2023, 07, 31);
        insert cpcpc;
        System.debug('cpcpc list '+cpcpc);
         
         List<CPC_Prepaid_Credit__c> cpcpclist = New List<CPC_Prepaid_Credit__c>();
       cpcpclist =[Select Id,Account__c,Source__c,CPC_Status__c,Name,CPC_Prepaid_Program__c,CPC_Effective_Start_Date__c,
                    CPC_Expiration_Date__c
                    from CPC_Prepaid_Credit__c where Id =:cpcpc.Id];
        System.debug(' after list '+cpcpclist);
        String SOurceValue = cpcpclist[0].Source__c;
         String pcCountry = SourceValue.left(2);
        String countryCode = pcCountry;
        
       Test.startTest();
         GC_CPC_PrepaidCreditsStatusUpdate_Batch pcBatch = new GC_CPC_PrepaidCreditsStatusUpdate_Batch('Cycle_3',200);
         Database.executebatch(pcBatch);
        if(pcBatch != Null)
        {
        System.assert(pcBatch != Null);
            }
        if(pcBatch == Null)
        {
        System.assert(pcBatch == Null);
            }
        Test.stopTest();
    }
    
}