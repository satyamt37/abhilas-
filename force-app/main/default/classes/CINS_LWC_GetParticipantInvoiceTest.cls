@IsTest
public with sharing class CINS_LWC_GetParticipantInvoiceTest {
    @TestSetup
	static void makeInvoiceData(){
		//insert data into Accout object
		Account acc =new Account();
		acc.AccountNumber='280';
		acc.Name = 'CINS_LWC_GetParticipantInvoiceTest Test';
		acc.Business_Partner_Type__c = 'Dealer';
        acc.GLS_Account_Code__c = 'GLS-3456';
        acc.Netting_Indicator__c = true;
		acc.Billing_Frequency__c = 'Monthly';
		acc.Pricing_Group__c = 'Caterpillar Inc';
		acc.Billing_Division_Code__c ='201';
		acc.Billing_Facility_Code__c ='201';
        acc.ShippingStreet = '2625 Patterson Street';
        acc.ShippingCity = 'Yeagertown';
        acc.ShippingState = 'PA';
        acc.ShippingPostalCode = '17099';
        acc.ShippingCountry = 'USA';
		insert acc;
        system.debug('acc'+acc);
	
		//insert data into RateBook object
		Rate_Book__c rb =new Rate_Book__c();
		rb.Calendar_Days__c = 366;
        rb.Year__c = '2023';
		insert rb;
	    system.debug('rb'+rb);

        //insert data into Rates object
        Rates__c ratesObj =new Rates__c();        
        ratesObj.Rate_Book__c =rb.Id;
        system.debug('RateBookID'+rb.Id);
        insert ratesObj;
        system.debug('ratesObj'+ratesObj);
	
		//insert data into Master Policy object
		Master_Policy__c mp =new Master_Policy__c();
		mp.Name = '2023-NON-RISK-MASTER-POLICY-TEST';
		mp.Barge_Limit__c = 50000000;
		mp.Risk_Non_Risk__c = 'Risk';
		mp.Carrier_Master_Policy__c='MASICEY0001US23';
		mp.Rate_Book__c = rb.Id;
		mp.Year__c = '2023';
		mp.Conveyance_Limit__c =555;
        mp.effective_date__c = Date.newInstance(2023, 1, 1);
        mp.Expiration_Date__c = date.newInstance(2023, 12, 17);
		insert mp;
	    system.debug('mp'+mp);
		
		//insert data into Coverages object
		Coverage__c cov =new Coverage__c();
		cov.Name = 'Cargo Under Deck';
		cov.Coverage_Code__c ='CUND';
		insert cov;
	    system.debug('cov'+cov);
        
		//insert data into Participant Policy object
		Participant_Policy__c pp =new Participant_Policy__c();
		pp.Covered_Party__c=acc.Id;
		//pp.Stage__c='In Process';
		pp.Policy_Type__c='Cargo Domestic Policy';
		pp.Master_Policy__c=mp.Id;
		pp.Rate_Book__c=rb.Id;
		pp.Reporting_and_Non_Reporting__c='Non-Reporting';
        pp.Name = 'Policy Test';
		pp.Status__c ='Issued';
        pp.effective_date__c = Date.newInstance(2023, 1, 1);
        pp.Expiration_Date__c = date.newInstance(2023, 12, 17);
		insert pp;
        system.debug('pp'+pp);
	
		//insert data into Participant Policy Coverages object
		Participant_Policy_Coverages__c ppc =new Participant_Policy_Coverages__c();
		ppc.Participant_Policy__c=pp.Id;
		//ppc.Incoterms__c='DAP';
		ppc.Coverage__c=cov.Id;
        ppc.Rates__c = ratesObj.Id;
		insert ppc;
        system.debug('ppc'+ppc);

        
        //insert data into Shipment Object
        Participant_Shipment__c ps = new Participant_Shipment__c();
        ps.Name = 'Shipment Test';
        system.debug('Name'+ps.Name);
        ps.Participant_Policy_Coverage__c = ppc.Id;
        system.debug('PPC'+ps.Participant_Policy_Coverage__c);
        ps.Incoterms__c='DAP';
        system.debug('Incoterms'+ps.Incoterms__c);
        ps.Aged_Vessel_26_29_Yrs_Old__c = 'Yes';
        system.debug('Agedvessel26_29' +ps.Aged_Vessel_26_29_Yrs_Old__c);
        ps.Aged_Vessel_30Yrs_Above_Yrs_Old__c = 'Yes';
        system.debug('Agedvessel30' +ps.Aged_Vessel_30Yrs_Above_Yrs_Old__c);
        insert ps;
        system.debug('ps'+ps);
        

        //insert data into Participant Invoice object
        Participant_Invoice__c pi = new Participant_Invoice__c();       
        pi.Due_On__c = date.parse('02/06/2023');
        pi.Responsible_Party__c = acc.Id;
        pi.Name= 'Test Invoice';
        pi.Invoice_Type__c ='Reported Premium';
        insert pi;
        system.debug('pi'+pi);

        //insert data into Participant Invoice Line Item object
        Participant_Invoice_Line_Item__c pili = new Participant_Invoice_Line_Item__c();
        pili.Participant_Invoice__c = pi.Id;
        pili.Participant_Shipment__c = ps.Id;       
        pili.Invoiced_Amount__c = 34.55;
        insert pili;
        system.debug('pili'+pili);

	}
	@isTest
	static void testGetRelatedRecords(){
     	// Retrieve account records     
		Account acc1 = [SELECT id,Name FROM Account WHERE Name = 'CINS_LWC_GetParticipantInvoiceTest Test'];
        // Retrieve Participant Invoice records 
        Participant_Invoice__c pi1 = [SELECT id,Name FROM Participant_Invoice__c WHERE Name = 'Test Invoice'];
		
        string ContactName ='Peter Griffin';

		StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
		mock.setStaticResource('CINS_Invoices_MockResponse');
		mock.setStatusCode(200);
		mock.setHeader('Content-Type', 'application/soap+xml');

		Test.setMock(HttpCalloutMock.class, mock);
		// string expectedXML ='<?xml version="1.0" encoding="UTF-8"?><CoverNote><UserInput><ContactInformation>Terri J Saephan</ContactInformation><CargoDescription>This is a long description</CargoDescription></UserInput><Account><Particiapnt>CAT Machinery</Particiapnt><DivisionCode>205</DivisionCode><FacilityCode>205</FacilityCode><ParticipantPolicies><ParticipantPolicy><PPNumber>PP-4372</PPNumber><PPYear>2022</PPYear><ParticipantPolicyCoverage><CoverageDescription>Foreign Domestic Transit</CoverageDescription></ParticipantPolicyCoverage></ParticipantPolicy></ParticipantPolicies></Account><CMT><Assurer>Starr Indemnity &amp; Liability Company </Assurer></CMT></CoverNote>';
		Test.startTest();
		CINS_CargoInsuranceFileItem result = CINS_LWC_GetParticipantInvoice.getParticipantInvoiceRelatedRecords(pi1.Id, ContactName, Date.today());
		Test.stopTest();
		List<Cargo_Insurance_File__c> ciFiles = [
			SELECT Id, Participant_Account__c, Type__c, Last_Cover_Note__c, Fiscal_Year__c, Name 
			FROM Cargo_Insurance_File__c WHERE Participant_Account__c = :acc1.Id and Type__c ='Invoices'
		];
		Assert.areEqual(1, ciFiles.size());        
		Assert.areEqual(ciFiles[0].Id, result.cargoInvoiceFileID);
		List<ContentDocumentLink> cdLinks = [
			SELECT Id, LinkedEntityId, ContentDocumentId
			FROM ContentDocumentLink
			WHERE LinkedEntityId = :result.cargoInvoiceFileID
		];
		Assert.areEqual(1, cdLinks.size());
    }
}