public with sharing class GC_ExceptionController {

	@AuraEnabled
    public static string getTelephoneNumber() {
        //return GP_Utility.getCountrySupportPhone(GP_Utility.getUsersPortalCountry());
        return GC_Utility.getCountrySupportPhone();
    }
  
    @AuraEnabled
 	public static void sendEmail(string referrer) {
        string env = AdminUtility.getEnvironmentByCustomSetting();
        system.debug('Refer to: ' + referrer);
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        String[] toAddresses = new String[] {
            'brbeaird@gmail.com'
                };
        mail.setToAddresses(toAddresses);
        mail.setSenderDisplayName('Cat Financial Portal - ' + env);
        mail.setSubject('Oh no! Portal Exception!');
        string body = 'There was a problem: <br/>' +
            'Username: ' + userinfo.getUserName() + ' <br/>' +
            'Name: ' + userinfo.getFirstName() + ' ' + userinfo.getLastName() + ' <br/>' +
            'Referred page: ' + referrer + '<br/>' +
            'Current page: ' + ApexPages.CurrentPage().getUrl();
        mail.setHtmlBody(body);
        
        //Only send e-mail if switch is toggled
        if (GP_Properties__c.getInstance('Send Exception Emails').checkbox_value__c == true) {
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] {
                mail
                    });
  		}
 	}

    @AuraEnabled
    public static Boolean isInternalUser(){
        return GC_Utility.isInternalPortalUser();
    }

    @AuraEnabled
    public static string getSupportPhoneNumber(string locale){
        string isSupportPhoneNumber;
        try {
			TA_Country__c currentSettings = GC_Utility.getCountrySettings(GC_Utility.getCountryCode(locale));
            isSupportPhoneNumber = currentSettings.GP_SupportPhone__c;
        } catch (Exception e) {
            System.debug(e.getMessage());
        }
        return isSupportPhoneNumber;
    }
    
    @AuraEnabled
    public static string getUrlToRedirect() {
        String redirectUrl = GP_Properties__c.getInstance('MCF_BaseURL').long_value__c;
        System.debug('redirectUrl: '+redirectUrl);
        return redirectUrl;
    }
}