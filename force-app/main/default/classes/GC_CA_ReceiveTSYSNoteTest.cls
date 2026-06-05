@isTest
private class GC_CA_ReceiveTSYSNoteTest {
    
    @testSetup
    static void setup() {
        Account acct1 = new Account();
        acct1.Name = 'test acct 1';
        acct1.CCAN__c = '1234123412341234';
        insert acct1;
        
        GC_CA_TsysNotesType__mdt noteMapRec = new GC_CA_TsysNotesType__mdt();
        noteMapRec.DeveloperName = 'code020';
        noteMapRec.TypeCode__c = '020';
        noteMapRec.TypeDesc__c = 'Account Close Status';
        //insert noteMapRec;
    }
    

	@isTest    
    static void missingReqPayload_shouldFail(){
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();             
        req.requestURI = '/services/apexrest/RecvTSYSNote/';
        req.httpMethod = 'POST';
        RestContext.request = req;
        RestContext.response= res;
        
        Test.startTest();
        GC_CA_ReceiveTSYSNote.ResponseClass response = GC_CA_ReceiveTSYSNote.getNote();
        System.assert(response!=null);
        Test.stopTest();
    }
    
	@isTest    
    static void missingAcct_shouldFail(){
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();             
        req.requestURI = '/services/apexrest/RecvTSYSNote/';
        req.httpMethod = 'POST';
        req.requestBody = 
            		Blob.valueOf('{"id": "test1234","cardNbr": "5614550021329603","evtDetailInfo": {"evtType": "0201","evtInfo": ['+
            		'"CLOSED STATUS FROM CLOSED 9 VOLUNTARILY","TO ACCOUNT NOT CLOSED"]}}');
        RestContext.request = req;
        RestContext.response= res;
        
        Test.startTest();
        GC_CA_ReceiveTSYSNote.ResponseClass response = GC_CA_ReceiveTSYSNote.getNote();
        System.debug(response);
        Boolean isCorrectFailure = response.message.contains('was not found');
        System.assert(isCorrectFailure, 'this should have failed for "Account was not found" reason');
        Test.stopTest();
    }
    	
    @isTest    
    static void validAcct_ShouldWriteNote(){
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();             
        req.requestURI = '/services/apexrest/RecvTSYSNote/';
        req.httpMethod = 'POST';
        req.requestBody = 
            		Blob.valueOf('{"id": "test1234","cardNbr": "1234123412341234","evtDetailInfo": {"evtType": "020","evtInfo": ['+
            		'"CLOSED STATUS FROM CLOSED 9 VOLUNTARILY","TO ACCOUNT NOT CLOSED"]}}');
        RestContext.request = req;
        RestContext.response= res;
        
        Integer beforeCountNote = Database.countQuery('SELECT count() FROM Public_Note__c'); // Returns Integer
        Test.startTest();
        GC_CA_ReceiveTSYSNote.ResponseClass response = GC_CA_ReceiveTSYSNote.getNote();
        System.debug(response);
        Integer afterCountNote = Database.countQuery('SELECT count() FROM Public_Note__c');
        System.assertEquals((beforeCountNote+1), afterCountNote, 'we should have added one note');
        Test.stopTest();
    }
    
    @isTest
    private static void initWrappers(){
        GC_CA_ReceiveTSYSNote.ResponseClass rc = new GC_CA_ReceiveTSYSNote.ResponseClass();
        GC_CA_ReceiveTSYSNote.NoteWrapper nw = new GC_CA_ReceiveTSYSNote.NoteWrapper();
        GC_CA_ReceiveTSYSNote.NoteDetail nd = new GC_CA_ReceiveTSYSNote.NoteDetail();
    }

}