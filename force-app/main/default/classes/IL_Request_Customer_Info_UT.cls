/****************************************************************************************************
*   Title: IL_Request_Customer_Info_UT
*   Description: Test code coverage for IL_Request_Customer_Info
*   Created By: 
*   Created Date: 02/17/2013 
*   Revision History:
*   Date        Modified by     Modification Details
*   02/17/2013  Rajendiran K    Test class created for test code coverate for IL_Request_Customer_Info
****************************************************************************************************/
@isTest
public class IL_Request_Customer_Info_UT {
    
    //  variable declaration.
    static Account newAccount;
    static Asset__c newAsset;

    /*  
    *   Main Test method.
    *   This method makes call to test data creation method to create/update test data.
    *   Execute APEX testing.
    */
    static testMethod void IL_Request_Customer_Info_UT() {

        //  Call test data creation method.
        insertTestData();

        Test.startTest();
            
            customerserviceCustomerinformationCire.CustomerInformationResponse customerResponse = new customerserviceCustomerinformationCire.CustomerInformationResponse();
        
            //  Instantiate callout class.
            IL_Request_Customer_Info custIL = new IL_Request_Customer_Info();
            
            //  Call to main webservice method without mock data. This will fail to make Infolease call.
            newAccount.CCAN__c = '128383';
            String retResp1 = IL_Request_Customer_Info.fetchCustomerInfo(newAccount.CCAN__c, newAccount.CurrencyIsoCode, 'CRM', 'USA', newAccount.id);
            system.debug('Return message from IL :::' + retResp1);

            //  Set mock webservice callout return.
            Test.setMock(WebServiceMock.class, new utilTestMockCallout.ILRequestCustomerMock());

            //  Call to main webservice callout method.
            String retResp2 = IL_Request_Customer_Info.fetchCustomerInfo(newAccount.CCAN__c, newAccount.CurrencyIsoCode, 'CRM', 'USA', newAccount.id);
            Account accountRec = [Select Id, Name, Customer_Contact_Name__c From Account Where Id =:newAccount.id].get(0);
            system.debug('Return message from IL :::' + retResp2);
            system.debug('Data after response :::' + accountRec);
            
            //  Call response processing method with incorrect Id. This will go to exception block.
            try{
                IL_Request_Customer_Info.updateAccount(customerResponse, newAsset.id);
            }catch(Exception e){
                system.debug('Error at Infolease :::' + e.getMessage());
            }

            //  Set up error data for Infolease response object.
            customerserviceCustomerinformationCire.ErrorReturn errorRet = new customerserviceCustomerinformationCire.ErrorReturn();
            errorRet.ErrorMessage = 'No matching records found in Infolease :::' ;
            customerserviceCustomerinformationCire.ErrorReturn[] errorLst = new List<customerserviceCustomerinformationCire.ErrorReturn>();
            errorLst.add(errorRet);
            customerResponse.ErrorReturn = errorLst;
            
            //  Call response processing method with error return from Infolease.
            try{
                IL_Request_Customer_Info.updateAccount(customerResponse, newAccount.id);
            }catch(Exception e){
            system.debug('Error at Infolease :::' + e.getMessage());
            }
            
            new customerserviceCustomercommentsCcreque.CustomerCommentsRequest();
            
            new customerserviceCustomercommentsCcrespo.CustomerCommentsResponse();
            new customerserviceCustomercommentsCcrespo.ErrorReturn();
            new customerserviceCustomercommentsCcrespo.Account();
            new customerserviceCustomercommentsCcrespo.ListOfAccountNote();
            new customerserviceCustomercommentsCcrespo.AccountNote();
            
            new customerserviceCustomerinformationCire.CustomerInformationRequest();
            new customerserviceCustomerinformationCire.ErrorReturn();
            new customerserviceCustomerinformationCire.Account();
            new customerserviceCustomerinformationCire.CustomerInformationResponse();
            new customerserviceCustomerinformationCire.Contract();
            new customerserviceCustomerinformationCire.PrimaryAccountAddress();
            
            new customerserviceCustomersuspenseReqgbo.CustomerSuspenseRequest();
            new customerserviceCustomersuspenseReqgbo.CustomerSuspenseDetails();
            
            new customerserviceCustomersuspenseResgbo.Suspense();
            new customerserviceCustomersuspenseResgbo.ListOfSuspense();
            new customerserviceCustomersuspenseResgbo.ErrorReturn();
            new customerserviceCustomersuspenseResgbo.CustomerSuspenseDetails();
            new customerserviceCustomersuspenseResgbo.CustomerSuspenseResponse();
            
            new customerserviceGetpayhistoryPayhistory.PayHistoryRequest();
            new customerserviceGetpayhistoryPayhistory.payHistoryRetrieve();
            new customerserviceGetpayhistoryPayhistory.dataPaymentHistory();
            new customerserviceGetpayhistoryPayhistory.PayHistoryResponse();
            new customerserviceGetpayhistoryPayhistory.ErrorReturn();
            new customerserviceGetpayhistoryPayhistory.paymentData();
            new customerserviceGetpayhistoryPayhistory.customerPayHistory();
            new customerserviceGetpayhistoryPayhistory.openItemData();
            new customerserviceGetpayhistoryPayhistory.mailingAddress();
            
            new customerservicelibCustomerservice.getActiveCustomerCount_element();
            new customerservicelibCustomerservice.getCustomerExposure_element();
            new customerservicelibCustomerservice.getCustomerFinancialStatements_element();
            new customerservicelibCustomerservice.getCustomerAuthenticationResponse_element();
            new customerservicelibCustomerservice.getCustomerExposureResponse_element();
            new customerservicelibCustomerservice.getCustomerSuspenseObject_element();
            new customerservicelibCustomerservice.getCustomerDataObjectResponse_element();
            new customerservicelibCustomerservice.getCustomerAffiliation_element();
            new customerservicelibCustomerservice.getPayHistoryResponse_element();
            new customerservicelibCustomerservice.getCustomerCommentsObject_element();
            new customerservicelibCustomerservice.getCustomerSuspense_element();
            new customerservicelibCustomerservice.getCustomerChangeLog_element();
            new customerservicelibCustomerservice.getCustomerAuthentication_element();
            new customerservicelibCustomerservice.getCustomerData_element();
            new customerservicelibCustomerservice.getCustomerAffiliationResponse_element();
            new customerservicelibCustomerservice.getCustomerSuspenseObjectResponse_element();
            new customerservicelibCustomerservice.getCustomerChangeLogResponse_element();
            new customerservicelibCustomerservice.getCustomerCommentsObjectResponse_element();
            new customerservicelibCustomerservice.getCustomerCommentsResponse_element();
            new customerservicelibCustomerservice.getCustomerFinancialStatementsResponse_element();
            new customerservicelibCustomerservice.getCustomerSuspenseResponse_element();
            new customerservicelibCustomerservice.getCustomerComments_element();
            new customerservicelibCustomerservice.getPayHistoryObjectResponse_element();
            new customerservicelibCustomerservice.getPayHistoryPerChargeCodeObjectResponse_element();
            new customerservicelibCustomerservice.getPayHistory_element();
            new customerservicelibCustomerservice.getActiveCustomerCountResponse_element();
            new customerservicelibCustomerservice.getPayHistoryObject_element();
            new customerservicelibCustomerservice.getPayHistoryPerChargeCodeObject_element();
            new customerservicelibCustomerservice.getCustomerDataObject_element();
            new customerservicelibCustomerservice.getCustomerDataResponse_element();
            customerservicelibCustomerservice.CustomerServiceExport1_CustomerServiceHttpPort serv = new customerservicelibCustomerservice.CustomerServiceExport1_CustomerServiceHttpPort();
            try{
            	//JTM Changed 09/07/16: Removed WS Security Variables ('test','test')
                serv.getPayHistoryPerChargeCodeObject(new customerservicePayhistoryperchargecoder.PayHistoryPerChargeCodeRequest());
            }catch(Exception e){}
            try{
                serv.getCustomerCommentsObject(new customerserviceCustomercommentsCcreque.CustomerCommentsRequest(), '1', '1', '1');
            }catch(Exception e){} 
            try{
                serv.getCustomerFinancialStatements('1', '1', '1', '1');
            }catch(Exception e){}                        
            try{
                serv.getCustomerDataObject(new customerserviceCustomerinformationCire.CustomerInformationRequest(), '1', '1', '1');
            }catch(Exception e){}
            try{
                serv.getCustomerExposure('1', '1', '1', '1');
            }catch(Exception e){}
            try{
                serv.getCustomerAuthentication('1', '1', '1', '1');
            }catch(Exception e){}
            try{
                serv.getPayHistory('1', '1', '1', '1');
            }catch(Exception e){}
            try{
                serv.getCustomerChangeLog('1', '1', '1', '1');
            }catch(Exception e){}
            try{
                serv.getCustomerData('1', '1', '1', '1');
            }catch(Exception e){}
            try{
                serv.getPayHistoryObject(new customerserviceGetpayhistoryPayhistory.PayHistoryRequest(), '1', '1', '1');
            }catch(Exception e){}                                                                                    
            try{
                serv.getCustomerComments('1', '1', '1', '1');
            }catch(Exception e){} 
            try{
                serv.getActiveCustomerCount('1', '1', '1', '1');
            }catch(Exception e){} 
            try{
                serv.getCustomerAffiliation('1', '1', '1', '1');
            }catch(Exception e){} 
            try{
                serv.getCustomerSuspenseObject(new customerserviceCustomersuspenseReqgbo.CustomerSuspenseRequest(), '1', '1', '1');
            }catch(Exception e){}
            try{
                serv.getCustomerSuspense('1', '1', '1', '1');
            }catch(Exception e){}                                                              
            
        Test.stopTest();
    }
    
    // Test data creation method.
    static void insertTestData(){
        utilTestCRMService.createCRMEndPoint();
        newAccount = utilTestCRMService.createAccount('A-0001', 'USD');
        newAsset = utilTestCRMService.createFPDAsset('AST-0001', newAccount.id, 'CAT', '2014', '2014');
    }

}