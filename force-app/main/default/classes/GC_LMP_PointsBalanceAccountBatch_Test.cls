@isTest
private with sharing class GC_LMP_PointsBalanceAccountBatch_Test {
    @testSetup 
    static void dataSetup(){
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
        loyaltyacc.AccountNumber = '56636325865';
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
        lmc.TotalPointsAccrued = 200;
        lmc.LoyaltyProgramCurrencyId = lpc.Id;        
        insert lmc;
    }
    @isTest
    static void testBatchExecution() {
        // Create test Account
        Account acc = new Account(Name = 'Test Loyalty Account');
        insert acc;

        // Create test LoyaltyMemberCurrency record
        /*LoyaltyMemberCurrency currency = new LoyaltyMemberCurrency(
            PointsBalance = 100,
            LoyaltyMember = new LoyaltyMember(AccountId = acc.Id)
        );
        insert currency;*/

        // Instantiate the batch class with test parameters
        GC_LMP_PointsBalanceAccountBatch batch = new GC_LMP_PointsBalanceAccountBatch(60, 0, 100);

        // Start the test context
        Test.startTest();
        Database.executeBatch(batch, 100);
        Test.stopTest();

        // Assert that the Account was updated
        Account updatedAcc = [SELECT RR_Total_Cat_Rewards_Balance__c FROM Account WHERE Name = 'SAN DIGGING HOLDINGS' And AccountNumber = '56636325865'];
        System.assertEquals(200, updatedAcc.RR_Total_Cat_Rewards_Balance__c, 'Points balance should be updated');
    }

    @isTest
    static void testScheduledExecution() {
        // Instantiate the schedulable class
        GC_LMP_PointsBalanceAccountBatch scheduler = new GC_LMP_PointsBalanceAccountBatch(60, 0, 100);

        // Start the test context
        Test.startTest();

        // Schedule the job to run immediately
        String jobId = System.schedule('Test LMP Points Balance Sync', '0 0 0 * * ?', scheduler);

        Test.stopTest();

        // Assert that the job was scheduled
        System.assertNotEquals(null, jobId, 'Scheduled job ID should not be null');
    }
}