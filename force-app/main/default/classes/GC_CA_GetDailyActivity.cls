/*<!--
- @author  Keinon Brooks
- @date    16 July 2021
- @group 
-
- @description
- 
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 16 July 2021    Keinon Brooks                           Initial Creation 
- 10 Oct 2024      CAT FI Perficient (Clay Phillips)      Security updates
-->*/
public with sharing class GC_CA_GetDailyActivity implements Database.AllowsCallouts{ //Added with sharing for US 51631 10/10/24 Clay Phillips

    private static final Id COMMACCTRECTYPEID = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type');
    
    @AuraEnabled
    public static Map<String, String> handleGetActivity(Id acctID){   
        
        Map<String, String> resultMap = new Map<String, String>();
        String parsedMsg;
        
        
        try{
            ////resultMap.put('resultTitle', 'success'); //resultMap.put('resultTitle', Label.GC_CA_GetDailySuccess);
            resultMap.put('resultStatus', 'success');
            //parsedMsg = 'Call results: \n'; // business doesnt want to see granular message
                    
            //Get account from acctID
            //Added WITH USER_MODE below for US 51631 10/10/24 Clay Phillips
            List<Account> acctList = [SELECT Id, RecordTypeId, CCAN__c, Account_Classification_TSYS__c, ParentId, Parent.RecordTypeId, Parent.CCAN__c, Parent.Account_Classification_TSYS__c, 
                                      	Outstanding_Authorizations_TSYS__c, Available_Credit__c, Aggregate_Available_Credit_TSYS__c, Aggregate_Outstanding_Authorization_TSYS__c
                                      FROM Account 
                                      WHERE Id =: acctId AND RecordTypeId =: COMMACCTRECTYPEID WITH USER_MODE
                                      LIMIT 1
                                     ];
            
            Account acctToUpdate = acctList[0];
            // System.debug(acctToUpdate);
            
            GC_Utility.DetailedResponse resp;
            
            // get this cards Auths
            resp = getAuth(acctToUpdate.CCAN__c);
            acctToUpdate.Outstanding_Authorizations_TSYS__c = Decimal.valueOf(resp.message); //always update the value, with 0 on failure
            
            if(resp.isSuccess){
                //parsedMsg += 'getAuthorizationsByCard success \n';
                System.debug('getAuthorizationsByCard success');
                
            } else {
                //resultMap.put('resultTitle', Label.GC_CA_GetDailyFailed);
                resultMap.put('resultStatus', 'failure');
                //parsedMsg += ' \n ' + 'getAuthorizationsByCard: ' + resp.message;  // business doesnt want to see granular message
                System.debug('getAuthorizationsByCard: ' + resp.message);
            }
            
			// get this cards Balance
            resp = getBal(acctToUpdate.CCAN__c);
            acctToUpdate.Available_Credit__c = Decimal.valueOf(resp.message); //always update the value, with 0 on failure
            
            if(resp.isSuccess){
                //parsedMsg += 'getAcctInfoByCard success \n';
                System.debug('getAcctInfoByCard success');
            } else {
                //parsedMsg = Label.GC_CA_GetDailyFailed; //resultMap.put('resultTitle', Label.GC_CA_GetDailyFailed);
                resultMap.put('resultStatus', 'failure');
                //parsedMsg += ' \n ' + 'getAcctInfoByCard: ' + resp.message;  // business doesnt want to see granular message
                System.debug('getAcctInfoByCard: ' + resp.message);
            }
            
            // determine how to get the aggregate values
            if(acctToUpdate.Account_Classification_TSYS__c == GC_CA_Utility.CORPORATE){
                // this is already the corporate card
                acctToUpdate.Aggregate_Outstanding_Authorization_TSYS__c = acctToUpdate.Outstanding_Authorizations_TSYS__c;
                acctToUpdate.Aggregate_Available_Credit_TSYS__c = acctToUpdate.Available_Credit__c;
                
            } else if(acctToUpdate.ParentId != null && acctToUpdate.Parent.RecordTypeId == COMMACCTRECTYPEID){
                // get the corporate card
                
                if(acctToUpdate.Parent.Account_Classification_TSYS__c == GC_CA_Utility.CORPORATE){
                    // we can walk relationship
                    // get this cards Auths
                    resp = getAuth(acctToUpdate.Parent.CCAN__c);
                    acctToUpdate.Aggregate_Outstanding_Authorization_TSYS__c = Decimal.valueOf(resp.message); //always update the value, with 0 on failure
                    
                    if(resp.isSuccess){
                        //parsedMsg += 'getAuthorizationsByCard success \n';
                        System.debug('getAuthorizationsByCard success');    
                    } else {
                        //resultMap.put('resultTitle', Label.GC_CA_GetDailyFailed);
                        resultMap.put('resultStatus', 'failure');
                        //parsedMsg += ' \n ' + 'getAuthorizationsByCard: ' + resp.message; // business doesnt want to see granular message
                        System.debug('getAuthorizationsByCard: ' + resp.message);
                    }
                    
                    // get this cards Balance
                    resp = getBal(acctToUpdate.Parent.CCAN__c);
                    acctToUpdate.Aggregate_Available_Credit_TSYS__c = Decimal.valueOf(resp.message); //always update the value, with 0 on failure
                    
                    if(resp.isSuccess){
                        //parsedMsg += 'getAcctInfoByCard success \n';
                        System.debug('getAcctInfoByCard success');    
                    } else {
                        //resultMap.put('resultTitle', Label.GC_CA_GetDailyFailed);
                        resultMap.put('resultStatus', 'failure');
                        //parsedMsg += ' \n ' + 'getAcctInfoByCard: ' + resp.message; // business doesnt want to see granular message
                        System.debug('getAcctInfoByCard: ' + resp.message);
                    }
                
                
                } else {
                    // we need to query to get the corporate card since it was too many levels away
                    //Added WITH USER_MODE below for US 51631 10/10/24 Clay Phillips
                    acctList = [SELECT Id, RecordTypeId, CCAN__c, Account_Classification_TSYS__c, ParentId, Parent.CCAN__c, Parent.Account_Classification_TSYS__c, 
                                Outstanding_Authorizations_TSYS__c, Available_Credit__c, Aggregate_Available_Credit_TSYS__c, Aggregate_Outstanding_Authorization_TSYS__c
                                FROM Account 
                                WHERE Id =: acctToUpdate.ParentId AND RecordTypeId =: COMMACCTRECTYPEID WITH USER_MODE
                                LIMIT 1
                               ];
                    
                    Account acctToTraverse = acctList[0];
                    String cardNum = acctToTraverse.Parent.CCAN__c; // from an Indivdual acct, the parents parent is a Corporate.
                    // get this cards Auths
                    resp = getAuth(cardNum);
                    acctToUpdate.Aggregate_Outstanding_Authorization_TSYS__c = Decimal.valueOf(resp.message); //always update the value, with 0 on failure
                    
                    if(resp.isSuccess){
                        //parsedMsg += 'getAuthorizationsByCard success \n';
                        System.debug('getAuthorizationsByCard success');
                        //acctToUpdate.Aggregate_Outstanding_Authorization_TSYS__c = Decimal.valueOf(resp.message);
                    } else {
                        //resultMap.put('resultTitle', Label.GC_CA_GetDailyFailed);
                        resultMap.put('resultStatus', 'failure');
                        //parsedMsg += ' \n ' + 'getAuthorizationsByCard: ' + resp.message;
                        System.debug('getAuthorizationsByCard: ' + resp.message);
                    }
                    
                    // get this cards Balance
                    resp = getBal(cardNum);
                    acctToUpdate.Aggregate_Available_Credit_TSYS__c = Decimal.valueOf(resp.message); //always update the value, with 0 on failure
                    
                    if(resp.isSuccess){
                        //parsedMsg += 'getAcctInfoByCard success \n';
                        System.debug('getAcctInfoByCard success');
                        //acctToUpdate.Aggregate_Available_Credit_TSYS__c = Decimal.valueOf(resp.message);
                    } else {
                        //resultMap.put('resultTitle', Label.GC_CA_GetDailyFailed);
                        resultMap.put('resultStatus', 'failure');
                        //parsedMsg += ' \n ' + 'getAcctInfoByCard: ' + resp.message;
                        System.debug('getAcctInfoByCard: ' + resp.message);
                    }
                }
                
            } else {
                // anything else to do?
            }
            
            // finally, update once
            //Added USER_MODE below for US 51631 10/10/24 Clay Phillips
            //shankar. commenting USER_MODE as issue found when using individual account, needs code refactor
            //Database.update(acctToUpdate, AccessLevel.USER_MODE); 
            Database.update(acctToUpdate);
            //resultMap.put('resultMsg', parsedMsg);
            if( resultMap.get('resultStatus') == 'success' ){
                resultMap.put('resultTitle', 'success');
                resultMap.put('resultMsg', Label.GC_CA_GetDailySuccess);
            }else{
                resultMap.put('resultTitle', 'failure');
                resultMap.put('resultMsg', Label.GC_CA_GetDailyFailed);
            }
        
        } catch(Exception e){
            System.debug('caught e: ' + e);
            resultMap.put('resultMsg', Label.GC_CA_GetDailyFailed); //resultMap.put('resultTitle', Label.GC_CA_GetDailyFailed);
            resultMap.put('resultStatus', 'failure');
            //parsedMsg += ' \n ' + e;
            //resultMap.put('resultMsg', parsedMsg);  // business doesnt want to see granular message
        }
        
        // return result
        return resultMap;
    }
    
    
    private static GC_Utility.DetailedResponse getAuth(String cardNumber){
        GC_Utility.DetailedResponse resp = new GC_Utility.DetailedResponse();
        
        try{
            // Get the auths for this card
            Map<String, Object> paramMap = new Map<String, Object>{
                    'cardNumber' => cardNumber,
                    'startPostDate' => Date.valueOf(System.today() - 31),
                    'endPostDate' => Date.valueOf(System.today())
            };
            
            GC_CA_Web_GetAuthorizations.WebResponse wr = GC_CA_Web_GetAuthorizations.getAuthorizationsByCard(paramMap);
            Decimal outstandingAuth = 0;
            Boolean validRespVal;
            Boolean validStatVal;
            resp.isSuccess = true;

            for(GC_CA_Web_GetAuthorizations.AuthItem auth : wr.resp.authorizations){
                validRespVal = GC_CA_Utility.isListContains(GP_Properties__c.getInstance('GC_CA_ValidAuthResponses').long_value__c, auth.response, ',');
                validStatVal = GC_CA_Utility.isListContains(GP_Properties__c.getInstance('GC_CA_ValidAuthStatuses').long_value__c, auth.status, ',');
                
                if(validRespVal && validStatVal ){
                    // System.debug(auth);
                    outstandingAuth += Decimal.valueOf(auth.amount.value);
                }
            }
            resp.message = outstandingAuth.toPlainString();
            
        } catch( Exception e){
            resp.message = '0';
            resp.isSuccess = false;
            //resp.message = 'Get Auths error for: ' + cardNumber + ' \n ';
            System.debug('Get Auths error for: ' + cardNumber + ' \n ');
        }
        
        return resp;
    }
        
    private static GC_Utility.DetailedResponse getBal(String cardNumber){
        GC_Utility.DetailedResponse resp = new GC_Utility.DetailedResponse();
        
        try{
            //Get the available amount for this card
            Map<String, Object> paramMap = new Map<String, Object>{
                	'cardNumber' => cardNumber
            };
                        
			GC_CA_Web_GetGeneralBalance.webResponse wr = GC_CA_Web_GetGeneralBalance.getAcctInfoByCard(paramMap);
            Decimal outstandingBal = 0;
            resp.isSuccess = true;
            
            outstandingBal += Decimal.valueOf(wr.resp.availableBalanceInformation.availableBalance.value); // we have something to add
            resp.message = outstandingBal.toPlainString(); // otherwise itll just be 0
            
        } catch( NullPointerException npe){
            resp.message = '0';
            resp.isSuccess = true; // treat this as a success because TSYS just doesnt send a 0 value
            System.debug('Get Available Balance has no availableBalance for: ' + cardNumber + ' \n ');
          
        } catch( Exception e){
            resp.message = '0';
            resp.isSuccess = false;
            //resp.message = 'Get Available Balance error for: ' + cardNumber + ' \n ';
            System.debug('Get Available Balance error for: ' + cardNumber + ' \n ');
        }
        
        return resp;
    }
    
}