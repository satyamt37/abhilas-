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
 * * * * *
 * Included System.assert methods and increased coverage to 84% from 78% - Suprotim.
 * * * * */
@isTest
private class CustomerToolsTemplateControllerTest {

	static testMethod void testWelcome(){
		PageReference pageRef = Page.ct_welcome;
        Test.setCurrentPage(pageRef);
        CustomerToolsTemplateController obj = new CustomerToolsTemplateController();
        boolean bool = obj.isWelcome;        
        // added assert method
        System.assertEquals(true, bool);
	}
	
	static testMethod void testUS() {
		ApexPages.currentPage().getParameters().put('country', 'us');
		ApexPages.currentPage().getParameters().put('lang', 'en');
		CustomerToolsTemplateController obj = new CustomerToolsTemplateController();
		obj.getCountryLang();
		list <CustomerToolsTemplateController.menuField> navlist = obj.nav_items;
        // added assert method
        System.assertEquals('Financial Solutions', navlist[0].label);
	}
	static testMethod void testCA() {
		ApexPages.currentPage().getParameters().put('country', 'ca');
		ApexPages.currentPage().getParameters().put('lang', 'en');
		CustomerToolsTemplateController obj = new CustomerToolsTemplateController();
		obj.getCountryLang();
		list <CustomerToolsTemplateController.menuField> navlist = obj.nav_items;
        // added assert method
        System.assertEquals('financecalculator', navlist[1].link);
        System.assertEquals('http://cafinance.cat.com/cda/files/4519317/7/ContinuingCreditApp.pdf', navlist[2].link);
	}
    /**** Created test data to increase coverage - Suprotim ****/
    
    static testMethod void testCA1() {
		ApexPages.currentPage().getParameters().put('country', 'ca');
		ApexPages.currentPage().getParameters().put('lang', 'es');
		CustomerToolsTemplateController obj = new CustomerToolsTemplateController();
		obj.getCountryLang();
		list <CustomerToolsTemplateController.menuField> navlist = obj.nav_items;
        System.debug('Result of navlist2 ----------------->' + navlist);
        // added assert method
        System.assertEquals('financecalculator', navlist[1].link);
        System.assertEquals('http://cafinance.cat.com/cda/files/4519317/511/ContinuingCreditApp_FR.pdf', navlist[2].link);
	}
    
	static testMethod void testCL() {
		ApexPages.currentPage().getParameters().put('country', 'cl');
		ApexPages.currentPage().getParameters().put('lang', 'en');
		CustomerToolsTemplateController obj = new CustomerToolsTemplateController();
		obj.getCountryLang();
		list <CustomerToolsTemplateController.menuField> navlist = obj.nav_items;
        // added assert method
        System.assertEquals('financecalculator', navlist[0].link);
        System.assertEquals('http://clfinance.cat.com/cda/files/2692087/7/CreditAppENG.pdf', navlist[1].link);
	}
    
    /*Added test data to increase coverage - Suprotim*/
    
    static testMethod void testCL1() {
		ApexPages.currentPage().getParameters().put('country', 'cl');
		ApexPages.currentPage().getParameters().put('lang', 'es');
		CustomerToolsTemplateController obj = new CustomerToolsTemplateController();
		obj.getCountryLang();
		list <CustomerToolsTemplateController.menuField> navlist = obj.nav_items;      
        // added assert method
        System.assertEquals('http://clfinance.cat.com/cda/files/2692087/9/CreditApplicationSPANISH.pdf', navlist[1].link);
	}          
	static testMethod void testAU() {
		ApexPages.currentPage().getParameters().put('country', 'au');
		ApexPages.currentPage().getParameters().put('lang', 'en');
		CustomerToolsTemplateController obj = new CustomerToolsTemplateController();
		obj.getCountryLang();
		list <CustomerToolsTemplateController.menuField> navlist = obj.nav_items;
        // added assert method
        System.assertEquals('http://aufinance.cat.com/cda/files/2674836/7/AusCFSCCreditCoverLetter1013.pdf', navlist[2].link);
	}
	static testMethod void testDE() {
		ApexPages.currentPage().getParameters().put('country', 'de');
		ApexPages.currentPage().getParameters().put('lang', 'en');
		CustomerToolsTemplateController obj = new CustomerToolsTemplateController();
		obj.getCountryLang();
		list <CustomerToolsTemplateController.menuField> navlist = obj.nav_items;
        // added assert method
        System.assertEquals('decisiontree', navlist[0].link);
	}
	static testMethod void testFR() {
		ApexPages.currentPage().getParameters().put('country', 'fr');
		ApexPages.currentPage().getParameters().put('lang', 'en');
		CustomerToolsTemplateController obj = new CustomerToolsTemplateController();
		obj.getCountryLang();
		list <CustomerToolsTemplateController.menuField> navlist = obj.nav_items;
        // added assert method
        System.assertEquals('decisiontree', navlist[0].link);
	}
}