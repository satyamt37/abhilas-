/*<!--
- @author  CAT FI Perficient
- @date    10 AUGUST 2023
- @group 
-
- @description
- This is a handler class for GetAvailableBalance web services used by both ERP and PCC
- @log
- =======================================================================================
- Date          Developer                               Description       
- =======================================================================================
- 10 AUG 2023   CAT FI Perficient (Sean Begna)          Initial Creation
-->*/
public with sharing class API_CPC_GET_AvailableBalance_Handler {

  /*  public class ResponseWrapper {
        public String accountId; //This is for PCC
        public String accountRowId; //This is for Dealer
        public String accountBalance;
        public String accountCurrencyCode;
        public String code;
        public String description;
        public list<ErrorDetails> details;
    }

    public class ErrorDetails {
        public String subCode;
        public String field;
        public String message;
    }
    
    public static void handle(RestRequest req, RestResponse rsp, Boolean dealerRequest) {
        List<ErrorDetails> lstErrorDetails = new List<ErrorDetails>();
        rsp.addHeader('Content-Type', 'application/json');
        System.debug('***req**' + req);
        String requestURI = req.requestURI;
        String acctNumber = requestURI != '' ? requestURI.substringAfterLast('/') : '';
        Integer acctNumberlen = acctNumber != '' ? acctNumber.length() : 0;
        ResponseWrapper oResponseWrapper = new ResponseWrapper();
        
        if (acctNumberlen != 16 && acctNumber != '') {
            rsp.statusCode = 400;
            generateErrorDetails(lstErrorDetails,oResponseWrapper,'400','400.1','account Number','Bad request : Cat Credit Account number is not 16 digits');
            rsp.responseBody = Blob.valueOf(JSON.serialize(oResponseWrapper, true));
            return;
        }
        if (acctNumber == '') {
            generateErrorDetails(lstErrorDetails,oResponseWrapper,'400','400.1','account Number','Bad Request : Cat Credit Account number is blank');
            rsp.statusCode = 400;
            rsp.responseBody = Blob.valueOf(JSON.serialize(oResponseWrapper, true));
            return;
        }
        String originApplicationName = req.params.get('originApplicationName');
        if (String.isBlank(originApplicationName)) {
            generateErrorDetails(lstErrorDetails,oResponseWrapper,'400','400.1','Origin Application Name','Bad Request : Origin Application Name is blank');
            rsp.statusCode = 400;
            rsp.responseBody = Blob.valueOf(JSON.serialize(oResponseWrapper, true));
            return;
        }
        String originApplicationUsername = req.params.get('originApplicationUsername');
        if (String.isBlank(originApplicationUsername)) {
            generateErrorDetails(lstErrorDetails,oResponseWrapper,'400','400.1','Origin Application Username','Bad Request : Origin Application Username is blank');
            rsp.statusCode = 400;
            rsp.responseBody = Blob.valueOf(JSON.serialize(oResponseWrapper, true));
            return;
        }

        List<Account> lstAcc = [
            SELECT Id, CPC_Prepaid_Credit_Account_Balance__c, CurrencyIsoCode
            FROM Account
            WHERE AccountNumber = :acctNumber
            AND RecordType.Name = 'Cat Credit Account Type' WITH USER_MODE 
            LIMIT 1
        ];

        if (lstAcc.isEmpty()) {
            rsp.statusCode = 404;
            generateErrorDetails(lstErrorDetails,oResponseWrapper,'400','404.1','account Number','Bad Request : Cat Credit Account number not found');
            rsp.responseBody = Blob.valueOf(JSON.serialize(oResponseWrapper, true));
            return;
        }

        // TODO: Dealer ERP API doesn't require 'userEmail' at the moment. It may change, though.
        if (dealerRequest) {
            Decimal availableBalance = lstAcc[0].CPC_Prepaid_Credit_Account_Balance__c;
            oResponseWrapper.accountRowId = lstAcc[0].Id;
            oResponseWrapper.accountBalance = availableBalance != null ? String.valueOf(availableBalance) : '0';
            oResponseWrapper.accountCurrencyCode = lstAcc[0].CurrencyIsoCode;
        } else {
            String userEmail = req.params.get('userEmail');
            if (String.isBlank(userEmail)) {
                generateErrorDetails(lstErrorDetails,oResponseWrapper,'400','400.1','user Email','Bad Request : Email Address is blank');
                rsp.statusCode = 400;
                rsp.responseBody = Blob.valueOf(JSON.serialize(oResponseWrapper, true));
                return;
            }
            if (!userEmail.contains('@')) {
                generateErrorDetails(lstErrorDetails,oResponseWrapper,'400','400.1','user Email','Bad Request: Email address \'' + userEmail + '\' is not formatted correctly');
                rsp.statusCode = 400;
                rsp.responseBody = Blob.valueOf(JSON.serialize(oResponseWrapper, true));
                return;
            }

            List<Contact> lstContact = [
                SELECT Id, Account.CPC_Prepaid_Credit_Account_Balance__c, AccountId, Account.CurrencyIsoCode, Account.AccountNumber, Inactive__c
                FROM Contact 
                WHERE Email = : String.escapeSingleQuotes(userEmail) WITH USER_MODE  
            ];
            
            if (lstContact.isEmpty()) {
                rsp.statusCode = 400;
                generateErrorDetails(lstErrorDetails,oResponseWrapper,'400','400.3','user email','Bad Request : user email not found');
                rsp.responseBody = Blob.valueOf(JSON.serialize(oResponseWrapper, true));
                return;
            }
    
            Boolean isInactiveContact = false;
            if (!lstContact.isEmpty()) {
                for (Contact con : lstContact) {
                    try {
                        if (!con.Inactive__c && (con.AccountId == lstAcc[0].Id)) {
                            oResponseWrapper.accountId = con.accountId;
                            oResponseWrapper.accountBalance = con.account.CPC_Prepaid_Credit_Account_Balance__c != null ? String.valueOf(con.account.CPC_Prepaid_Credit_Account_Balance__c) : '0';
                            oResponseWrapper.accountCurrencyCode = con.account.CurrencyIsoCode;
                            isInactiveContact = false;
                            break;
                        } else {
                            isInactiveContact = true;
                        }
                        
                    } catch(exception e) {
                        //Error response
                        rsp.statusCode = 400;
                        generateErrorDetails(lstErrorDetails,oResponseWrapper,'400','500.1','Uncaught error', e.getMessage());
                        rsp.responseBody = Blob.valueOf(JSON.serialize(oResponseWrapper, true));
                        return;
                    }
                    
                }
                if (isInactiveContact) {
                    generateErrorDetails(lstErrorDetails,oResponseWrapper,'400','401.1','user email','Unauthorized user email');
                    rsp.statusCode = 400;
                    rsp.responseBody = Blob.valueOf(JSON.serialize(oResponseWrapper, true));
                    return;
                }
            }
        }

        //Success
        rsp.statusCode = 200;
        rsp.responseBody = Blob.valueOf(JSON.serialize(oResponseWrapper, true)); 
        
    }
    
    private static ResponseWrapper generateErrorDetails(
        List<ErrorDetails> lstErrorDetails,
        ResponseWrapper oResponseWrapper,
        String code,
        String subcode,
        String field,
        String message
    ) {
        oResponseWrapper.code = code;
        oResponseWrapper.description = 'There were problems with your request. See details for help.';
        ErrorDetails oDetails = new ErrorDetails();
        oDetails.subCode = subcode;
        oDetails.field = field;
        oDetails.message = message;
        lstErrorDetails.add(oDetails);
        oResponseWrapper.details = lstErrorDetails;
        return oResponseWrapper;
    } */
}