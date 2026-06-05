/**
 * @description Unit tests for GC_DS_DocumentsController
 * Ensures positive, negative, and exception paths are covered with meaningful assertions.
 */
@IsTest
private class GC_DS_DocumentsControllerTest {

    /**
     * Simple HttpCalloutMock to return controllable payloads
     */
    private class SimpleMock implements HttpCalloutMock {
        private Integer statusCode;
        private String body;
        SimpleMock(Integer statusCode, String body) {
            this.statusCode = statusCode;
            this.body = body;
        }
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(statusCode);
            res.setBody(body);
            return res;
        }
    }

    @TestSetup
    static void setupData() {
        // Create minimal country config used by initWrapper()
        // Country_Code__c is matched to Contract__r.Source__c.substring(0,2)
        // We will use 'US' as prefix in Source__c
        TA_Country__c countryCfg = new TA_Country__c(
            Name = 'United States',
            Country_Code__c = 'US'
        );
        insert countryCfg;

        // Create an Account required to create a Contract__c if needed
        Account acc = new Account(Name = 'Test Acc');
        insert acc;
        User testUser = GC_TestUtil.createUSUser(acc);
        // Create a Contract__c with Source__c starting with 'US'
        // Adjust field API names if different in your org
        Contract_c__c contract = new Contract_c__c(
            Name = 'CN-0001',
            Source__c = 'US-Source',
            Account__c = acc.Id
        );
        insert contract;
        insert new Contract_c__share(parentId = contract.Id, UserOrGroupId = testUser.Id, AccessLevel = 'Read');
        // Create the Contract_Document__c referenced by controller
        Contract_Document__c cdoc = new Contract_Document__c(
            Contract__c = contract.Id
        );
        insert cdoc;
        CP_TestData.addCountrySettingsForTests();
    }

    @IsTest
    static void test_getInitWrapper_success() {
        // Arrange
        Contract_Document__c cd = [SELECT Id FROM Contract_Document__c LIMIT 1];

        // Act
        Test.startTest();
        GC_DS_DocumentsController.initWrapper res = GC_DS_DocumentsController.getInitWrapper(cd.Id);
        Test.stopTest();

        // Assert
        System.assertNotEquals(null, res, 'initWrapper should not be null');
        System.assertEquals('United States', res.countryName, 'Country should map from TA_Country__c');
        System.assertEquals('CN-0001', res.contractName, 'Should return Contract name');
    }

    /*@IsTest
    static void test_getInitWrapper_nullId_throws() {
        try {
            Test.startTest();
            GC_DS_DocumentsController.getInitWrapper(null);
            Test.stopTest();
            System.assert(false, 'Expected AuraHandledException for null Id');
        } catch (AuraHandledException ahe) {
            System.assert(ahe.getMessage().contains('Record Id is required'), 'Should indicate missing Id');
        }
    }*/

    // Note: the SOQL uses LIMIT 1 WITH USER_MODE, but a direct query by Id returns either 1 row or exception.
    // We include a test where Id does not match any record to ensure controller bubbles meaningful message.
    /*@IsTest
    static void test_getInitWrapper_nonExistentId_throws() {
        //Id fakeId = (Id) 'a00' + String.valueOf(Crypto.getRandomInteger()).left(12); // fake 15/18 char will fail query, so we instead delete and try existing + expect QueryException
        // Because a direct query with WHERE Id = :nonexistent normally throws QueryException before null check,
        // assert the controller surfaces AuraHandledException via platform exception flow in our try/catch.
        try {
            Test.startTest();
            // Force using a valid Id type for Contract_Document__c but not existing by creating and deleting
            Contract_Document__c temp = new Contract_Document__c(Contract__c = [SELECT Id FROM Contract_c__c LIMIT 1].Id);
            insert temp;
            Id delId = temp.Id;
            delete temp;

            // Call with deleted Id - query by Id throws QueryException
            GC_DS_DocumentsController.getInitWrapper(delId);
            Test.stopTest();
            System.assert(false, 'Expected an exception for missing Contract_Document__c');
        } catch (Exception ex) {
            // Controller does not catch the SOQL exception; acceptable assertion is that an exception occurs
            System.assert(ex.getMessage().contains('List has no rows'), 'Should surface missing record scenario');
        }
    }*/
    @IsTest
    static void testDocumentWrapperConstructor() {
        String fileName = 'test.pdf';
        String fileType = 'pdf';
        String title = 'Test Document';
        String documentId = 'DOC-123';
        Integer nativeFileSize = 2048;
        Datetime createdDate = Datetime.now();
        Datetime updatedDate = Datetime.now();

        GC_DS_DocumentsController.DocumentWrapper dw =
            new GC_DS_DocumentsController.DocumentWrapper(fileName, fileType, title, documentId, nativeFileSize, createdDate, updatedDate);

        System.assertEquals(fileName, dw.fileName, 'fileName should be set correctly');
        System.assertEquals(fileType, dw.fileType, 'fileType should be set correctly');
        System.assertEquals(title, dw.title, 'title should be set correctly');
        System.assertEquals(documentId, dw.documentId, 'documentId should be set correctly');
        System.assertEquals(nativeFileSize, dw.nativeFileSize, 'nativeFileSize should be set correctly');
        System.assertEquals(createdDate, dw.createdDate, 'createdDate should be set correctly');
        System.assertEquals(updatedDate, dw.updatedDate, 'updatedDate should be set correctly');
    }
    @IsTest
    static void test_searchContractDocuments_success_formatsFields() {
        // Prepare a response that includes image and non-image fileTypes
        String payload = JSON.serialize(new Map<String, Object>{
            'status' => 'OK',
            'metadata' => new Map<String, Object>{ 'total' => 2, 'pageSize' => 50 },
            'data' => new Map<String, Object>{
                'documents' => new List<Object>{
                    new Map<String, Object>{
                        'fileName' => 'Installment Sale Contract - Montana.pdf',
                        'fileType' => 'image/png',
                        'title' => 'Front',
                        'documentId' => 'DOC-1',
                        'nativeFileSize' => 1024,
                        'createdDate' => Datetime.now(),
                        'updatedDate' => Datetime.now()
                    },
                    new Map<String, Object>{
                        'fileName' => 'contract1.pdf',
                        'fileType' => 'pdf',
                        'title' => 'Primary',
                        'documentId' => 'DOC-2',
                        'nativeFileSize' => 2048,
                        'createdDate' => Datetime.now(),
                        'updatedDate' => Datetime.now()
                    }
                }
            }
        });
        User testUser = [SELECT Id, Email, ContactId FROM User WHERE Profile.Name = 'FPD-Global Portal Manager Overage' And IsActive = true limit 1];
        contract_c__c contract = [SELECT Id, Name FROM Contract_c__c WHERE Name = 'CN-0001' LIMIT 1];
        insert new Contract_c__share(parentId = contract.Id, UserOrGroupId = testUser.Id, AccessLevel = 'Read');
        Test.setMock(HttpCalloutMock.class, new SimpleMock(200, payload));
        System.runAs(testUser) {
            Test.startTest();
            GC_DS_DocumentsController.SearchDocumentResponse resp =
                GC_DS_DocumentsController.searchContractDocuments('CN-0001', 'US');
            Test.stopTest();
            
            System.assertNotEquals(null, resp, 'Response should not be null');
            System.assertNotEquals(null, resp.data, 'Data should not be null');
            System.assertNotEquals(null, resp.data.documents, 'Documents list should not be null');
            System.assertEquals(1, resp.data.documents.size(), 'Should return 1 doc due to allowedDocuments filter');

            // Validate formatting logic
            GC_DS_DocumentsController.DocumentWrapper doc0 = resp.data.documents[0];
            System.assertEquals('image', doc0.fileType, 'Image fileType should normalize to image');
            System.assertEquals('doctype:image', doc0.dynamicIcon, 'Dynamic icon should use normalized type');
            System.assertNotEquals(null, doc0.createdDateString, 'createdDateString should be set');
            System.assertNotEquals(null, doc0.updatedDateString, 'updatedDateString should be set');
        }
        
    }

    @IsTest
    static void test_searchContractDocuments_exceptionBubblesAsAuraHandled() {
        // Return malformed JSON to force deserialize exception in searchDocumentsCallout
        Test.setMock(HttpCalloutMock.class, new SimpleMock(200, '{bad json}'));
        contract_c__c contract = [SELECT Id, Name FROM Contract_c__c WHERE Name = 'CN-0001' LIMIT 1];
        User testUser = [SELECT Id, Email, ContactId FROM User WHERE Profile.Name = 'FPD-Global Portal Manager Overage' And IsActive = true limit 1];
        insert new Contract_c__share(parentId = contract.Id, UserOrGroupId = testUser.Id, AccessLevel = 'Read');
        try {
            System.runAs(testUser) {
            Test.startTest();
            GC_DS_DocumentsController.searchContractDocuments('CN-0001', 'US');
            Test.stopTest();
            System.assert(false, 'Expected AuraHandledException due to bad JSON');
            }
        } catch (AuraHandledException ahe) {
            System.assert(ahe.getMessage() != null, 'Should surface error message');
        }
    }

    @IsTest
    static void test_searchDocumentsCallout_direct_success() {
        String payload = JSON.serialize(new Map<String, Object>{
            'status' => 'OK',
            'metadata' => new Map<String, Object>{ 'total' => 1, 'pageSize' => 50 },
            'data' => new Map<String, Object>{
                'documents' => new List<Object>{
                    new Map<String, Object>{
                        'fileName' => 'doc.pdf',
                        'fileType' => 'pdf',
                        'title' => 't',
                        'documentId' => '1',
                        'nativeFileSize' => 1,
                        'createdDate' => Datetime.now(),
                        'updatedDate' => Datetime.now()
                    }
                }
            }
        });
        contract_c__c contract = [SELECT Id, Name FROM Contract_c__c WHERE Name = 'CN-0001' LIMIT 1];
        User testUser = [SELECT Id, Email, ContactId FROM User WHERE Profile.Name = 'FPD-Global Portal Manager Overage' And IsActive = true limit 1];
        insert new Contract_c__share(parentId = contract.Id, UserOrGroupId = testUser.Id, AccessLevel = 'Read');
        Test.setMock(HttpCalloutMock.class, new SimpleMock(200, payload));
        list<GC_DS_DocumentsController.DocumentAttribute> attrs = new list<GC_DS_DocumentsController.DocumentAttribute>{
            new GC_DS_DocumentsController.DocumentAttribute('Contract Number', 'CN-0001')
        };
        system.runAs(testUser) {
            Test.startTest();
            GC_DS_DocumentsController.SearchDocumentResponse resp =
                GC_DS_DocumentsController.searchDocumentsCallout('US', 'Contract', attrs);
            Test.stopTest();

            System.assertEquals('OK', resp.status, 'Status should deserialize correctly');
            System.assertEquals(1, resp.metadata.total, 'Metadata.total should deserialize');
            System.assertEquals(0, resp.data.documents.size(), 'No documents expected due to allowedDocuments filter');
        }
    }

    @IsTest
    static void test_getDocumentsCallout_success_returnsBody() {
        // Return raw body to be forwarded by method
        String rawBody = 'PDF_BYTES_BASE64';
        Test.setMock(HttpCalloutMock.class, new SimpleMock(200, rawBody));
        contract_c__c contract = [SELECT Id, Name FROM Contract_c__c WHERE Name = 'CN-0001' LIMIT 1];
        User testUser = [SELECT Id, Email, ContactId FROM User WHERE Profile.Name = 'FPD-Global Portal Manager Overage' And IsActive = true limit 1];
        insert new Contract_c__share(parentId = contract.Id, UserOrGroupId = testUser.Id, AccessLevel = 'Read');
        List<GC_DS_DocumentsController.DocumentAttribute> attrs = new List<GC_DS_DocumentsController.DocumentAttribute>{
            new GC_DS_DocumentsController.DocumentAttribute('Contract Number', 'CN-0001')
        };
        system.runAs(testUser) {
            Test.startTest();
            String res = GC_DS_DocumentsController.getDocumentsCallout('file.pdf', CP_Utility.encryptParameters('DOC-1'), 'US', attrs);
            Test.stopTest();

            System.assertEquals(rawBody, res, 'Should return raw response body');
        }
    }

    @IsTest
    static void test_getContractDocument_success_passthrough() {
        String rawBody = 'PDF_RESPONSE';
        Test.setMock(HttpCalloutMock.class, new SimpleMock(200, rawBody));
        contract_c__c contract = [SELECT Id, Name FROM Contract_c__c WHERE Name = 'CN-0001' LIMIT 1];
        User testUser = [SELECT Id, Email, ContactId FROM User WHERE Profile.Name = 'FPD-Global Portal Manager Overage' And IsActive = true limit 1];
        insert new Contract_c__share(parentId = contract.Id, UserOrGroupId = testUser.Id, AccessLevel = 'Read');

        system.runAs(testUser) {
            Test.startTest();
            String out = GC_DS_DocumentsController.getContractDocument('file.pdf', CP_Utility.encryptParameters('DOC-1'), 'US', 'CN-0001');
            Test.stopTest();

            System.assertEquals('PDF_RESPONSE', out, 'Should passthrough from getDocumentsCallout');
        }
    }
/*
    @IsTest
    static void test_getContractDocument_exception_asAuraHandled() {
        // Force error via non-JSON but still valid body with mock throwing? Instead return a mock that throws.
        HttpCalloutMock throwing = new HttpCalloutMock() {
            public HttpResponse respond(HttpRequest req) {
                // Simulate platform throwing during send()
                throw new CalloutException('Simulated failure');
            }
        };
        Test.setMock(HttpCalloutMock.class, throwing);

        try {
            Test.startTest();
            GC_DS_DocumentsController.getContractDocument('f', CP_Utility.encryptParameters('D'), 'US', 'CN-0001');
            Test.stopTest();
            System.assert(false, 'Expected AuraHandledException');
        } catch (AuraHandledException ahe) {
            System.assert(ahe.getMessage().contains('Simulated failure'), 'Should surface original message');
        }
    }*/
}