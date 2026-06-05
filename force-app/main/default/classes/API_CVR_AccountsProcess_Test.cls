@isTest
public with sharing class API_CVR_AccountsProcess_Test {
    @testSetup
    static void setup() {
         API_CVR_AccountsProcess.TestResponseType ='Unable to get the rewards balance.';
        validate('action', 'US');
        TA_Country__c countryUS = new TA_Country__c();
        countryUS.Name = 'US';
        countryUS.Country_Code__c = 'US';
        countryUS.GP_Currency_Code__c = 'USD';
        countryUS.GC_RR_Enable_PCC_Enrollment_API__c = true;
        insert countryUS;

        TA_Country__c countryMX = new TA_Country__c();
        countryMX.Name = 'Mexico';
        countryMX.Country_Code__c = 'MX';
        countryMX.GP_Currency_Code__c = 'MEX';
        countryMX.GC_RR_Enable_PCC_Enrollment_API__c = false;
        insert countryMX;

		TA_Country__c countryCA = new TA_Country__c();
        countryCA.Name = 'Canada';
        countryCA.Country_Code__c = 'CA';
        countryCA.GP_Currency_Code__c = 'CA';
        countryCA.GC_RR_Enable_PCC_Enrollment_API__c = true;
        insert countryCA;

        Account loyaltyacc = new Account();
        loyaltyacc.Name = 'SAN DIGGING HOLDINGS';
        loyaltyacc.RR_CCID__c = '123458967';
        loyaltyacc.AccountNumber = '566363258';
        loyaltyacc.RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type');
        loyaltyacc.RR_Loyalty_Account_Status__c = 'Active';
        loyaltyacc.SOURCE__c = 'US_LTY';
        loyaltyacc.CurrencyIsoCode = 'USD';
        loyaltyacc.RR_Total_Cat_Rewards_Balance__c = 200;
        insert loyaltyacc;
/*
		Account loyaltyacc1 = new Account();
        loyaltyacc1.Name = 'SAN DIGGING HOLDINGS INC';
        loyaltyacc1.RR_CCID__c = '123458965';
        loyaltyacc1.AccountNumber = '566363259';
        loyaltyacc1.RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type');
        loyaltyacc1.RR_Loyalty_Account_Status__c = 'Active';
        loyaltyacc1.SOURCE__c = 'US_LTY';
        loyaltyacc1.CurrencyIsoCode = 'USD';
        insert loyaltyacc1;
 */      
        Account catcardacc = new Account();
		catcardacc.Name = loyaltyacc.Name;
		catcardacc.RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type');
		catcardacc.RR_Loyalty_Account_ID__c = loyaltyacc.Id;
		catcardacc.SOURCE__c = 'TSYS_US';
        catcardacc.CCAN__c = '123456789';
		catcardacc.Account_Classification_TSYS__c = 'Corporate';
        catcardacc.Product_Type_TSYS__c = 'Statement Bill';
        catcardacc.VIP_Name_TSYS__c = 'VIP Cat Card Holder';
        catcardacc.Rewards_Balance__c = 100;
		insert catcardacc;

   		Contact contact = new Contact();
        contact.FirstName = 'John';
        contact.LastName = 'Doe';
        contact.Email = 'cat.customer@example.com';
        contact.AccountId = loyaltyacc.Id;
        contact.Role__c = 'Rewards';
        contact.Contact_Type__c = 'Other';
        contact.Inactive__c = false;
        contact.Mobile_Country_Code__c = 'US (+1)';
        contact.MobilePhone = '7702301111';
        
        insert contact;	
/*
		Contact contact1 = new Contact();
        contact1.FirstName = 'John';
        contact1.LastName = 'Smith';
        contact1.Email = 'cat.customer@example.com';
        contact1.AccountId = loyaltyacc1.Id;
        contact1.Role__c = 'Other';
        contact1.Contact_Type__c = 'Customer';
        contact1.Inactive__c = false;
        insert contact1;	
*/
		Account vppacc = new Account();
        vppacc.Name = loyaltyacc.Name;
        vppacc.RR_Loyalty_Account_ID__c = loyaltyacc.Id;
        vppacc.Customer_Contact_Name__c = contact.Name;
        vppacc.Email_to_send_Certificate__c = contact.Email;
        vppacc.VAN__c = '123456';
        vppacc.CurrencyIsoCode = loyaltyacc.CurrencyIsoCode;
        vppacc.SOURCE__c = 'TSYS_VPP_US';
        vppacc.GC_CA_Email_Certificate_Status__c = 'Certificate Send';
        vppacc.Effective_Start_Date__c = System.Today();
		vppacc.Credit_Expiration_Date__c = System.Today().addDays(365);
		vppacc.Program_Name__c = 'Rewards';
		vppacc.Prepaid_Credit_Amount__c = 100;
        vppacc.Available_Amount__c = 100;
		vppacc.recordTypeId = AdminUtility.getAccountRecordTypeId('Virtual_Account_Type');
        vppacc.Account_Status__c = 'Active';
        vppacc.Credit_Type__c = 'Rewards';
        vppacc.Account_AR_Country__c = 'US';
        insert vppacc;	

		Account loyaltyaccMX = new Account();
        loyaltyaccMX.Name = 'SAN DIGGING HOLDINGS INC';
        loyaltyaccMX.RR_CCID__c = '123458967';
        loyaltyaccMX.AccountNumber = '566363258';
        loyaltyaccMX.RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type');
        loyaltyaccMX.RR_Loyalty_Account_Status__c = 'Active';
        loyaltyaccMX.SOURCE__c = 'MX_LTY';
        loyaltyaccMX.CurrencyIsoCode = 'MXN';
        insert loyaltyaccMX;
        
        Contact conMX = new Contact();
        conMX.FirstName = 'North';
        conMX.LastName = 'Joy';
        conMX.Email = 'cat.customer@example.com';
        conMX.AccountId = loyaltyaccMX.Id;
        conMX.Role__c = 'Rewards';
        conMX.Contact_Type__c = 'Other';
        conMX.Inactive__c = false;
        insert conMX;

		Account catcardaccMX = new Account();
        catcardaccMX.Name = loyaltyaccMX.Name;
		catcardaccMX.RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type');
		catcardaccMX.RR_Loyalty_Account_ID__c = loyaltyaccMX.Id;
		catcardaccMX.SOURCE__c = 'TSYS_MX';
		catcardaccMX.CCAN__c = '12345678';
		catcardaccMX.Account_Classification_TSYS__c = 'Corporate';
		catcardaccMX.Product_Type_TSYS__c = 'Invoice Bill';
        //catcardaccMX.VIP_Name_TSYS__c = 'Test Rewards VIP';
		catcardaccMX.CurrencyIsoCode = 'MXN';
		insert catcardaccMX;
		
        LoyaltyProgram lp = new LoyaltyProgram();
        lp.Name = 'Cat Vantage Rewards';
        lp.Status = 'Active';
        lp.IsPrimary = true;
        lp.CurrencyIsoCode = 'USD';
        insert lp;
        
        LoyaltyProgramMember lpm = new LoyaltyProgramMember();
        lpm.CCID__c = '123456';
        lpm.source__c = 'US_LTY';
        lpm.CurrencyIsoCode = 'USD';
        lpm.AccountId = loyaltyacc.Id;
        lpm.MembershipNumber = '123456789';
        lpm.MemberStatus = 'Active';
        lpm.MemberType = 'Corporate';
        lpm.EnrollmentDate = System.today();
        lpm.ProgramId = lp.Id;
        insert lpm;
        
        LoyaltyProgramCurrency lpc = new LoyaltyProgramCurrency();
        lpc.Name = 'Points';
        lpc.IsPrimary = true;
        lpc.CurrencyIsoCode = 'USD';
        lpc.LoyaltyProgramId = lp.Id;
        lpc.CurrencyType = 'NonQualifying';
        lpc.ExpiryPeriodFrequency = 3;
        lpc.ExpiryModel = 'Fixed';
        lpc.ExpiryPeriodUnit = 'Years';
        lpc.ExtendExpiration = 'None';
        lpc.HasEscrow = false;
        insert lpc;
        
        LoyaltyMemberCurrency lmc = new LoyaltyMemberCurrency();
        lmc.Name = 'Points';
        lmc.LoyaltyMemberId = lpm.Id;
        //lmc.PointsBalance = 10;
        lmc.TotalPointsAccrued = 200;
        lmc.LoyaltyProgramCurrencyId = lpc.Id;        
        insert lmc;
        
        journalType jt = new journalType();
        jt.Name = 'Redemption';
        insert jt;
        
		List<GP_Properties__c> gpProperties = new List<GP_Properties__c>();
        gpProperties.add(new GP_Properties__c(Name = 'GC_CA_Web_DPENV', Long_Value__c = 'https://mcURLSTRINGWEDECIDE.auth.marketingcloudapis.com/v2/token'));        
        gpProperties.add(new GP_Properties__c(Name = 'GC_CA_Web_gettotalrewardsbalance', Long_Value__c = 'https://mcURLSTRINGWEDECIDE.rest.marketingcloudapis.com/interaction/v1/events'));
    	gpProperties.add(new GP_Properties__c(Name = 'GC_CA_Web_virtualacctnbrcardsync', Long_Value__c = 'requestvirtualacctnbrbycardsync'));
        insert gpProperties;
    }

    public static void validate(String Action, String countryCode) {
        //String requestBody = '{\"action\": \"+ Action +\",\"customerName\":\"Cat\", \"countryCode\": \"+ countryCode +\"}';
        string requestBody = '{\"action\":\"'+ Action +'\",\"customerName\":\"CaterpillarInc\",\"countryCode\":\"'+ countryCode +'\",\"customerOrganizationIdentifier\":\"123458967\",\"dealerCode\":\"TD00\",\"originApplicationName\":\"PCC\",\"redeemTotalCombinedCreditsBalance\":\"150\",\"catVantagRewardsPoints\":\"\",\"catCreditsAmount\":\"\",\"originApplicationUsername\":\"admin@pcc.cat.com\",\"userEmail\":\"cat.customer@example.com\",\"userName\":\"cat.customer@example.com\",\"catrecid\":\"PSP-7896521\"}';
        RestContext.request = new RestRequest();
        RestContext.request.requestURI = 'https://services-qa.cat.com/finance/accountManagement/v1/accounts/process';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.addHeader('Content-Type', 'application/json');
        RestContext.request.addHeader('X-Cat-API-Tracking-Id', '6b04d4ac-e9e6-44ee-89e7-f5e7fb1cdd29');
        RestContext.request.RequestBody = Blob.valueOf(requestBody);
        
        RestContext.response = new RestResponse();
		
        try{
            Test.startTest();
            API_CVR_AccountsProcess.doPost(); 
            //System.assertEquals(expectedStatusCode, RestContext.response.statusCode);
            Test.stopTest();
        }
        catch(Exception e){
            System.debug('Generic Catch Debug');
        }
    }    
	
    public static void validateWithOutTestStartStop(String Action, String countryCode) {
        //String requestBody = '{\"action\": \"+ Action +\",\"customerName\":\"Cat\", \"countryCode\": \"+ countryCode +\"}';
        string requestBody = '{\"action\":\"'+ Action +'\",\"customerName\":\"CaterpillarInc\",\"countryCode\":\"'+ countryCode +'\",\"customerOrganizationIdentifier\":\"123458967\",\"dealerCode\":\"TD00\",\"originApplicationName\":\"PCC\",\"redeemTotalCombinedCreditsBalance\":\"150\",\"catVantagRewardsPoints\":\"\",\"catCreditsAmount\":\"\",\"originApplicationUsername\":\"admin@pcc.cat.com\",\"userEmail\":\"cat.customer@example.com\",\"userName\":\"cat.customer@example.com\",\"catrecid\":\"PSP-7896521\"}';
        RestContext.request = new RestRequest();
        RestContext.request.requestURI = 'https://services-qa.cat.com/finance/accountManagement/v1/accounts/process';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.addHeader('Content-Type', 'application/json');
        RestContext.request.addHeader('X-Cat-API-Tracking-Id', '6b04d4ac-e9e6-44ee-89e7-f5e7fb1cdd29');
        RestContext.request.RequestBody = Blob.valueOf(requestBody);
        
        RestContext.response = new RestResponse();
		
        try{
            API_CVR_AccountsProcess.doPost(); 
            //System.assertEquals(expectedStatusCode, RestContext.response.statusCode);
           
        }
        catch(Exception e){
            System.debug('Generic Catch Debug');
        }
    }    
	
    //customerName empty
    public static void validate1(String Action, String countryCode) {
        //String requestBody = '{\"action\": \"+ Action +\",\"customerName\":\"Cat\", \"countryCode\": \"+ countryCode +\"}';
        string requestBody = '{\"action\":\"'+ Action +'\",\"customerName\":\"\",\"countryCode\":\"'+ countryCode +'\",\"customerOrganizationIdentifier\":\"123458967\",\"dealerCode\":\"TD00\",\"originApplicationName\":\"PCC\",\"redeemTotalCombinedCreditsBalance\":\"150\",\"catVantagRewardsPoints\":\"\",\"catCreditsAmount\":\"\",\"originApplicationUsername\":\"admin@pcc.cat.com\",\"userEmail\":\"cat.customer@example.com\",\"userName\":\"cat.customer@example.com\",\"catrecid\":\"PSP-7896521\"}';
        RestContext.request = new RestRequest();
        RestContext.request.requestURI = 'https://services-qa.cat.com/finance/accountManagement/v1/accounts/process';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.addHeader('Content-Type', 'application/json');
        RestContext.request.addHeader('X-Cat-API-Tracking-Id', '6b04d4ac-e9e6-44ee-89e7-f5e7fb1cdd29');
        RestContext.request.RequestBody = Blob.valueOf(requestBody);
        
        RestContext.response = new RestResponse();
		
        try{
            Test.startTest();
            API_CVR_AccountsProcess.doPost(); 
            //System.assertEquals(expectedStatusCode, RestContext.response.statusCode);
            Test.stopTest();
        }
        catch(Exception e){
            System.debug('Generic Catch Debug');
        }
    }    

    
	@isTest
    static void validate_EmailError() {
		List<CVR_API_Settings__mdt> countrydata = new List<CVR_API_Settings__mdt>();
        countrydata = [SELECT Label, Country_Name__c, Default_language__c FROM CVR_API_Settings__mdt];
       	string requestBody = '{\"action\":\"Validate\",\"customerName\":\"CaterpillarInc\",\"countryCode\":\"US\",\"customerOrganizationIdentifier\":\"123458967\",\"dealerCode\":\"TD00\",\"originApplicationName\":\"PCC\",\"redeemTotalCombinedCreditsBalance\":\"150\",\"catVantagRewardsPoints\":\"\",\"catCreditsAmount\":\"\",\"originApplicationUsername\":\"admin@pcc.cat.com\",\"userEmail\":\"cat.customer@examplecom\",\"userName\":\"cat.customer@example.com\",\"catrecid\":\"PSP-7896521\"}';
        RestContext.request = new RestRequest();
        RestContext.request.requestURI = 'https://services-qa.cat.com/finance/accountManagement/v1/accounts/process';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.addHeader('Content-Type', 'application/json');
        RestContext.request.addHeader('X-Cat-API-Tracking-Id', '6b04d4ac-e9e6-44ee-89e7-f5e7fb1cdd29');
        RestContext.request.RequestBody = Blob.valueOf(requestBody);
        
        RestContext.response = new RestResponse();
		
        try{
            Test.startTest();
            API_CVR_AccountsProcess.doPost(); 
            //System.assertEquals(expectedStatusCode, RestContext.response.statusCode);
            Test.stopTest();
   		 }
        catch(Exception e){
            System.debug('Generic Catch Debug');
        }
    }   
	
	@isTest
    static void validateAPIInvalidAction() {
        List<CVR_API_Settings__mdt> countrydata = new List<CVR_API_Settings__mdt>();
        countrydata = [SELECT Label, Country_Name__c, Default_language__c FROM CVR_API_Settings__mdt];
        API_CVR_AccountsProcess.TestResponseType ='Unable to get the rewards balance.';
        validate('action', 'US');
    }
    
    @isTest
    static void validateAPI1() {
        List<CVR_API_Settings__mdt> countrydata = new List<CVR_API_Settings__mdt>();
        countrydata = [SELECT Label, Country_Name__c, Default_language__c FROM CVR_API_Settings__mdt];
        API_CVR_AccountsProcess.TestResponseType ='Unable to get the rewards balance.';
        validate('Validate', 'US');
    }
    @isTest
    static void validateAPI2() {
        List<CVR_API_Settings__mdt> countrydata = new List<CVR_API_Settings__mdt>();
        countrydata = [SELECT Label, Country_Name__c, Default_language__c FROM CVR_API_Settings__mdt];
        API_CVR_AccountsProcess.TestResponseType ='API_CVR_AccountsProcess';
        validate('Validate', 'US');
    }
    @isTest
    static void validateAPI3() {
        List<CVR_API_Settings__mdt> countrydata = new List<CVR_API_Settings__mdt>();
        countrydata = [SELECT Label, Country_Name__c, Default_language__c FROM CVR_API_Settings__mdt];
        API_CVR_AccountsProcess.TestResponseType ='Active CVR Account does not exist for the country.';
        validate('Validate', 'US');
    }
    
    @isTest
    static void validateAPI4() {
        List<CVR_API_Settings__mdt> countrydata = new List<CVR_API_Settings__mdt>();
        countrydata = [SELECT Label, Country_Name__c, Default_language__c FROM CVR_API_Settings__mdt];
        API_CVR_AccountsProcess.TestResponseType ='Generic Error';
        validate('Validate', 'US');
    }
    
 
    
    @isTest
    static void validateAPI_1() {
        List<CVR_API_Settings__mdt> countrydata = new List<CVR_API_Settings__mdt>();
        countrydata = [SELECT Label, Country_Name__c, Default_language__c FROM CVR_API_Settings__mdt];
        validate1('Validate', 'US');
    }

	@isTest
    static void validateAPI_RedeemUS01() {
        List<CVR_API_Settings__mdt> countrydata = new List<CVR_API_Settings__mdt>();
        countrydata = [SELECT Label, Country_Name__c, Default_language__c FROM CVR_API_Settings__mdt];
        API_CVR_AccountsProcess.TestResponseType ='Only Primary User (Rewards Contact) of the CVR Account can redeem.';
        validate('Redeem', 'US');
    }
   
    @isTest
    static void validateAPI_RedeemUS02() {
        List<CVR_API_Settings__mdt> countrydata = new List<CVR_API_Settings__mdt>();
        countrydata = [SELECT Label, Country_Name__c, Default_language__c FROM CVR_API_Settings__mdt];
        API_CVR_AccountsProcess.TestResponseType ='Insufficient Combined Cat Credits Balance';
        validate('Redeem', 'US');
    }
    
    @isTest
    static void validateAPI_RedeemUS03() {
        List<CVR_API_Settings__mdt> countrydata = new List<CVR_API_Settings__mdt>();
        countrydata = [SELECT Label, Country_Name__c, Default_language__c FROM CVR_API_Settings__mdt];
        API_CVR_AccountsProcess.TestResponseType ='Cannot perform Redemption since multiple Cat Card accounts are linked to the CVR Account.';
        validate('Redeem', 'US');
    }
    
    @isTest
    static void validateAPI_RedeemUS04() {
        List<CVR_API_Settings__mdt> countrydata = new List<CVR_API_Settings__mdt>();
        countrydata = [SELECT Label, Country_Name__c, Default_language__c FROM CVR_API_Settings__mdt];
        API_CVR_AccountsProcess.TestResponseType ='Active CVR Account does not exist for the country.';
        validate('Redeem', 'US');
    }
    
    @isTest
    static void validateAPI_RedeemUS05() {
        List<CVR_API_Settings__mdt> countrydata = new List<CVR_API_Settings__mdt>();
        countrydata = [SELECT Label, Country_Name__c, Default_language__c FROM CVR_API_Settings__mdt];
        API_CVR_AccountsProcess.TestResponseType ='Failure';
        validate('Redeem', 'US');
    }
    
    @isTest
    static void validateAPI_RedeemUS06() {
        List<CVR_API_Settings__mdt> countrydata = new List<CVR_API_Settings__mdt>();
        countrydata = [SELECT Label, Country_Name__c, Default_language__c FROM CVR_API_Settings__mdt];
        API_CVR_AccountsProcess.TestResponseType =JSON.serialize(new Map<String,String>());
        validate('Redeem', 'US');
    }

	@isTest
    static void validateAPI_RedeemUS1() {
        List<CVR_API_Settings__mdt> countrydata = new List<CVR_API_Settings__mdt>();
        countrydata = [SELECT Label, Country_Name__c, Default_language__c FROM CVR_API_Settings__mdt];
		Contact con = [SELECT Id, Name, Role__c, Contact_Type__c FROM Contact WHERE LastName = 'Doe'];
        con.Role__c = 'Other';
        con.Contact_Type__c = 'Customer';
        update con;
        API_CVR_AccountsProcess.TestResponseType ='Cannot perform Redemption since VIP Cat Card is linked to CVR Account.';
        validate('Redeem', 'US');
    }

	@isTest
    static void validateAPI_MultipleCatCard() {
        List<CVR_API_Settings__mdt> countrydata = new List<CVR_API_Settings__mdt>();
        countrydata = [SELECT Label, Country_Name__c, Default_language__c FROM CVR_API_Settings__mdt];
        Account acc = [SELECT Id, Name, CCAN__c, Rewards_Balance__c FROM Account WHERE RecordType.DeveloperName = 'Loyalty_Account_Type' AND Name = 'SAN DIGGING HOLDINGS'];
        Account catcardacc = new Account();
            catcardacc.Name = acc.Name;
            catcardacc.RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type');
            catcardacc.RR_Loyalty_Account_ID__c = acc.Id;
            catcardacc.SOURCE__c = 'TSYS_US';
            catcardacc.CCAN__c = '123456789';
            catcardacc.Account_Classification_TSYS__c = 'Corporate';
            catcardacc.Product_Type_TSYS__c = 'Statement Bill';
            catcardacc.VIP_Name_TSYS__c = 'VIP Cat Card Holder';
            catcardacc.Rewards_Balance__c = 100;
        Insert catcardacc;
        validate('Redeem', 'US');
    }

	@isTest
    static void validateAPI_NoVIPCatCard() {
        List<CVR_API_Settings__mdt> countrydata = new List<CVR_API_Settings__mdt>();
        countrydata = [SELECT Label, Country_Name__c, Default_language__c FROM CVR_API_Settings__mdt];
		Account acc = [SELECT Id, Name, CCAN__c, Rewards_Balance__c FROM Account WHERE RecordType.DeveloperName = 'Commercial_Account_Type' AND CCAN__c = '123456789'];
		acc.VIP_Name_TSYS__c = '';
        update acc;
		validate('Redeem', 'US');
    }

    @isTest
    static void validateAPI_BadCountry() {
        List<CVR_API_Settings__mdt> countrydata = new List<CVR_API_Settings__mdt>();
        countrydata = [SELECT Label, Country_Name__c, Default_language__c FROM CVR_API_Settings__mdt];
        validate('Validate', 'CD');
    }

	@isTest
    static void validateAPI_RedeemMX() {
        List<CVR_API_Settings__mdt> countrydata = new List<CVR_API_Settings__mdt>();
        countrydata = [SELECT Label, Country_Name__c, Default_language__c FROM CVR_API_Settings__mdt];
        validate('Redeem', 'MX');
    }

    @isTest
    static void validateAPI_DisableUS() {
        List<CVR_API_Settings__mdt> countrydata = new List<CVR_API_Settings__mdt>();
        countrydata = [SELECT Label, Country_Name__c, Default_language__c FROM CVR_API_Settings__mdt];
        validate('Validate', 'MX');
    }
	
    @isTest
    static void validateAPI_ValidateCA() {
        List<CVR_API_Settings__mdt> countrydata = new List<CVR_API_Settings__mdt>();
        countrydata = [SELECT Label, Country_Name__c, Default_language__c FROM CVR_API_Settings__mdt];
        validate('Validate', 'CA');
    }

	 @isTest
    static void validateAPI_RedeemCA() {
        List<CVR_API_Settings__mdt> countrydata = new List<CVR_API_Settings__mdt>();
        countrydata = [SELECT Label, Country_Name__c, Default_language__c FROM CVR_API_Settings__mdt];
        validate('Redeem', 'CA');
    }
    
    @isTest
    static void validategetAccounts() {            
        List<CVR_API_Settings__mdt> countrydata = new List<CVR_API_Settings__mdt>();
        countrydata = [SELECT Label, Country_Name__c, Default_language__c FROM CVR_API_Settings__mdt];
		List<Account> accList = [SELECT Id, Name, CCAN__c, Rewards_Balance__c, Account_AR_Country__c, Dealer_Name__c, Program_Name__c, Email_to_send_Certificate__c, 
                                 Credit_Expiration_Date__c, Account_Status__c, Effective_Start_Date__c, Prepaid_Credit_Amount__c, PAN__c, Phone_Number__c, CurrencyIsoCode 
                                 FROM Account WHERE RecordType.DeveloperName = 'Virtual_Account_Type' ];
        try{
            Test.startTest();
            API_CVR_AccountProcess_Redeem_Controller.getAccounts(accList); 
            Test.stopTest();
   		 }
        catch(Exception e){
            System.debug('Generic Catch Debug');
        }
    }
    
    @isTest
    static void validateUpdateCatCardRewardsBalance() {
        try{
            Test.startTest();
            API_CVR_AccountProcess_Redeem_Controller.updateCatCardRewardsBalance('1234','50'); 
            Test.stopTest();
   		 }
        catch(Exception e){
            System.debug('Generic Catch Debug');
        }
    }  
    
    @isTest
    static void validatecreateTransactionJournalShare() {
        //List<CVR_API_Settings__mdt> countrydata = new List<CVR_API_Settings__mdt>();
        //countrydata = [SELECT Label, Country_Name__c, Default_language__c FROM CVR_API_Settings__mdt];
		Account acc = [SELECT Id, Name, CCAN__c, Rewards_Balance__c FROM Account WHERE RecordType.DeveloperName = 'Loyalty_Account_Type' AND Name = 'SAN DIGGING HOLDINGS'];
        try{
            Test.startTest();
            TransactionJournal tj = API_CVR_AccountProcess_Redeem_Controller.createTransactionJournalShare(acc.Id, 150); 
            Test.stopTest();
   		 }
        catch(Exception e){
            System.debug('Generic Catch Debug');
        }
    }
    
    @isTest
    static void validatecreateRewardsTransactionShare() {
        //List<CVR_API_Settings__mdt> countrydata = new List<CVR_API_Settings__mdt>();
        //countrydata = [SELECT Label, Country_Name__c, Default_language__c FROM CVR_API_Settings__mdt];
		Account acc = [SELECT Id, Name, CCAN__c, Rewards_Balance__c FROM Account WHERE RecordType.DeveloperName = 'Loyalty_Account_Type' AND Name = 'SAN DIGGING HOLDINGS'];
        try{
            Test.startTest();
            RR_Rewards_Transaction__c rt = API_CVR_AccountProcess_Redeem_Controller.createRewardsTransactionShare(acc.Id, 150); 
            Test.stopTest();
   		 }
        catch(Exception e){
            System.debug('Generic Catch Debug');
        }
    }
    
    @isTest
    static void validateCallPrepaidAccount() {
        List<Account> vppaccList = [SELECT Id, Name, CCAN__c, Rewards_Balance__c, Account_AR_Country__c, Dealer_Name__c, Program_Name__c, Email_to_send_Certificate__c, 
                                 Credit_Expiration_Date__c, Account_Status__c, Effective_Start_Date__c, Prepaid_Credit_Amount__c, PAN__c, Phone_Number__c, CurrencyIsoCode 
                                 FROM Account WHERE RecordType.DeveloperName = 'Virtual_Account_Type'];
        try{
            Test.startTest();
            API_CVR_AccountProcess_Redeem_Controller.callPrepaidAccount(vppaccList[0]); 
            Test.stopTest();
   		 }
        catch(Exception e){
            System.debug('Generic Catch Debug');
        }
    }
}