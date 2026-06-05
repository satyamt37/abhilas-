/**
 * @author  ahabit, salesforce.com
 * @date    6/22/18
 * @group   
 *
 * @description
 * Summary:      Apex Controller for MCF home page
 * Test Class:   GC_CC_HomeControllerTest
 *
 * @changes
 * -----------------------------------------------------------------------------
 * Date         Developer           Description
 * -----------------------------------------------------------------------------
 * 6/22/18      ahabit             Initial Creation (US286)
 * 7/24/18      dbacher            Adding function to pull Logged Out tiles data (US456)
 */
public with sharing class GC_CC_HomeController {

	public static list<GC_Utility.contractWrapper> cw_list { get; set; }
	public static TA_Country__c settings { get; set; }

	/**
	  * @author  ahabit, salesforce.com
	  * @date    6/22/18
	  *
	  * @description Loads the list of contracts for a user
	  *
	  * @return paginationWrapper, list of contracts to match data table filter criteria
	  *
	  * @changes
	  * -----------------------------------------------------------------------------
	  * Date         Developer           Description
	  * -----------------------------------------------------------------------------
	  * 6/22/18      ahabit              Initial Creation (US276)
	  * 6/26/18      lex                 Pagination support (US342)
	  */
	@AuraEnabled
	public static List<GC_Utility.contractWrapper> getContracts() {
		settings = GC_Utility.getCountrySettings();

		List<Contract_c__c> contracts = Database.query('select id, name, Active_Assets__c,Next_Invoice_Date__c, Oldest_Reportable_Open_Billable_Date__c,Balance_Remaining__c, Commencement_Date__c, Next_Due_Date__c,Term__c, contract_status_code__c,' +
				'Net_Investment__c,Principal_Balance__c, Contract_AR_Country__c, source__c, currencyisocode, Past_Due_Total__c,' +
				'Program_Type__c, Past_Due_Rental__c,Mask_NetInvestment__c,Payment_due_date_Account_Summary__c from Contract_c__c WITH USER_MODE order by Commencement_Date__c desc LIMIT 5');
		//System.debug(contracts);

		//add values to our wrapper class
		cw_list = new List<GC_Utility.contractWrapper>();
		for (Contract_c__c c : contracts) {
			GC_Utility.contractWrapper cw = new GC_Utility.contractWrapper(c, GC_Utility.isBadLegalStatus(c.Contract_Status_Code__c, settings), settings.Off_Systems_Next_Invoice_Date__c);
			System.debug(cw);
			cw_list.add(cw);
		}
		return cw_list;
	}

	@AuraEnabled
	public static GC_Utility.DetailedResponse checkNavigate(String contractId) {
		return GC_CC_ContractsController.checkNavigate(contractId);
	}

	/**
	  * @author  dbacher, salesforce.com
	  * @date    7/24/18
	  *
	  * @description Retrieves the Dynamic tiles from the metadata record
	  * @param countryCode Users's selected country code
	  *
	  * @return GC_Logged_Out_Landing_Tiles__mdt, tile data for the current country
	  *
	  * @changes
	  * -----------------------------------------------------------------------------
	  * Date         Developer           Description
	  * -----------------------------------------------------------------------------
	  * 7/24/18      dbacher             Initial Creation (US456)2)
	  */
	@AuraEnabled
	public static GC_Logged_Out_Landing_Tiles__mdt getLoggedOutTiles(String countryCode){
		GC_Logged_Out_Landing_Tiles__mdt dynamicTileRecord = new GC_Logged_Out_Landing_Tiles__mdt();

		try{
			dynamicTileRecord = [SELECT DeveloperName, Id, Label, Language, MasterLabel, NamespacePrefix, QualifiedApiName, Country_Code__c,
					Tile_1_Button_Label__c, Tile_1_Button_URL__c, Tile_1_SLDS_Icon__c, Tile_1_Tagline_Label__c, Tile_1_Title_Label__c,
					Tile_2_Button_Label__c, Tile_2_Button_URL__c, Tile_2_SLDS_Icon__c, Tile_2_Tagline_Label__c, Tile_2_Title_Label__c,
					Tile_3_Button_Label__c, Tile_3_Button_URL__c, Tile_3_SLDS_Icon__c, Tile_3_Tagline_Label__c, Tile_3_Title_Label__c,
					Tile_4_Button_Label__c, Tile_4_Button_URL__c, Tile_4_SLDS_Icon__c, Tile_4_Tagline_Label__c, Tile_4_Title_Label__c
			FROM GC_Logged_Out_Landing_Tiles__mdt
			WHERE Country_Code__c =: countryCode
			LIMIT 1];
		}
		catch(Exception e){
			System.debug('GC_Logged_Out_Landing_Tiles__mdt failed '+ e);
			return null;
		}

		return dynamicTileRecord;
	}
    
	@auraEnabled
    public static void shareContracts(){
        User currentUser = [SELECT Id, Contact.AccountId, contactId, Portal_Country__c from user where id=: userInfo.getUserId() WITH USER_MODE];
        //creating the instance for without sharing 
        contractsData contractsWrapper = new contractsData();
        contractsWrapper.createContractShare(currentUser, currentUser.Contact.AccountId);
    }    
    
    private without sharing class contractsData {
        
        private void createContractShare(User user, Id accountId) {
            if(user.Portal_Country__c != null){
                TA_Country__c countrySettings = GP_Utility.getCountrySettings(user.Portal_Country__c);
                List < Contract_c__c > contracts = [SELECT Id, RecordTypeId FROM Contract_c__c WHERE Account__c = : accountId and source__c IN: countrySettings.Source_DB__c.split(';')];
                
                List<Contract_c__Share> notSharedContrIds = [select id,ParentId, UserOrGroupId  from Contract_c__Share  where ParentId IN: contracts and UserOrGroupId !=: user.Id];
                System.debug('not shared contracts size:'+notSharedContrIds.size());
                
                Map<String, Contract_c__Share> mapStrByContName = new Map<String, Contract_c__Share>();
                // Set<String> accCustNum = new Set<String>();
        
                // Map unique Account Names
                for (Contract_c__Share contName:notSharedContrIds) {
                    //mapStrByAcctName.put(acctName.Account__r.Name, acctName);
                    mapStrByContName.put(contName.ParentId, contName);
                }
                
                system.debug('map values are: ' + mapStrByContName.values());
                list < Contract_c__Share > contractShares = new list < Contract_c__Share > ();
                
                for (Contract_c__Share notSharedContr: mapStrByContName.values()) {
                    Contract_c__Share contractShare = new Contract_c__Share();
                    contractShare.ParentId = notSharedContr.ParentId;
                    contractShare.UserOrGroupId = user.id;
                    contractShare.AccessLevel = 'Read';
					contractShare.RowCause = 'Manual';
                    contractShares.add(contractShare);
                }
                list<Contract_Document__c> contractDocuments = [SELECT Id FROM Contract_Document__c WHERE Contract__c IN :mapStrByContName.keySet() AND isExternal__c = TRUE];
				list<Contract_Document__Share> contractDocumentShares = new list<Contract_Document__Share>();
				for(Contract_Document__c cd : contractDocuments){
					Contract_Document__Share contractDocumentShare = new Contract_Document__Share();
					contractDocumentShare.ParentId = cd.Id;
					contractDocumentShare.UserOrGroupId = user.id;
					contractDocumentShare.AccessLevel = 'Read';
					contractDocumentShare.RowCause = 'Manual';
					contractDocumentShares.add(contractDocumentShare);
				}
                //list < Contract_c__Share > contractShares = new list < Contract_c__Share > ();
                system.debug('user id = ' + user.id);
                
                /*for (Contract_c__Share notSharedContr: notSharedContrIds) {
                    Contract_c__Share contractShare = new Contract_c__Share();
                    contractShare.ParentId = notSharedContr.ParentId;
                    contractShare.UserOrGroupId = user.id;
                    contractShare.AccessLevel = 'Read';
                    contractShares.add(contractShare);
                } */
                system.debug('no of contracts to share:'+contractShares);
                if(contractShares.size()>0){
                    insert contractShares;
                }
				if (contractDocumentShares.size() > 0){
					insert contractDocumentShares;
				}
				GC_CVA_AssetSharing.createCvaAssetShares(user); // US-28374 - create Asset__Share records related to Aftermarket (CVA) contract assets
            }else{
                system.debug('portal country is null. not able to share the contracts.');
            }
        }
    
    }
    
}