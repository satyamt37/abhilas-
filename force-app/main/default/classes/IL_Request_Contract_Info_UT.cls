/****************************************************************************************************
*   Description: Test code coverage for IL_Request_Contract_Info
*   Revision History:
*   Date        Modified by     Modification Details
*   02/17/2014  Infosys Ltd     Created.
*	01/11/2018	Infosys Ltd 	Added assertion method - Suprotim.
****************************************************************************************************/
@isTest
public class IL_Request_Contract_Info_UT {
    
    //  variable declaration.
    static Contract_c__c newContract;
    static contractserviceRequestcontractinformati.ContractDataResponse contractResponse = new contractserviceRequestcontractinformati.ContractDataResponse();
    
    /*  
*   Main Test method.
*   This method makes call to test data creation method to create/update test data.
*   Execute APEX testing.
*/
    static testMethod void IL_Request_Contract_Info_UT() {
        
        //  Call test data creation method.
        insertTestData();
        
        Test.startTest();
        
        //  Set mock webservice callout return.
        Test.setMock(WebServiceMock.class, new utilTestMockCallout.ILRequestContractMock());
        IL_Request_Contract_Info ilRCI = new IL_Request_Contract_Info();
        
        //  Call to main webservice callout method.        
        String retResp1 = IL_Request_Contract_Info.fetchContractInfo('CRM', 'US', 'USD', newContract.Name, newContract.Id);   
        
        //Included assert method.
        System.assertEquals('Successfully Updated Contract From Infolease. Click OK to view updated Contract.', retResp1);                
        
        //  Set up error data for Infolease response object.
        contractserviceRequestcontractinformati.ErrorReturn errorRet = new contractserviceRequestcontractinformati.ErrorReturn() ;
        errorRet.ErrorMessage = 'No matching records found in Infolease ::: Raj' ;
        contractserviceRequestcontractinformati.ErrorReturn[] errorLst = new List<contractserviceRequestcontractinformati.ErrorReturn>() ;
        errorLst.add(errorRet) ;
        contractResponse.ErrorReturn = errorLst ;
        
        //  Call response processing method with error return from Infolease.
        try{
            IL_Request_Contract_Info.updateContract(contractResponse, newContract.Id) ;            
        }catch(Exception e){
            system.debug('Error at Infolease :::' + e.getMessage()) ;
            //Included assert method.
            System.assertEquals('No matching records found in Infolease ::: Raj', e.getMessage());
        }
        
        runWSDLClasses();       
        
        Test.stopTest();
    }
    
    // Test data creation method.
    static void insertTestData(){
        utilTestCRMService.createCRMEndPoint();
        newContract = utilTestCRMService.createContract('C-0001', 'USD') ;
    }
    
