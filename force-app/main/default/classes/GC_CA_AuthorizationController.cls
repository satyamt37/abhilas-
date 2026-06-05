/*<!--
 - @author  CAT FI Perficient
 - @date    17 DEC 2020
 - @group 
 -
 - @description
 - This is used for Side Bar Menu Authorization
 - @log
 - =======================================================================================
 - Date            Developer                               Description       
 - =======================================================================================
 - 17 DEC 2020     CAT FI Perficient(Amit Behere)          Initial Creation 
 10/4/2024 Added changes for 51625 . Secuirty fixes , sanitizing method params and verifying if account is valid 
 -->*/
public with sharing class GC_CA_AuthorizationController extends GC_CA_DomainLayer{
     @AuraEnabled
    public static WebApiRespWrapper getAuthorizationData(String accId){
        try{  
            //to get account details
            List<Account> lstAccount=new List<Account>();
            if(accId!=null){
                accId = string.escapeSingleQuotes(accId); // US: 51625
              /*  String queryFields = ' Name, Id, CCAN__c ';
                QueryEditor queryAccResult = new QueryEditor('Account', 'where Id=\''+ accId +'\'','Select ', queryFields);
                lstAccount=(List<Account> ) queryAccResult.ResultSet;  */
                // US: 51625 Changing to static query and also added With user_mode to check sharing .

                lstAccount = [select Name, Id, CCAN__c from Account where Id =:accId WITH USER_MODE];
            }
            if(lstAccount.isEmpty()){
                return null;
            }
            //to get Authorization Data response from web service
             Map<String, Object> paramMapHis=new Map<String, Object>();
             paramMapHis.put('cardNumber', lstAccount[0].CCAN__c);
             GC_CA_Web_GetAuthorizations.WebResponse authorizationData=GC_CA_Web_GetAuthorizations.getAuthorizationsByCard(paramMapHis);
             System.debug('authorizationData');
            System.debug(authorizationData);
            return new WebApiRespWrapper(authorizationData,lstAccount);
        }
        catch(Exception e){
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'getPaymentHistoryData','');
            //throw new AuraHandledException(e.getMessage());
            throw e;
        }
    }
     //Wrapper class
    public class WebApiRespWrapper{
        @AuraEnabled
        public GC_CA_Web_GetAuthorizations.WebResponse paymentAuthorizationResp;
        @AuraEnabled
        public List<Account> accList;
        
        public WebApiRespWrapper( GC_CA_Web_GetAuthorizations.WebResponse paymentAuthorizationResp,List<Account> accList){
            this.paymentAuthorizationResp=paymentAuthorizationResp;
            this.accList=accList;
        }
        
    }
}