public with sharing class UnauthorizedController {
    public string siteName;
    
    public PageReference errorRedirect(){
    	String referer = '?unknown?';
    	if (ApexPages.currentPage().getHeaders().get('Referer') != null){
			referer = ApexPages.currentPage().getHeaders().get('Referer');	
		}
		system.debug('referer is ' + referer);
    	
        //For whatever reason, whenever exceptions occur for an unauthenticated user, Salesforce sends the user to the generic "unauthorized" page.
        //To keep this flow reasonable, we redirect the users back to the login pages for customer and dealer portals
        if (siteName ==  null){
        	siteName = Site.getName();
        }
        PageReference pageRef;
        if (siteName == 'CustomerPortal'){
            pageRef = new PageReference('/CP_Login?unauthorized=true');
            system.debug('Portal unauth, point to : ' + pageRef);
            return pageRef;
        }
        if (siteName == 'DealerPortal'){
            pageRef = new PageReference('/CP_LoginDealer?unauthorized=true');
            system.debug('Dealer unauth, point to : ' + pageRef);
            return PageRef;
        }
        else{
            return Page.Exception;
        }
    }

}