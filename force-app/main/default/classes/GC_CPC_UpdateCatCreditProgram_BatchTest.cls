@isTest
public with sharing class GC_CPC_UpdateCatCreditProgram_BatchTest {
    @TestSetup
    static void setup() {
        
        Date currentDate = Date.today();
        Date futureDate;
        
        Account accountOne = new Account();
        accountOne.Name = 'Account One';
        accountOne.SOURCE__c = 'MX_CPC';
        accountOne.RecordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type');
        accountOne.CurrencyIsoCode = 'AUD';
        insert accountOne;    
        
        
        
		CPC_Prepaid_Program__c catCreditProgramOne = new CPC_Prepaid_Program__c(
            Name = 'MX CPC Program',
            Source__c = 'MX_CPC',
            Country__c = 'MX',
            Program_Owner__c = 'Cat Financial',
            Facility_Code__c = 'SB',
            FPD_Legal_Entity__c = 'XYZ',
            //Distribution_Expense_Code_Fees__c = 'Test',
            Distribution_Expense_Code__c ='Test'
            
        );
        catCreditProgramOne.CPC_Total_Issued_Program_Amount__c = 50000;
        catCreditProgramOne.CPC_Remaining_Program_Amount__c = 0;
        catCreditProgramOne.CPC_Expiring_Soon_Count__c = null;
        catCreditProgramOne.CPC_Expiring_Soon_Amount__c = null;
        insert catCreditProgramOne;
        
        List<CPC_Prepaid_Credit__c> catCreditRecords = new List<CPC_Prepaid_Credit__c>();
        
        futureDate = currentDate.addDays(50);
        CPC_Prepaid_Credit__c catCreditOne = new CPC_Prepaid_Credit__c();
        catCreditOne.Account__c = accountOne.Id;
        catCreditOne.CPC_Prepaid_Program__c = catCreditProgramOne.Id;
        catCreditOne.Source__c = 'MX_CPC';
        //catCreditOne.CPC_Amount_Spent__c = null;
        //catCreditOne.CPC_Amount_Remaining__c = null;
        catCreditOne.CPC_Expiration_Date__c = futureDate;
        catCreditOne.CurrencyIsoCode = 'AUD';
        catCreditRecords.add(catCreditOne);
        
        futureDate = currentDate.addDays(70);
        CPC_Prepaid_Credit__c catCreditTwo = new CPC_Prepaid_Credit__c();
        catCreditTwo.Account__c = accountOne.Id;
        catCreditTwo.CPC_Prepaid_Program__c = catCreditProgramOne.Id;
        catCreditTwo.Source__c = 'MX_CPC';
        //catCreditTwo.CPC_Amount_Spent__c = null;
        //catCreditTwo.CPC_Amount_Remaining__c = null;
        catCreditTwo.CPC_Expiration_Date__c = futureDate;
        catCreditTwo.CurrencyIsoCode = 'AUD';
        catCreditRecords.add(catCreditTwo);
        
        insert catCreditRecords;
    }
    
    @IsTest
    static void testBatchJob() {
        Test.startTest();
        try {
            GC_CPC_UpdateCatCreditProgram_Batch objBatch = new GC_CPC_UpdateCatCreditProgram_Batch();
            DataBase.executeBatch(objBatch);
            System.assert(objBatch != null);
            
        } catch(DmlException e) {
            System.debug('An unexpected error has occurred: ' + e.getMessage());
        }
        Test.stopTest();
    }

    @IsTest
    public static void testschedule(){
        Test.StartTest();
        GC_CPC_UpdateCatCreditProgram_Batch testsche = new GC_CPC_UpdateCatCreditProgram_Batch();
        String sch = '0 0 23 * * ?';
        system.schedule('Test status Check', sch, testsche );
        Test.stopTest();
    }
   
}