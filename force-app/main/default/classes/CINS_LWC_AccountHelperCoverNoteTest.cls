@IsTest
public with sharing class CINS_LWC_AccountHelperCoverNoteTest {
    private static User getRunAsUser() {
        return new User(Id = UserInfo.getUserId());
    }

	@TestSetup
	static void makeData(){
        User testUser = getRunAsUser();
		
		System.runAs(testUser) {
			//insert data into Accout object
			Account acc =new Account();
			acc.AccountNumber='280';
			acc.Name = 'CINS_LWC_AccountHelperCoverNote Test';
            acc.Cust_Type_of_Business__c = 'C';
            acc.ccan__c = '13245';
            acc.dealer_code_del__c = '00140000';
            acc.source__c = 'US';
			acc.Billing_Frequency__c = 'Monthly';
			acc.Pricing_Group__c = 'Caterpillar Inc';
			acc.Billing_Division_Code__c ='101';
			acc.Billing_Facility_Code__c ='101';
            acc.ShippingStreet = '100 Main St';
            acc.ShippingCity = 'Nashville';
            acc.ShippingState = 'TN';
            acc.ShippingPostalCode = '37203';
			insert acc;
	
		//insert data into RateBook object
		Rate_Book__c rb =new Rate_Book__c();
		rb.Calendar_Days__c = 366;
        rb.Year__c = DateTime.now().format('yyyy');
		insert rb;
	
	
		//insert data into Master Policy object
		Master_Policy__c mp =new Master_Policy__c();
		mp.Name = '2023-NON-RISK-MASTER-POLICY-TEST';
		mp.Barge_Limit__c = 50000000;
		mp.Carrier_Master_Policy__c='MASICEY0001US23';
		mp.Risk_Non_Risk__c = 'Risk';
		mp.Rate_Book__c = rb.Id;
		mp.Year__c = DateTime.now().format('yyyy');
		mp.Conveyance_Limit__c =555;
        mp.Effective_Date__c = date.newInstance(DateTime.now().year(), 12, 16);
        mp.Expiration_Date__c = date.newInstance(DateTime.now().year(), 12, 17);
        mp.Transit_Limit_per_Conveyance__c = 1000000;
        mp.Port_Accumulation__c = 2000000;
        mp.Barge_Limit__c = 300000;
        mp.Earthquake_Limit__c = 400000;
        mp.Per_conveyance_vessel_Age_25yrs__c = 500000;
        mp.Per_conveyance_for_on_deck__c = 600000;
        mp.Electrification_Products__c = 700000;
		insert mp;
	
		
		//insert data into Coverages object
		Coverage__c cov =new Coverage__c();
		cov.Name = 'Cargo Under Deck';
		cov.Coverage_Code__c ='CUND';
		insert cov;
	
		//insert data into Participant Policy object
		Participant_Policy__c pp =new Participant_Policy__c();
		pp.Covered_Party__c=acc.Id;
		pp.Policy_Type__c='Cargo Domestic Policy';
		pp.Master_Policy__c=mp.Id;
		pp.Rate_Book__c=rb.Id;
		pp.Status__c='Issued';
		pp.Reporting_and_Non_Reporting__c='Non-Reporting';
		pp.Effective_Date__c = date.newInstance(DateTime.now().year(), 12, 16);
        pp.Expiration_Date__c = date.newInstance(DateTime.now().year(), 12, 17);
		insert pp;
	
		//insert data into Participant Policy Coverages object
		Participant_Policy_Coverages__c ppc =new Participant_Policy_Coverages__c();
		ppc.Participant_Policy__c=pp.Id;
		//ppc.Incoterms__c='DAP';
		ppc.Coverage__c=cov.Id;
		insert ppc;
        // Terms
        Terms__c t = new Terms__c();
        t.Account__c = acc.Id;
        t.Name = 'Standard Terms';
        t.SD_Franchise__c = 1000;
        t.PRL_Per_Locomotive__c = 500;
        t.Year__c = DateTime.now().format('yyyy');
        insert t;
        
        // Participant Shipment - Deposit Premium
        Participant_Shipment__c ps = new Participant_Shipment__c();
        ps.Participant_Policy_Coverage__c = ppc.Id;
        ps.Coverage_Rate__c = 12.5;
        ps.Invoice_Type__c = 'Deposit Premium';
        
        // Set base fields instead of formulas
        ps.Cost__c = 1000;
        ps.Freight__c = 200;
        ps.Deposit_Calculated__c = 1500;
        
        insert ps;
        
        // Participant Shipment - Reported Premium (for coverage of alternative path)
        Participant_Shipment__c ps2 = new Participant_Shipment__c();
        ps2.Participant_Policy_Coverage__c = ppc.Id;
        ps2.Coverage_Rate__c = 15.0;
        ps2.Invoice_Type__c = 'Reported Premium';
        ps2.Cost__c = 500;
        ps2.Freight__c = 100;
        ps2.Deposit_Calculated__c = 800;
        insert ps2;

        
        // Contact for getContactNames
        Contact c = new Contact(
            LastName = 'Test Contact',
            AccountId = acc.Id,
            Role__c = 'Admin',
            Inactive__c = false
        );
		insert c;

		}
	}
	@isTest
	static void testGetAccountRelatedRecords(){
     	// Retrieve test user and account records
        User testUser = getRunAsUser();
		Account acc1 = [SELECT id,Name FROM Account WHERE Name = 'CINS_LWC_AccountHelperCoverNote Test'];

		string cargoDesc ='This is a test';
		string contactInfo ='Bob Diamler';

		StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
		mock.setStaticResource('CINS_CoverNote_MockResponse');
		mock.setStatusCode(200);
		mock.setHeader('Content-Type', 'application/soap+xml');

		Test.setMock(HttpCalloutMock.class, mock);
		
		System.runAs(testUser) {
			Test.startTest();
			CINS_CargoInsuranceFileItem result = CINS_LWC_GetAccountForCoverNotes.getAccountRelatedRecords(acc1.Id, contactInfo, cargoDesc, Date.today());
			Test.stopTest();
			List<Cargo_Insurance_File__c> ciFiles = [
				SELECT Id, Participant_Account__c, Type__c, Last_Cover_Note__c, Fiscal_Year__c, Name 
				FROM Cargo_Insurance_File__c WHERE Participant_Account__c = :acc1.Id 
			];
			Assert.areEqual(1, ciFiles.size());
			Assert.areEqual(ciFiles[0].Id, result.cargoFileID);
			List<ContentDocumentLink> cdLinks = [
				SELECT Id, LinkedEntityId, ContentDocumentId
				FROM ContentDocumentLink
				WHERE LinkedEntityId = :result.cargoFileID
			];
			Assert.areEqual(1, cdLinks.size());
		}
    }
    
    @isTest
    static void testGetContactNamesCoverage() {
    
        User testUser = getRunAsUser();
        Account acc = [SELECT Id FROM Account LIMIT 1];
    
        // Read existing Custom Metadata (allowed in tests)
        Cargo_Insurance_CMT__mdt cmdt = [
            SELECT Content__c
            FROM Cargo_Insurance_CMT__mdt
            WHERE DeveloperName = 'ContactRoles'
            LIMIT 1
        ];
    
        // Pick first role from metadata
        String role = cmdt.Content__c.split(',')[0];
    
        System.runAs(testUser) {
            // Create matching active contact
            Contact c = new Contact(
                LastName = 'CoverageUser',
                AccountId = acc.Id,
                Role__c = role,
                Inactive__c = false
            );
            insert c;
        
            Test.startTest();
            String result = CINS_LWC_GetAccountForCoverNotes.getContactNames(acc.Id);
            Test.stopTest();
        
            System.assert(result.contains('CoverageUser'));
        }
    }

    @isTest
    static void testCoverNoteUpdatePath() {
    
        User testUser = getRunAsUser();
        Account acc = [SELECT Id, Name FROM Account LIMIT 1];
    
        // Mock callout
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource('CINS_CoverNote_MockResponse');
        mock.setStatusCode(200);
        mock.setHeader('Content-Type', 'application/soap+xml');
        Test.setMock(HttpCalloutMock.class, mock);
        
        System.runAs(testUser) {
            // Pre-create Cover Notes file so else-block executes
            Cargo_Insurance_File__c existingFile = new Cargo_Insurance_File__c();
            existingFile.Participant_Account__c = acc.Id;
            existingFile.Type__c = 'Cover Notes';
            existingFile.Name = 'Old Cover Note [' + acc.Name + ']';
            insert existingFile;
        
            Test.startTest();
            CINS_LWC_GetAccountForCoverNotes.getAccountRelatedRecords(
                acc.Id,
                'Test User',
                'Test Cargo',
                Date.today()
            );
            Test.stopTest();
        
            // Verify update path executed
            Cargo_Insurance_File__c updatedFile = [
                SELECT Last_Cover_Note__c, Name 
                FROM Cargo_Insurance_File__c 
                WHERE Id = :existingFile.Id
            ];
        
            System.assertNotEquals(null, updatedFile.Last_Cover_Note__c);
            System.assert(updatedFile.Name.contains('Cover Note'));
        }
    }
    
}