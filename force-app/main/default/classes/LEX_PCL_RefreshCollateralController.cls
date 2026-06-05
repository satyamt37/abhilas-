/**
 * @author  dbacher, salesforce.com
 * @date    8/29/18
 * @group   
 *
 * @description
 * Summary:      LEX migration of PCLPopupController
 * Test Class:   LEX_PCL_RefreshCollateralControllerTest
 *
 * @changes
 * -----------------------------------------------------------------------------
 * Date         Developer           Description
 * -----------------------------------------------------------------------------
 * 8/29/18      dbacher             US518
 */

public with sharing class LEX_PCL_RefreshCollateralController {

	@AuraEnabled
	public static AssetLists getAssetLists(String contractId){
		AssetLists result = new AssetLists();
		
		// get active and inactive assets
		RecordType objRecordType = [SELECT Id FROM RecordType WHERE developername = 'Additional_Collateral'].get(0);
       AssetObj__mdt queryMdt = [SELECT value__c FROM AssetObj__mdt where DeveloperName= 'Active_Assets'];
        String[] ss = queryMdt.Value__c.split(',');
		List<Asset__c> assets = [
				SELECT Id, Name, Equipment_Cost__c, Collateral_Evaluation_Comments__c, PCL_Manual_Flag__c, SerialNumber__c,
						Net_Investment__c, Collateral_Value__c, Collateral_Value_Last_Updated__c, Equipment_Type__c, Model__c,
						Year__c, Manufacturer__c, CurrencyIsoCode, Site_Country__c,Disposition_Date__c,Inventory_Date__c,
						ASSETDETAILDESCR__c,Current_Hours__c,PL_Machine_Status_TimeStamp__c,
				(SELECT Country__c FROM Asset_Locations__r),
				(SELECT Configuration_Attachment_Name__c FROM Equipment_Attachments__r)
				FROM Asset__c
				WHERE Contract_Number__c = :contractId  AND (Not Model__c Like : ss) AND (Not Manufacturer__c like 'CISC%')
				AND PCL_Manual_Flag__c = false
				AND RecordTypeId <> :objRecordType.Id];
		for(Asset__c a : assets){

			if(a.Disposition_Date__c == null && a.Inventory_Date__c == null){
				result.activeAssets.add(a);
			}
			else {
                if(!a.Model__c.contains('Working Capital') ||!a.Model__c.contains('RLOC')||!a.Model__c.contains('INS-PD'))    
                    
				result.inactiveAssets.add(a);
                  
			}
		}

		// get manual assets
		result.manualAssets = [
				SELECT Id, Name, Collateral_Evaluation_Comments__c, PCL_Manual_Flag__c, Net_Investment__c, Collateral_Value__c,
						Collateral_Value_Last_Updated__c, SerialNumber__c, Equipment_Type__c, Model__c, Year__c, Manufacturer__c,
						CurrencyIsoCode, Site_Country__c, ASSETDETAILDESCR__c,Current_Hours__c,PL_Machine_Status_TimeStamp__c
				FROM Asset__c
				WHERE Contract_Number__c = :contractId
				AND PCL_Manual_Flag__c = true];

		return result;
	}

	@AuraEnabled
	public static AssetLists getCollateralValues(List<Asset__c> selectedAssets, Contract_c__c contract) {
		AssetLists assetListResult = new AssetLists();
		VMTWebService callWebservice = new VMTWebService();
		VMTWebService.ResponseResults result = new VMTWebService.ResponseResults();
         System.debug('********Checkresult: '+result);
		System.debug('********selectedAssets: '+selectedAssets);
		System.debug('Customer name: ' + contract.Account__c);

		Contract_c__c tempContractC = [SELECT Account__r.Name FROM Contract_c__c WHERE Id = :contract.Id];
		String accountName = tempContractC.Account__r.Name.replace(' ','+');
        //ALM2763--Collateral value error message Shashi P modified date 02/26/2020 
        accountName = tempContractC.Account__r.Name.replace('\'', '');
        //ALM2763 Shashi P changes ends.

		if(selectedAssets.size() > 0){
			result =  callWebservice.getCollateralValue(selectedAssets, contract.CurrencyIsoCode, accountName, contract.Id);
			System.debug('Result List: ' +result);
			assetListResult = processAssets(result, contract.Id) ;
            system.Debug('assetListResult'+ assetListResult);
		}

		return assetListResult;
	}

	@TestVisible
	private static AssetLists processAssets(VMTWebService.ResponseResults result, String contractId) {
		AssetLists assetListResult = new AssetLists();
		System.debug('Result List: ' +result);
		if (result.error == true) {
			Contract_c__c updateContractError = [SELECT VMT_Error_Flag__c FROM Contract_c__c WHERE Id =: contractId];
			updateContractError.VMT_Error_Flag__c = false;
			update updateContractError;
            assetListResult.collateralRetrieved = false;
			throw new AuraHandledException('An error has occurred. Please contact the Help Center.');
                 
		}
		else {
			assetListResult.collateralRetrieved = true;
			assetListResult.autoResultAssets = result.lstAutoResponse;
			assetListResult.manualResultAssets = result.lstManualResponse;
		}
		return assetListResult;
                
	}

	public class AssetLists{
		@AuraEnabled public List<Asset__c> activeAssets {get; set;}
		@AuraEnabled public List<Asset__c> inactiveAssets {get; set;}
		@AuraEnabled public List<Asset__c> manualAssets {get; set;}

		@AuraEnabled public List<Asset__c> autoResultAssets {get; set;}
		@AuraEnabled public List<Asset__c> manualResultAssets {get; set;}
		@AuraEnabled public Boolean collateralRetrieved {get; set;}

		public AssetLists(){
			activeAssets = new List<Asset__c>();
			inactiveAssets = new List<Asset__c>();
			manualAssets = new List<Asset__c>();

			autoResultAssets = new List<Asset__c>();
			manualResultAssets = new List<Asset__c>();
			collateralRetrieved = false;
		}
	}
}