/*
* Author: Niraj Baghele (Perficient)
* 05/09/2023
* Description : Update Cat Credit Program Fields (Remaining Program Amount, Expiring Soon Count, Expiring Soon Amount).
* 
*/

public with sharing class GC_CPC_UpdateCatCreditProgram_Batch  implements Database.Batchable<sObject>, Database.Stateful, Schedulable {
    
    public void execute(SchedulableContext ctx){
        GC_CPC_UpdateCatCreditProgram_Batch btch = new GC_CPC_UpdateCatCreditProgram_Batch();
        database.executeBatch(btch,500);
    }
    public Database.QueryLocator start(Database.BatchableContext bc)
    {
        /* Manage 'Cat Credit Program' object fields for query */
        return Database.getQueryLocator([SELECT Id, Name,CPC_Total_Program_Amount__c,  CPC_Remaining_Program_Amount__c, CPC_Expiring_Soon_Count__c, CPC_Expiring_Soon_Amount__c FROM CPC_Prepaid_Program__c WITH USER_MODE]);
    }
    public void execute(Database.BatchableContext bc, List<CPC_Prepaid_Program__c> catCreditProgramList)
    {
        try {
            /* This collection in use to Iterate ‘Cat Credit Program’ and ‘Cat Credit’ records for process */
            List<CPC_Prepaid_Program__c> objCatCreditProgram = new List<CPC_Prepaid_Program__c>([
                SELECT Id, CPC_Total_Program_Amount__c, CPC_Remaining_Program_Amount__c, CPC_Expiring_Soon_Count__c, CPC_Expiring_Soon_Amount__c, (
                    SELECT Id, CPC_Prepaid_Program__c, CPC_Amount_Spent__c, CPC_Amount_Remaining__c, CPC_Expiration_Date__c 
                    FROM Prepaid_Credits__r)
                FROM CPC_Prepaid_Program__c where Id IN :catCreditProgramList WITH SECURITY_ENFORCED
            ]);
            
            Id catCreditProgramId = null;
            Decimal catCreditAmountSpent = 0;
            Decimal catCreditAmountRemaining = 0;
            Decimal catCreditProgramTotalAmount = 0;
            Decimal calculatedAmount = 0;
            Integer catCreditCount = 0;
            Date currentDate = Date.today();
            Date futureDate = currentDate.addDays(60);
            
            /* Iteration to get records info from Cat Credit Program object */
            for(CPC_Prepaid_Program__c catCreditProgramRec : objCatCreditProgram){
                catCreditProgramId = catCreditProgramRec.Id;
                catCreditProgramTotalAmount = catCreditProgramRec.CPC_Total_Program_Amount__c;
                /* Iteration to get Cat Credit records info from associate Cat Credit Program */
                for(CPC_Prepaid_Credit__c catCreditRec : catCreditProgramRec.Prepaid_Credits__r){
                    catCreditAmountSpent += catCreditRec.CPC_Amount_Spent__c;
                    
                    /* Checking Expiration Date is within 60 days */
                    if(currentDate < catCreditRec.CPC_Expiration_Date__c && futureDate > catCreditRec.CPC_Expiration_Date__c){
                        catCreditCount += 1;
                        catCreditAmountRemaining += catCreditRec.CPC_Amount_Remaining__c;
                    }
                    //System.debug('[#] ExpirationDate: ' + catCreditRec.CPC_Expiration_Date__c);
                }
                if(catCreditProgramTotalAmount != null){
                    calculatedAmount = catCreditProgramTotalAmount + catCreditAmountSpent;
                }
                
                //  System.debug(
                //      '[#] CurrentDate: ' + Date.today() + '\n'
                //      + '[#] futureDate: ' + futureDate + '\n'
                //      + '[#] catCreditProgramId: ' + catCreditProgramId + '\n'
                //      + '[#] catCreditAmountSpent: ' + catCreditAmountSpent + '\n'
                //      + '[#] catCreditAmountRemaining: ' + catCreditAmountRemaining + '\n'
                //      + '[#] catCreditProgramTotalAmount: ' + catCreditProgramTotalAmount + '\n'
                //      + '[#] catCreditCount: ' + catCreditCount + '\n'
                //      + '[#] calculatedAmount: ' + calculatedAmount + '\n'
                //  );
                
                /* Assigning final values for records to update   */
                catCreditProgramRec.CPC_Remaining_Program_Amount__c = calculatedAmount;
                catCreditProgramRec.CPC_Expiring_Soon_Count__c = catCreditCount;
                catCreditProgramRec.CPC_Expiring_Soon_Amount__c = catCreditAmountRemaining;
                
                /* Re-setting values for new calculation after each Cat Credit Program */
                catCreditAmountSpent = 0;
                catCreditAmountRemaining = 0;
                catCreditCount = 0;
                calculatedAmount = 0;
            }
            
            /* Performing DML operation  */
            //System.debug('[#] objCatCreditProgram: ' + objCatCreditProgram);
            //Database.update(objCatCreditProgram,false);
            
            // Update the records in List
            Database.SaveResult [] updateResultList = Database.update(objCatCreditProgram, false);
            
            // Iterate each result
            for(Database.SaveResult successRecords : updateResultList){
                if(successRecords.isSuccess()){
                    // Ids of successful records
                    System.debug('Successfully updated Records'); 
                }
                for(Database.Error recordsErr : successRecords.getErrors()) {
                    System.debug('The following error has occurred.');
                    //System.debug(recordsErr.getStatusCode() + ': ' + recordsErr.getMessage());
                }
            }
        } catch(DmlException e) {
            System.debug('An unexpected error has occurred');
        }
    }
    public void finish(Database.BatchableContext bc)
    {}
}