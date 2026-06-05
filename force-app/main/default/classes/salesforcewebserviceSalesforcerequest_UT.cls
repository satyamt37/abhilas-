/****************************************************************************************************
*   Description: Test code coverage for salesforcewebserviceSalesforcerequest
*   Revision History:
*   Date        Modified by     Modification Details
*   08/19/2014  Infosys Ltd     Created.
****************************************************************************************************/
@isTest
public class salesforcewebserviceSalesforcerequest_UT {
    
    //variable declaration.

    /*  
    *   Main Test method.
    *   This method makes call to test data creation method to create/update test data.
    *   Execute APEX testing.
    */
    static testMethod void salesforcewebserviceSalesforcerequest_UT() {
        //Call test data creation method.
        insertTestData();

        Test.startTest();
        
        //  Set mock webservice callout return.
        Test.setMock(WebServiceMock.class, new utilTestMockCallout.ILRequestAssetMock());
        runWSDLClasses();        
        Test.stopTest();
    }
    
    // Test data creation method.
    static void insertTestData(){
        utilTestCRMService.createCRMEndPoint();
    }
    
	//Method to cover WSDL classes.
    static void runWSDLClasses(){
		//Code coverage for puplic classes in WSDL class.
        new salesforcewebserviceSalesforcerequest.getAMTLetterResponse_element();
        new salesforcewebserviceSalesforcerequest.getFormatAccountManagement_element();
        new salesforcewebserviceSalesforcerequest.getFormatAccountManagementResponse_element();
        new salesforcewebserviceSalesforcerequest.getCallPlanLetterResponse_element();
        new salesforcewebserviceSalesforcerequest.getFormatCollectionLetterResponse_element();
        new salesforcewebserviceSalesforcerequest.getCallPlanLetter_element();
        new salesforcewebserviceSalesforcerequest.getFormatCollectionLetter_element();
        new salesforcewebserviceSalesforcerequest.getAMTLetter_element();
        
        //Code coverage for webservice methods.
        salesforcewebserviceSalesforcerequest.SalesForceRequest_SalesForceRequestHttpPort serv = new salesforcewebserviceSalesforcerequest.SalesForceRequest_SalesForceRequestHttpPort();
        try{
            serv.getFormatAccountManagement('Test');
        }catch(Exception e){}
        try{
        	//JTM Changed 09/07/16: Removed WS Security Variables
            //serv.getAMTLetter(new salesforcerequestdocumentAmt.AMT(), 'username', 'password');
            serv.getAMTLetter(new salesforcerequestdocumentAmt.AMT());
        }catch(Exception e){}
        try{
        	//JTM Changed 09/07/16: Removed WS Security Variables
            //serv.getCallPlanLetter(new salesforcerequestdocumentSalesforcecall.SFCallPlanRequest(), 'username', 'password');
            serv.getCallPlanLetter(new salesforcerequestdocumentSalesforcecall.SFCallPlanRequest());
        }catch(Exception e){}
    }
}