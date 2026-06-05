/**
 *  Created By      :   Anupam Shrivastava/ Dimpy Rangari -- [Perficient]
 *  Created Date    :   2025-12-08
 *  @description    :   allows flexibility to insert list of POS Transaction Details records if partial failure occurs, 
  						and re-insert them by handling exception/bad-data 
**/

public with sharing class GC_POS_CreatePOSTransactionsWithRetry {

    public static List<POS_Transaction_Details__c> insertTrxDetails(List<POS_Transaction_Details__c> transactionDetailsList) {
        List<POS_Transaction_Details__c> successfulposTrx = new List<POS_Transaction_Details__c>();
        List<POS_Transaction_Details__c> retryposTrx = new List<POS_Transaction_Details__c>(transactionDetailsList);

        while (!retryposTrx.isEmpty()) {
           // System.debug('retryposTrx ===>'+retryposTrx);

           // Database.SaveResult[] results = Database.insert(retryposTrx, false);
            trxUtility obj = new trxUtility();
            Database.SaveResult[] results = obj.createTrx(retryposTrx, false);
            
            List<POS_Transaction_Details__c> newRetryList = new List<POS_Transaction_Details__c>();

            for (Integer i = 0; i < results.size(); i++) {
                if (results[i].isSuccess()) {
                    successfulposTrx.add(retryposTrx[i]);
                } else {
                    POS_Transaction_Details__c badData = retryposTrx[i];
                    List<String> errorMessages = new List<String>();
                    List<String> fieldstoClear = new List<String>();

                    // Collect error fields and messages
                    for (Database.Error err : results[i].getErrors()) {
                      //  System.debug('Fields causing error: ' + err.getFields());
                        fieldstoClear.addAll(err.getFields());
                        errorMessages.add(err.getMessage());
                      //  System.debug('Error message: ' + err.getMessage());
                    }
                    if(String.isNotBlank(badData.User_Input_Exception_Data__c)){
                        badData.User_Input_Exception_Data__c += String.join(errorMessages, '\n');
                    }
                    else {
                        badData.User_Input_Exception_Data__c = String.join(errorMessages, '\n');
                    }
                   // System.debug('badData.User_Input_Exception_Data__c >>' + badData.User_Input_Exception_Data__c);
                    badData.Transaction_Status__c = 'SystemError';
					badData.Batch_Status__c = '';
                    // Remove invalid fields if nillable
                    Schema.DescribeSObjectResult d = badData.getSObjectType().getDescribe();
                    Map<String, Schema.SObjectField> fieldsMap = d.fields.getMap();
                    for (String apiName : fieldstoClear) {
                        Schema.DescribeFieldResult fdesc = fieldsMap.get(apiName).getDescribe();
                        if (fdesc != null && fdesc.isNillable()) {
                            badData.put(apiName, null);
                        }
                    }
                   // System.debug('badData ===>'+badData);
                    newRetryList.add(badData);
                }
            }

          //  System.debug('newRetryList ===>'+newRetryList);
            retryposTrx = newRetryList;
        }

        if (!retryposTrx.isEmpty()) {
            System.debug('Some records could not be inserted after retries.');
        } else {
            System.debug('All records inserted successfully.');
        }
        return successfulposTrx;
    }
  
    
    //Inserting POS_Transaction_Details using 'without sharing' and System Context to avoid error INSUFFICIENT_ACCESS_ON_CROSS_REFERENCE_ENTITY, 
    //insufficient access rights on cross-reference id: a3v7X000000AbAw: []
    private without sharing class trxUtility {
        private Database.SaveResult[] createTrx(List<POS_Transaction_Details__c> retryposTrx, Boolean allOrNone){
            return Database.insert(retryposTrx, allOrNone, AccessLevel.SYSTEM_MODE);
        }
    }
}