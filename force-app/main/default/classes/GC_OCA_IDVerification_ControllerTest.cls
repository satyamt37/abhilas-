@isTest 
public class GC_OCA_IDVerification_ControllerTest {
    @TestVisible
    private static Boolean mockCalloutSuccess = false;
    @testSetup
    static void setupTestData() {
        Account acc = GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Contact con = GC_OCA_TestDataGenerator.createContact(acc);
        
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        oca.Account__c = acc.Id;
        oca.Business_Contact__c = con.Id;
        update oca;
        
        // Create primary owner
        Online_Credit_Application_Owner__c primaryOwner = GC_OCA_TestDataGenerator.createOwner(oca.Id, con.id);
        primaryOwner.Is_Primary__c = true;
        primaryOwner.ID_Check_Complete__c = 'Yes';
        update primaryOwner;
        
        // Create co-applicant owner
        Online_Credit_Application_Owner__c coAppOwner = GC_OCA_TestDataGenerator.createOwner(oca.Id, con.id);
        coAppOwner.Is_Primary__c = false;
        coAppOwner.ID_Check_Complete__c = 'Yes';
        coAppOwner.Id = null;
        insert coAppOwner;
    }
    
    @isTest
   static void testUpdateIDVDataWithValidToken() {
    // Create test data
            Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();

    Online_Credit_Application_Owner__c owner = new Online_Credit_Application_Owner__c(
        Online_Credit_Application__c = oca.Id,
        Is_Primary__c = true
    );
    insert owner;

    // Create the payload map
    Map<String, Object> payloadMap = new Map<String, Object>();
    payloadMap.put('ocaId', oca.Id);
    payloadMap.put('ownerId', owner.Id);
    payloadMap.put('idvPhone', '7702301111');
    payloadMap.put('idvPhoneCode', 'CA (+1)');
    payloadMap.put('isPrimary', true);

    // Serialize and encrypt the payload
  //  String encryptedToken = MCF_EncryptionUtility.getsignedEncryption(jsonPayload); // Assumes this method exists
      String jsonPayload = JSON.serialize(payloadMap);
      String base64Payload = EncodingUtil.base64Encode(Blob.valueOf(jsonPayload));
      String encryptedToken = MCF_EncryptionUtility.getsignedEncryption(base64Payload);

    Test.startTest();
    GC_OCA_IDVerification_Controller.updateIDVData(encryptedToken);
    Test.stopTest();

    // Assert the updated values
    Online_Credit_Application_Owner__c updatedOwner = [
        SELECT IDV_Mobile_Number__c, IDV_Mobile_Number_Country_Code__c
        FROM Online_Credit_Application_Owner__c
        WHERE Id = :owner.Id
    ];

    System.assertEquals('7702301111', updatedOwner.IDV_Mobile_Number__c);
    System.assertEquals('CA (+1)', updatedOwner.IDV_Mobile_Number_Country_Code__c);
}

    
  @isTest
static void testVerificationStatusCompleteWithValidToken() {
    // Step 1: Create test OCA record
    Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();

    // Step 2: Insert a matching primary owner
    Online_Credit_Application_Owner__c owner = new Online_Credit_Application_Owner__c(
        Online_Credit_Application__c = oca.Id,
        Is_Primary__c = true,
        ID_Check_Complete__c = 'Yes'
    );
    insert owner;

    // Step 3: Prepare and encrypt the payload
    Map<String, Object> payloadMap = new Map<String, Object>();
    payloadMap.put('currentOcaId', oca.Id);

    String jsonPayload = JSON.serialize(payloadMap);
    String base64Payload = EncodingUtil.base64Encode(Blob.valueOf(jsonPayload));
    String encryptedToken = MCF_EncryptionUtility.getsignedEncryption(base64Payload);

    // Step 4: Call method with debug
    Test.startTest();
    Boolean result = GC_OCA_IDVerification_Controller.verificationStatusComplete(encryptedToken);
    Test.stopTest();

    // Step 5: Assert and debug output
    System.debug('Returned result: ' + result);
    System.assertEquals(true, result, 'Expected verificationStatusComplete to return true');
}


