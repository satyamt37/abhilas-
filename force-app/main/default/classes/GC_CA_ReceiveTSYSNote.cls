@RestResource(urlMapping='/RecvTSYSNote/*')
global with sharing class GC_CA_ReceiveTSYSNote {
    
    @HttpPost
    global static ResponseClass getNote() {
        ResponseClass resp;
        String trxId, result, message = '';


        try{
            String jsonStr = RestContext.request.requestBody.toString();
            jsonStr = jsonStr.replace('"id":', '"IDv":'); // type is a reserved word in Apex
            System.debug(jsonStr);
        
            NoteWrapper noteWrapper = (NoteWrapper) System.JSON.deserialize(jsonStr, NoteWrapper.class);
            NoteDetail detail = noteWrapper.evtDetailInfo;
            trxId = noteWrapper.IDv;

            List<Account> acctList = [SELECT Id FROM Account WHERE CCAN__c =: noteWrapper.cardNbr WITH SECURITY_ENFORCED LIMIT 1];
			
            if(acctList.isEmpty()){
                GC_CA_DomainLayer.logError('ReceiveTSYSNote', 'Account ' + noteWrapper.cardNbr + ' was not found.'); 
                return new ResponseClass(trxId, 'failure', 'Account ' + noteWrapper.cardNbr + ' was not found.');
            }           
            
            Public_Note__c note = new Public_Note__c();
            note.Account__c = acctList[0].Id;
            note.Created_By_Name__c = UserInfo.getName();
            note.LastModifiedById = UserInfo.getUserId();
            note.Created_Date__c = Datetime.now();
            
            List<GC_CA_TsysNotesType__mdt> noteTypes = [SELECT TypeDesc__c FROM GC_CA_TsysNotesType__mdt WHERE TypeCode__c =: detail.evtType WITH SECURITY_ENFORCED LIMIT 1];
            
            if(noteTypes.isEmpty()){
                // we dont know what this is to map it
                note.Subject__c = detail.evtType;
            } else {
                // we can map to a readable a readable name
                note.Subject__c = noteTypes[0].TypeDesc__c;
            }

            note.Comments__c = '';
            
            for(String cmt : detail.evtInfo){
                note.Comments__c += cmt;
            }
                        
            //note.Note_Type__c = ;
            //note.EXT_ID__c = ;
            List<Public_Note__c> publiNoteRecord= new List<Public_Note__c>();
            publiNoteRecord.add(note);
            
            SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.CREATABLE,publiNoteRecord);
            publiNoteRecord = securityDecision.getRecords();
           // Database.insert(publiNoteRecord, true, Accesslevel.USER_MODE); 
           List< Database.SaveResult> sr = New List< Database.SaveResult>();  
           sr = Database.insert(publiNoteRecord, false);

            if (sr[0].isSuccess()) {
                // Operation was successful, so get the ID of the record that was processed
                System.debug('Successfully inserted note. ID: ' + sr[0].getId());
                result = 'success';
                message = 'Successfully inserted note. ID: ' + sr[0].getId();
                
            } else {
                // Operation failed, so get all errors  
                result = 'failure';
                
                for(Database.Error err : sr[0].getErrors()) {
                    GC_CA_DomainLayer.logError('ReceiveTSYSNote', 'The following error has occurred.'); 
                    GC_CA_DomainLayer.logError('ReceiveTSYSNote', err.getStatusCode() + ': ' + err.getMessage()); 
                    GC_CA_DomainLayer.logError('ReceiveTSYSNote', 'Note fields that affected this error: ' + err.getFields()); 
                    message += 'Note fields that affected this error: ' + err.getFields();

                }
            }
                       
        } catch(exception e){
            GC_CA_DomainLayer.logError('ReceiveTSYSNote', e.getMessage()); 
        }
                  
        return new ResponseClass(trxId, result, message);

    }
    
    global class ResponseClass{
        public string id;
        public String result;
        public String message;
        public ResponseClass(){}
        public ResponseClass(String trxId, String res, String msg){
            id = trxId;
            result = res;
            message = msg;
        }
    }
    
    public class NoteWrapper {
        @AuraEnabled public String IDv;
        @AuraEnabled public String cardNbr;
        @AuraEnabled public NoteDetail evtDetailInfo;
        public NoteWrapper(){}
    }

    public class NoteDetail {
        @AuraEnabled public String evtType;
        @AuraEnabled public String[] evtInfo;
        public NoteDetail(){}
    }

}