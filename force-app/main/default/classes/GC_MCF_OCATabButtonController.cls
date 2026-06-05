global without sharing class GC_MCF_OCATabButtonController {
	public String language {get; set;}
	public String ocaRecordName {get; set;}
	public String currentContactId {get; set;}
	public Boolean routeViaCWS {get; set;}

	public GC_MCF_OCATabButtonController(){}

	public String getOcaTabUrl(){

		String link = GC_SelfRegisterController.getLoginURL(language);
		/*String link = GC_Utility.getSiteBaseUrl(GC_Utility.MYCATFINANCIAL_BASE_URL_KEY, GC_Utility.MYCATFINANCIAL_SITE_NAME) + '/s/gc-oca-tab'
				+ (String.isNotBlank(ocaRecordName) ? '?oca=' + ocaRecordName : '');

		// look to see if the current contact has a user record
		User currentContactUser;
		if(String.isNotBlank(currentContactId)){
			try{
				currentContactUser = [SELECT Id, LocaleSidKey FROM User WHERE ContactId = :currentContactId];
			}
			catch(Exception e){
				System.debug(e.getMessage());
				System.debug(e.getStackTraceString());
			}
		}

		// if there is a user record OR we want to auto route via CWS login, prepend the login url
		/*if(currentContactUser != null || routeViaCWS){
			link = GC_SelfRegisterController.getLoginURL(language) + '&TargetResource=' + link;
		}*/
		return link;
	}
}