    @isTest
    static void testVerificationStatusCompleteCoAppWithValidToken() {
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();

    // Step 2: Insert a matching primary owner
    Online_Credit_Application_Owner__c owner = new Online_Credit_Application_Owner__c(
        Online_Credit_Application__c = oca.Id,
        Is_Primary__c = false,
        ID_Check_Complete__c = 'Yes'
    );
    insert owner;

    // Step 3: Prepare and encrypt the payload
    Map<String, Object> payloadMap = new Map<String, Object>();
    payloadMap.put('currentOcaId', oca.Id);

    String jsonPayload = JSON.serialize(payloadMap);
    String base64Payload = EncodingUtil.base64Encode(Blob.valueOf(jsonPayload));
    String encryptedToken = MCF_EncryptionUtility.getsignedEncryption(base64Payload);
        Test.startTest();
        try {
            Boolean result = GC_OCA_IDVerification_Controller.verificationStatusCompleteCoApp(encryptedToken);
        } catch (Exception e) {
            System.debug('Expected encryption error: ' + e.getMessage());
        }
        Test.stopTest();
    }
    

   
    
    @isTest
    static void testTriggerDocVerificationStatusToken() {
        Online_Credit_Application__c oca = [SELECT Id FROM Online_Credit_Application__c LIMIT 1];
        Online_Credit_Application_Owner__c owner = [SELECT Id FROM Online_Credit_Application_Owner__c WHERE Is_Primary__c = true LIMIT 1];
        
        Map<String, Object> payloadMap = new Map<String, Object>();
        payloadMap.put('ocaId', oca.Id);
        payloadMap.put('ownerId', owner.Id);
        payloadMap.put('referenceTransactionId', 'TEST123');
        payloadMap.put('isPrimary', true);
         String base64Encoded = EncodingUtil.base64Encode(Blob.valueOf(JSON.serialize(payloadMap)));
            String token = MCF_EncryptionUtility.getsignedEncryption(base64Encoded);
            System.debug('encryptedToken: ' + token);

        String jsonPayload = JSON.serialize(payloadMap);
        
        Test.startTest();
        try {
            GC_OCA_IDVerification_Controller.triggerDocVerificationStatusToken(token);
        } catch (Exception e) {
            System.debug('Expected encryption or callout error: ' + e.getMessage());
        }
        Test.stopTest();
    }
     @isTest
    static void testTriggerDocVerificationStatusTokencatch() {
       
        Map<String, Object> payloadMap = new Map<String, Object>();
        
         String base64Encoded = EncodingUtil.base64Encode(Blob.valueOf(JSON.serialize(payloadMap)));
            String token = MCF_EncryptionUtility.getsignedEncryption(base64Encoded);

        String jsonPayload = JSON.serialize(payloadMap);
        
        Test.startTest();
        try {
            GC_OCA_IDVerification_Controller.triggerDocVerificationStatusToken(token);
        } catch (Exception e) {
            System.debug('Expected encryption or callout error: ' + e.getMessage());
        }
        Test.stopTest();
    }
    
    @isTest
    static void testHasEditAccessToRecordPositive() {
        Online_Credit_Application__c oca = [SELECT Id FROM Online_Credit_Application__c LIMIT 1];
        Online_Credit_Application_Owner__c owner = [SELECT Id FROM Online_Credit_Application_Owner__c WHERE Is_Primary__c = true LIMIT 1];

        User currentUser = GC_Utility.currentUser;
        
        Test.startTest();
        try {
            // This tests the private method indirectly through updateIDVData
            GC_OCA_IDVerification_Controller.updateIDVData('mock_token');
        } catch (Exception e) {
            System.debug('Expected error due to invalid token: ' + e.getMessage());
        }
        Test.stopTest();
    }
    
    @isTest
    static void testUpdateIDVDataWithEmptyOcaId() {
        Map<String, Object> payloadMap = new Map<String, Object>();
        payloadMap.put('ocaId', '');
        payloadMap.put('ownerId', '');
        payloadMap.put('idvPhone', '7702301111');
        payloadMap.put('idvPhoneCode', 'CA (+1)');
        payloadMap.put('isPrimary', false);
        
        String jsonPayload = JSON.serialize(payloadMap);
        
        Test.startTest();
        try {
            GC_OCA_IDVerification_Controller.updateIDVData('mock_token');
        } catch (Exception e) {
            System.debug('Expected encryption error: ' + e.getMessage());
        }
        Test.stopTest();
    }
    
