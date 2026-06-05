/**
 * @author  dbacher, salesforce.com
 * @date    8/23/18
 * @group   
 *
 * @description
 * Summary:      Copied from GP_ContactUs_Guest_Controller due to ApexPage references
 * Test Class:   GC_GlobalContactControllerTest
 *
 * @changes
 * -----------------------------------------------------------------------------
 * Date         Developer           Description
 * -----------------------------------------------------------------------------
 * 8/23/18      dbacher             US280
 */

public with sharing class GC_GlobalContactController {

	@AuraEnabled
	public static List<GlobalContactWrapper> getContactInfo() {
		List<GlobalContactWrapper> contactList = new List<GlobalContactWrapper>();
		List<GP_CountrySettings__c> countrySettings = GP_CountrySettings__c.getall().values();
		countrySettings.sort();
		for (GP_CountrySettings__c con: countrySettings) {
			contactList.add(new GlobalContactWrapper(con.Name, con.Native_Country_Name__c, con.GP_Contact_Info__c, con.GP_EmailID__c));
		}

		return contactList;
	}

	public class GlobalContactWrapper implements GC_Aattributeable{
		@AuraEnabled public String countryName { get; set;}
		@AuraEnabled public String phoneNumber { get; set;}
		@AuraEnabled public String emailAddress { get; set;}

		public GlobalContactWrapper(String cName, String cNativeCountryName, String cInfo, String eMail) {
			countryName = cName + (String.isNotBlank(cNativeCountryName) ? ' ' + cNativeCountryName : '');
			phoneNumber = cInfo;
			emailAddress = eMail;
		}
	}
}