public class ModalPopupController {
    
    @AuraEnabled
    public static void updateCookieConsent(String status){
        system.debug('user id is '+ userInfo.getUserId());
        User u = [select id,GC_CookieConsent1__c ,GC_ConsentTime1__c FROM User Where id =: userInfo.getUserId()];
        if(status == 'declined')
        {
            u.GC_CookieConsent1__c = false;
            u.GC_ConsentTime1__c = System.now();
            
        }
        else
        {
            u.GC_CookieConsent1__c = true;
            u.GC_ConsentTime1__c = System.now();
        }
        update u;
    }
    
    // Based on the result of the below method we will be triggering the banner to on/off
    @AuraEnabled
    public static boolean checkCookieConsent(){
        User u = [select id,GC_CookieConsent1__c ,GC_ConsentTime1__c FROM User Where id =: userInfo.getUserId()];
        if(u.GC_ConsentTime1__c != NULL )
        {
            return false; 
        }
        else
        {
            return true;
        }
    }
    
}