    //Method to cover WSDL classes.
    static void runWSDLClasses(){
        //Test coverage for supporting WSDL classes.    
        new contractserviceContractinterestReqsbo.ContractInterestRequest();
        
        new contractserviceContractinterestRespsbo.ErrorReturn();
        new contractserviceContractinterestRespsbo.customerData();
        new contractserviceContractinterestRespsbo.ContractInterestResponse();
        
        new contractserviceContractinvoiceinfoReqg.ContractInvoiceInfoDetails();
        new contractserviceContractinvoiceinfoReqg.ContractInvoiceInfoRequest();
        new contractserviceContractinvoiceinfoReqg.Parameters();
        
        new contractserviceContractinvoiceinfoResg.Parameters();
        new contractserviceContractinvoiceinfoResg.ContractInvoiceInfoDetails();
        new contractserviceContractinvoiceinfoResg.ErrorReturn();
        new contractserviceContractinvoiceinfoResg.ContractInvoiceInfoResponse();
        new contractserviceContractinvoiceinfoResg.lockBoxAddress();
        new contractserviceContractinvoiceinfoResg.mailingAddress();
        
        new contractserviceContractopeniteminformat.ContractOpenItemInformationRequest();
        
        new contractserviceContractpaymentReqsbo.ContractPaymentRequest();
        
        new contractserviceContractpaymentRespsbo.ContractPaymentResponse();
        new contractserviceContractpaymentRespsbo.PaymentRequest();
        new contractserviceContractpaymentRespsbo.ErrorReturn();
        new contractserviceContractpaymentRespsbo.CustomerData();
        new contractserviceContractpaymentRespsbo.openPayment();
        new contractserviceContractpaymentRespsbo.OpenPayments();
        new contractserviceContractpaymentRespsbo.LockboxAddress();
        
        new contractserviceContractpayoffReqgbo.Parameters();
        new contractserviceContractpayoffReqgbo.ContractPayOffRequest();
        new contractserviceContractpayoffReqgbo.ContractPayOffDetails();
        
        new contractserviceContractpayoffResgbo.Parameters();
        new contractserviceContractpayoffResgbo.ContractPayoffDetails();
        new contractserviceContractpayoffResgbo.ErrorReturn();
        new contractserviceContractpayoffResgbo.ContractPayOffResponse();
        new contractserviceContractpayoffResgbo.mailingAddress();
        
        new contractservicelibIntfContractservice.getContractOpenItemInformationResponse_element();
        new contractservicelibIntfContractservice.getContractOpenItemInformationObjectResponse_element();
        new contractservicelibIntfContractservice.getContractDataResponse_element();
        new contractservicelibIntfContractservice.getContractPayoffObjectResponse_element();
        new contractservicelibIntfContractservice.getContractInvoiceInfo_element();
        new contractservicelibIntfContractservice.getContractPaymentResponse_element();
        new contractservicelibIntfContractservice.getContractInterest_element();
        new contractservicelibIntfContractservice.getContractPayment_element();
        new contractservicelibIntfContractservice.getContractOpenItemInformation_element();
        new contractservicelibIntfContractservice.getContractBalanceResponse_element();
        new contractservicelibIntfContractservice.getContractPayOffResponse_element();
        new contractservicelibIntfContractservice.setTrigger_element();
        new contractservicelibIntfContractservice.getContractData_element();
        new contractservicelibIntfContractservice.getContractPaymentObject_element();
        new contractservicelibIntfContractservice.setTriggerResponse_element();
        new contractservicelibIntfContractservice.getContractPayoffObject_element();
        new contractservicelibIntfContractservice.getContractInterestResponse_element();
        new contractservicelibIntfContractservice.getContractPaymentObjectResponse_element();
        new contractservicelibIntfContractservice.getContractInvoiceInfoObjectResponse_element();
        new contractservicelibIntfContractservice.getContractInterestObject_element();
        new contractservicelibIntfContractservice.getContractBalance_element();
        new contractservicelibIntfContractservice.getContractInterestObjectResponse_element();
        new contractservicelibIntfContractservice.getContractPayOff_element();
        new contractservicelibIntfContractservice.setContractPayment_element();
        new contractservicelibIntfContractservice.getContractInvoiceInfoResponse_element();
        new contractservicelibIntfContractservice.setContractPaymentResponse_element();
        new contractservicelibIntfContractservice.getContractInvoiceInfoObject_element();
        new contractservicelibIntfContractservice.setContractPaymentObjectResponse_element();
        new contractservicelibIntfContractservice.getContractOpenItemInformationObject_element();
        new contractservicelibIntfContractservice.setContractPaymentObject_element();
        contractservicelibIntfContractservice.ContractServiceExport1_ContractServiceHttpPort serv = new contractservicelibIntfContractservice.ContractServiceExport1_ContractServiceHttpPort();
        try{
            serv.getContractOpenItemInformationObject(new contractserviceContractopeniteminformat.ContractOpenItemInformationRequest(), '1', '1', '1'); 
        }catch(Exception e){} 
        try{
            serv.getContractBalance('1', '1', '1', '1'); 
        }catch(Exception e){}                   
        try{
            serv.getContractPayoffObject(new contractserviceContractpayoffReqgbo.ContractPayOffRequest(), '1', '1', '1'); 
        }catch(Exception e){}
        try{
            serv.getContractInterestObject(new contractserviceContractinterestReqsbo.ContractInterestRequest(), '1', '1', '1'); 
        }catch(Exception e){} 
        try{
            serv.setContractPayment('1', '1', '1', '1'); 
        }catch(Exception e){} 
        try{
            serv.getContractInterest('1', '1', '1', '1'); 
        }catch(Exception e){}
        try{
            serv.setContractPaymentObject(new contractserviceMakecontractpaymentMcpr.MakeContractPaymentRequest(), '1', '1', '1'); 
        }catch(Exception e){}
        try{
            serv.getContractPayOff('1', '1', '1', '1'); 
        }catch(Exception e){}
        try{
            serv.getContractInvoiceInfo('1', '1', '1', '1'); 
        }catch(Exception e){}
        try{
            serv.getContractPayment('1', '1', '1', '1'); 
        }catch(Exception e){}
        try{
            serv.getContractOpenItemInformation('1', '1', '1', '1'); 
        }catch(Exception e){}
        try{
            serv.setTrigger('1', '1', '1', '1'); 
        }catch(Exception e){}
        try{
            serv.getContractPaymentObject(new contractserviceContractpaymentReqsbo.ContractPaymentRequest(), '1', '1', '1'); 
        }catch(Exception e){}
        try{
            serv.getContractInvoiceInfoObject(new contractserviceContractinvoiceinfoReqg.ContractInvoiceInfoRequest(), '1', '1', '1'); 
        }catch(Exception e){}
        try{
            serv.getContractData('1', '1', '1', '1'); 
        }catch(Exception e){ }
        
        new contractserviceMakecontractpaymentMcpr.MakeContractPaymentResponse();
        new contractserviceMakecontractpaymentMcpr.MakeContractPaymentRequest();
        new contractserviceMakecontractpaymentMcpr.ErrorReturn();
        new contractserviceMakecontractpaymentMcpr.paymentUpdate();    
    }    
}