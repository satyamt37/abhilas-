public with sharing class TA_MQA_QApp_QuoteResultController {
    
    @AuraEnabled
    public static UserInfoWrapper getUserInfo() {
        return new UserInfoWrapper();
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
        
        
        TA_Cls_Web_calculateQuote.Request stRequest = new TA_Cls_Web_calculateQuote.Request();
        List<TA_QuoteDetails__c> quoteDetails = new List<TA_QuoteDetails__c>();
        if(realCustomerRate != null){
            system.debug('1 --> ' + realCustomerRate.replace('%',''));
            system.debug('2 --> ' + Decimal.valueOf(realCustomerRate.replace('%','')) * 100);
            system.debug('3 --> ' + (Decimal.valueOf(realCustomerRate.replace('%','')) * 100).setscale(2).toPlainString());
            system.debug('4 --> ' + TA_Cls_GenericUtility.getRatesByPrecision((Decimal.valueOf(realCustomerRate.replace('%','')) * 100).setscale(2).toPlainString(),3 ));
            String realCustomerRateVar = TA_Cls_GenericUtility.getRatesByPrecision((Decimal.valueOf(realCustomerRate.replace('%',''))).setscale(2).toPlainString(),3 );
            if(customerRate  == Decimal.valueOf(realCustomerRateVar )){
                customerRate = Decimal.valueOf(TA_Cls_GenericUtility.getRatesByPrecision((Decimal.valueOf(realCustomerRate.replace('%',''))).setscale(12).toPlainString(),12 ));
            }
        }
        
        
        
        try {
            stRequest = quoteWrapper.convertToCalculateRequest(quoteInputSettings.values());
            
            //FMP Change
            if (quoteMerchandisingDiscount != null) {
                stRequest.currMerchandisingvalue = quoteMerchandisingDiscount;
            } 
          	
            //8301
            stRequest.paymentTiming = paymentTiming;
            
            stRequest.NewTransactionState = newTransactionState;
            stRequest.quoteType = quoteType;
            stRequest.TermInMonths = quoteTerm;
            
            stRequest.isEdited = true;
            stRequest.iseditedDiscount = false;
            stRequest.iseditedstandardRate = false;
            stRequest.iseditedCustomerRate = false;
            // 8245
            stRequest.iseditedBalloonPayment = false;
            stRequest.iseditedOption = false;
            
            if(dealerDiscount != null) {
                stRequest.dealerDiscount = String.valueOf(dealerDiscount);
                stRequest.iseditedDiscount = true;
            }
            if(quoteStandardRate != null){
                stRequest.quoteStandardRate = String.valueOf(quoteStandardRate);
                stRequest.iseditedstandardRate = true;
            }
            if(customerRate != null){
                stRequest.customerRate = String.valueOf(customerRate);
                stRequest.iseditedCustomerRate = true;
            }
            if(balloonPayment != null){
                stRequest.BalloonPayment = String.valueOf(balloonPayment);
                stRequest.iseditedBalloonPayment = true;
            }
            if(quoteOptions != null){
                stRequest.Option = String.valueOf(quoteOptions);
                stRequest.iseditedOption= true;
            }
            if(quoteOptions != null){
                stRequest.Option = String.valueOf(quoteOptions);
            }
            if(residualAmt != null){
                stRequest.ResidualValue = String.valueOf(residualAmt);
            }
            
            
            List<TA_Cls_Web_calculateQuote.Response> responses = TA_Cls_Web_calculateQuote.updateAccountDetails(new List<TA_Cls_Web_calculateQuote.Request>{stRequest});
            
            
            // if we got quote responses, return the results
            if (responses.size() > 0) {
                quoteDetails = responses[0].quoteRslts;
                System.debug(JSON.serialize(quoteDetails));
            }
        }
        catch (Exception e) {
            System.debug('Error Message: ' + e.getMessage());
            System.debug('Stack trace: ' + e.getStackTraceString());
            throw new AuraHandledException(e.getMessage());
        }
        
        return quoteDetails;
    }

    public class UserInfoWrapper{
        @AuraEnabled public Boolean isDealerUser    {get;set;}
        @AuraEnabled public Boolean isInternalUser  {get;set;}
		@AuraEnabled public Boolean isAdminDealerUser  {get;set;}
        public UserInfoWrapper(){
            isDealerUser = GC_Utility.isDealerPortalUser();
            isInternalUser = GC_Utility.isInternalPortalUser();
            String isUser = TA_Cls_GenericUtility.getUsertype();
            if(isUser == ''){
                isDealerUser = false;
            	isAdminDealerUser     = false;
            }if(isUser == 'AdminUser'){
            	isAdminDealerUser     = true;
                isDealerUser = false;
            }if(isUser == 'StandardUser'){
                isAdminDealerUser     = false;
                isDealerUser = true;
                }
        }
    }
    }