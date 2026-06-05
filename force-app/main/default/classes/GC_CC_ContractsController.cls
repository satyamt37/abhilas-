/**
 * @author  ahabit, salesforce.com
 * @date    6/22/18
 * @group   
 *
 * @description
 * Summary:      Apex Controller for Contracts list page of MCF
 * Test Class:   GC_CC_ContractsControllerTest
 *
 * @changes
 * -----------------------------------------------------------------------------
 * Date         Developer           Description
 * -----------------------------------------------------------------------------
 * 6/22/18      ahabit             Initial Creation (US276)
 */
public with sharing class GC_CC_ContractsController {

    public static List<GC_Utility.contractWrapper> cw_list {get;set;}
    public static TA_Country__c settings {get;set;}

    /**
	  * @author  ahabit, salesforce.com
	  * @date    6/22/18
	  *
	  * @description Loads the list of active/inactive contracts for a user
	  * @param page What page of pagination
	  * @param perPage How many records per page
	  * @param isActive Display Active vs Inactive Contracts
	  * @param sortedBy What column to sort by
	  * @param sortedDirection What direction to sort by (asc, desc)
	  * @param searchQuery What to filter records by
	  *
	  * @return paginationWrapper, list of contracts to match data table filter criteria
	  *
	  * @changes
	  * -----------------------------------------------------------------------------
	  * Date         Developer           Description
	  * -----------------------------------------------------------------------------
	  * 6/22/18      ahabit             	Initial Creation (US276)
	  * 6/26/18      lex		           	Pagination support (US342)
	  */
    @AuraEnabled
    public static List<GC_Utility.contractWrapper> getContracts(boolean isActive) {

        settings = GC_Utility.getCountrySettings();
        boolean isDealer = GC_Utility.isDealerPortalUser();
        boolean isInternal = GC_Utility.isInternalPortalUser();
        String queryLimit = (isDealer || isInternal) ? 'LIMIT 1000' : '';

        //query for either active or inactive contracts
        List<Contract_c__c> contracts;
        if(isActive) {
            contracts = Database.query('select Id, Name, Active_Assets__c,Next_Invoice_Date__c, Oldest_Reportable_Open_Billable_Date__c,Balance_Remaining__c, Commencement_Date__c, Next_Due_Date__c,Term__c, contract_status_code__c,'+
                    'Net_Investment__c,Principal_Balance__c, Contract_AR_Country__c, source__c, currencyisocode, Past_Due_Total__c,'+
                    'Program_Type__c, Blocked_From_Portal__c, Past_Due_Rental__c,Mask_NetInvestment__c,Payment_due_date_Account_Summary__c from Contract_c__c where Active_Assets__c > 0 WITH USER_MODE ' +  String.escapeSingleQuotes(queryLimit));
        }
        else {
            contracts = Database.query('select Id, Name, Active_Assets__c,Next_Invoice_Date__c, Oldest_Reportable_Open_Billable_Date__c,Balance_Remaining__c, Commencement_Date__c, Next_Due_Date__c,Term__c, contract_status_code__c,'+
                    'Net_Investment__c,Principal_Balance__c, Contract_AR_Country__c, source__c, currencyisocode, Past_Due_Total__c,'+
                    'Program_Type__c, Blocked_From_Portal__c, Past_Due_Rental__c,Mask_NetInvestment__c,Payment_due_date_Account_Summary__c from Contract_c__c where Active_Assets__c = 0 WITH USER_MODE ' +  String.escapeSingleQuotes(queryLimit));
        }

        GC_CC_ContractsController.shareAssets(contracts);
        //add values to our wrapper class
        cw_list = new List<GC_Utility.contractWrapper>();
        for(Contract_c__c c : contracts) {
            GC_Utility.contractWrapper cw = new GC_Utility.contractWrapper(c, GC_Utility.isBadLegalStatus(c.Contract_Status_Code__c, settings), settings.Off_Systems_Next_Invoice_Date__c);
            cw_list.add(cw);
        }

        return cw_list;
    }

    @AuraEnabled
    public static GC_Utility.DetailedResponse checkNavigate(String contractId) {
        GC_Utility.DetailedResponse response = new GC_Utility.DetailedResponse();
        list<sObject> accCheck = AccessControllUtil.AccessCheck(contractId);
        if (accCheck.size() > 0){
            Contract_c__c con = GC_Utility.getContract(accCheck[0].Id);
            if (!GC_Utility.isElgibleContractToView(con)) {

                String country = GC_Utility.currentUser.Portal_country__c;
                String phone = GC_Utility.getSupportPhone(country);

                response.isSuccess = false;
                response.message = System.Label.GP_Issue_looking_up_your_contracts + ' ' + phone + '.';
            }
            else {
                response.isSuccess = true;
            }
        }

        return response;
    }
    //S.P 3/31
    @AuraEnabled
    public static TA_Country__c getCountrySettings() {
        settings = GC_Utility.getCountrySettings();
        return settings;
    } //S>P Changes ends
    private static void shareAssets(list<contract_c__c> contractList) {
        User currentUser = [select Id from user where id=: userInfo.getUserId()];
        //list<contract_c__c> contractList = [select Id from contract_c__c where Id =: contractId WITH USER_MODE];
        //creating the instance for without sharing 
        if(contractList.size()>0){                
            CreateAssetSharing assetWrapper = new CreateAssetSharing();
            assetWrapper.createAssetShare(currentUser.Id, contractList);
        }
    } 

    @AuraEnabled
    public static GC_Utility.userInfoWrapper getUserInfo() {
        GC_Utility.userInfoWrapper result = new  GC_Utility.userInfoWrapper();
        boolean isDealer = GC_Utility.isDealerPortalUser();
        if(isDealer){
            result = GC_Utility.getUserInfo();
        }
        return result;
    }

    private without sharing class CreateAssetSharing{
        private void createAssetShare(Id userId, list<Contract_c__c> contractList) {
            list<Asset__c> assetList = [select Id from Asset__c where Contract_Number__c IN: contractList];
            map<Id, Asset__Share> existingShareMap = new map<Id, Asset__Share>();
            list<Asset__Share> existingShareList = [select parentId, UserorGroupId from Asset__Share where parentId IN: assetList and UserorGroupId =: userId];
            for (Asset__Share a: existingShareList){
                existingShareMap.put(a.parentId, a);
            }
            list<Asset__Share> AssetShares = new list<Asset__Share> ();
            for (Asset__c a: assetList) {
                if(existingShareMap.get(a.Id) == null){
                    Asset__Share AssetShare = new Asset__Share();
                    AssetShare.ParentId = a.Id;
                    AssetShare.UserOrGroupId = userId;
                    AssetShare.AccessLevel = 'Read';
                    AssetShares.add(AssetShare);    
                }                            
            }
            if(AssetShares.size()>0){
                insert AssetShares;
            }
        }
    }
}