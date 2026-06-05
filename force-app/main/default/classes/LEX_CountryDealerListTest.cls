/**
 * @author  dbacher, salesforce.com
 * @date    9/7/18
 * @group   
 *
 * @description
 * Summary:      Tests LEX_CountryDealerList
 * Test Class:   
 *
 * @changes
 * -----------------------------------------------------------------------------
 * Date         Developer           Description
 * -----------------------------------------------------------------------------
 * 9/7/18      dbacher              US554
 */

@isTest
private class LEX_CountryDealerListTest {

	static Account acc;
	static Account acc1;
	static Contact c;
	static TA_Country__c countr = new TA_Country__c();
	static TA_Country__c countr1;
	static TA_DealerMerchProgram__c dealerMerchProgram;
	static TA_DealerCountryMerchProgram__c dealerCountryMerchProgram;
	static list <TA_Country__c> countryList = new list <TA_Country__c>();
	static TA_MerchandiseProgram__c merchProgram;
	static list<contact> contac = new list<contact>();
	static list<Account> accList = new list<Account>();
	static List<TA_DealerMerchProgram__c> dealerList =  new List<TA_DealerMerchProgram__c>();

	static{
		//setting up Account
		insertAccount();
		//setting up contact
		insertContact();
		//setting up TA_Countries
		insertCountries();
		//setting up TA_MerchandiseProgram
		insertMerchandisePrograms();
		//setting up TA_DealerMerchProgram
		insertDealerMerchPrograms();
		//setting up TA_DealerCountryMerchProgram__c
		insertDealerCountry();
	}

	static testMethod void testBehavior() {
		Test.startTest();

		List<GC_Utility.PicklistOption> countryPickList = LEX_CountryDealerList.getCountryListValues();
		System.assertEquals(1, countryPickList.size());

		List<Account> vendorList = LEX_CountryDealerList.getVendorList(merchProgram.Id, null);
		System.assertEquals(0, vendorList.size());

		vendorList = LEX_CountryDealerList.getVendorList(merchProgram.Id, 'US');
		System.assertEquals(1, vendorList.size());

		LEX_CountryDealerList.saveDealers(merchProgram.Id, 'US', new List<Account>{vendorList[0]}, vendorList);
		System.assertEquals(2, [SELECT Id FROM TA_DealerMerchProgram__c WHERE Offer__c = : merchProgram.Id].size());

		Test.stopTest();
	}

	private static void insertAccount(){
		String accrecordtypeId = [select Id from RecordType where DeveloperName = 'Dealer_Account_Type' LIMIT 1].Id;

		acc= new Account();
		acc.Name='testDealer';
		acc.CurrencyIsoCode='USD';
		acc.Account_Country__c='US';
		acc.Dealer_Code_del__c = 'test';
		acc.SOURCE__c = 'US';
		acc.Recordtypeid=accrecordtypeId;
		acc.ParentId = null;
		accList.add(acc);

		acc1= new Account();
		acc1.Name='testDealer1';
		acc1.CurrencyIsoCode='USD';
		acc1.Account_Country__c='US';
		acc1.Dealer_Code_del__c = 'test';
		acc1.SOURCE__c = 'US';
		acc1.Recordtypeid=accrecordtypeId;
		acc1.ParentId = null;
		accList.add(acc1);

		insert accList;
	}

	private static void insertContact(){
		c = new Contact();
		c.lastName = 'contact';
		c.firstName = 'Test';
		c.AccountId = accList[1].id;
		c.Reason_for_No_Email__c ='Does not have email address';
		c.Reason_for_No_Mobile_Number__c ='Does not have mobile number.';
		c.Contact_Type__c ='Customer';
		c.Country_of_Residence__c ='Australia';
		c.Contact_Source__c ='Online';

		//contac.add(c);
		insert c;
	}

	private static void insertCountries(){
		countryList = new list<TA_Country__c>();
		countr= new TA_Country__c();
		countr.Name='United States';
		countr.Country_Code__c='US';
		// countr.Geo_Region__c='North America';
		countr.CurrencyIsoCode = 'USD';
		// countr.Available_Partnership_Levels__c = 'Platinum';
		insert countr;

		/*countr1= new TA_Country__c();
		countr1.Name='United Kingdom';
		countr1.Country_Code__c='US';
		// countr1.Geo_Region__c='North America';
		// countr1.CurrencyIsoCode = 'USD';
		// countr1.Available_Partnership_Levels__c = 'Gold';

		countryList .add(countr);
		countryList .add(countr1);
		insert countryList;*/
		system.debug('country record inserted' +countryList );
	}

	private static void insertMerchandisePrograms(){
		merchProgram= new TA_MerchandiseProgram__c();
		merchProgram.Description__c='Description';
		merchProgram.Disclaimer__c='Disclaimer';
		merchProgram.End_Date__c=System.Today()+1;
		merchProgram.Start_Date__c=System.Today();
		merchProgram.Stackable__c=true;
		merchProgram.USED_NEW__c='USED';
		merchProgram.VariancePercent__c = 10.00;
		merchProgram.CurrencyIsoCode = countr.CurrencyIsoCode;
		merchProgram.Name = 'New Merch Prg';
        merchProgram.country__c = countr.Id;
		insert merchProgram;
	}

	private static void insertDealerMerchPrograms(){
		dealerMerchProgram = new TA_DealerMerchProgram__c();
		//System.debug('*****account id to add:'+contac[0].AccountId);
		//dealerMerchProgram.Dealer_Name__c = contac[0].AccountId;
		dealerMerchProgram.Dealer_Name__c = c.AccountId;
		dealerMerchProgram.CurrencyIsoCode = 'USD';
		dealerMerchProgram.Offer__C= merchProgram.id;
		//  dealerMerchProgram.Dealer_Name__r.Account_Country__c = 'US';
		//dealerList.add(dealerMerchProgram);
		insert dealerMerchProgram;
	}

	private static void insertDealerCountry(){
		dealerCountryMerchProgram = new TA_DealerCountryMerchProgram__c();
		dealerCountryMerchProgram.Country__c = countr.Id;
		dealerCountryMerchProgram.Merchandise_Program__c = merchProgram.Id;
		insert dealerCountryMerchProgram;
	}
}