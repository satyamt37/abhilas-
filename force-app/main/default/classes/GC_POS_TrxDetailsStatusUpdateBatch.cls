/**
 *  Created By      :   Rajesh Meda
 *  Created Date    :   23-JUL-2024
 *  @description     :   1) Batch class runs at 4PM CST daily and will update all pos transaction detail records from Open Auth to Expired Auth Based on Auth Expiration Date is in past or not.
 * 
 *  @description     :   Initial Implementation.
 *******************************************************************************/
public with sharing class GC_POS_TrxDetailsStatusUpdateBatch implements Schedulable, Database.Batchable<sObject> {
    //Execute Method for Batch Class
    public void execute(SchedulableContext context) {
        Database.executeBatch(this);
    }

    //Get all Open Auth Status POS TRXs
    public Database.QueryLocator start(Database.BatchableContext bc) {

            string openAuth = API_POS_Constants.OPEN_AUTH;
            String query = 'SELECT Id, Transaction_Status__c, Auth_Expiration__c, Source_Database__c, Country__r.Country_Code__c FROM POS_Transaction_Details__c WHERE Transaction_Status__c =: openAuth WITH USER_MODE';
            return Database.getQueryLocator(query);
    
        
    }

    //Loop Through each Open Auth Status POS TRXs and 
    //Based on POS TRX Country or Country from Source Datebase, Check Auth Expiry Date is in past Compared to Country's Present Date
    //If Auth Expiry Date is in past, Update POS TRX Status to Expired Auth
    public void execute(Database.BatchableContext bc, List<sObject> scope) {
        List<POS_Transaction_Details__c> posTransactionDetails = (List<POS_Transaction_Details__c>) scope;
        List<POS_Transaction_Details__c> updateList = new List<POS_Transaction_Details__c>();
    
            for (POS_Transaction_Details__c posTransactionDetail : posTransactionDetails) {
                POS_Transaction_Details__c updatePOSDetail = new POS_Transaction_Details__c();
                String country = posTransactionDetail.Country__r.Country_Code__c;
                if(String.isBlank(country)){
                    country = posTransactionDetail.Source_Database__c.substringAfterLast('_');
                }
                Date authExpirationDate = posTransactionDetail.Auth_Expiration__c;
                Date todayInCountry = GC_Date_Utility.getTodaysDateByCountry(country);
                //System.debug('POS TRX Id: '+ posTransactionDetail.Id + ' Country:' + country + ' Auth Expiration Date: ' + posTransactionDetail.Auth_Expiration__c + ' todayInCountry: ' + todayInCountry);
                if (authExpirationDate <= todayInCountry) {
                    updatePOSDetail.Id = posTransactionDetail.Id;
                    updatePOSDetail.Transaction_Status__c = API_POS_Constants.EXPIRED_AUTH;
                    updateList.add(updatePOSDetail);
                }
            }

            update as user updateList;
        
    }
    //This is the finish function
    public void finish(Database.BatchableContext bc) {
        //No logic here
    }
}