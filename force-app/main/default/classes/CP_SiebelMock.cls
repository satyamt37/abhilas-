@isTest
global with sharing class CP_SiebelMock implements WebServiceMock {
		CP_Siebel.CAT_spcFPD_spcService_spcRequest_Insert_Output_element element;
		
		public CP_SiebelMock(){
			element = new CP_Siebel.CAT_spcFPD_spcService_spcRequest_Insert_Output_element();
			element.ListOfCatFpdCrmServiceRequest = new CP_SiebelRequest.ListOfCatFpdCrmServiceRequest();
		}
		
		CP_Siebel.CAT_spcFPD_spcService_spcRequest_Insert_Output_element createSiebelBuyoutError(){
			CP_Siebel.CAT_spcFPD_spcService_spcRequest_Insert_Output_element siebElement = new
				CP_Siebel.CAT_spcFPD_spcService_spcRequest_Insert_Output_element();
			siebElement.StatusObject = 'Requested By is a required field';
			return siebElement;
		}
		
		CP_Siebel.CAT_spcFPD_spcService_spcRequest_Insert_Output_element createSiebelGenericError(){
			CP_Siebel.CAT_spcFPD_spcService_spcRequest_Insert_Output_element siebElement = new
				CP_Siebel.CAT_spcFPD_spcService_spcRequest_Insert_Output_element();
			siebElement.StatusObject = 'Something happened';
			return siebElement;
		}
		
		CP_Siebel.CAT_spcFPD_spcService_spcRequest_Insert_Output_element createSiebelSubArea1(){
			CP_Siebel.CAT_spcFPD_spcService_spcRequest_Insert_Output_element siebElement = new
				CP_Siebel.CAT_spcFPD_spcService_spcRequest_Insert_Output_element();
			siebElement.StatusObject = 'Invalid bounded value for Sub-Area1';
			return siebElement;
		}
		
		global void doInvoke(Object stub, Object request, Map<String, Object> response, String endpoint, String soapAction, String requestName, String responseNS,String responseName,String responseType) {
			system.debug('Request: ' + requestName);
			CP_Siebel.CAT_spcFPD_spcService_spcRequest_Insert_Input_element req = 
				(CP_Siebel.CAT_spcFPD_spcService_spcRequest_Insert_Input_element) request;
			system.debug('Mock SR: ' + req.ListOfCatFpdCrmServiceRequest.ServiceRequest[0]);
			
			CP_SiebelRequest.ServiceRequest reqDetails = req.ListOfCatFpdCrmServiceRequest.ServiceRequest[0];
			
			if (reqDetails.OrderNumber == 'BadContract'){
				system.debug('Siebel buyout error mock detected!');
				response.put('response_x', createSiebelBuyoutError());
			}
			else if (reqDetails.OrderNumber == null && reqDetails.Description.contains('Buyout for')){
				system.debug('Siebel generic error mock detected!');
				response.put('response_x', createSiebelGenericError());
			}
			else if (reqDetails.Sub_Area1 == 'subArea1Test'){
				system.debug('Siebel subArea1 (inv deliv) error mock detected!');
				response.put('response_x', createSiebelSubArea1());
			}
			else{
				system.debug('Siebel mock detected!');
				response.put('response_x', element);
			}
		}
	}