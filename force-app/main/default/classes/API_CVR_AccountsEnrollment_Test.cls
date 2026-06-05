/*<!--
- @author  CAT FI 

- @description
- This is a test class for API_CVR_AccountsEnrollment

- Test for Ins
-->*/

@isTest
public  with sharing  class API_CVR_AccountsEnrollment_Test {

    @testSetup
    static void setup() {
        TA_Country__c countryUS = new TA_Country__c();
        countryUS.Name = 'US';
        countryUS.Country_Code__c = 'US';
        countryUS.GP_Currency_Code__c = 'USD';
        countryUS.GC_RR_Enable_PCC_Enrollment_API__c = true;
        countryUS.GP_Available_Language_Codes__c = 'en_US;es_US';
        insert countryUS;
    }
	
    @isTest static void handleErrorTest(){
        Test.startTest();
        API_Error_Handling.ErrorWrapper errw = new API_Error_Handling.ErrorWrapper();
        RestResponse res = new RestResponse();
        API_CVR_AccountsEnrollment.handleError(errw,res,400.201,'Test error',400);
        Test.stopTest();
    }
    
    @isTest static void subclassConstructorCodecover(){
        Test.startTest();
        new API_CVR_AccountsEnrollment.RequestWrapper();      
        new API_CVR_AccountsEnrollment.customerOrganizationDetails();
        new API_CVR_AccountsEnrollment.customerOrganizationDetails();
        new API_CVR_AccountsEnrollment.userDetails();
        new API_CVR_AccountsEnrollment.customerAddresses();
        new API_CVR_AccountsEnrollment.originationDetails();
        Test.stopTest();
    }
	    
    //@isTest
    public static void validate(String federationIdentifier) {
        if(federationIdentifier == null){
            federationIdentifier ='PSP-7896521';
        }
        String requestBody = '{\"customerOrganizationDetails\":{\"customerOrganizationBusinessName\":\"SANDIGGINGHOLDINGS\",\"customerOrganizationIdentifier\":\"297200000\",\"catVantageAccountNumber\":\"566363258\",\"dealerCode\":\"TD00\",\"accountType\":\"CatVantage\",\"accountCurrency\":\"USD\",\"dealerCustomerNumbers\":[\"TD00|ABC-123\",\"B030|DEF-457\"]},\"originationDetails\":{\"originationApplicationName\":\"PCC\",\"originationApplicationUserName\":\"admin@pcc@cat.com\"},\"userDetails\":{\"userEmail\":\"cat.customer@example.com\",\"userName\":\"cat.customer@example.com\",\"userFirstName\":\"John\",\"userLastName\":\"Doe\",\"catrecid\":\"' + federationIdentifier + '\",\"language\":\"en_US\",\"phoneNumber\":\"+1770-825-4940\",\"isRewardsContact\":true},\"customerAddresses\":[{\"address1\":\"101NashvilleBLVD\",\"address2\":null,\"address3\":null,\"cityName\":\"Nashville\",\"stateOrProvinceCode\":\"TN\",\"postalCode\":\"37203\",\"countryCode\":\"US\",\"addressType\":\"PRIMARY\"}]}';
        RestContext.request = new RestRequest();
        RestContext.request.requestURI = 'https://services-qa.cat.com/finance/accountManagement/v1/accounts/enrollment';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.addHeader('Content-Type', 'application/json');
        RestContext.request.addHeader('X-Cat-API-Tracking-Id', '6b04d4ac-e9e6-44ee-89e7-f5e7fb1cdd29');
        RestContext.request.RequestBody = Blob.valueOf(requestBody);
        
        RestContext.response = new RestResponse();
		
        try{
            Test.startTest();
            API_CVR_AccountsEnrollment.doPost();
            //System.assertEquals(expectedStatusCode, RestContext.response.statusCode);
            Test.stopTest();
        }
        catch(Exception e){
            System.debug('Generic Catch Debug');
        }
        
    }
    
    public static void validate5() {
        String requestBody = '{\"customerOrganizationDetails\":{\"customerOrganizationBusinessName\":\"SANDIGGINGHOLDINGS\",\"customerOrganizationIdentifier\":\"297200000\",\"catVantageAccountNumber\":\"566363258\",\"dealerCode\":\"TD00\",\"accountType\":\"CatVantage\",\"accountCurrency\":\"USD\",\"dealerCustomerNumbers\":[\"TD00|ABC-123\",\"B030|DEF-457\"]},\"originationDetails\":{\"originationApplicationName\":\"PCC\",\"originationApplicationUserName\":\"admin@pcc@cat.com\"},\"userDetails\":{\"userEmail\":\"cat.customer@example.com\",\"userName\":\"cat.customer@example.com\",\"userFirstName\":\"John\",\"userLastName\":\"Doe\",\"catrecid\":\"PSP-7796521\",\"language\":\"en_US\",\"phoneNumber\":\"+1770-825-4940\",\"isRewardsContact\":true},\"customerAddresses\":[{\"address1\":\"101NashvilleBLVD\",\"address2\":null,\"address3\":null,\"cityName\":\"Nashville\",\"stateOrProvinceCode\":\"TN\",\"postalCode\":\"37203\",\"countryCode\":\"US\",\"addressType\":\"PRIMARY\"}]}';
        RestContext.request = new RestRequest();
        RestContext.request.requestURI = 'https://services-qa.cat.com/finance/accountManagement/v1/accounts/enrollment';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.addHeader('Content-Type', 'application/json');
        RestContext.request.addHeader('X-Cat-API-Tracking-Id', '6b04d4ac-e9e6-44ee-89e7-f5e7fb1cdd29');
        RestContext.request.RequestBody = Blob.valueOf(requestBody);
        
        RestContext.response = new RestResponse();
		
        try{
            API_CVR_AccountsEnrollment.doPost();
            requestBody = '{\"customerOrganizationDetails\":{\"customerOrganizationBusinessName\":\"SANDIGGINGHOLDINGS\",\"customerOrganizationIdentifier\":\"297200000\",\"catVantageAccountNumber\":\"566363258\",\"dealerCode\":\"TD00\",\"accountType\":\"CatVantage\",\"accountCurrency\":\"USD\",\"dealerCustomerNumbers\":[\"TD00|ABC-123\",\"B030|DEF-457\"]},\"originationDetails\":{\"originationApplicationName\":\"PCC\",\"originationApplicationUserName\":\"admin@pcc@cat.com\"},\"userDetails\":{\"userEmail\":\"cat.customer@example.com\",\"userName\":\"cat.customer@example.com\",\"userFirstName\":\"John\",\"userLastName\":\"Doe\",\"catrecid\":\"PSP-7896521\",\"language\":\"en_US\",\"phoneNumber\":\"+1770-825-4940\",\"isRewardsContact\":true},\"customerAddresses\":[{\"address1\":\"101NashvilleBLVD\",\"address2\":null,\"address3\":null,\"cityName\":\"Nashville\",\"stateOrProvinceCode\":\"TN\",\"postalCode\":\"37203\",\"countryCode\":\"US\",\"addressType\":\"PRIMARY\"}]}';
            RestContext.request.RequestBody = Blob.valueOf(requestBody);
            
            RestContext.response = new RestResponse();
            API_CVR_AccountsEnrollment.doPost();
        }
        catch(Exception e){
            System.debug('Generic Catch Debug');
        }
        
    }
    
    // empty userLastName and customerOrganizationBusinessName
    public static void validate1() {
        String requestBody = '{\"customerOrganizationDetails\":{\"customerOrganizationBusinessName\":\"\",\"customerOrganizationIdentifier\":\"297200000\",\"catVantageAccountNumber\":\"566363258\",\"dealerCode\":\"TD00\",\"accountType\":\"CatVantage\",\"accountCurrency\":\"USD\",\"dealerCustomerNumbers\":[\"TD00|ABC-123\",\"B030|DEF-457\"]},\"originationDetails\":{\"originationApplicationName\":\"PCC\",\"originationApplicationUserName\":\"admin@pcc@cat.com\"},\"userDetails\":{\"userEmail\":\"cat.customer@example.com\",\"userName\":\"cat.customer@example.com\",\"userFirstName\":\"John\",\"userLastName\":\"\",\"catrecid\":\"PSP-7896521\",\"language\":\"en_US\",\"phoneNumber\":\"+1770-825-4940\",\"isRewardsContact\":true},\"customerAddresses\":[{\"address1\":\"101NashvilleBLVD\",\"address2\":null,\"address3\":null,\"cityName\":\"Nashville\",\"stateOrProvinceCode\":\"TN\",\"postalCode\":\"37203\",\"countryCode\":\"US\",\"addressType\":\"PRIMARY\"}]}';
        RestContext.request = new RestRequest();
        RestContext.request.requestURI = 'https://services-qa.cat.com/finance/accountManagement/v1/accounts/enrollment';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.addHeader('Content-Type', 'application/json');
        RestContext.request.addHeader('X-Cat-API-Tracking-Id', '6b04d4ac-e9e6-44ee-89e7-f5e7fb1cdd29');
        RestContext.request.RequestBody = Blob.valueOf(requestBody);
        
        RestContext.response = new RestResponse();
		
        try{
            Test.startTest();
            API_CVR_AccountsEnrollment.doPost();
            //System.assertEquals(expectedStatusCode, RestContext.response.statusCode);
            Test.stopTest();
        }
        catch(Exception e){
            System.debug('Generic Catch Debug');
        }
        
    }
    
    
    // invalid username
    public static void validate2() {
        String requestBody = '{\"customerOrganizationDetails\":{\"customerOrganizationBusinessName\":\"SANDIGGINGHOLDINGS\",\"customerOrganizationIdentifier\":\"297200000\",\"catVantageAccountNumber\":\"566363258\",\"dealerCode\":\"TD00\",\"accountType\":\"CatVantage\",\"accountCurrency\":\"USD\",\"dealerCustomerNumbers\":[\"TD00|ABC-123\",\"B030|DEF-457\"]},\"originationDetails\":{\"originationApplicationName\":\"PCC\",\"originationApplicationUserName\":\"admin@pcc@cat.com\"},\"userDetails\":{\"userEmail\":\"cat.customer@example.com\",\"userName\":\"cat.customerexample.com\",\"userFirstName\":\"John\",\"userLastName\":\"Dow\",\"catrecid\":\"PSP-7896521\",\"language\":\"en_US\",\"phoneNumber\":\"1770-825-4940\",\"isRewardsContact\":false},\"customerAddresses\":[{\"address1\":\"101NashvilleBLVD\",\"address2\":null,\"address3\":null,\"cityName\":\"Nashville\",\"stateOrProvinceCode\":\"TN\",\"postalCode\":\"37203\",\"countryCode\":\"US\",\"addressType\":\"PRIMARY\"}]}';
        RestContext.request = new RestRequest();
        RestContext.request.requestURI = 'https://services-qa.cat.com/finance/accountManagement/v1/accounts/enrollment';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.addHeader('Content-Type', 'application/json');
        RestContext.request.addHeader('X-Cat-API-Tracking-Id', '6b04d4ac-e9e6-44ee-89e7-f5e7fb1cdd29');
        RestContext.request.RequestBody = Blob.valueOf(requestBody);
        
        RestContext.response = new RestResponse();
		
        try{
            Test.startTest();
            API_CVR_AccountsEnrollment.doPost();
            //System.assertEquals(expectedStatusCode, RestContext.response.statusCode);
            Test.stopTest();
        }
        catch(Exception e){
            System.debug('Generic Catch Debug');
        }
        
    }
  
    // invalid userName
    public static void validate3() {
        String requestBody = '{\"customerOrganizationDetails\":{\"customerOrganizationBusinessName\":\"SANDIGGINGHOLDINGS\",\"customerOrganizationIdentifier\":\"297200000\",\"catVantageAccountNumber\":\"566363258\",\"dealerCode\":\"TD00\",\"accountType\":\"CatVantage\",\"accountCurrency\":\"USD\",\"dealerCustomerNumbers\":[\"TD00|ABC-123\",\"B030|DEF-457\"]},\"originationDetails\":{\"originationApplicationName\":\"PCC\",\"originationApplicationUserName\":\"admin@pcc@cat.com\"},\"userDetails\":{\"userEmail\":\"cat.customerexample.com\",\"userName\":\"cat.customerexample.com\",\"userFirstName\":\"John\",\"userLastName\":\"Dow\",\"catrecid\":\"PSP-7896521\",\"language\":\"en_US\",\"phoneNumber\":\"+1770-825-4940\",\"isRewardsContact\":true},\"customerAddresses\":[{\"address1\":\"101NashvilleBLVD\",\"address2\":null,\"address3\":null,\"cityName\":\"Nashville\",\"stateOrProvinceCode\":\"TN\",\"postalCode\":\"37203\",\"countryCode\":\"US\",\"addressType\":\"PRIMARY\"}]}';
        RestContext.request = new RestRequest();
        RestContext.request.requestURI = 'https://services-qa.cat.com/finance/accountManagement/v1/accounts/enrollment';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.addHeader('Content-Type', 'application/json');
        RestContext.request.addHeader('X-Cat-API-Tracking-Id', '6b04d4ac-e9e6-44ee-89e7-f5e7fb1cdd29');
        RestContext.request.RequestBody = Blob.valueOf(requestBody);
        
        RestContext.response = new RestResponse();
		
        try{
            Test.startTest();
            API_CVR_AccountsEnrollment.doPost();
            //System.assertEquals(expectedStatusCode, RestContext.response.statusCode);
            Test.stopTest();
        }
        catch(Exception e){
            System.debug('Generic Catch Debug');
        }
        
    }
    
    // account currency invalid
    public static void validate4() {
        String requestBody = '{\"customerOrganizationDetails\":{\"customerOrganizationBusinessName\":\"SANDIGGINGHOLDINGS\",\"customerOrganizationIdentifier\":\"297200000\",\"catVantageAccountNumber\":\"566363258\",\"dealerCode\":\"TD00\",\"accountType\":\"CatVantage\",\"accountCurrency\":\"INR\",\"dealerCustomerNumbers\":[\"TD00|ABC-123\",\"B030|DEF-457\"]},\"originationDetails\":{\"originationApplicationName\":\"PCC\",\"originationApplicationUserName\":\"admin@pcc@cat.com\"},\"userDetails\":{\"userEmail\":\"cat.customer@example.com\",\"userName\":\"cat.customer@example.com\",\"userFirstName\":\"John\",\"userLastName\":\"Doe\",\"catrecid\":\"PZP-7896521\",\"language\":\"en_US\",\"phoneNumber\":\"+1770-825-4940\",\"isRewardsContact\":true},\"customerAddresses\":[{\"address1\":\"101NashvilleBLVD\",\"address2\":null,\"address3\":null,\"cityName\":\"Nashville\",\"stateOrProvinceCode\":\"TN\",\"postalCode\":\"37203\",\"countryCode\":\"US\",\"addressType\":\"PRIMARY\"}]}';
        RestContext.request = new RestRequest();
        RestContext.request.requestURI = 'https://services-qa.cat.com/finance/accountManagement/v1/accounts/enrollment';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.addHeader('Content-Type', 'application/json');
        RestContext.request.addHeader('X-Cat-API-Tracking-Id', '6b04d4ac-e9e6-44ee-89e7-f5e7fb1cdd29');
        RestContext.request.RequestBody = Blob.valueOf(requestBody);
        
        RestContext.response = new RestResponse();
		
        try{
            Test.startTest();
            API_CVR_AccountsEnrollment.doPost();
            //System.assertEquals(expectedStatusCode, RestContext.response.statusCode);
            Test.stopTest();
        }
        catch(Exception e){
            System.debug('Generic Catch Debug');
        }
        
    }
  
    @isTest
    static void validateAPI() {
        List<CVR_API_Settings__mdt> countrydata = new List<CVR_API_Settings__mdt>();
        countrydata = [SELECT Label, Country_Name__c, Default_language__c FROM CVR_API_Settings__mdt];
        validate(null);
        validate5();
    }
    
    @isTest
    static void validateAPICaseOne() {
        List<CVR_API_Settings__mdt> countrydata = new List<CVR_API_Settings__mdt>();
        countrydata = [SELECT Label, Country_Name__c, Default_language__c FROM CVR_API_Settings__mdt];
        
        Account loyaltyacc = new Account();
        loyaltyacc.Name = 'SAN DIGGING HOLDINGS';
        loyaltyacc.RR_CCID__c = '297200000';
        loyaltyacc.AccountNumber = '566363258';
        loyaltyacc.RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type');
        loyaltyacc.RR_Loyalty_Account_Status__c = 'Active';
        insert loyaltyacc;
        validate(null);
    }
     @isTest
    static void validateAPDealerCode() {
        List<CVR_API_Settings__mdt> countrydata = new List<CVR_API_Settings__mdt>();
        countrydata = [SELECT Label, Country_Name__c, Default_language__c FROM CVR_API_Settings__mdt];
        
        Account loyaltyacc = new Account();
        loyaltyacc.Name = 'SAN DIGGING HOLDINGS';
        loyaltyacc.RR_CCID__c = '297200000';
        loyaltyacc.AccountNumber = '566363258';
        loyaltyacc.RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type');
        loyaltyacc.RR_Loyalty_Account_Status__c = 'Active';
        insert loyaltyacc;
        Dealer_Location__c testDealer = new Dealer_Location__c(
        Name = 'TD00',
        Dealer_Name__c = 'Test Dealer',
        Dealer_Location_Name__c = 'Test Dealer Loc',
        Store_Type__c = 'PRIMARY', 
        Dealer_Code__c = 'TD00');
        insert testDealer;
        
        validate(null);
    }
     @isTest
    static void validateAPDealerCodeANdExisting() {
        List<CVR_API_Settings__mdt> countrydata = new List<CVR_API_Settings__mdt>();
        countrydata = [SELECT Label, Country_Name__c, Default_language__c FROM CVR_API_Settings__mdt];
        
        
        Account loyaltyacc = new Account();
        loyaltyacc.Name = 'SAN DIGGING HOLDINGS';
        loyaltyacc.RR_CCID__c = '297200000';
        loyaltyacc.AccountNumber = '566363258';
        loyaltyacc.RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type');
        loyaltyacc.RR_Loyalty_Account_Status__c = 'Active';
        insert loyaltyacc;
        
        Contact contact = new Contact();
        contact.FirstName = 'John';
        contact.LastName = 'Doe';
        contact.Email = 'cat.customer@example.com';
        contact.AccountId = loyaltyacc.Id;
        insert contact;
        
        Dealer_Location__c testDealer = new Dealer_Location__c(
        Name = 'TD00',
        Dealer_Name__c = 'Test Dealer',
        Dealer_Location_Name__c = 'Test Dealer Loc',
        Store_Type__c = 'PRIMARY', 
        Dealer_Code__c = 'TD00');
        insert testDealer;
        Integer randomNumber = Integer.valueof((Math.random() * 100));
        String username = 'cat.cu' + String.valueOf(randomNumber) + 'stomer@example.com';
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        user userFPD = new user(
            CCID__C = loyaltyacc.RR_CCID__C,
            Cat_Top_Level_Organization_Code__c = loyaltyacc.RR_CCID__C,
            Company_Associated_in_B2C__c = loyaltyacc.Name,
            Cat_Affiliation_Org_Code__c = '297200000',            
            username = username,
            CommunityNickname = 'john',
            alias = 'john',
            firstName = 'John',
            lastName = 'Doe',
            localesidkey = 'en_US',
            languagelocalekey = 'en_US',
            DefaultCurrencyIsoCode = 'USD',
            CurrencyIsoCode = 'USD',
            timeZoneSidKey = 'GMT',
            FederationIdentifier = 'PSP-7896524',
            ContactId = contact.Id,
            Email = username,
            emailEncodingKey = 'UTF-8', //ISO-8859-1
            IsActive = true,
            Portal_Country__c = 'US',
            Portal_Language__c = 'en_US',
            Portal_Locale__c = 'en_US',
            profileId = profileId,
            AlertsEmail6__c = true,
            FPD_Division__c = 'FPD',
            FPD_Office__c = 'Support',
            Business_Division__c = 'Support',
            MCF_Home__c = 'Home',
            CWS_ID__c = username,
            AlertsEmail1__c = true,
            AlertsEmail2__c = true,
            AlertsEmail4__c = true,
            AlertsEmail5__c = true,
            AlertsEmail7__c = true
        );
        insert userFPD;
        validate(null);
    }
     @isTest
    static void validateAPDealerCVR_Exists() {
        List<CVR_API_Settings__mdt> countrydata = new List<CVR_API_Settings__mdt>();
        countrydata = [SELECT Label, Country_Name__c, Default_language__c FROM CVR_API_Settings__mdt];
        
        
        Account loyaltyacc = new Account();
        loyaltyacc.Name = 'SAN DIGGING HOLDINGS';
        loyaltyacc.RR_CCID__c = '297200000';
        loyaltyacc.AccountNumber = '566363258';
        loyaltyacc.RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type');
        loyaltyacc.RR_Loyalty_Account_Status__c = 'Active';
        insert loyaltyacc;
        
        Account comercialAccount = new Account();
        comercialAccount.Name = 'SAN DIGGING HOLDINGS1';
        comercialAccount.RR_CCID__c = '2972000001';
        comercialAccount.AccountNumber = '5663632581';
        comercialAccount.RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type');
        //comercialAccount.RR_Loyalty_Account_Status__c = 'Active';
        insert comercialAccount;
        
        Contact contact = new Contact();
        contact.FirstName = 'John';
        contact.LastName = 'Doe';
        contact.Email = 'cat.customer@example.com';
        contact.AccountId = comercialAccount.Id;
        insert contact;
        
        Dealer_Location__c testDealer = new Dealer_Location__c(
        Name = 'TD00',
        Dealer_Name__c = 'Test Dealer',
        Dealer_Location_Name__c = 'Test Dealer Loc',
        Store_Type__c = 'PRIMARY', 
        Dealer_Code__c = 'TD00');
        insert testDealer;
        Integer randomNumber = Integer.valueof((Math.random() * 100));
        String username = 'cat.cu' + String.valueOf(randomNumber) + 'stomer@example.com';
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        user userFPD = new user(
            CCID__C = loyaltyacc.RR_CCID__C,
            Cat_Top_Level_Organization_Code__c = loyaltyacc.RR_CCID__C,
            Company_Associated_in_B2C__c = loyaltyacc.Name,
            Cat_Affiliation_Org_Code__c = '297200000',            
            username = username,
            CommunityNickname = 'john',
            alias = 'john',
            firstName = 'John',
            lastName = 'Doe',
            localesidkey = 'en_US',
            languagelocalekey = 'en_US',
            DefaultCurrencyIsoCode = 'USD',
            CurrencyIsoCode = 'USD',
            timeZoneSidKey = 'GMT',
            FederationIdentifier = 'PSP-7896522',
            ContactId = contact.Id,
            Email = username,
            emailEncodingKey = 'UTF-8', //ISO-8859-1
            IsActive = true,
            Portal_Country__c = 'US',
            Portal_Language__c = 'en_US',
            Portal_Locale__c = 'en_US',
            profileId = profileId,
            AlertsEmail6__c = true,
            FPD_Division__c = 'FPD',
            FPD_Office__c = 'Support',
            Business_Division__c = 'Support',
            MCF_Home__c = 'Home',
            CWS_ID__c = username,
            AlertsEmail1__c = true,
            AlertsEmail2__c = true,
            AlertsEmail4__c = true,
            AlertsEmail5__c = true,
            AlertsEmail7__c = true
        );
        insert userFPD;
         AccountShare accShareCCC = New AccountShare(
          accountId = loyaltyacc.Id,
            UserOrGroupId = userFPD.Id,
            AccountAccessLevel = 'Edit',
            OpportunityAccessLevel = 'Read'
        );
        //Insert accShareCCC;
        validate(null);
    }
     @isTest
    static void validateNoLoyalty() {
        List<CVR_API_Settings__mdt> countrydata = new List<CVR_API_Settings__mdt>();
        countrydata = [SELECT Label, Country_Name__c, Default_language__c FROM CVR_API_Settings__mdt];
        
        
        /*Account loyaltyacc = new Account();
        loyaltyacc.Name = 'SAN DIGGING HOLDINGS';
        loyaltyacc.RR_CCID__c = '297200000';
        loyaltyacc.AccountNumber = '566363258';
        loyaltyacc.RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type');
        loyaltyacc.RR_Loyalty_Account_Status__c = 'Active';
        insert loyaltyacc;*/
        
        Account comercialAccount = new Account();
        comercialAccount.Name = 'SAN DIGGING HOLDINGS1';
        comercialAccount.RR_CCID__c = '2972000001';
        comercialAccount.AccountNumber = '5663632581';
        comercialAccount.RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type');
        //comercialAccount.RR_Loyalty_Account_Status__c = 'Active';
        insert comercialAccount;
        
        Contact contact = new Contact();
        contact.FirstName = 'John';
        contact.LastName = 'Doe';
        contact.Email = 'cat.customer@example.com';
        contact.AccountId = comercialAccount.Id;
        insert contact;
        
        Dealer_Location__c testDealer = new Dealer_Location__c(
        Name = 'TD00',
        Dealer_Name__c = 'Test Dealer',
        Dealer_Location_Name__c = 'Test Dealer Loc',
        Store_Type__c = 'PRIMARY', 
        Dealer_Code__c = 'TD00');
        insert testDealer;
        Integer randomNumber = Integer.valueof((Math.random() * 100));
        String username = 'cat.cu' + String.valueOf(randomNumber) + 'stomer@example.com';
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        user userFPD = new user(
            CCID__C = comercialAccount.RR_CCID__C,
            Cat_Top_Level_Organization_Code__c = comercialAccount.RR_CCID__C,
            Company_Associated_in_B2C__c = comercialAccount.Name,
            Cat_Affiliation_Org_Code__c = '297200000',            
            username = username,
            CommunityNickname = 'john',
            alias = 'john',
            firstName = 'John',
            lastName = 'Doe',
            localesidkey = 'en_US',
            languagelocalekey = 'en_US',
            DefaultCurrencyIsoCode = 'USD',
            CurrencyIsoCode = 'USD',
            timeZoneSidKey = 'GMT',
            FederationIdentifier = 'PSP-7896526',
            ContactId = contact.Id,
            Email = username,
            emailEncodingKey = 'UTF-8', //ISO-8859-1
            IsActive = true,
            Portal_Country__c = 'US',
            Portal_Language__c = 'en_US',
            Portal_Locale__c = 'en_US',
            profileId = profileId,
            AlertsEmail6__c = true,
            FPD_Division__c = 'FPD',
            FPD_Office__c = 'Support',
            Business_Division__c = 'Support',
            MCF_Home__c = 'Home',
            CWS_ID__c = username,
            AlertsEmail1__c = true,
            AlertsEmail2__c = true,
            AlertsEmail4__c = true,
            AlertsEmail5__c = true,
            AlertsEmail7__c = true
        );
        insert userFPD;
        validate(null);
    }
    @isTest
    static void validateNoLoyaltyAsUser() {
        List<CVR_API_Settings__mdt> countrydata = new List<CVR_API_Settings__mdt>();
        countrydata = [SELECT Label, Country_Name__c, Default_language__c FROM CVR_API_Settings__mdt];
        
        
        Account comercialAccount = new Account();
        comercialAccount.Name = 'SAN DIGGING HOLDINGS1';
        comercialAccount.RR_CCID__c = '2972000001';
        comercialAccount.AccountNumber = '5663632581';
        comercialAccount.RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type');
        //comercialAccount.RR_Loyalty_Account_Status__c = 'Active';
        insert comercialAccount;
        
        Contact contact = new Contact();
        contact.FirstName = 'John';
        contact.LastName = 'Doe';
        contact.Email = 'cat.customer@example.com';
        contact.AccountId = comercialAccount.Id;
        insert contact;
        
        Dealer_Location__c testDealer = new Dealer_Location__c(
        Name = 'TD00',
        Dealer_Name__c = 'Test Dealer',
        Dealer_Location_Name__c = 'Test Dealer Loc',
        Store_Type__c = 'PRIMARY', 
        Dealer_Code__c = 'TD00');
        insert testDealer;
        Integer randomNumber = Integer.valueof((Math.random() * 100));
        String username = 'cat.cu' + String.valueOf(randomNumber) + 'stomer@example.com';
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        validate5();
      
    }
    @isTest
    static void validateNoLoyaltyNoContact() {
        List<CVR_API_Settings__mdt> countrydata = new List<CVR_API_Settings__mdt>();
        countrydata = [SELECT Label, Country_Name__c, Default_language__c FROM CVR_API_Settings__mdt];
        
        
        Account comercialAccount = new Account();
        comercialAccount.Name = 'SAN DIGGING HOLDINGS1';
        comercialAccount.RR_CCID__c = '2972000001';
        comercialAccount.AccountNumber = '5663632581';
        comercialAccount.RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type');
        //comercialAccount.RR_Loyalty_Account_Status__c = 'Active';
        insert comercialAccount;
        
        Dealer_Location__c testDealer = new Dealer_Location__c(
        Name = 'TD00',
        Dealer_Name__c = 'Test Dealer',
        Dealer_Location_Name__c = 'Test Dealer Loc',
        Store_Type__c = 'PRIMARY', 
        Dealer_Code__c = 'TD00');
        insert testDealer;
        Integer randomNumber = Integer.valueof((Math.random() * 100));
        String username = 'cat.cu' + String.valueOf(randomNumber) + 'stomer@example.com';
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        validate5();
      
    }
      @isTest
    static void validateNoLoyaltyNoUser() {
        List<CVR_API_Settings__mdt> countrydata = new List<CVR_API_Settings__mdt>();
        countrydata = [SELECT Label, Country_Name__c, Default_language__c FROM CVR_API_Settings__mdt];
        
        Account comercialAccount = new Account();
        comercialAccount.Name = 'SAN DIGGING HOLDINGS1';
        comercialAccount.RR_CCID__c = '2972000001';
        comercialAccount.AccountNumber = '5663632581';
        comercialAccount.RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type');
        insert comercialAccount;
        
        Contact contact = new Contact();
        contact.FirstName = 'John';
        contact.LastName = 'Doe';
        contact.Email = 'cat.customer@example.com';
        contact.AccountId = comercialAccount.Id;
        insert contact;
        
        Dealer_Location__c testDealer = new Dealer_Location__c(
        Name = 'TD00',
        Dealer_Name__c = 'Test Dealer',
        Dealer_Location_Name__c = 'Test Dealer Loc',
        Store_Type__c = 'PRIMARY', 
        Dealer_Code__c = 'TD00');
        insert testDealer;
        Integer randomNumber = Integer.valueof((Math.random() * 100));
        String username = 'cat.cu' + String.valueOf(randomNumber) + 'stomer@example.com';
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        user userFPD = new user(
            CCID__C = comercialAccount.RR_CCID__C,
            Cat_Top_Level_Organization_Code__c = comercialAccount.RR_CCID__C,
            Company_Associated_in_B2C__c = comercialAccount.Name,
            Cat_Affiliation_Org_Code__c = '297200000',            
            username = username,
            CommunityNickname = 'john',
            alias = 'john',
            firstName = 'John',
            lastName = 'Doe',
            localesidkey = 'en_US',
            languagelocalekey = 'en_US',
            DefaultCurrencyIsoCode = 'USD',
            CurrencyIsoCode = 'USD',
            timeZoneSidKey = 'GMT',
            FederationIdentifier = 'PSP-7896522',
            ContactId = contact.Id,
            Email = username,
            emailEncodingKey = 'UTF-8', //ISO-8859-1
            IsActive = true,
            Portal_Country__c = 'US',
            Portal_Language__c = 'en_US',
            Portal_Locale__c = 'en_US',
            profileId = profileId,
            AlertsEmail6__c = true,
            FPD_Division__c = 'FPD',
            FPD_Office__c = 'Support',
            Business_Division__c = 'Support',
            MCF_Home__c = 'Home',
            CWS_ID__c = username,
            AlertsEmail1__c = true,
            AlertsEmail2__c = true,
            AlertsEmail4__c = true,
            AlertsEmail5__c = true,
            AlertsEmail7__c = true
        );
        insert userFPD;
        validate(null);
    }
    @isTest
    static void validateAPICaseOneErr() {
        List<CVR_API_Settings__mdt> countrydata = new List<CVR_API_Settings__mdt>();
        countrydata = [SELECT Label, Country_Name__c, Default_language__c FROM CVR_API_Settings__mdt];
        
        Account loyaltyacc = new Account();
        loyaltyacc.Name = 'SAN DIGGING HOLDINGS';
        loyaltyacc.RR_CCID__c = '297200000';
        loyaltyacc.AccountNumber = '566363258';
        loyaltyacc.RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type');
        loyaltyacc.RR_Loyalty_Account_Status__c = 'Active';
        insert loyaltyacc;
        validate1();
    }
    
    @isTest
    static void validateAPICaseOneErr2() {
        List<CVR_API_Settings__mdt> countrydata = new List<CVR_API_Settings__mdt>();
        countrydata = [SELECT Label, Country_Name__c, Default_language__c FROM CVR_API_Settings__mdt];
        
        Account loyaltyacc = new Account();
        loyaltyacc.Name = 'SAN DIGGING HOLDINGS';
        loyaltyacc.RR_CCID__c = '297200000';
        loyaltyacc.AccountNumber = '566363258';
        loyaltyacc.RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type');
        loyaltyacc.RR_Loyalty_Account_Status__c = 'Active';
        insert loyaltyacc;
        validate2();
    }
    
    @isTest
    static void validateAPICaseOneErr3() {
        List<CVR_API_Settings__mdt> countrydata = new List<CVR_API_Settings__mdt>();
        countrydata = [SELECT Label, Country_Name__c, Default_language__c FROM CVR_API_Settings__mdt];
        
        Account loyaltyacc = new Account();
        loyaltyacc.Name = 'SAN DIGGING HOLDINGS';
        loyaltyacc.RR_CCID__c = '297200000';
        loyaltyacc.AccountNumber = '566363258';
        loyaltyacc.RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type');
        loyaltyacc.RR_Loyalty_Account_Status__c = 'Active';
        insert loyaltyacc;
        validate3();
    }
    
    @isTest
    static void validateAPICase3InvalidAccountCurrency() {
        List<CVR_API_Settings__mdt> countrydata = new List<CVR_API_Settings__mdt>();
        countrydata = [SELECT Label, Country_Name__c, Default_language__c FROM CVR_API_Settings__mdt];
        
        Account prospectacc = new Account();
        prospectacc.Name = 'SAN DIGGING HOLDINGS';
        prospectacc.RR_CCID__c = '297200001';
        prospectacc.AccountNumber = '566363259';
        prospectacc.RecordTypeId = AdminUtility.getAccountRecordTypeId('Prospect_Account_Type');
        insert prospectacc;
        
        Contact contact = new Contact();
        contact.FirstName = 'John';
        contact.LastName = 'Doe';
        contact.Email = 'cat.customer@example.com';
        contact.AccountId = prospectacc.Id;
        insert contact;
        
        Integer randomNumber = Integer.valueof((Math.random() * 100));
        String username = 'cat.cu' + String.valueOf(randomNumber) + 'stomer@example.com';
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        
        User user = new user(
            CCID__C = prospectacc.RR_CCID__C,
            Cat_Top_Level_Organization_Code__c = prospectacc.RR_CCID__C,
            Company_Associated_in_B2C__c = prospectacc.Name,
            Cat_Affiliation_Org_Code__c = '297200000',            
            username = username,
            CommunityNickname = 'john',
            alias = 'john',
            firstName = 'John',
            lastName = 'Doe',
            localesidkey = 'en_US',
            languagelocalekey = 'en_US',
            DefaultCurrencyIsoCode = 'USD',
            CurrencyIsoCode = 'USD',
            timeZoneSidKey = 'GMT',
            FederationIdentifier = 'PZP-7896521',
            ContactId = contact.Id,
            Email = username,
            emailEncodingKey = 'UTF-8', //ISO-8859-1
            IsActive = true,
            Portal_Country__c = 'US',
            Portal_Language__c = 'en_US',
            Portal_Locale__c = 'en_US',
            profileId = profileId,
            AlertsEmail6__c = true,
            FPD_Division__c = 'FPD',
            FPD_Office__c = 'Support',
            Business_Division__c = 'Support',
            MCF_Home__c = 'Home',
            CWS_ID__c = username,
            AlertsEmail1__c = true,
            AlertsEmail2__c = true,
            AlertsEmail4__c = true,
            AlertsEmail5__c = true,
            AlertsEmail7__c = true
        );
        insert user;
        
        validate4();
    }

    @isTest
    static void validateAPICaseTwo() {
        List<CVR_API_Settings__mdt> countrydata = new List<CVR_API_Settings__mdt>();
        countrydata = [SELECT Label, Country_Name__c, Default_language__c FROM CVR_API_Settings__mdt];
        
        Account loyaltyacc = new Account();
        loyaltyacc.Name = 'SAN DIGGING HOLDINGS';
        loyaltyacc.RR_CCID__c = '297200000';
        loyaltyacc.AccountNumber = '566363258';
        loyaltyacc.RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type');
        loyaltyacc.RR_Loyalty_Account_Status__c = 'Active';
        insert loyaltyacc;
        
        Account prospectacc = new Account();
        prospectacc.Name = 'SAN DIGGING HOLDINGS';
        prospectacc.RR_CCID__c = '297200001';
        prospectacc.AccountNumber = '566363259';
        prospectacc.RecordTypeId = AdminUtility.getAccountRecordTypeId('Prospect_Account_Type');
        insert prospectacc;
        
        Contact contact = new Contact();
        contact.FirstName = 'John';
        contact.LastName = 'Doe';
        contact.Email = 'cat.customer@example.com';
        contact.AccountId = prospectacc.Id;
        insert contact;
        
        Integer randomNumber = Integer.valueof((Math.random() * 100));
        String username = 'cat.cu' + String.valueOf(randomNumber) + 'stomer@example.com';
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        
        User user = new user(
            CCID__C = loyaltyacc.RR_CCID__C,
            Cat_Top_Level_Organization_Code__c = loyaltyacc.RR_CCID__C,
            Company_Associated_in_B2C__c = loyaltyacc.Name,
            Cat_Affiliation_Org_Code__c = loyaltyacc.RR_CCID__C,            
            username = username,
            CommunityNickname = 'john',
            alias = 'john',
            firstName = 'John',
            lastName = 'Doe',
            localesidkey = 'en_US',
            languagelocalekey = 'en_US',
            DefaultCurrencyIsoCode = 'USD',
            CurrencyIsoCode = 'USD',
            timeZoneSidKey = 'GMT',
            FederationIdentifier = 'PSP-7896' + String.valueOf(randomNumber),
            ContactId = contact.Id,
            Email = username,
            emailEncodingKey = 'UTF-8', //ISO-8859-1
            IsActive = true,
            Portal_Country__c = 'US',
            Portal_Language__c = 'en_US',
            Portal_Locale__c = 'en_US',
            profileId = profileId,
            AlertsEmail6__c = true,
            FPD_Division__c = 'FPD',
            FPD_Office__c = 'Support',
            Business_Division__c = 'Support',
            MCF_Home__c = 'Home',
            CWS_ID__c = username,
            AlertsEmail1__c = true,
            AlertsEmail2__c = true,
            AlertsEmail4__c = true,
            AlertsEmail5__c = true,
            AlertsEmail7__c = true
        );
        insert user;
        
        validate(null);
    }
    
    @isTest
    static void validateAPICaseThree() {
        List<CVR_API_Settings__mdt> countrydata = new List<CVR_API_Settings__mdt>();
        countrydata = [SELECT Label, Country_Name__c, Default_language__c FROM CVR_API_Settings__mdt];
        
        Account prospectacc = new Account();
        prospectacc.Name = 'SAN DIGGING HOLDINGS';
        prospectacc.RR_CCID__c = '297200001';
        prospectacc.AccountNumber = '566363259';
        prospectacc.RecordTypeId = AdminUtility.getAccountRecordTypeId('Prospect_Account_Type');
        insert prospectacc;
        
        Contact contact = new Contact();
        contact.FirstName = 'John';
        contact.LastName = 'Doe';
        contact.Email = 'cat.customer@example.com';
        contact.AccountId = prospectacc.Id;
        insert contact;
        
        Integer randomNumber = Integer.valueof((Math.random() * 100));
        String username = 'cat.cu' + String.valueOf(randomNumber) + 'stomer@example.com';
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        
        User user = new user(
            CCID__C = prospectacc.RR_CCID__C,
            Cat_Top_Level_Organization_Code__c = prospectacc.RR_CCID__C,
            Company_Associated_in_B2C__c = prospectacc.Name,
            Cat_Affiliation_Org_Code__c = '297200000',            
            username = username,
            CommunityNickname = 'john',
            alias = 'john',
            firstName = 'John',
            lastName = 'Doe',
            localesidkey = 'en_US',
            languagelocalekey = 'en_US',
            DefaultCurrencyIsoCode = 'USD',
            CurrencyIsoCode = 'USD',
            timeZoneSidKey = 'GMT',
            // FederationIdentifier = 'PSP-7896521',
            FederationIdentifier ='PSP-7893' + String.valueOf(randomNumber),
            ContactId = contact.Id,
            Email = username,
            emailEncodingKey = 'UTF-8', //ISO-8859-1
            IsActive = true,
            Portal_Country__c = 'US',
            Portal_Language__c = 'en_US',
            Portal_Locale__c = 'en_US',
            profileId = profileId,
            AlertsEmail6__c = true,
            FPD_Division__c = 'FPD',
            FPD_Office__c = 'Support',
            Business_Division__c = 'Support',
            MCF_Home__c = 'Home',
            CWS_ID__c = username,
            AlertsEmail1__c = true,
            AlertsEmail2__c = true,
            AlertsEmail4__c = true,
            AlertsEmail5__c = true,
            AlertsEmail7__c = true
        );
        insert user;
        
        validate(user.FederationIdentifier);
    }
    
    @isTest
    static void validateAPICaseFour() {
        List<CVR_API_Settings__mdt> countrydata = new List<CVR_API_Settings__mdt>();
        countrydata = [SELECT Label, Country_Name__c, Default_language__c FROM CVR_API_Settings__mdt];
        
        Account prospectacc = new Account();
        prospectacc.Name = 'SAN DIGGING HOLDINGS';
        prospectacc.RR_CCID__c = '297200001';
        prospectacc.AccountNumber = '566363259';
        prospectacc.RecordTypeId = AdminUtility.getAccountRecordTypeId('Prospect_Account_Type');
        insert prospectacc;
        
        Contact contact = new Contact();
        contact.FirstName = 'John';
        contact.LastName = 'Doe';
        contact.Email = 'cat.customer@example.com';
        contact.AccountId = prospectacc.Id;
        insert contact;
        
        Integer randomNumber = Integer.valueof((Math.random() * 100));
        String username = 'cat.cu' + String.valueOf(randomNumber) + 'stomer@example.com';
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        
        User user = new user(
            CCID__C = prospectacc.RR_CCID__C,
            Cat_Top_Level_Organization_Code__c = prospectacc.RR_CCID__C,
            Company_Associated_in_B2C__c = prospectacc.Name,
            Cat_Affiliation_Org_Code__c = prospectacc.RR_CCID__C,            
            username = username,
            CommunityNickname = 'john',
            alias = 'john',
            firstName = 'John',
            lastName = 'Doe',
            localesidkey = 'en_US',
            languagelocalekey = 'en_US',
            DefaultCurrencyIsoCode = 'USD',
            CurrencyIsoCode = 'USD',
            timeZoneSidKey = 'GMT',
            // FederationIdentifier = 'PSP-7896521',
            FederationIdentifier = 'PSP-7894' + String.valueOf(randomNumber),
            ContactId = contact.Id,
            Email = username,
            emailEncodingKey = 'UTF-8', //ISO-8859-1
            IsActive = true,
            Portal_Country__c = 'US',
            Portal_Language__c = 'en_US',
            Portal_Locale__c = 'en_US',
            profileId = profileId,
            AlertsEmail6__c = true,
            FPD_Division__c = 'FPD',
            FPD_Office__c = 'Support',
            Business_Division__c = 'Support',
            MCF_Home__c = 'Home',
            CWS_ID__c = username,
            AlertsEmail1__c = true,
            AlertsEmail2__c = true,
            AlertsEmail4__c = true,
            AlertsEmail5__c = true,
            AlertsEmail7__c = true
        );
        insert user;
        
        validate(user.FederationIdentifier);
    }
    
    @isTest
    static void validateAPICaseFive() {
        List<CVR_API_Settings__mdt> countrydata = new List<CVR_API_Settings__mdt>();
        countrydata = [SELECT Label, Country_Name__c, Default_language__c FROM CVR_API_Settings__mdt];
        
        Account loyaltyacc = new Account();
        loyaltyacc.Name = 'SAN DIGGING HOLDINGS';
        loyaltyacc.RR_CCID__c = '297200000';
        loyaltyacc.AccountNumber = '566363258';
        loyaltyacc.RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type');
        loyaltyacc.RR_Loyalty_Account_Status__c = 'Active';
        insert loyaltyacc;
        
        Account prospectacc = new Account();
        prospectacc.Name = 'SAN DIGGING HOLDINGS';
        prospectacc.RR_CCID__c = '297200001';
        prospectacc.AccountNumber = '566363259';
        prospectacc.RecordTypeId = AdminUtility.getAccountRecordTypeId('Prospect_Account_Type');
        insert prospectacc;
        
        Contact contact = new Contact();
        contact.FirstName = 'John';
        contact.LastName = 'Doe';
        contact.Email = 'cat.customer@example.com';
        contact.AccountId = prospectacc.Id;
        insert contact;
        
        Integer randomNumber = Integer.valueof((Math.random() * 100));
        String username = 'cat.cu' + String.valueOf(randomNumber) + 'stomer@example.com';
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        
        User user = new user(
            CCID__C = loyaltyacc.RR_CCID__C,
            Cat_Top_Level_Organization_Code__c = loyaltyacc.RR_CCID__C,
            Company_Associated_in_B2C__c = loyaltyacc.Name,
            Cat_Affiliation_Org_Code__c = loyaltyacc.RR_CCID__C,            
            username = username,
            CommunityNickname = 'john',
            alias = 'john',
            firstName = 'John',
            lastName = 'Doe',
            localesidkey = 'en_US',
            languagelocalekey = 'en_US',
            DefaultCurrencyIsoCode = 'USD',
            CurrencyIsoCode = 'USD',
            timeZoneSidKey = 'GMT',
            // FederationIdentifier = 'PSP-7896521',
            FederationIdentifier = 'PSP-7895' + String.valueOf(randomNumber),
            ContactId = contact.Id,
            Email = username,
            emailEncodingKey = 'UTF-8', //ISO-8859-1
            IsActive = true,
            Portal_Country__c = 'US',
            Portal_Language__c = 'en_US',
            Portal_Locale__c = 'en_US',
            profileId = profileId,
            AlertsEmail6__c = true,
            FPD_Division__c = 'FPD',
            FPD_Office__c = 'Support',
            Business_Division__c = 'Support',
            MCF_Home__c = 'Home',
            CWS_ID__c = username,
            AlertsEmail1__c = true,
            AlertsEmail2__c = true,
            AlertsEmail4__c = true,
            AlertsEmail5__c = true,
            AlertsEmail7__c = true
        );
        insert user;
        
        validate(user.FederationIdentifier);
    }
    
	@isTest
    static void validateAPIEmailError() {
        String requestBody = '{\"customerOrganizationDetails\":{\"customerOrganizationBusinessName\":\"SANDIGGINGHOLDINGS\",\"customerOrganizationIdentifier\":\"297200000\",\"catVantageAccountNumber\":\"566363258\",\"dealerCode\":\"TD00\",\"accountType\":\"CatVantage\",\"accountCurrency\":\"USD\",\"dealerCustomerNumbers\":[\"TD00|ABC-123\",\"B030|DEF-457\"]},\"originationDetails\":{\"originationApplicationName\":\"PCC\",\"originationApplicationUserName\":\"admin@pcc@catcom\"},\"userDetails\":{\"userEmail\":\"cat.customer@examplecom\",\"userName\":\"cat.customer@example.com\",\"userFirstName\":\"John\",\"userLastName\":\"Doe\",\"catrecid\":\"PSP-7896521\",\"language\":\"en_US\",\"phoneNumber\":\"+1770-825-4940\",\"isRewardsContact\":true},\"customerAddresses\":[{\"address1\":\"101NashvilleBLVD\",\"address2\":null,\"address3\":null,\"cityName\":\"Nashville\",\"stateOrProvinceCode\":\"TN\",\"postalCode\":\"37203\",\"countryCode\":\"US\",\"addressType\":\"PRIMARY\"}]}';
        RestContext.request = new RestRequest();
        RestContext.request.requestURI = 'https://services-qa.cat.com/finance/accountManagement/v1/accounts/enrollment';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.addHeader('Content-Type', 'application/json');
        RestContext.request.addHeader('X-Cat-API-Tracking-Id', '6b04d4ac-e9e6-44ee-89e7-f5e7fb1cdd29');
        RestContext.request.RequestBody = Blob.valueOf(requestBody);
        
        RestContext.response = new RestResponse();
		
        try{
            Test.startTest();
            API_CVR_AccountsEnrollment.doPost();
            Test.stopTest();
        }
        catch(Exception e){
            System.debug('Generic Catch Debug');
        }
    }    
    
    @isTest
    static void validateAPILanguageError() {
        String requestBody = '{\"customerOrganizationDetails\":{\"customerOrganizationBusinessName\":\"SANDIGGINGHOLDINGS\",\"customerOrganizationIdentifier\":\"297200000\",\"catVantageAccountNumber\":\"566363258\",\"dealerCode\":\"TD00\",\"accountType\":\"CatVantage\",\"accountCurrency\":\"USD\",\"dealerCustomerNumbers\":[\"TD00|ABC-123\",\"B030|DEF-457\"]},\"originationDetails\":{\"originationApplicationName\":\"PCC\",\"originationApplicationUserName\":\"admin@pcc@catcom\"},\"userDetails\":{\"userEmail\":\"cat.customer@example.com\",\"userName\":\"cat.customer@example.com\",\"userFirstName\":\"John\",\"userLastName\":\"Doe\",\"catrecid\":\"PSP-7896521\",\"language\":\"en_CA\",\"phoneNumber\":\"+1770-825-4940\",\"isRewardsContact\":true},\"customerAddresses\":[{\"address1\":\"101NashvilleBLVD\",\"address2\":null,\"address3\":null,\"cityName\":\"Nashville\",\"stateOrProvinceCode\":\"TN\",\"postalCode\":\"37203\",\"countryCode\":\"US\",\"addressType\":\"PRIMARY\"}]}';
        RestContext.request = new RestRequest();
        RestContext.request.requestURI = 'https://services-qa.cat.com/finance/accountManagement/v1/accounts/enrollment';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.addHeader('Content-Type', 'application/json');
        RestContext.request.addHeader('X-Cat-API-Tracking-Id', '6b04d4ac-e9e6-44ee-89e7-f5e7fb1cdd29');
        RestContext.request.RequestBody = Blob.valueOf(requestBody);
        
        RestContext.response = new RestResponse();
		
       // try{
            Test.startTest();
            API_CVR_AccountsEnrollment.doPost();
            API_CVR_AccountsEnrollment.doPost();
          //  System.assert(false);
            Test.stopTest();
       // }
        //catch(Exception e){
          //  System.debug('Generic Catch Debug');
        //}
    }
    
    @isTest
    static void validateAPIRewardsContError() {
        String requestBody = '{\"customerOrganizationDetails\":{\"customerOrganizationBusinessName\":\"SANDIGGINGHOLDINGS\",\"customerOrganizationIdentifier\":\"297200000\",\"catVantageAccountNumber\":\"566363258\",\"dealerCode\":\"TD00\",\"accountType\":\"CatVantage\",\"accountCurrency\":\"USD\",\"dealerCustomerNumbers\":[\"TD00|ABC-123\",\"B030|DEF-457\"]},\"originationDetails\":{\"originationApplicationName\":\"PCC\",\"originationApplicationUserName\":\"admin@pcc@catcom\"},\"userDetails\":{\"userEmail\":\"cat.customer@example.com\",\"userName\":\"cat.customer@example.com\",\"userFirstName\":\"John\",\"userLastName\":\"Doe\",\"catrecid\":\"PSP-7896521\",\"language\":\"en_CA\",\"phoneNumber\":\"+1770-825-4940\",\"isRewardsContact\":false},\"customerAddresses\":[{\"address1\":\"101NashvilleBLVD\",\"address2\":null,\"address3\":null,\"cityName\":\"Nashville\",\"stateOrProvinceCode\":\"TN\",\"postalCode\":\"37203\",\"countryCode\":\"US\",\"addressType\":\"PRIMARY\"}]}';
        RestContext.request = new RestRequest();
        RestContext.request.requestURI = 'https://services-qa.cat.com/finance/accountManagement/v1/accounts/enrollment';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.addHeader('Content-Type', 'application/json');
        RestContext.request.addHeader('X-Cat-API-Tracking-Id', '6b04d4ac-e9e6-44ee-89e7-f5e7fb1cdd29');
        RestContext.request.RequestBody = Blob.valueOf(requestBody);
        
        RestContext.response = new RestResponse();
		
        try{
            Test.startTest();
            API_CVR_AccountsEnrollment.doPost();
            Test.stopTest();
        }
        catch(Exception e){
            System.debug('Generic Catch Debug');
        }
    }
	
	@isTest
    static void validateAPIConfigError() {
        List<CVR_API_Settings__mdt> countrydata = new List<CVR_API_Settings__mdt>();
        countrydata = [SELECT Label, Country_Name__c, Default_language__c FROM CVR_API_Settings__mdt];
        List<TA_Country__c> country = new List<TA_Country__c>();
        country = [SELECT Id, Name, GC_RR_Enable_PCC_Enrollment_API__c FROM TA_Country__c];
        country[0].GC_RR_Enable_PCC_Enrollment_API__c = false;
        update country;
        validate(null);
    }
    @isTest
    static void getSFMobileCountryCodePickListValueTest() {
		Test.startTest();
        API_CVR_AccountsEnrollment.getSFMobileCountryCodePickListValue('+1', 'US');
        
        API_CVR_AccountsEnrollment.getSFMobileCountryCodePickListValue('+44', 'CA');
        
        API_CVR_AccountsEnrollment.getSFMobileCountryCodePickListValue('+1', 'CA');
        
        API_CVR_AccountsEnrollment.getSFMobileCountryCodePickListValue('+44', 'US');
        
        API_CVR_AccountsEnrollment.getSFMobileCountryCodePickListValue('', 'US');
        Test.stopTest();
        
    }
    
    
}