/**
 * This class contains unit tests for validating the behavior of Apex classes
 * and triggers.
 *
 * Unit tests are class methods that verify whether a particular piece
 * of code is working properly. Unit test methods take no arguments,
 * commit no data to the database, and are flagged with the testMethod
 * keyword in the method definition.
 *
 * All test methods in an organization are executed whenever Apex code is deployed
 * to a production organization to confirm correctness, ensure code
 * coverage, and prevent regressions. All Apex classes are
 * required to have at least 75% code coverage in order to be deployed
 * to a production organization. In addition, all triggers must have some code coverage.
 * 
 * The @isTest class annotation indicates this class only contains test
 * methods. Classes defined with the @isTest annotation do not count against
 * the organization size limit for all Apex scripts.
 *
 * See the Apex Language Reference for more information about Testing and Code Coverage.
 */
@isTest
private class CT_WelcomeControllerTest {

	static testMethod void testCountryLanguageList() {
		CT_WelcomeController obj = new CT_WelcomeController();
		string env = AdminUtility.getEnvironmentByUser();
		if (env == 'PROD' || env == 'TRAIN'){
			obj.getCountryLanguageList();
			system.assertEquals(11, obj.getCountryLanguageList().size());
		}
		else{
			obj.getCountryLanguageList();
		}
	}
	static testMethod void testConstructor() {
		ApexPages.currentPage().getParameters().put('country', 'de');
		ApexPages.currentPage().getParameters().put('lang', 'de');
		CT_WelcomeController obj = new CT_WelcomeController();
	}
	static testMethod void testSubmit(){
		CT_WelcomeController obj = new CT_WelcomeController();
		string env = AdminUtility.getEnvironmentByUser();
		if (env == 'PROD' || env == 'TRAIN'){
			pagereference testpage;
			obj.CountryLanguage = 'us-en';
			testpage = obj.updateLocale();
			obj.CountryLanguage = 'ca-en';
			testpage = obj.updateLocale();
			obj.CountryLanguage = 'ca-fr';
			testpage = obj.updateLocale();
			obj.CountryLanguage = 'cl-en';
			testpage = obj.updateLocale();
			obj.CountryLanguage = 'cl-es';
			testpage = obj.updateLocale();
			obj.CountryLanguage = 'de-en';
			testpage = obj.updateLocale();
			obj.CountryLanguage = 'de-de';
			testpage = obj.updateLocale();
			obj.CountryLanguage = 'fr-fr';
			testpage = obj.updateLocale();
			obj.CountryLanguage = 'fr-en';
			testpage = obj.updateLocale();
			obj.CountryLanguage = 'au-en';
			testpage = obj.updateLocale();
		}
		else{
			pagereference testpage;
			obj.CountryLanguage = 'us-en';
			testpage = obj.updateLocale();
			obj.CountryLanguage = 'ca-en';
			testpage = obj.updateLocale();
			obj.CountryLanguage = 'ca-fr';
			testpage = obj.updateLocale();
			obj.CountryLanguage = 'cl-en';
			testpage = obj.updateLocale();
			obj.CountryLanguage = 'cl-es';
			testpage = obj.updateLocale();
			obj.CountryLanguage = 'de-en';
			testpage = obj.updateLocale();
			obj.CountryLanguage = 'de-de';
			testpage = obj.updateLocale();
			obj.CountryLanguage = 'fr-fr';
			testpage = obj.updateLocale();
			obj.CountryLanguage = 'fr-en';
			testpage = obj.updateLocale();
			obj.CountryLanguage = 'au-en';
			testpage = obj.updateLocale();
		}
	}
}