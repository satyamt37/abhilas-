/**
 * @author  dbacher, salesforce.com
 * @date    8/15/18
 * @group   
 *
 * @description
 * Summary:      Code lifted from GP_UserAccountLookupController and updated to remove cookie and apex page references
 * Test Class:   GC_UserAccountLookupControllerTest
 *
 * @changes
 * -----------------------------------------------------------------------------
 * Date         Developer           Description
 * -----------------------------------------------------------------------------
 * 8/15/18      dbacher             US307
 */

public with sharing class GC_UserAccountLookupController {

	@AuraEnabled
	public static List<PicklistOption> getSearchOptions() {
		List<PicklistOption> options = new List<PicklistOption>();
		options.add(new PicklistOption('Username', System.Label.GP_Username));
		options.add(new PicklistOption('Contract', System.Label.GP_Contract));
        options.add(new PicklistOption('Cat Card Number', System.Label.GC_CAT_Card_searchoption));
		options.add(new PicklistOption('Vantage Rewards Number', System.Label.GC_RR_vantageRewardsNumber));
		options.add(new PicklistOption('CCAN', System.Label.GP_CCAN));
		options.add(new PicklistOption('Email', System.Label.GP_Email));
		return options;
	}

	@AuraEnabled
	public static LookupResponse search(String searchType, String searchValue) {
		System.debug('searchType Cat Card number' + searchType);
		System.debug('searchValue Cat Card number' + searchValue);		
		searchType = String.escapeSingleQuotes(searchType);
		searchValue = String.escapeSingleQuotes(searchValue);
		LookupResponse response = new LookupResponse();
		if (searchType == 'Username') {
			response = searchByUsername(searchValue);
		}
        else if (searchType == 'Cat Card Number') {
			response = searchByCatcard(searchValue);
		}
		else if (searchType == 'Contract') {
			response = searchByContract(searchValue);
		}
		else if (searchType == 'CCAN') {
			response = searchByCCAN(searchValue);
		}
		else if (searchType == 'Vantage Rewards Number') {
			response = searchByVantageRewardsNumber(searchValue);
		}
		else if (searchType == 'Email') {
			response = searchByEmail(searchValue);
		}
		return response;
	}

	@AuraEnabled
	public static void removeAccount(String removeAcctId, String searchUserId) {
		try {
			removeAcctId = String.escapeSingleQuotes(removeAcctId);
			searchUserId = String.escapeSingleQuotes(searchUserId);
			list<sObject> accCheckAccount = AccessControllUtil.AccessCheck(removeAcctId);
			list<sObject> accCheckUser = AccessControllUtil.AccessCheck(searchUserId);
            if (accCheckAccount.size() > 0 && accCheckUser.size() > 0){
				GP_RemoveSharing remover = new GP_RemoveSharing();
				remover.removeAccount(accCheckAccount[0].Id, accCheckUser[0].Id);
            }		
			//system.debug('about to do search again');
		}
		catch(Exception e){
			throw new AuraHandledException(e.getMessage());
		}
	}

	private static LookupResponse searchByUsername(String searchField) {
		LookupResponse response = new LookupResponse();
		String loyaltyTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Loyalty_Account_Type').getRecordTypeId();
		String virtualTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Virtual_Account_Type').getRecordTypeId();
		System.debug('Searching Username');
		//Get the user record
		response.userSearch = [
				SELECT Id, name, username, email, federationIdentifier, CreatedDate, LastLoginDate, ContactId
				FROM user
				WHERE isactive = true
				AND usertype = 'PowerCustomerSuccess'
				AND ((username =:searchField OR username = :GP_Utility.addPortalSuffix(searchField)) OR federationidentifier = :searchField)
				WITH USER_MODE
				LIMIT 1
		];
		System.debug('RESET ' + response.userSearch);
		if (response.userSearch.size() > 0) {
			User user = response.userSearch[0];
			response.searchUserId = user.Id;

			//Get the Account under which the user's contact record is located
			List<Account> primaryAcct = [
					SELECT Id, Name, CCAN__c,RR_Loyalty_Account_Status__c, AccountNumber, RR_CCID__c,  SOURCE__c, Cust_Number_of_Contracts__c, Total_Contracts_Financed__c,Account_Classification_TSYS__c,Product_Type_TSYS__c, Comm_Acct_Num__c, Cust_Type_of_Business__c
					FROM Account
					WHERE Id IN (SELECT accountId FROM Contact WHERE Id = :user.contactId) AND recordTypeId != :GP_Utility.getCARecordType() AND recordTypeId != :loyaltyTypeId
					AND (NOT source__c LIKE '%TSYS_%')
					WITH USER_MODE];
			response.primaryAcct = convertAccountToAccountWrapper(primaryAcct);
                
        System.debug('GP_Utility.getCARecordType()******* ' + GP_Utility.getCARecordType());
		System.debug('primaryAcct********** ' + primaryAcct);
            
         List<Account> primarycommAcct = [
					SELECT Id, Name, CCAN__c, RR_Loyalty_Account_Status__c, AccountNumber, RR_CCID__c, SOURCE__c, Cust_Number_of_Contracts__c, Total_Contracts_Financed__c,Account_Classification_TSYS__c,Product_Type_TSYS__c, Comm_Acct_Num__c, Cust_Type_of_Business__c
					FROM Account
					WHERE Id IN (SELECT accountId FROM Contact WHERE Id = :user.contactId) AND recordTypeId != :loyaltyTypeId
					AND source__c LIKE '%TSYS_%'
					WITH USER_MODE];
			response.primarycommAcct = convertAccountToAccountWrapper(primarycommAcct);
                
		System.debug('primarycommAcct********** ' + primarycommAcct);

		List<Account> primaryvantageAcct = [
					SELECT Id, Name, AccountNumber, RR_CCID__c, RR_Loyalty_Account_Status__c, CCAN__c, SOURCE__c, Cust_Number_of_Contracts__c, Total_Contracts_Financed__c,Account_Classification_TSYS__c,Product_Type_TSYS__c, Comm_Acct_Num__c, Cust_Type_of_Business__c
					FROM Account
					WHERE Id IN (SELECT accountId FROM Contact WHERE Id = :user.contactId) AND recordTypeId = :loyaltyTypeId
					WITH USER_MODE];
			response.primaryvantageAcct = convertAccountToAccountWrapper(primaryvantageAcct);
                
		System.debug('primaryvantageAcct********** ' + primaryvantageAcct);
            

			if (primaryAcct.size() > 0) {
				//Get other LL Accounts to which user has access
				List<Account> accts = [
						SELECT Id, Name, CCAN__c, RR_Loyalty_Account_Status__c, AccountNumber, RR_CCID__c, SOURCE__c, Cust_Number_of_Contracts__c, Total_Contracts_Financed__c,Account_Classification_TSYS__c,Product_Type_TSYS__c, Comm_Acct_Num__c, Cust_Type_of_Business__c
						FROM Account
						WHERE Id IN (SELECT accountId FROM AccountShare WHERE userorgroupid = :user.Id)
						AND recordTypeId != :GP_Utility.getCARecordType() AND recordTypeId != :loyaltyTypeId AND recordTypeId != :virtualTypeId 
						AND Id != :primaryAcct[0].Id
						WITH USER_MODE
						ORDER BY recordtypeid, source__c
				];
				response.accts = convertAccountToAccountWrapper(accts);
                System.debug('GP_Utility.getCARecordType() ' + GP_Utility.getCARecordType());
				System.debug('accts.accts ' + accts);
                System.debug('user.Id ' + user.Id);

				System.debug('response.accts ' + response.accts);

				//Get other Commercial Accounts to which user has access
				List<Account> commAccts = [
						SELECT Id, Name, CCAN__c, RR_Loyalty_Account_Status__c, AccountNumber, RR_CCID__c, SOURCE__c, Cust_Number_of_Contracts__c, Total_Contracts_Financed__c,Account_Classification_TSYS__c,Product_Type_TSYS__c, Comm_Acct_Num__c, Cust_Type_of_Business__c
						FROM Account
						WHERE Id IN (SELECT accountId FROM AccountShare WHERE userorgroupid = :user.Id)
						AND recordTypeId = :GP_Utility.getCARecordType() AND Cust_Type_of_Business__c != 'I' AND recordTypeId != :loyaltyTypeId
						AND Id != :primaryAcct[0].Id
						WITH USER_MODE
						ORDER BY recordtypeid, source__c
				];
				response.commAccts = convertAccountToAccountWrapper(commAccts);

				System.debug('response.commAccts ' + response.commAccts);

				List<Account> vanAccts = [
						SELECT Id, Name, CCAN__c, RR_Loyalty_Account_Status__c, AccountNumber, RR_CCID__c, SOURCE__c, Cust_Number_of_Contracts__c, Total_Contracts_Financed__c,Account_Classification_TSYS__c,Product_Type_TSYS__c, Comm_Acct_Num__c, Cust_Type_of_Business__c
						FROM Account
						WHERE Id IN (SELECT accountId FROM AccountShare WHERE userorgroupid = :user.Id)
						AND recordTypeId = :loyaltyTypeId
						AND Id != :primaryAcct[0].Id
						WITH USER_MODE
						ORDER BY recordtypeid, source__c
				];
				response.vanAccts = convertAccountToAccountWrapper(vanAccts);

				System.debug('response.vanAccts' + response.vanAccts);

				//Get all contracts from all accounts, including the primary account
				response.conts = [
						SELECT name, source__c, contract_status__c, contract_status_code__c, account__c, account__r.ccan__c
						FROM Contract_c__c
						WHERE account__c IN :accts
						OR account__c = :primaryAcct[0].Id
						WITH USER_MODE
						LIMIT 999
				];

				//Build a map of Account CCANs to use later...
				Map<Id, String> acctMap = new Map<Id, String>();
				for (Account acct : accts) {
					acctMap.put(acct.Id, acct.ccan__c);
				}
				acctMap.put(primaryAcct[0].Id, primaryAcct[0].ccan__c);
				//Loop over the contracts to mark off any that are in bad legal status
				response.badConts = new List<Contract_c__c>();
				for (Contract_c__c cont : response.conts) {
					string allowedCodes = GP_Properties__c.getInstance('Allowed Legal Status').Long_Value__c;
					//if (cont.contract_status_code__c != null && !allowedCodes.Contains(cont.contract_status_code__c)) {
						response.badConts.add(cont);
					//}
				}
			}
           	else if(primarycommAcct.size() > 0) {
                List<Account> commAccts = [
						SELECT Id, Name, CCAN__c, RR_Loyalty_Account_Status__c, AccountNumber, RR_CCID__c,  SOURCE__c, Cust_Number_of_Contracts__c, Total_Contracts_Financed__c,Account_Classification_TSYS__c,Product_Type_TSYS__c, Comm_Acct_Num__c, Cust_Type_of_Business__c
						FROM Account
						WHERE Id IN (SELECT accountId FROM AccountShare WHERE userorgroupid = :user.Id)
						AND recordTypeId = :GP_Utility.getCARecordType() AND Cust_Type_of_Business__c != 'I' AND recordTypeId != :loyaltyTypeId
						AND Id != :primarycommAcct[0].Id
						WITH USER_MODE
						ORDER BY recordtypeid, source__c
				];
				response.commAccts = convertAccountToAccountWrapper(commAccts);

             	System.debug('commAccts.commAccts.commAccts ' + response.commAccts);
               
               	List<Account> accts = [
						SELECT Id, Name, CCAN__c, RR_Loyalty_Account_Status__c, AccountNumber, RR_CCID__c, SOURCE__c, Cust_Number_of_Contracts__c, Total_Contracts_Financed__c,Account_Classification_TSYS__c,Product_Type_TSYS__c, Comm_Acct_Num__c, Cust_Type_of_Business__c
						FROM Account
						WHERE Id IN (SELECT accountId FROM AccountShare WHERE userorgroupid = :user.Id)
						AND recordTypeId != :GP_Utility.getCARecordType() AND recordTypeId != :loyaltyTypeId AND recordTypeId != :virtualTypeId 
						AND Id != :primarycommAcct[0].Id
						WITH USER_MODE
						ORDER BY recordtypeid, source__c
				];
				response.accts = convertAccountToAccountWrapper(accts);
                System.debug('GP_Utility.getCARecordType() ' + GP_Utility.getCARecordType());
				System.debug('accts.accts ' + accts);
                System.debug('user.Id ' + user.Id);

				System.debug('response.accts ' + response.accts);

				List<Account> vanAccts = [
						SELECT Id, Name, CCAN__c, RR_Loyalty_Account_Status__c, AccountNumber, RR_CCID__c, SOURCE__c, Cust_Number_of_Contracts__c, Total_Contracts_Financed__c,Account_Classification_TSYS__c,Product_Type_TSYS__c, Comm_Acct_Num__c, Cust_Type_of_Business__c
						FROM Account
						WHERE Id IN (SELECT accountId FROM AccountShare WHERE userorgroupid = :user.Id)
						AND recordTypeId = :loyaltyTypeId
						AND Id != :primarycommAcct[0].Id
						WITH USER_MODE
						ORDER BY recordtypeid, source__c
				];
				response.vanAccts = convertAccountToAccountWrapper(vanAccts);

				System.debug('response.vanAccts' + response.vanAccts);
			}
			else if(primaryvantageAcct.size() > 0){
				System.debug('Vantage IF');
				//Get other LL Accounts to which user has access
				List<Account> accts = [
						SELECT Id, Name, CCAN__c, RR_Loyalty_Account_Status__c, AccountNumber, RR_CCID__c, SOURCE__c, Cust_Number_of_Contracts__c, Total_Contracts_Financed__c,Account_Classification_TSYS__c,Product_Type_TSYS__c, Comm_Acct_Num__c, Cust_Type_of_Business__c
						FROM Account
						WHERE Id IN (SELECT accountId FROM AccountShare WHERE userorgroupid = :user.Id)
						AND recordTypeId != :GP_Utility.getCARecordType() AND recordTypeId != :loyaltyTypeId AND recordTypeId != :virtualTypeId 
						AND Id != :primaryvantageAcct[0].Id
						WITH USER_MODE
						ORDER BY recordtypeid, source__c
				];
				response.accts = convertAccountToAccountWrapper(accts);
				System.debug('accts.accts ' + accts);
                System.debug('user.Id ' + user.Id);

				System.debug('response.accts ' + response.accts);

				//Get other Commercial Accounts to which user has access
				List<Account> commAccts = [
						SELECT Id, Name, CCAN__c, RR_Loyalty_Account_Status__c, AccountNumber, RR_CCID__c, SOURCE__c, Cust_Number_of_Contracts__c, Total_Contracts_Financed__c,Account_Classification_TSYS__c,Product_Type_TSYS__c, Comm_Acct_Num__c, Cust_Type_of_Business__c
						FROM Account
						WHERE Id IN (SELECT accountId FROM AccountShare WHERE userorgroupid = :user.Id)
						AND recordTypeId = :GP_Utility.getCARecordType() AND Cust_Type_of_Business__c != 'I' AND recordTypeId != :loyaltyTypeId
						AND Id != :primaryvantageAcct[0].Id
						WITH USER_MODE
						ORDER BY recordtypeid, source__c
				];
				response.commAccts = convertAccountToAccountWrapper(commAccts);

				System.debug('response.commAccts ' + response.commAccts);

				List<Account> vanAccts = [
						SELECT Id, Name, CCAN__c, RR_Loyalty_Account_Status__c, AccountNumber, RR_CCID__c, SOURCE__c, Cust_Number_of_Contracts__c, Total_Contracts_Financed__c,Account_Classification_TSYS__c,Product_Type_TSYS__c, Comm_Acct_Num__c, Cust_Type_of_Business__c
						FROM Account
						WHERE Id IN (SELECT accountId FROM AccountShare WHERE userorgroupid = :user.Id)
						AND recordTypeId = :loyaltyTypeId 
						AND Id != :primaryvantageAcct[0].Id
						WITH USER_MODE
						ORDER BY recordtypeid, source__c
				];
				response.vanAccts = convertAccountToAccountWrapper(vanAccts);

				System.debug('response.vanAccts' + response.vanAccts);

				//Get all contracts from all accounts, including the primary account
				response.conts = [
						SELECT name, source__c, contract_status__c, contract_status_code__c, account__c, account__r.ccan__c
						FROM Contract_c__c
						WHERE account__c IN :accts
						OR account__c = :primaryvantageAcct[0].Id
						WITH USER_MODE
						LIMIT 999
				];

				//Build a map of Account CCANs to use later...
				Map<Id, String> acctMap = new Map<Id, String>();
				for (Account acct : accts) {
					acctMap.put(acct.Id, acct.ccan__c);
				}
				acctMap.put(primaryvantageAcct[0].Id, primaryvantageAcct[0].ccan__c);
				//Loop over the contracts to mark off any that are in bad legal status
				response.badConts = new List<Contract_c__c>();
				for (Contract_c__c cont : response.conts) {
					string allowedCodes = GP_Properties__c.getInstance('Allowed Legal Status').Long_Value__c;
					//if (cont.contract_status_code__c != null && !allowedCodes.Contains(cont.contract_status_code__c)) {
						response.badConts.add(cont);
					//}
				}
			}
		}
		else {
			throw new AuraHandledException(System.Label.GP_Username_not_found_in_Portal);
			//ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, System.Label.GP_Username_not_found_in_Portal));
		}

		//Check for previous AE permissions
		response.AEUsers = [SELECT name, ccan__c, source__c FROM AEUser__c WHERE name = :searchField];

                     System.debug('response.response.response ' + response);

		return response;
	}

	private static LookupResponse searchByEmail(String searchField) {
		LookupResponse response = new LookupResponse();
		System.debug('Searching Email');
		response.userSearch = [
				SELECT name, email, username, federationIdentifier, CreatedDate, LastLoginDate
				FROM user
				WHERE isactive = true AND usertype = 'PowerCustomerSuccess'
				AND email = :searchField
				WITH USER_MODE
		];
		if (response.userSearch.size() < 1) {
			throw new AuraHandledException(System.Label.GP_Email_address_not_found);
			//ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, System.Label.GP_Email_address_not_found));
		}
		
		return response;
	}

	private static LookupResponse searchByContract(String searchField) {
		LookupResponse response = new LookupResponse();
		
		System.debug('Searching Contract');
		//Get the contract
		List<Contract_c__c> conts = [
				SELECT name, account__c, source__c, Branch__c, Branch_Code__c, Branch_Code_Short__c, contract_status__c, blocked_from_portal__c
				FROM Contract_c__c
				WHERE name = :searchField
				WITH USER_MODE
		];
		if (conts.size() == 0) {
			throw new AuraHandledException(System.Label.GP_Contract_not_found);
			//ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, System.Label.GP_Contract_not_found));
		}
		else {
			Contract_c__c cont = conts[0];

			//Take note if it's an ineligible branch
			String allowedBranches = GP_Properties__c.getInstance('Allowed Branch Codes').Long_Value__c;

			System.debug('cont.source__c:' + cont.source__c);
			System.debug('cont.source__c:' + cont);
			/*List<TA_Country__c> settings = [SELECT country_code__c, GP_Restricted_Legal_Status_Codes__c, GP_Restricted_Branch_Code__c, Source_DB__c FROM TA_Country__c];
			System.debug('settings:' + settings);*/

			TA_Country__c setting = [
					SELECT country_code__c, GP_Restricted_Legal_Status_Codes__c, GP_Restricted_Branch_Code__c
					FROM TA_Country__c
					WHERE Source_DB__c INCLUDES (:cont.source__c)
					WITH USER_MODE
					LIMIT 1
			];

			System.debug('country code = ' + setting.country_code__c);
			System.debug('legal codes = ' + setting.GP_Restricted_Legal_Status_Codes__c);
			System.debug('branch codes = ' + setting.GP_Restricted_Branch_Code__c);

			Set<String> restrictedBranchCodes = new Set<String>();
			if (setting.GP_Restricted_Branch_Code__c != null) {
				restrictedBranchCodes = new Set<String>((setting.GP_Restricted_Branch_Code__c).split(';'));
			}
			System.debug('restricted branch Codes = ' + restrictedBranchCodes);

			if (restrictedBranchCodes != null && restrictedBranchCodes.contains(cont.Branch__c)) {
				response.badBranch = cont.Branch__c;
				response.isBadBranch = true;
			}

			//Take note if it's IN bad legal status
			String allowedCodes = GP_Properties__c.getInstance('Allowed Legal Status').Long_Value__c;
			Set<String> restrictedLegalCodes = new Set<String>();
			if (setting.GP_Restricted_Legal_Status_Codes__c != null) {
				restrictedLegalCodes = new Set<String>((setting.GP_Restricted_Legal_Status_Codes__c).split(';'));
			}
			System.debug('restricted legal Codes = ' + restrictedLegalCodes);

			if (restrictedLegalCodes != null && restrictedLegalCodes.Contains(cont.contract_status__c)) {
				response.legalStatus = cont.contract_status__c;
				response.isLegal = true;
			}

			//Take note if it's blocked
			if (cont.blocked_from_portal__c == true) {
				response.isBlocked = true;
			}

			//Grab any users who have automatic visibility from their primary Contact record
			List<Contact> portalContacts = [SELECT Id FROM Contact WHERE accountId = :cont.Account__c WITH USER_MODE];
			List<User> primaryUsers = [SELECT Id FROM User WHERE ContactId IN :portalContacts WITH USER_MODE];
			System.debug('portal contacts = ' + portalContacts);
			System.debug('primary users =' + primaryUsers);

			//Get any other users who have access via accountshares
			List<AccountShare> shares = [SELECT userorgroupid FROM AccountShare WHERE accountId = :conts[0].account__c];
			System.debug('account Id = ' + conts[0].account__c);
			System.debug('account shares = ' + shares);
			response = getAccessUsers(response, primaryUsers, shares);
		}
		
		return response;
	}

    private static LookupResponse searchByCatcard(String searchField) {
		LookupResponse response = new LookupResponse();
		System.debug('Searching Cat Card number' + searchField);
		List<Account> accts = [
				SELECT Id
				FROM Account
				WHERE recordTypeId = :GP_Utility.getCARecordType()
				AND ccan__c = :searchField
				WITH USER_MODE
		];
		if (accts.size() == 0) {
			throw new AuraHandledException(System.Label.GC_CATCard_not_found);
		}
		else {
			//Grab any users who have automatic visibility from their primary Contact record
			List<Contact> portalContacts = [SELECT Id FROM Contact WHERE accountId IN:accts WITH USER_MODE];
			List<User> primaryUsers = [SELECT Id FROM User WHERE ContactId IN :portalContacts WITH USER_MODE];

			//Get any other users who have access via accountshares
			List<AccountShare> shares = [SELECT userorgroupid FROM AccountShare WHERE accountId IN :accts];
			response = getAccessUsers(response, primaryUsers, shares);
		}

		return response;
	}

	private static LookupResponse searchByCCAN(String searchField) {
		LookupResponse response = new LookupResponse();
		System.debug('Searching CCAN');
		List<Account> accts = [
				SELECT Id
				FROM Account
				WHERE recordTypeId != :GP_Utility.getCARecordType()
				AND ccan__c = :searchField
				WITH USER_MODE
		];
		if (accts.size() == 0) {
			throw new AuraHandledException(System.Label.GP_CCAN_not_found);
			//ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, System.Label.GP_CCAN_not_found));
		}
		else {
			//Grab any users who have automatic visibility from their primary Contact record
			List<Contact> portalContacts = [SELECT Id FROM Contact WHERE accountId IN:accts WITH USER_MODE];
			List<User> primaryUsers = [SELECT Id FROM User WHERE ContactId IN :portalContacts WITH USER_MODE];

			//Get any other users who have access via accountshares
			List<AccountShare> shares = [SELECT userorgroupid FROM AccountShare WHERE accountId IN :accts];
			response = getAccessUsers(response, primaryUsers, shares);
		}

		return response;
	}

	private static LookupResponse searchByVantageRewardsNumber(String searchField) {
		LookupResponse response = new LookupResponse();
		String loyaltyTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Loyalty_Account_Type').getRecordTypeId();
		System.debug('Searching Vantage');
		List<Account> accts = [
				SELECT Id
				FROM Account
				WHERE recordTypeId = :loyaltyTypeId
				AND accountnumber = :searchField
				WITH USER_MODE
		];
		if (accts.size() == 0) {
			throw new AuraHandledException(System.Label.GC_RR_vantageRewardsNumber_not_found);
		}
		else {
			//Grab any users who have automatic visibility from their primary Contact record
			List<Contact> portalContacts = [SELECT Id FROM Contact WHERE accountId IN:accts WITH USER_MODE];
			List<User> primaryUsers = [SELECT Id FROM User WHERE ContactId IN :portalContacts WITH USER_MODE];

			//Get any other users who have access via accountshares
			List<AccountShare> shares = [SELECT userorgroupid FROM AccountShare WHERE accountId IN :accts];
			response = getAccessUsers(response, primaryUsers, shares);
		}

		return response;
	}

	private static LookupResponse getAccessUsers(LookupResponse response, List<User> primaryUsers, List<AccountShare> shares) {
		List<Id> UserIds = new List<Id>();
		for (AccountShare share: shares) {
			UserIds.add(share.userorgroupid);
		}
		System.debug('UserIds = ' + UserIds);
		response.accessUsers = [
				SELECT name, email, username, federationIdentifier, CreatedDate, LastLoginDate
				FROM User
				WHERE(Id IN :UserIds OR Id IN :primaryUsers)
				AND usertype = 'PowerCustomerSuccess'
				AND isactive = true
				WITH USER_MODE
		];
		System.debug('access users = ' + response.accessUsers);
		if (response.accessUsers.size() == 0) {
			response.noUsers = true;
		}

		return response;
	}

	private static List<AccountWrapper> convertAccountToAccountWrapper(List<Account> accounts){
        		System.debug('accounts.accounts.accounts.accounts. = ' + accounts);

		List<AccountWrapper> wrappers = new List<AccountWrapper>();
		for(Account a : accounts){
			wrappers.add(new AccountWrapper(a));
		}
		return wrappers;
	}

	public class LookupResponse implements GC_Aattributeable {
		@AuraEnabled public List<User> userSearch { get; set; }
		@AuraEnabled public List<AEUser__c> AEUsers { get; set; }
		@AuraEnabled public List<AccountWrapper> primaryAcct { get; set; }
        @AuraEnabled public List<AccountWrapper> primarycommAcct { get; set; }
		@AuraEnabled public List<AccountWrapper> primaryvantageAcct { get; set; }
		@AuraEnabled public List<AccountWrapper> accts { get; set; }
		@AuraEnabled public List<AccountWrapper> commAccts { get; set; }
		@AuraEnabled public List<AccountWrapper> vanAccts { get; set; }
		@AuraEnabled public List<Contract_c__c> conts { get; set; }
		@AuraEnabled public List<Contract_c__c> badConts { get; set; }
		@AuraEnabled public List<User> accessUsers { get; set; }
		@AuraEnabled public Boolean noUsers { get; set; }
		@AuraEnabled public Boolean isBadBranch { get; set; }
		@AuraEnabled public String badBranch { get; set; }
		@AuraEnabled public Boolean isLegal { get; set; }
		@AuraEnabled public String legalStatus { get; set; }
		@AuraEnabled public Boolean isBlocked { get; set; }
		@AuraEnabled public Id removeAcctId { get; set; }
		@AuraEnabled public Id searchUserId { get; set; }

		public LookupResponse() {
			userSearch = new List<User>();
			AEUsers = new List<AEUser__c>();
			primaryAcct = new List<AccountWrapper>();
            primarycommAcct = new List<AccountWrapper>();
			primaryvantageAcct = new List<AccountWrapper>();
			accts = new List<AccountWrapper>();
			commAccts = new List<AccountWrapper>();
			vanAccts = new List<AccountWrapper>();
			conts = new List<Contract_c__c>();
			badConts = new List<Contract_c__c>();
			accessUsers = new List<User>();
			noUsers = false;
			isBadBranch = false;
			badBranch = null;
			isLegal = false;
			isBlocked = false;
		}
	}

	public class AccountWrapper implements GC_Aattributeable{
		@AuraEnabled public String Id { get; set; }
		@AuraEnabled public String Name { get; set; }
		@AuraEnabled public String CCAN { get; set; }
		@AuraEnabled public String Source { get; set; }
		@AuraEnabled public Integer Cust_Number_of_Contracts { get; set; }
		@AuraEnabled public Integer Total_Contracts_Financed { get; set; }
        @AuraEnabled public String Account_Classification_TSYS { get; set; }
        @AuraEnabled public String Product_Type_TSYS { get; set; }
		@AuraEnabled public Integer Inactive_Contracts { get; set; }
		@AuraEnabled public String Comm_Acct_Num { get; set; }
		@AuraEnabled public String Cust_Type_of_Business { get; set; }
		@AuraEnabled public String Status { get; set; }
		@AuraEnabled public String catVantageNumber { get; set; }
		@AuraEnabled public String CCID { get; set; }

		public AccountWrapper(Account a){
			Id = a.Id;
			Name = a.Name;
			CCAN = a.CCAN__c;
			Source = a.Source__c;
			Cust_Number_of_Contracts = a.Cust_Number_of_Contracts__c != null ? Integer.valueOf(a.Cust_Number_of_Contracts__c) : 0;
			Total_Contracts_Financed = a.Total_Contracts_Financed__c != null ? Integer.valueOf(a.Total_Contracts_Financed__c) : 0;
            
            Account_Classification_TSYS = a.Account_Classification_TSYS__c;
            Product_Type_TSYS = a.Product_Type_TSYS__c;
            
			Inactive_Contracts = Total_Contracts_Financed - Cust_Number_of_Contracts;
			Comm_Acct_Num = a.Comm_Acct_Num__c;
			Cust_Type_of_Business = a.Cust_Type_of_Business__c;

			Status = a.RR_Loyalty_Account_Status__c;
			catVantageNumber = a.AccountNumber;
			CCID = a.RR_CCID__c;
		}
	}
	public class PicklistOption implements GC_Aattributeable {
		@AuraEnabled public String label { get; set; }
		@AuraEnabled public String value { get; set; }

		public PicklistOption(String value, String label) {
			this.label = label;
			this.value = value;
		}
	}
}