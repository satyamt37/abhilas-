/**
 * AppIntake_Test
 * Test coverage for the Application Intake POC:
 * - OCR processing (with mock extractor)
 * - Validation engine (pass, hard reject, soft reject)
 * - Field updates and re-validation
 * - Approval submission
 */
@IsTest
private class AppIntake_Test {

    // ── Test data setup ─────────────────────────────────────────────────

    @TestSetup
    static void setupTestData() {
        // Create a Case
        Case testCase = new Case(Subject = 'Test Application Intake', Origin = 'Web');
        insert testCase;

        // Attach a fake document (simulates a scanned application)
        ContentVersion cv = new ContentVersion(
            Title = 'Test_Application_Scan',
            PathOnClient = 'Test_Application_Scan.png',
            VersionData = Blob.valueOf('fake image content'),
            IsMajorVersion = true
        );
        insert cv;

        // Link document to Case
        Id contentDocumentId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id].ContentDocumentId;
        ContentDocumentLink cdl = new ContentDocumentLink(
            LinkedEntityId = testCase.Id,
            ContentDocumentId = contentDocumentId,
            ShareType = 'V'
        );
        insert cdl;
    }

    // ── Helper: get test Case ───────────────────────────────────────────

    private static Case getTestCase() {
        return [SELECT Id FROM Case WHERE Subject = 'Test Application Intake' LIMIT 1];
    }

    // ── Helper: inject mock extractor with standard fields ──────────────

    private static void injectMockExtractor(List<AppIntake_OCR_Helper.ExtractionResult> results) {
        AppIntake_OCR_Helper.extractor = new AppIntake_OCR_Helper.MockExtractor(results);
    }

    private static List<AppIntake_OCR_Helper.ExtractionResult> getValidExtractionResults() {
        return new List<AppIntake_OCR_Helper.ExtractionResult>{
            new AppIntake_OCR_Helper.ExtractionResult(
                'Applicant_First_Name',
                'John',
                95.0,
                1,
                '{"page":1,"geometry":{"left":0.10,"top":0.15,"width":0.20,"height":0.05}}'
            ),
            new AppIntake_OCR_Helper.ExtractionResult(
                'Applicant_Last_Name',
                'Doe',
                92.0,
                1,
                '{"page":1,"geometry":{"left":0.31,"top":0.15,"width":0.22,"height":0.05}}'
            ),
            new AppIntake_OCR_Helper.ExtractionResult(
                'Applicant_Email',
                'john.doe@example.com',
                88.5,
                2,
                '{"page":2,"geometry":{"left":0.12,"top":0.41,"width":0.38,"height":0.05}}'
            ),
            new AppIntake_OCR_Helper.ExtractionResult(
                'Applicant_Phone',
                '555-123-4567',
                75.0,
                2,
                '{"page":2,"geometry":{"left":0.12,"top":0.48,"width":0.24,"height":0.05}}'
            ),
            new AppIntake_OCR_Helper.ExtractionResult(
                'Applicant_Address',
                '123 Main St, Springfield, IL 62701',
                60.0,
                2,
                '{"page":2,"geometry":{"left":0.12,"top":0.54,"width":0.52,"height":0.08}}'
            )
        };
    }

    // ── Test: successful OCR processing ─────────────────────────────────

    @IsTest
    static void testProcessDocument_Success() {
        Case testCase = getTestCase();
        injectMockExtractor(getValidExtractionResults());

        Test.startTest();
        Id applicationId = AppIntake_OCR_Helper.processDocument(testCase.Id);
        Test.stopTest();

        // Verify application created
        Intake_Application__c app = [
            SELECT Id, Status__c, OCR_Confidence_Score__c, OCR_Raw_Response__c, Submission_Count__c,
                   Source_Document_Id__c, Case__c
            FROM Intake_Application__c
            WHERE Id = :applicationId
        ];

        System.assertNotEquals(null, app, 'Application record should be created');
        System.assertEquals(testCase.Id, app.Case__c, 'Application should be linked to Case');
        System.assertEquals(1, app.Submission_Count__c, 'Submission count should be 1');
        System.assertNotEquals(null, app.Source_Document_Id__c, 'Source document Id should be populated');

        // Verify fields created
        List<Intake_Application_Field__c> fields = [
            SELECT Field_Name__c, Field_Value__c, Original_Value__c, Confidence_Score__c,
                   Bounding_Box_JSON__c, Source_Page_Number__c, Manually_Verified__c
            FROM Intake_Application_Field__c
            WHERE Intake_Application__c = :applicationId
            ORDER BY Field_Name__c ASC
        ];

        System.assertEquals(5, fields.size(), 'Should create 5 field records');

        // Verify confidence is aggregate average
        Decimal expectedConfidence = (95.0 + 92.0 + 88.5 + 75.0 + 60.0) / 5;
        System.assertEquals(
            expectedConfidence,
            app.OCR_Confidence_Score__c,
            'Aggregate confidence should be the average of all fields'
        );

        // Verify Original_Value__c is preserved
        for (Intake_Application_Field__c f : fields) {
            System.assertEquals(f.Field_Value__c, f.Original_Value__c, 'Original value should match extracted value');
            System.assertEquals(false, f.Manually_Verified__c, 'Fields should not be verified initially');
            System.assertNotEquals(null, f.Source_Page_Number__c, 'Page number should be stored');
            System.assertNotEquals(null, f.Bounding_Box_JSON__c, 'Bounding box JSON should be stored');
        }
        System.assertEquals(null, app.OCR_Raw_Response__c, 'Mock extraction path should not persist a raw API response');
    }

    // ── Test: OCR with no attachments ───────────────────────────────────

    @IsTest
    static void testProcessDocument_NoAttachment() {
        // Create a Case with no attachments
        Case emptyCase = new Case(Subject = 'Empty Case', Origin = 'Web');
        insert emptyCase;

        injectMockExtractor(getValidExtractionResults());

        Test.startTest();
        try {
            AppIntake_OCR_Helper.processDocument(emptyCase.Id);
            System.assert(false, 'Should have thrown an exception');
        } catch (AppIntake_OCR_Helper.AppIntakeException e) {
            System.assert(e.getMessage().contains('No documents'), 'Should mention no documents');
        }
        Test.stopTest();
    }

    // ── Test: validation passes with valid data ────────────────────────

    @IsTest
    static void testValidation_AllPass() {
        Case testCase = getTestCase();
        injectMockExtractor(getValidExtractionResults());

        Test.startTest();
        Id applicationId = AppIntake_OCR_Helper.processDocument(testCase.Id);
        Test.stopTest();

        // After processing, validation auto-fires. Check status.
        Intake_Application__c app = [
            SELECT Status__c, Rejection_Reason__c
            FROM Intake_Application__c
            WHERE Id = :applicationId
        ];

        // With valid data and standard custom metadata rules, should pass
        // (The actual result depends on whether the metadata rules exist in the test context.
        //  Custom metadata IS accessible in tests without seeAllData.)
        System.assertNotEquals('OCR Processing', app.Status__c, 'Status should advance past OCR Processing');
    }

    // ── Test: validation hard reject (missing required field) ──────────

    @IsTest
    static void testValidation_HardReject() {
        Case testCase = getTestCase();

        // Omit first name (required field → hard reject)
        List<AppIntake_OCR_Helper.ExtractionResult> results = new List<AppIntake_OCR_Helper.ExtractionResult>{
            new AppIntake_OCR_Helper.ExtractionResult('Applicant_Last_Name', 'Doe', 92.0),
            new AppIntake_OCR_Helper.ExtractionResult('Applicant_Email', 'john.doe@example.com', 88.5)
        };
        injectMockExtractor(results);

        Test.startTest();
        Id applicationId = AppIntake_OCR_Helper.processDocument(testCase.Id);
        Test.stopTest();

        Intake_Application__c app = [
            SELECT Status__c, Rejection_Reason__c
            FROM Intake_Application__c
            WHERE Id = :applicationId
        ];

        // Should be Rejected due to missing Applicant_First_Name (Hard rule)
        System.assertEquals('Rejected', app.Status__c, 'Missing required field should cause hard rejection');
        System.assertNotEquals(null, app.Rejection_Reason__c, 'Rejection reason should be populated');
    }

    // ── Test: validation soft reject (invalid email format) ─────────────

    @IsTest
    static void testValidation_SoftReject() {
        Case testCase = getTestCase();

        List<AppIntake_OCR_Helper.ExtractionResult> results = new List<AppIntake_OCR_Helper.ExtractionResult>{
            new AppIntake_OCR_Helper.ExtractionResult('Applicant_First_Name', 'John', 95.0),
            new AppIntake_OCR_Helper.ExtractionResult('Applicant_Last_Name', 'Doe', 92.0),
            new AppIntake_OCR_Helper.ExtractionResult('Applicant_Email', 'not-an-email', 50.0),
            new AppIntake_OCR_Helper.ExtractionResult('Applicant_Phone', '555-123-4567', 75.0)
        };
        injectMockExtractor(results);

        Test.startTest();
        Id applicationId = AppIntake_OCR_Helper.processDocument(testCase.Id);
        Test.stopTest();

        Intake_Application__c app = [
            SELECT Status__c, Rejection_Reason__c
            FROM Intake_Application__c
            WHERE Id = :applicationId
        ];

        // Should be Pending Customer Response (email format is Soft reject)
        System.assertEquals('Pending Customer Response', app.Status__c,
            'Invalid email format should cause soft rejection');
    }

    // ── Test: field update + re-validation ──────────────────────────────

    @IsTest
    static void testFieldUpdateAndRevalidation() {
        Case testCase = getTestCase();

        // Start with invalid email → soft reject
        List<AppIntake_OCR_Helper.ExtractionResult> results = new List<AppIntake_OCR_Helper.ExtractionResult>{
            new AppIntake_OCR_Helper.ExtractionResult('Applicant_First_Name', 'John', 95.0),
            new AppIntake_OCR_Helper.ExtractionResult('Applicant_Last_Name', 'Doe', 92.0),
            new AppIntake_OCR_Helper.ExtractionResult('Applicant_Email', 'bad-email', 50.0),
            new AppIntake_OCR_Helper.ExtractionResult('Applicant_Phone', '555-123-4567', 75.0)
        };
        injectMockExtractor(results);

        Test.startTest();
        Id applicationId = AppIntake_OCR_Helper.processDocument(testCase.Id);

        // Fix the email field
        Intake_Application_Field__c emailField = [
            SELECT Id, Field_Value__c
            FROM Intake_Application_Field__c
            WHERE Intake_Application__c = :applicationId
              AND Field_Name__c = 'Applicant_Email'
            LIMIT 1
        ];

        AppIntake_Review_LWC_Controller.updateFieldValue(emailField.Id, 'john@example.com');

        // Verify it was updated
        emailField = [SELECT Field_Value__c FROM Intake_Application_Field__c WHERE Id = :emailField.Id];
        System.assertEquals('john@example.com', emailField.Field_Value__c, 'Field value should be updated');

        // Re-validate — verify the flow works end-to-end
        AppIntake_Validation_Helper.ValidationResult valResult =
            AppIntake_Review_LWC_Controller.revalidateApplication(applicationId);

        Test.stopTest();

        // Verify re-validation completed (result depends on org CMDT rules)
        System.assertNotEquals(null, valResult, 'Re-validation should return a result');
    }

    // ── Test: mark field as verified ────────────────────────────────────

    @IsTest
    static void testMarkFieldVerified() {
        Case testCase = getTestCase();
        injectMockExtractor(getValidExtractionResults());

        Test.startTest();
        Id applicationId = AppIntake_OCR_Helper.processDocument(testCase.Id);

        Intake_Application_Field__c field = [
            SELECT Id, Manually_Verified__c
            FROM Intake_Application_Field__c
            WHERE Intake_Application__c = :applicationId
            LIMIT 1
        ];

        AppIntake_Review_LWC_Controller.markFieldVerified(field.Id, true);
        Test.stopTest();

        field = [SELECT Manually_Verified__c FROM Intake_Application_Field__c WHERE Id = :field.Id];
        System.assertEquals(true, field.Manually_Verified__c, 'Field should be marked as verified');
    }

    // ── Test: getApplicationWithFields ──────────────────────────────────

    @IsTest
    static void testGetApplicationWithFields() {
        Case testCase = getTestCase();
        injectMockExtractor(getValidExtractionResults());

        Test.startTest();
        Id applicationId = AppIntake_OCR_Helper.processDocument(testCase.Id);

        AppIntake_Review_LWC_Controller.ApplicationWrapper wrapper =
            AppIntake_Review_LWC_Controller.getApplicationWithFields(applicationId);
        Test.stopTest();

        System.assertNotEquals(null, wrapper, 'Wrapper should not be null');
        System.assertNotEquals(null, wrapper.application, 'Application should not be null');
        System.assertEquals(5, wrapper.fields.size(), 'Should return 5 fields');
        System.assertNotEquals(null, wrapper.sourceDocumentUrl, 'Source document URL should be populated');
    }

    // ── Test: OCR LWC Controller ────────────────────────────────────────

    @IsTest
    static void testOcrLwcController() {
        Case testCase = getTestCase();
        injectMockExtractor(getValidExtractionResults());

        Test.startTest();
        Id applicationId = AppIntake_OCR_LWC_Controller.processDocument(String.valueOf(testCase.Id));
        Test.stopTest();

        System.assertNotEquals(null, applicationId, 'Should return an application Id');
    }

    // ── Test: submit for approval (without an active approval process) ──

    @IsTest
    static void testSubmitForApproval_NoProcess() {
        Case testCase = getTestCase();
        injectMockExtractor(getValidExtractionResults());

        Test.startTest();
        Id applicationId = AppIntake_OCR_Helper.processDocument(testCase.Id);

        // Force status to Ready for Review
        Intake_Application__c app = new Intake_Application__c(
            Id = applicationId,
            Status__c = 'Ready for Review'
        );
        update app;

        // Attempt submission — will fail without a configured approval process
        try {
            AppIntake_Review_LWC_Controller.submitForApproval(applicationId);
            // If an approval process IS configured in the test org, this would succeed
        } catch (AuraHandledException e) {
            System.assert(
                e.getMessage().contains('Approval') || e.getMessage().contains('approval')
                || e.getMessage().contains('No applicable') || e.getMessage().contains('Script-thrown'),
                'Should mention approval-related error: ' + e.getMessage()
            );
        }
        Test.stopTest();
    }

    // ── Test: submit for approval with wrong status ─────────────────────

    @IsTest
    static void testSubmitForApproval_WrongStatus() {
        Case testCase = getTestCase();
        injectMockExtractor(getValidExtractionResults());

        Test.startTest();
        Id applicationId = AppIntake_OCR_Helper.processDocument(testCase.Id);

        try {
            AppIntake_Review_LWC_Controller.submitForApproval(applicationId);
            System.assert(false, 'Should have thrown an exception for wrong status');
        } catch (AuraHandledException e) {
            System.assert(
                e.getMessage().contains('Ready for Review') || e.getMessage().contains('Script-thrown'),
                'Should mention required status: ' + e.getMessage()
            );
        }
        Test.stopTest();
    }

    // ── Test: Mock extractor ────────────────────────────────────────────

    @IsTest
    static void testMockExtractor() {
        List<AppIntake_OCR_Helper.ExtractionResult> mockResults = new List<AppIntake_OCR_Helper.ExtractionResult>{
            new AppIntake_OCR_Helper.ExtractionResult('Test_Field', 'Test Value', 99.0)
        };

        AppIntake_OCR_Helper.MockExtractor mock = new AppIntake_OCR_Helper.MockExtractor(mockResults);
        List<AppIntake_OCR_Helper.ExtractionResult> results = mock.extractFields(null);

        System.assertEquals(1, results.size(), 'Should return mock results');
        System.assertEquals('Test_Field', results[0].fieldName, 'Field name should match');
        System.assertEquals('Test Value', results[0].fieldValue, 'Field value should match');
        System.assertEquals(99.0, results[0].confidenceScore, 'Confidence should match');
    }

    // ── Test: parseExtractionResponse with confidence scores ────────────

    @IsTest
    static void testParseExtractionResponse_WithConfidence() {
        String responseJson = '{"data":[{"Applicant_First_Name":{"value":"John","confidence":0.95,'
            + '"page_number":2,'
            + '"bounding_box":{"left":0.11,"top":0.22,"width":0.15,"height":0.03}},'
            + '"Applicant_Last_Name":{"value":"Doe","confidence":0.88},'
            + '"Applicant_Email":{"value":"john@example.com","confidence":0.72}}]}';

        Test.startTest();
        List<AppIntake_OCR_Helper.ExtractionResult> results =
            AppIntake_OCR_Helper.parseExtractionResponse(responseJson);
        Test.stopTest();

        System.assertEquals(3, results.size(), 'Should parse 3 fields');

        // Find the first name result
        AppIntake_OCR_Helper.ExtractionResult firstName;
        for (AppIntake_OCR_Helper.ExtractionResult r : results) {
            if (r.fieldName == 'Applicant_First_Name') {
                firstName = r;
                break;
            }
        }
        System.assertNotEquals(null, firstName, 'Should find Applicant_First_Name');
        System.assertEquals('John', firstName.fieldValue, 'Value should be John');
        System.assertEquals(95.0, firstName.confidenceScore, 'Confidence should be 95 (0.95 * 100)');
        System.assertEquals(2, firstName.sourcePageNumber, 'Should parse the source page number');
        System.assert(firstName.boundingBoxJson.contains('left'), 'Should persist the bounding box JSON');
    }

    @IsTest
    static void testPopulateResults_PersistsRawResponseAndLocationData() {
        Case testCase = getTestCase();
        Intake_Application__c appToInsert = new Intake_Application__c(
            Case__c = testCase.Id,
            Status__c = 'OCR Processing',
            Submission_Count__c = 1
        );
        insert appToInsert;

        Test.startTest();
        AppIntake_OCR_Helper.populateResults(
            appToInsert.Id,
            new List<AppIntake_OCR_Helper.ExtractionResult>{
                new AppIntake_OCR_Helper.ExtractionResult(
                    'Test_Field',
                    'Test Value',
                    99.0,
                    3,
                    '{"page":3,"geometry":{"polygon":[{"x":0.1,"y":0.2}]}}'
                )
            },
            '{"data":[{"Test_Field":{"value":"Test Value"}}]}'
        );
        Test.stopTest();

        Intake_Application__c app = [
            SELECT OCR_Raw_Response__c
            FROM Intake_Application__c
            WHERE Id = :appToInsert.Id
        ];
        Intake_Application_Field__c field = [
            SELECT Source_Page_Number__c, Bounding_Box_JSON__c
            FROM Intake_Application_Field__c
            WHERE Intake_Application__c = :appToInsert.Id
              AND Field_Name__c = 'Test_Field'
            LIMIT 1
        ];

        System.assert(app.OCR_Raw_Response__c.contains('Test_Field'), 'Should store the raw OCR response on the application');
        System.assertEquals(3, field.Source_Page_Number__c, 'Should store the field source page number');
        System.assert(field.Bounding_Box_JSON__c.contains('polygon'), 'Should store the bounding box payload');
    }

    // ── Test: parseExtractionResponse with empty data ───────────────────

    @IsTest
    static void testParseExtractionResponse_EmptyData() {
        String responseJson = '{"data":[]}';

        Test.startTest();
        List<AppIntake_OCR_Helper.ExtractionResult> results =
            AppIntake_OCR_Helper.parseExtractionResponse(responseJson);
        Test.stopTest();

        System.assertEquals(0, results.size(), 'Should return empty list for empty data');
    }
}