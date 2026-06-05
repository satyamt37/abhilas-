public class GC_CA_ContractHomePageWrapperController extends GC_CA_DomainLayer{

    @AuraEnabled
    public static FlagDataWrapper getFlagData(){
        FlagDataWrapper data = new FlagDataWrapper();
        data.hasAccountSummaryView = false;
        data.hasContractCount = false;
        
        Integer retailAccountCount = 0;
        retailAccountCount = GC_Utility.getRetailAccountCount();
        System.debug('RetailAccountCount: '+ retailAccountCount);
        if(retailAccountCount > 0){
            data.hasContractCount = true;
        }
        
        String countryCode = GC_Utility.currentUser.Portal_country__c;
        List <TA_Country__c> countrySettingsList = new List <TA_Country__c> ();
        QueryEditor countryQuery = new QueryEditor('TA_Country__c', ' WHERE Country_Code__c = \'' + String.escapeSingleQuotes(countryCode) + '\'', 'SELECT ', ' Enable_Account_Summary__c ');
        countrySettingsList = (List <TA_Country__c> ) countryQuery.ResultSet;
        //List <TA_Country__c>  countrySettingsList = [SELECT Enable_Account_Summary__c FROM TA_Country__c WHERE Country_Code__c =: countryCode LIMIT 1];
        System.debug('Enable_Account_Summary has ' + countrySettingsList + ' for country ' + countryCode);
        if(countrySettingsList != null && countrySettingsList.size() > 0){
        	data.hasAccountSummaryView = countrySettingsList[0].Enable_Account_Summary__c;
        }
        //ALM3240 SP
        GC_CC_HomeController.shareContracts();
        return data;
    }
    
    public class FlagDataWrapper {
        @AuraEnabled public Boolean hasContractCount;
        @AuraEnabled public Boolean hasAccountSummaryView;
        public FlagDataWrapper(){}
    }
}