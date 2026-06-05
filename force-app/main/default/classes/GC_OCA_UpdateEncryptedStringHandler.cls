public with sharing class GC_OCA_UpdateEncryptedStringHandler {
    
    @InvocableMethod(label='Update Encrypted String to Owner' description='Invokes the GC_OCA_ApplicantInformationController to update encrypted string.')
    public static void updateEncryptedString(List<Online_Credit_Application_Owner__c> relatedPartyRecords) {
        if (relatedPartyRecords == null || relatedPartyRecords.isEmpty()) {
            return;
        }

        // Get the unique OCA Id from the first related party record
        Id ocaId = relatedPartyRecords[0].Online_Credit_Application__c;

        if (ocaId == null) {
            return;
        }

        // Query the OCA record
        Online_Credit_Application__c ocaRecord = [
            SELECT Id, Mexico_Business_type__c
            FROM Online_Credit_Application__c
            WHERE Id = :ocaId
            LIMIT 1
        ];

        // Call the method
        GC_OCA_ApplicantInformationController.updateEncryptStringToOwner(relatedPartyRecords, ocaRecord);
    }
}