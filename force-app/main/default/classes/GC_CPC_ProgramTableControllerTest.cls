@isTest
public with sharing class GC_CPC_ProgramTableControllerTest {        
    @isTest
    public static void getTestData() {
        //OEBS Standard User     
        User oebsUser = [SELECT Id, Name, Profile.Name FROM User WHERE Profile.Name = 'OEBS Standard Users' AND isActive = True AND Portal_Country__c = 'US' AND Id IN (
            SELECT AssigneeId 
            FROM PermissionSetAssignment 
            WHERE PermissionSet.Name = 'Cat_PrePaid_Credit_Master'
        ) LIMIT 1];
        
        boolean isInternational = false;
        
        System.runAs(oebsUser){
            String commAccountRecId = [SELECT Id, DeveloperName FROM RecordType WHERE DeveloperName = 'Commercial_Account_Type'][0].Id;
            String prodType = [SELECT MasterLabel, Product_Type__c FROM GC_CPC_Program_RecordType__mdt LIMIT 1][0].Product_Type__c;
            //Loyalty Account
            Account loyaltyAcct = new Account(
                Name='testLtyAccount',
                RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
                SOURCE__c='US_LTY',
                Account_Country__c='US',
                AccountNumber='908767890',
                RR_Total_Cat_Rewards_Balance__c = 500,
                ACCOUNT_EXT_ID__c='908767890_US_LTY',
                RR_Loyalty_Account_Status__c='Active'
            );
            insert loyaltyAcct;
            Account loyaltyAcct2 = new Account(
                Name='testLtyAccount',
                RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
                Account_Country__c='US',
                AccountNumber='908767892',
                RR_Total_Cat_Rewards_Balance__c = 500,
                ACCOUNT_EXT_ID__c='908767892_US_LTY',
                RR_Loyalty_Account_Status__c='Active'
            );
            insert loyaltyAcct2;
            
            //Additional Test Case
            Account tstProgram1 = new Account();
            tstProgram1.RecordTypeId = commAccountRecId;
            tstProgram1.RR_Loyalty_Account_ID__c = loyaltyAcct.Id;
            tstProgram1.Name = 'Test Program';
            tstProgram1.AccountNumber = String.valueOf(Math.random()) + 1;
            tstProgram1.Source__c = 'TSYS_US';
            tstProgram1.Product_Type_TSYS__c = prodType;
            tstProgram1.Lifetime_Rewards_Earned__c = null;
            insert tstProgram1;
            
            Account tstProgram2 = new Account();
            tstProgram2.RecordTypeId = commAccountRecId;
            tstProgram2.RR_Loyalty_Account_ID__c = loyaltyAcct.Id;
            tstProgram2.Name = 'Test Program';
            tstProgram2.AccountNumber = String.valueOf(Math.random()) + 1;
            tstProgram2.Source__c = 'TSYS_US';
            tstProgram2.Product_Type_TSYS__c = prodType;
            tstProgram2.Lifetime_Rewards_Spent__c = null;
            insert tstProgram2;
            
            Account tstProgram3 = new Account();
            tstProgram3.RecordTypeId = commAccountRecId;
            tstProgram3.Name = 'Test Program';
            tstProgram3.RR_Loyalty_Account_ID__c = loyaltyAcct.Id;
            tstProgram3.AccountNumber = String.valueOf(Math.random()) + 1;
            tstProgram3.Source__c = 'TSYS_US';
            tstProgram3.Product_Type_TSYS__c = prodType;
            tstProgram3.Lifetime_Rewards_Spent__c = 129234;
            tstProgram3.Lifetime_Rewards_Earned__c = 2141244;
            insert tstProgram3;
            
            CPC_Program_Access__c programAccessRecord1 = new CPC_Program_Access__c(
                User__c = oebsUser.Id,
                Program__c = tstProgram1.Id,
                CurrencyIsoCode = 'USD'
            );
            insert programAccessRecord1;
            
            CPC_Program_Access__c programAccessRecord2 = new CPC_Program_Access__c(
                User__c =  oebsUser.Id,
                Program__c = tstProgram2.Id,
                CurrencyIsoCode = 'USD'
            );
            insert programAccessRecord2;
            
            CPC_Program_Access__c programAccessRecord3 = new CPC_Program_Access__c(
                User__c =  oebsUser.Id,
                Program__c = tstProgram3.Id,
                CurrencyIsoCode = 'USD'
            );
            insert programAccessRecord3;
            
            Integer prgmLstSize = 0;
            Test.startTest();
            GC_CPC_ProgramTableController.ProgramsWrapper prgmList = GC_CPC_ProgramTableController.getProgramInfo('US');
            Test.stopTest();
            
            System.assertEquals('US', prgmList.naPrograms[0].Source__c, 'Matched');
        }
    }
    
    @isTest
    public static void getTestEmptyData() {
        List<Account> lstTstProgramsEmpty = new List<Account>();
        boolean isInternational = false;
        insert lstTstProgramsEmpty;
        Integer prgmEmptyListSize = 0;
        Test.startTest();
        GC_CPC_ProgramTableController.ProgramsWrapper prgmList2 = GC_CPC_ProgramTableController.getProgramInfo('US');
        Test.stopTest();
    }
    
    @isTest
    public static void getTestEmptyDataIntl() {
        boolean isInternational = true;
        
        //Test data for CPC_Prepaid_Program__c
        CPC_Prepaid_Program__c TEST_PROGRAM = new CPC_Prepaid_Program__c(
            Name = 'MX CPC Program',
            Source__c = 'MX_CPC',
            Country__c = 'MX',
            Program_Owner__c = 'Cat Financial',
            Facility_Code__c = 'SB',
            FPD_Legal_Entity__c = 'XYZ',
            Distribution_Expense_Code__c = 'Test'
        );
        insert TEST_PROGRAM;
        
        
        Test.startTest();
        GC_CPC_ProgramTableController.ProgramsWrapper prgmList2 = GC_CPC_ProgramTableController.getProgramInfo('MX');
        Test.stopTest();
        
        //System.assertEquals('MX', prgmList2.intPrograms[0].Source__c, 'Matched');
    }
    @isTest
    public static void getTestEmptyDataIntlEX() {
        boolean isInternational = true;
        
        
        Test.startTest();
        GC_CPC_ProgramTableController.ProgramsWrapper prgmList2 = GC_CPC_ProgramTableController.getProgramInfo('MX');
        Test.stopTest();
        
        //System.assertEquals('MX', prgmList2.intPrograms[0].Source__c, 'Matched');
    }
    @isTest
    static void testIsSandbox() {
        Test.startTest();
        Boolean result = GC_CPC_ProgramTableController.isSandbox();
        Test.stopTest();
        
    }
    
    
}