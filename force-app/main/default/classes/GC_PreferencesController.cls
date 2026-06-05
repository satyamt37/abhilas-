/**
 * @author  dbacher, salesforce.com
 * @date    8/14/18
 * @group   
 *
 * @description
 * Summary:      Copied from GP_PreferencesController due to ApexPage references
 * Test Class:   GC_PreferencesControllerTest
 *
 * @changes
 * -----------------------------------------------------------------------------
 * Date         Developer           Description
 * -----------------------------------------------------------------------------
 * 8/14/18      dbacher             US298
 */

public with sharing class GC_PreferencesController {

	@AuraEnabled
	public static Boolean displayInventoryDeliveryOptions(){
		TA_Country__c countrySettings = GC_Utility.getCountrySettings();

		return countrySettings.GP_InvoiceDelivery__c;
	}
}