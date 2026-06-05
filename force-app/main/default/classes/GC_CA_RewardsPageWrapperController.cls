public class GC_CA_RewardsPageWrapperController extends GC_CA_DomainLayer{

    @AuraEnabled
    public static RewardsWrapperResp checkAccount(String acctId){
        RewardsWrapperResp response = new RewardsWrapperResp();
        List<Account> acctList = new List<Account>();
        
        if(!(acctId instanceof Id)){return null;} // dont let the user enter something thats not an id
        
        QueryEditor acctQuery = new QueryEditor('Account', 'where id=\''+acctId+'\'');
        acctList = (List<Account>) acctQuery.ResultSet;
        if(acctList.isEmpty()){
            System.debug('account List is Empty');
        } else {
            String vipname = acctList[0].GC_CA_VIPAcctManager__c;
            if(vipname != null && vipname != ''){
            	response.isVIPAcct = true;
            } else {
                response.isVIPAcct = false;
            }
            
            response.isManagedAcct = acctList[0].GC_CA_ManagedAccount__c;
        }
        return response;
    }
    
    public class RewardsWrapperResp{
        //@AuraEnabled public GC_CA_GlobalSettings__mdt gccaSettings;
        @AuraEnabled public Boolean isVIPAcct;
        @AuraEnabled public Boolean isManagedAcct;
        public RewardsWrapperResp(){}
        
    }
}