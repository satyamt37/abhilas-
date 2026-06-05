/**
 * @description: Test class for GC_CA_POS_SendEmailForCapturingTrxError 
 * @author: Anupam Shrivastava (Perficient)
 * @date: Mar 2026
 */
@isTest
public with sharing class GC_CA_POS_SendEmailForCapturingTrxTest {
    @testSetup
    static void setupData() {
        
        POS_Transactions__c testPOSTransaction = new POS_Transactions__c(
            Source_Database__c = 'TSYS_MX',
            Transacting_Account_Number__c = '9876543210',
            Transacting_Account_Name__c = 'Test Individual Account',
            Sub_Account_Number__c = '0123456789',
            Sub_Account_Name__c = 'Test Sub Account',
            Dealer_Code__c = 'DC123',
            Dealer_Location_Code__c = 'DC123'
        );
        insert testPOSTransaction;
        
        TA_Country__c testCountry = new TA_Country__c(
            Name = 'Test Country',
            Country_Code__c = 'US'
        );
        insert testCountry;

        List<POS_Transaction_Details__c> trxList = new List<POS_Transaction_Details__c>();
        for(Integer i=0; i < 5; i++) {
            trxList.add(new POS_Transaction_Details__c(
                Batch_Status__c = 'Capturing',
                Country__c = testCountry.Id,
                Capturing_Start_Time__c = System.now().addHours(-7),
                POS_Transaction_Number__c = testPOSTransaction.Id,
                Source_Database__c = 'TSYS_MX'
            ));
        }
        insert trxList;
    }

    @isTest
    static void testBatchExecution() {
        
        Test.startTest();
        GC_CA_POS_SendEmailForCapturingTrxError batch = new GC_CA_POS_SendEmailForCapturingTrxError(new List<String>{'TSYS_MX'});
        Id batchId = Database.executeBatch(batch);
        Test.stopTest();

        List<POS_Transaction_Details__c> updatedTrx = [SELECT Batch_Status__c FROM POS_Transaction_Details__c];
        for(POS_Transaction_Details__c trx : updatedTrx) {
            Assert.areEqual('SystemError', trx.Batch_Status__c, 'Status should be updated to SystemError');
        }

        Assert.areNotEqual(null, batchId, 'Batch job should have started');
    }

    @isTest
    static void testEmptyBatch() {
        // Clean up records to test empty scope
        delete [SELECT Id FROM POS_Transaction_Details__c];

        Test.startTest();
        GC_CA_POS_SendEmailForCapturingTrxError batch = new GC_CA_POS_SendEmailForCapturingTrxError(new List<String>{'TSYS_MX'});
        Database.executeBatch(batch);
        Test.stopTest();

        // Verify no updates occurred
        Integer count = [SELECT count() FROM POS_Transaction_Details__c WHERE Batch_Status__c = 'SystemError'];
        Assert.areEqual(0, count, 'No records should have been updated');
    }
}