/******************************************************************************************************
* Modified Date : 11/13/2017 
  Description	: Included System.assert method - Suprotim.
******************************************************************************************************/

@isTest
private class SB_UtilityTest {
	static testMethod void RunTest() {
		SB_Utility toolkit = new SB_Utility();
		string response = '<documentResponse>test response<Error><ErrorCode>test code</ErrorCode><DisplayMessage>Test Error</DisplayMessage></Error><pdfRequest>Pdf Request</pdfRequest></documentResponse>';
		
        // Additional test data without Error Code to increase coverage to 100% from 90%.
        string response1 = '<documentResponse>test response<Error><ErrorCode></ErrorCode><DisplayMessage>Test Error</DisplayMessage></Error></documentResponse>';
		Test.startTest();
		toolkit.getAttachment(response); 
        System.assertEquals('Pdf Request', toolkit.getAttachment(response));
        toolkit.getAttachment(response1); 
    	System.assertEquals(null, toolkit.getAttachment(response1));
		toolkit.getError(response);
        System.assertEquals('test code-Test Error', toolkit.getError(response));
        toolkit.getError(response1);
        System.assertEquals('Test Error', toolkit.getError(response1));
		Test.StopTest();
	}
	
}