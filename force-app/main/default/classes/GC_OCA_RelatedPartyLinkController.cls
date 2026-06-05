public with sharing class GC_OCA_RelatedPartyLinkController {
	public string RelatedPartyUrl {get;set;}

	public GC_OCA_RelatedPartyLinkController(){
        string emailLink = GP_Properties__c.getInstance('OCA_Email_Link').Long_Value__c;
        //RelatedPartyUrl = GC_Utility.getSiteBaseUrl(GC_Utility.MYCATFINANCIAL_BASE_URL_KEY, GC_Utility.MYCATFINANCIAL_SITE_NAME)+ emailLink;
		RelatedPartyUrl = GP_Properties__c.getInstance('GC_MyCATFinancial_Base_Url').Long_Value__c  + emailLink;
    }
}