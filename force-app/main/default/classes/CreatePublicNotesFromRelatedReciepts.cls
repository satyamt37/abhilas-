global with sharing class CreatePublicNotesFromRelatedReciepts implements Database.Batchable<sObject>, Database.stateful {
    global Map<String, RelatedListWrapper> mapOfRecieptDateAndAmount = new Map<String, RelatedListWrapper>();
    global Database.QueryLocator start(Database.BatchableContext bc) {
        PublicNotesFromRelatedReciepts__mdt queryMdt = [SELECT Id, Receipt_Date__c, Query_Switch__c FROM PublicNotesFromRelatedReciepts__mdt where label = 'Receipt Date' WITH USER_MODE LIMIT 1];
        Date recieptDate = queryMdt.Receipt_Date__c;
        //ALM3346 - Keith Baker 5/22
        //Added Receipt_Number__c to Query
        String queryToBeExecuted;
        if(queryMdt.Query_Switch__c) {
            queryToBeExecuted = 'SELECT Id, Receipt_Number__c, CurrencyIsoCode, Receipt_Status__c, Receipt_State__c, Amount__c, Contract__c, contract__r.name, Receipt_Date__c, Comments__c  from Related_Receipts__c where Receipt_Date__c >=: recieptDate and Amount__c < 0';
        } else {
            queryToBeExecuted = 'SELECT Id, Receipt_Number__c, CurrencyIsoCode, Receipt_Status__c, Receipt_State__c, Amount__c, Contract__c, contract__r.name, Receipt_Date__c, Comments__c, Cash_Applied_Date__c  from Related_Receipts__c where Receipt_Date__c >=: recieptDate and Amount__c < 0 and contract__r.Updated_Applied_Amount__c = true order by CreatedDate desc';
        }
        return Database.getQueryLocator(queryToBeExecuted);
    }
    global void execute(Database.BatchableContext bc, List<Related_Receipts__c> records){
        system.debug('@@@ '+ records);
        //Map<Id, RelatedListWrapper> mapOfRecieptDateAndAmount = new Map<Id, RelatedListWrapper>();
        String recStatus = '';
        String recState = '';
        String RecieptDateLabel = '';
        String OnContractLabel = '';
        String BankCodeLabel = '';
        
        for(PublicNotesFromRelatedReciepts__mdt rec : [SELECT Id, Receipt_Date__c, value__c, label FROM PublicNotesFromRelatedReciepts__mdt]) {
            if(rec.label == 'Reciept State') {
                recState = rec.Value__c;
            } else if(rec.label == 'Reciept Status') {
                recStatus = rec.Value__c;
            }else if(rec.label == 'RecieptDateLabel') {
                RecieptDateLabel = rec.Value__c;
            } else if(rec.label == 'OnContractLabel') {
                OnContractLabel = rec.Value__c;
            } else if(rec.label == 'BankCodeLabel') {
                BankCodeLabel = rec.Value__c;
            }
        }
        if(records.size()>0){
            for(Related_Receipts__c rec : records) {
                try{
                    if(String.isNotBlank(rec.Receipt_Status__c) && String.isNotBlank(rec.Receipt_State__c) && Date.valueOf(rec.Cash_Applied_Date__c) != null){
                        
                        if(recStatus.contains(rec.Receipt_Status__c) && rec.Receipt_State__c == recState && rec.Comments__c != '' && rec.Amount__c < 0) {
                            // string sId = rec.Contract__c + '_'+ string.valueOf(rec.Receipt_Date__c);
                            string sId = rec.Contract__c + '_'+ string.valueOf(rec.Receipt_Date__c) + '_'+ rec.Receipt_Status__c;
                           
                            if(mapOfRecieptDateAndAmount.get(sId) != NULL) {
                                if(rec.Cash_Applied_Date__c >= mapOfRecieptDateAndAmount.get(sId).cashAppDate ){
                                    RelatedListWrapper recWrp = mapOfRecieptDateAndAmount.get(sId);
                                    recWrp.contractId = rec.Contract__c;
                                    recWrp.cashAppDate = Date.valueOf(rec.Cash_Applied_Date__c);
                                    recWrp.amt = (recWrp.amt + rec.Amount__c);
                                    recWrp.recieptDate = rec.Receipt_Date__c;
                                    mapOfRecieptDateAndAmount.remove(sId);
                                    mapOfRecieptDateAndAmount.put(sId, recWrp);
                                }
                            } else {
                                RelatedListWrapper recWrp= new RelatedListWrapper();
                                recWrp.amt = rec.Amount__c;
                                recWrp.cashAppDate = Date.valueOf(rec.Cash_Applied_Date__c);
                                recWrp.recVal = rec;
                                recWrp.contractId = rec.Contract__c;
                                recWrp.recieptDate = rec.Receipt_Date__c;
                                mapOfRecieptDateAndAmount.put(sId, recWrp);
                            }
                        }
                    }
                }catch( exception ex){
                    system.debug('error :'+ ex.getMessage());
                }
            }
        }
    }    
    global void finish(Database.BatchableContext bc){
        /*
        String RecieptDateLabel = '';
        String OnContractLabel = '';
        String BankCodeLabel = '';
        String subjectLine = '';
        
        for(PublicNotesFromRelatedReciepts__mdt rec : [SELECT Id, Receipt_Date__c, value__c, label FROM PublicNotesFromRelatedReciepts__mdt]) {
            if(rec.label == 'RecieptDateLabel') {
                RecieptDateLabel = rec.Value__c;
            } else if(rec.label == 'OnContractLabel') {
                OnContractLabel = rec.Value__c;
            } else if(rec.label == 'BankCodeLabel') {
                BankCodeLabel = rec.Value__c;
            } else if (rec.label == 'Subject'){
                subjectLine = rec.Value__c;
            }
        }
        set<Id> cIds = new set<Id>();
        for(String sId: mapOfRecieptDateAndAmount.keySet()){
            Id str = id.valueof(sId.split('_')[0]);
            cIds.add(str);
        }
        Map<Id, Contract_c__c> mapOfContracts = new Map<Id, Contract_c__c>([SELECT Id, Account__c FROM Contract_c__c WHERE ID IN: cIds]);
		//Delete [select id from public_note__c where Contract__c IN : cIds];
		Map<String, public_note__c> pubNoteMap = new Map<String, Public_note__c>();
        for(public_note__c p : [select id, ReceiptID__c, Subject__c, Contract__c, Account__c, Comments__c from public_note__c where Contract__c IN : cIds]){
            pubNoteMap.put(p.ReceiptID__c, p);
        }
        List<Public_Note__c> lstOFPublicNotes = new List<Public_Note__c>();
        for(String sId : mapOfRecieptDateAndAmount.keySet()) {
            Id cotractId = mapOfRecieptDateAndAmount.get(sId).ContractId;
            Public_Note__c pub = null; 
            if(pubNoteMap.containsKey(sid)){
                pub = pubNoteMap.get(sid);
            } else {
                pub = new Public_Note__c();
                pub.Account__c = mapOfContracts.get(cotractId).Account__c;
            }
            pub.Contract__c = cotractId;
            //ALM3446 - Keith Baker 5/22
            pub.ReceiptID__c = sId;
            pub.Subject__c = subjectLine;
            String receiptNumber = mapOfRecieptDateAndAmount.get(sId).recVal.Receipt_Number__c;
            pub.Comments__c = (String.isNotBlank(receiptNumber) ? receiptNumber : '') + ' ' + RecieptDateLabel +' ' + mapOfRecieptDateAndAmount.get(sId).recVal.Receipt_Date__c.format()+ ' ' +OnContractLabel+mapOfRecieptDateAndAmount.get(sId).recVal.Contract__r.name+' for ' + BankCodeLabel+' ' +mapOfRecieptDateAndAmount.get(sId).recVal.Comments__c;            //ALM3346
            lstOFPublicNotes.add(pub);
        }
        Database.upsert(lstOFPublicNotes);
        //Added for ALM 3483 by Avinash Starts
        for(Contract_c__c rec : mapOfContracts.values()) {
            rec.Updated_Applied_Amount__c = false;
        }
        Database.update(mapOfContracts.values());
        //Added for ALM 3483 by Avinash Ends
        */
        Database.executebatch(new CreatePublicNotesFromContracts(mapOfRecieptDateAndAmount));
    }  
    

}