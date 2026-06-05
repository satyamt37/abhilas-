@isTest
global with sharing class CP_IL_AdvancedServiceMock implements WebServiceMock {
		CP_IL_AdvancedService.getILRequestObjectResponse_element ilElement;
		
		public CP_IL_AdvancedServiceMock(){
			ilElement = new CP_IL_AdvancedService.getILRequestObjectResponse_element();
			ilElement.ILRequest = new CP_IL_AdvancedResp.ILRequest();
			ilElement.ILRequest.requests = new CP_IL_AdvancedResp.requestsType();
			ilElement.ILRequest.parameters = new CP_IL_AdvancedResp.parametersType();
			ilElement.ILRequest.parameters.ApplicationName = 'AE';
			ilElement.ILRequest.parameters.methods = new CP_IL_AdvancedResp.methodsType();
			

            ilElement.ILRequest.requests.key = new CP_IL_AdvancedResp.keyType[1];
            ilElement.ILRequest.requests.key[0] = new CP_IL_AdvancedResp.keyType();
			
            CP_IL_AdvancedResp.amortType mockResponse = new CP_IL_AdvancedResp.amortType();
			mockResponse.interestRate ='12345';
            mockResponse.amortDetail = new CP_IL_AdvancedResp.amortDetailType[1];
            mockResponse.amortDetail[0] = new CP_IL_AdvancedResp.amortDetailType();
            mockResponse.amortDetail[0].paymentAmt ='123.45';
            mockResponse.amortDetail[0].interestAmt ='12.34';
            mockResponse.amortDetail[0].principalAmt ='111.11';
            mockResponse.amortDetail[0].balanceAmt ='57.45';
            CP_IL_AdvancedResp.ILRequest resp = new CP_IL_AdvancedResp.ILRequest();
            CP_IL_AdvancedResp.requestsType requests = new CP_IL_AdvancedResp.requestsType();
            ilElement.ILRequest.requests.key[0].amort = mockResponse;
		}		
		
		public CP_IL_AdvancedService.getILRequestObjectResponse_element AmortFail(){
			CP_IL_AdvancedService.getILRequestObjectResponse_element respElement = new CP_IL_AdvancedService.getILRequestObjectResponse_element();
			respElement.ILRequest = new CP_IL_AdvancedResp.ILRequest();
			respElement.ILRequest.requests = new CP_IL_AdvancedResp.requestsType();
            respElement.ILRequest.requests.key = null;
            
            respElement.ILRequest.Error = new CP_IL_AdvancedResp.ErrorType();
            respElement.ILRequest.Error.ErrorCode = 'code';
            respElement.ILRequest.Error.ErrorMessages = new CP_IL_AdvancedResp.ErrorMessagesType();
            respElement.ILRequest.Error.ErrorMessages.ErrorMessage = new list<string>();
            
            
            
            return respElement;
		}
		
		public CP_IL_AdvancedService.getILRequestObjectResponse_element createInvDelivResponse(){
			CP_IL_AdvancedService.getILRequestObjectResponse_element invDelivElement = 
				new CP_IL_AdvancedService.getILRequestObjectResponse_element();
							
			invDelivElement.ILRequest = new CP_IL_AdvancedResp.ILRequest();
			invDelivElement.ILRequest.requests = new CP_IL_AdvancedResp.requestsType();
			invDelivElement.ILRequest.requests.key = new list<CP_IL_AdvancedResp.keyType>();
			CP_IL_AdvancedResp.keyType key = new CP_IL_AdvancedResp.keyType();
			key.contract = new CP_IL_AdvancedResp.contractType();
			key.contract.customerName = 'john';
			key.contract.ddFlag = 'Y';
			key.contract.invDeliveryFlag = 'B';
			key.contract.invEmailAddresses = new CP_IL_AdvancedResp.invEmailAddressesType();
			key.contract.invEmailAddresses.emailAddress = new list<string>();
			key.contract.invEmailAddresses.emailAddress.add('test@cat.com');
			invDelivElement.ILRequest.requests.key.add(key);
			
			//Null e-mail
			CP_IL_AdvancedResp.keyType key2 = new CP_IL_AdvancedResp.keyType();
			key2.contract = new CP_IL_AdvancedResp.contractType();
			key2.contract.customerName = 'john';
			key2.contract.ddFlag = 'Y';
			key2.contract.invDeliveryFlag = 'B';
			key2.contract.invEmailAddresses = null;
			invDelivElement.ILRequest.requests.key.add(key2);
			return invDelivElement;
		}
		
		public CP_Siebel.CAT_spcFPD_spcService_spcRequest_Insert_Output_element createSiebelResponse(){
			CP_Siebel.CAT_spcFPD_spcService_spcRequest_Insert_Output_element siebelElement =
				new CP_Siebel.CAT_spcFPD_spcService_spcRequest_Insert_Output_element();
			siebelElement.ListOfCatFpdCrmServiceRequest = new CP_SiebelRequest.ListOfCatFpdCrmServiceRequest();
			return siebelElement; 
		}
		
		
		
		global void doInvoke(Object stub, Object request, Map<String, Object> response, String endpoint, String soapAction, String requestName, String responseNS,String responseName,String responseType) {
			system.debug('stub: ' + stub);
			system.debug('request: ' + request);
			system.debug('request name: ' + requestName);
			
			if (requestName == 'getILRequestObject'){
				CP_IL_AdvancedService.getILRequestObject_element advRequest = new  CP_IL_AdvancedService.getILRequestObject_element();
				advRequest = (CP_IL_AdvancedService.getILRequestObject_element)request;
				system.debug('Request key is: ' + advRequest.ILRequest.parameters.requests.key[0]);
				if (advRequest.ILRequest.parameters.requests.key[0] == 'invDeliv'){
					system.debug('Inv Deliv mode detected!');
					response.put('response_x', createInvDelivResponse());
				}
				else if(advRequest.ILRequest.parameters.requests.key[0] == 'amortFail'){
					response.put('response_x', AmortFail());
				}
				else{
					system.debug('Amort mode detected!');
					response.put('response_x', ilElement);
				}
			}
			else if (requestName == 'CAT_spcFPD_spcService_spcRequest_Insert_Input'){
				system.debug('Siebel Inv Deliv mode detected');
				response.put('response_x', createSiebelResponse());
			}
			
		}
	}