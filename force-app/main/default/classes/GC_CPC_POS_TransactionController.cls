public with sharing class GC_CPC_POS_TransactionController {
    // Commenting out as not in use will delete in later release : US 52647
   /* @AuraEnabled
    public static void createTransaction(
        String sourceDatabase
    ){
        // TODO: Master-Detail relationship with CPC_Prepaid_Credit__c and CPC_Prepaid_Credit_POS_Order__c
        //CPC_Prepaid_Credit__c ppc = new CPC_Prepaid_Credit__c();
        CPC_Prepaid_Credit_Transaction__c xaction = new CPC_Prepaid_Credit_Transaction__c(
            Source__c = sourceDatabase
        );
        //new TransactionUtil().createTransactionShare(posOrder);
    }
    
    // Trampoline to "bounce" up into "with sharing" context
    without sharing class TransactionUtil {
        public void createTransactionShare(CPC_Prepaid_Credit_Transaction__c xaction) {
            try {
                if(Schema.sObjectType.CPC_Prepaid_Credit_Transaction__c.isCreateable()){
                    Database.insert(xaction, AccessLevel.USER_MODE);
                } else{
                    System.debug('User does not have create access on CPC_Prepaid_Credit_Transaction__c');
                    throw new AuraHandledException('Error');
                }
            } catch(Exception e) {
                System.debug(Logginglevel.ERROR, e.getMessage());
                System.debug(Logginglevel.INFO, e.getStackTraceString());
                throw new AuraHandledException(e.getMessage());
            } 
        }
    }*/
}