/**
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 * Class Name      : GC_INS_DataPrivacyController
 * Author          : <ChitraSeeram>
 * Created Date    : Jan 28, 2026
 * Last Modified By: <ChitraSeeram>
 * Last Modified On: Jan 28, 2026
 * Description     : This class implements for Insurance DataPrivacyStatement
 *  
 * Change History  :
 *  Date          │   Author     │   Change
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 *  Jan 28, 2026  │ <ChitraSeeram>   │ Initial version
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 */

public with sharing class GC_INS_DataPrivacyController {



    @AuraEnabled
     public static Boolean shouldShowPrivacyModal() {

         User loggedInUser = GC_Utility.currentUser;
         TA_Country__c c = [SELECT Id, Enable_Insurance_Data_Privacy_Statement__c, Country_Code__c
            FROM TA_Country__c
            WHERE Country_Code__c = :loggedInUser.Portal_Country__c
            WITH USER_MODE
            LIMIT 1
        ];

         if(c == null || c.Enable_Insurance_Data_Privacy_Statement__c!= true){

        return false;
         }
         Id allowedProfileId = (Id) GP_Properties__c.getInstance('Portal Manager Overage ID').value__c;
         return UserInfo.getProfileId() == allowedProfileId;
         
        

     }

	    @AuraEnabled
    public static String getPrivacyStatementHtml() {

        User loggedInUser = GC_Utility.currentUser;

        List<TA_Country__c> countries = [
            SELECT Id, GC_INS_DataPrivacyStatement__c, Country_Code__c
            FROM TA_Country__c
            WHERE Country_Code__c = :loggedInUser.Portal_Country__c
            WITH USER_MODE
            LIMIT 1
        ];

        if (countries.isEmpty()) return null;

        return countries[0].GC_INS_DataPrivacyStatement__c;
    }


    @AuraEnabled
    public static Datetime acknowledge() {

        Id contactId = getCurrentUserContactId();
        consentSystemService svc = new consentSystemService();
        
     return svc.updateConsent(contactId);
    }

    private without sharing class consentSystemService{
        public Datetime updateConsent(Id contactID) {

             Datetime nowDt = System.now();

             Contact c= new Contact(
                 Id = contactId,
                GC_INS_DataPrivacyConsent__c = nowDt
             );
             update c;
             return nowDt;

        }
    }
   
           




    @AuraEnabled
    public static Boolean isAcknowledged() {

        Id contactId = getCurrentUserContactId();
        if (contactId == null) return true;

        Contact c = [
            SELECT Id, GC_INS_DataPrivacyConsent__c
            FROM Contact
            WHERE Id = :contactId WITH USER_MODE
            LIMIT 1
        ];

        return c.GC_INS_DataPrivacyConsent__c != null;
    }

    private static Id getCurrentUserContactId() {
        User u = [
            SELECT ContactId
            FROM User
            WHERE Id = :UserInfo.getUserId() WITH USER_MODE
            LIMIT 1
        ];
        return u.ContactId;
    }



}