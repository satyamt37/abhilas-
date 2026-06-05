public with sharing class LEX_TA_VF_Config_AdvSettController {

	@AuraEnabled
	public static List<TA_Advance_QuoteSettings__c> getRatesList(TA_QuoteSetting__c currQuoteSetting){
		List<TA_Advance_QuoteSettings__c> ratesList = new List<TA_Advance_QuoteSettings__c>();

		if(currQuoteSetting.Database_Field__c == 'Tax1') {
			TA_Cls_advnceQuoteSettingsHandler.populateValues();
			ratesList = TA_Cls_advnceQuoteSettingsHandler.ratesList;
		}
		else if(currQuoteSetting.Database_Field__c == 'PhysicalDamageInsurance') {
			ratesList = new List<TA_Advance_QuoteSettings__c>{
					TA_Advance_QuoteSettings__c.getInstance('JapanInsurancePremiumRate')
			};
		}

		return ratesList;
	}

	/************************************************************
    * Name             : checkCalculation
    * Description      : Does relevant calculations
    *                    populates values from custom settings for
    *                    Japan property tax.
    * Input Parameters : NA
    * Return           : void
    ************************************************************/
	@AuraEnabled
	public static String checkCalculation(TA_QuoteSetting__c currQuoteSetting, Decimal machPrice, Decimal trm, Decimal residualVal, Decimal skipmnths){
		String calcCost;
		if(currQuoteSetting.Database_Field__c == 'PhysicalDamageInsurance') {
			calcCost = TA_Cls_calc_SuperTrump.calcInsuranceCost(machPrice, String.valueOf(trm), String.valueOf(residualVal), String.valueOf(skipmnths));
		}
		else if(currQuoteSetting.Database_Field__c == 'Tax1') {
			calcCost = TA_Cls_calc_SuperTrump.calcPropertyTax(machPrice, String.valueOf(trm));
		}

		return calcCost;
	}

}