/**
 *  Created By      :   Niraj Baghele
 *  Created Date    :   11-JUN-2024
 *  Description     :   This class handles the Account Search by using accountNumber, after that send a MW call to TSYS and send a response to the PCC/eCommerce system
 * 
 *  Description     :   Initial Implementation.
 *******************************************************************************/
public with sharing class API_POS_AccountSearchCardHandler extends API_POS_AbstractHandler {

    // Handler for CatCard Commerce 
    /**
     * @Description: Handler for CatCard Commerce Account Search.
     *              Checks for required fields Based on URI and custom metadata API_Error_Messages__mdt , API_Error_Sub_Code__mdt.
     *              If any validation errors occur, generates appropriate error responses.
     *              If all validations pass, send a MW call to TSYS and send a response to the PCC/eCommerce system.
     *              
     * @param req The REST request object containing the request details.
     * @param rsp The REST response object used to generate responses.
     */
    public static List<Account> catCardCorporatelstAccount;
    public static void handle(RestRequest req, RestResponse rsp){
        try{
            API_POS_AbstractHandler.handle(req,rsp);
            
            if(API_POS_AbstractHandler.err != null){
                System.enqueueJob(new IntegrationLogQueueable(req,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'validation error'));
                return;
            }
            Request reqst = API_POS_AbstractHandler.requestTyped;
            list<Account> lstAccount = [SELECT Id,
                                               Name,
                                               AccountNumber,
                                               Account_Classification_TSYS__c,
                                               Account_Country__c,
                                               Account_AR_Zip__c,
                                               SOURCE__c,
                                               RecordType.Name,
                                               Credit_Limit_CAFI_TSYS__c, 
                                               CurrencyIsoCode, 
                                               Product_Type_TSYS__c,  
                                               Corporate_Name__c, 
                                               Corporate_Account_Number_TSYS__c, 
                                               ParentId, 
                                               Parent.Name,
                                               Parent.Account_Classification_TSYS__c,
                                               Parent.Credit_Limit_CAFI_TSYS__c,
                                               Parent.AccountNumber,
                                               Parent.Account_AR_Address__c, 
                                               Parent.Account_AR_City__c,
                                               Parent.Account_AR_State__c, 
                                               Parent.Account_AR_Country__c, 
                                               Parent.Account_AR_Zip__c,
                                               Parent.ParentId,
                                               Parent.Parent.Name, 
                                               Parent.Parent.Account_Classification_TSYS__c,
                                               Parent.Parent.Credit_Limit_CAFI_TSYS__c,
                                               Parent.Parent.AccountNumber
                                               FROM Account
                                               WHERE AccountNumber =: reqst.accountNumber
                                               AND RecordType.Name = :API_POS_Constants.COMMERCIALACCOUNTTYPE
                                               AND Account_Classification_TSYS__c = 'Individual'
                                               WITH USER_MODE];
            
            String sourceCode;//57981 no longer needed = 'TSYS_' + reqst.accountCountry;

            //57981 - For AU source database (SOURCE__c on Account) will be AU_FISV in SF.
            GC_CA_Country_API_Configuration__mdt config = API_POS_Utility.getCountryAPIConfigs(reqst.accountCountry);
            String dbSource = config?.Database_Source__c;
            if(String.isNotBlank(dbSource)) {
                sourceCode = dbSource;
            }
            
            if(lstAccount.isEmpty()){
                rsp.statusCode = 400;
                rsp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('accountNumber'));
                System.enqueueJob(new IntegrationLogQueueable(req,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'Account not found'));
                return;
            }
            if(lstAccount[0].Account_AR_Zip__c != reqst.postalZipCode){
                rsp.statusCode = 400;
                rsp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('postalZipCode'));
                System.enqueueJob(new IntegrationLogQueueable(req,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'postalZipCode not matched'));
                return;
            }
            if(lstAccount[0].SOURCE__c != sourceCode){
                rsp.statusCode = 400;
                rsp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('accountCountry'));
                System.enqueueJob(new IntegrationLogQueueable(req,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'accountCountry not matched'));
                return;
            }

            catCardCorporatelstAccount = API_POS_Utility.FindParent(lstAccount[0].Id);
            //Get the available amount for this card
            //57981 - New implementation for balance retrieval
            Map<String, Object> paramMap = new Map<String, Object>{
                'accountNumber' => catCardCorporatelstAccount[0].accountNumber,
                'accountCountry' => reqst.accountCountry,
                'scheme' => '',
                'panEncryption' => ''
            };
            GC_CA_AccountBalanceHandler.AccountBalanceResponse balanceInfo = GC_CA_AccountBalanceHandler.getAccountBalance(paramMap);
            

            
            String accountId = lstAccount[0].Id;
            String creditAvailable = balanceInfo.availableCredit;//57981
            String creditLimit = balanceInfo.creditLimit;//57981
            String accountCurrencyCode = lstAccount[0].CurrencyIsoCode;
            String accountName = lstAccount[0].Name;
            String accountType = lstAccount[0].Product_Type_TSYS__c;
            String accountStatus = '';
            String accountLast4 = lstAccount[0].AccountNumber.right(4);
            String companyName = '';
            String corporateAccountNumberLast4 = '';
            String financeOfficeAccountName = '';
            String financeOfficeAccountLast4 = '';
            String addressLine1 = lstAccount[0].Parent.Account_AR_Address__c;
            String addressLine2 = null; // ?
            String addressLine3 = null; // ?
            String addressLine4 = null; // ?
            String city = lstAccount[0].Parent.Account_AR_City__c;
            String state = lstAccount[0].Parent.Account_AR_State__c;
            String country = lstAccount[0].Parent.Account_AR_Country__c;
            String postalZipCode = lstAccount[0].Parent.Account_AR_Zip__c;

            if(lstAccount[0].ParentId != null && String.isNotBlank(dbSource) && dbSource.containsIgnoreCase(GC_CA_AccountBalanceHandler.TSYS_SERVICE)){//57981 - Execute only for TSYS Service. For FISV credit limit is fetched from Account Detail Inquiry API response.
                if(lstAccount[0].Parent.ParentId != null){
                    if(lstAccount[0].Parent.Parent.Account_Classification_TSYS__c == API_POS_Constants.CORPORATE){
                        companyName = lstAccount[0].Parent.Parent.Name;
                        corporateAccountNumberLast4 = lstAccount[0].Parent.Parent.AccountNumber.right(4);
                        creditLimit = String.valueOf(lstAccount[0].Parent.Parent.Credit_Limit_CAFI_TSYS__c);
                        financeOfficeAccountName = lstAccount[0].Parent.Name;
                        financeOfficeAccountLast4 = lstAccount[0].Parent.AccountNumber.right(4);
                    }else if(lstAccount[0].Parent.Account_Classification_TSYS__c == API_POS_Constants.CORPORATE){
                        companyName = lstAccount[0].Parent.Name;
                        corporateAccountNumberLast4 = lstAccount[0].Parent.AccountNumber.right(4);
                        creditLimit = String.valueOf(lstAccount[0].Parent.Credit_Limit_CAFI_TSYS__c);
                    }
                }else if(lstAccount[0].Parent.Account_Classification_TSYS__c == API_POS_Constants.CORPORATE){
                    companyName = lstAccount[0].Parent.Name;
                    corporateAccountNumberLast4 = lstAccount[0].Parent.AccountNumber.right(4);
                    creditLimit = String.valueOf(lstAccount[0].Parent.Credit_Limit_CAFI_TSYS__c);
                }
            }
            
            if(balanceInfo.isSuccess == true && balanceInfo.statusCode == 200){//57981
                Map<String, String> resultMap = new Map<String, String>();
                resultMap.put('creditAvailable',creditAvailable);
                resultMap.put('accountId',accountId);
                resultMap.put('creditLimit',creditLimit);
                resultMap.put('accountCurrencyCode',accountCurrencyCode);
                resultMap.put('accountName',accountName);
                resultMap.put('accountType',accountType);
                resultMap.put('accountStatus',accountStatus);
                resultMap.put('accountLast4',accountLast4);
                resultMap.put('companyName',companyName);
                resultMap.put('corporateAccountNumberLast4',corporateAccountNumberLast4);
                resultMap.put('financeOfficeAccountName',financeOfficeAccountName);
                resultMap.put('financeOfficeAccountLast4',financeOfficeAccountLast4);
                resultMap.put('addressLine1',addressLine1);
                resultMap.put('addressLine2',addressLine2);
                resultMap.put('addressLine3',addressLine3);
                resultMap.put('addressLine4',addressLine4);
                resultMap.put('city',city);
                resultMap.put('state',state);
                resultMap.put('country',country);
                resultMap.put('postalZipCode',postalZipCode);

                rsp.statusCode = 200;
                rsp.responseBody = Blob.valueOf(JSON.serialize(resultMap, true));

            }else{
                rsp.statusCode = balanceInfo.statusCode;//57981
                rsp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse(''));
                System.enqueueJob(new IntegrationLogQueueable(req,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'Error in datapower connection'));
                return;
            }
            

        }catch(exception e){
            /*System.debug('caught exception \n'
                         + 'Message: ' + e.getMessage() + '\n'
                         + 'Cause: ' + e.getCause() + '\n'
                         + 'Line number: ' + e.getLineNumber() + '\n'
                         + 'Stack trace: ' + e.getStackTraceString() + '\n'
                        );*/
            rsp.statusCode = 400;
            // TODO: need to change this error message
            rsp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse(''));
        	System.enqueueJob(new IntegrationLogQueueable(req,rsp,e,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'code exception'));
            return;
        }
    }    
}