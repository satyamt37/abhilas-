/**
 *  Created By      :   Rajesh Meda
 *  Created Date    :   23-JUL-2024
 *  Description     :   Test class for GC_POS_TrxDetailsStatusUpdateBatch.
 *******************************************************************************/
@isTest
public with sharing class GC_POS_TrxDetailsStatusUpdateBatchTest {
    @testSetup
    Static void setup() {
        // Create test data
        List<TA_Country__c> countries = new List<TA_Country__c> ();
        TA_Country__c us = new TA_Country__c(Name = 'US', Country_Code__c = 'US');
        countries.add(us);

        TA_Country__c au = new TA_Country__c(Name = 'AU', Country_Code__c = 'AU');
        countries.add(au);

        TA_Country__c ind = new TA_Country__c(Name = 'IN', Country_Code__c = 'IN');
        countries.add(ind);

        TA_Country__c mx = new TA_Country__c(Name = 'MX', Country_Code__c = 'MX');
        countries.add(mx);

        insert countries;

        POS_Transactions__c posTransactions = new POS_Transactions__c();
        posTransactions.Source_Database__c = 'TSYS_US';
        posTransactions.Transacting_Account_Number__c = '9876543210';
        posTransactions.Transacting_Account_Name__c = 'Test Individual Account';
        posTransactions.Sub_Account_Number__c = '0123456789';
        posTransactions.Sub_Account_Name__c = 'Test Sub Account';
        insert posTransactions;

        List<POS_Transaction_Details__c> posTrxs = new List<POS_Transaction_Details__c> ();
        POS_Transaction_Details__c usPosTrx = new POS_Transaction_Details__c(
            Transaction_Status__c = API_POS_Constants.OPEN_AUTH,
            Auth_Expiration__c = Date.today().addDays(-1),
            Country__c = us.Id,
            POS_Transaction_Number__c = posTransactions.Id
        );
        posTrxs.add(usPosTrx);

        POS_Transaction_Details__c usPosTrx2 = new POS_Transaction_Details__c(
            Transaction_Status__c = API_POS_Constants.OPEN_AUTH,
            Auth_Expiration__c = Date.today().addDays(1),
            Country__c = us.Id,
            POS_Transaction_Number__c = posTransactions.Id
        );
        posTrxs.add(usPosTrx2);

        POS_Transaction_Details__c mxPosTrx = new POS_Transaction_Details__c(
            Transaction_Status__c = API_POS_Constants.OPEN_AUTH,
            Auth_Expiration__c = Date.today().addDays(-1),
            Source_Database__c = 'TSYS_MX',
            POS_Transaction_Number__c = posTransactions.Id
        );
        posTrxs.add(mxPosTrx);

        POS_Transaction_Details__c inPosTrx = new POS_Transaction_Details__c(
            Transaction_Status__c = API_POS_Constants.OPEN_AUTH,
            Auth_Expiration__c = Date.today().addDays(-1), 
            Country__c = ind.Id,
            POS_Transaction_Number__c = posTransactions.Id
        );
        posTrxs.add(inPosTrx);

        POS_Transaction_Details__c auPosTrx = new POS_Transaction_Details__c(
            Transaction_Status__c = API_POS_Constants.OPEN_AUTH,
            Auth_Expiration__c = Date.today().addDays(-1),
            Country__c = au.Id,
            POS_Transaction_Number__c = posTransactions.Id
        );
        posTrxs.add(auPosTrx);

        insert posTrxs;
    }

    @isTest
    Static void testBatchJob() {
        // Run the batch job
        Test.startTest();
        GC_POS_TrxDetailsStatusUpdateBatch batchJob = new GC_POS_TrxDetailsStatusUpdateBatch();
        Database.executeBatch(batchJob);
        Test.stopTest();

        // Verify the results
        List<POS_Transaction_Details__c> posTrxs = [
            SELECT Id, Transaction_Status__c
            FROM POS_Transaction_Details__c
        ];

        List<POS_Transaction_Details__c> expiredPOSTRXs = new List<POS_Transaction_Details__c>();
        List<POS_Transaction_Details__c> activePOSTRXs = new List<POS_Transaction_Details__c> ();

        for (POS_Transaction_Details__c posTrx : [SELECT Id, Transaction_Status__c FROM POS_Transaction_Details__c]) {
            if(posTrx.Transaction_Status__c == API_POS_Constants.EXPIRED_AUTH) {
                expiredPOSTRXs.add(posTrx);
            } else {
                activePOSTRXs.add(posTrx);
            }
        }

        // Expired Auth posTrx count should be 4
        System.assertEquals(4, expiredPOSTRXs.size(), 'Expired Auth posTrx count should be 4');
        // Open Auth posTrx count should be 1
        System.assertEquals(1, activePOSTRXs.size(), 'Open Auth posTrx count should be 1');
    }
}