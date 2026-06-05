trigger GC_CPC_POS_TransactionTrigger on CPC_Prepaid_Credit_Transaction__c(before insert) {
    if (Trigger.isInsert) {
       
        for (CPC_Prepaid_Credit_Transaction__c xaction : Trigger.new) {
            /*CPC_Prepaid_Credit__c credit = [
                SELECT ID, CPC_Amount_Remaining__c
                FROM CPC_Prepaid_Credit__c WHERE ID = :xaction.CPC_Prepaid_Credit__c
            ];*/
            //if ((credit.CPC_Amount_Remaining__c + xaction.CPC_Transaction_Amount__c) < 0) {
            if ((xaction.Order_Amount_Remaining__c + xaction.CPC_Transaction_Amount__c) < 0) {
                // [SB]: This is the exact string gc_CPC_ProcessSale uses for error message
                xaction.addError('INSUFFICIENT_CAT_CREDIT_BALANCE');
            }
        }
    }
}