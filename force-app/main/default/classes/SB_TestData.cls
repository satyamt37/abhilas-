@isTest
public with sharing class SB_TestData {

    public static void generateAccountData()
    {
		Profile p = [select Id from Profile where Name = 'System Administrator'];
		User user = new User(Alias = 'standt', Email='tester.McTester@test.org', 
		                    EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US', 
		                    LocaleSidKey='en_US', ProfileId = p.Id, Country__c = 'US', FPD_Office__c = 'NABC', Business_Division__c = 'Collections',
		                    TimeZoneSidKey='America/Los_Angeles',FederationIdentifier='tester.McTester@test.org', UserName='tester.McTester@test.org');
		insert user;
		Account testAccount = new Account (Name = 'test account');

		insert testAccount;
		Contract_c__c testContract = new Contract_c__c (Name = 'test contract', Account__c = testAccount.Id);
		insert testContract;
		Covenant__c testCov = new Covenant__c (Account__c = testAccount.Id);
		insert testCov;
		Asset__c testAsset = new Asset__c (Name = 'test Asset', Contract_Number__c = testContract.Id, Account__c = testAccount.Id);
		insert testAsset;
		RecordType NoteRecordType = [select Id from RecordType where Name = 'General Note'];
		Task testnote = new Task (Description = 'test note', OwnerId = user.Id, RecordTypeId = NoteRecordType.Id , WhatId = testAccount.Id);
		insert testnote;
		insert new SB_Ref_Table__c(Name = 'test letter type', Country_Code__c = 'test', Object__c = 'test object',
		                            Company_Code__c = 'testcode', Letter_Code__c = 'testcode', Letter_Description__c = 'test', Class__c = 'test');
		insert new SB_Ref_Table__c(Name = 'test account letter class 2', Country_Code__c = 'test', Object__c = 'test object',
		                            Company_Code__c = 'testcode', Letter_Code__c = 'testcode 2', Letter_Description__c = 'test', Class__c = '2');
		insert new Admin_Setting__c(name = 'WPS URL', text_value__c = 'wps url');
		insert new Admin_Setting__c(name = 'Att URL', text_value__c = 'att url');
		insert new WS_Security__c (name = 'WPS', User_Name__c = 'testuser', Endpoint__c = 'endpoint');
    }
    
    public static void generateAssetData()
    {
        generateAccountData();
        Account testacct = [select Id from Account where Name = 'test account'];
        Asset__c testAsset = [select Id, Full_Term_Repo__c from Asset__c where Name = 'test Asset'];
        testAsset.Full_Term_Repo__c = 'Full Term';
        update testAsset;
        Notice_of_Sale__c testNOS = new Notice_of_Sale__c (Asset__c = testAsset.Id, Date_Requested__c = system.today(), Sale_Type__c = 'Private');
        insert testNOS;
        
        RecordType salesInvoiceType = [select Id from RecordType where Name = 'Sales Invoice'];
        
        insert new Payables__c (Asset__c = testAsset.Id, RecordTypeId = salesInvoiceType.Id, Include_In_Letter__c = true);
        insert new Remarketing_CAT_Used__c (Asset__c = testAsset.Id);
        insert new Notice_of_Sale_Letter__c (Notice_of_Sale__c = testNOS.Id, Sale_Type__c = 'Private');
        
    }
    
    public static void generateCaseData()
    {
        
        Profile p = [select Id from Profile where Name = 'System Administrator'];
        User u = new User(Alias = 'standt', Email='tester.McTester@test.org', 
                            EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US', 
                            LocaleSidKey='en_US', ProfileId = p.Id, Country__c = 'US', FPD_Office__c = 'NABC', Business_Division__c = 'Collections',
                            TimeZoneSidKey='America/Los_Angeles', UserName='testeese.McTester@test.org');
        
        system.runAs(u){
            generateAccountData();
            Asset__c testAsset = [select Id,Name,Contract_Number__r.Name , Year__c ,VIN__c ,SerialNumber__c,Contract_Number__r.Id  from Asset__c where Name = 'test Asset'];
            Contract_c__c testContract = [select Id from Contract_c__c where Name = 'test contract'];
            RecordType caseRecordType = [select Id  from RecordType where Name = 'Customer Services'];
            Case testCase = new Case (RecordTypeId = caseRecordType.Id, Status = 'Open', Type = 'Buyout', Origin = 'Internal');
            insert testCase;
            insert new CaseContract__c (Contract__c = testContract.Id, Case__c = testCase.Id);
            insert new CaseAssets__c (Case__c = testCase.Id, Asset__c = testAsset.Id);
            insert new Guarantors__c (Contract_Number__c = testContract.Id, Guarantor_Name__c = 'Test Guarantor');
            insert new SB_Ref_Table__c(Name = 'test letter class 1', Country_Code__c = 'test', Object__c = 'test object',
                                        Company_Code__c = 'testcode', Letter_Code__c = 'test letter class 2', Letter_Description__c = 'test', Class__c = '1');
            insert new SB_Ref_Table__c(Name = 'test letter class 2', Country_Code__c = 'test', Object__c = 'test object',
                                        Company_Code__c = 'testcode', Letter_Code__c = 'test letter class 1', Letter_Description__c = 'test', Class__c = '2');
        }
    }
    
    public static void generateContractData()
    {
		generateAccountData();
		Contract_c__c testContract = [select Id from Contract_c__c where Name = 'test contract'];
		Account testacct = [select Id from Account where Name = 'test account'];
		list<Asset__c> assetList = new list<Asset__c>();
		list<Buyout__c> buyoutList = new list<Buyout__c>();
		list<Insurance_Coverage__c> insuranceList = new list<Insurance_Coverage__c>();
		for(integer i=0; i<25; i++){
		    Asset__c a = new Asset__c(Contract_Number__c = testContract.Id, Account__c = testacct.Id);
		    assetList.add(a);
		}
		insert assetList;
		RecordType ManualBuyoutType = [select Id from RecordType where DeveloperName = 'Manual_Buyout'];
		RecordType TaxBuyoutType = [select Id from RecordType where DeveloperName = 'Tax_Lease_Buyout'];
		RecordType SABuyoutType = [select Id from RecordType where DeveloperName = 'SA_Manual_Buyout'];
		RecordType SATaxBuyoutType = [select Id from RecordType where DeveloperName = 'SA_Tax_Lease_Buyout'];
		for (integer i = 0; i< 40; i++)
		{
			if (i < 10){
				Buyout__c b = new Buyout__c (Contract__c = testContract.Id, RecordTypeId = ManualBuyoutType.Id, Good_Through_Date__c = system.today(),
											BO_Man_Net_Present__c = 1000, Number_of_Payments_Due__c = 10, Sales_Tax_OR_GST_HST_Rate__c = 10,
											BO_Man_Additional_Days_Interest__c = 10, Buyout_Fee__c = 10000);
				buyoutList.add(b);
			}else if (i < 20){
				Buyout__c b = new Buyout__c (Contract__c = testContract.Id, RecordTypeId = TaxBuyoutType.Id, Good_Through_Date__c = system.today(),
											BO_Man_Net_Present__c = 1000, Number_of_Payments_Due__c = 10, Sales_Tax_OR_GST_HST_Rate__c = 10,
											BO_Man_Additional_Days_Interest__c = 10, Buyout_Fee__c = 10000);
				buyoutList.add(b);
			}else if (i < 30){
				Buyout__c b = new Buyout__c (Contract__c = testContract.Id, RecordTypeId = SABuyoutType.Id, Good_Through_Date__c = system.today(),
											BO_Man_Net_Present__c = 1000, Number_of_Payments_Due__c = 10, Sales_Tax_OR_GST_HST_Rate__c = 10,
											BO_Man_Additional_Days_Interest__c = 10, Buyout_Fee__c = 10000);
				buyoutList.add(b);
			}else {
				Buyout__c b = new Buyout__c (Contract__c = testContract.Id, RecordTypeId = SATaxBuyoutType.Id, Good_Through_Date__c = system.today(),
											BO_Man_Net_Present__c = 1000, Number_of_Payments_Due__c = 10, Sales_Tax_OR_GST_HST_Rate__c = 10,
											BO_Man_Additional_Days_Interest__c = 10, Buyout_Fee__c = 10000);
				buyoutList.add(b);
			}                 
		}
		insert buyoutList;
		
		for (integer i = 0; i< 25; i++)
		{
			Insurance_Coverage__c ins = new Insurance_Coverage__c (Contract__c = testContract.Id, Expiration_Date__c = system.today(), Coverage_Type__c = 'test type');
			insuranceList.add(ins);
		}
		insert insuranceList;
		/*insert new Buyout__c (Contract__c = testContract.Id, RecordTypeId = ManualBuyoutType.Id, Good_Through_Date__c = system.today(),
		                        BO_Man_Net_Present__c = 1000, Number_of_Payments_Due__c = 10, Sales_Tax_OR_GST_HST_Rate__c = 10,
		                        BO_Man_Additional_Days_Interest__c = 10, Buyout_Fee__c = 10000);
		insert new Buyout__c (Contract__c = testContract.Id, RecordTypeId = ManualBuyoutType.Id,
		                        Good_Through_Date__c = system.today(), BO_Man_Net_Present__c = 1000, Number_of_Payments_Due__c = 10,
		                        Sales_Tax_OR_GST_HST_Rate__c = 10, 
		                        BO_Man_Additional_Days_Interest__c = 10, Buyout_Fee__c = 10000);*/
		insert new Guarantors__c (Contract_Number__c = testContract.Id);
		/*insert new Insurance_Coverage__c (Contract__c = testContract.Id, Expiration_Date__c = system.today(), Coverage_Type__c = 'test type');
		insert new Insurance_Coverage__c (Contract__c = testContract.Id, Expiration_Date__c = system.today(), Coverage_Type__c = 'test type');
		insert new Insurance_Coverage__c (Contract__c = testContract.Id, Expiration_Date__c = system.today(), Coverage_Type__c = 'test type');*/
		insert new SB_Ref_Table__c(Name = 'DL Guarantor Demand1', Country_Code__c = 'test', Object__c = 'test object',
		                                Company_Code__c = 'testcode', Letter_Code__c = 'USOLOBLGPER', Letter_Description__c = 'test', Class__c = '1');
		insert new SB_Ref_Table__c(Name = 'test letter class 1', Country_Code__c = 'test', Object__c = 'test object',
		                                Company_Code__c = 'testcode', Letter_Code__c = 'test letter class 1', Letter_Description__c = 'test', Class__c = '1');
		insert new SB_Ref_Table__c(Name = 'test letter class 2', Country_Code__c = 'test', Object__c = 'test object',
		                                Company_Code__c = 'testcode', Letter_Code__c = 'test letter class 2', Letter_Description__c = 'test', Class__c = '2',
		                                Buyout_Type__c = 'M');
		insert new SB_Ref_Table__c(Name = 'test letter class 3', Country_Code__c = 'test', Object__c = 'test object',
		                                Company_Code__c = 'testcode', Letter_Code__c = 'test letter class 3', Letter_Description__c = 'test', Class__c = '3');
		insert new SB_Ref_Table__c(Name = 'test letter class 4', Country_Code__c = 'test', Object__c = 'test object',
		                                Company_Code__c = 'testcode', Letter_Code__c = 'test letter class 4', Letter_Description__c = 'test', Class__c = '4',
		                                Buyout_Type__c = 'M');
		insert new SB_Ref_Table__c(Name = 'test letter class S', Country_Code__c = 'test', Object__c = 'test object',
		                                Company_Code__c = 'testcode', Letter_Code__c = 'test letter class S', Letter_Description__c = 'test', Class__c = '2',
		                                Buyout_Type__c = 'S');
		insert new SB_Ref_Table__c(Name = 'test letter class T', Country_Code__c = 'test', Object__c = 'test object',
		                                Company_Code__c = 'testcode', Letter_Code__c = 'test letter class T', Letter_Description__c = 'test', Class__c = '2',
		                                Buyout_Type__c = 'T');
		insert new SB_Ref_Table__c(Name = 'test letter class ST', Country_Code__c = 'test', Object__c = 'test object',
		                                Company_Code__c = 'testcode', Letter_Code__c = 'test letter class ST', Letter_Description__c = 'test', Class__c = '2',
		                                Buyout_Type__c = 'ST');
		insert new SB_Ref_Table__c(Name = 'OL Guarantor Demand1', Country_Code__c = 'test', Object__c = 'test object',
		                                Company_Code__c = 'testcode', Letter_Code__c = 'USOLOBLGOVRRET', Letter_Description__c = 'test', Class__c = '1');
		insert new SB_Ref_Table__c(Name = 'OL Guarantor Demand2', Country_Code__c = 'test', Object__c = 'test object',
		                                Company_Code__c = 'testcode', Letter_Code__c = 'USDLGUARDMD', Letter_Description__c = 'test', Class__c = '1');
		insert new SB_Ref_Table__c(Name = 'DL Guarantor Demand2', Country_Code__c = 'test', Object__c = 'test object',
		                                Company_Code__c = 'testcode', Letter_Code__c = 'USDLOBLGDMD', Letter_Description__c = 'test', Class__c = '1');

    }
    
    public static void generateCreditData()
    {
        generateAccountData();
        Asset__c testAsset = [select Id from Asset__c where Name = 'test Asset'];
        RecordType creditAppType = [select Id from RecordType where Name = 'Credit App'];
        RecordType dealerType = [select Id from RecordType where Name = 'Dealer Account Type'];     
        Account testDealer = new Account (Name = 'test account', RecordTypeId = dealerType.Id);
        insert testDealer;
        
        Credit_App__c testCredit = new Credit_App__c(RecordTypeId = creditAppType.Id, Dealer_Name__c = testDealer.Id,
                                                        Source_System__c = 'Infolease', Credit_App_Request_Received__c = system.now(),
                                                        FE_Credit_App_Created_Date__c = system.now(), Amount_Requested__c = 10000,
                                                        Sale_Price__c = 10000, Term__c = 60, Finance_Type__c = 'Finance Lease',
                                                        Industry_Type__c = 'Direct', Lien_search_Required__c = 'Yes');
        insert testCredit;
        insert new Credit_Decision__c (Credit_App__c = testCredit.Id, Credit_Decision__c = 'Approved', Decision_Amount__c = 10000, Lien_Search_Required__c = 'Yes');
        insert new Credit_Asset__c (Credit_App__c = testCredit.Id);
    }
    
    public static void generateCollectionData()
    {
        generateAccountData();
        Contract_c__c testContract = [select Id, Source__c from Contract_c__c where Name = 'test contract'];
        testContract.SOURCE__c = 'UK';
        update testContract;
        Account testacct = [select Id from Account where Name = 'test account'];
        list <Asset__c> assetList = new list <Asset__c>();
        for(integer i=0; i<25; i++){
            Asset__c a = new Asset__c(Contract_Number__c = testContract.Id, Account__c = testacct.Id);
            assetList.add(a);
        }
        insert assetList;
        list<Insurance_Coverage__c> insList = new list <Insurance_Coverage__c>();
        for(integer i=0; i<25; i++){
        	Insurance_Coverage__c ins = new Insurance_Coverage__c (Contract__c = testContract.Id, CurrencyIsoCode='USD', Coverage_Type__c = 'MII', Expiration_Date__c = system.today());
        	insList.add(ins);
        } 
        insert insList;
        
        Contract_c__c testCNContract = new Contract_c__c (Name = 'test CN contract', Account__c = testacct.Id, source__c = 'CN_');
        Contract_c__c testJPContract = new Contract_c__c (Name = 'test JP contract', Account__c = testacct.Id, source__c = 'JP_');
        Contract_c__c testCLContract = new Contract_c__c (Name = 'test CL contract', Account__c = testacct.Id, source__c = 'CL_');
        Contract_c__c testMXContract = new Contract_c__c (Name = 'test MX contract', Account__c = testacct.Id, source__c = 'MX');
        //mudugkk - CA letters start//
        Contract_c__c testCAContract = new Contract_c__c (Name = 'test CA contract', Account__c = testacct.Id, source__c = 'CA');
        Contract_c__c testCEAContract = new Contract_c__c (Name = 'test DE contract', Account__c = testacct.Id, source__c = 'DE_');
        Contract_c__c testAUContract = new Contract_c__c (Name = 'test AU contract', Account__c = testacct.Id, source__c = 'AU_');

        //mudugkk - CA letters end//
        list<Contract_c__c> testContractList = new list<Contract_c__c>();
        testContractList.add(testCNContract);
        testContractList.add(testJPContract);
        testContractList.add(testCLContract);
        testContractList.add(testMXContract);

        //mudugkk - CA letters start//
         testContractList.add(testCAContract);
         testContractList.add(testCEAContract);
        testContractList.add(testAUContract);
        //mudugkk - CA letters end//
        insert testContractList;
    
        
        insert new Open_Billables__c (Contract__c = testContract.Id, Invice_Date__c = system.today(), Invoice_Amount__c = 1000, Invoice_Number__c = 'test');
        insert new Guarantors__c (Contract_Number__c = testContract.Id, Guarantee_Type__c = 'test type');
        insert new Guarantors__c (Contract_Number__c = testContract.Id, Guarantee_Type__c = 'PARTIAL');
        
        insert new SB_Ref_Table__c(Name = 'CN-External Letter of Demand with Guarantor', Country_Code__c = 'test', Object__c = 'test object', Is_Repo__c = false,
                                        Company_Code__c = 'testcode', Letter_Code__c = 'CNDEMANDEGUAR', Letter_Description__c = 'test', Class__c = '');
        insert new SB_Ref_Table__c(Name = 'test repo letter', Country_Code__c = 'test', Object__c = 'test object', Is_Repo__c = true,
                                        Company_Code__c = 'testcode', Letter_Code__c = 'test letter repo', Letter_Description__c = 'test', Class__c = '');
		insert new SB_Ref_Table__c(Name = 'test cpf letter', Country_Code__c = 'test', Object__c = 'test object', Is_Repo__c = false,
                                        Company_Code__c = 'testcode', Letter_Code__c = 'test letter class 1', Letter_Description__c = 'test', Class__c = '1');
        		insert new SB_Ref_Table__c(Name = 'test ca letter', Country_Code__c = 'test1', Object__c = 'test object1', Is_Repo__c = false,
                                        Company_Code__c = 'testcode1', Letter_Code__c = 'test letter class 4', Letter_Description__c = 'test', Class__c = '4', Buyout_Type__c = 'ST');//mudugkk - CA

    }
    
    public static void generateAccountDataAU()
    {
		Profile p = [select Id from Profile where Name = 'System Administrator'];
		User user = new User(Alias = 'standtAU', Email='rishug@fhgt.com', FederationIdentifier='rishug@fhgt.com',
		                    EmailEncodingKey='UTF-8', LastName='TestingAU', LanguageLocaleKey='en_US', 
		                    LocaleSidKey='en_US', ProfileId = p.Id, Country__c = 'US', FPD_Office__c = 'NABC', Business_Division__c = 'Collections',
		                    TimeZoneSidKey='America/Los_Angeles', UserName='rishug@fhgt.com.sand');
		insert user;
		Account testAccount = new Account (Name = 'test account AU',SOURCE__c='AU_TYSY');
		insert testAccount;
		Contract_c__c testContract = new Contract_c__c (Name = 'test contract AU', Account__c = testAccount.Id);
		insert testContract;
		Covenant__c testCov = new Covenant__c (Account__c = testAccount.Id);
		insert testCov;
		Asset__c testAsset = new Asset__c (Name = 'test Asset AU', Contract_Number__c = testContract.Id, Account__c = testAccount.Id);
		insert testAsset;
		RecordType NoteRecordType = [select Id from RecordType where Name = 'General Note'];
		Task testnote = new Task (Description = 'test note AU', OwnerId = user.Id, RecordTypeId = NoteRecordType.Id , WhatId = testAccount.Id);
		insert testnote;
		insert new SB_Ref_Table__c(Name = 'test letter type AU', Country_Code__c = 'test AU', Object__c = 'test object AU',
		                            Company_Code__c = 'testcode AU', Letter_Code__c = 'testcode AU', Letter_Description__c = 'test AU', Class__c = 'test AU');
		insert new SB_Ref_Table__c(Name = 'test account letter class 2 AU', Country_Code__c = 'test AU', Object__c = 'test object AU',
		                            Company_Code__c = 'testcode AU', Letter_Code__c = 'testcode 2 AU', Letter_Description__c = 'test AU', Class__c = '2');
		insert new Admin_Setting__c(name = 'WPS URL AU', text_value__c = 'wps url AU');
		insert new Admin_Setting__c(name = 'Att URL AU', text_value__c = 'att url AU');
		insert new WS_Security__c (name = 'WPS AU', User_Name__c = 'testuser AU', Endpoint__c = 'endpoint AU');
    }
    
    public static void generateAssetDataAU()
    {
        generateAccountDataAU();
        Account testacct = [select Id from Account where Name = 'test account AU'];
        Asset__c testAsset = [select Id, Full_Term_Repo__c from Asset__c where Name = 'test Asset AU'];
        testAsset.Full_Term_Repo__c = 'Full Term';
        update testAsset;
        Notice_of_Sale__c testNOS = new Notice_of_Sale__c (Asset__c = testAsset.Id, Date_Requested__c = system.today(), Sale_Type__c = 'Private');
        insert testNOS;
        
        RecordType salesInvoiceType = [select Id from RecordType where Name = 'Sales Invoice'];
        
        insert new Payables__c (Asset__c = testAsset.Id, RecordTypeId = salesInvoiceType.Id, Include_In_Letter__c = true);
        insert new Remarketing_CAT_Used__c (Asset__c = testAsset.Id);
        insert new Notice_of_Sale_Letter__c (Notice_of_Sale__c = testNOS.Id, Sale_Type__c = 'Private');
        
    }
    
    public static void generateCaseDataAU()
    {
        
        Profile p = [select Id from Profile where Name = 'System Administrator'];
        User u = new User(Alias = 'standt', Email='tester.McTester@test.org', 
                            EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US', 
                            LocaleSidKey='en_US', ProfileId = p.Id, Country__c = 'US', FPD_Office__c = 'NABC', Business_Division__c = 'Collections',
                            TimeZoneSidKey='America/Los_Angeles', UserName='testeese.McTester@test.org');
        
        system.runAs(u){
            generateAccountDataAU();
            Asset__c testAsset = [select Id from Asset__c where Name = 'test Asset AU'];
            Contract_c__c testContract = [select Id from Contract_c__c where Name = 'test contract AU'];
            RecordType caseRecordType = [select Id  from RecordType where Name = 'Customer Services'];
            Case testCase = new Case (RecordTypeId = caseRecordType.Id, Status = 'Open', Type = 'Buyout', Origin = 'Internal');
            insert testCase;
            insert new CaseContract__c (Contract__c = testContract.Id, Case__c = testCase.Id);
            insert new CaseAssets__c (Case__c = testCase.Id, Asset__c = testAsset.Id);
            insert new Guarantors__c (Contract_Number__c = testContract.Id);
            insert new SB_Ref_Table__c(Name = 'test letter class 1 AU', Country_Code__c = 'test AU', Object__c = 'test object AU',
                                        Company_Code__c = 'testcode AU', Letter_Code__c = 'test letter class 2 AU', Letter_Description__c = 'test AU', Class__c = '1');
            insert new SB_Ref_Table__c(Name = 'test letter class 2 AU', Country_Code__c = 'test AU', Object__c = 'test object AU',
                                        Company_Code__c = 'testcode AU', Letter_Code__c = 'test letter class 1 AU', Letter_Description__c = 'test AU', Class__c = '2');
        }
    }
    
    public static void generateContractDataAU()
    {
		generateAccountDataAU();
		Contract_c__c testContract = [select Id from Contract_c__c where Name = 'test contract AU'];
		Account testacct = [select Id from Account where Name = 'test account AU'];
		list<Asset__c> assetList = new list<Asset__c>();
		list<Buyout__c> buyoutList = new list<Buyout__c>();
		list<Insurance_Coverage__c> insuranceList = new list<Insurance_Coverage__c>();
		for(integer i=0; i<25; i++){
		    Asset__c a = new Asset__c(Contract_Number__c = testContract.Id, Account__c = testacct.Id);
		    assetList.add(a);
		}
		insert assetList;
		RecordType ManualBuyoutType = [select Id from RecordType where DeveloperName = 'Manual_Buyout'];
		RecordType TaxBuyoutType = [select Id from RecordType where DeveloperName = 'Tax_Lease_Buyout'];
		RecordType SABuyoutType = [select Id from RecordType where DeveloperName = 'SA_Manual_Buyout'];
		RecordType SATaxBuyoutType = [select Id from RecordType where DeveloperName = 'SA_Tax_Lease_Buyout'];
		for (integer i = 0; i< 40; i++)
		{
			if (i < 10){
				Buyout__c b = new Buyout__c (Contract__c = testContract.Id, RecordTypeId = ManualBuyoutType.Id, Good_Through_Date__c = system.today(),
											BO_Man_Net_Present__c = 1000, Number_of_Payments_Due__c = 10, Sales_Tax_OR_GST_HST_Rate__c = 10,
											BO_Man_Additional_Days_Interest__c = 10, Buyout_Fee__c = 10000);
				buyoutList.add(b);
			}else if (i < 20){
				Buyout__c b = new Buyout__c (Contract__c = testContract.Id, RecordTypeId = TaxBuyoutType.Id, Good_Through_Date__c = system.today(),
											BO_Man_Net_Present__c = 1000, Number_of_Payments_Due__c = 10, Sales_Tax_OR_GST_HST_Rate__c = 10,
											BO_Man_Additional_Days_Interest__c = 10, Buyout_Fee__c = 10000);
				buyoutList.add(b);
			}else if (i < 30){
				Buyout__c b = new Buyout__c (Contract__c = testContract.Id, RecordTypeId = SABuyoutType.Id, Good_Through_Date__c = system.today(),
											BO_Man_Net_Present__c = 1000, Number_of_Payments_Due__c = 10, Sales_Tax_OR_GST_HST_Rate__c = 10,
											BO_Man_Additional_Days_Interest__c = 10, Buyout_Fee__c = 10000);
				buyoutList.add(b);
			}else {
				Buyout__c b = new Buyout__c (Contract__c = testContract.Id, RecordTypeId = SATaxBuyoutType.Id, Good_Through_Date__c = system.today(),
											BO_Man_Net_Present__c = 1000, Number_of_Payments_Due__c = 10, Sales_Tax_OR_GST_HST_Rate__c = 10,
											BO_Man_Additional_Days_Interest__c = 10, Buyout_Fee__c = 10000);
				buyoutList.add(b);
			}                 
		}
		insert buyoutList;
		
		for (integer i = 0; i< 25; i++)
		{
			Insurance_Coverage__c ins = new Insurance_Coverage__c (Contract__c = testContract.Id, Expiration_Date__c = system.today(), Coverage_Type__c = 'test type');
			insuranceList.add(ins);
		}
		insert insuranceList;
		/*insert new Buyout__c (Contract__c = testContract.Id, RecordTypeId = ManualBuyoutType.Id, Good_Through_Date__c = system.today(),
		                        BO_Man_Net_Present__c = 1000, Number_of_Payments_Due__c = 10, Sales_Tax_OR_GST_HST_Rate__c = 10,
		                        BO_Man_Additional_Days_Interest__c = 10, Buyout_Fee__c = 10000);
		insert new Buyout__c (Contract__c = testContract.Id, RecordTypeId = ManualBuyoutType.Id,
		                        Good_Through_Date__c = system.today(), BO_Man_Net_Present__c = 1000, Number_of_Payments_Due__c = 10,
		                        Sales_Tax_OR_GST_HST_Rate__c = 10, 
		                        BO_Man_Additional_Days_Interest__c = 10, Buyout_Fee__c = 10000);*/
		insert new Guarantors__c (Contract_Number__c = testContract.Id);
		/*insert new Insurance_Coverage__c (Contract__c = testContract.Id, Expiration_Date__c = system.today(), Coverage_Type__c = 'test type');
		insert new Insurance_Coverage__c (Contract__c = testContract.Id, Expiration_Date__c = system.today(), Coverage_Type__c = 'test type');
		insert new Insurance_Coverage__c (Contract__c = testContract.Id, Expiration_Date__c = system.today(), Coverage_Type__c = 'test type');*/
		insert new SB_Ref_Table__c(Name = 'DL Guarantor Demand1 AU', Country_Code__c = 'test AU', Object__c = 'test object AU',
		                                Company_Code__c = 'testcode AU', Letter_Code__c = 'USOLOBLGPERAU', Letter_Description__c = 'test AU', Class__c = '1');
		insert new SB_Ref_Table__c(Name = 'test letter class 1', Country_Code__c = 'test', Object__c = 'test object',
		                                Company_Code__c = 'testcode AU', Letter_Code__c = 'test letter class 1 AU', Letter_Description__c = 'test AU', Class__c = '1');
		insert new SB_Ref_Table__c(Name = 'test letter class 2 AU', Country_Code__c = 'test AU', Object__c = 'test object AU',
		                                Company_Code__c = 'testcode AU', Letter_Code__c = 'test letter class 2 AU', Letter_Description__c = 'test AU', Class__c = '2',
		                                Buyout_Type__c = 'M');
		insert new SB_Ref_Table__c(Name = 'test letter class 3 AU', Country_Code__c = 'test AU', Object__c = 'test object AU',
		                                Company_Code__c = 'testcode AU', Letter_Code__c = 'test letter class 3 AU', Letter_Description__c = 'test AU', Class__c = '3');
		insert new SB_Ref_Table__c(Name = 'test letter class 4', Country_Code__c = 'test', Object__c = 'test object',
		                                Company_Code__c = 'testcode AU', Letter_Code__c = 'test letter class 4 AU', Letter_Description__c = 'test AU', Class__c = '4',
		                                Buyout_Type__c = 'M');
		insert new SB_Ref_Table__c(Name = 'test letter class S AU', Country_Code__c = 'test AU', Object__c = 'test object AU',
		                                Company_Code__c = 'testcode AU', Letter_Code__c = 'test letter class S AU', Letter_Description__c = 'test AU', Class__c = '2',
		                                Buyout_Type__c = 'S');
		insert new SB_Ref_Table__c(Name = 'test letter class T AU', Country_Code__c = 'test AU', Object__c = 'test object AU',
		                                Company_Code__c = 'testcode AU', Letter_Code__c = 'test letter class T AU', Letter_Description__c = 'test AU', Class__c = '2',
		                                Buyout_Type__c = 'T');
		insert new SB_Ref_Table__c(Name = 'test letter class ST AU', Country_Code__c = 'test AU', Object__c = 'test object AU',
		                                Company_Code__c = 'testcode AU', Letter_Code__c = 'test letter class ST AU', Letter_Description__c = 'test AU', Class__c = '2',
		                                Buyout_Type__c = 'ST');
    }
    
    public static void generateCreditDataAU()
    {
        generateAccountDataAU();
        Asset__c testAsset = [select Id from Asset__c where Name = 'test Asset AU'];
        RecordType creditAppType = [select Id from RecordType where Name = 'Credit App'];
        RecordType dealerType = [select Id from RecordType where Name = 'Dealer Account Type'];     
        Account testDealer = new Account (Name = 'test account AU1', RecordTypeId = dealerType.Id);
        insert testDealer;
        
        Credit_App__c testCredit = new Credit_App__c(RecordTypeId = creditAppType.Id, Dealer_Name__c = testDealer.Id,
                                                        Source_System__c = 'Infolease', Credit_App_Request_Received__c = system.now(),
                                                        FE_Credit_App_Created_Date__c = system.now(), Amount_Requested__c = 10000,
                                                        Sale_Price__c = 10000, Term__c = 60, Finance_Type__c = 'Finance Lease',
                                                        Industry_Type__c = 'Direct', Lien_search_Required__c = 'Yes');
        insert testCredit;
        insert new Credit_Decision__c (Credit_App__c = testCredit.Id, Credit_Decision__c = 'Approved', Decision_Amount__c = 10000, Lien_Search_Required__c = 'Yes');
        insert new Credit_Asset__c (Credit_App__c = testCredit.Id);
    }
    
    public static void generateCollectionDataAU()
    {
        generateAccountDataAU();
        Contract_c__c testContract = [select Id, Source__c from Contract_c__c where Name = 'test contract AU'];
        testContract.SOURCE__c = 'UK';
        update testContract;
        Account testacct = [select Id from Account where Name = 'test account AU'];
        list <Asset__c> assetList = new list <Asset__c>();
        for(integer i=0; i<25; i++){
            Asset__c a = new Asset__c(Contract_Number__c = testContract.Id, Account__c = testacct.Id);
            assetList.add(a);
        }
        insert assetList;
        list<Insurance_Coverage__c> insList = new list <Insurance_Coverage__c>();
        for(integer i=0; i<25; i++){
        	Insurance_Coverage__c ins = new Insurance_Coverage__c (Contract__c = testContract.Id, CurrencyIsoCode='USD', Coverage_Type__c = 'MII', Expiration_Date__c = system.today());
        	insList.add(ins);
        } 
        insert insList;
        
        Contract_c__c testCNContract = new Contract_c__c (Name = 'test CN contract AU', Account__c = testacct.Id, source__c = 'CN_');
        Contract_c__c testJPContract = new Contract_c__c (Name = 'test JP contract AU', Account__c = testacct.Id, source__c = 'JP_');
        Contract_c__c testCLContract = new Contract_c__c (Name = 'test CL contract AU', Account__c = testacct.Id, source__c = 'CL_');
        Contract_c__c testMXContract = new Contract_c__c (Name = 'test MX contract AU', Account__c = testacct.Id, source__c = 'MX');
        //mudugkk - CA letters start//
        Contract_c__c testCAContract = new Contract_c__c (Name = 'test CA contract AU', Account__c = testacct.Id, source__c = 'CA');
        Contract_c__c testCEAContract = new Contract_c__c (Name = 'test DE contract AU', Account__c = testacct.Id, source__c = 'DE_');
        Contract_c__c testAUContract = new Contract_c__c (Name = 'test AU contract AU', Account__c = testacct.Id, source__c = 'AU_');

        //mudugkk - CA letters end//
        list<Contract_c__c> testContractList = new list<Contract_c__c>();
        testContractList.add(testCNContract);
        testContractList.add(testJPContract);
        testContractList.add(testCLContract);
        testContractList.add(testMXContract);

        //mudugkk - CA letters start//
         testContractList.add(testCAContract);
         testContractList.add(testCEAContract);
        testContractList.add(testAUContract);
        //mudugkk - CA letters end//
        insert testContractList;
    
        
        insert new Open_Billables__c (Contract__c = testContract.Id, Invice_Date__c = system.today(), Invoice_Amount__c = 1000, Invoice_Number__c = 'test');
        insert new Guarantors__c (Contract_Number__c = testContract.Id, Guarantee_Type__c = 'test type');
        insert new Guarantors__c (Contract_Number__c = testContract.Id, Guarantee_Type__c = 'PARTIAL');
        
    }
}