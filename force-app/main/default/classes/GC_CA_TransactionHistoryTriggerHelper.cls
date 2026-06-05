/*
<!--
- @author  Perficient
- @date    02 July 2021
- @group 
-
- @description
- This is trigger helper written for Transaction History Object's trigger GC_CA_TransactionHistoryTrigger
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 02 July 2021    CAT FI Perficient(Amit Behere, Amol Gawali)          Initial Creation 
-->
*/
public class GC_CA_TransactionHistoryTriggerHelper extends GC_CA_DomainLayer {
    public static final String VIRTUAL_ACCOUNT_TYPE_Id = AdminUtility.getAccountRecordTypeId('Virtual_Account_Type');
    public static final String INDIVIDUALACCOUNT = 'Individual';
    public static Final  String TRANSACTION_SETTING = 'GC_CA_TransactionHistoryFireOnNoChange';
    
    //When Transaction History Record inserted update the Virtual Account lookup on Transaction History Record
    public static void afterInsert(List < Transaction_History__c > transHistoryNewList) {
        try {
            Set < String > panSet = new Set < String > ();
            Set < String > vanSet = new Set < String > ();
            Set < Id > transIdSet = new Set < Id > ();
            
            //Extract Transaction History Records 
            for (Transaction_History__c transObj: transHistoryNewList) {
                
                if (!String.isBlank(transObj.VAN__c) && !String.isBlank(transObj.Transacting_Account_Number_TSYS__c) &&
                    String.isBlank(transObj.Virtual_Account__c)) {
                        vanSet.add(transObj.VAN__c);
                        panSet.add(transObj.Transacting_Account_Number_TSYS__c);
                        transIdSet.add(transObj.Id);
                    }
            }
            
            updateTransactionHistoryRecords(panSet, vanSet, transIdSet,new Set < Id > ());
        } catch (Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e, 'afterInsert', '');
            
        }
    }
    
    //When VAN__c is updated update the Virtual Lookup on Transaction History Record
    public static void afterUpdate(Map < Id, Transaction_History__c > oldTransHistoryMap, List < Transaction_History__c > transHistoryNewList) {
        try {
            Set < String > panSet = new Set < String > ();
            Set < String > vanSet = new Set < String > ();
            Set < Id > transIdSet = new Set < Id > ();
            Set < Id > resetVANSet = new Set < Id > ();
            //Boolean DO_NOTEXECUTE_LOGIC = UtilityCRMService.isTriggerEnabled(TRANSACTION_SETTING); 
            // System.debug('check DO_NOTEXECUTE_LOGIC---'+DO_NOTEXECUTE_LOGIC);
            //Extract Transaction History Records 
            for (Transaction_History__c transObj: transHistoryNewList) {
                Transaction_History__c oldRecord = oldTransHistoryMap.get(transObj.Id);
                if (oldRecord.VAN__c == null) {
                    if (!String.isBlank(transObj.VAN__c) && !String.isBlank(transObj.Transacting_Account_Number_TSYS__c)) {
                        vanSet.add(transObj.VAN__c);
                        panSet.add(transObj.Transacting_Account_Number_TSYS__c);
                        //transObj.Virtual_Account__c=null;
                        resetVANSet.add(transObj.Id);
                        transIdSet.add(transObj.Id);
                    }
                } else if (transObj.VAN__c == null) {
                    vanSet.add(transObj.VAN__c);
                    panSet.add(transObj.Transacting_Account_Number_TSYS__c);
                    //transObj.Virtual_Account__c=null;
                    resetVANSet.add(transObj.Id);
                    transIdSet.add(transObj.Id);
                } else if (!(oldRecord.VAN__c).equals(transObj.VAN__c) || String.isBlank(transObj.Virtual_Account__c)) {
                    if (!String.isBlank(transObj.VAN__c) && !String.isBlank(transObj.Transacting_Account_Number_TSYS__c)) {
                        vanSet.add(transObj.VAN__c);
                        panSet.add(transObj.Transacting_Account_Number_TSYS__c);
                        // transObj.Virtual_Account__c=null;
                        resetVANSet.add(transObj.Id);
                        transIdSet.add(transObj.Id);
                    }
                }
            }
            updateTransactionHistoryRecords(panSet, vanSet, transIdSet, resetVANSet);
            
        } catch (Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e, 'afterUpdate', '');
        }
    }
    
    //Update Transaction History Record after insert
    @Future
    public static void updateTransactionHistoryRecords(Set < String > panSet, Set < String > vanSet, Set < Id > transIdSet, Set < Id > resetVANSet) {
        try {
            Set<Id> uniqueIdSet = new Set<Id>();
            List < Transaction_History__c > transList = new List < Transaction_History__c > ();
            //Map<Id, Transaction_History__c> transMap=new Map<Id, Transaction_History__c>([SELECT ID, VAN__c,Transacting_Account_Number_TSYS__c, Virtual_Account__c FROM Transaction_History__c WHERE Id IN:transIdSet AND Account__r.Account_Classification_TSYS__c =: INDIVIDUALACCOUNT]);
            List < Transaction_History__c > transRecordList = [SELECT ID, VAN__c, Transacting_Account_Number_TSYS__c, Virtual_Account__c FROM Transaction_History__c WHERE Id IN: transIdSet AND Account__r.Account_Classification_TSYS__c =: INDIVIDUALACCOUNT];
            List < Account > accList = [SELECT Id, VAN__c, PAN__c, Name FROM Account WHERE PAN__c IN: panSet AND VAN__c IN: vanSet AND recordTypeId =: VIRTUAL_ACCOUNT_TYPE_Id AND VAN__c != null];
            
            System.debug('test record resetVANSet '+resetVANSet);
            //Update Transaction History Record with Virtual Account 
            for (Account accObj: accList) {
                for (Transaction_History__c transObj: transRecordList) {
                    System.debug('test record transObj.Id '+transObj.Id);
                    if (accObj.VAN__c.equals(transObj.VAN__c) && accObj.PAN__c.equals(transObj.Transacting_Account_Number_TSYS__c)) {
                        transObj.Virtual_Account__c = accObj.Id;
                        uniqueIdSet.add(transObj.Id);
                        transList.add(transObj);
                        
                    } 
                }
                
            }
            if(!resetVANSet.isEmpty()){
                for(Id removeIds : resetVANSet){
                    if(!uniqueIdSet.contains(removeIds))
                        transList.add(new Transaction_History__c(Id=removeIds,Virtual_Account__c=null));
                }
            }
            
            
            UPDATE transList;
        } catch (Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e, 'updateTransactionHistoryRecords', '');
        }
    }
    
}