public with sharing class CreatePublicNotesFromContracts implements Database.Batchable<sObject>, Database.stateful {
    public  set<Id> cIds = new  set<Id>();
    public String RecieptDateLabel = '';
    public String OnContractLabel = '';
    public String BankCodeLabel = '';
    public String subjectLine = '';
    public Map<String, RelatedListWrapper> mapOfRecieptDateAndAmount  = new Map<String, RelatedListWrapper>();
    public CreatePublicNotesFromContracts(Map<String, RelatedListWrapper> mapOfRecieptDateAndAmountParam){
        for(PublicNotesFromRelatedReciepts__mdt rec : [SELECT Id, Receipt_Date__c, value__c, label FROM PublicNotesFromRelatedReciepts__mdt WITH USER_MODE]) {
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
        mapOfRecieptDateAndAmount = mapOfRecieptDateAndAmountParam;
        for(String sId: mapOfRecieptDateAndAmountParam.keySet()){
            Id str = id.valueof(sId.split('_')[0]);
            cIds.add(str);
        }
    }
    public Database.QueryLocator start(Database.BatchableContext bc) {
        
        return Database.getQueryLocator([SELECT Id, Account__c FROM Contract_c__c WHERE ID IN: cIds WITH USER_MODE]);
    }
    public void execute(Database.BatchableContext bc, List<Contract_c__c> records){
        Map<Id, Contract_c__c> mapOfContracts = new Map<Id, Contract_c__c>();
        for(Contract_c__c contract: records){
            if(!mapOfContracts.containsKey(contract.Id) && contract.account__c != Null)
                mapOfContracts.put(contract.Id, contract);
        }
        //Delete [select id from public_note__c where Contract__c IN : cIds];
        Map<String, public_note__c> pubNoteMap = new Map<String, Public_note__c>();
        for(public_note__c p : [select id, ReceiptID__c, Subject__c, Contract__c, Account__c, Comments__c from public_note__c where Contract__c IN : cIds WITH USER_MODE]){
            pubNoteMap.put(p.ReceiptID__c, p);
        }
        
        List<Public_Note__c> lstOFPublicNotes = new List<Public_Note__c>();
        for(String sId : mapOfRecieptDateAndAmount.keySet()) {
            Id cotractId = mapOfRecieptDateAndAmount.get(sId).ContractId;
            if(mapOfContracts.get(cotractId)!= Null && mapOfContracts.get(cotractId).Account__c != Null){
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
        }
        if(!lstOfPublicNotes.isEmpty())
         Database.upsert(lstOFPublicNotes);
        //Added for ALM 3483 by Avinash Starts
        for(Contract_c__c rec : mapOfContracts.values()) {
            rec.Updated_Applied_Amount__c = false;
        }
        if(!mapOfContracts.isEmpty())
       	 Database.update(mapOfContracts.values());
        //Added for ALM 3483 by Avinash Ends
    }
    public void finish(Database.BatchableContext bc){
    }
}