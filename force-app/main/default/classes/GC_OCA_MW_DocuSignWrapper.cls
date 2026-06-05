public with sharing class GC_OCA_MW_DocuSignWrapper {
    private static final string OCA_Customer_letter = 'OCA Customer Letter';
    
        public class GC_OCA_MW_DocuSignRequestWrapper{
            public cls_documents[] documents;
            public cls_recipients recipients;
            public String enforceSignerVisibility;  
            public String status;   
            public String emailSubject; 
            public String emailBlurb;   
            public cls_customFields customFields;
            public String transactionId;
        }
        
        public class cls_documents {
            public String documentId;   
            public String documentBase64;   
            public String name;
            public String fileExtension;    
            public String classification;   
            public String fileNetDocName;   
        }
        
        public class cls_recipients {
            public cls_signers[] signers;
        }
        
        public class cls_signers {
            public String recipientId;  
            public String routingOrder; 
            public String roleName; 
            public String requireIdLookup;  
            public String name; 
            public String email;    
            public String signingGroupId;   
            public String idCheckConfigurationName; 
            public cls_smsAuthentication smsAuthentication;
            public cls_tabs tabs;
            public cls_emailNotification emailNotification;

        }
        
        public class cls_smsAuthentication {
            public cls_senderProvidedNumbers[] senderProvidedNumbers;
        }

        class cls_emailNotification {
            public String emailSubject;	//Acción Requerida: Solicitud de Cat Card en México Documentos DocuSign®
            public String emailBody;	//Su solicitud de crédito ha sido enviada. Le recordamos que para que se apruebe la solicitud deberá completar los documentos adjuntos en DocuSign®.
            public String supportedLanguage;	//es
        }
        
        public class cls_senderProvidedNumbers {
            // public String 0; 
            // public String 1; 
            // public String 2; 
            // public String 3; 
            // public String 4; 
            // public String 5; 
            // public String 6; 
            // public String 7; 
            // public String 8; 
            // public String 9; 
            // public String 10;    
            // public String 11;    
            // public String 12;    
        }
        
        public class cls_tabs {
            // public cls_initialHereTabs[] initialHereTabs;
            // public cls_signHereTabs[] signHereTabs;
            // public cls_checkboxTabs[] checkboxTabs;
            public cls_textTabs[] textTabs;
            public cls_drawTabs[] drawTabs;
        }
        
        
        public class cls_textTabs {
            public String anchorCaseSensitive; 
            public String anchorMatchWholeWord;    
            public String anchorString;    
            public String anchorXOffset;   
            public String anchorYOffset;   
            public String anchorIgnoreIfNotPresent;    
            public String optional;
            public String height;
            public String width;
            public String tabLabel;
        }
        
        public class cls_drawTabs {
            public String anchorCaseSensitive;  
            public String anchorMatchWholeWord; 
            public String anchorString; 
            public String anchorXOffset;    
            public String anchorYOffset;    
            public String anchorIgnoreIfNotPresent; 
            public String optional; 
            public String height;
            public String width;
        }
        
        public class cls_customFields {
            public String OCANumber; 
            public String OCAId;   
            public String year; 
            public String customerName; 
            public String countryCode;  
            public String dealerId; 
            public String currencyFormat;   
            public String sfAccount;    
        }
    
        public static GC_OCA_MW_DocuSignWrapper parse(String json){
            return (GC_OCA_MW_DocuSignWrapper) System.JSON.deserialize(json, GC_OCA_MW_DocuSignWrapper.class);
        }


    //added by ankita for initiating request 
    public static responseWrapper submitDocuSign(Online_Credit_Application__c ocaData, GC_OCALandingController.downloadedDocWrapper docWrap, GC_OCA_Callout_Mapping__mdt MX_DocuSignSettings) {
        // should we move all this to a reusable utility method in some GC_CA_Web_Utility.cls ?
            
            String locale = UserInfo.getLocale();
            
            // 1. Issue Call
            String namedCred = 'callout:GISDataPower_FPDMiddleware_MX_DocuSign';
            String addEnv = GP_Properties__c.getInstance('GC_CA_Web_submitDocuSign_DPENV').long_value__c;
            String addUri = GP_Properties__c.getInstance('GC_CA_Web_submitDocuSign_URL').long_value__c;
            String endpoint = namedCred + addEnv + addUri;
            System.debug('check mw endpoint'+endpoint);
            HttpRequest req = new HttpRequest();
            req.setMethod('POST');
            req.setEndpoint(endpoint);
            req.setTimeout(120000); //max tim          
            req.setBody(MWDocuSignrequestbody(ocaData,docWrap));
            
            Http http1 = new Http();
            HttpResponse res = new HttpResponse();
            system.debug('request body '+req.getBody());
            responseWrapper respWrap;
            try {
                if(!Test.isRunningTest()){
                    res = http1.send(req);
                    respWrap = parseResponse(res.getBody());
                    if(respWrap.status.statusCode == '200'){
                        if (Schema.sObjectType.Online_Credit_Application__c.fields.Status__c.isUpdateable()) {
                            ocaData.Status__c = GC_OnlineCreditAppController.OCA_STATUS_DOCUSIGN_Submitted;
                        }
                    }else{
                        if (Schema.sObjectType.Online_Credit_Application__c.fields.Status__c.isUpdateable()) {
                            ocaData.Status__c = GC_OnlineCreditAppController.OCA_STATUS_DOCUSIGN_PENDING;
                        }   
                        GC_OCA_Utils.logCalloutException('callout:GISDataPower_FPDMiddleware_MX_DocuSign','','An Error has occurred for MW callout.','',MX_DocuSignSettings.CallOut__c, ocaData, MX_DocuSignSettings);
                    }
                } 
                System.debug('respWrap=== ' + respWrap);
                                 
                // Added By Ashwini to handle Success  
                if(Schema.sObjectType.Online_Credit_Application__c.isUpdateable()){
                    update ocaData;
                } 
                GC_OCA_Utils.trackCalloutComplete(GC_OCA_Utils.MXDocSign, ocaData.Id);
                
            } catch (System.CalloutException e) {
                GC_CA_DomainLayer.logError(e, 'submitdocusign', null);
                system.debug('MX_DocuSign Error at '+e.getMessage()+' at line '+e.getStackTraceString());
            }
            
            return respWrap;  
        } 


    public static Map<String,String> prepareMetaData(){
            Map<String,String> responseMap = new Map<String,String>();
            for(GC_OCA_Callout_Static_Value__mdt mdtObj : [SELECT Id,Attribute_Name__c, Attribute_Value__c FROM GC_OCA_Callout_Static_Value__mdt LIMIT 10000]){
                responseMap.put(mdtObj.Attribute_Name__c,mdtObj.Attribute_Value__c);
            }
            return  responseMap;
        }
    

    //build request
    public static string MWDocuSignrequestbody(Online_Credit_Application__c ocaData,GC_OCALandingController.downloadedDocWrapper docWrap ) {
        Map<String,String> responseMap = prepareMetaData();
        if(responseMap == null || responseMap.isEmpty()){
            return null;
        }
        GC_OCA_MW_DocuSignRequestWrapper requestwrapper = new GC_OCA_MW_DocuSignRequestWrapper();
        ocaData = getOCAById(ocaData.Id);
        try {
            Date today = Date.today();
            
            requestwrapper.enforceSignerVisibility =  responseMap.containsKey('enforceSignerVisibility') ? responseMap.get('enforceSignerVisibility')  : 'false';
            requestwrapper.status = responseMap.containsKey('DS_status') ? responseMap.get('DS_status')  : 'false';
            requestwrapper.transactionId =  ocaData.Name;
            requestwrapper.emailSubject = responseMap.containsKey('emailSubject') ? responseMap.get('emailSubject')  : '';
            requestwrapper.emailBlurb = responseMap.containsKey('emailBlurb') ? responseMap.get('emailBlurb')  : '';
            List<ContentVersion> conVerList = [Select Id,Title,VersionData,PathOnClient From ContentVersion where Title =: OCA_Customer_letter ORDER BY CreatedDate DESC LIMIT  1 ];
            system.debug('conVer 176'+conVerList);
            Blob decodedBlob =  (conVerList != null && conVerList.size() > 0  && !Test.isRunningTest()) ? conVerList[0].VersionData : Blob.valueOf('Test Record');
            String encodedString = EncodingUtil.base64Encode(decodedBlob);
            
            cls_documents document = new cls_documents();
            document.documentId = ocaData.Id;               
            document.documentBase64 = encodedString;
            document.name = responseMap.containsKey('fileName') ? responseMap.get('fileName')  : '';
            document.classification = responseMap.containsKey('classification') ? responseMap.get('classification')  : '';
            document.fileExtension = responseMap.containsKey('fileExtension') ? responseMap.get('fileExtension')  : 'pdf';
            document.fileNetDocName = responseMap.containsKey('fileNetDocName') ? responseMap.get('fileNetDocName')  : '';
            
            
            cls_recipients recipients = new cls_recipients();
            
            cls_signers signer = new cls_signers();
            
            signer.recipientId = responseMap.containsKey('recipientId') ? responseMap.get('recipientId')  : '';
            signer.routingOrder = responseMap.containsKey('routingOrder') ? responseMap.get('routingOrder')  : '';
            signer.roleName = responseMap.containsKey('roleName') ? responseMap.get('roleName')  : '';
            signer.requireIdLookup = responseMap.containsKey('requireIdLookup') ? responseMap.get('requireIdLookup')  : '';
            signer.name = ocaData.Business_Contact__r.Name;
            signer.email = ocaData.Business_Contact__r.Email;
            signer.signingGroupId = null;
            signer.idCheckConfigurationName = responseMap.containsKey('idCheckConfigurationName') ? responseMap.get('idCheckConfigurationName')  : '';
            
            cls_emailNotification emailnotification = new cls_emailNotification();
            signer.emailnotification = emailnotification;
            emailnotification.supportedLanguage = 'es';
            emailnotification.emailSubject = responseMap.containsKey('emailSubject') ? responseMap.get('emailSubject')  : '';
            emailnotification.emailBody = responseMap.containsKey('emailBlurb') ? responseMap.get('emailBlurb')  : '';

            cls_Tabs tab = new cls_Tabs();
            signer.tabs = tab;
            recipients.signers = new cls_signers[]{signer};
                
               
            cls_textTabs textTabs = new cls_textTabs();
                textTabs.anchorCaseSensitive = responseMap.containsKey('textTabs_anchorCaseSensitive') ? responseMap.get('textTabs_anchorCaseSensitive')  : 'false';
                textTabs.anchorMatchWholeWord = responseMap.containsKey('textTabs_anchorMatchWholeWord') ? responseMap.get('textTabs_anchorMatchWholeWord')  : 'false';
                textTabs.anchorString = responseMap.containsKey('textTabs_anchorString') ? responseMap.get('textTabs_anchorString')  : '';
                textTabs.anchorIgnoreIfNotPresent = responseMap.containsKey('textTabs_anchorIgnoreIfNotPresent') ? responseMap.get('textTabs_anchorIgnoreIfNotPresent')  : 'true';
                textTabs.optional = responseMap.containsKey('textTabs_optional') ? responseMap.get('textTabs_optional')  : 'false';
                textTabs.height = responseMap.containsKey('textTabs_height') ? responseMap.get('textTabs_height')  : '';
                textTabs.width = responseMap.containsKey('textTabs_width') ? responseMap.get('textTabs_width')  : '';
                textTabs.tabLabel = responseMap.containsKey('textTabs_tabLabel') ? responseMap.get('textTabs_tabLabel')  : '';
                
            cls_textTabs textTabs1 = new cls_textTabs();
                textTabs1.anchorCaseSensitive = responseMap.containsKey('textTabs_anchorCaseSensitive') ? responseMap.get('textTabs_anchorCaseSensitive')  : 'false';
                textTabs1.anchorMatchWholeWord = responseMap.containsKey('textTabs_anchorMatchWholeWord') ? responseMap.get('textTabs_anchorMatchWholeWord')  : 'false';
                textTabs1.anchorString = responseMap.containsKey('textTabs1_anchorString') ? responseMap.get('textTabs1_anchorString')  : '';
                textTabs1.anchorIgnoreIfNotPresent = responseMap.containsKey('textTabs_anchorIgnoreIfNotPresent') ? responseMap.get('textTabs_anchorIgnoreIfNotPresent')  : 'true';
                textTabs1.optional = responseMap.containsKey('textTabs_optional') ? responseMap.get('textTabs_optional')  : 'false';
                textTabs1.height = responseMap.containsKey('textTabs_height') ? responseMap.get('textTabs_height')  : '';
                textTabs1.width = responseMap.containsKey('textTabs_width') ? responseMap.get('textTabs_width')  : '';
                textTabs1.tabLabel = responseMap.containsKey('textTabs1_tabLabel') ? responseMap.get('textTabs1_tabLabel')  : '';
            
            
            cls_textTabs textTabs2 = new cls_textTabs();
                textTabs2.anchorCaseSensitive = responseMap.containsKey('textTabs_anchorCaseSensitive') ? responseMap.get('textTabs_anchorCaseSensitive')  : 'false';
                textTabs2.anchorMatchWholeWord = responseMap.containsKey('textTabs_anchorMatchWholeWord') ? responseMap.get('textTabs_anchorMatchWholeWord')  : 'false';
                textTabs2.anchorString = responseMap.containsKey('textTabs2_anchorString') ? responseMap.get('textTabs2_anchorString')  : '';
                textTabs2.anchorIgnoreIfNotPresent = responseMap.containsKey('textTabs_anchorIgnoreIfNotPresent') ? responseMap.get('textTabs_anchorIgnoreIfNotPresent')  : 'true';
                textTabs2.optional = responseMap.containsKey('textTabs_optional') ? responseMap.get('textTabs_optional')  : 'false';
                textTabs2.height = responseMap.containsKey('textTabs_height') ? responseMap.get('textTabs_height')  : '';
                textTabs2.width = responseMap.containsKey('textTabs_width') ? responseMap.get('textTabs_width')  : '';
                textTabs2.tabLabel = responseMap.containsKey('textTabs2_tabLabel') ? responseMap.get('textTabs2_tabLabel')  : '';
            
            tab.textTabs = new cls_textTabs[]{textTabs,textTabs1,textTabs2};
                
            cls_drawTabs drawTabs = new cls_drawTabs();
                drawTabs.anchorCaseSensitive = responseMap.containsKey('drawTabs_anchorCaseSensitive') ? responseMap.get('drawTabs_anchorCaseSensitive')  : 'false';
                drawTabs.anchorMatchWholeWord = responseMap.containsKey('drawTabs_anchorMatchWholeWord') ? responseMap.get('drawTabs_anchorMatchWholeWord')  : 'false';
                drawTabs.anchorString = responseMap.containsKey('drawTabs_anchorString') ? responseMap.get('drawTabs_anchorString')  : '';
                drawTabs.anchorIgnoreIfNotPresent = responseMap.containsKey('drawTabs_anchorIgnoreIfNotPresent') ? responseMap.get('drawTabs_anchorIgnoreIfNotPresent')  : 'true';
                drawTabs.optional = responseMap.containsKey('drawTabs_optional') ? responseMap.get('drawTabs_optional')  : 'false';
                drawTabs.height = responseMap.containsKey('drawTabs_height') ? responseMap.get('drawTabs_height')  : '';
                drawTabs.width = responseMap.containsKey('drawTabs_width') ? responseMap.get('drawTabs_width')  : '';
            
            cls_drawTabs drawTabs1 = new cls_drawTabs();
                drawTabs1.anchorCaseSensitive = responseMap.containsKey('drawTabs_anchorCaseSensitive') ? responseMap.get('drawTabs_anchorCaseSensitive')  : 'false';
                drawTabs1.anchorMatchWholeWord = responseMap.containsKey('drawTabs_anchorMatchWholeWord') ? responseMap.get('drawTabs_anchorMatchWholeWord')  : 'false';
                drawTabs1.anchorString = responseMap.containsKey('drawTabs1_anchorString') ? responseMap.get('drawTabs1_anchorString')  : '';
                drawTabs1.anchorIgnoreIfNotPresent = responseMap.containsKey('drawTabs_anchorIgnoreIfNotPresent') ? responseMap.get('drawTabs_anchorIgnoreIfNotPresent')  : 'true';
                drawTabs1.optional = responseMap.containsKey('drawTabs_optional') ? responseMap.get('drawTabs_optional')  : 'false';
                drawTabs1.height = responseMap.containsKey('drawTabs_height') ? responseMap.get('drawTabs_height')  : '';
                drawTabs1.width = responseMap.containsKey('drawTabs_width') ? responseMap.get('drawTabs_width')  : '';
            
            cls_drawTabs drawTabs2 = new cls_drawTabs();
                drawTabs2.anchorCaseSensitive = responseMap.containsKey('drawTabs_anchorCaseSensitive') ? responseMap.get('drawTabs_anchorCaseSensitive')  : 'false';
                drawTabs2.anchorMatchWholeWord = responseMap.containsKey('drawTabs_anchorMatchWholeWord') ? responseMap.get('drawTabs_anchorMatchWholeWord')  : 'false';
                drawTabs2.anchorString = responseMap.containsKey('drawTabs2_anchorString') ? responseMap.get('drawTabs2_anchorString')  : '';
                drawTabs2.anchorIgnoreIfNotPresent = responseMap.containsKey('drawTabs_anchorIgnoreIfNotPresent') ? responseMap.get('drawTabs_anchorIgnoreIfNotPresent')  : 'true';
                drawTabs2.optional = responseMap.containsKey('drawTabs_optional') ? responseMap.get('drawTabs_optional')  : 'false';
                drawTabs2.height = responseMap.containsKey('drawTabs_height') ? responseMap.get('drawTabs_height')  : '';
                drawTabs2.width = responseMap.containsKey('drawTabs_width') ? responseMap.get('drawTabs_width')  : '';
            
            tab.drawTabs = new cls_drawTabs[]{drawTabs,drawTabs1,drawTabs2};
                
            cls_customFields customFields = new cls_customFields();
            
                customFields.OCANumber = ocaData.Name;
                customFields.OCAId = ocaData.Id;
                customFields.year = String.valueOf(today.year());
                customFields.customerName = ocaData.Primary_Contact_Name__c;
                customFields.countryCode = responseMap.containsKey('countryCode') ? responseMap.get('countryCode')  : '';
                customFields.dealerId = ocaData.Account__r.Provider_ID__c;
                customFields.currencyFormat = responseMap.containsKey('currencyFormat') ? responseMap.get('currencyFormat')  : '';
                customFields.sfAccount = ocaData.Account_Name__c;
            
            requestwrapper.documents = new cls_documents[]{document};
                requestwrapper.recipients = recipients;
                requestwrapper.customFields = customFields;
        }
        catch(System.CalloutException ex) {
            system.debug('Blaze Error at '+ex.getMessage()+' at line '+ex.getStackTraceString());
            
        }
        return JSON.serialize(requestwrapper);
    }
    
    
        public class responseWrapper{
            public String transactionId;    //OCA-CLEARID-123
            public cls_status status;
            
        }
        
        public class cls_status {
            public String statusCode;   //200
            public String message;  //SUCCESS
        }
        
        public static responseWrapper parseResponse(String json){
            return (responseWrapper) System.JSON.deserialize(json, responseWrapper.class);
        }
    

    private static Online_Credit_Application__c getOCAById(Id ocaId) {
        Online_Credit_Application__c currOCA = [
            Select Id, OwnerId, Name, Account__c, ACN__c,Current_Work_on_Hand__c,Work_on_Hand_Amount__c,Work_On_Hand_Information__c, CurrencyIsoCode,Are_you_the_rewards_contact__c,
            FIEL_Serial_Number__c,Number_of_Employees__c,Total_Revenues_Turnover__c,Website__c, Are_you_oca_owner__c, Owner_type__c,Years_as_owner_of_the_business__c,Sent_to_eDocs_for_eSignature__c,
            Bankruptcy_Description__c,Ca_Id_Initiated__c, Credit_Amount__c,Auto_Decision_Approval_Amount__c, Federal_Tax_ID_Number__c,Total_Net_Asset_Position__c,Invoice_Requested__c,
            Prior_Bankruptcy__c,Rental_Rebuild_Repair_Price__c,Need_more_Authorized_Users__c, Status__c, Type_of_Equipment__c, Sales_Tax_Exempt__c, Submitter_is_Owner__c, PO_Required__c, Business_Type__c, toLabel(Business_Type__c) businessTypeLabel,Fiscal_Code__c,Years_of_Experience__c,
            Dealer_Name__r.Name, Dealer_Name__r.BillingStreet, Dealer_Name__r.BillingCity, Dealer_Name__r.BillingState, What_is_the_machine_to_be_used_for__c,Screening_Primary_Contact__c,APR_responseTag__c,EstFinCharge_responseTag__c,EstTotalPay_ResponseTag__c,Term_ResponseTag__c, 
            Dealer_Name__r.BillingCountry, Dealer_Name__r.BillingPostalCode, Dealer_Name__r.Dealer_Email__c, Dealer_Name__r.Secondary_Dealer_Email__c, Dealer_Name__r.TM_Email__c, Dealer_Email__c, IsReviewed__c, last_saved_step__c, Used_or_New__c, toLabel(Used_or_New__c) usedNewLabel,
            Dealer__c,Primary_Contact_Name__c, OCA_Submitted_Date__c, OCA_Locale__c,Primary_Applicant_Email__c,Application_ID__c,Clear_ID_eID_Number__c,ID_Check_Complete__c,Mexico_Business_type__c,Account_Name__c,
            Screening__c,Auto_Decision__c,Retail_Registry_ID__c,Account__r.Registry_ID__c,SoS_Status__c, Conditional_Approval_accepted__c,Original_Requested_Credit_Amount__c,Callouts_Completed__c,Auto_loan_in_the_last_two_years__c,Have_one_or_more_credit_cards__c,Politically_Exposed__c,Last_Four_Digits__c,
            Pend_Reason_2__c,Pend_Reason_3__c,Commercial_Evidence_of_Bankruptcy__c,Commercial_Evidence_of_Collection__c,Pend_Reason_1__c,PayNet_High_Credit_on_File__c,Financial_Disclosure__c,Cat_Card_Promo_Code__c,
            PayNet_Number_of_Contracts_on_File__c,PayNet_MasterScore__c,Pay_History_Passed_Due__c,Retail_Pay_History__c,Commercial_Years_on_File_in_Bureau__c,Pend_Reason_4__c,Pend_Reason_5__c,Commercial_Evidence__c,Reason_for_Cat_Card__c,toLabel(Reason_for_Cat_Card__c) reasonforcatcardLabel,State_Incorporated__c,Business_Fax_Number_PaperApp__c,PayNet_Time_on_File__c,Additional_Authorized_User_Name_2__c , Additional_Authorized_User_Name_3__c ,
            Rewards_Contact_First_Name__c,Rewards_Contact_Last_Name__c,Rewards_Contact_Phone_Number__c,Rewards_Contact_Email_Address__c,Reward_Contact_Phone_Country_Code__c,Gross_Annual_Revenue__c,Dual_Number_of_Employees__c,Billing_Address_same_as_Physical_Address__c,Agree_to_terms__c,Retail_Account__c,LastModifiedById,
            
            //Additional_Authorized_User_Name_2__c,Additional_Authorized_User_Name_3__c,
            Business_Contact__r.Birthdate, Business_Contact__c, Business_Contact__r.Name, Business_Contact__r.FirstName, Business_Contact__r.LastName,Business_Contact__r.Second_Last_Name__c,
            Business_Contact__r.Title, Business_Contact__r.Email, Business_Contact__r.Phone, Business_Contact__r.MobilePhone, Business_Contact__r.Fax,
            Business_Contact__r.MailingCountry, Business_Contact__r.MailingCity, Business_Contact__r.MailingState, Business_Contact__r.MailingStreet,Third_Party_Name__c,Mortgage_Loan__c,
            Business_Contact__r.MailingPostalCode, Dealer_Contact__c, Business_Contact__r.Middle_Name__c, Business_Contact__r.Portal_locale__c,CA_BillingState__c,
            Business_Contact__r.Mobile_Country_Code__c,Financial_Disclosure_label__c,User_acting_in_own_name__c,Callouts_Incomplete__c,Business_Contact__r.AccountId,
            
            Account__r.Industry, Account__r.Cust_Business_Start_Date__c, Account__r.Customer_Contact_Name__c,
            Account__r.State_Incorporated__c,Account__r.Country_of_incorporation__c, Account__r.ShippingCountry, Account__r.ShippingStreet,
            Account__r.ShippingCity, Account__r.ShippingState, Account__r.ShippingPostalCode, Account__r.Provider_ID__c,
            Account__r.Shipping_County__c, Account__r.BillingCountry, Account__r.BillingStreet, Account__r.DCN__c,
            Account__r.BillingCity, Account__r.BillingState, Account__r.BillingPostalCode, Account__r.Billing_Country_OCA__c,
            Account__r.Billing_County__c, Account__r.Name, Account__r.Doing_Business_As_if_any__c,Account__r.Contact_Phone_3__c,
            Account__r.Description, Account__r.Business_Type__c, Account__r.RecordType.Name,Owner_1_Signed__c,
            Account__r.Customer_Classification__c, Account__r.Cust_DBA__c, Account__r.CIC_Code__c,Account__r.OCA_Industry__c,Account__r.Phone_Number__c,
            OCA_Saved_State_Index_Number__c,
            
            product_family__c, toLabel(product_family__c) familyLabel, Product_Price__c, dealer_name__c, isJointApp__c, Dealer_Salesperson__c, Equipment_Model__c, Machine_Operator__c,
            product__r.Name, product__r.family, Recordtype.name, toLabel(Billing_Preference__c) billingPrefLabel , Billing_Preference__c, Additional_Authorized_User_Name__c,
            Business_Phone__c, Business_Phone_Country_Code__c,Retail_Account_Number__c,Active_Retail_Contract_Status__c,PastDueInvcP31Past24Months__c,PastDueInvcP61Past24Months__c,PastDueInvcP91Past24Months__c,TotalCtrctInvcPast36Months__c,PastDueRatePast36Months__c, PastDueRatePast12Months__c,
            TotalCtrctInvcPast24Months__c,LastPastDueDate30__c,LastPastDueDate60__c,LastPastDueDate90__c,PastDueInvcP31Past12Months__c,PastDueInvcP61Past12Months__c,PastDueInvcP91Past12Months__c,PastDueInvcP91Past36Months__c,PastDueInvcP31Past36Months__c,PastDueInvcP61Past36Months__c,TotalCtrctInvcPast12Months__c
            FROM Online_Credit_Application__c
            WHERE Id = :ocaId 
        ];
        return currOCA;
    }
    
}