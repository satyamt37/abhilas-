/**
 * @author  dbacher, salesforce.com
 * @date    12/18/18
 * @group   
 *
 * @description
 * Summary:      
 * Test Class:   
 *
 * @changes
 * -----------------------------------------------------------------------------
 * Date         Developer           Description
 * -----------------------------------------------------------------------------
 * 12/18/18      dbacher     
 */

public with sharing class GC_NA_BuyoutController {

	@AuraEnabled
	static public Contract_c__c getContract(Id contractId) {
		Contract_c__c contract;
        list<sObject> accCheck = AccessControllUtil.AccessCheck(contractId);
        if(accCheck.size() > 0){
            contract = GC_Utility.getContract(contractId);
        }
       
		return contract;
	}

	@AuraEnabled
	public static DataWrapper sendRequest(String throughDateString, String payoffReason, Contract_c__c contract){
		DataWrapper result = new DataWrapper();
		Date throughDate = Date.valueOf(throughDateString);
        if(contract != null){
            list<sObject> accCheck = AccessControllUtil.AccessCheck(contract.Id);
            if(accCheck.size() == 0){
                result.isSuccess = false;
                result.message = 'Insufficient access to this record';
                return result;
            }
        }
        
		if (throughDate != null && (throughDate < System.today() || throughDate > System.today().addDays(30))) {
			result.isSuccess = false;
			result.message = Label.GP_Buyout_Date_must_be_greater_than_todays_date;
			return result;
		}

		try{
			CP_IL_Service.ContractServiceExport_ContractServiceHttpPort service = new CP_IL_Service.ContractServiceExport_ContractServiceHttpPort();
			service.timeout_x = 120000;

			CP_IL_PayoffReq.ContractPayOffRequest request= new CP_IL_PayoffReq.ContractPayOffRequest();
			request.ContractPayOffDetails = new CP_IL_PayoffReq.ContractPayOffDetails();
			request.ContractPayOffDetails.contractNumber = contract.Name;
			request.ContractPayOffDetails.isForTradeIn = payoffReason.equals(system.Label.Trading_In) ? 'true':'false';
			request.ContractPayOffDetails.contractPayoffReason = payoffReason;
			request.ContractPayOffDetails.contractPayoffDate = Datetime.newInstanceGmt(throughDate, Time.newInstance(0,0,0,0)).formatGmt('MM/dd/yyyy');

			String source = 'AE';
			String currency_x = '';

			CP_IL_PayoffResp.ContractPayOffResponse response = service.getContractPayoffObject(request, source, contract.SOURCE__c, currency_x);
			System.debug('the response ' + ' ' + response);
			List<CP_IL_PayoffResp.ErrorReturn> errors = response.ErrorReturn;

			if (errors != null && errors.size() > 0){
				result.displayLetter = false;
				result.isSuccess = false;
				result.message = System.Label.Unable_to_process_New;
				for (CP_IL_PayoffResp.ErrorReturn error : errors){
					System.debug('Buyout Error: ' + error.ErrorMessage + ' ' + error);
				}

				throw new GC_Exception(result.message);
			}
			else{
				result.displayLetter = true;
			}

			if(response.ContractPayoffDetails == null){
				result.displayLetter = false;
				result.isSuccess = false;
				result.message = System.Label.Unable_to_process_New;

				throw new GC_Exception(result.message);
			}
			else{
				result.detailedResult = new DetailedResult(response.ContractPayoffDetails, contract);
			}

			result.assets = getAssets(contract.Id);
			result.wireAddress = GC_WesternUnion.getWireAddress(contract.SOURCE__c, contract.Branch__c);
			result.overnightAddress = GC_WesternUnion.getOvernightAddress(contract.SOURCE__c, contract.Branch__c);
			result.speedpay = GC_WesternUnion.getIsSpeedpay(contract.SOURCE__c, contract.Branch__c);
		}
		catch(GC_Exception e){
			System.debug('Exception error: ' + e.getMessage());
			System.debug('Trace: ' + e.getStackTraceString());
			throw new AuraHandledException(e.getMessage());
		}
		catch(Exception e){
			System.debug('Exception error: ' + e.getMessage() + ' Trace: ' + e.getStackTraceString());
			GP_Utility.sendEmail('Buyout: '+ e.getMessage() + ' Trace: ' + e.getStackTraceString());
			throw new AuraHandledException(System.Label.Unable_to_process_New);
		}
		return result;
	}

	private static Decimal getDecimal(String valueString){
		Decimal value = 0;
		if(String.isNotBlank(valueString)){
			value = Decimal.valueOf(valueString);
		}
		return value;
	}

	public class DataWrapper {
		@AuraEnabled public Boolean isDealerUser {get; set;}
		@AuraEnabled public Boolean isInternalUser {get; set;}
		@AuraEnabled public Boolean displayLetter {get; set;}
		@AuraEnabled public Boolean isSuccess {get; set;}
		@AuraEnabled public String message {get; set;}
		@AuraEnabled public DetailedResult detailedResult {get; set;}
		@AuraEnabled public List<Asset__c> assets {get; set;}
		@AuraEnabled public String wireAddress {get; set;}
		@AuraEnabled public String overnightAddress {get; set;}
		@AuraEnabled public Boolean speedpay {get;set;}

		public DataWrapper(){
			isDealerUser = GC_Utility.isDealerPortalUser();
			isInternalUser = GC_Utility.isInternalPortalUser();
			isSuccess = true;
			message = '';
			speedpay = false;
		}

	}

    private static list <Asset__c> getAssets(ID contractId) {
        return [Select name, SerialNumber__c, Model__c, Contract_Number__c, Contract_Number__r.Name, Description__c, Return_Type__c,VIN__c,Manufacturer__c
                From Asset__c where Contract_Number__c = : contractId WITH USER_MODE
               ];
    }

	public class DetailedResult {
		@AuraEnabled public Decimal contractLateCharges {get;set;}
		@AuraEnabled public Decimal contractOpenItems {get;set;}
		@AuraEnabled public Decimal contractPayoff {get;set;}
		@AuraEnabled public Decimal contractPayoffPerDiem {get;set;}
		@AuraEnabled public Decimal contractProcessingFee {get;set;}
		@AuraEnabled public Decimal contractPPF {get;set;}
		@AuraEnabled public Decimal contractSalesTax {get;set;}
		@AuraEnabled public Decimal contractTMR {get;set;}
		@AuraEnabled public Decimal hstTax {get;set;}
		@AuraEnabled public Decimal gstTax {get;set;}
		@AuraEnabled public Decimal pstTax {get;set;}

		@AuraEnabled public Long contractPayoffDate {get;set;} 
        @AuraEnabled public String contractPayoffDateInStr {get;set;} //Teja#Oct15

		@AuraEnabled public String currencyCode {get;set;}
		@AuraEnabled public String customerName {get;set;}

		@AuraEnabled public String lockBoxAddressLineOne {get;set;}
		@AuraEnabled public String lockBoxAddressLineTwo {get;set;}
		@AuraEnabled public String lockBoxCity {get;set;}
		@AuraEnabled public String lockBoxStateProvince {get;set;}
		@AuraEnabled public String lockBoxPostalCode {get;set;}
		@AuraEnabled public String lockBoxCountry {get;set;}

		@AuraEnabled public String mailingAddressLineOne {get;set;}
		@AuraEnabled public String mailingAddressLineTwo {get;set;}
		@AuraEnabled public String mailingCity {get;set;}
		@AuraEnabled public String mailingStateProvince {get;set;}
		@AuraEnabled public String mailingPostalCode {get;set;}
		@AuraEnabled public String mailingCountry {get;set;}

		public DetailedResult(CP_IL_PayoffResp.ContractPayoffDetails details, Contract_c__c contract){

			if(details!= null){
				contractLateCharges = getDecimal(details.contractLateCharges);
				contractOpenItems = getDecimal(details.contractOpenItems);
				contractPayoff = getDecimal(details.contractPayoff);
				contractPayoffPerDiem = getDecimal(details.contractPayoffPerDiem);
				contractProcessingFee = getDecimal(details.contractProcessingFee);
				contractPPF = getDecimal(details.contractPPF);
				contractSalesTax = getDecimal(details.contractSalesTax);
				contractTMR = getDecimal(details.contractTMR);
				hstTax = getDecimal(details.hstTax);
				gstTax = getDecimal(details.gstTax);
				pstTax = getDecimal(details.pstTax);

				//MM/dd/yyyy -> y, m, d
				List<String> parsedDate = details.contractPayoffDate.split('/');
				Integer year = Integer.valueof(parsedDate[2]);
				Integer month = Integer.valueof(parsedDate[0]);
				Integer day = Integer.valueof(parsedDate[1]);
				contractPayoffDate = Datetime.newInstanceGmt(year, month, day, 0, 0, 0).getTime();
                contractPayoffDateInStr  = details.contractPayoffDate; //Teja#Oct15

				currencyCode = String.isNotBlank(details.currency_x) ? details.currency_x: contract.CurrencyIsoCode;

				customerName = details.mailingAddress.customerName;
				mailingAddressLineOne = details.mailingAddress.addressLineOne;
				mailingAddressLineTwo = details.mailingAddress.addressLineTwo;
				mailingCity = details.mailingAddress.city;
				mailingStateProvince = details.mailingAddress.stateProvince;
				mailingPostalCode = details.mailingAddress.postalCode;
				mailingCountry = details.mailingAddress.country;

				lockBoxAddressLineOne = details.lockBoxAddressLineOne;
				lockBoxAddressLineTwo = details.lockBoxAddressLineTwo;
				lockBoxCity = details.lockBoxCity;
				lockBoxStateProvince = details.lockBoxStateProvince;
				lockBoxPostalCode = details.lockBoxPostalCode;
				lockBoxCountry = details.lockBoxCountry;
			}

		}
	}
}