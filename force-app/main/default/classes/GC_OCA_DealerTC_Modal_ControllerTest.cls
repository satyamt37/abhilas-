@isTest
public class GC_OCA_DealerTC_Modal_ControllerTest {
    
    @TestSetup
    static void setupTestData() {
        
        Id dealerRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Dealer_Account_Type').getRecordTypeId();
        if (dealerRecordTypeId == null) {
            List<RecordType> recordTypes = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND (DeveloperName LIKE '%Dealer%' OR Name LIKE '%Dealer%') AND IsActive = true LIMIT 1];
            if (!recordTypes.isEmpty()) {
                dealerRecordTypeId = recordTypes[0].Id;
            }
        }
        
        Account testDealer = new Account(
            Name = 'Test Dealer',
            RecordTypeId = dealerRecordTypeId,
            Enabled_for_OCA__c = true,
            Type = 'Dealer Account Type'
        );
        insert testDealer;
        
        Online_Credit_Application__c oca = new Online_Credit_Application__c(
            Dealer_Name__c = testDealer.Id,
            Account__c = testDealer.Id,
            Dealer_T_Cs_Signature__c = 'Test Signature'
        );
        insert oca;
        
        Terms_and_Agreement__c termsAgreement = new Terms_and_Agreement__c(
            Account__c = testDealer.Id,
            Is_Active__c = true
        );
        insert termsAgreement;
        
        Online_Credit_Application_Owner__c ocaOwner = new Online_Credit_Application_Owner__c(
            Online_Credit_Application__c = oca.Id,
            Is_Primary__c = true,
            Signed__c = true
        );
        insert ocaOwner;
        
        ContentVersion cv = new ContentVersion(
            Title = 'Test Dealer Terms',
            PathOnClient = 'TestDealerTerms.pdf',
            VersionData = Blob.valueOf('Test Content'),
            IsMajorVersion = true
        );
        insert cv;
        
        Id contentDocumentId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id].ContentDocumentId;
        
        ContentDocumentLink cdl = new ContentDocumentLink(
            ContentDocumentId = contentDocumentId,
            LinkedEntityId = termsAgreement.Id,
            ShareType = 'V'
        );
        insert cdl;
        
        Signed_Agreement__c sag = new Signed_Agreement__c(
            Name = 'Dealer Terms Accepted',
            Online_Credit_Application__c = oca.Id
        );
        insert sag;
        
    }
    

    
    @isTest
    static void testGetDealerTermsUrlWithTCViewed() {
        Online_Credit_Application__c oca = [SELECT Id FROM Online_Credit_Application__c LIMIT 1];
        Test.startTest();
        ContentVersion result = GC_OCA_DealerTC_Modal_Controller.getDealerTermsUrl(oca, true);
        Test.stopTest();
        System.assertNotEquals(null, result, 'ContentVersion should be returned');
    }
    

        @isTest
    static void testGetDealerTermsUrlWithTCViewedNull() {
        Test.startTest();
        ContentVersion result = GC_OCA_DealerTC_Modal_Controller.getDealerTermsUrl(null, false);
        Test.stopTest();
        System.assertEquals(null, result, 'ContentVersion should be null');
    }
    
    @isTest
    static void testCreatePdfNAttach() {
        Online_Credit_Application__c oca = [SELECT Id FROM Online_Credit_Application__c LIMIT 1];
        Test.startTest();
        Test.setCurrentPage(new PageReference('/apex/GC_OCA_DealerTC_Modal_Pdf'));
        GC_OCA_DealerTC_Modal_Controller.createPdfNAttach(oca.Id);
        Test.stopTest();
        List<Signed_Agreement__c> signedAgreements = [SELECT Id FROM Signed_Agreement__c WHERE Online_Credit_Application__c = :oca.Id];
       // System.assertEquals(1, signedAgreements.size(), 'Signed Agreement record should be created');
    }
  
    
    @isTest
    static void testAccessCheckNullScenario() {
        Id nonExistentId = Schema.SObjectType.Online_Credit_Application__c.getKeyPrefix() + '000000000001AAA';
        Test.startTest();
        Online_Credit_Application__c dummyOca = new Online_Credit_Application__c(Id = nonExistentId);
        ContentVersion result = GC_OCA_DealerTC_Modal_Controller.getDealerTermsUrl(dummyOca, false);
        GC_OCA_DealerTC_Modal_Controller.createPdfNAttach(nonExistentId);
        Test.stopTest();
        System.assertEquals(null, result, 'Should return null when access check fails');
    }
    
    @isTest
    static void testGetDealerTermsUrlNoTermsAgreement() {
        Test.startTest();
        Online_Credit_Application__c oca = [SELECT Id FROM Online_Credit_Application__c LIMIT 1];
        //  mockAccessCheck(oca.Id);
        ContentVersion result = GC_OCA_DealerTC_Modal_Controller.getDealerTermsUrl(oca, false);
        Test.stopTest();
        System.assertNotEquals(null, result);
        
    }
    
    @isTest
    static void testGetDealerTermsUrl_NoContentDocumentLink() {
        Id dealerRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
            .get('Dealer_Account_Type').getRecordTypeId();
        if (dealerRecordTypeId == null) {
            List<RecordType> recordTypes = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' 
                                            AND (DeveloperName LIKE '%Dealer%' OR Name LIKE '%Dealer%') 
                                            AND IsActive = true LIMIT 1];
            if (!recordTypes.isEmpty()) {
                dealerRecordTypeId = recordTypes[0].Id;
            }
        }
        Account testDealer1 = new Account(
            Name = 'Test Dealer No CDL',
            RecordTypeId = dealerRecordTypeId,
            Enabled_for_OCA__c = true,
            Type = 'Dealer Account Type'
        );
        insert testDealer1;
        Online_Credit_Application__c oca = new Online_Credit_Application__c(
            Dealer_Name__c = testDealer1.Id,
            Account__c = testDealer1.Id,
            Dealer_T_Cs_Signature__c = 'Test Signature'
        );
        insert oca;
        
        Terms_and_Agreement__c termsAgreement = new Terms_and_Agreement__c(
            Account__c = testDealer1.Id,
            Is_Active__c = true
        );
        insert termsAgreement;
        
        Test.startTest();
        ContentVersion result = GC_OCA_DealerTC_Modal_Controller.getDealerTermsUrl(oca, false);
        Test.stopTest();
        System.assertEquals(null, result, 'Should return null when no ContentDocumentLink exists');
    }
    
    @isTest
    static void testGetDealerTermsUrl_NoTermsAgreement() {
        Account testDealer = new Account(
            Name = 'Test Dealer No Terms',
            // RecordTypeId = dealerRecordTypeId,
            Enabled_for_OCA__c = true,
            Type = 'Dealer Account Type'
        );
        insert testDealer;
        Online_Credit_Application__c oca = new Online_Credit_Application__c(
            Dealer_Name__c = testDealer.Id,
            Account__c = testDealer.Id,
            Dealer_T_Cs_Signature__c = 'Test Signature'
        );
        insert oca;        
        Test.startTest();
        ContentVersion result = GC_OCA_DealerTC_Modal_Controller.getDealerTermsUrl(oca, false);
        Test.stopTest();
        System.assertEquals(null, result, 'Should return null when no terms agreement is found');
        
    }
    
}