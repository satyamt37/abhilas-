public with sharing class GC_MCF_RegisterLinkController {
	public string selefRegisterUrl {get;set;}

	public GC_MCF_RegisterLinkController(){
		selefRegisterUrl = GC_Utility.getSiteBaseUrl(GC_Utility.MYCATFINANCIAL_BASE_URL_KEY, GC_Utility.MYCATFINANCIAL_SITE_NAME)+ '/gc-selfregistration';
	}
}