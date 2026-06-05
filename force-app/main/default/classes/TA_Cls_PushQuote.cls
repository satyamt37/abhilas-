public with sharing class TA_Cls_PushQuote {
    private final opportunity opp;
    public boolean isPushed{get; set;} 
    public static List<IST__SuperTRUMP_Pricing_Quote__c> stpObj;
    
    
    @AuraEnabled
    public static List<IST__SuperTRUMP_Pricing_Quote__c> getQuoteDetails(Id oppId){
        if(String.isNotBlank(oppId)){
            list<sObject> accessCheck = AccessControllUtil.AccessCheck(oppId);
            system.debug('###########'+accessCheck);
            if(accessCheck.size() == 0) {
                throw new AuraHandledException('Unable to access the opportunity');
            }
        }
        return  [select id, IST__Term__c ,  IST__FinanceType__c, Quote_Type__c , IST__Payment__c from IST__SuperTRUMP_Pricing_Quote__c where Opportunity__c =: String.escapeSingleQuotes(oppId) with system_mode];
    }
    
    @AuraEnabled
    public static String pushQuoteAction(Id oppId, Id pqId){
        
        if(String.isNotBlank(oppId)){
            list<sObject> accessCheck = AccessControllUtil.AccessCheck(oppId);
            system.debug('###########'+accessCheck);
            if(accessCheck.size() == 0) {
                throw new AuraHandledException('Unable to access the opportunity');
            }
        }
        //access check is done in CS_SF2CS_Create class
        String msg = null;
        try{
            system.debug(oppId+ '########SFDC_OTQ'+pqId);
            if(!Test.isRunningTest()){
                msg= CS_SF2CS_Create.SFtoCSOppQQ(oppId, 'SFDC_OTQ',pqId);
            }
            else
            {
                system.debug('######TEST CLASS CALL#######');
                msg =system.label.CS_Opp_Update_Success;
            }
            //msg =system.label.CS_Opp_Update_Success;
            if(msg == system.label.CS_Opp_Update_Success){
                List<IST__SuperTRUMP_Pricing_Quote__c>  pricingquotelist = [select id,Quote_Type__c from IST__SuperTRUMP_Pricing_Quote__c where id=:pqId with system_mode];                     
                if(!pricingquotelist.isempty()){
                    for(IST__SuperTRUMP_Pricing_Quote__c vprqt : pricingquotelist){
                        vprqt.Quote_Type__c = 'Final';  
                    }
                    try{
                        GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(System.AccessLevel.SYSTEM_MODE); // this object is in Managed package, so SOQL/DML is handled in SYSTEM MODE 
                        ssv.doUpsert(pricingquotelist);
                    } catch(Exception e){
                        system.debug(e.getMessage());
                        throw new AuraHandledException('Update Exception');
                    }
                }
            }
            system.debug('######msg msg msg#######'+msg);
        }catch(Exception e){throw new AuraHandledException('Push Quote Exception'); }
        return msg ;
    }
}