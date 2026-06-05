@isTest
public class CVA_AutoCaseCreationServiceIntervalTest {
    private static Id aftermarketTypeId = Asset__c.sObjectType.getDescribe().getRecordTypeInfosByName().get('Aftermarket').getRecordTypeId();
    private static String productLinkValue = GC_CVA_Utilities.getSetting('Field', 'Connectivity Device - Linked', null);
    private static String noProductLinkValue = GC_CVA_Utilities.getSetting('Field', 'Connectivity Device - No Link', null);
    private static String otherProductLinkValue = GC_CVA_Utilities.getSetting('Field', 'Connectivity Device - Other', null);
    
    @TestSetup
    private static void setup(){
        Database.DMLOptions dml = new Database.DMLOptions();
        dml.DuplicateRuleHeader.AllowSave = true;

        // Set up Customer Accounts
        Account acct = new Account();
        List<Account> acctList = new List<Account>();
        
        acct = new Account();
        acct.Name = 'TestAcctCustomer1';
        acctList.add(acct);
        Database.insert(acctList, dml);
        // end Customer Accounts
        
        // Set up Dealer Accounts
        acctList = new List<Account>();
        
        acct = new Account();
        acct.Name = 'TestAcctDealer1';
        acct.RecordTypeId = UtilityCRMService.getRecordTypeBySobjAndDevName('Account', 'Unison_Dealer_Account_Type').Id;
        acct.Dealer_Code_del__c = '9000';
        acct.Repossession__c = false;
        acct.SOURCE__c = 'US_CFSC_OU';
        acct.Customer_Division__c = 'Corporate Account';
        acct.Legal__c = false;
        acctList.add(acct);
        Database.insert(acctList, dml);
        // end Dealer Accounts
        
        // Set up Contracts
        Contract_c__c contr;
        List<Contract_c__c> contrList = new List<Contract_c__c>();
        
        contr = new Contract_c__c();
        Account cAcct = [SELECT id FROM Account WHERE name ='TestAcctCustomer1' LIMIT 1];
        Account dAcct = [SELECT id FROM Account WHERE name ='TestAcctDealer1' LIMIT 1];
        contr.Account__c = cAcct.Id;
        contr.Dealer_Name__c = dAcct.Id;
        contr.CVA_Booking_Date__c = system.Today();
        contr.Reportable_Collection_Status__c = 'Current';
        contr.CVA_Expected_Termination_Date__c = Date.TODAY() + 365;
        contr.CVA_Status__c = 'Active';
        contrList.add(contr);
        Database.insert(contrList, dml);
        // end Contracts
        
        // Set up Assets
        Asset__c asst;
        List<Asset__c> asstList = new List<Asset__c>();
        
        Asset__c asst1 = new Asset__c();
        asst1.name = 'cvaIDShouldBecomeId_asst';
        asst1.SerialNumber__c = 'JKL11111';
        asst1.source__c = 'US_CFSC_OU';
        asst1.Product_Group__c = 'BCP Core';
        asst1.RecordTypeId = aftermarketTypeId;
        asst1.CVA_Registration_ID__c = '';
        asst1.Convert_to_Managed__c = FALSE;        
        asst1.Disposition_Date__c = null;
        asst1.Effective_Date__c = Date.TODAY();
        asst1.Expected_Termination_Date__c = Date.TODAY() + 365;
        asst1.CVA_Starting_Hours__c = 0;
        asst1.CVA_Connectivity_Device__c = productLinkValue;
        asst1.Contract_Number__c = contr.Id;
        asst1.Current_Hours__c = 3446;
        asst1.Preventative_Maintenance__c = 'Parts Kits, Oil Sampling';
        asst1.Generation__c = 'Gen 1';
        asst1.PL_Machine_Status_TimeStamp__c = system.now();
        asst1.Model__c = 'D6T';
        asst1.Agreement_Type__c = 'Convenience - Used';
        asst1.Interval__c = '500';
        asst1.CVA_Hours__c = 1;
        asst1.CVA_Years__c = '24';
        
        asst1.Equipment_Configuration__c = 'With Cab, Standard liter';
        asst1.Account__c = acct.Id;
        
        asstList.add(asst1);
        
        Asset__c asst2 = new Asset__c(); 
        asst2.name = 'existingCvaShouldFail_asst';
        asst2.SerialNumber__c = 'JKL22222';
        asst2.source__c = 'US_CFSC_OU';
        asst2.Product_Group__c = 'BCP Core';
        asst2.RecordTypeId = aftermarketTypeId;
        asst2.CVA_Registration_ID__c = '';
        asst2.Convert_to_Managed__c = FALSE;        
        asst2.Disposition_Date__c = null;
        asst2.Effective_Date__c = Date.TODAY().addDays(-2);
        asst2.Expected_Termination_Date__c = Date.TODAY() + 365;
        asst2.CVA_Starting_Hours__c = -200;
        asst2.CVA_Connectivity_Device__c = noProductLinkValue;
        asst2.Contract_Number__c = contr.Id;
        asst2.Current_Hours__c = 3446;
        asst2.Preventative_Maintenance__c = 'Parts Kits, Oil Sampling';
        asst2.Generation__c = 'Gen 1';
        asst2.PL_Machine_Status_TimeStamp__c = system.now();
        asst2.Model__c = 'D6T';
        asst2.Agreement_Type__c = 'Convenience - Used';
        asst2.Interval__c = '500';
        asst2.CVA_Hours__c = 1;
        asst2.CVA_Years__c = '24';
        asst2.Equipment_Configuration__c = 'With Cab, Standard liter';
        asst2.Account__c = acct.Id;
        asstList.add(asst2); 
        
        Asset__c asst3 = new Asset__c(); 
        asst3.name = 'missingFieldsShouldFail_asst';
        asst3.SerialNumber__c = 'JKL33333';
        asst3.source__c = 'US_CFSC_OU';
        asst3.Product_Group__c = 'BCP Core';
        asst3.RecordTypeId = aftermarketTypeId;
        asst3.CVA_Registration_ID__c = '';
        asst3.Convert_to_Managed__c = FALSE;        
        asst3.Disposition_Date__c = null;
        asst3.Effective_Date__c = Date.TODAY().addDays(-2);
        asst3.Expected_Termination_Date__c = Date.TODAY() + 365;
        asst3.CVA_Starting_Hours__c = 550;
        asst3.CVA_Connectivity_Device__c = noProductLinkValue;
        asst3.Contract_Number__c = contr.Id;
        asst3.Current_Hours__c = 3446;
        asst3.Preventative_Maintenance__c = 'Parts Kits, Oil Sampling';
        asst3.Generation__c = 'Gen 1';
        asst3.PL_Machine_Status_TimeStamp__c = system.now();
        asst3.Model__c = 'D6T';
        asst3.Agreement_Type__c = 'Convenience - Used';
        asst3.Interval__c = '500';
        asst3.CVA_Hours__c = 1;
        asst3.CVA_Years__c = '1';
        asst3.Equipment_Configuration__c = 'With Cab, Standard liter';
        asst3.Account__c = acct.Id;
        asstList.add(asst3);
        
        Database.insert(asstList, dml);
        // end Assets
        
        List<Preventative_Maintenance__c> pmList = new List<Preventative_Maintenance__c>();
        Preventative_Maintenance__c pm1 = new Preventative_Maintenance__c();
        pm1.Interval_Name__c = 'New PM 0 / Used PM 2';
        pm1.Interval_Sequence__c = 3500 ;
        pm1.Asset__c = asst1.Id;
        pmList.add(pm1);
        
        Preventative_Maintenance__c pm2 = new Preventative_Maintenance__c();
        pm2.Interval_Name__c = 'New PM 0 / Used PM 2';
        pm2.Interval_Sequence__c = 3500 ;
        pm2.Asset__c = asst2.Id;
        pmList.add(pm2);
        
        Preventative_Maintenance__c pm3 = new Preventative_Maintenance__c();
        pm3.Interval_Name__c = 'New PM 0 / Used PM 2';
        pm3.Interval_Sequence__c = 250 ;
        pm3.Asset__c = asst3.Id;
        pmList.add(pm3);
        Database.insert(pmList, dml);
        list<case> lstCs = new list<case>();
        case cs = new case();
        cs.subject = 'JKL11111';
        cs.Type = 'Service Interval';
        cs.Sub_Type__c= 'Used';
        cs.Sub_Type_1__c= '500';
        cs.Status = 'Open';
        cs.CVA_Interval__c= 'Final'; 
        lstCs.add(cs);
        
        case cs2 = new case();
        cs2.subject = 'JKL11111';
        cs2.Type = 'Service Interval';
        cs2.Sub_Type__c= 'Used';
        cs2.Sub_Type_1__c= '500';
        cs2.CVA_Interval__c= 'Final'; 
        cs2.Status = 'Open';
        lstCs.add(cs2);
        
        case cs3 = new case();
        cs3.subject = 'JKL11111';
        cs3.Type = 'Service Interval';
        cs3.Sub_Type__c= 'Used';
        cs3.Sub_Type_1__c= '500';
        cs3.Status = 'Open';
        cs3.CVA_Interval__c= 'Final'; 
        lstCs.add(cs3);
        
        /*case cs2 = new case();
        cs2.subject = 'JKL00000';
        cs2.Type = 'Service Interval';
        cs2.Sub_Type__c= 'Used';
        cs2.Sub_Type_1__c= '500';
        cs2.CVA_Interval__c= 'Final'; 
        lstCs.add(cs2);*/
        Database.insert(lstCs, dml);           
    }
    @isTest 
    static void createConnectedCase(){
        Test.startTest();
        list<case> lstCaseBefore = [select Id,ACC_SNINFormula__c from case where createddate = today];
        for (Case c: lstCaseBefore) {
            System.debug('LOG::' + c.ACC_SNINFormula__c);
        }
        CVA_AutoCaseCreationServiceIntervalBatch CV = new CVA_AutoCaseCreationServiceIntervalBatch();
        Database.executeBatch(CV,100);  
        Test.stopTest();
         list<case> lstCase = [select Id from case where createddate = today];
         Assert.areEqual(4,lstCase.Size() );
    }

