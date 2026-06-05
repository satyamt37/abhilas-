/**
 *  Created by Santoshi (Perficient) 11/16/2023
 */
public  with sharing class GC_OCA_MainController {
    public static final string OCA_STATUS_PRIMARY_APPLICATION = 'Primary Application';
    public static final string OCA_STATUS_PRELIMINARY_QUESTION = 'Preliminary Questions';
    public static final string OCA_STATUS_WAITING_COAPPLICANTS = 'Waiting on Co-Applicants';
    public static final string OCA_STATUS_SUBMITTED = 'Submitted';
    public static final string OCA_STATUS_IN_REVIEW = 'In Review';
    public static final string OCA_STATUS_APPROVED = 'Approved';
    public static final string OCA_STATUS_APPROVED_CONDITIONS = 'Approved with Conditions';
    public static final string OCA_STATUS_DECLINED = 'Declined';
    public static final string OCA_STATUS_EXPIRED = 'Expired';
    public static final string OCA_STATUS_CANCELLED = 'Cancelled';
    public static final string OCA_STATUS_ABANDONED = 'AbANDoned';
    public static final string OCA_STATUS_DELETE = 'To be Deleted';
    public static final string OCA_OBJECT_NAME = 'Online_Credit_Application__c';
    public static final string OCA_OBJECT_RECORDTYPE_CATCARD = 'Cat Card Record Type';
    public static final string OCA_OBJECT_RECORDTYPE_RETAIL = 'OCA Retail Record Type';
    public static final String CatCard = 'CatCard';
    public static final String Dual = 'dual';
    public static final String Retail = 'retail';
    public static final String Other = 'Other';

    public static final List<String> ACTIVE_OCA_STATUS_VALUES = new List<String>{
        OCA_STATUS_PRIMARY_APPLICATION, OCA_STATUS_WAITING_COAPPLICANTS, OCA_STATUS_SUBMITTED, OCA_STATUS_IN_REVIEW
    };

    public static final List<String> ACTIVE_OCA_STATUS_VALUES_REDESIGN = new List<String>{
        OCA_STATUS_PRIMARY_APPLICATION
        // , OCA_STATUS_WAITING_COAPPLICANTS, OCA_STATUS_SUBMITTED, OCA_STATUS_IN_REVIEW
    };

    public GC_OCA_MainController() {

    }
    @AuraEnabled
    public static GC_Credit_App_Setting__mdt getCreditApplicationSetting(Boolean isCatCard, Boolean isDual){
        GC_Credit_App_Setting__mdt setting = new GC_Credit_App_Setting__mdt();
        try {

            setting = [
                    SELECT Id, Label, Country_Code__c, DeveloperName,Available_Functionality__c,Screen_Sequence__c,
                            Display_Business_Background__c, Display_Business_Contact__c,
                            Display_Ownership__c, Display_Preliminary_Questions__c,
                            Display_References__c, Display_Sign_and_Submit__c, Display_Review__c,
                            Maximum_Owners__c, Display_Models__c, Display_Primary_Applicant__c, Display_Co_Applicants__c,
                            Display_CoApp_Form__c, Display_CoApp_Sign_and_Submit__c,(SELECT Id,Screen_Sequence__c,Screen_Name__c FROM 	Credit_App_Screen_Settings__r order by Screen_Sequence__c asc) 
                    FROM GC_Credit_App_Setting__mdt
                    WHERE Country_Code__c = :GC_Utility.currentUser.Portal_Country__c 
                    AND default__c = true  WITH USER_MODE  // US 52504 Added User Mode
                    LIMIT 1];
                }
                catch (Exception e) {
                    System.debug('GC_Credit_App_Setting__mdt failed ' + e);
                }
                System.debug('==>getCreditApplicationSetting=' + setting);
                return setting;
    }


    public static GC_Credit_App_Setting__mdt getCreditApplicationSetting(Boolean isCatCard, Boolean isDual, Boolean isRetail){
        GC_Credit_App_Setting__mdt setting = new GC_Credit_App_Setting__mdt();
        try {

            setting = [
                    SELECT Id, Label, Country_Code__c, DeveloperName,Available_Functionality__c,Screen_Sequence__c,
                            Display_Business_Background__c, Display_Business_Contact__c,
                            Display_Ownership__c, Display_Preliminary_Questions__c,
                            Display_References__c, Display_Sign_and_Submit__c, Display_Review__c,
                            Maximum_Owners__c, Display_Models__c, Display_Primary_Applicant__c, Display_Co_Applicants__c,
                            Display_CoApp_Form__c, Display_CoApp_Sign_and_Submit__c,(SELECT Id,Screen_Sequence__c,Screen_Name__c FROM 	Credit_App_Screen_Settings__r order by Screen_Sequence__c asc) 
                    FROM GC_Credit_App_Setting__mdt
                    WHERE Country_Code__c = :GC_Utility.currentUser.Portal_Country__c 
                    AND default__c = true  WITH USER_MODE // US 52504 Added User Mode
                    LIMIT 1];
                }
                catch (Exception e) {
                    System.debug('GC_Credit_App_Setting__mdt failed ' + e);
                }
                System.debug('==>getCreditApplicationSetting=' + setting);
                return setting;
    }

    @AuraEnabled
     public static MainWrapper getApplication(Boolean isCatCard, Boolean isDual, String cartId, string isTileType) {
        String rectype;
        //system.debug('cartID'+ cartId);
        Boolean isRetail = false;
        GC_OCA_DetailController.OCAInformationWrapper responseWrapper = new GC_OCA_DetailController.OCAInformationWrapper();
        User currentUser = GC_OnlineCreditAppController.GetUserByID(Userinfo.getUserId());
        
        list<string> statusList = (currentUser.Portal_Country__c == 'US' && Credit_App_Screen_Setting__mdt.getInstance('Landing_Page_Dual_US').Display_Submitted_Application__c == true) ?  
                                        ACTIVE_OCA_STATUS_VALUES_REDESIGN : ACTIVE_OCA_STATUS_VALUES;
        MainWrapper mwObj = new MainWrapper();
        system.debug('current user= ' + currentUser + 'ContactID='+ currentUser.ContactId);
        List<String> accIdset = GC_OCA_Utils.getAccContactRelation(currentUser.ContactId);
        system.debug('accIdset in 88'+accIdset);
        List<Online_Credit_Application__c> currentocaData = [Select Id,Status__c,RecordTypeId,RecordType.name,OCA_Saved_State_Index_Number__c,Last_Saved_Step__c FROM Online_Credit_Application__c
        WHERE (Account__c = :currentUser.Contact.AccountId OR Account__c IN :accIdset)
        AND Status__c in:statusList WITH USER_MODE // US 52504 Added User Mode
        ORDER BY createddate Desc
        LIMIT 1];
        // rectype = isDual==true? Dual : isCatCard ==true? CatCard : Retail;
        if (isDual) {
            rectype = Dual;
        } else if (isCatCard) {
            rectype = CatCard;
        } else {
            isRetail = true;
            rectype = Retail;
        }
        system.debug('rectype 75=== ' + rectype );
        if(!currentocaData.isEmpty()){
          //  return currentocaData[0];
          mwObj.ocaObj = currentocaData[0];
          // Start: Added on 01/23/2026
		      if (!String.isBlank(isTiletype)) {
				    String t = isTiletype.toLowerCase();
				    System.debug('t:'+ t);
				    mwObj.ocaObj.Equipment__c = t.contains('equipment');
				    mwObj.ocaObj.Work_Tools__c = t.contains('work');
				    mwObj.ocaObj.Parts_Sevices__c = t.contains('part');
				    mwObj.ocaObj.Rental__c = t.contains('rental');
				    update mwObj.ocaObj;
            System.debug('My Objet to check' + mwObj);
		      }
		      // End: Added on 01/23/2026
        } else {
            GC_OCA_DetailController.OCAInformationWrapper respWrapper = GC_OnlineCreditAppController.createOCA(rectype, true);

          //  GC_OCA_DetailController.OCAInformationWrapper respWrapper = GC_OnlineCreditAppController.createOCA('CatCard');
            responseWrapper.ocaOwners =  respWrapper.ocaOwners;
            responseWrapper.oca = respWrapper.oca;
            if (!String.isblank (cartId))
            {
                responseWrapper.oca.Cart_ID__c = cartId;
            }
                // Added by harshdeep to save the product of interest value based on tile selection for AU US: 75729
            if (!String.isBlank(isTiletype)) {
               String tile = isTiletype.toLowerCase();
               System.debug('tile:'+ tile);
                responseWrapper.oca.Equipment__c = tile.contains('equipment');
                responseWrapper.oca.Work_Tools__c = tile.contains('work');
                responseWrapper.oca.Parts_Sevices__c = tile.contains('part');
                responseWrapper.oca.Rental__c = tile.contains('rental');
            }
            System.debug('Mu Response Wrapper Object '+ responseWrapper.oca);
            update responseWrapper.oca;
            // US 52504 Added User Mode
            List<Online_Credit_Application__c> createdOCA = [Select Id,Status__c,RecordTypeId,RecordType.name FROM Online_Credit_Application__c Where id = :respWrapper.oca.Id WITH USER_MODE];
            if(!createdOCA.isEmpty())
            mwObj.ocaObj = createdOCA[0];
        }
        mwObj.creditRec = getCreditApplicationSetting(isCatCard,isDual,isRetail);
        mwObj.screenSequence =  mwObj.creditRec.Screen_Sequence__c;
        return mwObj;
    } 

    public class MainWrapper{
        @AuraEnabled
        public Online_Credit_Application__c ocaObj {get;set;}
        @AuraEnabled
        public String screenSequence {get;set;}
        @AuraEnabled
        public GC_Credit_App_Setting__mdt creditRec {get;set;}
    }

}