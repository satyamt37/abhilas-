/**
 * @description Handler class for Account Search and Balance retrieval operations.
 * This class processes REST requests for account search and balance information,
 * supporting multiple countries and different API integrations (TSYS and Fiserv).
 * @author Rajesh Meda
 * @date 2025-01-22
 * 05 JUNE 2025     Rajesh Meda     Referenced Fiserv Utility Class methods to handle amount fields data, date fields data and account prefix
 * 06 JUNE 2025     Rajesh Meda     As per US-70144 replaced the existing getAccountDetails api is replaced by Fiserv_RelationshipInquiry api.
 * 24 NOV 2025      Clay Phillips   As per US-85800, added an additional call for TSYS accounts to grab their statuses for block codes
 */

public with sharing class GC_CA_AccountBalanceHandler {
    public static final String TSYS_SERVICE = 'TSYS';
    public static final String FISV_SERVICE = 'FISV';

    /**
     * @description Retrieves account balance based on country and account information.
     * Routes requests to appropriate API based on country code (AU - Fiserv; Default - TSYS)
     * @param paramMap Map containing the following parameters:
     *        - accountNumber (String): The account number to query
     *        - accountCountry (String): The country code (e.g., 'AU' for Australia)
     *        - scheme (String): The payment scheme (Optional)
     *        - panEncryption (String): The PAN encryption value (Optional)
     * @return AccountBalanceResponse Standardized response containing:
     *         - availableCredit: Available credit balance
     *         - creditLimit: Maximum credit limit (for Fiserv responses)
     *         - isSuccess: Whether the request was successful
     *         - statusCode: HTTP status code of the response
     *         - errorMessage: Error details if the request failed
     * @throws Exception If there's an error processing the request or calling the APIs
     */
    public static AccountBalanceResponse getAccountBalance(Map<String, Object> paramMap) {
        AccountBalanceResponse response = new AccountBalanceResponse();
        
        try {
            // Validate required parameters
            if (paramMap == null || paramMap.isEmpty()) {
                return buildErrorResponse(400, 'Request Body Parameters cannot be null or empty');
            }
            
            boolean isSDS = paramMap.containsKey('isSameDaySale') ? (boolean)paramMap.get('isSameDaySale') : false;

            //US 91683 Start
            if(isSDS == true){
                String token = (String)paramMap.get('token');
                if (String.isBlank(token)) {
                    return buildErrorResponse(400, 'Token is required');
                }

                // Decrypting the token
                String decryptedString = MCF_EncryptionUtility.decryptAndValidateToken(token);
                Map<String, Object> paramAccNo = (Map<String, Object>) JSON.deserializeUntyped(decryptedString);
                
                paramMap.put('accountNumber', paramAccNo.get('cardNumber'));
                paramMap.put('accountCountry', paramAccNo.get('country'));
            }
            //US 91683 End

            String accountNumber = (String)paramMap.get('accountNumber');
            String accountCountry = (String)paramMap.get('accountCountry');
            
            if (String.isBlank(accountNumber)) {
                return buildErrorResponse(400, 'Account number is required');
            }
            //accountCountry fallback value (current user - Portal_Country__c or LocalSideKey) in case of no accountCountry value received from API or LWC.
            if (String.isBlank(accountCountry)) {
                accountCountry = GC_Utility.currentUserCountry;
            }
            
            //US 91683 Start
            List<Account> lstAccount = null;

            //In a real SDS scenario where the account doesn't exist yet in Salesforce, the soql query in line 56 would always fail
            //since the account isn't there. The callout would still happen though because isSDS is true. 
            //This method is secure since it needs an encrypted token in an SDS scenario.
            if(isSDS == false){
                //make sure user has access to the account
                lstAccount = [SELECT Id, AccountNumber FROM Account WHERE AccountNumber = :accountNumber WITH USER_MODE]; 
            }
            //US 91683 End          

            if((lstAccount == null || lstAccount.isEmpty()) && !isSDS){
                return null;
            } else {
                GC_CA_Country_API_Configuration__mdt countryConfig = API_POS_Utility.getCountryAPIConfigs(accountCountry);
                //57981 - For AU Calling Fiserv - Account Detail Inquiry API for Account details.
                if(countryConfig?.API_Service_Name__c == API_POS_Constants.FISV_SERVICE) {
                    response = getFISVAccountBalance(paramMap);
                } else {
                    response = getTSYSAccountBalance(accountNumber);
                }

                // US 31814 Start
                response.countryCode = accountCountry;
                response.evaluateBlockCodes = countryConfig.Evaluate_Account_Block_Codes__c;
                // US 31814 End

                // US 85800 Start
                if(countryConfig?.API_Service_Name__c == API_POS_Constants.TSYS_SERVICE && response.evaluateBlockCodes == true && isSDS == false){
                    GC_CA_Web_TSYS_GetAccountStatus.WebResponse webResp = GC_CA_Web_TSYS_GetAccountStatus.getAccountStatus(paramMap);
                    GC_CA_Web_TSYS_GetAccountStatus.AccountStatusResponse statusResponse = (GC_CA_Web_TSYS_GetAccountStatus.AccountStatusResponse) JSON.deserialize(webResp.response, GC_CA_Web_TSYS_GetAccountStatus.AccountStatusResponse.class);
                    response.statuses = statusResponse.status;
                }
                // US 85800 End
            }
        } catch (Exception e) {
            throw e;
        }
        return response;
    }

    /**
     * @description Retrieves account balance information using Fiserv's Account Detail Inquiry API.
     * @param paramMap Map containing the following parameters:
     *        - accountNumber (String): The account number to query
     *        - accountCountry (String): The country code
     *        - scheme (String): The payment scheme
     *        - panEncryption (String): The PAN encryption value
     * @return AccountBalanceResponse containing:
     *         - creditLimit: Maximum credit limit from Fiserv
     *         - availableCredit: Available credit balance
     *         - isSuccess: API call success status
     *         - statusCode: HTTP status code
     * @throws Exception If there's an error in API communication or response parsing
     */
    private static AccountBalanceResponse getFISVAccountBalance(Map<String, Object> paramMap) {
        AccountBalanceResponse response = new AccountBalanceResponse();
       
        /*GC_CA_Web_Fiserv_GetAccountDetails.WebResponse webResp = 
            GC_CA_Web_Fiserv_GetAccountDetails.getAccountDetails(paramMap);*/
        //US-70144 replacing Fiserv Get Account details API with Fiserv related accounts - Relationship Inquiry API
        GC_CA_Web_Fiserv_RelationshipInquiry.WebResponse webResp = GC_CA_Web_Fiserv_RelationshipInquiry.getRelatedAccountsInfo(paramMap);
        
        response.isSuccess = webResp?.isSuccess;
        response.statusCode = webResp?.statusCode;
        // system.debug('**webResp***'+webResp);
        if (webResp?.response != null && webResp.isSuccess) {
            try {
                Map<String, Object> fiservAcctDetailRespMap = (Map<String, Object>)JSON.deserializeUntyped(webResp.response);

                response.creditLimit = (String)fiservAcctDetailRespMap.get('crlim');
                response.availableCredit = (String)fiservAcctDetailRespMap.get('otbOpenToBuy');//74317 Updated mapping to show credit available from new field in fiserv response.
                
                // US 31814 Start
                if(fiservAcctDetailRespMap.get('blockCode1') != null){
                    response.blockCode1 = (String)fiservAcctDetailRespMap.get('blockCode1');
                } else{
                    response.blockCode1 = null;
                }

                if(fiservAcctDetailRespMap.get('blockCode1Priority') != null){
                    response.blockCode1Priority = (String)fiservAcctDetailRespMap.get('blockCode1Priority');
                } else{
                    response.blockCode1Priority = null;
                }
                
                if(fiservAcctDetailRespMap.get('blockCode2') != null){
                    response.blockCode2 = (String)fiservAcctDetailRespMap.get('blockCode2');
                } else{
                    response.blockCode2 = null;
                }
                
                if(fiservAcctDetailRespMap.get('blockCode2Priority') != null){
                    response.blockCode2Priority = (String)fiservAcctDetailRespMap.get('blockCode2Priority');
                } else{
                    response.blockCode2Priority = null;
                }
                // US 31814 End
            } catch (Exception e) {
                //System.debug(LoggingLevel.Error, 'Exception Message:' + e.getMessage() + ' Cause:' +e.getCause() + ' Stack Trace:' + e.getStackTraceString());
                throw e;
            }
        }
        
        return response;
    }

    /**
     * @description Retrieves account balance information using TSYS's Get Account Info By Card API.
     * @param accountNumber The account number/card number for the TSYS API call
     * @return AccountBalanceResponse containing:
     *         - availableCredit: Available credit balance from TSYS
     *         - isSuccess: API call success status
     *         - statusCode: HTTP status code
     * @throws Exception If there's an error in API communication or response processing
     */
    private static AccountBalanceResponse getTSYSAccountBalance(String accountNumber) {
        AccountBalanceResponse response = new AccountBalanceResponse();
        Map<String, Object> paramMap = new Map<String, Object>{
            'cardNumber' => accountNumber
        };
        
        GC_CA_Web_GetGeneralBalance.webResponse checkRes = 
            GC_CA_Web_GetGeneralBalance.getAcctInfoByCard(paramMap);
        
        response.isSuccess = checkRes?.isSuccess;
        response.statusCode = checkRes?.statusCode;

        if (checkRes?.resp?.availableBalanceInformation?.availableBalance != null) {
            response.availableCredit = 
                String.valueOf(checkRes.resp.availableBalanceInformation.availableBalance.value);
            response.currencyCode  = 
                String.valueOf(checkRes.resp.availableBalanceInformation.availableBalance.currencyv);
        } else {
            response.availableCredit = '0';
        }
        if (checkRes?.resp?.availableBalanceInformation?.availableBalanceAtPosting != null) {
            response.creditLimit  = 
                String.valueOf(checkRes.resp.availableBalanceInformation.availableBalanceAtPosting.value);
        }
        // System.debug('response '+response);
        return response;
    }

    /**
     * @description Constructs a standardized error response object.
     * @param statusCode HTTP status code for the error
     * @param errorMessage Detailed error message describing the issue
     * @return AccountBalanceResponse with:
     *         - isSuccess: Set to false
     *         - statusCode: Provided HTTP status code
     *         - errorMessage: Provided error message
     */
    private static AccountBalanceResponse buildErrorResponse(Integer statusCode, String errorMessage) {
        AccountBalanceResponse response = new AccountBalanceResponse();
        response.isSuccess = false;
        response.statusCode = statusCode;
        response.errorMessage = errorMessage;
        return response;
    }
        
    /**
     * @description Wrapper class that standardizes balance response across different APIs.
     * Provides a consistent structure for balance information regardless of the source API.
     * @property availableCredit The available credit balance
     * @property creditLimit The maximum credit limit (primarily for Fiserv responses)
     * @property isSuccess Indicates if the API call was successful
     * @property statusCode HTTP status code of the response
     * @property errorMessage Details of any error that occurred
     */
    public class AccountBalanceResponse {
        public String availableCredit { get; set; }
        public String creditLimit { get; set; }
        public String currencyCode { get; set; }
        public Boolean isSuccess { get; set; }
        public Integer statusCode { get; set; }
        public String errorMessage { get; set; }

        // US 31814 Start
        public String countryCode { get; set; } //needed so we don't need to do another query to get this in GC_CPC_SearchController
        public Boolean evaluateBlockCodes { get; set; }
        public String blockCode1 { get; set; }
        public String blockCode1Priority { get; set; }
        public String blockCode2 { get; set; }
        public String blockCode2Priority { get; set; }
        // US 31814 End

        // US 85800 Start
        public List<GC_CA_Web_TSYS_GetAccountStatus.Status> statuses {get;set;} //Only applies to TSYS
        // US 85800 End
    }
}