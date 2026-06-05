/**
* @description       : Get New Insurance PDF for Insurance and send the docs to Docusign from button on Request Object.
* The callout hits Docusign system (thru middleware)
* @author            : Maintainence Crew 
* @last modified on  : 07-08-2025
* @history           : US 68967
* Profile            : Internal Users
**/
public with sharing class GC_INS_MW_DocuSignWrapper {
        public static String customErrorMessage;
        public static final String QUOTE_DOCS_ERROR_LABEL = System.Label.GC_INS_Generate_Quote_Docs_Error;
        public class GC_INS_MW_DocuSignRequestWrapper{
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
            public cls_ccRecipients[] carbonCopies;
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
        public class cls_ccRecipients {
            public String recipientId;  
            public String routingOrder; 
            //public String roleName; 
            //public String requireIdLookup;  
            public String name; 
            public String email;    
            //public String signingGroupId;   
            //public String idCheckConfigurationName; 
            //public cls_smsAuthentication smsAuthentication;
            //public cls_tabs tabs;
            //public cls_emailNotification emailNotification;

        }
        
        public class cls_smsAuthentication {
            public cls_senderProvidedNumbers[] senderProvidedNumbers;
        }

        class cls_emailNotification {
            public String emailSubject;  
            public String emailBody;  
            public String supportedLanguage;  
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
            public cls_checkboxTabs[] checkboxTabs;
            public cls_textTabs[] textTabs;
            public cls_drawTabs[] signHereTabs;
            public cls_dateSignedTabs[] dateSignedTabs;
            public cls_numberTabs[] numberTabs;
            public cls_formulaTabs[] formulaTabs;
            //public cls_paymentTabs[] paymentDetails;
            //public cls_lineItems[] lineItems;
            public cls_tabGroups[] tabGroups;
            public cls_radioGroupTabs[] radioGroupTabs;
            //public cls_radios[] radios;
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
            //public cls_radios value;
            public String tabLabel;
            public String required;
            public String conditionalParentLabel;
            public String conditionalParentValue;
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
        
        public class cls_dateSignedTabs{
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
        
        public class cls_checkboxTabs {
            public String anchorCaseSensitive;  
            public String anchorMatchWholeWord; 
            public String anchorString; 
            public String anchorXOffset;    
            public String anchorYOffset;    
            public String anchorIgnoreIfNotPresent; 
            //public String optional;
            public String tabLabel;
            public String height;
            public String width;
            //public String required;
            public string documentId;
            public String pageNumber;
            public List<String> tabGroupLabels;
            public String conditionalParentLabel;
            public String conditionalParentValue;
        }
        
        public class cls_tabGroups{
            public String groupLabel;
            public String groupRule;
            public Boolean groupRequired;
            public String recipientId;
            public String minimumRequired;
            public String maximumAllowed;
            public String tabScope;
            public String tabType;
            public String documentId;
            public String pageNumber;
            public String validationMessage;
            //public List<cls_checkboxTabs> checkboxTabs;
        }
        
        public class cls_customFields {
            public String ReqNumber; 
            public String ReqId;   
            public String year; 
            public String customerName; 
            public String countryCode;  
            public String dealerId; 
            public String currencyFormat;   
            public String CustomerAccountName;    
        }
    
        public class cls_numberTabs
        {
            public string value;
            public string width;
            public string required;
            public string locked;
            public string tabLabel;
            public string documentId;
            public String pageNumber;
            public String xPosition;
            public String yPosition;
            public String conditionalParentLabel;
            public String conditionalParentValue;
        }
        
        public class cls_lineItems
        {
            public string name;
            public string description;
            public string itemCode;
            public string amountReference;
        }
    
        public class cls_paymentTabs
        {
            public string currencyCode;
            public cls_lineItems[] lineItems;
            public string gatewayAccountId;
        } 
        
        public class cls_formulaTabs        
        {
            public string required; 
            public string formula;
            public string roundDecimalPlaces;
            public cls_paymentTabs paymentDetails;
            public string tabLabel;
            public string documentId;
            public string pageNumber;
            public String xPosition;
            public String yPosition;
            public String conditionalParentLabel;
            public String conditionalParentValue;
        }
    
        public class cls_radios{
            public String anchorCaseSensitive;  
            public String anchorMatchWholeWord; 
            public String anchorIgnoreIfNotPresent;
            public String anchorString;
            public List<String> groupName;
            public string pageNumber;
            public string xPosition;
            public string yPosition;
            public string value;
            public string selected;
            public string required;
            public String conditionalParentLabel;
            public String conditionalParentValue;
        }
        
        public class cls_radioGroupTabs{
            public String groupName;
            public String documentId;
            public String pageNumber;
            public Boolean shared;
            public String tabLabel;
            public String conditionalParentLabel;
            public String conditionalParentValue;
            public cls_radios[] radios;
        }
    
        public static GC_INS_MW_DocuSignWrapper parse(String json){
            return (GC_INS_MW_DocuSignWrapper) System.JSON.deserialize(json, GC_INS_MW_DocuSignWrapper.class);
        }
        
   
        public static responseWrapper submitDocuSign(Id recordId, Id contentVersionId, GC_INS_Callout_Mapping__mdt MX_DocuSignSettings) {
            String locale = UserInfo.getLocale();
            Request__c reqData = getReqById(recordId);
            String namedCred = 'callout:GISDataPower_FPDMiddleware_MX_DocuSign';
            String addEnv = GP_Properties__c.getInstance('GC_INS_Web_submitDocuSign_DPENV').long_value__c;
            String addUri = GP_Properties__c.getInstance('GC_INS_Web_submitDocuSign_URL').long_value__c;
            String endpoint = namedCred + addEnv + addUri;
            System.debug('check mw endpoint'+endpoint);
            HttpRequest req = new HttpRequest();
            req.setMethod('POST');
            req.setEndpoint(endpoint);
            req.setTimeout(120000);          
            req.setBody(MWDocuSignrequestbody(recordId,contentVersionId));
            
            Http http1 = new Http();
            HttpResponse res = new HttpResponse();
            system.debug('request body '+req.getBody());
            responseWrapper respWrap;
            System.debug('respWrap1::'+respWrap);
            try {
                if(!Test.isRunningTest()){
                    res = http1.send(req);
                    respWrap = parseResponse(res.getBody());
                    if(respWrap.status.statusCode == '200'){
                    System.debug('Entering ::'+respWrap.status.statusCode);
                    }else{
                        customErrorMessage = QUOTE_DOCS_ERROR_LABEL;
                        throw new AuraHandledException(customErrorMessage);
                    }
                }
                
            } catch (CalloutException e) {
                GC_CA_DomainLayer.logError(e, 'submitdocusign', null);
                system.debug('MX_DocuSign Error at '+e.getMessage()+' at line '+e.getStackTraceString());
            }
            
            return respWrap;
             
        } 

        public static List<GC_INS_Callout_Static_Value__mdt> prepareMetaData() {
            return [SELECT Id,Attribute_Name__c, Anchor_Case_Sensitive__c, Anchor_Ignore_If_Not_Present__c, Anchor_Match_Whole_World__c, 
            Attribute_Value__c, Attribute_Anchor_Name__c, Attribute_With_Anchor__c, GC_INS_Callout_Mapping__c, Height__c, Optional__c, Page_Number__c, 
            Required__c, Tab_Label__c, Type__c, Width__c, ConfigurationName__c, Country_Code__c, DocumentId__c, Currency_Format__c, Recipient_Id__c, Required_Lookup__c, 
            RoleName__c, Routing_Order__c, X_Position__c, Y_Position__c, Formula__c, isParentLabel__c, GateWayAccountId__c, Locked__c, RoundDecimalPlaces__c FROM GC_INS_Callout_Static_Value__mdt with USER_MODE LIMIT 10000];
        }
    
    public static string MWDocuSignrequestbody(Id recordId, Id contentVersionId) {
      
      List<GC_INS_Callout_Static_Value__mdt> metadataList = prepareMetaData();
        if(metadataList == null || metadataList.isEmpty()){
            return null;
        }
       
        GC_INS_MW_DocuSignRequestWrapper requestwrapper = new GC_INS_MW_DocuSignRequestWrapper();
        Request__c reqData = getReqById(recordId);
        try {
            Date today = Date.today();
            Decimal premiumInsurance  = reqData.Insurance_Premium__c;
            String premiumAmount = String.valueOf(premiumInsurance);
            String premiumInsuranceAmount = String.valueOf(premiumAmount.replaceAll('(\\d)(?=(\\d{3})+\\.)', '$1,'));
            
            requestwrapper.enforceSignerVisibility =  'true';
            requestwrapper.status = 'true';
            requestwrapper.transactionId =  reqData.Name;
            requestwrapper.emailSubject = String.isNotBlank(System.Label.GC_INS_Docusign_Email_Subject) ? System.Label.GC_INS_Docusign_Email_Subject : '';
            requestwrapper.emailBlurb =  String.isNotBlank(System.Label.GC_INS_Docusign_Email_Body) ? System.Label.GC_INS_Docusign_Email_Body.replace('{0}',premiumInsuranceAmount) : '';
            
            List<ContentVersion> conVerList = [Select Id,Title,VersionData,PathOnClient From ContentVersion where Id =:contentVersionId with SYSTEM_MODE ORDER BY CreatedDate DESC LIMIT  1 ];
            Blob decodedBlob =  (conVerList != null && conVerList.size() > 0  && !Test.isRunningTest()) ? conVerList[0].VersionData : Blob.valueOf('Test Record');
            String encodedString = EncodingUtil.base64Encode(decodedBlob);
            
            cls_documents document = new cls_documents();
            document.documentId = reqData.Id;               
            document.documentBase64 = encodedString;
            document.name = System.Label.GC_INS_PDQuotePackage;
            document.classification = System.Label.GC_INS_PDQuotePackage;
            document.fileExtension = 'pdf';
            document.fileNetDocName = System.Label.GC_INS_PDQuotePackage;
            
            cls_recipients recipients = new cls_recipients();
            cls_signers signer = new cls_signers();
            
            signer.recipientId = System.Label.GC_INS_Docusign_RecepientId; 
            signer.routingOrder = System.Label.GC_INS_Docusign_RoutingOrder;
            signer.roleName = System.Label.GC_INS_Docusign_Rolename;
            signer.requireIdLookup = System.Label.GC_INS_Docusign_Lookup;
            signer.name = (reqData.Contact_Name__r !=null) ? reqData.Contact_Name__r.Name : null;
            signer.email = (reqData.Contact_Name__r !=null) ? reqData.Contact_Name__r.Email : null;
            signer.signingGroupId = null;
            signer.idCheckConfigurationName = System.Label.GC_INS_DocusignConfigurationName;
            
            cls_emailNotification emailnotification = new cls_emailNotification();
            signer.emailnotification = emailnotification;
            emailnotification.supportedLanguage = 'en';
            emailnotification.emailSubject = String.isNotBlank(System.Label.GC_INS_Docusign_Email_Subject) ? System.Label.GC_INS_Docusign_Email_Subject : '';
            emailnotification.emailBody = String.isNotBlank(System.Label.GC_INS_Docusign_Email_Body) ?  System.Label.GC_INS_Docusign_Email_Body.replace('{0}',premiumInsuranceAmount) : '';
            
            cls_Tabs tab = new cls_Tabs();
            
            List<cls_textTabs> cls_textTabsList = new List<cls_textTabs>();
            List<cls_drawTabs> cls_drawTabsList = new List<cls_drawTabs>();
            List<cls_dateSignedTabs> cls_dateSignedTabsList = new List<cls_dateSignedTabs>();
            List<cls_checkboxTabs> cls_checkboxTabsList = new List<cls_checkboxTabs>();
            List<cls_numberTabs> cls_numberTabsList = new List<cls_numberTabs>();
            List<cls_formulaTabs> cls_formulaTabsList = new List<cls_formulaTabs>();
            List<cls_checkboxTabs> groupedCheckBox = new List<cls_checkboxTabs>();
            List<cls_tabGroups> cls_tabGroupsList = new List<cls_tabGroups>();
            Map<String, List<cls_checkboxTabs>> groupedCheckBoxes = new Map<String, List<cls_checkboxTabs>>();
            List<cls_radios> cls_radiosList = new List<cls_radios>();
            List<cls_radios> groupedRadios = new List<cls_radios>();
            Map<String, List<cls_radios>> groupedRadiosMap = new Map<String, List<cls_radios>>();
            List<cls_radioGroupTabs> cls_radioGroupTabsList = new List<cls_radioGroupTabs>();
            
            for(GC_INS_Callout_Static_Value__mdt mdt:metadataList){
                String type = mdt.Type__c != null ? mdt.Type__c.trim().toLowerCase() : '';
                String parentRadio = mdt.isparentlabel__c;
                if(type == 'text'){
                    cls_textTabs textTabs = buildTextTab(mdt);
                    cls_textTabsList.add(textTabs);
                }else if(type == 'draw'){
                    cls_drawTabs signHereTabs = buildDrawTab(mdt);
                    cls_drawTabsList.add(signHereTabs);
                }else if (type == 'date') {
                    cls_dateSignedTabs dateSignedTabs = buildDateSignedTab(mdt);
                    cls_dateSignedTabsList.add(dateSignedTabs);
                }else if(type == 'checkbox'){
                    cls_checkboxTabs checkboxTabs = buildCheckboxTab(mdt);
                    cls_checkboxTabsList.add(checkboxTabs);
                    if(checkboxTabs.anchorString!=null && (checkboxTabs.anchorString.contains('CustomerAgreed'))){
                        checkboxTabs.tabGroupLabels = new List<String> {'iAgreed'};
                    }
                    if(checkboxTabs.tabGroupLabels != null){
                        for(String label : checkboxTabs.tabGroupLabels){
                            if (!groupedCheckBoxes.containsKey(label)) {
                                groupedCheckBoxes.put(label, new List<cls_checkboxTabs>());    
                            }groupedCheckBoxes.get(label).add(checkboxTabs);
                        }
                    }    
                }else if(type == 'number'){
                    cls_numberTabs numberTabs = buildNumberTab(mdt, reqData);
                    cls_numberTabsList.add(numberTabs);
                }else if(type == 'formula'){
                    cls_formulaTabs formulaTabs = buildFormulaTab(mdt, reqData);
                    cls_formulaTabsList.add(formulaTabs);
                }else if(type == 'radiobutton'){
                    cls_radios radios = buildRadioTab(mdt);
                    cls_radiosList.add(radios);
                    if(radios.groupName != null){
                        for(String label : radios.groupName){
                            if(!groupedRadiosMap.containsKey(label)){
                                groupedRadiosMap.put(label, new List<cls_radios>());
                            }groupedRadiosMap.get(label).add(radios);
                        }
                    }
                }else{}
            }
                tab.textTabs = cls_textTabsList;
                tab.signHereTabs = cls_drawTabsList;
                tab.dateSignedTabs = cls_dateSignedTabsList;
                tab.checkboxTabs = cls_checkboxTabsList;
                tab.numberTabs = cls_numberTabsList;
                tab.formulaTabs = cls_formulaTabsList;
                
                Set<String> usedLabels = new Set<String>();
                for (String groupLabel : groupedCheckBoxes.keySet()) {
                    if (usedLabels.contains(groupLabel)) 
                    continue;
                    cls_tabGroups tabGroups = new cls_tabGroups();
                    tabGroups.groupLabel = groupLabel;
                    tabGroups.groupRule = 'SelectExactly';
                    tabGroups.groupRequired = true;
                    tabGroups.minimumRequired = '1';
                    tabGroups.maximumAllowed = '1';
                    tabGroups.recipientId = signer.recipientId;
                    tabGroups.tabScope = 'Document';
                    tabGroups.tabType = 'tabgroup';
                    tabGroups.documentId = '1';
                    tabGroups.pageNumber = '1';
                    cls_tabGroupsList.add(tabGroups);
                    usedLabels.add(groupLabel);
                }tab.tabGroups = cls_tabGroupsList;
                
                Set<String> usedRadioLabels = new Set<String>();
                for(String groupLabel : groupedRadiosMap.keySet()){
                    if (usedRadioLabels.contains(groupLabel)) continue;
                    cls_radioGroupTabs radioGroupTabs = new cls_radioGroupTabs();
                    radioGroupTabs.groupName = groupLabel;
                    radioGroupTabs.documentId = '1';
                    radioGroupTabs.shared = true;
                    if(String.valueOf(radioGroupTabs.groupName).equalsIgnoreCase('disposition')){
                        radioGroupTabs.tabLabel = 'proceedWithPaymemt';
                    }
                    if(String.valueOf(radioGroupTabs.groupName).equalsIgnoreCase('paymentMethod')){
                        radioGroupTabs.conditionalParentLabel = 'disposition';
                        radioGroupTabs.conditionalParentValue = 'ProceedtoPayment';
                        radioGroupTabs.pageNumber = '2';
                    }
                    radioGroupTabs.radios = groupedRadiosMap.get(groupLabel); 
                    cls_radioGroupTabsList.add(radioGroupTabs);
                    usedRadioLabels.add(groupLabel);
                }tab.radioGroupTabs = cls_radioGroupTabsList; 
                
                signer.tabs = tab;
                recipients.signers = new cls_signers[]{signer};
                requestwrapper.documents = new cls_documents[]{document};
                requestwrapper.recipients = recipients;
                
                cls_customFields customFields = new cls_customFields();
            
                customFields.ReqNumber = reqData.Name;
                customFields.ReqId = reqData.Id;
                customFields.year = String.valueOf(today.year());
                customFields.customerName = reqData.Contact_Name__r.Name;
                customFields.countryCode = System.Label.GC_INS_DocusignCountryCode;
                customFields.dealerId = reqData.Account__r.Provider_ID__c;
                customFields.currencyFormat = System.Label.GC_INS_DocusignCurrencyCode;
                customFields.CustomerAccountName= reqData.Account__r.Name;
                requestwrapper.customFields = customFields;
                }catch(System.CalloutException ex) {
            system.debug('Docusign Error at'+ex.getMessage()+' at line '+ex.getStackTraceString());
            
        }
        system.debug('@@@@JSON.serialize(requestwrapper)::'+JSON.serialize(requestwrapper));
        return JSON.serialize(requestwrapper);
        
    }
    private static cls_textTabs buildTextTab(GC_INS_Callout_Static_Value__mdt mdt){
        cls_textTabs textTabs = new cls_textTabs();
        textTabs.anchorCaseSensitive = mdt.Anchor_Case_Sensitive__c != null && mdt.Anchor_Case_Sensitive__c ? 'true' : 'false';
        textTabs.anchorMatchWholeWord = mdt.Anchor_Match_Whole_World__c != null && mdt.Anchor_Match_Whole_World__c ? 'true' : 'false';
        textTabs.anchorString = mdt.Attribute_Anchor_Name__c != null ? mdt.Attribute_Anchor_Name__c : '';
        textTabs.anchorIgnoreIfNotPresent = mdt.Anchor_Ignore_If_Not_Present__c != null && mdt.Anchor_Ignore_If_Not_Present__c ? 'true' : 'false';
        textTabs.optional = mdt.Optional__c != null && mdt.Optional__c ? 'true' : 'false';
        textTabs.height =  mdt.Height__c != null ? mdt.Height__c : '';
        textTabs.width = mdt.Width__c != null ? mdt.Width__c : '';
        textTabs.required = mdt.Required__c != null && mdt.Required__c ? 'true' : 'false';
        textTabs.tabLabel = mdt.Tab_Label__c != null ? mdt.Tab_Label__c : '';
        if(mdt.isParentLabel__c !=null){
            if(textTabs.anchorString!=null && ((textTabs.anchorString.contains('CustomerCatCardNumber')) || 
            (textTabs.anchorString.contains('CustomerAccountName')))){
                textTabs.conditionalParentLabel= 'paymentMethod';
                textTabs.conditionalParentValue= 'paybyCatCard';
            }
            if(textTabs.anchorString!=null && ((textTabs.anchorString.contains('CustomerCheckAccountName')) || 
            (textTabs.anchorString.contains('CustomerCheckAccountNumber')) || 
            (textTabs.anchorString.contains('CustomerCheckBankName')) || 
            (textTabs.anchorString.contains('CustomerCheckReEnterAccountNumber')) || 
            (textTabs.anchorString.contains('CustomerCheckRoutingNumber')))){
                textTabs.conditionalParentLabel= 'paymentMethod';
                textTabs.conditionalParentValue= 'paybyAccountName';
            }        
        }return textTabs;
    }  
    private static cls_drawTabs buildDrawTab(GC_INS_Callout_Static_Value__mdt mdt){
        cls_drawTabs signHereTabs = new cls_drawTabs();
        signHereTabs.anchorCaseSensitive = mdt.Anchor_Case_Sensitive__c != null && mdt.Anchor_Case_Sensitive__c ? 'true' : 'false';
        signHereTabs.anchorMatchWholeWord = mdt.Anchor_Match_Whole_World__c != null && mdt.Anchor_Match_Whole_World__c ? 'true' : 'false';
        signHereTabs.anchorString = mdt.Attribute_Anchor_Name__c != null ? mdt.Attribute_Anchor_Name__c : '';
        signHereTabs.anchorIgnoreIfNotPresent = mdt.Anchor_Ignore_If_Not_Present__c != null && mdt.Anchor_Ignore_If_Not_Present__c ? 'true' : 'false';
        signHereTabs.optional = mdt.Optional__c != null && mdt.Optional__c ? 'true' : 'false';
        signHereTabs.height =  mdt.Height__c != null ? mdt.Height__c : '';
        signHereTabs.width = mdt.Width__c != null ? mdt.Width__c : '';
        return signHereTabs;
    }       
    private static cls_dateSignedTabs buildDateSignedTab(GC_INS_Callout_Static_Value__mdt mdt){                
         cls_dateSignedTabs dateSignedTabs = new cls_dateSignedTabs();
         dateSignedTabs.anchorCaseSensitive = mdt.Anchor_Case_Sensitive__c != null && mdt.Anchor_Case_Sensitive__c ? 'true' : 'false';
         dateSignedTabs.anchorMatchWholeWord = mdt.Anchor_Match_Whole_World__c != null && mdt.Anchor_Match_Whole_World__c ? 'true' : 'false';
         dateSignedTabs.anchorString = mdt.Attribute_Anchor_Name__c != null ? mdt.Attribute_Anchor_Name__c : '';
         dateSignedTabs.anchorIgnoreIfNotPresent = mdt.Anchor_Ignore_If_Not_Present__c != null && mdt.Anchor_Ignore_If_Not_Present__c ? 'true' : 'false';
         dateSignedTabs.optional = mdt.Optional__c != null && mdt.Optional__c ? 'true' : 'false';
         dateSignedTabs.height =  mdt.Height__c != null ? mdt.Height__c : '';
         dateSignedTabs.width = mdt.Width__c != null ? mdt.Width__c : '';
         return dateSignedTabs;
    }                
    private static cls_checkboxTabs buildCheckboxTab(GC_INS_Callout_Static_Value__mdt mdt){
        cls_checkboxTabs checkboxTabs = new cls_checkboxTabs();
        checkboxTabs.anchorCaseSensitive = mdt.Anchor_Case_Sensitive__c != null && mdt.Anchor_Case_Sensitive__c ? 'true' : 'false';
        checkboxTabs.anchorMatchWholeWord = mdt.Anchor_Match_Whole_World__c != null && mdt.Anchor_Match_Whole_World__c ? 'true' : 'false';
        checkboxTabs.anchorString = mdt.Attribute_Anchor_Name__c != null ? mdt.Attribute_Anchor_Name__c : '';
        checkboxTabs.anchorIgnoreIfNotPresent = mdt.Anchor_Ignore_If_Not_Present__c != null && mdt.Anchor_Ignore_If_Not_Present__c ? 'true' : 'false';
        //checkboxTabs.optional = mdt.Optional__c != null && mdt.Optional__c ? 'true' : 'false';
        //checkboxTabs.required = mdt.Required__c != null && mdt.Required__c ? 'true' : 'false';
        checkboxTabs.height =  mdt.Height__c != null ? mdt.Height__c : '';
        checkboxTabs.width = mdt.Width__c != null ? mdt.Width__c : '';
        checkboxTabs.documentId = mdt.DocumentId__c != null ? mdt.DocumentId__c : '';
        checkboxTabs.pageNumber = mdt.Page_Number__c != null ? mdt.Page_Number__c : '';
        checkboxTabs.tabLabel = mdt.Tab_Label__c != null ? mdt.Tab_Label__c : '';
        return checkboxTabs;
    } 
    private static cls_numberTabs buildNumberTab(GC_INS_Callout_Static_Value__mdt mdt, Request__c reqData){
        cls_numberTabs numberTabs = new cls_numberTabs();
        numberTabs.value = String.valueOf(reqData.Insurance_Premium__c);//mdt.Value__c != null ? mdt.Value__c : '';
        numberTabs.width = mdt.Width__c != null ? mdt.Width__c : '';
        numberTabs.required = mdt.Required__c != null && mdt.Required__c ? 'true' : 'false';
        numberTabs.locked = mdt.Locked__c != null && mdt.Locked__c ? 'true' : 'false';
        numberTabs.tabLabel = mdt.Tab_Label__c != null ? mdt.Tab_Label__c : '';
        numberTabs.documentId = reqData.Id;//mdt.DocumentId__c != null ? mdt.DocumentId__c : '';
        if(mdt.isParentLabel__c !=null)
        {
            if(numberTabs.tabLabel!=null && (numberTabs.tabLabel.contains('Insurance Premium'))){
                numberTabs.conditionalParentLabel= 'paymentMethod';
                numberTabs.conditionalParentValue= 'paybyCreditCard';
            }
        }
        numberTabs.pageNumber = mdt.Page_Number__c != null ? mdt.Page_Number__c : '';
        numberTabs.xPosition = mdt.X_Position__c != null ? mdt.X_Position__c : '';
        numberTabs.yPosition = mdt.Y_Position__c != null ? mdt.Y_Position__c : '';
        return numberTabs;
    }    
    private static cls_formulaTabs buildFormulaTab(GC_INS_Callout_Static_Value__mdt mdt, Request__c reqData){
        cls_formulaTabs formulaTabs = new cls_formulaTabs();
        List<cls_lineItems> cls_lineItemsList = new List<cls_lineItems>(); 
        List<cls_paymentTabs> cls_paymentTabsList = new List<cls_paymentTabs>();   
        formulaTabs.required = mdt.Required__c != null && mdt.Required__c ? 'true' : 'false';
        formulaTabs.formula = mdt.Formula__c != null ? mdt.Formula__c : '';
        formulaTabs.roundDecimalPlaces = mdt.RoundDecimalPlaces__c != null ? mdt.RoundDecimalPlaces__c : '';
        if(mdt.isParentLabel__c !=null)
        {
            if(formulaTabs.tabLabel!=null && (formulaTabs.tabLabel.contains('Payment'))){
                formulaTabs.conditionalParentLabel= 'paymentMethod';
                formulaTabs.conditionalParentValue= 'paybyCreditCard';
            }
        }cls_paymentTabs paymentDetails = new cls_paymentTabs();
        paymentDetails.currencyCode = mdt.Currency_Format__c != null ? mdt.Currency_Format__c : '';
        cls_lineItems lineItems = new cls_lineItems();
        lineItems.name = mdt.Attribute_Name__c != null ? mdt.Attribute_Name__c : '';
        lineItems.description = mdt.Attribute_Value__c != null ? mdt.Attribute_Value__c : '';
        lineItems.itemCode = mdt.Attribute_Anchor_Name__c != null ? mdt.Attribute_Anchor_Name__c : '';
        lineItems.amountReference = mdt.Country_Code__c!= null ? mdt.Country_Code__c: '';
        cls_lineItemsList.add(lineItems);
        paymentDetails.lineItems = new cls_lineItems[]{lineItems}; 
        paymentDetails.gatewayAccountId = mdt.GateWayAccountId__c != null ? mdt.GateWayAccountId__c : '';
        cls_paymentTabsList.add(paymentDetails);
        formulaTabs.paymentDetails = paymentDetails; 
        formulaTabs.tabLabel = mdt.Tab_Label__c != null ? mdt.Tab_Label__c : '';
        formulaTabs.documentId = reqData.Id;//mdt.DocumentId__c != null ? mdt.DocumentId__c : '';
        formulaTabs.pageNumber = mdt.Page_Number__c != null ? mdt.Page_Number__c : '';
        formulaTabs.xPosition = mdt.X_Position__c != null ? mdt.X_Position__c : '';
        formulaTabs.yPosition = mdt.Y_Position__c != null ? mdt.Y_Position__c : '';
        return formulaTabs;
    }                
    private static cls_radios buildRadioTab(GC_INS_Callout_Static_Value__mdt mdt){
        cls_radios radios = new cls_radios();
        //radios.pageNumber = mdt.Page_Number__c != null ? mdt.Page_Number__c : '';
        radios.xPosition = mdt.X_Position__c != null ? mdt.X_Position__c : '';
        radios.yPosition = mdt.Y_Position__c != null ? mdt.Y_Position__c : '';
        radios.value = mdt.Tab_Label__c != null ? mdt.Tab_Label__c : '';
        radios.selected = mdt.Optional__c != null && mdt.Optional__c ? 'true' : 'false';
        radios.required = mdt.Required__c != null && mdt.Required__c ? 'true' : 'false';
        radios.anchorCaseSensitive = mdt.Anchor_Case_Sensitive__c != null && mdt.Anchor_Case_Sensitive__c ? 'true' : 'false';
        radios.anchorMatchWholeWord = mdt.Anchor_Match_Whole_World__c != null && mdt.Anchor_Match_Whole_World__c ? 'true' : 'false';
        radios.anchorString = mdt.Attribute_Anchor_Name__c != null ? mdt.Attribute_Anchor_Name__c : '';
        radios.anchorIgnoreIfNotPresent = mdt.Anchor_Ignore_If_Not_Present__c != null && mdt.Anchor_Ignore_If_Not_Present__c ? 'true' : 'false';
        if(radios.anchorString!=null && ((radios.anchorString.contains('CustomerPayByAccount')) ||
        (radios.anchorString.contains('CustomerPayByCatCard')) ||
        (radios.anchorString.contains('CustomerPayByAcountName')) ||
        (radios.anchorString.contains('CustomerPayByCreditCard')) ||
        (radios.anchorString.contains('CustomerPayByCheck')))){ 
            radios.groupName = new List<String> {'paymentMethod'};
            radios.pageNumber = mdt.Page_Number__c != null ? mdt.Page_Number__c : '';
        }
        if(radios.anchorString!=null && ((radios.anchorString.contains('CustomerContactedMoreInfo')) ||
        (radios.anchorString.contains('CustomerPaymentDeclined')) ||
        (radios.anchorString.contains('CustomerProceedtoPayment')))){ 
            radios.groupName = new List<String> {'disposition'};
            radios.pageNumber = mdt.Page_Number__c != null ? mdt.Page_Number__c : '';
        }
        return radios;
        
    }
                    
    public class responseWrapper{
        public String transactionId;    
        public cls_status status;
        
    }
    
    public class cls_status {
        public String statusCode;   //200
        public String message;  //SUCCESS
    }
    
    public static responseWrapper parseResponse(String json){
        return (responseWrapper) System.JSON.deserialize(json, responseWrapper.class);
    }
   
    private static Request__c getReqById(Id reqId) {
        Request__c currReq = [
            Select Id, Name, Contact_Name__c, Account__r.Name, Contact_Name__r.Name, Contact_Name__r.Email, Account__r.Provider_ID__c,Insurance_Premium__c  FROM Request__c
            WHERE Id = :reqId with USER_MODE
        ];
        return currReq;
    }
}