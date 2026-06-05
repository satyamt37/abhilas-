public with sharing class TA_MQA_QApp_QuoteApplicationController {
     
    public static List<String> allowableAccRTs = new List<String>{
            'Aftermarket_Prospect_Account_Type','Aftermarket_Customer_Account_Type'
    };
    
    @AuraEnabled
    public static Id insertAccount(Account acc) {
        try {
            System.debug('inside TA_MQA_QApp_QuoteApplicationController=>insertAccount');
            System.debug('acc values=> ' + JSON.serialize(acc));
            Id accId;
            accId=TA_MQA_QApp_CreateAccsController.insertAccount(acc);
            System.debug('Back to TA_MQA_QApp_QuoteApplicationController=>insertAccount and below is new account id');
            System.debug(accId);
            return  accId;
            
        } catch (exception e) {
            String errorMsg = e.getMessage();
            throw new AuraHandledException(ErrorMsg);
        }

    }

    @AuraEnabled
    public static UserInfoWrapper getUserInfo(Id dealerAccountId, Id existingAccountId) {
        try{
            System.debug('inside TA_MQA_QApp_QuoteApplicationController=>getUserInfo');
            System.debug('Parameters => dealerAccountId=' + dealerAccountId + ', existingAccountId='  + existingAccountId);
            return getUserInfoUtil(dealerAccountId, existingAccountId);
        } catch (exception e) {
            String errorMsg = e.getMessage();
            throw new AuraHandledException(ErrorMsg);
        }
        
    }

 	public static UserInfoWrapper getUserInfoUtil(Id dealerAccountId, Id existingAccountId) {
        UserInfoWrapper userInfo = new UserInfoWrapper();
        return userInfo;
    }
    
     public class UserInfoWrapper {
        @AuraEnabled public Boolean isDealer { get; set; }
        @AuraEnabled public Date startDate { get; set; }
        @AuraEnabled public Date expDate { get; set; }
		@AuraEnabled public String userLocale { get; set; }
        public UserInfoWrapper() {
            this.userLocale = GC_Utility.currentUser.Portal_Locale__c; 
            this.isDealer = GC_Utility.isDealerPortalUser();
            this.startDate = Date.today();
            this.expDate = Date.today().addDays(7);
        }
    }
    
    
    @AuraEnabled
    public static List<TA_QuoteDetails__c> calculateQuotes(
            TA_MQA_QuoteWrapper quoteWrapper,
            Map<String, TA_MQA_QuoteSettingWrapper> quoteInputSettings,
            Decimal dealerDiscount,
            Decimal quoteStandardRate,
            Decimal customerRate,
            String realCustomerRate,
            Decimal balloonPayment,
            Decimal quoteOptions,
            String newTransactionState,
            String quoteType,
            String quoteTerm,
        	String residualAmt,
        	String paymentTiming,
        	String quoteMerchandisingDiscount
    ) {
        try{
        return TA_MQA_QApp_QuoteResultController.calculateQuotes(
            quoteWrapper,
            quoteInputSettings,
            dealerDiscount,
            quoteStandardRate,
            customerRate,
            realCustomerRate,
            balloonPayment,
            quoteOptions,
            newTransactionState,
            quoteType,
            quoteTerm,
            residualAmt,
            paymentTiming,
            quoteMerchandisingDiscount
        );
         } catch (exception e) {
            String errorMsg = e.getMessage();
            throw new AuraHandledException(ErrorMsg);
        }
    }
}