/*<!--
- @author  CAT FI Perficient
- @date    26 JUL 2022
- @group 
-
- @description
- This class is used for gc_contractBalanceInfo lwc component
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 26 JUL 2022     CAT FI Perficient(Prajakta)     		  Initial Creation 
-->*/
public with sharing class GC_ContractBalanceInfoController extends GC_CA_DomainLayer{
 	@AuraEnabled
    public static List<GC_Tooltip__mdt> getTooltipText(){
        try{
            //get current user country
            String country = GC_Utility.getCountry();
            
            //get current user language
            User user = [SELECT LanguageLocaleKey FROM User WHERE Id = :UserInfo.getUserId()];
            String language = user.LanguageLocaleKey;
            
            List <GC_Tooltip__mdt> tooltipTextList = new List <GC_Tooltip__mdt> ();
        	QueryEditor queryResult = new QueryEditor('GC_Tooltip__mdt', 'WHERE Country__c =\'' + country + '\' AND Language__c=\''+ language + '\''); 
        	tooltipTextList = (List <GC_Tooltip__mdt> ) queryResult.ResultSet;
          //System.debug('tooltipTextList: '+tooltipTextList);
            return tooltipTextList;
        }
        catch(Exception e){
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'getTooltipText','');
            throw new AuraHandledException(e.getMessage());
        }  
    }
}