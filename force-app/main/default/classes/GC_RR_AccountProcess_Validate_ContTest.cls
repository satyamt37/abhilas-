@isTest class GC_RR_AccountProcess_Validate_ContTest {

    @testSetup static void dataSetup(){
        new GC_RR_AccountProcess_Validate_Controller.CatCardsRewardBalRsp();
        new GC_RR_AccountProcess_Validate_Controller.accountInformation();
        new GC_RR_AccountProcess_Validate_Controller.identifiers();
        new GC_RR_AccountProcess_Validate_Controller.available();
        new GC_RR_AccountProcess_Validate_Controller.accountInformation();
        new GC_RR_AccountProcess_Validate_Controller.rewardsBalance();
        new GC_RR_AccountProcess_Validate_Controller.ResponseTSYSWrapper();
        new GC_RR_AccountProcess_Validate_Controller.CatCreditsRewardBalRsp();
        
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

        Account vppacc = new Account();
        vppacc.Name = loyaltyacc.Name;
        vppacc.RR_Loyalty_Account_ID__c = loyaltyacc.Id;
        vppacc.Customer_Contact_Name__c = contact.Name;
        vppacc.Email_to_send_Certificate__c = contact.Email;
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
        insert gpProperties;

    }
    
    // catch cover
    @isTest static void activeLoyaltyAccountCheckTest(){
        GC_RR_AccountProcess_Validate_Controller.activeLoyaltyAccountCheck('sourceValue', 'requestCustomerOrginizationIdentifier');
    }
    
    @isTest static void validateProcessUSTest(){
        TA_Country__c countryRecord =  [SELECT id,Country_Code__c from TA_Country__c WHERE Country_Code__c ='US' LIMIT 1];
        GC_RR_AccountProcess_Validate_Controller.validateProcess(countryRecord, 'Validate', 'requestCustomerName', 'US', '123458967', 
                                                                 'requestDealerCode', 'requestOriginApplicationName', 'requestRedeemTotalCombinedCreditsBalance',
                                                                 'requestCatVantageRewardsPoints', 'requestCatCreditsAmount', 'requestOriginApplicationUserName',
                                                                 'requestUserEmail', 'requestUserName', 'requestCatrecId', 
                                                                 new List<String>());
        
    }
    
    @isTest static void validateProcessMXTest(){
        TA_Country__c countryRecord =  [SELECT id,Country_Code__c from TA_Country__c WHERE Country_Code__c ='MX' LIMIT 1];
        GC_RR_AccountProcess_Validate_Controller.validateProcess(countryRecord, 'Validate', 'requestCustomerName', 'MX', '123458967', 
                                                                 'requestDealerCode', 'requestOriginApplicationName', 'requestRedeemTotalCombinedCreditsBalance',
                                                                 'requestCatVantageRewardsPoints', 'requestCatCreditsAmount', 'requestOriginApplicationUserName',
                                                                 'requestUserEmail', 'requestUserName', 'requestCatrecId', 
                                                                 new List<String>());
        
    }
    
    @isTest static void relatedCatCardCheckUsTest(){
        Account ltyus = [ SELECT Id FROM Account WHERE RecordTypeId =:AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type') AND SOURCE__c = 'US_LTY' LIMIT 1];
       List<Account> relatedCatCardCheck =  GC_RR_AccountProcess_Validate_Controller.relatedCatCardCheck(ltyus.Id);
       List<Account> relatedCatCreditCheck = GC_RR_AccountProcess_Validate_Controller.relatedCatCreditCheck(ltyus.Id);
    }
    
    @isTest static void callPrepaidAccountTest1(){
       Account ltyus = [ SELECT Id FROM Account WHERE RecordTypeId =:AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type') AND SOURCE__c = 'US_LTY' LIMIT 1];
       List<Account> relatedCatCardCheck =  GC_RR_AccountProcess_Validate_Controller.relatedCatCardCheck(ltyus.Id);
       List<Account> relatedCatCreditCheck = GC_RR_AccountProcess_Validate_Controller.relatedCatCreditCheck(ltyus.Id);
       HttpResponse testResponse = new HttpResponse();
       testResponse.setStatus('OK');
       testResponse.setStatusCode(200);
        ResponseTSYSWrapper wrapper = new ResponseTSYSWrapper();
        wrapper.catCardsRewardBalRsp = new List<CatCardsRewardBalRsp>();
        wrapper.catCreditsRewardBalRsp = new List<CatCreditsRewardBalRsp>();
        wrapper.transactionId ='transactionId';
       
        for(Integer i =1;i<5;i++){
            CatCardsRewardBalRsp rsp = new CatCardsRewardBalRsp(i);
            CatCreditsRewardBalRsp rsbp = new CatCreditsRewardBalRsp(i);
            wrapper.catCardsRewardBalRsp.add(rsp);
            wrapper.catCreditsRewardBalRsp.add(rsbp);
        }
       
       testResponse.setBody(JSON.serialize(wrapper));
       GC_RR_AccountProcess_Validate_Controller.testResponse = testResponse;
        
        GC_RR_AccountProcess_Validate_Controller.lpm =[SELECT ID,LoyaltyProgramMember.MembershipNumber FROM LoyaltyProgramMember LIMIT 1];
       GC_RR_Countries_Config__mdt config = [SELECT Id,LMP_Validate_API_Enabled__c,Country__c,CVR_2_0_Enabled__c FROM GC_RR_Countries_Config__mdt WHERE Country__c ='US'];
       GC_RR_AccountProcess_Validate_Controller.callPrepaidAccount(ltyus.Id, relatedCatCardCheck, relatedCatCreditCheck, 
                                                                    true, '566363258', '123458967', 'USD', 200, config);
       
    }
    
    @isTest static void callPrepaidAccountTest2(){
       Account ltyus = [ SELECT Id FROM Account WHERE RecordTypeId =:AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type') AND SOURCE__c = 'US_LTY' LIMIT 1];
       List<Account> relatedCatCardCheck =  GC_RR_AccountProcess_Validate_Controller.relatedCatCardCheck(ltyus.Id);
       List<Account> relatedCatCreditCheck = GC_RR_AccountProcess_Validate_Controller.relatedCatCreditCheck(ltyus.Id);
       HttpResponse testResponse = new HttpResponse();
       testResponse.setStatus('OK');
       testResponse.setStatusCode(200);
        ResponseTSYSWrapper wrapper = new ResponseTSYSWrapper();
        wrapper.catCardsRewardBalRsp = new List<CatCardsRewardBalRsp>();
        wrapper.catCreditsRewardBalRsp = new List<CatCreditsRewardBalRsp>();
        wrapper.transactionId ='transactionId';
       
        for(Integer i =1;i<5;i++){
            CatCardsRewardBalRsp rsp = new CatCardsRewardBalRsp(i);
            CatCreditsRewardBalRsp rsbp = new CatCreditsRewardBalRsp(i);
            rsp.rewardsBalance = null;
            rsp.canRedeemRewards ='false';
            wrapper.catCardsRewardBalRsp.add(rsp);
            wrapper.catCreditsRewardBalRsp.add(rsbp);
        }
       
       testResponse.setBody(JSON.serialize(wrapper));
       GC_RR_AccountProcess_Validate_Controller.testResponse = testResponse;
        
        GC_RR_AccountProcess_Validate_Controller.lpm =[SELECT ID,LoyaltyProgramMember.MembershipNumber FROM LoyaltyProgramMember LIMIT 1];
       GC_RR_Countries_Config__mdt config = [SELECT Id,LMP_Validate_API_Enabled__c,Country__c,CVR_2_0_Enabled__c FROM GC_RR_Countries_Config__mdt WHERE Country__c ='US'];
       GC_RR_AccountProcess_Validate_Controller.callPrepaidAccount(ltyus.Id, relatedCatCardCheck, relatedCatCreditCheck, 
                                                                    false, '566363258', '123458967', 'USD', 200, config);
       
    }
    
    public class ResponseTSYSWrapper{
        public String transactionId;
        public List<CatCardsRewardBalRsp> catCardsRewardBalRsp;
        public List<CatCreditsRewardBalRsp> catCreditsRewardBalRsp;
        
        public ResponseTSYSWrapper(){}
    }
    
    public class CatCardsRewardBalRsp{
        public String transactionId;
        public String canRedeemRewards;
        public rewardsBalance rewardsBalance;
        
        public CatCardsRewardBalRsp(Integer i){
            transactionId = '6789';
            canRedeemRewards = 'canRedeemRewards'+i;
            RewardsBalance rb= new RewardsBalance();
            AvailableAmount am  = new AvailableAmount();
            am.value = ''+(1000*i);
            rb.available  = am;
            rewardsBalance = rb;
        }
    }
    
    public class rewardsBalance{
        public availableAmount available;
        
        public rewardsBalance(){}
    }
    
    public class availableAmount{
        public String value;
    }
    
    public class CatCreditsRewardBalRsp{
        public accountInformation accountInformation;
        public identifiers identifiers;
        
        public CatCreditsRewardBalRsp(Integer i){
            accountInformation ai = new accountInformation();
            ai.primaryAccountNumber ='primaryAccountNumber';
            Date dt = System.today().addYears(i);
            ai.expirationDate = ''+date.valueOf(dt);
            AvailableAmount am  = new AvailableAmount();
            am.value = ''+(1000*i);
            ai.availableAmount = am;
            identifiers idt = new identifiers();
            idt.virtualCardLast4 ='6789';
            
            accountInformation = ai;
            identifiers =idt;
        }
    }
    public class identifiers{
        public String virtualCardLast4;
        
        public identifiers(){}
    }
    public class accountInformation{
        public String primaryAccountNumber;
        public String expirationDate;
        public availableAmount availableAmount;
        
        public accountInformation(){}
    }
   
}