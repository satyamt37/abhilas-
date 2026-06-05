@isTest
public class API_CVR_Integration_LogsTest {
    class CallOutMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // String jsonBody ='{"customerOrganization":{"customerOrganizationBusinessName":"DIY HOLE DIGGING TEST2","customerOrganizationAlternateName":"DIY DIGGING TEST2","topLevelIndicator":true,"internalCustomer":"N","status":"ACTIVE"},"customerAddresses":[{"addressType":"PRIMARY","address1":"1213 ATHENS BLVD","address2":"BLOCK 4","address3":"SOUTH WING","cityName":"IRVING","postalCode":"37203","subdivisionCode":"US-IL","countryCode":"USA"}],"customerEmails":[{"emailType":"PRIMARY","emailAddress":"AAAABC@CAT.COM"}],"customerPhones":[{"phoneType":"PRIMARY","phoneNumber":"+1 770-825-7141"}]}';
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            map<String,Object>  dataMap = new Map<String,Object>();
            dataMap.put('type','something');
            res.setBody(JSON.serialize(dataMap));
            res.setStatusCode(200);
            res.setStatus('true');
            return res;
        }
    }
     public class formattedResponseTSYSWrapper{
        public String transactionId;
        public List<CatCardsRewardBalRsp> catCardsRewardBalRsp;
        
        public formattedResponseTSYSWrapper(){
            transactionId ='123458967';
            catCardsRewardBalRsp = new List<catCardsRewardBalRsp>{new catCardsRewardBalRsp()};
        }
    }
    public class CatCardsRewardBalRsp{
        public String transactionId;
        public rewardsBalance rewardsBalance;
        
        public CatCardsRewardBalRsp(){
            rewardsBalance rb = new rewardsBalance();
            availableAmount am = new availableAmount(); 
            am.value = '1000';
            rb.available = am;
            rewardsBalance = rb;
            transactionId ='6789';
            
        }
    }
    public class rewardsBalance{
        public availableAmount available;
        
        public rewardsBalance(){}
    }
    
    public class available{
        public String value;
        
        public available(){}
    }
    
    public class availableAmount{
        public String value;
    }
    @testSetup static void dataSetup(){
        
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

        Account catcardacc = new Account();
        catcardacc.Name = loyaltyacc.Name;
        catcardacc.RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type');
        catcardacc.RR_Loyalty_Account_ID__c = loyaltyacc.Id;
        catcardacc.SOURCE__c = 'TSYS_US';
        catcardacc.CCAN__c = '123456789';
        catcardacc.Account_Classification_TSYS__c = 'Corporate';
        catcardacc.Product_Type_TSYS__c = 'Statement Bill';
       // catcardacc.VIP_Name_TSYS__c = 'VIP Cat Card Holder';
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

        Account vppacc = new Account();
        vppacc.Name = loyaltyacc.Name;
        vppacc.RR_Loyalty_Account_ID__c = loyaltyacc.Id;
        vppacc.Customer_Contact_Name__c = contact.Name;
        vppacc.Email_to_send_Certificate__c = 'absjashjjskajksddsdsdsda'+contact.Email;
        vppacc.VAN__c = '6789';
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
        vppAcc.Dealer_Name__c ='DealerNameDealerNameDealerName';
        insert vppacc;  

        Account loyaltyaccMX = new Account();
        loyaltyaccMX.Name = 'SAN DIGGING HOLDINGS INC';
        loyaltyaccMX.RR_CCID__c = '123458967';
        loyaltyaccMX.AccountNumber = '566363258';
        loyaltyaccMX.RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type');
        loyaltyaccMX.RR_Loyalty_Account_Status__c = 'Active';
        loyaltyaccMX.SOURCE__c = 'MX_LTY';
        loyaltyaccMX.CurrencyIsoCode = 'MXN';
        loyaltyaccMX.RR_Total_Cat_Rewards_Balance__c =1000;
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
        catcardaccMX.CCAN__c = '122336789';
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
        GC_RR_AccountProcess_Validate_Controller.lpm =lpm;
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
        gpProperties.add(new GP_Properties__c(Name = 'GC_CA_Web_SubmitRedemptionURL', Long_Value__c = 'requestvirtualacctnbrbycardsync'));
          
        insert gpProperties;

    }
    // Mock for Integration_Logs__c object
    @isTest
    static void testLogAsync() {
        // Test data for logging
        List<String> logEntriesSerialized = new List<String>();
        
        // Creating a log entry manually
        API_CVR_Integration_Logs.LogEntry logEntry = new API_CVR_Integration_Logs.LogEntry(
            'API_CVR_Integration_LogsTest', 
            'testMethod', 
            'INSERT', 
            'SUCCESS', 
            'Operation completed successfully', 
            '200', 
            120
        );
        
        // Serialize the log entry to send to the logAsync method
        logEntriesSerialized.add(JSON.serialize(logEntry));
        
        // Simulate the future method (logAsync) execution
        Test.startTest();
        API_CVR_Integration_Logs.logAsync(logEntriesSerialized);
        Test.stopTest();
        
        // Verify that the Integration_Logs__c records were inserted
        List<Integration_Logs__c> logs = [SELECT ClassName__c, MethodName__c, Operation__c, Status__c, Status_Message__c, Status_Code__c, Response_Time__c FROM Integration_Logs__c];
        
        // Assert that the log record was inserted
        System.assertEquals(1, logs.size(), 'There should be one log record inserted.');
        System.assertEquals('API_CVR_Integration_LogsTest', logs[0].ClassName__c, 'Class name should match.');
        System.assertEquals('testMethod', logs[0].MethodName__c, 'Method name should match.');
        System.assertEquals('INSERT', logs[0].Operation__c, 'Operation should match.');
        System.assertEquals('SUCCESS', logs[0].Status__c, 'Status should match.');
        System.assertEquals('Operation completed successfully', logs[0].Status_Message__c, 'Status message should match.');
        System.assertEquals('200', logs[0].Status_Code__c, 'Status code should match.');
        System.assertEquals(120, logs[0].Response_Time__c, 'Response time should match.');
    }
    
    @isTest static void validateProcessMXTest(){
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new CallOutMock());
        TA_Country__c countryRecord =  [SELECT id,Country_Code__c from TA_Country__c WHERE Country_Code__c ='MX' LIMIT 1];
        HttpResponse testResponse = new HttpResponse();
        testResponse.setStatus('OK');
        testResponse.setStatusCode(200);
        formattedResponseTSYSWrapper wrapper = new formattedResponseTSYSWrapper();
        testResponse.setBody(JSON.serialize(wrapper));
        
        API_CVR_AccountProcess_Redeem_Controller.testResponse = testResponse;
        
        API_CVR_AccountProcess_Redeem_Controller.validateProcess(countryRecord, 'Redeem', 'requestCustomerName', 'MX', '123458967', 
                                                                 'requestDealerCode', 'requestOriginApplicationName', '1000',
                                                                 'requestCatVantageRewardsPoints', '50', 'requestOriginApplicationUserName',
                                                                 'cat.customer@example.com', 'requestUserName', 'requestCatrecId', 
                                                                 new List<String>());
        Test.stopTest();
        
    }
    
}