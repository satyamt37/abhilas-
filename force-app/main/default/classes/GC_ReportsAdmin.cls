public with sharing class GC_ReportsAdmin {

    public class DealerRegions {
        @AuraEnabled public string label {get;set;}
        @AuraEnabled public string value {get;set;}
        
        DealerRegions(string l, string v) {
            label = l;
            value = v;
        }
    }
    
    @AuraEnabled
    public static boolean isDealerUser() {
        String profileName = [select name from Profile where id = :userinfo.getProfileId()].Name; 
        // Skipping the user mode in above query as permission cannot be set for profile.
        //ss 11/2016 - ALM 667 Changed 'FPD-Portal Partner' to 'FPD-Dealer Partner'
        if(profileName== 'FPD-Dealer Partner' || profileName== 'FPD-Portal Partner' )  // comparing old profile 'FPD-Portal Partner' with new profile 'FPD-Dealer Partner'
            return true;
        else
            return false;
    }
    
    @AuraEnabled
    public static List<DealerRegions> getDealerRegions(){
                
                //list<Dealer_Region__c> dlist =new list<Dealer_Region__c>(); 
                
                list<DealerRegions> dealerRegions = new List<DealerRegions>();
                dealerRegions.add(new DealerRegions('Filter By Region','ALL'));
                for(Dealer_Region__c report:Dealer_Region__c.getall().Values())
                {
                        dealerRegions.add(new DealerRegions(String.valueOf(report.Name), String.valueOf(report.Value__c)));
                }
                return dealerRegions;
        }
    	
    
        @AuraEnabled
    public static List<String> getDealerRegion(){
                list<String> dealerRegions = new List<String>();
                dealerRegions.add('ALL');
        
                    for(Dealer_Region__c report:Dealer_Region__c.getall().Values())
                {
				         dealerRegions.add(String.valueOf(report.Value__c));
                }
                return dealerRegions;
        }

    
    
}