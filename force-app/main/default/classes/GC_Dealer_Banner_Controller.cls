/*<!--
- @author  Kevin Amundson
- @date    05 MAY 2023
- @group 
-
- @description
- This class is used for GC_Dealer_Banner lwc component
- @log
- =======================================================================================
- Date            Developer                             Description       
- =======================================================================================
- 05 MAY 2023     Kevin  Amundson                      Initial Creation 
-->*/
public with sharing class GC_Dealer_Banner_Controller {
    @AuraEnabled
    public static GC_Dealer_Banner__mdt  initialLoad(){
       // Integer commercialAccCount = GC_Utility.getCommercialAccountCount();
        Boolean isDealerUser = GC_Utility.isDealerPortalUser();
        // List<GC_Dealer_Banner__mdt> mdRecords = [Select id,Active__c,Dealer_Banner_sURL__c from GC_Dealer_Banner__mdt WITH USER_MODE Limit 1];
        List<GC_Dealer_Banner__mdt> mdRecords = [Select id,Active__c,Dealer_Banner_sURL__c,headCss__c,Dealer_Banner_Text_p1__c,Dealer_Banner_Text_p2__c from GC_Dealer_Banner__mdt WHERE Active__c = true WITH USER_MODE Limit 1];
        if(mdRecords.size() > 0)
        {
            if(!isDealerUser && mdRecords[0].Active__c == true){
                mdRecords[0].Active__c = false;
            }else {
                return mdRecords[0];
            }           
        }  
        GC_Dealer_Banner__mdt ret = new GC_Dealer_Banner__mdt(Active__c = false);
        return ret;
    }
}