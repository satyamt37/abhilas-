/**==================================================================================================================
* @name: INS_RemoteActionHandler
* @author: Toluwani Aina-Badejo
* @date: 2nd April 2025
* @description: Global Remote Action class implementing Callable interface to support OmniStudio Remote Action calls.
*
* Date  Modified   Modified By            Description of the update
  2 Apr 2025       Toluwani Aina-Badejo   Created
=====================================================================================================================*/

global with sharing class INS_RemoteActionHandler implements Callable {
    
    // Initialize constants, static, and instance variables
    public static Boolean shouldTriggerException = false;
    @TestVisible private static final String UNKNOWN_STATUS = 'Unknown';
    @TestVisible private static final Integer BAD_REQUEST = 400;
    @TestVisible private static final Integer INTERNAL_SERVER_ERROR = 500;
    private static final Map<Integer, String> HTTP_STATUS_CODE_TO_MESSAGE_MAP = new Map<Integer, String>{
        200 => 'OK',
        400 => 'Bad Request',
        401 => 'Unauthorized',
        403 => 'Forbidden',
        404 => 'Not Found',
        422 => 'Unprocessable Entity',
        500 => 'Internal Server Error',
        503 => 'Service Unavailable'
    };
    
    /**
* @description Entry point for OmniStudio Remote Action. Delegates the method call dynamically.
*
* @param action - Name of the method to invoke.
* @param args - List<Object> of arguments passed to the function.
* @return Object - Supports single Object values (e.g., Boolean), List<Object>, or Map<String, Object>.
*/
    public Object call(String action, Map<String, Object> args) {
        Map<String, Object> input = (Map<String, Object>) args.get('input');
        Map<String, Object> output = (Map<String, Object>) args.get('output');
        Map<String, Object> options = (Map<String, Object>) args.get('options');
        
        return invokeMethod(action, input, output, options);
    } // End of call method
    
    /**
* @description Dynamically invokes the corresponding method based on the provided action, 
*              processes the input parameters and updates the outputs with results.
*
* @param methodName - Name of the method to invoke.
* @param input - Input parameters.
* @param output - Output parameters to be populated and returned.
* @param options - List<Object> of arguments passed to the function.
* @return Boolean - Indicates whether the method was executed successfully.
*/
    @TestVisible
    private Boolean invokeMethod(
        String methodName,
        Map<String, Object> input,
        Map<String, Object> output,
        Map<String, Object> options
    ) {
        Boolean result = true;
        
        try {
            switch on methodName {
                when 'isRecordEditable' {
                    String recordId = (String) input?.get('RecordId');
                    Boolean isEditable = isRecordEditable(recordId);
                    output.put('IsRecordEditable', isEditable);
                }
                when 'hasCustomPermission' {
                    String permissionApiName = (String) input?.get('PermissionApiName');
                    Boolean hasCustomPermission = hasCustomPermission(permissionApiName);
                    output.put('HasCustomPermission', hasCustomPermission);
                }
                when 'replace' {
                    List<Object> arguments = (List<Object>) input?.get('arguments');
                    output.put('result', replace(arguments));
                }
                when 'trim' {
                    List<Object> arguments = (List<Object>) input?.get('arguments');
                    output.put('result', trim(arguments));
                }
                when 'convertCase' {
                    List<Object> arguments = (List<Object>) input?.get('arguments');
                    output.put('result', convertCase(arguments));
                }
                when 'isCommunityPage' {
                    output.put('IsCommunityPage', isCommunityPage());
                }
                when 'getRecordTypeId' {
                    String sObjectApiName = (String) input?.get('sObjectApiName');
                    String recordTypeDeveloperName = (String) input?.get('recordTypeDeveloperName');
                    
                    Id recordTypeId = getRecordTypeId(sObjectApiName, recordTypeDeveloperName);
                    output.put('recordTypeId', recordTypeId);
                }
                when 'sendMultipartRequest' {
                    Map<String, Object> responseMap = sendMultipartRequest(input);
                    output.putAll(responseMap);
                }
                when 'createIntegrationLog' {
                    String calloutIdentifier = (String) input?.get('calloutIdentifier');
                    Object requestObject = input?.get('request');
                    Object responseObject = input?.get('response');
                    String procedureApiName = (String) input?.get('procedureApiName');
                    
                    Integration_Logs__c log = createIntegrationLog(calloutIdentifier, requestObject, responseObject, procedureApiName);
                    output.put('result', log);
                }
                when else {
                    // Log or handle unknown method name scenario
                    System.debug(LoggingLevel.WARN, 'Unsupported method: ' + methodName);
                    result = false;
                }
            }
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Exception in invokeMethod: ' + e.getMessage());
            result = false;
        }
        
        return result;
    } // End of invokeMethod method
    
    /**
* @description Checks if the running user has edit access to the specified record.
*
* @param recordId - ID of the record to check access for.
* @return Boolean - Boolean value that indicates if the record is editable or not.
*/ 
    @TestVisible
    private static Boolean isRecordEditable(String recordId) {
        // Validate input parameters and return false if invalid
        if (String.isBlank(recordId)) {
            return false;
        }
        
        // Query the UserRecordAccess SObject to verify the running user's access to the record
        List <UserRecordAccess> accessList =  [
            SELECT RecordId, HasEditAccess, HasReadAccess
            FROM UserRecordAccess
            WHERE UserId = :UserInfo.getUserId()
            AND RecordId = :recordId
            WITH USER_MODE
        ];
        
        // If the access list is not empty and the user has edit access to the record, return true; otherwise, return false
        return !accessList.isEmpty() && accessList[0].HasEditAccess;
    } // End of isRecordEditable method
    
    /**
* @description Checks whether the running user has the specified Custom Permission.
*
* @param permissionApiName - The API name of the Custom Permission to check.
* @return Boolean - Boolean value that indicates if the running user has the permission or not.
*/ 
    @TestVisible
    private static Boolean hasCustomPermission(String permissionApiName) {
        // Validate input parameters and return false if invalid
        if (String.isBlank(permissionApiName)) {
            return false;
        }
        
        // Check and return whether the running user has the specified custom permission
        return FeatureManagement.checkPermission(permissionApiName.trim());
    } // End of hasCustomPermission method
    
    /**
* @description Replaces all occurrences of a substring within a given string with a specified replacement string.
*
* @param args - A list of objects containing the following values in order:
*                    1. The original string containing the content to be replaced.
*                    2. The substring to be replaced.
*                    3. The replacement substring.
* @return String - A new string with all instances of the target substring replaced.
*/
    @TestVisible
    private static String replace(List<Object> args) {
        // Validate input parameters and return an empty string if invalid
        if (args == null || args.size() < 3) {
            return '';
        }
        
        // Cast the objects in the list to appropriate types
        String originalString = (String) args[0];
        String targetSubstring = (String) args[1];
        String replacementSubstring = (String) args[2];
        
        // Validate extracted arguments and return an empty string if invalid
        if (String.isEmpty(originalString) || targetSubstring == null || replacementSubstring == null) {
            return '';
        }
        
        // Replace all occurrences of targetSubstring with replacementSubstring
        return originalString.replace(targetSubstring, replacementSubstring);
    } // End of replace method
    
    /**
* @description Trims leading and trailing whitespace from the given string.
*
* @param args - A list of objects containing the following values in order:
*                    1. The string to be trimmed.
* @return String - The trimmed string, or an empty string if input is invalid.
*/
    @TestVisible
    private static String trim(List<Object> args) {
        // Validate input parameters and return an empty string if invalid
        if (INS_Utils.isEmpty(args)) {
            return '';
        }
        
        // Cast the objects in the list to appropriate types
        String inputString = (String) args[0];
        
        
        // If the string is null or empty, return an empty string
        if (String.isBlank(inputString)) {
            return '';
        }
        
        // Trim leading and trailing whitespace and return the result
        return inputString.trim();
    } // End of trim method
    
    /**
* @description Converts a string to a specified case format: uppercase, lowercase, or title case.
*
* @param args - A list of objects containing the following values in order:
*                    1. The string to be converted.
*                    2. The desired case type. Supported values: 'UPPER', 'LOWER', 'TITLE'.
* @return String - The string converted to the specified case.
*/
    @TestVisible
    private static String convertCase(List<Object> args) {
        // Validate input parameters and return an empty string if invalid
        if (args == null || args.size() < 2) {
            return '';
        }
        
        // Cast the objects in the list to appropriate types
        String inputString = (String) args[0];
        String caseType = ((String) args[1])?.trim().toLowerCase();
        
        // Validate extracted arguments and return an empty string if invalid
        if (inputString == null || caseType == null) {
            return '';
        }
        
        // Apply the desired case transformation
        switch on caseType {
            when 'upper' {
                return inputString.toUpperCase();
            }
            when 'lower' {
                return inputString.toLowerCase();
            }
            when 'title' {
                return capitalizeSentence(inputString);
            }
            when else {
                // Return original input if case type is unrecognized
                return inputString;
            }
        }
    } // End of convertCase method
    
    /**
* @description Converts a sentence to title case by capitalizing the first letter of each word.
*
* @param inputString - The string to convert.
* @return String - The converted title-case string.
*/
    @TestVisible
    private static String capitalizeSentence(String inputString) {
        // Validate input parameters and return an empty string if invalid
        if (String.isBlank(inputString)) {
            return '';
        }
        
        // Initialize a list to store the capitalized words
        List<String> capitalizedWords = new List<String>();
        
        // Split the input by spaces and capitalize each word
        List<String> words = inputString.split(' ');
        for (String word : words) {
            if (String.isNotBlank(word)) {
                word = word.substring(0, 1).toUpperCase() + word.substring(1).toLowerCase();
            }
            capitalizedWords.add(word);
        }
        
        // Join the capitalizedWords words back into a single string and return it
        return String.join(capitalizedWords, ' ');
    } // End of capitalizeSentence method
    
    /**
* @description Checks whether the current page is part of a community site.
*
* @return Boolean - True if the page is part of a community site, otherwise false.
*/
    @TestVisible
    private static Boolean isCommunityPage(){
        return (System.Site.getSiteId() != null) ? true : false;
    } // End of isCommunityPage method
    
    /**
* @description Retrieves the record type ID based on the specified SObject API name and record type developer name.
* 
* @param sObjectApiName - The API Name for sObject (e.g., 'Contact') for which the record type ID is needed.
* @param recordTypeDeveloperName - The developer name of the record type to look up.
* @return Id - The ID of the record type, or null if not found.
*/
    @TestVisible
    private static Id getRecordTypeId(String sObjectApiName, String recordTypeDeveloperName) {
        return INS_Utils.getRecordTypeId(sObjectApiName, recordTypeDeveloperName);
    } // End of getRecordTypeId method
    
    /**
* @description Sends a multipart/form-data HTTP request using a Named Credential.
*              Builds the body from simple form fields and optional ContentVersion files,
*              executes the callout, and returns and returns a map of response details.
*
* @param args - Map<String, Object> with:
*                    1. namedCredential   : Required Named Credential name
*                    2. httpMethod        : Required HTTP method (e.g., 'POST')
*                    3. path              : Required relative path starting with '/'
*                    4. data              : Map<String, Object> of form fields
*                    5. contentVersionIds : List<Object> of ContentVersion IDs
*                    6. filesFieldName    : Optional field name for file parts
*                    7. accessToken       : Bearer token for Authorization header
* @return Map<String, Object> - A map containing the response (success/error) payload details.
*/
    @TestVisible
    private static Map<String, Object> sendMultipartRequest(Map<String, Object> args) {
        // Initialize the response map with default fields used by the Integration Procedure
        Map<String, Object> response = new Map<String, Object>{
            'status' => 'success',
            'statusCode' => null,
            'statusMessage' => null,
            'body' => null,
            'contentType' => null,
            'requestInfo' => new Map<String, Object>()
        };
        
        try {
            // If the code is running in a test context and the trigger exception flag is set, simulate a general exception
            if (Test.isRunningTest() && shouldTriggerException) {
                throw new TestSimulationException('Simulated exception for testing');
            }
            
            // Define required input keys for this callout
            Set<String> requiredKeys = new Set<String>{'namedCredential', 'httpMethod', 'path'};
            
            // Initialize a list to track any missing or blank required keys
            List<String> missingKeys = new List<String>();
            
            // Validate that each required key exists and is not blank
            for (String k : requiredKeys) {
                if (args == null || args.get(k) == null || String.isBlank(String.valueOf(args.get(k)).trim())) {
                    missingKeys.add(k);
                }
            }
            
            // Return a structured 400 error if any required keys are missing
            if (!INS_Utils.isEmpty(missingKeys)) {
                response.put('status', 'error');
                response.put('statusCode', BAD_REQUEST);
                response.put('statusMessage', 'Missing required parameter(s): ' + String.join(missingKeys, ', '));
                return response;
            }
            
            // Extract all fields
            String namedCredential = (String) args.get('namedCredential');
            String path = (String) args.get('path');
            String method = (String) args.get('httpMethod');
            Map<String, Object> data = (Map<String, Object>) args.get('data');
            List<Object> contentVersionIds = (List<Object>) args.get('contentVersionIds');
            String filesFieldName = (String) args.get('filesFieldName');
            String accessToken = (String) args.get('accessToken');
            
            // Store request info for response
            response.put('requestInfo', new Map<String, Object>{
                'namedCredential' => namedCredential,
                'httpMethod' => method,
                'path' => path,
                'filesFieldName' => filesFieldName
            });
            
            // Build the multipart body from fields and optional ContentVersion IDs
            Map<String, Object> multipartBody = buildMultipartBody(data, contentVersionIds, filesFieldName);
            String contentType = (String) multipartBody.get('contentType');
            Blob requestBody = (Blob) multipartBody.get('requestBody');
            
            // Store content type in response
            response.put('contentType', contentType);
            
            // Prepare HTTP request
            HttpRequest req = new HttpRequest();
            req.setMethod(method.trim().toUpperCase());
            req.setEndpoint('callout:' + namedCredential + path);
            req.setHeader('Content-Type', contentType);
            req.setBodyAsBlob(requestBody);
            
            // Add Authorization header if token is provided
            if (String.isNotBlank(accessToken)) {
                req.setHeader('Authorization', 'Bearer ' + accessToken);
            }
            
            // Execute callout
            Http http = new Http();
            HTTPResponse res = http.send(req);
            
            // Get raw response body
            String rawBody = res.getBody();
            
            // Parse JSON response (if applicable)
            Object responseBody = parseResponseBody(rawBody);
            
            // Return a success response with the HTTP response body and status
            response.put('statusCode', res.getStatusCode());
            response.put('statusMessage', res.getStatus());
            response.put('body', responseBody);
            return response;
        } catch (Exception e) {
            // Return an error response from the exception message with a 500 status
            response.put('status', 'error');
            response.put('statusCode', INTERNAL_SERVER_ERROR);
            response.put('statusMessage', 'Exception occurred');
            response.put('body', e.getMessage());
            return response;
        }
    } // End of sendMultipartRequest method
    
    /**
* @description Builds a multipart/form-data HTTP request body using simple form fields
*              and optional files sourced from ContentVersion records.
*
* @param data - A map of simple form field names and their corresponding values.
* @param contentVersionIds - A list that may contain IDs representing ContentVersion IDs.
* @param filesFieldName - The form field name under which the files should be attached.
* @return Map<String, Object> - A map containing the multipart Content-Type header and the complete request body (Blob).
*/
    @TestVisible
    private static Map<String, Object> buildMultipartBody(Map<String, Object> data, List<Object> contentVersionIds, String filesFieldName) {
        // Generate a strong unique boundary and Content-Type header for the multipart request
        Blob random = Crypto.generateAESKey(128);
        String boundary = '----SFBoundary' + String.valueOf(Datetime.now().getTime()) + EncodingUtil.convertToHex(random).substring(0, 16);        
        String contentType = 'multipart/form-data; boundary="' + boundary + '"';
        
        // Standard CRLF for multipart formatting
        String crlf = '\r\n';
        
        // Initialize the opening and closing multipart boundary lines
        String boundaryOpen = '--' + boundary + crlf;
        String boundaryClose = '--' + boundary + '--' + crlf;
        
        // Start the multipart body as a Blob from the text section
        Blob requestBody = buildMultipartTextSectionBlob(data, boundaryOpen, crlf);
        
        // Return early if there are no files to attach or no field name for the files
        if (INS_Utils.isEmpty(contentVersionIds) || String.isBlank(filesFieldName)) {
            // Add the closing boundary indicating the end of the multipart body
            requestBody = concatBlobWithText(requestBody, boundaryClose);
            
            // Return the final multipart details (content type and body)
            return new Map<String, Object>{
                'contentType' => contentType,
                'requestBody' => requestBody
            };
        }
        
        // Retrieve ContentVersion records keyed by ID
        Map<Id, ContentVersion> contentVersionMap =  retrieveContentVersions(contentVersionIds);
        
        // Append binary file parts if there are ContentVersion records to process
        if (!INS_Utils.isEmpty(contentVersionMap)) {
            for (Id cvId : contentVersionMap.keySet()) {
                ContentVersion cv = contentVersionMap.get(cvId);
                
                // Skip if the file record or its binary content is missing
                if (cv == null || cv.VersionData == null || cv.VersionData.size() == 0) {
                    continue;
                }
                
                // Get the file name and determine a safe Content-Type
                String fileName = cv.PathOnClient;
                String fileContentType = INS_Utils.getMimeType(fileName);
                
                // Build and append the multipart section for this file
                String header =
                    boundaryOpen + 'Content-Disposition: form-data; name="' + filesFieldName +
                    '"; filename="' + fileName + '"' + crlf + 'Content-Type: ' + fileContentType + crlf +
                    'Content-Transfer-Encoding: binary' + crlf + crlf;
                
                requestBody = concatBlobWithText(requestBody, header);
                requestBody = concatBlobs(requestBody, cv.VersionData);
                requestBody = concatBlobWithText(requestBody, crlf);
            }
        }
        
        // Add the closing boundary indicating the end of the multipart body
        requestBody = concatBlobWithText(requestBody, boundaryClose);
        
        // Return the final multipart details (content type and body as Blob)
        return new Map<String, Object>{
            'contentType' => contentType,
            'requestBody' => requestBody
        };
    } // End of buildMultipartBody method
    
    /**
* @description Retrieves ContentVersion records for valid IDs in the specified input list.
*
* @param contentVersionIds - A list that may contain IDs representing ContentVersion IDs.
* @return Map<Id, ContentVersion> - A map of ContentVersion records keyed by ID.
*/
    @TestVisible
    private static Map<Id, ContentVersion> retrieveContentVersions(List<Object> contentVersionIds) {
        // Validate input parameters and return an empty map if invalid
        if (INS_Utils.isEmpty(contentVersionIds)) {
            return new Map<Id, ContentVersion>();
        }
        
        // Extract and store valid ContentVersion IDs from the input list
        Set<Id> contentVersionIdSet = new Set<Id>();
        for (Object cvId : contentVersionIds) {
            if (cvId instanceof Id) {
                contentVersionIdSet.add((Id) String.valueOf(cvId));
            }
        }
        
        // Return an empty map if there are no valid IDs
        if (contentVersionIdSet.isEmpty()) {
            return new Map<Id, ContentVersion>();
        }
        
        // Query and return ContentVersions keyed by Id
        return new Map<Id, ContentVersion>([
            SELECT Id, VersionData, PathOnClient
            FROM ContentVersion
            WHERE Id IN :contentVersionIdSet
            WITH USER_MODE
        ]);
    } // End of retrieveContentVersions method
    
    /**
* @description Builds the text form-field sections of the multipart body and returns them as a Blob.
*
* @param data - A map of simple form field names and their corresponding values.
* @param boundaryOpen - The opening boundary line for each section.
* @param crlf - The CRLF sequence to use between lines (e.g., "\r\n").
* @return Blob - A Blob containing the constructed text form-field sections.
*/
    @TestVisible
    private static Blob buildMultipartTextSectionBlob(Map<String, Object> data, String boundaryOpen, String crlf) {
        // Initialize the text form-field section as an empty String
        String multipartTextSection  = '';
        
        // Return early if there are no fields to process
        if (INS_Utils.isEmpty(data)) {
            return Blob.valueOf('');
        }
        
        // Append simple form fields if any exist
        if (!INS_Utils.isEmpty(data)) {
            for (String key : data.keySet()) {
                Object rawValue = data.get(key);
                
                // Skip null entries
                if (rawValue == null) {
                    continue;
                }
                
                // Serialize the field value to a JSON-formatted string
                String serialized = JSON.serialize(rawValue);
                
                // Perform a structural check to verify the string resembles JSON
                Boolean isValidJson = (serialized.startsWith('{') && serialized.endsWith('}')) || (serialized.startsWith('[') && serialized.endsWith(']'));
                
                // Normalize the value for multipart text field
                String fieldValue;
                
                // If the value resembles a JSON (Map or List), keep it exactly as serialized
                if (isValidJson) {
                    fieldValue = serialized;
                    
                    // If the value is a JSON-serialized string,
                    // remove the surrounding quotes so the multipart field contains plain text
                } else if (serialized.startsWith('"') && serialized.endsWith('"')) {
                    fieldValue = serialized.substring(1, serialized.length() - 1);
                    
                    // Otherwise, it's a primitive (number/boolean/null), i.e., already serialized correctly
                    // Use the serialized value for the multipart field content
                } else {
                    fieldValue = serialized;
                }
                
                // Build the multipart section for this field
                String partSection = boundaryOpen + 'Content-Disposition: form-data; name="' + key + '"' +
                    crlf + crlf + fieldValue + crlf;
                
                // Append this field's multipart section to the text portion of the body
                multipartTextSection += partSection;
            }
        }
        
        // Start the multipart body as a Blob from the text section
        return Blob.valueOf(multipartTextSection);
    } // End of buildMultipartTextSectionBlob method
    
    /**
* @description Concatenates two Blob values efficiently to build binary payloads (e.g., multipart bodies).
*
* @param source - The existing Blob to start from.
* @param target - The Blob to append to the end of the source.
* @return Blob - A Blob representing the concatenation of source followed by target.
*/
    @TestVisible
    private static Blob concatBlobs(Blob source, Blob target) {
        // Check if the source Blob is null or empty and return the target (or an empty Blob if the target is null)
        if (INS_Utils.isEmpty(source)) {
            return (target == null ? Blob.valueOf('') : target);
        }
        
        // Check if the target Blob is null or empty and return the source unchanged
        if (INS_Utils.isEmpty(target)) {
            return source;
        }
        
        // Concatenate by converting both Blobs to hex strings, joining them, then converting back to a Blob
        String hex = EncodingUtil.convertToHex(source) + EncodingUtil.convertToHex(target);
        return EncodingUtil.convertFromHex(hex);
    } // End of concatBlobs method
    
    /**
* @description Concatenates a text part with an existing Blob to help build binary payloads (e.g., multipart bodies).
*
* @param source - The existing Blob to extend.
* @param textPart - The text to concatenate with the Blob.
* @return Blob - A Blob representing the concatenation of source followed by textPart.
*/
    @TestVisible
    private static Blob concatBlobWithText(Blob source, String textPart) {
        // Convert the text part to a Blob, using an empty Blob when the text is null
        Blob target = (textPart == null) ? Blob.valueOf('') : Blob.valueOf(textPart);
        
        // Concatenate the source Blob with the text Blob
        return concatBlobs(source, target);
    } // End of concatBlobWithText method
    
    /**
* @description Safely parses an HTTP response body. If the body contains valid JSON,
*              the deserialized value is returned. Otherwise, the original string is returned.
*
* @param rawBody - The raw HTTP response body as a String. May be null or blank.
* @return Object - The parsed JSON value or the original body text.
*/
    @TestVisible
    private static Object parseResponseBody(String rawBody) {
        // Return the body unchanged if it is null or empty after trimming
        if (String.isBlank(rawBody?.trim())) {
            return rawBody;
        }
        
        try {
            // If the code is running in a test context and the trigger exception flag is set, simulate a general exception
            if (Test.isRunningTest() && shouldTriggerException) {
                throw new TestSimulationException('Simulated exception for testing');
            }
            
            // Try to parse the string into an untyped object
            return JSON.deserializeUntyped(rawBody);
        } catch (JSONException e) {
            // If parsing fails with JSON-specific parsing error, return the original body
            return rawBody;
        } catch (Exception e) {
            // If parsing fails, return the original body
            return rawBody;
        }
    } // End of parseResponseBody method
    
    /**
* @description Creates an Integration Log record using the provided callout details, request, and response data.
*
* @param calloutIdentifier - The Callout identifier (e.g., endpoint URL or 'callout:namedcredential').
* @param requestObject - The request body as a generic object.
* @param responseObject - The response JSON as a generic object.
* @param procedureApiName - The API name of the Integration Procedure that initiated the callout, in the format 'Type_SubType'.
* @return Integration_Logs__c - The created Integration_Logs__c record, or null if the input is invalid or creation is not permitted.
*/
    public static Integration_Logs__c createIntegrationLog(
        String calloutIdentifier,
        Object requestObject,
        Object responseObject,
        String procedureApiName
    ) {
        // Validate input parameters and return null if invalid
        if (requestObject == null || responseObject == null) {
            return null;
        }
        
        // Serialize request and response objects to JSON strings
        String requestString = JSON.serialize(requestObject);
        String responseString = JSON.serialize(responseObject);
        
        // Initialize variables for response parsing
        Map<String, Object> responseMap = new Map<String, Object>();
        String status = 'Unknown'; // Default status
        String statusCode;
        String statusMessage;
        String responseBody;
        
        try {
            // Attempt to deserialize the response JSON into a Map
            responseMap = (Map<String, Object>) JSON.deserializeUntyped(responseString);
            
            // Extract specific fields from the response map if they exist
            status = getValueFromMap(responseMap, 'status', status);
            statusCode = getValueFromMap(responseMap, 'statusCode', null);
            statusMessage = getValueFromMap(responseMap, 'statusMessage', null);
            responseBody = getValueFromMap(responseMap, 'body', null);
        }
        catch (Exception e) {
            // Handle unexpected structure if response is not a Map<String, Object>
            System.debug(LoggingLevel.ERROR, 'Failed to deserialize response into Map<String, Object>: ' + e.getMessage());
        }
        
        // Check if the Integration_Logs__c SObject is createable
        if (!Integration_Logs__c.getSObjectType().getDescribe().isCreateable()) {
            return null;
        }
        
        // Insert new Integration Log record
        Id insuranceLogRecordTypeId  = INS_Utils.getRecordTypeId('Integration_Logs__c', 'Insurance');
        Integration_Logs__c log = new Integration_Logs__c(
            RecordTypeId = insuranceLogRecordTypeId,
            ClassName__c = 'INS_RemoteActionHandler',
            MethodName__c = 'createIntegrationLog',
            Endpoint__c = calloutIdentifier?.abbreviate(254) ?? 'Unknown',
            Request__c = requestString?.abbreviate(50000),
            Response__c = responseBody != null ? responseBody : responseString?.abbreviate(50000),
            Status__c = status,
            Status_Code__c = statusCode,
            Status_Message__c = statusMessage,
            Source__c = procedureApiName?.abbreviate(254) ?? 'Unknown'
        );
        // SYSTEM_MODE is used to bypass user-level sharing and CRUD restrictions for reliable email processing
        Database.insert(log, AccessLevel.SYSTEM_MODE);
        
        // Return the inserted Integration Log record
        return log;
    } // End of createIntegrationLog method
    
    /**
* @description Retrieves a value from the provided map using the specified key, 
*              or returns the default value if the key is missing or the value is null.
*
* @param inputMap - A map containing key-value pairs to search.
* @param key - The key to look up in the map.
* @param defaultValue - The value to return if the key is missing or null.
* @return String - The value associated with the key, or the default value if the key is missing or the value is null.
*/
    private static String getValueFromMap(Map<String, Object> inputMap, String key, String defaultValue) {
        // Return value as string if the key is present and not null, otherwise returns the default value
        return inputMap?.get(key) != null ? String.valueOf(inputMap.get(key)) : defaultValue;
    } // End of getValueFromMap method
    
    /**
* @description Custom exception class used to simulate general exceptions during test execution.
*/
    public class TestSimulationException extends Exception {}
}