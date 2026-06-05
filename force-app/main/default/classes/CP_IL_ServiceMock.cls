@isTest
global with sharing class CP_IL_ServiceMock implements WebServiceMock {
		public static CP_IL_Service.getContractOpenItemInformationObjectResponse_element ilElement;
		
		//Invoice Details (Open Item History)
		private CP_IL_Service.getContractOpenItemInformationObjectResponse_element createOIHistResponse(){
			CP_IL_Service.getContractOpenItemInformationObjectResponse_element openItemElement =
				new CP_IL_Service.getContractOpenItemInformationObjectResponse_element();
			openItemElement.response = new CP_IL_OpenItem.ContractOpenItemInformationResponse();						
			openItemElement.response.openItemHistory = new CP_IL_OpenItem.openItemHistory();
			
			//Placeholder used for monitor controller
			CP_Properties__c contInfo = CP_Properties__c.getInstance('Monitoring-ContractNum');
			if (contInfo != null){
				openItemElement.response.openItemHistory.contractNumber = contInfo.value__c;	
			}
						
			openItemElement.response.openItemHistory.openItemData = new list<CP_IL_OpenItem.openItemData>();
			
			CP_IL_OpenItem.openItemData oiData = new CP_IL_OpenItem.openItemData();
			oiData.invoiceNumber = '12345';
			oiData.invoiceDate = '7/7/2013';
			oiData.lineItemData = new list<CP_IL_OpenItem.lineItemData>();
			
			CP_IL_OpenItem.lineItemData liData = new CP_IL_OpenItem.lineItemData();
			liData.invoiceAmount = '100';
			liData.chargeDueDate = '2/1/2013';
			liData.paymentData = new list<CP_IL_OpenItem.paymentData>();
			
			CP_IL_OpenItem.paymentData payData =  new CP_IL_OpenItem.paymentData();
			payData.checkAmount = '100';
			payData.checkNumber = '0';
			
			CP_IL_OpenItem.lineItemData liData2 = new CP_IL_OpenItem.lineItemData();
			liData2.invoiceAmount = '50';
			liData2.chargeDueDate = '3/1/2013'; 
			
			liData.paymentData.add(payData);
			oiData.lineItemData.add(liData);			
			oiData.lineItemData.add(liData2);
			openItemElement.response.openItemHistory.openItemData.add(oiData);
			
			return openItemElement;
		}
		
		private CP_IL_Service.getContractOpenItemInformationObjectResponse_element createOIHistResponseError(){
			CP_IL_Service.getContractOpenItemInformationObjectResponse_element openItemElement =
				new CP_IL_Service.getContractOpenItemInformationObjectResponse_element();
			openItemElement.response = new CP_IL_OpenItem.ContractOpenItemInformationResponse();
			openItemElement.response.ErrorReturn = new list<CP_IL_OpenItem.ErrorReturn>();
			CP_IL_OpenItem.ErrorReturn oiError = new CP_IL_OpenItem.ErrorReturn();
			oiError.ErrorCode = 'Error code';
			oiError.ErrorMessage = 'bad stuff';
			openItemElement.response.ErrorReturn.add(oiError);
			
			openItemElement.response.openItemHistory = new CP_IL_OpenItem.openItemHistory();
			openItemElement.response.openItemHistory.openItemData = new CP_IL_OpenItem.openItemData[0];
			return openItemElement;
		}
		
		private CP_IL_Service.getContractOpenItemInformationObjectResponse_element createOIHistResponseBlank(){
			CP_IL_Service.getContractOpenItemInformationObjectResponse_element openItemElement =
				new CP_IL_Service.getContractOpenItemInformationObjectResponse_element();
			openItemElement.response = new CP_IL_OpenItem.ContractOpenItemInformationResponse();
			return openItemElement;
		}
		
		//Pay History
		private CP_IL_PayHist.getPayHistoryObjectResponse_element createPayHistResponse(){
			CP_IL_PayHist.getPayHistoryObjectResponse_element payHistRespElement = 
				new CP_IL_PayHist.getPayHistoryObjectResponse_element();
			payHistRespElement.PayHistoryResponse = new CP_IL_PayHistResp.PayHistoryResponse();
			payHistRespElement.PayHistoryResponse.ContractNumber = '001-0615389-000'; //Placeholder used for monitor controller
			payHistRespElement.PayHistoryResponse.dataPaymentHistory = new CP_IL_PayHistResp.dataPaymentHistory();
			payHistRespElement.PayHistoryResponse.dataPaymentHistory.paymentData = new list<CP_IL_PayHistResp.paymentData>();

			CP_IL_PayHistResp.paymentData testPayment = new CP_IL_PayHistResp.paymentData();
			testPayment.checkAmount = '100';
			testPayment.checkNumber = '0';
			testPayment.dueDate = '3/1/2013';
			testPayment.dateReceived = '3/1/2013';
			testPayment.openItemData = new list<CP_IL_PayHistResp.openItemData>();
			CP_IL_PayHistResp.openItemData oiData = new CP_IL_PayHistResp.openItemData();
			oiData.openItemInvoice = '1234';
			testPayment.openItemData.add(oiData);
			
			payHistRespElement.PayHistoryResponse.dataPaymentHistory.paymentData.add(testPayment);
			
			CP_IL_PayHistResp.paymentData testPayment2 = new CP_IL_PayHistResp.paymentData();
			testPayment2.checkAmount = '200';
			testPayment2.checkNumber = '123';
			testPayment2.dueDate = '2/1/2013';
			testPayment2.dateReceived = '2/1/2013';
			payHistRespElement.PayHistoryResponse.dataPaymentHistory.paymentData.add(testPayment2);			
			
			payHistRespElement.PayHistoryResponse.ErrorReturn = new list<CP_IL_PayHistResp.ErrorReturn>();
			CP_IL_PayHistResp.ErrorReturn err = new CP_IL_PayHistResp.ErrorReturn();
			
			payHistRespElement.PayHistoryResponse.customerPayHistory = new CP_IL_PayHistResp.customerPayHistory();
			payHistRespElement.PayHistoryResponse.payHistoryRetrieve = new CP_IL_PayHistResp.payHistoryRetrieve();
			payHistRespElement.PayHistoryResponse.payHistoryRetrieve.mailingAddress =  new  CP_IL_PayHistResp.mailingAddress();
			
			return payHistRespElement;
			
		}
		
		private CP_IL_PayHist.getPayHistoryObjectResponse_element createPayHistResponseBlank(){
			CP_IL_PayHist.getPayHistoryObjectResponse_element payHistRespElement = 
				new CP_IL_PayHist.getPayHistoryObjectResponse_element();
			payHistRespElement.PayHistoryResponse = new CP_IL_PayHistResp.PayHistoryResponse();
			return payHistRespElement;
		}
		
	


		
		//Open Items
		private CP_IL_Service.getContractPaymentObjectResponse_element createContractPaymentResponse(){
			CP_IL_Service.getContractPaymentObjectResponse_element contractPaymentResponse = new CP_IL_Service.getContractPaymentObjectResponse_element();
			contractPaymentResponse.response = new CP_IL_PaymentResp.ContractPaymentResponse();
			contractPaymentResponse.response.PaymentRequest = new CP_IL_PaymentResp.PaymentRequest();
			contractPaymentResponse.response.PaymentRequest.OpenPayments = new CP_IL_PaymentResp.OpenPayments();
			contractPaymentResponse.response.PaymentRequest.OpenPayments.openPayment = new CP_IL_PaymentResp.openPayment[2];
			
			contractPaymentResponse.response.PaymentRequest.OpenPayments.openPayment[0] = new CP_IL_PaymentResp.openPayment();
			contractPaymentResponse.response.PaymentRequest.OpenPayments.openPayment[0].openPaymentDate = '12/12/12';
			contractPaymentResponse.response.PaymentRequest.OpenPayments.openPayment[0].openPaymentDescription = 'Late-ish fee';
			contractPaymentResponse.response.PaymentRequest.OpenPayments.openPayment[0].openPaymentAmount = '1234.56';

			contractPaymentResponse.response.PaymentRequest.OpenPayments.openPayment[1] = new CP_IL_PaymentResp.openPayment();
			contractPaymentResponse.response.PaymentRequest.OpenPayments.openPayment[1].openPaymentDate = '1/12/13';
			contractPaymentResponse.response.PaymentRequest.OpenPayments.openPayment[1].openPaymentDescription = 'Late-ish fee';
			contractPaymentResponse.response.PaymentRequest.OpenPayments.openPayment[1].openPaymentAmount = '543.21';
			
			contractPaymentResponse.response.PaymentRequest.lastPaymentAmount = '100';
			contractPaymentResponse.response.PaymentRequest.lastPaymentDate = '12/12/12';
			
			contractPaymentResponse.response.PaymentRequest.CustomerData = new CP_IL_PaymentResp.CustomerData();
			contractPaymentResponse.response.PaymentRequest.CustomerData.addressLine1 = 'add1';
			contractPaymentResponse.response.PaymentRequest.CustomerData.city = 'Nashville';
			
			contractPaymentResponse.response.PaymentRequest.LockboxAddress = new CP_IL_PaymentResp.LockboxAddress();
			contractPaymentResponse.response.PaymentRequest.LockboxAddress.addressLine1 = '123 Street';
			contractPaymentResponse.response.PaymentRequest.LockboxAddress.city = 'Nashville';
			
			
			

			return contractPaymentResponse;
		}
		
		
		private CP_IL_Service.getContractPaymentObjectResponse_element createContractPaymentResponseError(){
			CP_IL_Service.getContractPaymentObjectResponse_element contractPaymentResponse = new CP_IL_Service.getContractPaymentObjectResponse_element();
			contractPaymentResponse.response = new CP_IL_PaymentResp.ContractPaymentResponse();
			contractPaymentResponse.response.PaymentRequest = new CP_IL_PaymentResp.PaymentRequest();
			contractPaymentResponse.response.ErrorReturn = new list<CP_Il_PaymentResp.ErrorReturn>();
			CP_IL_PaymentResp.ErrorReturn oiError = new CP_Il_PaymentResp.ErrorReturn();
			oiError.ErrorMessage = 'bad stuff';
			contractPaymentResponse.response.ErrorReturn.add(oiError);
			return contractPaymentResponse;
		}
		
		//InfoLease set payment
		private CP_IL_Service.setContractPaymentObjectResponse_element createSetPaymentResponse(){
			CP_IL_Service.setContractPaymentObjectResponse_element setPayRespElement = new CP_IL_Service.setContractPaymentObjectResponse_element();
			setPayRespElement.response = new CP_IL_MakePaymentResp.MakeContractPaymentResponse();
			setPayRespElement.response.ErrorReturn = new list<CP_IL_MakePaymentResp.ErrorReturn>();
			CP_IL_MakePaymentResp.ErrorReturn err = new CP_IL_MakePaymentResp.ErrorReturn();
			err.ErrorMessage = 'bad stuff';
			return setPayRespElement; 
		}
		
		
		//Buyout
		private CP_IL_Service.getContractPayoffObjectResponse_element createGetContractPayoffObjectResponse(){
			CP_IL_Service.getContractPayoffObjectResponse_element response = new CP_IL_Service.getContractPayoffObjectResponse_element();
			
			response.response = new CP_IL_PayoffResp.ContractPayOffResponse();
			response.response.ContractPayoffDetails = new CP_IL_PayoffResp.ContractPayoffDetails();
			response.response.ContractPayoffDetails.contractLateCharges = '10';
			response.response.ContractPayoffDetails.contractOpenItems = '20';
			response.response.ContractPayoffDetails.contractPayoff = '100';
			response.response.ContractPayoffDetails.contractPayoffPerDiem = '100';
			response.response.ContractPayoffDetails.contractProcessingFee = '1000';
			response.response.ContractPayoffDetails.contractPPF = '100';
			response.response.ContractPayoffDetails.contractSalesTax = '9001';
			response.response.ContractPayoffDetails.contractTMR = '50';
			response.response.ContractPayoffDetails.contractPayoffDate = '07/03/2013';
			
			
			
			response.response.Parameters = new CP_IL_PayoffResp.Parameters();
			response.response.Parameters.countryCode = 'US';
			response.response.Parameters.applicationSource = 'AE';
			
			response.response.ContractPayoffDetails.mailingAddress = new CP_IL_PayoffResp.mailingAddress();
			response.response.ContractPayoffDetails.mailingAddress.customerName = 'CLIFF&apos;S';
			response.response.ContractPayoffDetails.mailingAddress.addressLineOne = '1983 Test Lane';
			response.response.ContractPayoffDetails.mailingAddress.addressLineTwo = 'PO Box 999';
			response.response.ContractPayoffDetails.mailingAddress.city = 'Nashville';
			response.response.ContractPayoffDetails.mailingAddress.stateProvince = 'TN';
			response.response.ContractPayoffDetails.mailingAddress.postalCode = '71111';
			response.response.ContractPayoffDetails.mailingAddress.country = 'US';
			
			
			//Temporarily throw this here for test coverage. Probably won't use invoice call until Australia
			CP_IL_InvoiceinfoResp.Parameters invoiceResp = new CP_IL_InvoiceinfoResp.Parameters();
			CP_IL_InvoiceinfoReq.Parameters req = new CP_IL_InvoiceinfoReq.Parameters();
			CP_IL_PayoffReq.ContractPayOffRequest payoffReq = new CP_IL_PayoffReq.ContractPayOffRequest();
			payoffReq.Parameters = new CP_IL_PayoffReq.Parameters();
			
			
			return response; 
		}
		
		private CP_IL_Service.getContractPayoffObjectResponse_element createGetContractPayoffObjectResponseBlank(){
			CP_IL_Service.getContractPayoffObjectResponse_element response = new CP_IL_Service.getContractPayoffObjectResponse_element();
			response.response = new CP_IL_PayoffResp.ContractPayOffResponse();
			response.response.ContractPayoffDetails = null;
			return response; 
		}
		
		private CP_IL_Service.getContractPayoffObjectResponse_element createGetContractPayoffObjectResponseError(){
			CP_IL_Service.getContractPayoffObjectResponse_element response = new CP_IL_Service.getContractPayoffObjectResponse_element();
			response.response = new CP_IL_PayoffResp.ContractPayOffResponse();
			response.response.ErrorReturn = new list<CP_IL_PayoffResp.ErrorReturn>();
			CP_IL_PayoffResp.ErrorReturn err = new CP_IL_PayoffResp.ErrorReturn();
			err.ErrorMessage = 'Badness';
			response.response.ErrorReturn.add(err);		
			return response; 
		}
		
		//Interest Letter
		private CP_IL_Service.getContractInterestObjectResponse_element createGetInterestObjectResponse(){
			CP_IL_Service.getContractInterestObjectResponse_element intRespElement = new
				CP_IL_Service.getContractInterestObjectResponse_element();
			intRespElement.response = new CP_IL_InterestResp.ContractInterestResponse();
			intRespElement.response.ytdInterestPaid = '200';
			intRespElement.response.remainingPrincipal = '100';
			intRespElement.response.priorYtdInterestPaid = '500';
			
			intRespElement.response.customerData = new 	CP_IL_InterestResp.customerData();
			intRespElement.response.customerData.name = 'name';
			
			return intRespElement;
		}
		
		private CP_IL_Service.getContractInterestObjectResponse_element createGetInterestObjectResponseError(){
			CP_IL_Service.getContractInterestObjectResponse_element intRespElement = new
				CP_IL_Service.getContractInterestObjectResponse_element();
			intRespElement.response = new CP_IL_InterestResp.ContractInterestResponse();
			intRespElement.response.ErrorReturn = new list<CP_IL_InterestResp.ErrorReturn>();
			CP_IL_InterestResp.ErrorReturn err = new CP_IL_InterestResp.ErrorReturn();
			err.ErrorMessage = 'bad error';
			intRespElement.response.ErrorReturn.add(err);
			return intRespElement;
		}
		
		
		global void doInvoke(Object stub, Object request, Map<String, Object> response, String endpoint, String soapAction, String requestName, String responseNS,String responseName,String responseType) {
			system.debug('Request name: ' + requestName);
			
			//Open Item History
			if (requestName == 'getContractOpenItemInformationObject'){
				CP_IL_Service.getContractOpenItemInformationObject_element req = 
					(CP_IL_Service.getContractOpenItemInformationObject_element) request;
				if (req.country == 'ERROR'){
					system.debug('Open item history mock error detected');
					response.put('response_x', createOIHistResponseError());
				}
				else if (req.country == 'BLANK'){
					response.put('response_x', createOIHistResponseBlank());
				}
				else{
					system.debug('Open item history mock detected');
					response.put('response_x', createOIHistResponse());
				}
			}
			
			//Pay History
			else if (requestName == 'getPayHistoryObject'){
				CP_IL_PayHist.getPayHistoryObject_element req = 
					(CP_IL_PayHist.getPayHistoryObject_element) request;
				if (req.country == 'BLANK'){
					response.put('response_x', createPayHistResponseBlank());
				}
				else{
					response.put('response_x', createPayHistResponse());	
				}
				
			}
			
			//Open Items (Make pmt page)
			else if (requestName == 'getContractPaymentObject'){
				CP_IL_Service.getContractPaymentObject_element oiRequest = (CP_IL_Service.getContractPaymentObject_element) request;
				if (oiRequest.country == 'ERROR'){
					system.debug('Open items mock error detected');
					response.put('response_x', createContractPaymentResponseError());
				}
				else{
					system.debug('Open items mock detected');
					response.put('response_x', createContractPaymentResponse());	
				}
			}
			
			//IL Set Payment
			else if (requestName == 'setContractPaymentObject'){
				system.debug('Set Payment Mock detected');
				response.put('response_x', createSetPaymentResponse());
			}
			
			//Buyout
			else if (requestName == 'getContractPayoffObject'){
				CP_IL_Service.getContractPayoffObject_element req = (CP_IL_Service.getContractPayoffObject_element) request;
				system.debug('Payoff request: ' + req);
				if (req.country == 'ERROR'){
					response.put('response_x', createGetContractPayoffObjectResponseError());
				}
				else if(req.country == 'BLANK'){				
					response.put('response_x', createGetContractPayoffObjectResponseBlank());
				}
				else{
					response.put('response_x', createGetContractPayoffObjectResponse());
				}
			}
			
			//Interest Letter
			else if (requestName == 'getContractInterestObject'){
				CP_IL_Service.getContractInterestObject_element req = (CP_IL_Service.getContractInterestObject_element) request;
				if (req.request.ContractNumber == 'ERROR'){
					response.put('response_x', createGetInterestObjectResponseError());
				}
				else{
					response.put('response_x', createGetInterestObjectResponse());	
				}
				
				
			}
		}
}