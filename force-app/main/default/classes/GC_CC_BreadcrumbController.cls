/**
 * @author  dbacher, salesforce.com
 * @date    6/28/18
 * @group   
 *
 * @description
 * Summary:      Controls breadcrumb navigation for mycatfinancial community
 * Test Class:   GC_CC_BreadcrumbControllerTest
 *
 * @changes
 * -----------------------------------------------------------------------------
 * Date         Developer           Description
 * -----------------------------------------------------------------------------
 * 6/28/18      dbacher             Initial Creation (US321)
 */

public with sharing class GC_CC_BreadcrumbController {
    
	/**
	* @author  dbacher, salesforce.com
	* @date    6/28/18
	*
	* @description Get the breadcrumbs for the current page from the GC_Breadcrumb_Navigation__mdt records
	* @param currentPage current page from the community
	*
	* @return List Breadcrumb, list of breadcrumbs in ordered by "home" to current page
	*
	* @changes
	* -----------------------------------------------------------------------------
	* Date         Developer           Description
	* -----------------------------------------------------------------------------
	* 6/28/18      dbacher             Initial Creation (US321)
	*/
     @AuraEnabled
	public static List<Breadcrumb> getBreadcrumbs(String currentPage) {
		List<Breadcrumb> currentBreadcrumbs = new List<Breadcrumb>();
		List<Breadcrumb> tempBreadcrumbs = new List<Breadcrumb>();
		Map<String, GC_Breadcrumb_Navigation__mdt> mapBreadcrumbByDevName = new Map<String, GC_Breadcrumb_Navigation__mdt>();
		GC_Breadcrumb_Navigation__mdt bcCurrentPage;
		
        // MCF UI: princmr - Get locale of current user
        String locale = String.isNotBlank(GC_Utility.currentUser.Portal_Locale__c) ? GC_Utility.currentUser.Portal_Locale__c : GC_Utility.currentUser.LocaleSidKey;

        // MCF UI: princmr - get the settings for the current country
        TA_Country__c settings = GC_Utility.getCountrySettings(GC_Utility.getCountryCode(locale));
		boolean isDealer = GC_Utility.isDealerPortalUser();
		Boolean isInternal = GC_Utility.isInternalPortalUser();
		Boolean isVendor = GC_Utility.isVendorPortalUser();

		// MCF UI: princmr - if Account Summary is enabled for the country, set Home breadcrumb label to Account Summary
        if (!settings.Enable_Account_Summary__c || isDealer || isInternal || isVendor) {
			currentBreadcrumbs.add(new Breadcrumb('', 'GP_HomeLink', false));
        }
        
        // add the home link, it will always be present
        else {
            currentBreadcrumbs.add(new Breadcrumb('', 'GP_Account_Summary', false));
			
        }

		// fetch all the breadcrumb navigation metadata records
		List<GC_Breadcrumb_Navigation__mdt> breadcrumbMetadata = [
				SELECT DeveloperName, Breadcrumb_Label__c, Community_Page__c, Use_Current_Page_URL_Parameters__c, Parent_Developer_Name__c
				FROM GC_Breadcrumb_Navigation__mdt WITH USER_MODE
		];
system.debug('currentPage----'+currentPage);
		//map the current breadcrumb metadata records by their developer name for easier lookup later
		for (GC_Breadcrumb_Navigation__mdt currentBC : breadcrumbMetadata) {
			mapBreadcrumbByDevName.put(currentBC.DeveloperName, currentBC);

			// while we're looping through, look for the current page and capture it
			if (bcCurrentPage == null && currentBC.Community_Page__c.equalsIgnoreCase(currentPage)) {
				bcCurrentPage = currentBC;
				tempBreadcrumbs.add(new Breadcrumb(
						currentBC.Community_Page__c,
						currentBC.Breadcrumb_Label__c,
						currentBC.Use_Current_Page_URL_Parameters__c
				));
			}
		}

		// if the currentPage isn't null, and while it has a parent link, loop through to find path to home
		while (bcCurrentPage != null && String.isNotBlank(bcCurrentPage.Parent_Developer_Name__c)) {
			GC_Breadcrumb_Navigation__mdt bcParentPage = mapBreadcrumbByDevName.get(bcCurrentPage.Parent_Developer_Name__c);

			// if a parent page was found, set it to bcCurrentPage, and add it to our tempBreadcrumb list
			if (bcParentPage != null) {
				bcCurrentPage = bcParentPage;
				tempBreadcrumbs.add(new Breadcrumb(
						bcParentPage.Community_Page__c,
						bcParentPage.Breadcrumb_Label__c,
						bcParentPage.Use_Current_Page_URL_Parameters__c
				));
			}
		}

		// loop backwards through the tempBreadcrumbs list and add them to the currentBreadcrumbs so they are in the correct order
		for (Integer i = tempBreadcrumbs.size(); i > 0; i--) {
			currentBreadcrumbs.add(tempBreadcrumbs[i - 1]);
		}

		System.debug(tempBreadcrumbs);
		System.debug(currentBreadcrumbs);

		return currentBreadcrumbs;
	}

	public class Breadcrumb {
		@AuraEnabled
		public String pageName { get; set; }

		@AuraEnabled
		public String displayLabel { get; set; }

		@AuraEnabled
		public Boolean includeURLParams { get; set; }

		@AuraEnabled
		public String navigateTo { get; set; }

		public Breadcrumb(String pageName, String displayLabel, Boolean includeURLParams) {
			this.pageName = pageName;
			this.displayLabel = displayLabel;
			this.includeURLParams = includeURLParams;
			this.navigateTo = null;
		}
	}
}