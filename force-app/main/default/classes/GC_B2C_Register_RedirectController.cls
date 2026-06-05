public class GC_B2C_Register_RedirectController {
    //https://catfinancial--sit.sandbox.my.site.com/mycatfinancial/GC_B2C_Register_Redirect
    // if cookie set is "createaccount" then redirect the user to this URL  https://catfinancial--sit.sandbox.my.site.com/mycatfinancial/services/auth/sso/MyCatfinancial_B2C_non_prod?startURL=/s/gc-ca-contractpromotional
    // if cookie set is "applynow" then redirect the user to this URL  https://catfinancial--sit.sandbox.my.site.com/mycatfinancial/services/auth/sso/MyCatfinancial_B2C_non_prod?startURL=/s/gc-oca-tab
    //if cookie is not present then take then to B2C_Login__mdt.getInstance('Login_URL').value__c;
    public PageReference redirectAction() {
        Map<String, System.Cookie> allCookies = ApexPages.currentPage().getCookies();
        Cookie buttonTypeCookie = (allCookies.get('buttonType') != null) ? allCookies.get('buttonType') : null;

        PageReference page;
        String redirectionUrl;
        
        if(buttonTypeCookie == null){
            redirectionUrl = B2C_Login__mdt.getInstance('Login_URL').value__c;
            page = new PageReference(redirectionUrl);
        }
        else{
            if(buttonTypeCookie.getValue() == 'createaccount'){
                redirectionUrl = B2C_Login__mdt.getInstance('createaccount').value__c;
                page = new PageReference(redirectionUrl);
            }
            else if(buttonTypeCookie.getValue() == 'applynow'){
                redirectionUrl = B2C_Login__mdt.getInstance('applynow').value__c;
                page = new PageReference(redirectionUrl);
            }
        } 

        page.setRedirect(true);
        return page;
    }
}