    @isTest
    static void testVerificationStatusCompleteWithEmptyOcaId() {
        Map<String, Object> payloadMap = new Map<String, Object>();
        payloadMap.put('currentOcaId', '');
        
        String jsonPayload = JSON.serialize(payloadMap);
        
        Test.startTest();
        try {
            Boolean result = GC_OCA_IDVerification_Controller.verificationStatusComplete('mock_token');
        } catch (Exception e) {
            System.debug('Expected encryption error: ' + e.getMessage());
        }
        Test.stopTest();
    }
    
    @isTest
    static void testVerificationStatusCompleteCoAppWithEmptyOcaId() {
        Map<String, Object> payloadMap = new Map<String, Object>();
        payloadMap.put('currentOcaId', '');
        
        String jsonPayload = JSON.serialize(payloadMap);
        
        Test.startTest();
        try {
            Boolean result = GC_OCA_IDVerification_Controller.verificationStatusCompleteCoApp('mock_token');
        } catch (Exception e) {
            System.debug('Expected encryption error: ' + e.getMessage());
        }
        Test.stopTest();
    }
    
    @isTest
    static void testTriggerDocVerificationWithEmptyParameters() {

        
        Online_Credit_Application__c oca = [SELECT Id FROM Online_Credit_Application__c LIMIT 1];
        Online_Credit_Application_Owner__c owner = [SELECT Id FROM Online_Credit_Application_Owner__c WHERE Is_Primary__c = true LIMIT 1];

        Map<String, Object> payloadMap = new Map<String, Object>();
        payloadMap.put('ocaId', oca.Id);
        payloadMap.put('ownerId', owner.Id);
        payloadMap.put('referenceTransactionId', '54647588668');
        payloadMap.put('isPrimary', true);
    GC_OCA_Callout_Mapping__mdt setting= [Select id,CallOut__c,Error_Queue_Name__c,Functionality_Name__c,CaseSubject__c from GC_OCA_Callout_Mapping__mdt where Functionality_Name__c='EQF Liveness Status Check' 
                                           AND Country_Name__c='US' Limit 1];
        List<GC_OCA_Callout_Mapping__mdt> settings = [
                        SELECT Id, Country_Name__c
                        FROM GC_OCA_Callout_Mapping__mdt
                        WHERE Functionality_Name__c = 'EQF Liveness Status Check'
                        AND Country_Name__c = 'en_US'
                        LIMIT 1
                 ];
        
        String jsonPayload = JSON.serialize(payloadMap);
          String base64Encoded = EncodingUtil.base64Encode(Blob.valueOf(JSON.serialize(payloadMap)));
            String token = MCF_EncryptionUtility.getsignedEncryption(base64Encoded);
        Test.startTest();
        try {
            GC_OCA_IDVerification_Controller.triggerDocVerificationCheckToken(token);
        } catch (Exception e) {
            System.debug('Expected encryption error: ' + e.getMessage());
        }
        Test.stopTest();
    }

   


   
   @isTest
    static void testTriggerDocVerificationWithEmptyParametersCatch() {
        Map<String, Object> payloadMap = new Map<String, Object>();
        
    GC_OCA_Callout_Mapping__mdt setting= [Select id,CallOut__c,Error_Queue_Name__c,Functionality_Name__c,CaseSubject__c from GC_OCA_Callout_Mapping__mdt where Functionality_Name__c='EQF Liveness Status Check' 
                                           AND Country_Name__c='US' Limit 1];
        List<GC_OCA_Callout_Mapping__mdt> settings = [
                        SELECT Id, Country_Name__c
                        FROM GC_OCA_Callout_Mapping__mdt
                        WHERE Functionality_Name__c = 'EQF Liveness Status Check'
                        AND Country_Name__c = 'en_US'
                        LIMIT 1
                 ];
        
        String jsonPayload = JSON.serialize(payloadMap);
          String base64Encoded = EncodingUtil.base64Encode(Blob.valueOf(JSON.serialize(payloadMap)));
            String token = MCF_EncryptionUtility.getsignedEncryption(base64Encoded);
        Test.startTest();
        try {
            GC_OCA_IDVerification_Controller.triggerDocVerificationCheckToken(token);
        } catch (Exception e) {
            System.debug('Expected encryption error: ' + e.getMessage());
        }
        Test.stopTest();
    }

}