public with sharing class GC_NA_PaymentHistoryController {

	@AuraEnabled
	public static Contract_c__c getContractDetails(ID cId) {
		list<sObject> accCheck = AccessControllUtil.AccessCheck(cId);
        if(accCheck != null ){
            if(accCheck.size() > 0){
                return GC_PaymentHistoryController.getContractDetails(cId);
            }
        } else{
            throw new AuraHandledException('You do not have access to this record');
        }
        return null;                   
    }

	@AuraEnabled
	public static GC_PaymentHistoryController.CountrySettingsWrapper getCountrySettings(Id contractId) {
        list<sObject> accCheck = AccessControllUtil.AccessCheck(contractId);
        if(accCheck != null ){
            if(accCheck.size() > 0){
                return GC_PaymentHistoryController.getCountrySettings(contractId);
            }
        } else{
            throw new AuraHandledException('You do not have access to this record');
        } 

        return null;
	}

	@AuraEnabled
	public static List<vsDecimalPayHistory> getPayments(Id contractId){
        list<sObject> accCheck = AccessControllUtil.AccessCheck(contractId);
        if(accCheck != null ){
            if(accCheck.size() == 0){
                throw new AuraHandledException('You do not have access to this record');
            }
        } else{
            throw new AuraHandledException('You do not have access to this record');
        } 

		Contract_c__c contract = GC_Utility.getContract(contractId);

		List<CP_IL_PayHistResp.paymentData> payments = getPayments(contract);
		List<vsDecimalPayHistory> decimalPayHistoryList = new List<vsDecimalPayHistory>();
		try{
		if(payments!=null){
			Integer listId = 0;
			for(CP_IL_PayHistResp.paymentData payData : payments){
				String checkNumber = payData.checkNumber;
				if (checkNumber == '0' || checkNumber == 'Memo:0' || checkNumber == 'Memo:'){
					checkNumber = system.Label.E_Payment;
				}

				decimalPayHistoryList.add(new vsDecimalPayHistory(String.valueOf(listId), checkNumber, payData.dueDate, payData.dateReceived, payData.paymentAmount));
				listId++;
			}
			System.debug('the new list ' + ' ' + decimalPayHistoryList);
		}

		return decimalPayHistoryList;
        }
        catch(DmlException e){
           throw new AuraHandledException(e.getMessage());
        }
	}

	public static List<CP_IL_PayHistResp.paymentData> getPayments(Contract_c__c contract){
		CP_IL_PayHist.CustomerServiceExport1_CustomerServiceHttpPort payService = new
				CP_IL_PayHist.CustomerServiceExport1_CustomerServiceHttpPort();

		payService.timeout_x = 60000;

		CP_IL_PayHistReq.PayHistoryRequest req = new CP_IL_PayHistReq.PayHistoryRequest();
		CP_IL_PayHistResp.PayHistoryResponse resp = new CP_IL_PayHistResp.PayHistoryResponse();

		req.contractNumber = contract.Name;
		String locale = 'en_US';
		String source = 'AE';
		String currency_x = '';

		CP_IL_PayHistResp.dataPaymentHistory histData = new CP_IL_PayHistResp.dataPaymentHistory();

		resp = payService.getPayHistoryObject(req, source, contract.SOURCE__c, currency_x);

		histData = resp.dataPaymentHistory;
		System.debug('data is: ' + histData);

		if (histData != null && histData.paymentData != null && histData.paymentData.size() > 0 ){
			return histData.paymentData;
		}
		else{
			return null;
		}
	}

	//used to get list with correct formatting for dollar amounts and dates
	public class vsDecimalPayHistory{
		@Auraenabled public String Id {get;set;}
		@Auraenabled public String checkNumberX {get;set;}
		@Auraenabled public Long dueDateX {get;set;}
		@Auraenabled public Long dateReceivedX {get;set;}
		@Auraenabled public Decimal paymentAmountX {get;set;}

		public vsDecimalPayHistory(String vId, String newCheckNumber, String newDueDate, String newDateReceived, Decimal newPaymentAmount){
			Id = vId;
			checkNumberX = newCheckNumber;
			paymentAmountX = newPaymentAmount;

			if(String.isNotBlank(newDueDate)) {
				dueDateX = DateTime.newInstanceGmt(Date.parse(newDueDate), Time.newInstance(0, 0, 0, 0)).getTime();
			}

			if(String.isNotBlank(newDateReceived)) {
				dateReceivedX = DateTime.newInstanceGmt(Date.parse(newDateReceived), Time.newInstance(0, 0, 0, 0)).getTime();
			}
		}
	}
}