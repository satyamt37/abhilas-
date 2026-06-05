/**
* @description       : Generate New Insurance PDF for Insurance and send the docs to Docusign from button on Request Object.
* The callout hits edocs system (thru middleware) and get the PDF content
* @author            : Maintainence Crew 
* @last modified on  : 07-22-2025
* @history           : US 68967 + US 68965
* Profile            : Internal Users
**/

public with sharing class GC_GenerateQuoteDocumentsController {
    public static String customErrorMessage;
    public static String customRecordMessage;
    public static final String PREMIUM_FIELD_ERROR_LABEL = System.Label.GC_INS_Premium_Field_Error;
    public static final String QUOTE_ALREADY_SENT_ERROR_LABEL = System.Label.GC_INS_Quote_Docs_Already_Sent_Error;
    public static final String QUOTE_DOCS_ERROR_LABEL = System.Label.GC_INS_Generate_Quote_Docs_Error;
    public static final String QUOTE_DOCS_SUCCESS_LABEL = System.Label.GC_INS_Generate_Quote_Docs_Success;
    public static final String OFAC_FAILED_ERROR_LABEL = System.Label.OFAC_Failed_Error;
    public static final String EMPLOYEE_TOOLS_PREMIUM_FIELD_ERROR_LABEL = System.Label.GC_INS_Employee_Tools_Premium_field_error;
    public static final String DOCUSIGN_SUCCESS_LABEL = System.Label.GC_INS_Generate_Docs_via_DocuSign_Success;
    public static final String NO_QUOTE_DOCUSIGN_ERROR_LABEL = System.Label.GC_INS_Docu_Sign_No_Quote;
    public static final String LASTMODIFIED_QUOTE_ERROR_LABEL = System.Label.GC_INS_LastModified_Quote_Error;
    public static final String LASTMODIFIED_QUOTE_ASSET_ERROR_LABEL = System.Label.GC_INS_LastModified_Asset_Quote_Error;
    public static final string InsXDocusign = 'MW DocuSign';
    public static final string assetInsurancePremiumErrorLabel = 'Asset';
    
    //Method to generate the new Insurance pdf from the button US 68967.
    @AuraEnabled
    public static void generateDocs(Id recordId, Boolean isFromButton) {
     Id santizedRecordId = String.escapeSingleQuotes(recordId);
     GC_INS_CreateProspects.InsUserInfo currUser = GC_INS_CreateProspects.getUserInfo();
     Boolean isInternal = currUser.isInternalUser;
     //system.debug('@@@@isInternal '+isInternal );
        try {
            if ( !isInternal) {
                throw new AuraHandledException('Access denied');
            }
            list<sobject> reqRecs = AccessControllUtil.AccessCheck(santizedRecordId);
            if (reqRecs.size() == 0) {
                throw new AuraHandledException('Access denied');
            }
            Boolean premiumIsMissing = false;
            List<String> missingFieldsList = new List<String>();
            Map<String,Schema.SObjectField> mfields = Schema.Request__c.SObjectType.getDescribe().fields.getMap();
            Request__c reqRecord = [SELECT Id, Insurance_Premium__c, More_Information_Needed__c, Quote_Delivered__c, OFAC_Resolved__c, Policy_Number__c, gc_INS_Miscellaneous_Tools_Coverage__c, Employee_Tools_Premium__c, gc_INS_Borrowed_Equipment_Coverage__c, Borrowed_Equip_Premium__c, OFAC_Failed__c FROM Request__c WHERE Id = :reqRecs[0].Id WITH USER_MODE];
            if (reqRecord != null) {
                //Check if OFAC is resolved
                if (reqRecord.OFAC_Failed__c && !reqRecord.OFAC_Resolved__c) {
                    customErrorMessage = OFAC_FAILED_ERROR_LABEL;
                    throw new AuraHandledException(customErrorMessage);
                }
                //Check if the docs are already generated and more info needed date
                if (reqRecord.Quote_Delivered__c != null && reqRecord.More_Information_Needed__c == null) {
                    customErrorMessage = QUOTE_ALREADY_SENT_ERROR_LABEL;
                    throw new AuraHandledException(customErrorMessage);
                }
                //Check for the insurance premium field +++ Commented out the validation for US: 76067 as it's no longer required.
                /*if (reqRecord.Insurance_Premium__c == null || reqRecord.Insurance_Premium__c == 0) {
                    Schema.DescribeFieldResult mTCFieldResult = mfields.get('Insurance_Premium__c').getDescribe();
                    missingFieldsList.add(mTCFieldResult.getLabel()); 
                }*/ 
                //check all assets are populated for premium
                List<Asset__c> relatedAssets = [SELECT Id, Insurance_Premium_Amount__c FROM Asset__c WHERE Request_Name__c = :reqRecs[0].Id WITH USER_MODE];
                for(Asset__c a : relatedAssets) {
                    if(premiumIsMissing) {
                        break;
                    }
                    premiumIsMissing = a.Insurance_Premium_Amount__c != null && a.Insurance_Premium_Amount__c > 0 ? false : true;
                }
                if (premiumIsMissing) {
                    Map<String,Schema.SObjectField> assetMFields = Schema.Asset__c.SObjectType.getDescribe().fields.getMap();
                    Schema.DescribeFieldResult mTCFieldResult = assetMFields.get('Insurance_Premium_Amount__c').getDescribe();
                    missingFieldsList.add(assetInsurancePremiumErrorLabel+' '+ mTCFieldResult.getLabel());// Added the asset string to the label to clearly distinguish between Request and Asset for US: 76067.
                }
                //When premium field total is ok, check premium field for tools and borrowed equipment coverage scenarios
                if (reqRecord.gc_INS_Miscellaneous_Tools_Coverage__c == 'Yes' && (reqRecord.Employee_Tools_Premium__c == null || reqRecord.Employee_Tools_Premium__c == 0)) {
                    Schema.DescribeFieldResult mTCFieldResult = mfields.get('Employee_Tools_Premium__c').getDescribe();
                    missingFieldsList.add(mTCFieldResult.getLabel());
                }
                if (reqRecord.gc_INS_Borrowed_Equipment_Coverage__c == 'Yes' && (reqRecord.Borrowed_Equip_Premium__c == null || reqRecord.Borrowed_Equip_Premium__c == 0)) {
                    Schema.DescribeFieldResult bRCfieldResult = mfields.get('Borrowed_Equip_Premium__c').getDescribe();
                    missingFieldsList.add(bRCfieldResult.getLabel());                      
                }
                //Code Starts Here 
                //Check for the Policy Number Details for US: 76067
                if (reqRecord.Policy_Number__c == null || reqRecord.Policy_Number__c == '') {
                    Schema.DescribeFieldResult mTCFieldResult = mfields.get('Policy_Number__c').getDescribe();
                    missingFieldsList.add(mTCFieldResult.getLabel()); 
                }
                //Code Ends Here
                if (!missingFieldsList.isEmpty()) {
                    String missingFields = String.join(missingFieldsList, ', ');
                    
                    customErrorMessage = EMPLOYEE_TOOLS_PREMIUM_FIELD_ERROR_LABEL + ' ' + missingFields;
                    throw new AuraHandledException(customErrorMessage);
                }
                
                //Calling another controller to generate the pdf.
                try {
                    GC_INS_RequestLetterController.getRequestPDFGenerateIdfromButton(String.valueOf(recordId), isFromButton);
                    customRecordMessage = QUOTE_DOCS_SUCCESS_LABEL;
                }
                
                //Handling process error
                catch (exception ex) {
                customErrorMessage = QUOTE_DOCS_ERROR_LABEL;
                throw new AuraHandledException(customErrorMessage);
                }
            }
        } catch (exception ex) {
            System.debug('error when trying to generate docs: ' + ex.getMessage());
            throw new AuraHandledException(customErrorMessage);
        }
    }

    //Method to send the generated document to docusign US: 68965.
    @AuraEnabled
    public static void validateQuote(Id recordId) {
    Id contentVersionId;
    Set<Id> docIds = new Set<Id>();
    String errorMessage = '';
    Id santizedRecordId = String.escapeSingleQuotes(recordId);
    GC_INS_CreateProspects.InsUserInfo currUser = GC_INS_CreateProspects.getUserInfo();
    Boolean isInternal = currUser.isInternalUser;
    try {
        if ( !isInternal) {
        throw new AuraHandledException('Access denied');
        }
        list<sobject> reqRecs = AccessControllUtil.AccessCheck(santizedRecordId);
        if (reqRecs.size() == 0) {
            throw new AuraHandledException('Access denied');
        }
        Request__c reqRecord = [SELECT Id, LastModifiedDate FROM Request__c WHERE Id = :reqRecs[0].Id with USER_MODE];  
        List<Asset__c> relatedAssets = [SELECT Id, LastModifiedDate FROM Asset__c WHERE Request_Name__c = :reqRecs[0].Id WITH USER_MODE];          
        GC_INS_Callout_Mapping__mdt  MX_DocuSignSettings =[ Select Id,CallOut__c,Error_Queue_Name__c,Functionality_Name__c,CaseSubject__c 
                            from GC_INS_Callout_Mapping__mdt  where CallOut__c =:InsXDocusign];
        system.debug('reqRecord:::'+reqRecord);    
        system.debug('relatedAssets:::'+relatedAssets);
        List<contentDocumentLink> cdl = [SELECT id,ContentDocumentId,ContentDocument.LastModifiedDate from contentDocumentLink where LinkedEntityId =:reqRecord.Id WITH USER_MODE];
        for (ContentDocumentLink link : cdl) {
            docIds.add(link.ContentDocumentId);
        }
        system.debug('docIds:::'+docIds);
        String titlePattern = System.Label.GC_INS_PDQuotePackage;
        List<ContentVersion> versions = [SELECT Id, Title, LastModifiedDate FROM ContentVersion WHERE ContentDocumentId IN :docIds AND Title =:titlePattern WITH USER_MODE ORDER BY LastModifiedDate DESC LIMIT 1];
        ContentVersion latestVersion;
        system.debug('versions:::'+versions);
         //Check if the docs are generated before sending it to Docusign
        if (versions.isEmpty()) {
            errorMessage = NO_QUOTE_DOCUSIGN_ERROR_LABEL;
        } 
         //Check if the docs are generated with latest version
        else  {
            latestVersion = versions[0];
            contentVersionId = latestVersion.Id;
            Boolean assetIsModified = false;
            for(Asset__c a : relatedAssets){
                if (a.LastModifiedDate > latestVersion.LastModifiedDate) {
                    assetIsModified = true;
                    break;
                }
            }
            if(assetIsModified){
                errorMessage = LASTMODIFIED_QUOTE_ASSET_ERROR_LABEL;
            }else if(reqRecord.LastModifiedDate > latestVersion.LastModifiedDate){
                errorMessage = LASTMODIFIED_QUOTE_ERROR_LABEL;
            }
        }
        //Displaying error for the above when the criteria met
        if (!String.isBlank(errorMessage)) {
            system.debug('errorMessage:::'+errorMessage);
            throw new AuraHandledException(errorMessage);
        }
        //Call Docusign if no error occurs
        try {
        GC_INS_MW_DocuSignWrapper.submitDocuSign(recordId,contentVersionId,MX_DocuSignSettings);
        customRecordMessage = DOCUSIGN_SUCCESS_LABEL;
        }
        catch (exception ex) {
                errorMessage = QUOTE_DOCS_ERROR_LABEL;
                throw new AuraHandledException(customErrorMessage);
        }
    }
    catch (exception ex) {
        System.debug('error when trying to generate docs: ' + ex.getMessage());
            throw new AuraHandledException(errorMessage);
    }
  }  
}