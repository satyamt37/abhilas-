/**
 * AppIntake_Review_LWC_Controller
 * LWC controller for the Application Review UI.
 * Provides methods for fetching application data, inline editing,
 * field verification, re-validation, and approval submission.
 */
public with sharing class AppIntake_Review_LWC_Controller {

    /**
     * Info about a single attached document for the multi-doc preview tabs.
     */
    public class DocumentInfo {
        @AuraEnabled public Integer docNumber;
        @AuraEnabled public String title;
        @AuraEnabled public String fileExtension;
        @AuraEnabled public String contentVersionId;
        @AuraEnabled public String downloadUrl;
        @AuraEnabled public String previewUrl;
    }

    /**
     * Wrapper for returning application + child fields to the LWC.
     */
    public class ApplicationWrapper {
        @AuraEnabled public Intake_Application__c application;
        @AuraEnabled public List<Intake_Application_Field__c> fields;
        @AuraEnabled public String sourceDocumentUrl;
        @AuraEnabled public String previewUrl;
        @AuraEnabled public String fileExtension;
        @AuraEnabled public String contentVersionId;
        @AuraEnabled public Integer totalDocPages;
        @AuraEnabled public List<DocumentInfo> documents;

        public ApplicationWrapper(Intake_Application__c app, List<Intake_Application_Field__c> fields) {
            this.application = app;
            this.fields = fields;
            this.documents = new List<DocumentInfo>();

            if (String.isNotBlank(app.Source_Document_Id__c)) {
                this.sourceDocumentUrl = '/sfc/servlet.shepherd/document/download/' + app.Source_Document_Id__c;
                // Query latest ContentVersion for preview rendition and file type
                List<ContentVersion> versions = [
                    SELECT Id, FileExtension
                    FROM ContentVersion
                    WHERE ContentDocumentId = :app.Source_Document_Id__c
                    AND IsLatest = true
                    LIMIT 1
                ];
                if (!versions.isEmpty()) {
                    ContentVersion cv = versions[0];
                    this.contentVersionId = cv.Id;
                    this.fileExtension = cv.FileExtension != null ? cv.FileExtension.toLowerCase() : '';
                    this.previewUrl = '/sfc/servlet.shepherd/version/renditionDownload'
                        + '?rendition=THUMB720BY480'
                        + '&versionId=' + cv.Id
                        + '&operationContext=CHATTER';
                }
            }
            // Parse page count from Document AI response metadata
            this.totalDocPages = parseDocPageCount(app.OCR_Raw_Response__c);

            // Build multi-document list from Case attachments
            if (app.Case__c != null) {
                buildDocumentList(app.Case__c);
            }
        }

        private void buildDocumentList(Id caseId) {
            // First try CDLs directly on the Case
            List<ContentDocumentLink> cdls = [
                SELECT ContentDocumentId, ContentDocument.Title,
                       ContentDocument.LatestPublishedVersionId,
                       ContentDocument.FileExtension
                FROM ContentDocumentLink
                WHERE LinkedEntityId = :caseId
                ORDER BY ContentDocument.CreatedDate ASC
            ];

            // If nothing on the Case, check EmailMessages (files arrive as email attachments)
            if (cdls.isEmpty()) {
                List<EmailMessage> emails = [
                    SELECT Id FROM EmailMessage WHERE ParentId = :caseId ORDER BY CreatedDate ASC
                ];
                if (!emails.isEmpty()) {
                    Set<Id> emailIds = new Set<Id>();
                    for (EmailMessage em : emails) {
                        emailIds.add(em.Id);
                    }
                    cdls = [
                        SELECT ContentDocumentId, ContentDocument.Title,
                               ContentDocument.LatestPublishedVersionId,
                               ContentDocument.FileExtension
                        FROM ContentDocumentLink
                        WHERE LinkedEntityId IN :emailIds
                        ORDER BY ContentDocument.CreatedDate ASC
                    ];
                }
            }

            Integer docNum = 1;
            for (ContentDocumentLink cdl : cdls) {
                DocumentInfo di = new DocumentInfo();
                di.docNumber = docNum;
                di.title = cdl.ContentDocument.Title;
                String ext = cdl.ContentDocument.FileExtension;
                di.fileExtension = ext != null ? ext.toLowerCase() : '';
                di.contentVersionId = cdl.ContentDocument.LatestPublishedVersionId;
                di.downloadUrl = '/sfc/servlet.shepherd/document/download/' + cdl.ContentDocumentId;
                di.previewUrl = '/sfc/servlet.shepherd/version/renditionDownload'
                    + '?rendition=THUMB720BY480'
                    + '&versionId=' + cdl.ContentDocument.LatestPublishedVersionId
                    + '&operationContext=CHATTER';
                this.documents.add(di);
                docNum++;
            }

            // If no CDLs found on Case but we have Source_Document_Id, create a single entry
            if (this.documents.isEmpty() && String.isNotBlank(this.contentVersionId)) {
                DocumentInfo di = new DocumentInfo();
                di.docNumber = 1;
                di.title = 'Source Document';
                di.fileExtension = this.fileExtension;
                di.contentVersionId = this.contentVersionId;
                di.downloadUrl = this.sourceDocumentUrl;
                di.previewUrl = this.previewUrl;
                this.documents.add(di);
            }
        }
    }

    private static Integer parseDocPageCount(String rawResponse) {
        if (String.isBlank(rawResponse)) {
            return 1;
        }
        try {
            Map<String, Object> root = (Map<String, Object>) JSON.deserializeUntyped(rawResponse);
            List<Object> dataList = (List<Object>) root.get('data');
            if (dataList != null && !dataList.isEmpty()) {
                Map<String, Object> firstItem = (Map<String, Object>) dataList[0];
                Object metaObj = firstItem.get('metadata');
                if (metaObj instanceof Map<String, Object>) {
                    Map<String, Object> metadata = (Map<String, Object>) metaObj;
                    if (metadata.containsKey('filePages')) {
                        Integer pages = Integer.valueOf(String.valueOf(metadata.get('filePages')));
                        return pages != null && pages > 0 ? pages : 1;
                    }
                }
            }
        } catch (Exception e) {
            // JSON truncated or malformed — default to 1
        }
        return 1;
    }

    /**
     * Returns the Intake_Application__c record with all child field records.
     */
    @AuraEnabled(cacheable=true)
    public static ApplicationWrapper getApplicationWithFields(String applicationId) {
        Intake_Application__c app = [
            SELECT Id, Name, Status__c, OCR_Confidence_Score__c,
                   Submission_Count__c, Rejection_Reason__c,
                   Source_Document_Id__c, Case__c, CreatedDate,
                   OCR_Raw_Response__c
            FROM Intake_Application__c
            WHERE Id = :applicationId
            LIMIT 1
        ];

        List<Intake_Application_Field__c> fields = [
            SELECT Id, Field_Name__c, Field_Value__c, Original_Value__c,
                   Confidence_Score__c, Manually_Verified__c,
                   Source_Page_Number__c, Bounding_Box_JSON__c,
                   Source_Document_Number__c
            FROM Intake_Application_Field__c
            WHERE Intake_Application__c = :applicationId
            ORDER BY Source_Document_Number__c ASC NULLS LAST, Field_Name__c ASC
        ];

        return new ApplicationWrapper(app, fields);
    }

    /**
     * Updates the value of a single extracted field (inline edit).
     */
    @AuraEnabled
    public static void updateFieldValue(String fieldId, String newValue) {
        if (!Schema.sObjectType.Intake_Application_Field__c.isUpdateable()) {
            throw new AuraHandledException('Insufficient permissions to update field records.');
        }
        Intake_Application_Field__c field = new Intake_Application_Field__c(
            Id = Id.valueOf(fieldId),
            Field_Value__c = newValue
        );
        update field;
    }

    /**
     * Toggles the Manually_Verified__c checkbox on a field.
     */
    @AuraEnabled
    public static void markFieldVerified(String fieldId, Boolean verified) {
        if (!Schema.sObjectType.Intake_Application_Field__c.isUpdateable()) {
            throw new AuraHandledException('Insufficient permissions to update field records.');
        }
        Intake_Application_Field__c field = new Intake_Application_Field__c(
            Id = Id.valueOf(fieldId),
            Manually_Verified__c = verified
        );
        update field;
    }

    /**
     * Re-runs the validation engine after manual edits.
     * Returns the validation result so the UI can display violations.
     */
    @AuraEnabled
    public static AppIntake_Validation_Helper.ValidationResult revalidateApplication(String applicationId) {
        try {
            return AppIntake_Validation_Helper.validateApplication(Id.valueOf(applicationId));
        } catch (Exception e) {
            throw new AuraHandledException('Re-validation failed: ' + e.getMessage());
        }
    }

    /**
     * Submits the application for manual approval.
     * Only allowed when Status = 'Ready for Review'.
     */
    @AuraEnabled
    public static void submitForApproval(String applicationId) {
        Intake_Application__c app = [
            SELECT Id, Status__c
            FROM Intake_Application__c
            WHERE Id = :applicationId
            LIMIT 1
        ];

        if (app.Status__c != 'Ready for Review') {
            String msg = 'Application must be in "Ready for Review" status to submit for approval. Current status: ' + app.Status__c;
            AuraHandledException ex = new AuraHandledException(msg);
            ex.setMessage(msg);
            throw ex;
        }

        Approval.ProcessSubmitRequest req = new Approval.ProcessSubmitRequest();
        req.setObjectId(app.Id);
        req.setComments('Submitted via Application Review UI.');
        req.setSkipEntryCriteria(false);

        try {
            Approval.ProcessResult result = Approval.process(req);

            if (!result.isSuccess()) {
                List<String> errors = new List<String>();
                for (Database.Error err : result.getErrors()) {
                    errors.add(err.getMessage());
                }
                String errMsg = 'Approval submission failed: ' + String.join(errors, '; ');
                AuraHandledException aex = new AuraHandledException(errMsg);
                aex.setMessage(errMsg);
                throw aex;
            }
        } catch (DmlException dmlEx) {
            String errMsg = 'Approval submission failed: ' + dmlEx.getMessage();
            AuraHandledException aex = new AuraHandledException(errMsg);
            aex.setMessage(errMsg);
            throw aex;
        }

        // Update status
        if (!Schema.sObjectType.Intake_Application__c.isUpdateable()) {
            throw new AuraHandledException('Insufficient permissions to update application record.');
        }
        app.Status__c = 'In Approval';
        update app;
    }

    /**
     * Saves approval checklist values (CBR, BBR, IDV, Retail Init)
     * on the Intake_Application__c record before submission.
     */
    @AuraEnabled
    public static void saveApprovalChecklist(String applicationId, Boolean cbrApproved,
                                              Boolean bbrApproved, Boolean idvApproved,
                                              Boolean retailInitApproved) {
        if (!Schema.sObjectType.Intake_Application__c.isUpdateable()) {
            throw new AuraHandledException('Insufficient permissions to update application record.');
        }
        Intake_Application__c app = new Intake_Application__c(
            Id = Id.valueOf(applicationId),
            CBR_Approved__c = cbrApproved,
            BBR_Approved__c = bbrApproved,
            IDV_Approved__c = idvApproved,
            Retail_Init_Approved__c = retailInitApproved
        );
        update app;
    }
}