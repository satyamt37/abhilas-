/*<!--
- @author  CAT FI
- @date    6 JUNE 2023
- @group 
-
- @description
- This class is a publisher (server) for 
- @log
- =======================================================================================
- Date            Developer                         Description       
- =======================================================================================
- 14 APR 2026     PERF  (Dan Mallerdino)         Initial Creation
-->*/
@RestResource(urlMapping='/accounts/internationalProcess')
global with sharing class API_CVR_AccountsInternationalProcess {
    public static String TestResponseType =''; 
    @HttpPost
    global static void doPost() {
        
        //Initial Variable Definitionss
        CVR_API_Settings__mdt countryRecordMetadata = new CVR_API_Settings__mdt();
        TA_Country__c countryRecord = new TA_Country__c();
        String statusToReturn ='400'; //Default Bad Request
        //RestResponse res = new RestResponse();
        RestResponse res = RestContext.response;
        res.addHeader('Content-Type', 'application/json');
        
        //Request Variable Definitions
        String requestAccountNumber;
        String requestCountryCode;
        String requestCustomerName;
        String requestCustomerOrganizationIdentifier;
        String requestDealerCode;
        String requestOriginApplicationName;
        String requestOriginApplicationUserName;
        String requestUserEmail;
        String requestUserName;
        String requestCatrecId;
        	
        API_Error_Handling.ErrorWrapper errw = new API_Error_Handling.ErrorWrapper();
        List<API_Error_Handling.ErrDetail> errdl = new List<API_Error_Handling.ErrDetail>();
        API_Error_Handling.ErrDetail errd = new API_Error_Handling.ErrDetail();
        errd.subCode = null;
        errd.field = null;
        errd.message = null;
        errdl.add(errd);
        errw.details= errdl;

        //Transform Request into JSON String
        RestRequest req = RestContext.request;
        RequestWrapper reqw = (RequestWrapper)JSON.deserialize(RestContext.request.requestBody.toString(), RequestWrapper.class);

        //Begin Validation
            //Check Country Code -> Config Query
            countryRecordMetadata = GC_RR_PCC_Controller.grabCountryCode(reqw.countryCode);
            if(countryRecordMetadata != null){
                countryRecord = GC_RR_PCC_Controller.checkCountryConfig(countryRecordMetadata.Label);
            }

        //Apply Request Variables
        requestAccountNumber = reqw.accountNumber;
        requestCountryCode = reqw.countryCode; //Required
        requestCustomerName = reqw.customerName; //Required
        requestCustomerOrganizationIdentifier = reqw.customerOrganizationIdentifier; //Required
        requestDealerCode = reqw.dealerCode;
        requestOriginApplicationName = reqw.originApplicationName;
        requestOriginApplicationUserName = reqw.originApplicationUserName;
        requestUserEmail = reqw.userEmail; //Required
        requestUserName = reqw.userName;
        requestCatrecId = reqw.catrecId; //Required
        
        if(String.isBlank(requestCountryCode) || String.isBlank(requestCustomerName) || String.isBlank(requestCustomerOrganizationIdentifier) || String.isBlank(requestUserEmail) || String.isBlank(requestCatrecId)){
            errw.code = 400.009;
            errw.description = 'Missing Mandatory fields.';
            res.statusCode = 400;
            res.responseBody = Blob.valueOf(JSON.serialize(errw, false));
            errorWrapperHandler(errw.code, errw.description);
        }
        else{
            if(!Pattern.matches('^[a-zA-Z0-9+_.-]+@[a-zA-Z0-9-]+(\\.\\w{2,3})+$', requestUserEmail)){
                errw.code = 400.004;
                errw.description = 'Invalid User Email.';
                res.statusCode = 400;
                res.responseBody = Blob.valueOf(JSON.serialize(errw, false));
                errorWrapperHandler(errw.code, errw.description);
            }
            else{
                res = RestContext.response;
                res.addHeader('Content-Type', 'application/json');
                //Check if API is enabled
                if(countryRecord != null){
                    String ResponseType = 'Success';//Sample value, replace with controller class method call.
                    if(Test.isRunningTest()){
                        ResponseType = TestResponseType;
                    }
                    if(ResponseType == 'Unable to get the rewards balance.'){
                        errw.code = 404.001;
                        errw.description = String.valueOf(ResponseType).escapeHtml4();
                        res.statusCode = 400;
                        String santizedResponse = String.escapeSingleQuotes(JSON.serialize(errw, false));
                        res.responseBody = Blob.valueOf(santizedResponse);
                        errorWrapperHandler(400.001, String.valueOf(ResponseType).escapeHtml4());
                    }else if(ResponseType == 'Active CVR Account does not exist for the country.'){
                        errw.code = 400.102;
                        errw.description = String.valueOf(ResponseType).escapeHtml4();
                        res.statusCode = 400;
                        String santizedResponse = String.escapeSingleQuotes(JSON.serialize(errw, false));
                        res.responseBody = Blob.valueOf(santizedResponse);
                        errorWrapperHandler(400.102, String.valueOf(ResponseType).escapeHtml4());
                    } else if(ResponseType.contains('API_CVR_AccountsProcess')){
                        errw.code = 400.401;
                        errw.description = String.valueOf(ResponseType).escapeHtml4();
                        String santizedResponse = String.escapeSingleQuotes(JSON.serialize(errw, false));
                        res.responseBody = Blob.valueOf(santizedResponse);
                        res.statusCode = 400;
                        errorWrapperHandler(400.401, String.valueOf(ResponseType).escapeHtml4());
                    }else if(ResponseType == 'Generic Error'){
                        errw.code = 500;
                        errw.description = String.valueOf(ResponseType).escapeHtml4();
                        res.statusCode = 500;
                        res.responseBody = Blob.valueOf(JSON.serialize(errw, false));
                        errorWrapperHandler(500, String.valueOf(ResponseType).escapeHtml4());
                    } else {//No Errors returned. Success Log
                        res.statusCode = 200;
                            res.responseBody = Blob.valueOf(String.escapeSingleQuotes(ResponseType));
                        errorWrapperHandler(200, 'Success');
                    }
                } else if(countryRecord == null){
                    //Bad Country Error Message
                    errw.code = 400.001;
                    errw.description = 'Invalid Country Code. The country code is not supported for PCC enrolment.';
                    res.statusCode = 400;
                    res.responseBody = Blob.valueOf(JSON.serialize(errw, false));
                    errorWrapperHandler(errw.code, errw.description);
                } else{
                    //Default Error Message
                    errw.code = 500;
                    errw.description = 'Could Not parse Country';
                    res.statusCode = 500;
                    res.responseBody = Blob.valueOf(JSON.serialize(errw, false));
                    errorWrapperHandler(errw.code, errw.description);
                }
            }
        }
    }

    //Need to add Request body, potentially more error information if needed.
    public static void errorWrapperHandler(Decimal errorCode, String errorDescription){
         // Class and Method Definitions 
        String className = 'API_CVR_AccountsInternationalProcess';
        String methodName = 'doPost';
        // Capture Response Time Start
        long startTime = System.currentTimeMillis();
        String operation;
        String status;
        String message;
        String statusCode; 
        Integer responseTime; 
        long endTime = System.currentTimeMillis();

        operation = 'requestAction';
        status = string.valueOf(errorCode);
        message = errorDescription;
        statusCode = string.valueOf(errorCode);
        responseTime = (Integer)(endTime - startTime);
        API_CVR_Integration_Logs.log(className, methodName, operation, status, message, statusCode, responseTime); 
    }

    public class RequestWrapper{
        public String accountNumber;
        public String countryCode;
        public String customerName;
        public String customerOrganizationIdentifier;
        public String dealerCode;
        public String originApplicationName;
        public String originApplicationUserName;
        public String userEmail;
        public String userName;
        public String catrecId;

        public RequestWrapper(){}
    }
}