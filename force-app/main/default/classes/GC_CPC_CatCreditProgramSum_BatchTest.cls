@isTest
class GC_CPC_CatCreditProgramSum_BatchTest {
    
    @TestSetup
    static void setup() {
        
        Date currentDate = Date.today();
        Date futureDate;
        
        Account accountOne = new Account();
        accountOne.Name = 'Account One';
        accountOne.SOURCE__c = 'AU_CPC';
        accountOne.RecordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type');
        accountOne.CurrencyIsoCode = 'AUD';
        insert accountOne;    
        
        CPC_Prepaid_Program__c catCreditProgramOne = new CPC_Prepaid_Program__c();
        catCreditProgramOne.Source__c = 'AU_CPC';
        catCreditProgramOne.Country__c = 'AU';
        catCreditProgramOne.Name = 'Cat Credit Program One';
        catCreditProgramOne.CPC_Total_Issued_Program_Amount__c = 50000;
        catCreditProgramOne.CPC_Expiring_Soon_Count__c = null;
        catCreditProgramOne.CPC_Expiring_Soon_Amount__c = null;
        catCreditProgramOne.CurrencyIsoCode = 'AUD';
        insert catCreditProgramOne;
        
        List<CPC_Prepaid_Credit__c> catCreditRecords = new List<CPC_Prepaid_Credit__c>();
        
        futureDate = currentDate.addDays(25);
        CPC_Prepaid_Credit__c catCreditOne = new CPC_Prepaid_Credit__c();
        catCreditOne.Account__c = accountOne.Id;
        catCreditOne.CPC_Prepaid_Program__c = catCreditProgramOne.Id;
        catCreditOne.Source__c = 'AU_CPC';
        //catCreditOne.CPC_Amount_Spent__c = null;
        //catCreditOne.CPC_Amount_Remaining__c = null;
        catCreditOne.CPC_Expiration_Date__c = futureDate;
        catCreditOne.CurrencyIsoCode = 'AUD';
        //catCreditOne.CPC_Status__c = 'Active';
        catCreditOne.System_Cancellation_Date__c = System.today().addDays(-4);
        

        catCreditRecords.add(catCreditOne);
        
        futureDate = currentDate.addDays(70);
        CPC_Prepaid_Credit__c catCreditTwo = new CPC_Prepaid_Credit__c();
        catCreditTwo.Account__c = accountOne.Id;
        catCreditTwo.CPC_Prepaid_Program__c = catCreditProgramOne.Id;
        catCreditTwo.Source__c = 'AU_CPC';
        //catCreditTwo.CPC_Amount_Spent__c = null;
        //catCreditTwo.CPC_Amount_Remaining__c = null;
        catCreditTwo.CPC_Expiration_Date__c = futureDate;
        catCreditTwo.CurrencyIsoCode = 'AUD';
        //catCreditTwo.CPC_Status__c = 'Active';
        catCreditTwo.System_Cancellation_Date__c = System.today().addDays(4);
        
        catCreditRecords.add(catCreditTwo);
        
        insert catCreditRecords;

        // Expired Programs

        CPC_Prepaid_Program__c catCreditProgramTwo = new CPC_Prepaid_Program__c();
        catCreditProgramTwo.Source__c = 'AU_CPC';
        catCreditProgramTwo.Country__c = 'AU';
        catCreditProgramTwo.Name = 'Cat Credit Program Two';
        catCreditProgramTwo.CPC_Total_Issued_Program_Amount__c = 50000;
        catCreditProgramTwo.CPC_Expiring_Soon_Count__c = null;
        catCreditProgramTwo.CPC_Expiring_Soon_Amount__c = null;
        catCreditProgramTwo.CurrencyIsoCode = 'AUD';
        catCreditProgramTwo.CPC_Expiration_Date__c = System.today().addDays(-1);
       // catCreditProgramTwo.Status__c = 'Active';
        insert catCreditProgramTwo;

        CPC_Prepaid_Program__c catCreditProgramThree = new CPC_Prepaid_Program__c();
        catCreditProgramThree.Source__c = 'AU_CPC';
        catCreditProgramThree.Country__c = 'AU';
        catCreditProgramThree.Name = 'Cat Credit Program Three';
        catCreditProgramThree.CPC_Total_Issued_Program_Amount__c = 50000;
        catCreditProgramThree.CPC_Expiring_Soon_Count__c = null;
        catCreditProgramThree.CPC_Expiring_Soon_Amount__c = null;
        catCreditProgramThree.CurrencyIsoCode = 'AUD';
        catCreditProgramThree.CPC_Expiration_Date__c = System.today();
        //catCreditProgramThree.Status__c = 'Inactive';
        insert catCreditProgramThree;

        CPC_Prepaid_Program__c catCreditProgramFour = new CPC_Prepaid_Program__c();
        catCreditProgramFour.Source__c = 'AU_CPC';
        catCreditProgramFour.Country__c = 'AU';
        catCreditProgramFour.Name = 'Cat Credit Program Four';
        catCreditProgramFour.CPC_Total_Issued_Program_Amount__c = 50000;
        catCreditProgramFour.CPC_Expiring_Soon_Count__c = null;
        catCreditProgramFour.CPC_Expiring_Soon_Amount__c = null;
        catCreditProgramFour.CurrencyIsoCode = 'AUD';
        catCreditProgramFour.CPC_Expiration_Date__c = System.today().addDays(-5);
       // catCreditProgramFour.Status__c = 'Active';
        insert catCreditProgramFour;

    }
    
    @IsTest
    static void testBatchJob() {
        Boolean isOK=true;
        Test.startTest();
        try {
            User u = [SELECT ID FROM User WHERE Profile.Name ='System Administrator' AND IsActive = true LIMIT 1];
            System.runAs(u){
                GC_CPC_CatCreditProgramSummary_Batch objBatch = new GC_CPC_CatCreditProgramSummary_Batch('Cycle_1');
                DataBase.executeBatch(objBatch);                  
            }

        } catch(DmlException e) {
            isOK=false;
        }
        System.assert(isOk);
        Test.stopTest();

        List<CPC_Prepaid_Program__c> inactiveProg = [ SELECT Id, CPC_Expiration_Date__c, Status__c FROM CPC_Prepaid_Program__c WHERE CPC_Expiration_Date__c < :Date.today() ];
        for(CPC_Prepaid_Program__c inactive : inactiveProg){
            System.assertEquals('Inactive', inactive.Status__c, 'Status should be expired.');
        }
        
    }
    
    @IsTest
    public static void testScheduleJob(){
        Boolean isOK=true;
        Test.startTest();
        try {
            
            User u = [SELECT ID FROM User WHERE Profile.Name ='System Administrator' AND IsActive = true LIMIT 1];
            System.runAs(u){
                GC_CPC_CatCreditProgramSummary_Batch testsche = new GC_CPC_CatCreditProgramSummary_Batch('Cycle_1');
                String sch = '0 0 23 * * ?';
                system.schedule('Test status Check', sch, testsche );
            }
        } catch(DmlException e) {
            isOK=false;
        }
        System.assert(isOk);
        Test.stopTest();
    }
}