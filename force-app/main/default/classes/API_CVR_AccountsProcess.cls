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
- 1 NOV 2023     CAT FI  (Santhosh Saravanan)         Initial Creation
-1  DEC 2023      PERF (Dan Mallerdino)      Updates for Validate API
-20 JUN 2024	 CAT FI (Javier Castellon Villanueva) Intern Project
-->*/
@RestResource(urlMapping='/accounts/process')
global with sharing class API_CVR_AccountsProcess {
    public static String TestResponseType =''; 
    @HttpPost
    global static void doPost() {
        // Capture Response Time Start
        long startTime = System.currentTimeMillis();
        String operation;
        String status;
        String message;
        String statusCode; 
        Integer responseTime; 
        
        //Initial Variable Definitionss
            CVR_API_Settings__mdt countryRecordMetadata = new CVR_API_Settings__mdt();
            TA_Country__c countryRecord = new TA_Country__c();
            String statusToReturn ='400'; //Default Bad Request
            //RestResponse res = new RestResponse();
            RestResponse res = RestContext.response;
        	res.addHeader('Content-Type', 'application/json');
        
         // Class and Method Definitions (Intern Project)
            String className = 'API_CVR_AccountsProcess';
            String methodName = 'doPost';
        
        //Request Variable Definitions
            String requestAction;
            String requestCustomerName;
            String requestCountryCode;
            String requestCustomerOrginizationIdentifier;
            String requestDealerCode;
            String requestOriginApplicationName;
            String requestRedeemTotalCombinedCreditsBalance;
            String requestCatVantageRewardsPoints;
            String requestCatCreditsAmount;
            String requestOriginApplicationUserName;
            String requestUserEmail;
            String requestUserName;
            String requestCatrecId;
            List<String> requestDealerCustomerNumbers = new List<String>();
        	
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
            requestAction = reqw.action;
            requestCustomerName = reqw.customerName;
            requestCountryCode = reqw.countryCode;
            requestCustomerOrginizationIdentifier = reqw.customerOrganizationIdentifier;
            requestDealerCode = reqw.dealerCode;
            requestOriginApplicationName = reqw.originApplicationName;
            requestRedeemTotalCombinedCreditsBalance = reqw.redeemTotalCombinedCreditsBalance;
            requestCatVantageRewardsPoints = reqw.catVantageRewardsPoints;
            requestCatCreditsAmount = reqw.catCreditsAmount;
            requestOriginApplicationUserName = reqw.originApplicationUserName;
            requestUserEmail = reqw.userEmail;
            requestUserName = reqw.userName;
            requestCatrecId = reqw.catrecId;
            requestDealerCustomerNumbers = reqw.dealerCustomerNumbers;
        
        if(String.isBlank(requestCustomerName) || String.isBlank(requestCountryCode) || String.isBlank(requestCustomerOrginizationIdentifier) || String.isBlank(requestDealerCode) || String.isBlank(requestUserEmail) || String.isBlank(requestCatrecId) || String.isBlank(requestAction) || (String.isBlank(requestRedeemTotalCombinedCreditsBalance) && requestAction == 'Redeem' )){
            errw.code = 400.009;
            errw.description = 'Missing Mandatory fields.';
            res.statusCode = 400;
            res.responseBody = Blob.valueOf(JSON.serialize(errw, false));
            long endTime = System.currentTimeMillis();
            operation = requestAction;
            status = string.valueOf(errw.code);
            message = errw.description;
            statusCode = string.valueOf(res.statusCode);
            responseTime = (Integer)(endTime - startTime);
            API_CVR_Integration_Logs.log(className, methodName, operation, status, message, statusCode, responseTime);
            
        }
        else{
            if(!Pattern.matches('^[a-zA-Z0-9+_.-]+@[a-zA-Z0-9-]+(\\.\\w{2,3})+$', requestUserEmail)){
                errw.code = 400.004;
                errw.description = 'Invalid User Email.';
                res.statusCode = 400;
                res.responseBody = Blob.valueOf(JSON.serialize(errw, false));
                long endTime = System.currentTimeMillis();
            	operation = requestAction;
            	status = string.valueOf(errw.code);
            	message = errw.description;
            	statusCode = string.valueOf(res.statusCode);
            	responseTime = (Integer)(endTime - startTime);
            	API_CVR_Integration_Logs.log(className, methodName, operation, status, message, statusCode, responseTime);
            }
            else{
                res = RestContext.response;
                res.addHeader('Content-Type', 'application/json');
                //Check if API is enabled
                //if(countryRecord != null && countryRecord.GC_RR_Enable_PCC_Enrollment_API__c != false){
                if(countryRecord != null && (!(requestAction == 'validate' && countryRecord.GC_RR_Enable_PCC_Validate_API__c) || !(requestAction == 'Redeem' && countryRecord.GC_RR_Enable_PCC_Redeem_API__c))){
                    //Check Request Action Parameter to confirm which process to follow
                    if(reqw.action == 'Validate' && countryRecord.GC_RR_Enable_PCC_Validate_API__c){
                        String ResponseType = GC_RR_AccountProcess_Validate_Controller.validateProcess(countryRecord, requestAction, requestCustomerName, requestCountryCode, requestCustomerOrginizationIdentifier, requestDealerCode, requestOriginApplicationName, requestRedeemTotalCombinedCreditsBalance, requestCatVantageRewardsPoints, requestCatCreditsAmount, requestOriginApplicationUserName, requestUserEmail, requestUserName, requestCatrecId, requestDealerCustomerNumbers);
                        if(Test.isRunningTest()){
                            ResponseType = TestResponseType;
                        }
                        if(ResponseType == 'Unable to get the rewards balance.'){
                            errw.code = 404.001;
                            errw.description = String.valueOf(ResponseType).escapeHtml4();
                            res.statusCode = 400;
                            String santizedResponse = String.escapeSingleQuotes(JSON.serialize(errw, false));
                            res.responseBody = Blob.valueOf(santizedResponse);
							long endTime = System.currentTimeMillis();
            				operation = requestAction;
            				status = string.valueOf(errw.code);
            				message = errw.description;
            				statusCode = string.valueOf(res.statusCode);
            				responseTime = (Integer)(endTime - startTime);
                            API_CVR_Integration_Logs.log(className, methodName, operation, status, message, statusCode, responseTime);
                        }else if(ResponseType == 'Active CVR Account does not exist for the country.'){
                            errw.code = 400.102;
                            errw.description = String.valueOf(ResponseType).escapeHtml4();
                            res.statusCode = 400;
                            String santizedResponse = String.escapeSingleQuotes(JSON.serialize(errw, false));
                            res.responseBody = Blob.valueOf(santizedResponse);
                            long endTime = System.currentTimeMillis();
                            operation = requestAction;
                            status = string.valueOf(errw.code);
                            message = errw.description;
                            statusCode = string.valueOf(res.statusCode);
                            responseTime = (Integer)(endTime - startTime);
                            API_CVR_Integration_Logs.log(className, methodName, operation, status, message, statusCode, responseTime);                            
                        } else if(ResponseType.contains('API_CVR_AccountsProcess')){
                            errw.code = 400.401;
                            errw.description = String.valueOf(ResponseType).escapeHtml4();
                            res.statusCode = 400;
                            String santizedResponse = String.escapeSingleQuotes(JSON.serialize(errw, false));
                            res.responseBody = Blob.valueOf(santizedResponse);
                            long endTime = System.currentTimeMillis();
                            operation = requestAction;
                            status = string.valueOf(errw.code);
                            message = errw.description;
                            statusCode = string.valueOf(res.statusCode);
                            responseTime = (Integer)(endTime - startTime);
                            API_CVR_Integration_Logs.log(className, methodName, operation, status, message, statusCode, responseTime);  
                        }else if(ResponseType == 'Generic Error'){
                            errw.code = 500;
                            errw.description = String.valueOf(ResponseType).escapeHtml4();
                            res.statusCode = 500;
                            res.responseBody = Blob.valueOf(JSON.serialize(errw, false));
                            long endTime = System.currentTimeMillis();
                            operation = requestAction;
                            status = string.valueOf(errw.code);
                            message = errw.description;
                            statusCode = string.valueOf(res.statusCode);
                            responseTime = (Integer)(endTime - startTime);
                            API_CVR_Integration_Logs.log(className, methodName, operation, status, message, statusCode, responseTime);  
                        } else {
                            res.statusCode = 200;
                            res.responseBody = Blob.valueOf(String.escapeSingleQuotes(ResponseType));
                            long endTime = System.currentTimeMillis();
                            operation = requestAction;
                            status = string.valueOf(res.statusCode);
                            message = 'Success';
                            statusCode = string.valueOf(res.statusCode);
                            responseTime = (Integer)(endTime - startTime);
                            API_CVR_Integration_Logs.log(className, methodName, operation, status, message, statusCode, responseTime);  
                        }
                    } 
                    else if(reqw.action == 'Redeem' && countryRecord.GC_RR_Enable_PCC_Redeem_API__c){
                        String ResponseType = API_CVR_AccountProcess_Redeem_Controller.validateProcess(countryRecord, requestAction, requestCustomerName, requestCountryCode, requestCustomerOrginizationIdentifier, requestDealerCode, requestOriginApplicationName, requestRedeemTotalCombinedCreditsBalance, requestCatVantageRewardsPoints, requestCatCreditsAmount, requestOriginApplicationUserName, requestUserEmail, requestUserName, requestCatrecId, requestDealerCustomerNumbers);
                        if(Test.isRunningTest()){
                            ResponseType = TestResponseType;
                        }
                        if(ResponseType == 'Only Primary User (Rewards Contact) of the CVR Account can redeem.'){
                            errw.code = 400.701;
                            errw.description = String.valueOf(ResponseType).escapeHtml4();
                            res.statusCode = 400;
                            String santizedResponse = String.escapeSingleQuotes(JSON.serialize(errw, false));
                            res.responseBody = Blob.valueOf(santizedResponse);
                            long endTime = System.currentTimeMillis();
                            operation = requestAction;
                            status = string.valueOf(errw.code);
                            message = errw.description;
                            statusCode = string.valueOf(res.statusCode);
                            responseTime = (Integer)(endTime - startTime);
                            API_CVR_Integration_Logs.log(className, methodName, operation, status, message, statusCode, responseTime);  
                        } else if (ResponseType == 'Insufficient Combined Cat Credits Balance'){
                            errw.code = 400.702;
                            errw.description = String.valueOf(ResponseType).escapeHtml4();
                            res.statusCode = 400;
                            String santizedResponse = String.escapeSingleQuotes(JSON.serialize(errw, false));
                            res.responseBody = Blob.valueOf(santizedResponse);
                            long endTime = System.currentTimeMillis();
                            operation = requestAction;
                            status = string.valueOf(errw.code);
                            message = errw.description;
                            statusCode = string.valueOf(res.statusCode);
                            responseTime = (Integer)(endTime - startTime);
                            API_CVR_Integration_Logs.log(className, methodName, operation, status, message, statusCode, responseTime);  
                        } else if (ResponseType == 'Cannot perform Redemption since multiple Cat Card accounts are linked to the CVR Account.'){
                        	errw.code = 400.703;
                            errw.description = String.valueOf(ResponseType).escapeHtml4();
                            res.statusCode = 400;
                            String santizedResponse = String.escapeSingleQuotes(JSON.serialize(errw, false));
                            res.responseBody = Blob.valueOf(santizedResponse);
                            long endTime = System.currentTimeMillis();
                            operation = requestAction;
                            status = string.valueOf(errw.code);
                            message = errw.description;
                            statusCode = string.valueOf(res.statusCode);
                            responseTime = (Integer)(endTime - startTime);
                            API_CVR_Integration_Logs.log(className, methodName, operation, status, message, statusCode, responseTime);  
                        } else if (ResponseType == 'Cannot perform Redemption since VIP Cat Card is linked to CVR Account.'){
                        	errw.code = 400.704;
                            errw.description = String.valueOf(ResponseType).escapeHtml4();
                            res.statusCode = 400;
                            String santizedResponse = String.escapeSingleQuotes(JSON.serialize(errw, false));
                            res.responseBody = Blob.valueOf(santizedResponse);
                            long endTime = System.currentTimeMillis();
                            operation = requestAction;
                            status = string.valueOf(errw.code);
                            message = errw.description;
                            statusCode = string.valueOf(res.statusCode);
                            responseTime = (Integer)(endTime - startTime);
                            API_CVR_Integration_Logs.log(className, methodName, operation, status, message, statusCode, responseTime);  
                        } else if (ResponseType == 'Active CVR Account does not exist for the country.'){
                            errw.code = 400.102;
                            errw.description = String.valueOf(ResponseType).escapeHtml4();
                            res.statusCode = 400;
                            String santizedResponse = String.escapeSingleQuotes(JSON.serialize(errw, false));
                            res.responseBody = Blob.valueOf(santizedResponse);
                            long endTime = System.currentTimeMillis();
                            operation = requestAction;
                            status = string.valueOf(errw.code);
                            message = errw.description;
                            statusCode = string.valueOf(res.statusCode);
                            responseTime = (Integer)(endTime - startTime);
                            API_CVR_Integration_Logs.log(className, methodName, operation, status, message, statusCode, responseTime);  
                        } else if(ResponseType == 'Failure'){
                            errw.code = 400.401;
                            errw.description = String.valueOf('Error in TSYS Van Generation Callout').escapeHtml4();
                            res.statusCode = 400;
                            String santizedResponse = String.escapeSingleQuotes(JSON.serialize(errw, false));
                            res.responseBody = Blob.valueOf(santizedResponse);
                            long endTime = System.currentTimeMillis();
                            operation = requestAction;
                            status = string.valueOf(errw.code);
                            message = errw.description;
                            statusCode = string.valueOf(res.statusCode);
                            responseTime = (Integer)(endTime - startTime);
                            API_CVR_Integration_Logs.log(className, methodName, operation, status, message, statusCode, responseTime);  
                        }
                        else {
                            res.statusCode = 200;
                            Object data = JSON.deserializeUntyped(ResponseType);
							String safeResponseType = JSON.serialize(data);
							res.responseBody = Blob.valueOf(safeResponseType); 
                        }
                    } else {
                        errw.code = 500;
                        errw.description = 'Could not parse Action';
                        res.statusCode = 500;
                        res.responseBody = Blob.valueOf(JSON.serialize(errw, false));
                        long endTime = System.currentTimeMillis();
                        operation = requestAction;
                        status = string.valueOf(errw.code);
                        message = errw.description;
                        statusCode = string.valueOf(res.statusCode);
                        responseTime = (Integer)(endTime - startTime);
                        API_CVR_Integration_Logs.log(className, methodName, operation, status, message, statusCode, responseTime);  
                    }
                } else if(countryRecord == null){
                    //Bad Country Error Message
                    errw.code = 400.001;
                    errw.description = 'Invalid Country Code. The country code is not supported for PCC enrolment.';
                    res.statusCode = 400;
                    res.responseBody = Blob.valueOf(JSON.serialize(errw, false));
                    long endTime = System.currentTimeMillis();
                    operation = requestAction;
                    status = string.valueOf(errw.code);
                    message = errw.description;
                    statusCode = string.valueOf(res.statusCode);
                    responseTime = (Integer)(endTime - startTime);
                    API_CVR_Integration_Logs.log(className, methodName, operation, status, message, statusCode, responseTime);  
                } else if(countryRecord.GC_RR_Enable_PCC_Enrollment_API__c == false){
                    //API Disabled Error Message
                    errw.code = 400.001;
                    errw.description = 'Invalid Country Code. The country code is not supported for PCC enrolment.';
                    res.statusCode = 400;
                    res.responseBody = Blob.valueOf(JSON.serialize(errw, false));
                    long endTime = System.currentTimeMillis();
                    operation = requestAction;
                    status = string.valueOf(errw.code);
                    message = errw.description;
                    statusCode = string.valueOf(res.statusCode);
                    responseTime = (Integer)(endTime - startTime);
                    API_CVR_Integration_Logs.log(className, methodName, operation, status, message, statusCode, responseTime); 
                } else{
                    //Default Error Message
                    errw.code = 500;
                    errw.description = 'Could Not parse Country';
                    res.statusCode = 500;
                    res.responseBody = Blob.valueOf(JSON.serialize(errw, false));
                    long endTime = System.currentTimeMillis();
                    operation = requestAction;
                    status = string.valueOf(errw.code);
                    message = errw.description;
                    statusCode = string.valueOf(res.statusCode);
                    responseTime = (Integer)(endTime - startTime);
                    API_CVR_Integration_Logs.log(className, methodName, operation, status, message, statusCode, responseTime); 
                }
            }
        }

    }

    public class RequestWrapper{
        public String action;//'Validate'
        public String customerName;//'Caterpillar INC'
        public String countryCode;//'US'
        public String customerOrganizationIdentifier;//'231435436678'
        public String dealerCode;
        public String originApplicationName;
        public String redeemTotalCombinedCreditsBalance;
        public String catVantageRewardsPoints;
        public String catCreditsAmount;
        public String originApplicationUserName;
        public String userEmail;
        public String userName;
        public String catrecId;
        public List<String> dealerCustomerNumbers;
        public RequestWrapper(){}
    }
    
    /*public class ErrorWrapper{
        public Decimal code;
        public String description;
        public ErrDetail details;
        public ErrorWrapper(){}
    }
    public class ErrDetail{
        public Decimal subCode;
        public String field;
        public String message;
        public ErrDetail(){}
    }*/
}