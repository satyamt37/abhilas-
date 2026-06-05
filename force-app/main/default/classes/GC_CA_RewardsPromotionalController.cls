public class GC_CA_RewardsPromotionalController extends GC_CA_DomainLayer{
    
    //To get URL for Rewards Promotional
    //from the meta data type on the basis of login user language
    @AuraEnabled
    public static RewardsPromotionalWrapper getRewardsSettings(String acctId){
        RewardsPromotionalWrapper response = new RewardsPromotionalWrapper();
        List<GC_CA_GlobalSettings__mdt> gccaSettings = new List<GC_CA_GlobalSettings__mdt>();
        List<Account> acctList = new List<Account>();
        String acctNumLast4 = ''; 
        String acctName = '';
        try {
            String currentLanguage = GC_Utility.currentUserLanguage;
            if(!String.isBlank(currentLanguage)){
                QueryEditor settingsQuery = new QueryEditor('GC_CA_GlobalSettings__mdt', 'where Locale__c=\''+currentLanguage+'\'');
                gccaSettings = (List<GC_CA_GlobalSettings__mdt> ) settingsQuery.ResultSet;
            	if(gccaSettings.isEmpty()){
                    System.debug('settings List is Empty');
                } else {
                    response.gccaSettings = gccaSettings[0];
                }
                
                QueryEditor acctQuery = new QueryEditor('Account', 'where id=\''+acctId+'\'');
                acctList = (List<Account>) acctQuery.ResultSet;
                if(acctList.isEmpty()){
                    System.debug('account List is Empty');
                } else {
                    acctNumLast4 = acctList[0].CCAN__c;
                    response.acctNumLast4 = acctNumLast4.right(4);
                    response.acctName = acctList[0].Name;
                }
            }
            

            return response;
            //return new RewardsPromotionalWrapper(gccaSettings, acctNumLast4, acctName);
            
        } catch(Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
            throw new AuraHandledException(e.getMessage());        
        }
    }
    
    
    public class RewardsPromotionalWrapper{
        @AuraEnabled public GC_CA_GlobalSettings__mdt gccaSettings;
        @AuraEnabled public String acctNumLast4;
        @AuraEnabled public String acctName;
        public RewardsPromotionalWrapper(){}
        
    }
}