    @IsTest
    static void annualCaseLogicTest(){
        List<Asset__c> assts = [
            SELECT Id, SerialNumber__c FROM Asset__c
        ];
        Asset__c asst = assts.remove(0);
        asst.Effective_Date__c = Date.today().addYears(-2);
        asst.Expected_Termination_Date__c = Date.today().addYears(2);
        asst.Agreement_Type__c = 'Connected - New';
        update asst;
        delete assts;
        List<Preventative_Maintenance__c> pms = [
            SELECT Id, Asset__c, Interval_Name__c, Interval_Sequence__c
            FROM Preventative_Maintenance__c
        ];
        List<Preventative_Maintenance__c> pmsToUpsert = new List<Preventative_Maintenance__c>();
        List<Case> cases = [
            SELECT Id FROM Case
        ];
        delete cases;
        cases.clear();
        delete pms;
        List<Integer> intervals = new List<Integer>{
            250,
            500,
            1000,
            1500,
            2000
        };
        Integer i = 0;
        for(i = 0; i < 3; i++){
            pmsToUpsert.add(
                new Preventative_Maintenance__c(
                    Asset__c = asst.Id,
                    Interval_Sequence__c = intervals[i],
                    Interval_Name__c = 'New PM 0 / Used PM 2',
                    Completed__c = 'YES',
                    Completion_Date__c = Date.today().addMonths(-13)
                )
            );
        }
        insert pmsToUpsert;
        i = 0;
        for(Preventative_Maintenance__c pm :pmsToUpsert){
            cases.add(
                new Case(
                    Subject = asst.SerialNumber__c,
                    Type = 'Service Interval',
                    Sub_Type__c= 'New',
                    Sub_Type_1__c= String.valueOf(intervals[i]),
                    CVA_Interval__c= (intervals[i] == 500) ? 'Annual' : 'Major-Connected',
                    Status = 'Open',
                    Preventative_Maintenance__c = pm.Id,
                    CreatedDate = Date.today().addMonths(-15)
                )
            );
            i++;
        }
        while(i < intervals.size()){
            pmsToUpsert.add(
                new Preventative_Maintenance__c(
                    Interval_Name__c = 'New PM 0 / Used PM 2',
                    Interval_Sequence__c = intervals[i],
                    Asset__c = asst.Id
                )
            );
            i++;
        }
        Test.startTest();
        upsert pmsToUpsert;
        insert cases;
        for(Case c : cases){
            c.FPD_Division__c = 'CFAS';
            c.FPD_Department__c = 'Cash Applications';
            c.FPD_Office__c = 'CVA - Americas';
            c.Status = 'Closed';
        }
        update cases;
        CVA_AutoCaseCreationServiceIntervalBatch CV = new CVA_AutoCaseCreationServiceIntervalBatch();
        Database.executeBatch(CV,100); 
		Test.stopTest();
		cases = [
            SELECT Id, CVA_Interval__c, Preventative_Maintenance__r.Interval_Sequence__c 
            FROM Case WHERE CreatedDate = today AND Preventative_Maintenance__r.Asset__c = :asst.Id];
        Assert.areEqual(1,cases.size() );
        Assert.areEqual('Annual', cases[0].CVA_Interval__c);
    }
    
