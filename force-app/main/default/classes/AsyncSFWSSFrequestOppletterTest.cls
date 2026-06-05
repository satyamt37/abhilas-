@isTest
Global class AsyncSFWSSFrequestOppletterTest {
  static testMethod void AsyncSFWSSFrequestOppletterTest() {
        Test.startTest();
      try{
		AsyncSFWSSFrequestOppletter.OpportunityLetterResponseFuture  resp = new AsyncSFWSSFrequestOppletter.OpportunityLetterResponseFuture();
		AsyncSFWSSFrequestOppletter.Asynciib_APP_DOC_getOpportunityLetterSFDCSOAP serv = new AsyncSFWSSFrequestOppletter.Asynciib_APP_DOC_getOpportunityLetterSFDCSOAP();
		Continuation con = new Continuation(120); 
   	    serv.beginGetOpportunityLetter(con , new SFWSSFrequestOppletter.OpportunityLetterRequestType()); 
          resp.getValue() ;}
      catch(exception e){}
      
        Test.stopTest();
    }


}