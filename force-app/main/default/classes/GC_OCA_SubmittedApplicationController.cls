/**
 * @description  This class is used in gc_oca_submittedApplication Lwc component
 * @author
 * @date         2026-01-05
 * @version      1.0
 * @history      2026-01-05 - Initial version created.
 */
public with sharing class GC_OCA_SubmittedApplicationController {

    private static User loginUser;
    public static final string OCA_STATUS_SUBMITTED = 'Submitted';
    public static final string OCA_STATUS_APPROVED = 'Approved';
    public static final string OCA_STATUS_DECLINED = 'Declined';
    public static final string OCA_STATUS_OldOCA = 'Old OCA';
    public static final string OCA_STATUS_PRIMARY_APPLICATION = 'Primary Application';
    public static final string OCA_STATUS_WAITING_COAPPLICANTS = 'Waiting on Co-Applicants';
    public static final string OCA_STATUS_SIGN_AND_SUBMIT = 'Sign and Submit';
    public static final List<String> POI_SUBMITTED_OCA_STATUS_VALUES = new List<String> {
            OCA_STATUS_SUBMITTED, 
            OCA_STATUS_APPROVED, 
            OCA_STATUS_DECLINED
    };
    public static final List<String> POI_MYDEALER_OCA_STATUS_VALUES = new List<String> {
            OCA_STATUS_PRIMARY_APPLICATION, 
            OCA_STATUS_WAITING_COAPPLICANTS, 
            OCA_STATUS_SUBMITTED, 
            OCA_STATUS_APPROVED
    };

    /**
     * @description Returns a list of recently submitted Online Credit Applications for the logged-in user,
     *              mapped into ocaWrapper objects for LWC consumption.
     *              Results are limited and ordered by CreatedDate DESC.
     * @author      CAT
     * @date        2026-01-12
     * @version     1.0
     * @return      List<ocaWrapper> - wrappers representing submitted OCAs
    */
    @AuraEnabled(cacheable=true)
    public static List<ocaWrapper> getSubmittedOCA() {
        User currentUser = getLoginUser();
        List<Online_Credit_Application__c> ocaList = [
            select id, name, OCA_Submitted_Date__c, Application_Type__c, isJointApp__c,
            Dealer_Sharing_Form_Submitted__c, Status__c, 

            OwnerId,Dual_Design_OCA__c, Account__c, ACN__c,Current_Work_on_Hand__c,Work_on_Hand_Amount__c,Work_On_Hand_Information__c,
            FIEL_Serial_Number__c,Number_of_Employees__c,Total_Revenues_Turnover__c,Website__c,Mexico_Business_type__c,
            Bankruptcy_Description__c, Credit_Amount__c, Federal_Tax_ID_Number__c,Total_Net_Asset_Position__c,
            Prior_Bankruptcy__c,Retail_Status__c, Type_of_Equipment__c, Sales_Tax_Exempt__c, Submitter_is_Owner__c,Clear_ID_eID_Number__c,
            LastModifiedDate, CreatedDate,OCA_Saved_State_Index_Number__c, toLabel(Last_Saved_Step__c), Opportunity__c, Expiration_Timestamp__c,
            Primary_Applicant_Email__c,Is_Account_fields_Changed__c,Auto_Decision__c,Conditional_Approval_Accepted__c,

            //business contact attributes 
            Business_Contact__c, Business_Contact__r.FirstName, Business_Contact__r.LastName,Business_Contact__r.Second_Last_Name__c,
            Business_Contact__r.Title, Business_Contact__r.Email, Business_Contact__r.Phone, Business_Contact__r.Fax,
            
            // Tile Attriubute
            Equipment__c, Parts_Sevices__c, Rental__c, Work_Tools__c,

            //account attributes
            Account__r.Industry, Account__r.Cust_Business_Start_Date__c,
            Account__r.State_Incorporated__c,Account__r.Country_of_incorporation__c, Account__r.ShippingCountry, Account__r.ShippingStreet,
            Account__r.ShippingCity, Account__r.ShippingState, Account__r.ShippingPostalCode,
            Account__r.Shipping_County__c, Account__r.BillingCountry, Account__r.BillingStreet,
            Account__r.BillingCity, Account__r.BillingState, Account__r.BillingPostalCode, Account__r.Billing_Country_OCA__c,
            Account__r.Billing_County__c, Account__r.Name, Account__r.Doing_Business_As_if_any__c,
            Account__r.Description, Account__r.Business_Type__c,RecordtypeId,RecordType.Name

            from Online_Credit_Application__c
            where Business_Contact__c =: currentUser.ContactId  and
            Status__c IN : POI_SUBMITTED_OCA_STATUS_VALUES and 
            Last_Saved_Step__c =: OCA_STATUS_SIGN_AND_SUBMIT
            WITH USER_MODE
            ORDER BY CreatedDate DESC
            limit 5
        ];
        // System.debug('Size of OCA List' + ocaList.size());
        if(ocaList != null && ocaList.size() > 0) {
            List<ocaWrapper> ocaWrapList = new List<ocaWrapper>();
            for(Online_Credit_Application__c oca: ocaList) {
                string appType = computeApplicationType(oca.Equipment__c, oca.Parts_Sevices__c, oca.Work_Tools__c ,oca.Rental__c);
                Boolean showSharedWithDealerBtn = oca.isJointApp__c == false;
                ocaWrapper ocaObj = new ocaWrapper(
                    oca.id, oca.name, 
                    appType, 
                    oca.Status__c,
                    oca.OCA_Submitted_Date__c, 
                    oca.Dealer_Sharing_Form_Submitted__c,
                    showSharedWithDealerBtn
                );
                ocaObj.isDealerSharingFormSubmitted = oca.Dealer_Sharing_Form_Submitted__c != null && oca.isJointApp__c == true;
                ocaObj.oca = oca;
                ocaObj.displayPrintAppButton =  oca.Status__c == 'Approved' || 
	                                            oca.Status__c == 'Declined' || 
	                                            oca.Status__c == 'Submitted' || 
	                                            oca.Status__c == 'Waiting on Co-Applicants'||
                                                (
                                                    oca.Status__c == 'DocuSign Pending'|| 
                                                    oca.Status__c == 'DocuSign Submitted' ||
                                                    oca.Status__c == 'DocuSign Completed'
                                                );
                ocaObj.showViewCardInfoBtn = oca.Status__c == 'Approved with Conditions' || oca.Status__c == 'Approved';
                ocaObj.portalLang = currentUser.Portal_Language__c;
                ocaWrapList.add(ocaObj);
            }
            return ocaWrapList;
        }
        return new List<ocaWrapper>();
    }

    /**
     * @description Determines the application type based on the selected product/service flags.
     * @author      CAT
     * @date        2026-01-12
     * @version     1.0
     * @param       Booelan Flags
     * @return      String - The computed application type label
     */
    public static String computeApplicationType(Boolean equipment,
                                                Boolean partsServices,
                                                Boolean workTools,
                                                Boolean rentals) {
        
        Boolean e = (equipment == true);
        Boolean other = (partsServices == true) || (workTools == true) || (rentals == true);
        // Rule 1: Equipment Financing (only Equipment selected)
        if (e && !other) {
            return 'Equipment Financing';
        }
        // Rule 2: Cat Commercial Account (only one/all of the other tiles)
        if (!e && other) {
            return 'Cat Commercial Account';
        }
        // Rule 3: Both (Equipment + any other)
        if (e && other) {
            return 'Equipment Financing & Cat Commercial Account';
        }
        // Nothing selected (or no data) - return blank or "—" per your UX preference
        return '';                            
    }

    /**
     * @description Retrieves the Dealer Account card information for the most recent eligible OCA
     *              associated to the logged-in user's Contact. Returns null when none found.
     * @author      CAT
     * @date        2026-01-12
     * @version     1.0
     * @return      Account - Dealer account info, or null if no matching OCA exists
     */
    @AuraEnabled(cacheable=true)
    public static Account getMyDealerCardInfo() {
        User currentUser = getLoginUser();
        List<Online_Credit_Application__c> ocaList = [
            select id, name, Dealer_Name__c, Status__c
            from Online_Credit_Application__c
            where Business_Contact__c =: currentUser.ContactId and
            Status__c IN : POI_MYDEALER_OCA_STATUS_VALUES and
            Dealer_Name__c != NULL
            WITH USER_MODE
            ORDER BY CreatedDate DESC
            limit 1
        ];
        if(ocaList.size() > 0 && ocaList != null) {
            Account acc = GC_OCA_ApplicantInformation_SytemContext.getMyDealerCardInfo(ocaList[0].Dealer_Name__c);
            return acc;
        }
        return null;
    }

    /**
     * @description Load current User record for this transaction.
     * @author      CAT
     * @date        2026-01-12
     * @version     1.0
     * @return      User - Current logged-in user (Id, ContactId)
     */
    public static User getLoginUser() {
        if(loginUser == null) {
            loginUser = [select id, ContactId, Portal_Country__c, Portal_Language__c from User where Id =: UserInfo.getUserId() WITH USER_MODE];
        }
        return loginUser;
    }

    /**
     * @description Checks whether the logged-in user has at least one submitted Online Credit Application.
     * @author      CAT
     * @date        2026-01-12
     * @version     1.0
     * @return      Boolean - true if a submitted OCA exists, otherwise false
     */
    public static uiDesignCheckWrapper checkForSubmittedApplication() {
        User currentUser = getLoginUser();
        List<Online_Credit_Application__c> ocaList = [select id, name, Business_Contact__c, Last_Saved_Step__c
                                        from Online_Credit_Application__c where Business_Contact__c =: currentUser.ContactId  and
                                        Status__c =: POI_SUBMITTED_OCA_STATUS_VALUES and
                                        Last_Saved_Step__c =: OCA_STATUS_SIGN_AND_SUBMIT
                                        WITH USER_MODE
                                        limit 1];
   
        uiDesignCheckWrapper uiDesignCheck = new  uiDesignCheckWrapper(
            ocaList.size() > 0,
            checkForNewDesign(currentUser.Portal_Country__c)
        );
        return uiDesignCheck;
    }

    /**
     * @description Determines whether to display the new UI design based on the user's country setting.
     * @author      CAT
     * @date        2026-01-12
     * @version     1.0
     * @param       country - The country code (US, CA, AU)
     * @return      Boolean - true if new design is enabled for the country, otherwise false
     */
    public static Boolean checkForNewDesign(string country) {
        Credit_App_Screen_Setting__mdt tilePageConfigUS = Credit_App_Screen_Setting__mdt.getInstance('Landing_Page_Dual_US');
	    Credit_App_Screen_Setting__mdt tilePageConfigCA = Credit_App_Screen_Setting__mdt.getInstance('Landing_Page_Dual_CA');
	    Credit_App_Screen_Setting__mdt tilePageConfigAU = Credit_App_Screen_Setting__mdt.getInstance('Landing_Page_Dual_AU');
        // system.debug('get particular configuration>> '+ tilePageConfigUS);
        Map<String, Boolean> countryConfig = new Map<String, Boolean>{
            'US' => tilePageConfigUS.Display_Submitted_Application__c,
            'CA' => tilePageConfigCA.Display_Submitted_Application__c,
            'AU' => tilePageConfigAU.Display_Submitted_Application__c
        };
        return countryConfig.get(country);
    }

    /**
     * @description Retrieves the Cat support phone numbers for the logged-in user's country.
     * @author      CAT
     * @date        2026-01-12
     * @version     1.0
     * @param       countryName - The country name (country derived from user's Portal_Country__c)
     * @return      catSupportWrapper - Wrapper containing commercial account and general support phone numbers
     */
    @AuraEnabled(cacheable=true)
    public static catSupportWrapper getCatSupportPhoneNumber(String countryName) {
        // Portal_Country__c
        User currentUser = getLoginUser();
        TA_Country__c country = GC_Utility.getCountrySettings(currentUser.Portal_Country__c);
        catSupportWrapper supportWrapper = new catSupportWrapper(country.GC_CA_Commercial_Account_Phone__c, country.GP_SupportPhone__c);
        return supportWrapper;
    }

    /**
     * @description Wrapper class for Online Credit Application data to be exposed to LWC components.
     * @author      CAT
     * @date        2026-01-12
     * @version     1.0
     */
    public class ocaWrapper {
        @AuraEnabled public String id;
        @AuraEnabled public String referenceUrl;
        @AuraEnabled public String referenceLabel;
        @AuraEnabled public date dateSubmitted;
        @AuraEnabled public String applicationType;
        @AuraEnabled public String status;
        @AuraEnabled public String pdfUrl;
        @AuraEnabled public Boolean showSharedWithDealerBtn;
        @AuraEnabled public Boolean isDealerSharingFormSubmitted;
        @AuraEnabled public date sharedDate;
        @AuraEnabled public Boolean showViewCardInfoBtn;
        @AuraEnabled public Boolean displayPrintAppButton;
        @AuraEnabled public string portalLang;
        @AuraEnabled public Online_Credit_Application__c oca;

        public ocaWrapper(String id, String referenceLabel, string applicationType, string status,date dateSubmitted, date sharedDate,
        Boolean showSharedWithDealerBtn) {
            this.id = id;
            this.referenceLabel = referenceLabel;
            this.applicationType = applicationType;
            this.status = status;
            this.dateSubmitted = dateSubmitted;
            this.sharedDate = sharedDate;
            this.showSharedWithDealerBtn = showSharedWithDealerBtn;
        }
    }

    /**
     * @description Wrapper class for Cat support phone number information.
     * @author      CAT
     * @date        2026-01-12
     * @version     1.0
     */
    public class catSupportWrapper {
        @AuraEnabled public String catCommercialAccount;
        @AuraEnabled public String generalSupport;
        public catSupportWrapper(String catCommercialAccount, String generalSupport) {
            this.catCommercialAccount = catCommercialAccount;
            this.generalSupport = generalSupport;
        }
    }

    /**
     * @description Wrapper class for UI design check information.
     * @author      CAT
     * @date        2026-01-12
     * @version     1.0
     */
    public class uiDesignCheckWrapper {
        @AuraEnabled public Boolean displaySubmittedApplication;
        @AuraEnabled public Boolean enableNewUIDesign;
        public uiDesignCheckWrapper(Boolean displaySubmittedApplication,Boolean enableNewUIDesign) {
            this.displaySubmittedApplication = displaySubmittedApplication;
            this.enableNewUIDesign = enableNewUIDesign;
        }
    }
}