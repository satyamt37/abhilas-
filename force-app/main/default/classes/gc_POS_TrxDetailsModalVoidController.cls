/**
 *  Created By      :   Sanfiya Begum
 *  Created Date    :   2024-06-24
 *  @description    :   This class handles the void functionality present in 
 * Transaction Details Modal on click of row item from gc_CPC_POS_TransactionFilter datatable
 ******************************************************************************
 * Date             Developer                               Description       
 ******************************************************************************
 * 2024-06-24     CAT FI Perficient ( Sanfiya Begum)       Initial Creation
 * 2024-08-22	  CAT FI Perficient ( Dimpy Rangari)       Under US 47411, if Trasaction_Type == Return, transaction should not call tsys- directly update the record
 * */
public with sharing class gc_POS_TrxDetailsModalVoidController {
    @AuraEnabled
    public static String voidTrx(String postrxDetailId) { 
        

        // Get the latest transaction details for the given transaction ID
        List<POS_Transaction_Details__c> posTransactionDetails = GC_POS_TrxDetailsModalController.getTransactionDetail(postrxDetailId);
        // Check if transaction details are found
        if (posTransactionDetails.isEmpty()) {
            return null;
        }
        // Void the existing authorization
        string resultResponse = '';
        // Added by SM August 21 2024
       // String voidAuthStatus = posTransactionDetails[0].Transaction_Type__c == 'Return'?'Success':GC_POS_TrxDetailsModalController.voidAuthorization(posTransactionDetails[0]); //US 47411
        String voidAuthStatus = posTransactionDetails[0].Transaction_Type__c == 'Return'?'Success':GC_POS_TrxDetailsModalController.voidAuthorizationNew(posTransactionDetails[0]); //US 47411 
       // String voidAuthStatus = GC_POS_TrxDetailsModalController.voidAuthorization(posTransactionDetails[0]);
       // System.debug('voidAuthStatus' + voidAuthStatus);
        if(voidAuthStatus=='Success')
        {
            POS_Transaction_Details__c posTransDetailUpdate = new POS_Transaction_Details__c();
            list<POS_Transaction_Details__c> lstPosTransDetailUpdate = new list<POS_Transaction_Details__c>();
            list<POS_Transaction_Details__c> lstPosTransDetailInserted = new list<POS_Transaction_Details__c>();
            posTransDetailUpdate.Id = posTransactionDetails[0].Id;
            posTransDetailUpdate.Batch_Status__c = '';
            posTransDetailUpdate.Transaction_Status__c = API_POS_Constants.VOIDED;

            /* START: Added code under 45805 */
            User usr = [SELECT Id, ContactId FROM User WHERE Id =: UserInfo.getUserId() WITH USER_MODE];
            List<POS_Dealer_Locations__c> posAccessList = [SELECT Id, Contact__c, Dealer_Location_Name__c,Dealer_Location__c,Dealer_Name__c,Dealer_Location_Code__c FROM POS_Dealer_Locations__c WHERE Contact__c =: usr.ContactId WITH USER_MODE];
            for(POS_Dealer_Locations__c loc : posAccessList){
                if(loc.Dealer_Location__c == posTransactionDetails[0].Dealer_Location__c){
                    lstPosTransDetailUpdate.add(posTransDetailUpdate);
                }
            }
            /* END: Added code under 45805 */

            //lstPosTransDetailUpdate.add(posTransDetailUpdate);
            if(!lstPosTransDetailUpdate.isEmpty()){
                SObjectAccessDecision updatePosTrxDetail = Security.stripInaccessible(
                    AccessType.UPDATABLE,
                    lstPosTransDetailUpdate
                );
                /* START: Modified code under 45805 */
                GC_POS_SystemContext.executeDML(updatePosTrxDetail.getRecords(), false,false,true);
                /* update updatePosTrxDetail.getRecords();
                lstPosTransDetailInserted=updatePosTrxDetail.getRecords(); */
                // Loop through the inserted transaction details and add their IDs to the set
                for(SObject insertedTransactionDetails: updatePosTrxDetail.getRecords()){
                    POS_Transaction_Details__c record = (POS_Transaction_Details__c)insertedTransactionDetails;
                    lstPosTransDetailInserted.add(record);
                }
                /* END: Modified code under 45805 */
            }
            if(!lstPosTransDetailInserted.isEmpty()){
                resultResponse='Success';
            }
            GC_POS_GenerateIntegrationLogs.insertLogsAsync(); 
        }
        else
        {
            resultResponse=voidAuthStatus;
        }

        return resultResponse;
    }
    
}