public with sharing class GC_Account_Summary_MainController {
    @AuraEnabled
    public static InitDataWrapper getInitializationData() {
        InitDataWrapper wrapper = new InitDataWrapper();
        wrapper.countrySetting = getSettings();

        return wrapper;
    }
    
    @AuraEnabled
    public static List<Contract_c__c> getAccounts() {
		/* exclude aftermarket contracts - US 29331 */
		String AFTERMARKET_CONTRACT_RECORD_TYPE = GC_CVA_Utilities.getSetting('Record Type', 'Contract', null);
		Id aftermarketContractRecTypeId = Schema.SObjectType.Contract_c__c.getRecordTypeInfosByDeveloperName().get(AFTERMARKET_CONTRACT_RECORD_TYPE).getRecordTypeId();
        //SP 12_08
       List<Id> AccountIdList = new List<Id>();
        List<Contract_c__c> accNameFromContracts = [SELECT Id,Account__c,Account__r.UserRecordAccess.HasReadAccess,Account__r.Name, CCAN__c, Total_Net_Investment_for_Account__c, CurrencyIsoCode, Account__r.RR_CCID__c 
                                                        from Contract_c__c WHERE RecordTypeId != :aftermarketContractRecTypeId WITH USER_MODE ORDER BY Account__r.Name LIMIT 10000]; 
        
        Map<String, Contract_c__c> mapStrByAcctName = new Map<String, Contract_c__c>();
        // Set<String> accCustNum = new Set<String>();
        
        // Map unique Account Names
        for (Contract_c__c acctName:accNameFromContracts) {
            //mapStrByAcctName.put(acctName.Account__r.Name, acctName);
            mapStrByAcctName.put(acctName.Account__c, acctName);
            // SP 12_08
            if(!acctName.Account__r.UserRecordAccess.HasReadAccess){
                AccountIdList.add(acctName.Account__c);
            }
        }
        
        withoutSharingUtility.shareAccountRecord(UserInfo.getUserId(),AccountIdList);
        if(!AccountIdList.IsEmpty()){
            return getAccounts();
        }
       //SP changes ends
		
        system.debug('map values are: ' + mapStrByAcctName.values());
        return mapStrByAcctName.values();
    }

    @AuraEnabled
    public static void shareContracts() {
        User currentUser = [select Id, Contact.AccountId, contactId, Portal_Country__c from user where id=: userInfo.getUserId()];
        //creating the instance for without sharing 
        contractsData contractsWrapper = new contractsData();
        // contractsWrapper.createContractShare(currentUser, currentUser.Contact.AccountId);
        
        Boolean isCustomerPortalUser = GC_Utility.isCustomerPortalUser();
        Boolean isProspectPortalUser = GC_Utility.isProspectivePortalUser();
        
        if(isCustomerPortalUser || isProspectPortalUser){
         	List<Account> accountlist = [SELECT Id, Name, RecordType.Name FROM Account WITH USER_MODE];
	        contractsWrapper.createContractShare(currentUser, accountlist);   
        }
    }    
    
    private without sharing class contractsData {
        
        // public void createContractShare(User user, Id accountId) {
        private void createContractShare(User user, List<Account> accountIds) {
            if(user.Portal_Country__c != null){
                TA_Country__c countrySettings = GP_Utility.getCountrySettings(user.Portal_Country__c);
                List < Contract_c__c > contracts = [SELECT Id, RecordTypeId FROM Contract_c__c WHERE Account__c IN: accountIds and source__c IN: countrySettings.Source_DB__c.split(';')];
                List<Contract_c__Share> notSharedContrIds = [SELECT id,ParentId, UserOrGroupId FROM Contract_c__Share  WHERE ParentId IN: contracts AND UserOrGroupId !=: user.Id];
                System.debug('not shared contracts size:'+notSharedContrIds.size());
                
                Map<String, Contract_c__Share> mapStrByContName = new Map<String, Contract_c__Share>();
                // Set<String> accCustNum = new Set<String>();
        
                // Map unique Account Names
                for (Contract_c__Share contName:notSharedContrIds) {
                    //mapStrByAcctName.put(acctName.Account__r.Name, acctName);
                    mapStrByContName.put(contName.ParentId, contName);
                }
                
                system.debug('map values are: ' + mapStrByContName.values());
                list < Contract_c__Share > contractShares = new list < Contract_c__Share > ();
                
                for (Contract_c__Share notSharedContr: mapStrByContName.values()) {
                    Contract_c__Share contractShare = new Contract_c__Share();
                    contractShare.ParentId = notSharedContr.ParentId;
                    contractShare.UserOrGroupId = user.id;
                    contractShare.AccessLevel = 'Read';
                    contractShare.RowCause = 'Manual';
                    contractShares.add(contractShare);
                    
                }
                list<Contract_Document__c> contractDocuments = [SELECT Id FROM Contract_Document__c WHERE Contract__c IN :mapStrByContName.keySet() AND isExternal__c = TRUE];
				list<Contract_Document__Share> contractDocumentShares = new list<Contract_Document__Share>();
				for(Contract_Document__c cd : contractDocuments){
					Contract_Document__Share contractDocumentShare = new Contract_Document__Share();
					contractDocumentShare.ParentId = cd.Id;
					contractDocumentShare.UserOrGroupId = user.id;
					contractDocumentShare.AccessLevel = 'Read';
					contractDocumentShare.RowCause = 'Manual';
					contractDocumentShares.add(contractDocumentShare);
				}
                //list < Contract_c__Share > contractShares = new list < Contract_c__Share > ();
                system.debug('user id = ' + user.id);
                
                /*for (Contract_c__Share notSharedContr: notSharedContrIds) {
                    Contract_c__Share contractShare = new Contract_c__Share();
                    contractShare.ParentId = notSharedContr.ParentId;
                    contractShare.UserOrGroupId = user.id;
                    contractShare.AccessLevel = 'Read';
                    contractShares.add(contractShare);
                } */
                system.debug('no of contracts to share:'+contractShares);
                if(contractShares.size()>0){
                    insert contractShares;
                }
                if (contractDocumentShares.size() > 0){
					insert contractDocumentShares;
				}
				GC_CVA_AssetSharing.createCvaAssetShares(user); // US-28374 - create Asset__Share records related to Aftermarket (CVA) contract assets
            }else{
                system.debug('portal country is null. not able to share the contracts.');
            }
        }
    
    }
        
    @AuraEnabled
    public static TA_Country__c getSettings() {
        return GC_Utility.getCountrySettings();
    }
    //Start added method to make sum of all Balance Remaining fields for all contracts linked to the account for Account Balance By Amol Sep 9 US 9325
   @AuraEnabled
    public static Decimal sumOfBalanceRemaining(String accID) {
        Decimal totalBalanceRemainingSum=0.0;
        try {
            list<sObject> accCheck = AccessControllUtil.AccessCheck(accID);
            if (accCheck.size() == 0){
                return totalBalanceRemainingSum;
            }
            for(Contract_c__c contractObj: [ SELECT Id, convertCurrency(Balance_Remaining__c) FROM Contract_c__c WHERE Account__c =: accCheck[0].Id AND Active_Assets__c >0 WITH USER_MODE LIMIT 49999 ]){
                totalBalanceRemainingSum += contractObj.Balance_Remaining__c;
            }
            
        }catch (Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
            System.debug(Logginglevel.ERROR, e.getStackTraceString());
            GC_CA_DomainLayer.logError(e,'sumOfBalanceRemaining','');
            throw new AuraHandledException(e.getMessage());
        }
        return totalBalanceRemainingSum;
    }
     //End added method to make sum of all Balance Remaining fields for all contracts linked to the account for Account Balance By Amol Sep 9 US 9325
    
    //Start added method to make sum of all Net Investment fields for all contracts linked to the account for Account Balance By Amol Sep 23 US 9470
   @AuraEnabled
    public static Decimal sumOfNetInvestment(String accID) {
        Decimal totalNetInvestmentSum=0.0;
        try {
            list<sObject> accCheck = AccessControllUtil.AccessCheck(accId);
            if (accCheck.size() == 0){
                return totalNetInvestmentSum;
            }
            for(Contract_c__c contractObj: [ SELECT Id, convertCurrency(Net_Investment__c) FROM Contract_c__c WHERE Account__c =: accCheck[0].Id AND Active_Assets__c >0 WITH USER_MODE LIMIT 49999]){
                totalNetInvestmentSum += contractObj.Net_Investment__c;
            }
            
        }catch (Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
            System.debug(Logginglevel.ERROR, e.getStackTraceString());
            GC_CA_DomainLayer.logError(e,'sumOfNetInvestment','');
            throw new AuraHandledException(e.getMessage());
        }
        return totalNetInvestmentSum;
    }
     
    @AuraEnabled
    public static Map<String, Decimal> getAccountCurrentPaymentDue(String accID) {
        
        try {
            List<currentPayDueWrapper> payDueList = new List<currentPayDueWrapper>();
            Map<String, Decimal> paymentDueMap = new Map<String, Decimal>();
            list<sObject> accCheck = AccessControllUtil.AccessCheck(accId);
            if (accCheck.size() == 0){
                return paymentDueMap;
            }
            
            for(Contract_c__c contractObj: [ SELECT Id, Next_Payment_Amount__c, CurrencyIsoCode FROM Contract_c__c WHERE Account__c =: accCheck[0].Id AND Active_Assets__c >0 WITH USER_MODE LIMIT 49999 ]){
                currentPayDueWrapper payDue = new currentPayDueWrapper();
                payDue.payDueCurrency = contractObj.CurrencyIsoCode;
                payDue.paymentDue = contractObj.Next_Payment_Amount__c;
                payDueList.add(payDue);
                paymentDueMap.put(contractObj.CurrencyIsoCode, 0);
            }
            
            if(payDueList.size() != 0){
                for(currentPayDueWrapper payDue: payDueList){
                    Decimal payAmount = paymentDueMap.get(payDue.payDueCurrency);
                    if(payDue.paymentDue != null){
                        payAmount += payDue.paymentDue;
                    	paymentDueMap.put(payDue.payDueCurrency, payAmount);
                    }
                }
            }
            return paymentDueMap;
            
        }catch (Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
            System.debug(Logginglevel.ERROR, e.getStackTraceString());
            GC_CA_DomainLayer.logError(e,'sumOfBalanceRemaining','');
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static Decimal nrlaTotalPaymentDue(String accID) {
        Decimal result = 0.0;
        try {
            list<sObject> accCheck = AccessControllUtil.AccessCheck(accID);
            if (accCheck.size() == 0){
                return result;
            }
            for(Contract_c__c contractObj: [ SELECT Id, Contract_Current_Payment_Due__c, Total_OEBS_Contract_Due__c FROM Contract_c__c WHERE Account__c =: accCheck[0].Id AND Active_Assets__c >0 WITH USER_MODE LIMIT 49999 ]){
                result += contractObj.Contract_Current_Payment_Due__c ;
                result += contractObj.Total_OEBS_Contract_Due__c;
            }
            
        }catch (Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
            System.debug(Logginglevel.ERROR, e.getStackTraceString());
            GC_CA_DomainLayer.logError(e,'nrlaTotalPaymentDue','');
            throw new AuraHandledException(e.getMessage());
        }
        return result;
    }

    //Added this method for Currency wise sum of Total Payment Due only for SoCo Countries.Contrat view 10
    @AuraEnabled
    public static List<currentPayDueWrapper> socoTotalPaymentDue(String accID) {
        List<currentPayDueWrapper> result = new List<currentPayDueWrapper>();
        Map<String, Decimal> currencySums = new Map<String, Decimal>();
        
        try {
            List<sObject> accCheck = AccessControllUtil.AccessCheck(accID);
            if (accCheck.size() == 0) {
                return result;
            }
            
            // Query contracts for the given account and calculate sums by currency
            for (Contract_c__c contractObj : [
                SELECT Id, Contract_Current_Payment_Due__c, Total_OEBS_Contract_Due__c, CurrencyIsoCode
                FROM Contract_c__c
                WHERE Account__c = :accCheck[0].Id AND Active_Assets__c > 0 WITH USER_MODE LIMIT 49999]) 
                {
                Decimal currentSum = (contractObj.Contract_Current_Payment_Due__c != null ? contractObj.Contract_Current_Payment_Due__c : 0) +
                                     (contractObj.Total_OEBS_Contract_Due__c != null ? contractObj.Total_OEBS_Contract_Due__c : 0);
                
                    if (currencySums.containsKey(contractObj.CurrencyIsoCode)) {
                    currencySums.put(contractObj.CurrencyIsoCode, currencySums.get(contractObj.CurrencyIsoCode) + currentSum);
                } else {
                    currencySums.put(contractObj.CurrencyIsoCode, currentSum);
                }
            }
            
            // Prepare the result as a list of currentPayDueWrapper
            for (String curr : currencySums.keySet()) {
                currentPayDueWrapper wrapper = new currentPayDueWrapper();
                wrapper.payDueCurrency = curr;
                wrapper.paymentDue = currencySums.get(curr);
                result.add(wrapper);
            }
            
        } catch (Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
            System.debug(Logginglevel.ERROR, e.getStackTraceString());
            GC_CA_DomainLayer.logError(e, 'socoTotalPaymentDue', '');
            throw new AuraHandledException(e.getMessage());
        }
        
        return result;
    }
    
    public class InitDataWrapper implements GC_Aattributeable{
        @AuraEnabled
        public TA_Country__c countrySetting {get;set;}
    }
    
    public class currentPayDueWrapper {
        @Auraenabled
        public String payDueCurrency { get; set; }        
        @Auraenabled
        public Decimal paymentDue { get; set; }
    }
}