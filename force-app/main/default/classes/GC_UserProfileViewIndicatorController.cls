/*<!--
- @author  CAT FI Perficient
- @date    06 SEP 2021
- @group 
-
- @description
- This Controller is used for User Profile View Indicator 
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 06 SEP 2021     CAT FI Perficient(Amit Behere)          Initial Creation 
-->*/
public with sharing class GC_UserProfileViewIndicatorController extends GC_CA_DomainLayer{
    /* It gets the current user information and contact details*/
    @AuraEnabled
    public static UserDetailWrapper getUserInfo() {
        UserDetailWrapper userObj = new UserDetailWrapper();
        try {
            List<User> lstUser=new List<User>();
            String queryFields = ' Name, Id, email, contactId, Portal_Locale__c, Contact.Name, Contact.MobilePhone, Portal_Country__c,Contact.Mobile_Country_Code__c, Contact.Contact_Type__c, Contact.Role__c, Contact.Complete_Mobile_Number__c, Contact.GC_Total_Profile_Completion__c  ';
            QueryEditor queryAccResult = new QueryEditor('User', 'where Id=\''+UserInfo.getUserId()+'\' WITH USER_MODE','Select ', queryFields);
            lstUser=(List<User>) queryAccResult.ResultSet;
            userObj.userCountry=GC_Utility.getCountrySettings();
            if(lstUser!=null && !lstUser.isEmpty()) {
                userObj.user=lstUser[0];
            }
            return userObj;
        }
        catch (Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'getUserInfo','');
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled(cacheable=true)
    public static String getMFASettingsLink(){
        try{
            return GC_Setting__mdt.getInstance('MFA_Settings_Link').Value__c;
        }
        catch (Exception e){
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'getMFASettingsLink','');
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    //Wrapper Class
    public class UserDetailWrapper {
        @AuraEnabled public User user { get; set; }
        @AuraEnabled public TA_Country__c userCountry { get; set; }
    }
}