/**
 * OCR_Email_Extraction_Test
 * Test coverage for the Email-to-Case auto-extraction pipeline:
 * - OCR_Case_Trigger_Handler (record type filtering, Queueable enqueue)
 * - OCR_Email_Extraction_Queueable (extraction, duplicate prevention, error handling)
 */
@IsTest
private class OCR_Email_Extraction_Test {

    // ── Test data setup ─────────────────────────────────────────────────

    @TestSetup
    static void setupTestData() {
        Id recordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName()
            .get('OCA_Paper_App_Processing')?.getRecordTypeId();

        Case testCase = new Case(
            Subject = 'Test Email OCR Auto-Extraction',
            Origin = 'Email'
        );
        if (recordTypeId != null) {
            testCase.RecordTypeId = recordTypeId;
        }
        insert testCase;

        // Attach a fake document (simulates an email attachment)
        ContentVersion cv = new ContentVersion(
            Title = 'Test_Email_Attachment',
            PathOnClient = 'Test_Email_Attachment.pdf',
            VersionData = Blob.valueOf('fake pdf content'),
            IsMajorVersion = true
        );
        insert cv;

        Id contentDocumentId = [
            SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id
        ].ContentDocumentId;

        ContentDocumentLink cdl = new ContentDocumentLink(
            LinkedEntityId = testCase.Id,
            ContentDocumentId = contentDocumentId,
            ShareType = 'V'
        );
        insert cdl;
    }

    // ── Helpers ─────────────────────────────────────────────────────────

    private static Case getTestCase() {
        return [SELECT Id, RecordTypeId FROM Case WHERE Subject = 'Test Email OCR Auto-Extraction' LIMIT 1];
    }

    private static List<AppIntake_OCR_Helper.ExtractionResult> getValidExtractionResults() {
        return new List<AppIntake_OCR_Helper.ExtractionResult>{
            new AppIntake_OCR_Helper.ExtractionResult('Applicant_First_Name', 'John', 95.0, 1, '{}'),
            new AppIntake_OCR_Helper.ExtractionResult('Applicant_Last_Name', 'Doe', 92.0, 1, '{}')
        };
    }

    // ── Test: trigger handler enqueues for matching record type ──────────

    @IsTest
    static void testHandler_EnqueuesForMatchingCase() {
        Id recordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName()
            .get('OCA_Paper_App_Processing')?.getRecordTypeId();
        if (recordTypeId == null) {
            // Record type not in this org — skip
            return;
        }

        Case testCase = getTestCase();
        AppIntake_OCR_Helper.extractor = new AppIntake_OCR_Helper.MockExtractor(
            getValidExtractionResults()
        );

        Test.startTest();
        OCR_Case_Trigger_Handler handler = new OCR_Case_Trigger_Handler();
        handler.AfterInsert(new List<SObject>{ testCase });
        Test.stopTest();

        // Queueable should have run and created an Intake Application
        List<Intake_Application__c> apps = [
            SELECT Id, Status__c, Case__c
            FROM Intake_Application__c
            WHERE Case__c = :testCase.Id
        ];
        System.assertEquals(1, apps.size(), 'Should create one Intake Application');
        System.assertEquals(testCase.Id, apps[0].Case__c, 'Should be linked to the Case');
    }

    // ── Test: trigger handler ignores non-matching record type ──────────

    @IsTest
    static void testHandler_IgnoresNonMatchingCase() {
        Case genericCase = new Case(Subject = 'Generic Case', Origin = 'Phone');
        insert genericCase;

        Test.startTest();
        OCR_Case_Trigger_Handler handler = new OCR_Case_Trigger_Handler();
        handler.AfterInsert(new List<SObject>{ genericCase });
        Test.stopTest();

        List<Intake_Application__c> apps = [
            SELECT Id FROM Intake_Application__c WHERE Case__c = :genericCase.Id
        ];
        System.assertEquals(0, apps.size(), 'Should not process non-matching cases');
    }

    // ── Test: Queueable successful extraction ───────────────────────────

    @IsTest
    static void testQueueable_SuccessfulExtraction() {
        Case testCase = getTestCase();
        AppIntake_OCR_Helper.extractor = new AppIntake_OCR_Helper.MockExtractor(
            getValidExtractionResults()
        );

        Test.startTest();
        new OCR_Email_Extraction_Queueable(testCase.Id).execute(null);
        Test.stopTest();

        List<Intake_Application__c> apps = [
            SELECT Id, Status__c, Case__c
            FROM Intake_Application__c
            WHERE Case__c = :testCase.Id
        ];
        System.assertEquals(1, apps.size(), 'Should create Intake Application');
        System.assertEquals(testCase.Id, apps[0].Case__c, 'Should be linked to the Case');

        List<Intake_Application_Field__c> fields = [
            SELECT Id FROM Intake_Application_Field__c
            WHERE Intake_Application__c = :apps[0].Id
        ];
        System.assertEquals(2, fields.size(), 'Should create extraction field records');
    }

    // ── Test: Queueable duplicate prevention ────────────────────────────

    @IsTest
    static void testQueueable_SkipsDuplicate() {
        Case testCase = getTestCase();
        AppIntake_OCR_Helper.extractor = new AppIntake_OCR_Helper.MockExtractor(
            getValidExtractionResults()
        );

        // Pre-create an application (simulates manual button click)
        Intake_Application__c existingApp = new Intake_Application__c(
            Case__c = testCase.Id,
            Status__c = 'OCR Processing'
        );
        insert existingApp;

        Test.startTest();
        new OCR_Email_Extraction_Queueable(testCase.Id).execute(null);
        Test.stopTest();

        List<Intake_Application__c> apps = [
            SELECT Id FROM Intake_Application__c WHERE Case__c = :testCase.Id
        ];
        System.assertEquals(1, apps.size(), 'Should not create duplicate Intake Application');
    }

    // ── Test: Queueable error handling (no attachment) ──────────────────

    @IsTest
    static void testQueueable_NoAttachmentCreatesErrorRecord() {
        Case emptyCase = new Case(Subject = 'Empty Email Case', Origin = 'Email');
        insert emptyCase;

        Test.startTest();
        new OCR_Email_Extraction_Queueable(emptyCase.Id).execute(null);
        Test.stopTest();

        List<Intake_Application__c> apps = [
            SELECT Id, Status__c, Rejection_Reason__c
            FROM Intake_Application__c
            WHERE Case__c = :emptyCase.Id
        ];
        System.assertEquals(1, apps.size(), 'Should create error application record');
        System.assertEquals('OCR Error', apps[0].Status__c, 'Status should be OCR Error');
        System.assert(
            apps[0].Rejection_Reason__c.contains('No documents'),
            'Rejection reason should mention no documents: ' + apps[0].Rejection_Reason__c
        );
    }
}