    @IsTest
	static void createNonConnectedCase1000(){
		String noProductLinkValue = GC_CVA_Utilities.getSetting('Field', 'Connectivity Device - No Link', null);
		Test.startTest();
		List<Case> cases = [SELECT Id FROM Case WHERE Type = 'Service Interval'];
		delete cases;
		List<Asset__c> assets = [
			SELECT Id, Effective_Date__c, Expected_Termination_Date__c, Current_Hours__c, CVA_Years__c, CVA_Hours__c, Interval__c, CVA_Connectivity_Device__c
			FROM Asset__c
		];
		List<Preventative_Maintenance__c> pms = [
			SELECT Id, Asset__c, Interval_Sequence__c
			FROM Preventative_Maintenance__c
			WHERE Asset__c IN :assets
		];
		delete pms;
		Decimal currentHours = 495;
		Integer i = 0;
		List<String> asstIds = new List<String>();
		pms.clear();
		for(Asset__c asst : assets){
			if(i==0){
				asst.Effective_Date__c = Date.today();
				asst.Expected_Termination_Date__c = Date.today().addDays(730);
			} else if(i==1){
				asst.Effective_Date__c = Date.today().addDays(-60);
				asst.Expected_Termination_Date__c = Date.today().addDays(425);
			} else {
				asst.Effective_Date__c = Date.today().addDays(-365);
				asst.Expected_Termination_Date__c = Date.today().addDays(365);
			}
			asst.Current_Hours__c = currentHours * i;
			asst.CVA_Years__c = '24';
			asst.CVA_Hours__c = 1000;
			asst.Interval__c = '1000';
			asst.CVA_Connectivity_Device__c = noProductLinkValue;
			asstIds.add(asst.Id);
			pms.add(
				new Preventative_Maintenance__c(
					Interval_Name__c = 'New PM 0 / Used PM 2',
					Interval_Sequence__c = 1000,
					Asset__c = asst.Id
				)
			);
			i+=1;
		}
		update assets;
		insert pms;
		CVA_AutoCaseCreationServiceIntervalBatch CV = new CVA_AutoCaseCreationServiceIntervalBatch();
        Database.executeBatch(CV,100); 
		Test.stopTest();
		list<case> lstCase = [select Id from case where createddate = today];
        Assert.areEqual(1,lstCase.Size() );
		
	}
    @IsTest
	static void testWithCompletedPMRecords(){
		String noProductLinkValue = GC_CVA_Utilities.getSetting('Field', 'Connectivity Device - No Link', null);
		Test.startTest();
		List<Case> cases = [SELECT Id FROM Case WHERE Type = 'Service Interval'];
		delete cases;
		List<Asset__c> assets = [
			SELECT Id, Effective_Date__c, Expected_Termination_Date__c, Current_Hours__c, CVA_Years__c, CVA_Hours__c, Interval__c, CVA_Connectivity_Device__c
			FROM Asset__c
		];
		List<Preventative_Maintenance__c> pms = [
			SELECT Id, Asset__c, Interval_Sequence__c
			FROM Preventative_Maintenance__c
			WHERE Asset__c IN :assets
		];
		for(Preventative_Maintenance__c pm : pms){
			pm.Completed__c = 'YES';
			pm.Completion_Date__c = Date.today();
		}
		update pms;
		
		CVA_AutoCaseCreationServiceIntervalBatch CV = new CVA_AutoCaseCreationServiceIntervalBatch();
        Database.executeBatch(CV,100); 
		Test.stopTest();
		list<case> lstCase = [select Id from case where createddate = today AND Type = 'Service Interval'];
        Assert.areEqual(0,lstCase.Size() );
		
	}
    @IsTest
    static void testWithContractIds(){
        List<Id> contractIds = new List<Id>();
        for(Asset__c asst : [
			SELECT Id, Contract_Number__c
			FROM Asset__c
		]){
            contractIds.add(asst.Contract_Number__c);
        }
        Contract_c__c contr;

        List<Contract_c__c> contrList = new List<Contract_c__c>();
        List<Case> cases = [SELECT Id FROM Case];
        delete cases;

        contr = new Contract_c__c();
        Account cAcct = [SELECT id FROM Account WHERE name ='TestAcctCustomer1' LIMIT 1];
        Account dAcct = [SELECT id FROM Account WHERE name ='TestAcctDealer1' LIMIT 1];
        contr.Account__c = cAcct.Id;
        contr.Dealer_Name__c = dAcct.Id;
        contr.CVA_Booking_Date__c = system.Today();
        contr.Reportable_Collection_Status__c = 'Current';
        contr.CVA_Expected_Termination_Date__c = Date.TODAY() + 365;
        contr.CVA_Status__c = 'Active';
        contrList.add(contr);
        Database.insert(contrList);
        // end Contracts
        
        // Set up Assets
        Asset__c asst1 = new Asset__c();
        asst1.name = 'cvaIDShouldBecomeId_asst';
        asst1.SerialNumber__c = 'JKL11111';
        asst1.source__c = 'US_CFSC_OU';
        asst1.Product_Group__c = 'BCP Core';
        asst1.RecordTypeId = aftermarketTypeId;
        asst1.CVA_Registration_ID__c = '';
        asst1.Convert_to_Managed__c = FALSE;        
        asst1.Disposition_Date__c = null;
        asst1.Effective_Date__c = Date.TODAY();
        asst1.Expected_Termination_Date__c = Date.TODAY() + 365;
        asst1.CVA_Starting_Hours__c = 0;
        asst1.CVA_Connectivity_Device__c = productLinkValue;
        asst1.Contract_Number__c = contr.Id;
        asst1.Current_Hours__c = 3446;
        asst1.Preventative_Maintenance__c = 'Parts Kits, Oil Sampling';
        asst1.Generation__c = 'Gen 1';
        asst1.PL_Machine_Status_TimeStamp__c = system.now();
        asst1.Model__c = 'D6T';
        asst1.Agreement_Type__c = 'Convenience - Used';
        asst1.Interval__c = '500';
        asst1.CVA_Hours__c = 1000;
        asst1.CVA_Years__c = '24';
        asst1.Equipment_Configuration__c = 'With Cab, Standard liter';
        asst1.Account__c = cAcct.Id;
        insert asst1;
        List<Preventative_Maintenance__c> pmList = new List<Preventative_Maintenance__c>();
        Preventative_Maintenance__c pm1 = new Preventative_Maintenance__c();
        pm1.Interval_Name__c = 'New PM 0 / Used PM 2';
        pm1.Interval_Sequence__c = 3500 ;
        pm1.Asset__c = asst1.Id;
        pmList.add(pm1);
        
        Preventative_Maintenance__c pm2 = new Preventative_Maintenance__c();
        pm2.Interval_Name__c = 'New PM 0 / Used PM 2';
        pm2.Interval_Sequence__c = 3500 ;
        pm2.Asset__c = asst1.Id;
        pmList.add(pm2);
        insert pmList;
        Test.startTest();
        Integer ceilingNearestSuccess = CVA_AutoCaseCreationServiceIntervalBatch.ceilingNearest(950, 1000);
        Integer ceilingNearestException = CVA_AutoCaseCreationServiceIntervalBatch.ceilingNearest(950, null);
        CVA_AutoCaseCreationServiceIntervalBatch CV = new CVA_AutoCaseCreationServiceIntervalBatch(contractIds);
        Database.executeBatch(CV,100); 
        Test.stopTest();
        list<case> lstCase = [
            SELECT Id, Preventative_Maintenance__r.Asset__r.Contract_Number__c FROM Case 
            WHERE Type = 'Service Interval' AND CreatedDate = today
        ];
        Assert.areEqual(1,lstCase.Size() );
        Assert.areEqual(contractIds[0], lstCase[0].Preventative_Maintenance__r.Asset__r.Contract_Number__c);
        Assert.areEqual(1000, ceilingNearestSuccess);
        Assert.isNull(ceilingNearestException);
    }
    @IsTest
	static void testWithExpiringContract(){
		String noProductLinkValue = GC_CVA_Utilities.getSetting('Field', 'Connectivity Device - No Link', null);
		Test.startTest();
		List<Case> cases = [SELECT Id FROM Case WHERE Type = 'Service Interval'];
		delete cases;
		List<Asset__c> assets = [
            SELECT Id, Contract_Number__c, SerialNumber__c, Effective_Date__c, Expected_Termination_Date__c, Current_Hours__c, CVA_Years__c, CVA_Hours__c, Interval__c, CVA_Connectivity_Device__c
			FROM Asset__c WHERE Name = 'cvaIDShouldBecomeId_asst' LIMIT 1
        ];
        assets[0].Effective_Date__c = Date.today() - 700;
        assets[0].Expected_Termination_Date__c = Date.today() + 30;
        assets[0].Agreement_Type__c = 'Convenience - New';
        assets[0].Current_Hours__c = 1200;
        update assets;
        List<Asset__c> assetsToDelete = [SELECT Id FROM Asset__c WHERE Id != :assets[0].Id];
        delete assetsToDelete;
        update new Contract_c__c(Id=assets[0].Contract_Number__c, CVA_Expected_Termination_Date__c = Date.today() + 30);
        List<Preventative_Maintenance__c> pms = [
            SELECT Id, Asset__c, Interval_Sequence__c
            FROM Preventative_Maintenance__c
            WHERE Asset__c IN :assets
        ];
        Double interval = 500;
        cases.clear();
		for(Preventative_Maintenance__c pm : pms){
            pm.Interval_Sequence__c = interval;
            pm.Completed__c = 'YES';
            pm.Completion_Date__c = Date.today();
            cases.add(
                new case(
                    subject = assets[0].SerialNumber__c,
                    Type = 'Service Interval',
                    Sub_Type__c= 'New',
                    Sub_Type_1__c= String.valueOf(interval.intValue()),
                    CVA_Interval__c= 'Major Connected',
                    Status = 'Open',
                    Preventative_Maintenance__c = pm.Id
                )
            );
            interval += 500;
		}
        pms.add(
            new Preventative_Maintenance__c(
                Interval_Sequence__c = interval + 500,
                Interval_Name__c = 'New PM 0 / Used PM 2',
                Asset__c = assets[0].Id
            )
        );
        pms.add(
            new Preventative_Maintenance__c(
                Interval_Sequence__c = interval + 1000,
                Interval_Name__c = 'New PM 0 / Used PM 2',
                Asset__c = assets[0].Id
            )
        );
		upsert pms;
		insert cases;
		CVA_AutoCaseCreationServiceIntervalBatch CV = new CVA_AutoCaseCreationServiceIntervalBatch(new List<Id>{assets[0].Contract_Number__c});
        Database.executeBatch(CV,100); 
		Test.stopTest();
		list<case> lstCase = [select Id, Sub_Type_1__c, CVA_Interval__c from Case where createddate = today AND Type = 'Service Interval' ORDER BY Id];
        System.debug(JSON.serializePretty(lstCase));
        Assert.areEqual(cases.size()+1,lstCase.Size() );
		Assert.areEqual(interval+500, Double.valueOf(lstCase[cases.size()].Sub_Type_1__c));
        Assert.areEqual('Annual', lstCase[cases.size()].CVA_Interval__c);
	}
    @IsTest
    static void testScheduler(){
        test.startTest();
		CVA_AutoCaseCreationServiceIntervalBatch myClass = new CVA_AutoCaseCreationServiceIntervalBatch();
        String chron = '0 0 23 * * ?';        
        system.schedule('Test Sched', chron, myClass);
        test.stopTest();
    }
    
