global class CreatePublicNotesFromOpenBillables implements Database.Batchable<sObject> {
    global Database.QueryLocator start(Database.BatchableContext bc) {
        Open_Billables_Public_Notes__mdt queryMdt = [SELECT Id, Receipt_Date__c FROM Open_Billables_Public_Notes__mdt where label = 'DuedateOpenBillable' LIMIT 1];
        Date recieptDate = queryMdt.Receipt_Date__c;
        return Database.getQueryLocator(' SELECT Id, Invoice_Amount__c, Invoice_Number__c, Contract__c, Contract__r.name, Contract__r.Account__c, CurrencyIsoCode from Open_Billables__c where Invoice_Amount__c = 25 and Stream_Type__c = \'CAT BANK FEE\' and Contract__r.name != null and Due_Date__c >=: recieptDate ' );
    }
    global void execute(Database.BatchableContext bc, List<Open_Billables__c> records){
        System.debug('### records '+records);
        String recSubject = '';
        String recBody = '';
        for(Open_Billables_Public_Notes__mdt rec : [SELECT Id, value__c, label FROM Open_Billables_Public_Notes__mdt]) {
            if(rec.label == 'Subject') {
                recSubject = rec.Value__c;
            } else if(rec.label == 'Body') {
                recBody = rec.Value__c;
            }
        }
        Set<Id> setOfId  = new Set<Id>(); // Added for eliminate Duplicate Publicnotes Started
        Map<Id, String> mapOfOBAndInId = new Map<Id, String>();
        for(Open_Billables__c rec : records) {
            setOfId.add(rec.contract__c);
            mapOfOBAndInId.put(rec.Contract__c, rec.Invoice_Number__c);
        }
        System.debug('### mapOfOBAndInId '+mapOfOBAndInId);
        Set<Id> setOfContractId = new Set<Id>();
        List<Public_Note__c> lst = new List<Public_Note__c>();
        lst = [SELECT Id, contract__c, subject__c from Public_Note__c where contract__c in: setOfId and subject__c != '' ];
        for(Public_Note__c rec: lst) {
            if(rec.subject__c.contains(mapOfOBAndInId.get(rec.Contract__c)) ) {
                setOfContractId.add(rec.Contract__c);
            }
        }
        System.debug('### setOfContractId '+setOfContractId);
        List<Public_Note__c> lstOFPublicNotes = new List<Public_Note__c>();// Added for eliminate Duplicate Publicnotes Ended
        for(Open_Billables__c rec : records) {
            if(setOfContractId.isempty() || !setOfContractId.contains(rec.Contract__c)) { // Added for eliminate Duplicate Publicnotes
                Public_Note__c pub = new Public_Note__c();
                pub.Contract__c = rec.contract__c; 
                pub.Subject__c = recSubject+' '+rec.Invoice_Number__c;
                pub.Comments__c = recBody+ ' '+ rec.Contract__r.name+' for $' +' ' +Integer.valueOf(rec.Invoice_Amount__c);
                pub.account__c = rec.Contract__r.Account__c;
                lstOFPublicNotes.add(pub);    
            }
        }
        System.debug('### lstOFPublicNotes '+lstOFPublicNotes);
        Database.insert(lstOFPublicNotes);
        Database.update(records);
    }    
    global void finish(Database.BatchableContext bc){
        
    }  
    
}