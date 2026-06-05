public with sharing class TA_MQA_QApp_CreateAccsController {

    private static List<String> allowableAccRTs = new List<String>{
        'Prospect_Account_Type',
            'Customer_Account_Type',
            'Special_Dealer_Account_Type',
            'Unison_Customer_Account_Type',
            'Unison_Customer_Account_Type',
            'OffSystem_Customer_Account_Type'
            };

		@AuraEnabled
        public static UserInfoWrapper getUserInfo(Id dealerAccountId, Id existingAccountId) {
            try {
                UserInfoWrapper userInfo = new UserInfoWrapper();
                
                if (dealerAccountId != null) {
                    userInfo.dealerAccount = [
                        SELECT Id
                        ,Name
                        FROM Account
                        WHERE Id = :dealerAccountId WITH USER_MODE
                    ];
                }
                
                if (existingAccountId != null) {
                    userInfo.existingAccount = [
                        SELECT Id
                        ,Name
                        ,BillingAddress
                        FROM Account
                        WHERE Id = :existingAccountId WITH USER_MODE
                    ];
                }
                
                return userInfo;
                
            } catch (exception e) {
                String errorMsg = e.getMessage();
                throw new AuraHandledException(ErrorMsg);
            }
            
        }
/*
    public AccountResponse(TA_Cls_Web_getAccounts.Response account) {
            System.debug('Input Account Object = ' + JSON.serialize(account));
            this.id = account.id;
            this.company = account.Company;
            this.firstName = account.firstName;
            this.lastName = account.lastName;
            String fullAddress = account.BillingAddress+  ' ' + account.BillingCity + ' ' + account.BillingState + ' ' + account.PostalCode + ' '+account.Country;
            this.address = fullAddress.replace('null','');
            this.billingAddress = account.BillingAddress;
            this.billingCity = account.billingCity;
            this.billingState = account.billingState;
            this.country = account.Country;
            this.postalCode = account.PostalCode;
            this.accountType = account.AccountType;
            this.phone = account.phone;
            this.mobilePhone = account.mobilePhone;
            this.email = account.email;
            System.debug('Output Account Object = ' + JSON.serialize(this));
        }
      */  
    
    @AuraEnabled
    public static List<TA_Accounts__c> getAccounts(String searchTerm) {
        try{
            
            TA_Cls_Web_searchAccounts.Request requestObject = new TA_Cls_Web_searchAccounts.Request();
            requestObject.searchType = 'Quick';//(String.isEmpty(requestType) || requestType == 'User') ? 'All' : requestType;
            requestObject.searchString = String.escapeSingleQuotes(searchTerm);
            List<TA_Cls_Web_searchAccounts.Request> request = new List<TA_Cls_Web_searchAccounts.Request>();
            request.add(requestObject);
            List<TA_Cls_Web_searchAccounts.Response> responses = TA_Cls_Web_searchAccounts.searchAccounts(request);
            System.debug('Searched TA Account List Results = ' + JSON.serialize(responses[0].accounts));
            return responses[0].accounts;
        } catch (exception e) {
            String errorMsg = e.getMessage();
            throw new AuraHandledException(ErrorMsg);
        }      
    }
    
    /*
    public class Response {
        @AuraEnabled public Boolean success { get; set; }
        @AuraEnabled public String message { get; set; }
        @AuraEnabled public List<AccountResponse> accounts;
        
        public Response(){

        }
        
        public Response(List<TA_Cls_Web_getAccounts.Response> responses) {
            TA_Cls_Web_getAccounts.Response response = responses[0];
            this.message = response.message;
            this.success = response.success;
	        this.accounts = new List<AccountResponse>{new AccountResponse(response)};
        }
    
    }*/
    
    @AuraEnabled
    public static List<Account> performAccountSearch(String searchTerm) {
        try {
            return [
                SELECT Id
                ,Name
                ,BillingAddress
                FROM Account
                WHERE Name LIKE :'%' + String.escapeSingleQuotes(searchTerm) + '%'
                AND RecordType.DeveloperName IN :allowableAccRTs
                WITH USER_MODE
                LIMIT 1000
            ];
        } catch (exception e) {
            String errorMsg = e.getMessage();
            throw new AuraHandledException(ErrorMsg);
        }
        
    }

    @AuraEnabled
    public static Id insertAccount(Account acc) {
        try {
            Id accId;
            
            TA_Cls_Web_insertAccount.Request request = new TA_Cls_Web_insertAccount.Request();
            request.accountName = acc.Name;
            request.firstName = acc.Customer_Contact_Name__c;
            request.lastName = '';
            request.businessType = acc.Business_Type__c;
            request.DBA = acc.Doing_Business_As_if_any__c;
            request.billingStreet = acc.BillingStreet;
            request.billingCity = acc.BillingCity;
            request.billingState = acc.BillingState;
            request.billingPostalCode = acc.BillingPostalCode;
            request.billingCountry = acc.BillingCountry;
            request.phone = acc.Phone;
            request.mobilePhone = acc.Customer_Contact_Phone__c;
            request.email = acc.Contact_Email__c;
            request.siren = acc.Federation_Id__c;
            System.debug(JSON.serialize(request));
            List<TA_Cls_Web_insertAccount.Response> responses = TA_Cls_Web_insertAccount.insertAccount(new List<TA_Cls_Web_insertAccount.Request>{request});
            System.debug(JSON.serialize(responses));
            if (responses.size() > 0) {
                accId = responses[0].accId;
            }
            
            return accId;
        } catch (exception e) {
            String errorMsg = e.getMessage();
            throw new AuraHandledException(ErrorMsg);
        }
        
    }

	public inherited sharing class UserInfoWrapper {
		@AuraEnabled public Boolean isDealer { get; set; }
		@AuraEnabled public Date startDate { get; set; }
		@AuraEnabled public Date expDate { get; set; }
		@AuraEnabled public Account dealerAccount { get; set; }
		@AuraEnabled public Account existingAccount { get; set; }
		@AuraEnabled public List<Account> recentAccounts { get; set; }

		public UserInfoWrapper() {
			this.isDealer = GC_Utility.isDealerPortalUser();
			this.startDate = Date.today();
			this.expDate = Date.today().addDays(7);
			this.recentAccounts = [
					SELECT Id
							,Name
							,BillingAddress
					FROM Account
					WHERE RecordType.DeveloperName IN :allowableAccRTs WITH USER_MODE
					ORDER BY CreatedDate DESC
					LIMIT 10
			];
		}
	}

}