    @IsTest
    static void testCleanupBatch(){
        List<Case> cases = [SELECT Id FROM Case WHERE Type = 'Service Interval'];
		delete cases;
		List<Asset__c> assets = [
            SELECT Id, Contract_Number__c, SerialNumber__c, Effective_Date__c, Expected_Termination_Date__c, Current_Hours__c, CVA_Years__c, CVA_Hours__c, Interval__c, CVA_Connectivity_Device__c
			FROM Asset__c WHERE Name = 'cvaIDShouldBecomeId_asst' LIMIT 1
        ];
        List<Preventative_Maintenance__c> pms = [
            SELECT Id, Asset__c, Interval_Sequence__c
            FROM Preventative_Maintenance__c
            WHERE Asset__c IN :assets
        ];
        Double interval = 500;
        cases.clear();
		for(Preventative_Maintenance__c pm : pms){
            cases.add(
                new case(
                    RecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Customer Services').getRecordTypeId(),
                    subject = assets[0].SerialNumber__c,
                    Type = 'Service Interval',
                    Sub_Type__c= 'New',
                    Sub_Type_1__c= String.valueOf(interval.intValue()),
                    CVA_Interval__c= 'Major Connected',
                    Status = 'Open',
                    Preventative_Maintenance__c = pm.Id
                )
            );
            interval += 500;
		}
        insert cases;
        Test.startTest();
            CVA_AutoCaseCleanupBatch testBatch = new CVA_AutoCaseCleanupBatch(null);
            Database.executeBatch(testBatch);
        Test.stopTest();
        List<CaseAssets__c> ca = [SELECT Id FROM CaseAssets__c WHERE Case__c IN :cases];
        List<CaseContract__c> cc = [SELECT Id FROM CaseContract__c WHERE Case__c IN :cases];
        Assert.areEqual(cases.size(), ca.size());
        Assert.areEqual(cases.size(), cc.size());
    }
}