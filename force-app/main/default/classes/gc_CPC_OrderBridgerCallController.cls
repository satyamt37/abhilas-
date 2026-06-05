/*
 * Author : Rajesh Meda
 * Description : Submits all the Cat Prepaid Credit Orders to Bridger With Order Aapproval status as Approved/Submitted and Screenign Status as Call Failed/Blank.
 * 
 */
public with sharing class gc_CPC_OrderBridgerCallController {
    public static final string SUBMITTED = 'Submitted';
    public static final string APPROVED = 'Approved';
    public static final string PASSED = 'Passed';
    public static final string PENDING_REVIEW = 'Pending Review';
    public static final string NOT_APPLICABLE = 'Not Applicable';
    
    @AuraEnabled
    public static void rerunScreening(){
        try {
            //52352
            GC_CPC_Parameter__mdt ordMDT = [select Id, BridgerBatchSize__c from GC_CPC_Parameter__mdt WITH USER_MODE limit 1];
            Boolean rerunScreening = true;
            Database.executeBatch(new gc_CPC_OrderBridgerCallBatch(rerunScreening),Integer.valueOf(ordMDT.BridgerBatchSize__c));
        } catch (Exception e) { throw new AuraHandledException(e.getMessage());}
    }
}