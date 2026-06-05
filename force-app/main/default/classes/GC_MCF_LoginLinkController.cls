/*Controller class for GC_MCF_LoginLink Visualforce component. The Component is used to provide a login link 
in a visualforce email template that will be used to send a welcome message for new users signing up to the community.*/
global without sharing class GC_MCF_LoginLinkController {
    public String language { get; set; }
    private String loginLink;

    public String getLoginLink(){
        loginLink = GC_SelfRegisterController.getLoginURL(language);            
        return loginLink;
    }

}