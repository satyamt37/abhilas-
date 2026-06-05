/**
 * @author  dbacher, salesforce.com
 * @date    9/6/18
 * @group   
 *
 * @description
 * Summary:      Conversion of CountryDealerList.cls
 * Test Class:   LEX_CountryDealerListTest
 *
 * @changes
 * -----------------------------------------------------------------------------
 * Date         Developer           Description
 * -----------------------------------------------------------------------------
 * 9/6/18      dbacher              US554
 */

public with sharing class LEX_CountryDealerList {

	@AuraEnabled
	public static List<GC_Utility.PicklistOption> getCountryListValues() {
		List<GC_Utility.PicklistOption> options = new List<GC_Utility.PicklistOption>();
		for (TA_Country__c t : [SELECT Name, Country_Code__c FROM TA_Country__c ORDER BY Name]) {
			options.add(new GC_Utility.PicklistOption(t.Country_Code__c, t.Name));
		}
		return options;
	}

	@AuraEnabled
	public static List<Account> getVendorList(Id merchandiseId, String countryCodes) {
		List<Account> accounts = new List<Account>();
		Set<String> countryCodeSet = new Set<String>();
		if (String.isNotBlank(countryCodes)) {
			List<String> temp = countryCodes.split(';');
			countryCodeSet.addAll(temp);
		}

		Set<String> dlrPresent = new Set<String>();
		for (TA_DealerMerchProgram__c dlrMerch : [
				SELECT Id, Name, Dealer_Name__c, Offer__c
				FROM TA_DealerMerchProgram__c
				WHERE Offer__c = :merchandiseId
		]) {
			dlrPresent.add(dlrMerch.Dealer_Name__c);
		}

		System.debug('dlrPresent ' + dlrPresent);

		if (!countryCodeSet.isEmpty()) {
			accounts = [
					SELECT Name, Id, Account_Country__c, Dealer_Code_del__c, Source__c
					FROM Account
					WHERE (RecordType.Name = 'Dealer Account Type' OR RecordType.Name = 'Unison Dealer Account Type')
					AND Account_Country__c = :countryCodeSet
					AND Account_Country__c <> null
					AND ParentId = null
					AND Id NOT IN :dlrPresent
					LIMIT 1000
			];
		}
		else {
			Set<Id> vendorlist = new Set<Id>();
			for (TA_DealerMerchProgram__c dmerch : [
					SELECT Id, Name, Dealer_Name__c, Offer__c
					FROM TA_DealerMerchProgram__c
					WHERE Offer__c = :merchandiseId
			]) {
				vendorlist.add(dmerch.Dealer_Name__c);
			}

			accounts = [
					SELECT Name, Id, Account_Country__c, Dealer_Code_del__c, Source__c
					FROM Account
					WHERE (RecordType.Name = 'Dealer Account Type' OR RecordType.Name = 'Unison Dealer Account Type')
					AND Id = :vendorlist
					AND Id NOT IN :dlrPresent
			];
		}

		return accounts;
	}

	@AuraEnabled
	public static void saveDealers(Id merchandiseId, String countryCodes, List<Account> selectedAccounts, List<Account> allAccounts) {
		List<TA_DealerMerchProgram__c> insertDealerMerchList = new List<TA_DealerMerchProgram__c>();
		List<TA_DealerMerchProgram__c> deleteDealerMerchList = new List<TA_DealerMerchProgram__c>();
		List<TA_DealerCountryMerchProgram__c> dlrCountriesList = new List<TA_DealerCountryMerchProgram__c>();
		List<Id> deleteDealerMerchId = new List<Id>();

		Set<String> countryCodeSet = new Set<String>();
		if (String.isNotBlank(countryCodes)) {
			List<String> temp = countryCodes.split(';');
			countryCodeSet.addAll(temp);
		}

		Map<Id, Account> vendorsMap = new Map<Id, Account>();
		Set<String> cntryCodes = new Set<String>();
		for (Account a : allAccounts) {
			vendorsMap.put(a.Id, a);
			cntryCodes.add(a.Account_Country__c);

			if (selectedAccounts.contains(a)) {
				TA_DealerMerchProgram__c newDealerMerch = new TA_DealerMerchProgram__c();
				newDealerMerch.Offer__c = merchandiseId;
				newDealerMerch.Dealer_Name__c = a.Id;
				insertDealerMerchList.add(newDealerMerch);
			}
			else {
				deleteDealerMerchId.add(a.Id);
			}
		}

		Set<String> countriesPrsnt = new Set<String>();
		for (TA_DealerCountryMerchProgram__c dlrCntry : [
				SELECT Id, Country__c, Merchandise_Program__c
				FROM TA_DealerCountryMerchProgram__c
				WHERE Merchandise_Program__c = :merchandiseId
		]) {
			countriesPrsnt.add(dlrCntry.Country__c);
		}

		for (TA_Country__c cntry : [
				SELECT Id, Name, Country_Code__c
				FROM TA_Country__c
				WHERE Country_Code__c IN :countryCodeSet
				AND Id NOT IN :countriesPrsnt
				AND Country_Code__c IN :cntryCodes
		]) {
			TA_DealerCountryMerchProgram__c dlrCntryMerchPrgm = new TA_DealerCountryMerchProgram__c();
			dlrCntryMerchPrgm.country__c = cntry.id;
			dlrCntryMerchPrgm.Merchandise_Program__c = merchandiseId;
			dlrCountriesList.add(dlrCntryMerchPrgm);
		}

		if (!insertDealerMerchList.isEmpty() && insertDealerMerchList.size() > 0) {
			insert insertDealerMerchList;
			if (!dlrCountriesList.isEmpty()) {
				insert dlrCountriesList;
			}
		}

		if (!deleteDealerMerchId.isEmpty()) {
			deleteDealerMerchList = [SELECT Id FROM TA_DealerMerchProgram__c WHERE Dealer_Name__c = :deleteDealerMerchId];
		}

		if (!deleteDealerMerchList.isEmpty()) {
			delete deleteDealerMerchList;
		}
	}
}