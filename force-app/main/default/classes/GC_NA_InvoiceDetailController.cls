public class GC_NA_InvoiceDetailController {
	 /*
	@AuraEnabled
	public static Contract_c__c getContractDetails(Id contractId){
		return [
				SELECT Id
						,Name
						,Account__c
						,Account__r.Name
						,Source__c
						,CurrencyIsoCode
				FROM Contract_c__c
				WHERE Id = :contractId
		];
	}
	 
	@AuraEnabled
	public static InvoiceDataWrapper getInvoiceItems(Id contractId){
		Contract_c__c contract = getContractDetails(contractId);
		
		CP_IL_Service.ContractServiceExport_ContractServiceHttpPort service = new CP_IL_Service.ContractServiceExport_ContractServiceHttpPort();
		service.timeout_x = 60000;
		
		CP_IL_OpenItem.ContractOpenItemInformationRequest request = new CP_IL_OpenItem.ContractOpenItemInformationRequest();
		request.contractNumber = contract.Name;
		request.locale = 'en_US';
		String source = 'AE';
		String currency_x = '';
		
		CP_IL_OpenItem.ContractOpenItemInformationResponse response = service.getContractOpenItemInformationObject(request, source,  contract.SOURCE__c,  currency_x);
		if(response.openItemHistory == null || response.openItemHistory.openItemData==null){
			return null;
		}
		
		InvoiceDataWrapper dataWrapper = new InvoiceDataWrapper(response.openItemHistory, contract);
		return dataWrapper;
	}
	
	@AuraEnabled
	public static String getItemPDFURL(Id contractId, String invoiceNumber){
        system.debug('contractId' + contractId);
        system.debug('invoiceNumber' + invoiceNumber);
		Contract_c__c contract = getContractDetails(contractId);
		CP_hovIntegration HI = new CP_hovIntegration();
		PageReference pageRef = HI.getPDF(invoiceNumber, contract.Source__c);
        system.debug('pageRef' + pageRef);
		return pageRef.getUrl();
	}
	
	public class InvoiceDataWrapper {
		@AuraEnabled public List<InvoiceDataItem> items {get;set;}
		@AuraEnabled public String currencyCode         {get;set;}
		
		public InvoiceDataWrapper(CP_IL_OpenItem.openItemHistory invoiceData, Contract_c__c contract){
			this.currencyCode = invoiceData.currency_x;
			
			items = new List<InvoiceDataItem>();
			for(CP_IL_OpenItem.openItemData itemData : invoiceData.openItemData){

				for (CP_IL_OpenItem.lineItemData lineItems : itemData.lineItemData) {
					if (lineItems.paymentData == null) {
						items.add(new InvoiceDataItem(itemData, lineItems, null, contract));
					} else {
						for (CP_IL_OpenItem.paymentData paymentData : lineItems.paymentData) {
							items.add(new InvoiceDataItem(itemData, lineItems, paymentData, contract));
						}
					}

				}

			}
		}
	}
	
	public class InvoiceDataItem {
		@AuraEnabled public String openItemID        	{get;set;}
		@AuraEnabled public String invoiceNumber        {get;set;}
		@AuraEnabled public Date dueDate                {get;set;}
		@AuraEnabled public String description          {get;set;}
		@AuraEnabled public Decimal invoiceAmount       {get;set;}
		@AuraEnabled public Decimal amountPaid          {get;set;}
		@AuraEnabled public Date datePaid               {get;set;}
		@AuraEnabled public String checkNumber          {get;set;}
		@AuraEnabled public String buttonClass          {get;set;}
		
		public InvoiceDataItem(CP_IL_OpenItem.openItemData itemData, CP_IL_OpenItem.lineItemData lineItemData, CP_IL_OpenItem.paymentData paymentData, Contract_c__c contract) {
			this.openItemID			= itemData.openItemID;
			this.invoiceNumber      = itemData.invoiceNumber                    != '' ? itemData.invoiceNumber                                      : null;
			this.dueDate            = lineItemData.chargeDueDate                != '' ? Date.parse(lineItemData.chargeDueDate)                      : null;
			this.description        = lineItemData.chargeDescription            != '' ? lineitemData.chargeDescription                              : null;
			this.invoiceAmount      = lineItemData.invoiceAmount                != '' ? Decimal.valueOf(lineItemData.invoiceAmount)                 : null;
			if (lineItemData.paymentData != null) {
				this.amountPaid     = paymentData.paymentAmount != '' && paymentData.paymentAmount != null ? Decimal.valueOf(paymentData.paymentAmount)  : null;
				this.datePaid       = paymentData.postingDate   != '' && paymentData.postingDate   != null ? Date.parse(paymentData.postingDate)         : null;
				this.checkNumber    = paymentData.checkNumber   != '' && paymentData.checkNumber   != null ? paymentData.checkNumber                     : null;
				if (this.checkNumber == '0' || this.checkNumber == 'Memo:0' || this.checkNumber == 'Memo:') {
					this.checkNumber = System.Label.E_Payment;
				}
			}
			this.buttonClass = this.invoiceNumber != null ? 'pdfButton' : 'slds-hide';
		}
	}*/
}