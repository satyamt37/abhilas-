public class GC_NA_AmortizationController {
    
    //ALM 2585 added by Shashi P.
    public string renderAs {get; set;}
    public string currentDate {get; set; }
    public AmortDataWrapper amortList {get; set;}
    public string date_format {get; set;}
    
    public GC_NA_AmortizationController(){
        renderAs = 'PDF';
        String user_locale = GP_Utility.getLocale();
        date_format = getDateFormat(user_locale);
        
        String contractId = ApexPages.currentPage().getParameters().get('contractId');
        currentDate = AdminUtility.getCurrentDate();
        amortList = getAmortizationSchedule(contractId);
        system.debug('Amortization data wrapper is:'+amortList);
    }
    
    public static string getDateFormat(string user_locale)
    {
        string date_format;
        if (user_locale.equalsIgnoreCase('en_us'))
        {
            date_format = 'MM/dd/yyyy';     
        }
        else if (user_locale.equalsIgnoreCase('es_mx')) 
        {
            date_format = 'dd/MM/yyyy';     
        }
        return date_format;
    }
    //ALM 2585 Shashi P. Changes Ends.
	private static Contract_c__c getContractDetails(Id contractId){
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
	public static AmortDataWrapper getAmortizationSchedule(Id contractId){
        
		System.debug('GET AmortizationSchedule for : ' + contractId);
		Contract_c__c contract = getContractDetails(contractId);
		
		CP_IL_AdvancedService.ILRequestServiceExport_ILRequestServiceHttpPort ilservice =
				new CP_IL_AdvancedService.ILRequestServiceExport_ILRequestServiceHttpPort();
		
		ilservice.timeout_x = 120000;
		CP_IL_AdvancedReq.ILRequest_element req = new CP_IL_AdvancedReq.ILRequest_element();
		req.sourceEnvironment = 'UAT';
		req.sourceSystem = 'AE';
		CP_IL_AdvancedReq.parametersType param = new CP_IL_AdvancedReq.parametersType();
		CP_IL_AdvancedReq.methodsType methodType = new CP_IL_AdvancedReq.methodsType();
		CP_IL_AdvancedReq.requestsType reqType= new CP_IL_AdvancedReq.requestsType();
		
		param.dataSet = contract.SOURCE__c;
		
		list<string> methods= new list<string>();
		methods.add('amort');
		methodType.method = methods;
		
		reqType.type_x = 'contract';
		
		list<string> keys= new list<string>();
		keys.add(contract.name);
		reqType.key = keys;
		
		
		param.methods = methodType;
		param.requests = reqType;
		
		req.parameters = param;
		
		CP_IL_AdvancedResp.ILRequest amortData = ilservice.getILRequestObject(req, contract.source__c, '');
		
		AmortDataWrapper amortWrapper = new AmortDataWrapper(amortData, contract);
		return amortWrapper;
	}
	
	
	public class AmortDataWrapper {
		@AuraEnabled public Decimal rate                {get;set;}
		@AuraEnabled public List<AmortItem> items       {get;set;}
		@AuraEnabled public String message				{get;set;}
		@AuraEnabled public Boolean isSuccess			{get;set;}
		@AuraEnabled public Contract_c__c contract		{get;set;}

		public AmortDataWrapper(CP_IL_AdvancedResp.ILRequest amortData, Contract_c__c contract){
			this.contract = contract;

			if ( amortData != null && amortData.requests != null && amortData.requests.key[0] != null && amortData.requests.key[0].amort != null && amortData.requests.key[0].amort.interestRate != null) {
				rate = Decimal.valueOf(amortData.requests.key[0].amort.interestRate);
                
				items = new List<AmortItem>();
				for (CP_IL_AdvancedResp.amortDetailType itemData : amortData.requests.key[0].amort.amortDetail) {
					items.add(new AmortItem(itemData));
				}
				this.isSuccess = true;
			} else {
				this.isSuccess = false;
				this.message = Label.Amortization_Schedule;
			}
		}
		
	}
	
	public class AmortItem {
		@AuraEnabled public Decimal paymentNumber       {get;set;}
		@AuraEnabled public Date dueDate                {get;set;}
		@AuraEnabled public Decimal paymentAmount       {get;set;}
		@AuraEnabled public Decimal interest            {get;set;}
		@AuraEnabled public Decimal principal           {get;set;}
		@AuraEnabled public Decimal endingBalance       {get;set;}
		
		public AmortItem(CP_IL_AdvancedResp.amortDetailType itemData){
			this.paymentNumber  = itemData.paymentNum	!= null ? Decimal.valueOf(itemData.paymentNum)	: null;
			this.dueDate      	= itemData.dueDate		!= null ? Date.parse	 (itemData.dueDate)		: null;
			this.paymentAmount  = itemData.paymentAmt	!= null ? Decimal.valueOf(itemData.paymentAmt)	: null;
			this.interest      	= itemData.interestAmt	!= null ? Decimal.valueOf(itemData.interestAmt)	: null;
			this.principal  	= itemData.principalAmt	!= null ? Decimal.valueOf(itemData.principalAmt): null;
			this.endingBalance	= itemData.balanceAmt	!= null ? Decimal.valueOf(itemData.balanceAmt)	: null;
		}
		
	}
}