/*<!--
- @author  CAT FI Perficient
- @date    21 JUNE 2023
- @group 
-
- @description
- Utility class for Cat Prepaid Credit (CPC) web service in PCC Integration
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 21 JUNE 2023    CAT FI Perficient (Sean Begna)          Initial Creation
- 07 JULY 2023    CAT FI Perficient (Sean Begna)          Added 'populateMissingFieldNames' method
- 08 JULY 2023    CAT FI Perficient (Sean Begna)          Added 'populateContactList' method
- 12 JULY 2023    CAT FI Perficient (Sean Begna)          Moved Response wrapper class here
-->*/

public class API_CPC_Utility {
/*
    public static List<String> populateMissingFieldNames(Map<String, String> requiredFieldNameMap) {
        List<String> missingFieldNameList = new List<String>();
        for (String fieldName : requiredFieldNameMap.keySet()) {
            if (String.isBlank(requiredFieldNameMap.get(fieldName))) {
                missingFieldNameList.add(fieldName);
            }
        }
        return missingFieldNameList;
    }

    public static List<Contact> populateContactList(String accID, String userEmail) {
        List<ID> contactIdList = new List<ID>();
        for (
            AccountContactRelation rel : [
                SELECT ContactId FROM AccountContactRelation WHERE AccountId = :accID
            ]
        ) {
            contactIdList.add(rel.ContactId);
        }
        List<Contact> contactList = [
            SELECT ID, Name, Inactive__c
            FROM Contact
            WHERE ID IN :contactIdList
            AND Email = :userEmail
        ];
        return contactList;
    }

    public static Blob generateErrorDescription(String code, String description) {
        JSONGenerator gen = JSON.createGenerator(true);
        gen.writeStartObject();
        gen.writeObjectField('code', code);
        gen.writeObjectField('description', description);
        gen.writeEndObject();
        return Blob.valueOf(gen.getAsString());
    }

    public static Blob generateErrorDetails(List<String> missingFieldNameList) {
        JSONGenerator gen = JSON.createGenerator(true);
        gen.writeStartObject();
        gen.writeObjectField('code', '400');
        gen.writeObjectField('description', 'There were problems with your request. See details for help.');
        gen.writeFieldName('details');
            gen.writeStartArray();
            for (String fieldName : missingFieldNameList) {
                gen.writeStartObject();
                gen.writeObjectField('subCode', '400');  // TODO: Find out what these subCodes are!!!
                gen.writeObjectField('field', fieldName);
                // gen.writeObjectField('message', 'Bad Request: Missing the required field \'' + fieldName + '\'');
                gen.writeObjectField('message', fieldName + ' is required'); // Added for 34613 /
                gen.writeEndObject();
            }
            gen.writeEndArray();
        gen.writeEndObject();
        return Blob.valueOf(gen.getAsString());
    }

    // Added by SantoshiM 
    public static Blob generateErrorDetailsV1(List<String> missingFieldNameList) {
        Map<String, API_Error_Messages__mdt> mapEd = API_Error_Messages__mdt.getAll();
        API_Error_Messages__mdt genericError = mapEd.get('CS_POS_GENERIC'); // either we can use naming convention or query based on integration name etc. just for protoyping retrieving
        API_Error_Messages__mdt subError = mapEd.get('CS_POS_REQUIRED_FIELD_MISSING'); // just for prototype, either naming convention or filter can be used. Each virtual class can define it.
        JSONGenerator gen = JSON.createGenerator(true);
        gen.writeStartObject();
        gen.writeObjectField('code', genericError.ErrorCode__c);
        gen.writeObjectField('description', genericError.Error_Message__c);
        gen.writeFieldName('details');
            gen.writeStartArray();
            for (String fieldName : missingFieldNameList) {
                gen.writeStartObject();
                gen.writeObjectField('subCode', subError.ErrorCode__c);  // TODO: Find out what these subCodes are!!!
                gen.writeObjectField('field', fieldName);
                String errMessage = subError.Error_Message__c;
                errMessage = errMessage.replace('{0}','\''+fieldName+'\'');
                gen.writeObjectField('message', errMessage);
                gen.writeEndObject();
            }
            gen.writeEndArray();
        gen.writeEndObject();
        return Blob.valueOf(gen.getAsString());
    }

    public class Response {
        public String posTransactionId { get; set; } // change FROM "orderId" TO "posTransactionId" - Story 34613
        public String posTransactionNumber { get; set; }  // change FROM "orderNumber' TO "posTransactionNumber" - Story 34613
        public String status { get; set; }  // change FROM "description" TO "status" - Story 34613

        public Response(String posTransactionId, String posTransactionNumber, String status) {
            this.posTransactionId = posTransactionId;
            this.posTransactionNumber = posTransactionNumber;
            this.status = status;
        }
    }*/
}