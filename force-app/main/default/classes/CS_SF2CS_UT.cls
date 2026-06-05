@isTest
private class CS_SF2CS_UT {
    
    static testMethod void testOcaCall() {
        CreateTestData(false);
        insert new GP_Properties__c(name = 'Portal Manager Overage ID', value__c = '00eF0000001CBsBIAW');
        
        Opportunity testOpp = [select id from Opportunity where name = 'test opp'];
        Account testAcct = [select id from Account where name = 'test account'];
        Online_Credit_Application_Owner__c testOCAO = [select id from Online_Credit_Application_Owner__c limit 1 ];
        ApexPages.StandardController ctrl = new ApexPages.Standardcontroller (testOpp);
        //CS_SF2CS_Create controller = new CS_SF2CS_Create(ctrl);
        
        CS_SF2CS_WSDL.buildTransactionResponse_element response = new CS_SF2CS_WSDL.buildTransactionResponse_element();
        response.sfdcOpportunityId = testOpp.Id;
        response.csTrxNumber = '9876543';
        response.csCustomerNumber = '123456';
        response.csTrxStatus = 'success';
        response.sfdcAccountId = testAcct.Id;//#Teja#
        response.csPartyId = '123456';//#Teja#
        response.relParties = new CS_SF2CS_WSDL.relParties();
        response.relParties.relPartyInfo = new list<CS_SF2CS_WSDL.relPartyInfo>();
        
        CS_SF2CS_WSDL.relPartyInfo relParty = new CS_SF2CS_WSDL.relPartyInfo();
        relParty.sfdcAccountId = testAcct.Id;
        relParty.csPartyId = '123456';
        relParty.oebsPartyId = 'OU_1234';
        response.relParties.relPartyInfo.add(relParty);
        system.debug('mock response party info = ' + response.relParties.relPartyInfo);
        response.responseStatus = new CS_SF2CS_WSDL.responseStatus();
        response.responseStatus.severity = 'SUCCESS';
        response.responseStatus.message = 'success';
        
        Test.setMock(WebServiceMock.class, new CS_SF2CS_WebserviceMock());
        
        Test.startTest();
        String result = CS_SF2CS_Create.SFtoCSOpp(testOpp.Id, 'OCA', '');
        system.debug('test result string is ' + result);
        result = CS_SF2CS_Create.processResponse (testAcct, testOpp, response);
        
        
        Test.StopTest();
        
        system.assertEquals(result, system.label.CS_Opp_Update_Success);
        Account updatedAcct = [select id, CS_CustomerNo__c, Registry_ID__c from Account where id =: testAcct.Id];
        //system.assertEquals(updatedAcct.CS_CustomerNo__c, '123456');
        //system.assertEquals(updatedAcct.Registry_ID__c, 'OU_1234');
        Opportunity updatedOpp = [select id, CS_Transaction_ID__c, Origination_System__c, Transaction_Status__c from Opportunity where id =: testOpp.id];
        system.assertEquals(updatedOpp.Origination_System__c, 'Capitalstream');
        system.assertEquals(updatedOpp.CS_Transaction_ID__c, '9876543');
        system.assertEquals(updatedOpp.Transaction_Status__c, 'success');
    }
    
    static testMethod void testSoleTraderCall() {
        CreateTestData(true);
        insert new GP_Properties__c(name = 'Portal Manager Overage ID', value__c = '00eF0000001CBsBIAW');
        
        Opportunity testOpp = [select id from Opportunity where name = 'test opp'];
        Account testAcct = [select id,Account_Country__c from Account where name = 'test account'];
        testAcct.Customer_Classification__c = 'INDIVIDUAL';
        update testAcct;
        ApexPages.StandardController ctrl = new ApexPages.Standardcontroller (testOpp);
        //CS_SF2CS_Create controller = new CS_SF2CS_Create(ctrl);
        
        CS_SF2CS_WSDL.buildTransactionResponse_element response = new CS_SF2CS_WSDL.buildTransactionResponse_element();
        response.sfdcOpportunityId = testOpp.Id;
        response.csTrxNumber = '9876543';
        response.csCustomerNumber = '123456';
        response.csTrxStatus = 'success';
        response.sfdcAccountId = testAcct.Id;//#Teja#
        response.csPartyId = '123456';//#Teja#
        response.relParties = new CS_SF2CS_WSDL.relParties();
        response.relParties.relPartyInfo = new list<CS_SF2CS_WSDL.relPartyInfo>();
        CS_SF2CS_WSDL.relPartyInfo relParty = new CS_SF2CS_WSDL.relPartyInfo();
        relParty.sfdcAccountId = testAcct.Id;
        relParty.csPartyId = '123456';
        relParty.oebsPartyId = 'OU_1234';
        response.relParties.relPartyInfo.add(relParty);
        system.debug('mock response party info = ' + response.relParties.relPartyInfo);
        response.responseStatus = new CS_SF2CS_WSDL.responseStatus();
        response.responseStatus.severity = 'SUCCESS';
        response.responseStatus.message = 'success';
        
        Test.setMock(WebServiceMock.class, new CS_SF2CS_WebserviceMock());
        
        Test.startTest();
        String result = CS_SF2CS_Create.SFtoCSOpp(testOpp.Id, 'OCA', '');
        system.debug('test result string is ' + result);
        result = CS_SF2CS_Create.processResponse (testAcct, testOpp, response);
        
        
        Test.StopTest();
        
        system.assertEquals(result, system.label.CS_Opp_Update_Success);
        Account updatedAcct = [select id, CS_CustomerNo__c, Registry_ID__c from Account where id =: testAcct.Id];
        //system.assertEquals(updatedAcct.CS_CustomerNo__c, '123456');
        //system.assertEquals(updatedAcct.Registry_ID__c, 'OU_1234');
        Opportunity updatedOpp = [select id, CS_Transaction_ID__c, Origination_System__c, Transaction_Status__c from Opportunity where id =: testOpp.id];
        system.assertEquals(updatedOpp.Origination_System__c, 'Capitalstream');
        system.assertEquals(updatedOpp.CS_Transaction_ID__c, '9876543');
        system.assertEquals(updatedOpp.Transaction_Status__c, 'success');
    }
    
    static testMethod void testOtqCall() {
        CreateQQTestData(false);
        Opportunity testOpp = [select id from Opportunity where name = 'test opp1'];
        Account testAcct = [select id,Account_Country__c from Account where name = 'test account1'];
        ApexPages.StandardController ctrl = new ApexPages.Standardcontroller (testOpp);
        //CS_SF2CS_Create controller = new CS_SF2CS_Create(ctrl);
        //IST__SuperTRUMP_Pricing_Quote__c testQuote = [select id from IST__SuperTRUMP_Pricing_Quote__c where Opportunity__c =: testOpp.Id limit 1];
        String opportunityField = Schema.getGlobalDescribe()
            .get('IST__SuperTRUMP_Pricing_Quote__c')
            .getDescribe()
            .fields.getMap()
            .containsKey('IST__Opportunity__c') 
            ? 'IST__Opportunity__c' 
            : 'Opportunity__c';
        
        String query = 'SELECT Id FROM IST__SuperTRUMP_Pricing_Quote__c WHERE ' + opportunityField + ' = \'' + String.valueOf(testOpp.Id) + '\' LIMIT 1';
        IST__SuperTRUMP_Pricing_Quote__c testQuote = (IST__SuperTRUMP_Pricing_Quote__c) Database.query(query);


        // Online_Credit_Application__c ocaData = [select id from Online_Credit_Application__c where Opportunity__c =: testOpp.Id limit 1];
        CS_SF2CS_WSDL.buildTransactionResponse_element response = new CS_SF2CS_WSDL.buildTransactionResponse_element();
        response.sfdcOpportunityId = testOpp.Id;
        response.csTrxNumber = '9876543';
        response.csCustomerNumber = '123456';
        response.csTrxStatus = 'success';
        response.sfdcAccountId = testAcct.Id;//#Teja#
        response.csPartyId = '123456';//#Teja#
        response.relParties = new CS_SF2CS_WSDL.relParties();
        response.relParties.relPartyInfo = new list<CS_SF2CS_WSDL.relPartyInfo>();
        CS_SF2CS_WSDL.relPartyInfo relParty = new CS_SF2CS_WSDL.relPartyInfo();
        relParty.sfdcAccountId = testAcct.Id;
        relParty.csPartyId = '123456';
        relParty.oebsPartyId = 'OU_1234';
        response.relParties.relPartyInfo.add(relParty);
        system.debug('mock response party info = ' + response.relParties.relPartyInfo);
        response.responseStatus = new CS_SF2CS_WSDL.responseStatus();
        response.responseStatus.severity = 'SUCCESS';
        response.responseStatus.message = 'success';
        
        Test.setMock(WebServiceMock.class, new CS_SF2CS_WebserviceMock());
        
        Test.startTest();
        String result = CS_SF2CS_Create.SFtoCSOppQQ(testOpp.Id, 'SFDC_OTQ', testQuote.Id);
        //CS_SF2CS_Create.getQuote(testQuote.Id);
        //CS_SF2CS_Create.getOcaBanks(ocaData.Id);
        system.debug('test result string is ' + result);
        result = CS_SF2CS_Create.processResponse (testAcct, testOpp, response);
        CS_SF2CS_Create.createErrorCase (testAcct, testOpp, new Online_Credit_Application__c(), 'TEST ERR');
        
        Test.StopTest();
        
        system.assertEquals(result, system.label.CS_Opp_Update_Success);
        Account updatedAcct = [select id, CS_CustomerNo__c, Registry_ID__c from Account where id =: testAcct.Id];
        //system.assertEquals(updatedAcct.CS_CustomerNo__c, '123456');
        //system.assertEquals(updatedAcct.Registry_ID__c, 'OU_1234');
        Opportunity updatedOpp = [select id, CS_Transaction_ID__c, Origination_System__c, Transaction_Status__c from Opportunity where id =: testOpp.id];
        system.assertEquals(updatedOpp.Origination_System__c, 'Capitalstream');
        system.assertEquals(updatedOpp.CS_Transaction_ID__c, '9876543');
        system.assertEquals(updatedOpp.Transaction_Status__c, 'success');
    }
    
    
    static testMethod void testOtqCallInternal() {
        User u = GC_TestUtil.createOEBSUser('mqaInternal');
        
        PermissionSet ps = [
            SELECT Id FROM PermissionSet
            WHERE Name = 'Financial_Quote_Super_User_Permission' LIMIT 1
        ];
        createRelationship( u.Id,ps.Id);
        
        Test.startTest();
        System.runAs(u){
            
            
            CreateQQTestData(false);
            Opportunity testOpp = [select id from Opportunity where name = 'test opp1'];
            Account testAcct = [select id from Account where name = 'test account1'];
            ApexPages.StandardController ctrl = new ApexPages.Standardcontroller (testOpp);
            //CS_SF2CS_Create controller = new CS_SF2CS_Create(ctrl);
            //IST__SuperTRUMP_Pricing_Quote__c testQuote = [select id from IST__SuperTRUMP_Pricing_Quote__c where Opportunity__c =: testOpp.Id limit 1];
            String opportunityField = Schema.getGlobalDescribe()
                .get('IST__SuperTRUMP_Pricing_Quote__c')
                .getDescribe()
                .fields.getMap()
                .containsKey('IST__Opportunity__c') 
                ? 'IST__Opportunity__c' 
                : 'Opportunity__c';
            
            String query = 'SELECT Id FROM IST__SuperTRUMP_Pricing_Quote__c WHERE ' + opportunityField + ' = \'' + String.valueOf(testOpp.Id) + '\' LIMIT 1';
            IST__SuperTRUMP_Pricing_Quote__c testQuote = (IST__SuperTRUMP_Pricing_Quote__c) Database.query(query);

            
            //Online_Credit_Application__c ocaData = [select id from Online_Credit_Application__c where Opportunity__c =: testOpp.Id limit 1];
            CS_SF2CS_WSDL.buildTransactionResponse_element response = new CS_SF2CS_WSDL.buildTransactionResponse_element();
            response.sfdcOpportunityId = testOpp.Id;
            response.csTrxNumber = '9876543';
            response.csCustomerNumber = '123456';
            response.csTrxStatus = 'success';
            response.sfdcAccountId = testAcct.Id;//#Teja#
            response.csPartyId = '123456';//#Teja#
            response.relParties = new CS_SF2CS_WSDL.relParties();
            response.relParties.relPartyInfo = new list<CS_SF2CS_WSDL.relPartyInfo>();
            CS_SF2CS_WSDL.relPartyInfo relParty = new CS_SF2CS_WSDL.relPartyInfo();
            relParty.sfdcAccountId = testAcct.Id;
            relParty.csPartyId = '123456';
            relParty.oebsPartyId = 'OU_1234';
            response.relParties.relPartyInfo.add(relParty);
            system.debug('mock response party info = ' + response.relParties.relPartyInfo);
            response.responseStatus = new CS_SF2CS_WSDL.responseStatus();
            response.responseStatus.severity = 'SUCCESS';
            response.responseStatus.message = 'success';
            
            Test.setMock(WebServiceMock.class, new CS_SF2CS_WebserviceMock());
            Account dealerAccount = GC_TestUtil.createDealerAccount('Dealer');
            
            String result = '';
            
            result = CS_SF2CS_Create.SFtoCSOppQQ(testOpp.Id, 'SFDC_OTQ', testQuote.Id);
            system.debug('test result string is ' + result);
            result = CS_SF2CS_Create.processResponse (testAcct, testOpp, response);
            system.assertEquals(result, system.label.CS_Opp_Update_Success);
            Account updatedAcct = [select id, CS_CustomerNo__c, Registry_ID__c from Account where id =: testAcct.Id];
            //system.assertEquals(updatedAcct.CS_CustomerNo__c, '123456');
            //system.assertEquals(updatedAcct.Registry_ID__c, 'OU_1234');
            Opportunity updatedOpp = [select id, CS_Transaction_ID__c, Origination_System__c, Transaction_Status__c from Opportunity where id =: testOpp.id];
            system.assertEquals(updatedOpp.Origination_System__c, 'Capitalstream');
            system.assertEquals(updatedOpp.CS_Transaction_ID__c, '9876543');
        }
        
        Test.StopTest();
        
        
    }
    
    @future
    private static void createRelationship(Id vendorUserId, Id prepaidCreditMaster){
        PermissionSetAssignment vendorUserPermission = new PermissionSetAssignment(
            AssigneeId = vendorUserId,
            PermissionSetId = prepaidCreditMaster
        );
        
        insert vendorUserPermission;
    }
    
    
    static testMethod void testOtqCallDealer() {
        
        Account testAccount = GC_TestUtil.createDealerAccount('XX Test Account');
        User u = GC_TestUtil.createUSDealerUser(testAccount);
        PermissionSet ps = [
            SELECT Id FROM PermissionSet
            WHERE Name = 'Dealer_Financial_Quote_Standard_Portal_User_Permission' LIMIT 1
        ];
        createRelationship( u.Id,ps.Id);
        
        Test.startTest();        
        System.runAs(u) {
            
            CreateQQTestData(false);
            Opportunity testOpp = [select id from Opportunity where name = 'test opp1'];
            Account testAcct = [select id from Account where name = 'test account1'];
            ApexPages.StandardController ctrl = new ApexPages.Standardcontroller (testOpp);
            //CS_SF2CS_Create controller = new CS_SF2CS_Create(ctrl);
            //IST__SuperTRUMP_Pricing_Quote__c testQuote = [select id from IST__SuperTRUMP_Pricing_Quote__c where Opportunity__c =: testOpp.Id limit 1];
            String opportunityField = Schema.getGlobalDescribe()
                .get('IST__SuperTRUMP_Pricing_Quote__c')
                .getDescribe()
                .fields.getMap()
                .containsKey('IST__Opportunity__c') 
                ? 'IST__Opportunity__c' 
                : 'Opportunity__c';
            
            String query = 'SELECT Id FROM IST__SuperTRUMP_Pricing_Quote__c WHERE ' + opportunityField + ' = \'' + String.valueOf(testOpp.Id) + '\' LIMIT 1';
            IST__SuperTRUMP_Pricing_Quote__c testQuote = (IST__SuperTRUMP_Pricing_Quote__c) Database.query(query);

            
            // Online_Credit_Application__c ocaData = [select id from Online_Credit_Application__c where Opportunity__c =: testOpp.Id limit 1];
            CS_SF2CS_WSDL.buildTransactionResponse_element response = new CS_SF2CS_WSDL.buildTransactionResponse_element();
            response.sfdcOpportunityId = testOpp.Id;
            response.csTrxNumber = '9876543';
            response.csCustomerNumber = '123456';
            response.csTrxStatus = 'success';
            response.sfdcAccountId = testAcct.Id;//#Teja#
            response.csPartyId = '123456';//#Teja#
            response.relParties = new CS_SF2CS_WSDL.relParties();
            response.relParties.relPartyInfo = new list<CS_SF2CS_WSDL.relPartyInfo>();
            CS_SF2CS_WSDL.relPartyInfo relParty = new CS_SF2CS_WSDL.relPartyInfo();
            relParty.sfdcAccountId = testAcct.Id;
            relParty.csPartyId = '123456';
            relParty.oebsPartyId = 'OU_1234';
            response.relParties.relPartyInfo.add(relParty);
            system.debug('mock response party info = ' + response.relParties.relPartyInfo);
            response.responseStatus = new CS_SF2CS_WSDL.responseStatus();
            response.responseStatus.severity = 'SUCCESS';
            response.responseStatus.message = 'success';
            
            Test.setMock(WebServiceMock.class, new CS_SF2CS_WebserviceMock());
            Account dealerAccount = GC_TestUtil.createDealerAccount('Dealer');
            String result = '';
            CS_Setting__mdt theRecord = new CS_Setting__mdt();
            theRecord.DeveloperName = 'Individual_Codes';
            theRecord.value__c = 'test;test';
            
            
            
            result = CS_SF2CS_Create.SFtoCSOppQQ(testOpp.Id, 'SFDC_OTQ', testQuote.Id);
            system.debug('test result string is ' + result);
            result = CS_SF2CS_Create.processResponse (testAcct, testOpp, response);
            
            
            
            
            system.assertEquals(result, system.label.CS_Opp_Update_Success);
            Account updatedAcct = [select id, CS_CustomerNo__c, Registry_ID__c from Account where id =: testAcct.Id];
            //system.assertEquals(updatedAcct.CS_CustomerNo__c, '123456');
            //system.assertEquals(updatedAcct.Registry_ID__c, 'OU_1234');
            Opportunity updatedOpp = [select id, CS_Transaction_ID__c, Origination_System__c, Transaction_Status__c from Opportunity where id =: testOpp.id];
            system.assertEquals(updatedOpp.Origination_System__c, 'CS');
            system.assertEquals(updatedOpp.CS_Transaction_ID__c, '9876543');
            // system.assertEquals(updatedOpp.Transaction_Status__c, 'success');
        }
        Test.StopTest();
    }
    
    static void CreateTestData(boolean isSoleTrader) {
        RecordType prospectRecordType = [select Id from RecordType where Name = 'Prospect Account Type'];
        RecordType dealerRecordType = [select Id from RecordType where Name = 'Unison Dealer Account Type'];
        Account acct = new account(Name = 'test account', Account_country__c = 'US', BillingStreet = 'test', BillingCity = 'test', 
                                   BillingState = 'test', BillingPostalCode = 'test', BillingCountry = 'US', recordtypeId = prospectRecordType.Id,
                                   Source__c = 'test', Industry = 'test', Customer_Contact_Name__c = 'test', Customer_Classification__c = 'test',
                                   CurrencyIsoCode = 'USD', business_type__c = 'Sole Proprietor', ShippingStreet = 'test', ShippingCity = 'test',
                                   ShippingState = 'test', ShippingPostalCode = 'test', ShippingCountry = 'test');
        if (isSoleTrader){
            acct.Customer_Classification__c = 'INDIVIDUAL';
        }
        insert acct;
        Account dealer = new Account(Name = 'test Dealer', RecordTypeId = dealerRecordType.Id);
        insert dealer;
        Opportunity opp = new Opportunity(Name = 'test opp', AccountId = acct.Id, NextStep = 'next', currencyISOcode = 'USD', closeDate = system.today(), Dealer__c = dealer.Id,
                                          AccountCountry__c = 'test', Term_in_Months__c = 10, Origination_System__c = 'CS', Transaction_Status__c = 'test', StageName = 'test');
        insert opp;
        list<Contact> ownerList = new list<Contact>();
        integer maxOwner = 5;
        if (isSoleTrader){
            maxOwner = 1;
        }
        for (Integer i = 0; i < maxOwner; i++){
            Contact owner = new Contact(FirstName = 'test' + String.valueOf(i), LastName = 'test' + String.valueOf(i), MailingStreet = 'test' + String.valueOf(i), MailingCity = 'test' + String.valueOf(i), 
                                        MailingState = 'test' + String.valueOf(i), MailingPostalCode = 'test' + String.valueOf(i), MailingCountry = 'test' + String.valueOf(i), 
                                        email = 'test' + String.valueOf(i) + '@test.com', Phone = 'test' + String.valueOf(i), 
                                        Years_As_Owner__c = 1);
            if (i == 1){
                owner.AccountId = acct.Id;
            }
            ownerList.add(owner);
        }
        insert ownerList;
        Product2 newProduct = new Product2 (name = 'test',
                                            VMT_Asset_Id__c = '12345',
                                            isActive = true);
        Pricebook2 newPB2 = new Pricebook2(Id = Test.getStandardPricebookId(),IsActive = true);
        update newPB2;
        insert newProduct;
        
        pricebookentry pbe = [select id from pricebookentry where Product2Id =: newProduct.id and currencyISOcode = 'USD' limit 1];
        
        Product2 insertedProduct = [select id from Product2 where name = 'test'];
        
        TA_Country__c cntryFr = new TA_Country__c();
        cntryFr.Name='FRANCE';
        cntryFr.Country_Code__c='FR';
        cntryFr.Geo_Region__c='North America';
        cntryFr.MQA_Accelerated_Down_Payment_Products__c ='Loan';
        insert cntryFr;
        
        TA_MerchandiseProgram__c mp = new TA_MerchandiseProgram__c();
        mp.GCS_Program_Code__c = 'test';
        mp.VariancePercent__c = 10;
        mp.VarianceAmount__c = 100;
        mp.Country__c = cntryFr.id;
        
        insert mp;
        
        OpportunityLineItem testOppProd = new OpportunityLineItem (OpportunityId = opp.Id);
        testOppProd.PricebookEntryId = pbe.Id;
        testOppProd.Product2Id = insertedProduct.Id;
        testOppProd.Quantity = 2;
        testOppProd.UnitPrice = 300;
        testOppProd.OpportunityId = opp.Id;
        testOppProd.Merchandise_Program1__c = mp.Id;
        
        insert testOppProd;
        
        Online_Credit_Application__c oca = new Online_Credit_Application__c();
        oca.Account__c = acct.Id;
        oca.ACN__c = '1234';
        oca.Bankruptcy_Description__c  = '1234';
        oca.Credit_Amount__c  = 1234;
        oca.Federal_Tax_ID_Number__c = '1234';
        oca.Opportunity__c = opp.Id;
        oca.Business_Contact__c = ownerList[0].id;
        oca.Prior_Bankruptcy__c = '1234';
        oca.Sales_Tax_Exempt__c = false;
        oca.Status__c = 'In Progress';
        oca.Type_of_Equipment__c = '1234';
        oca.Are_you_oca_owner__c = true;
        insert oca;
        
        list<Online_Credit_Application_Bank_Reference__c> testRefList = new list<Online_Credit_Application_Bank_Reference__c>();
        for (integer i = 0; i < 2; i++){
            Online_Credit_Application_Bank_Reference__c testRef = new Online_Credit_Application_Bank_Reference__c();
            testRef.Account_Number__c = '1234';
            testRef.Average_Balance__c = '1234';
            testRef.Contact_First_Name__c = 'Test';
            testRef.Contact_Last_Name__c = 'test';
            testRef.Contact_Number__c = '1234';
            testRef.Bank_Name__c = 'test' + integer.valueof(i);
            testRef.Online_Credit_Application__c = oca.id;
            testRefList.add(testRef);           
        }
        insert testRefList;
        
        list<Online_Credit_Application_Owner__c> testOwnerList = new list<Online_Credit_Application_Owner__c>();
        for (integer i = 0; i < maxOwner; i++){
            Online_Credit_Application_Owner__c testOwner = new Online_Credit_Application_Owner__c();
            testOwner.Contact__c = ownerList[i].id;
            testOwner.of_Ownership__c = '1234';
            testOwner.Annual_Income__c = '1234';
            testOwner.Date_of_Birth__c = '1234';
            testOwner.Drivers_Licence_Number__c = '1234';
            testOwner.Drivers_License_Country__c = 'test';
            testOwner.Drivers_License_State__c = '1234';
            testOwner.Net_Worth__c = '1234';
            testOwner.Signed__c = true;
            testOwner.Social_Security_Number__c = '1234';
            testOwner.Total_Net_Personal_Assets__c = '1234';
            testOwner.Total_Net_Personal_Liabilities__c = '1234';
            testOwner.Online_Credit_Application__c = oca.id;
            testOwnerList.add(testOwner);   
        }
        insert testOwnerList;
        
        /*
oca.Bank_Reference_1_Account_Number__c = '1234';
oca.Bank_Reference_1_Average_Balance__c = '1234';
oca.Bank_Reference_1_Contact_Name__c = 'Test';
oca.Bank_Reference_1_Contact_Last_Name__c = 'test';
oca.Bank_Reference_1_Contact_Number__c = '1234';
oca.Bank_Reference_1_Name__c = 'test';
oca.Bank_Reference_2_Account_Number__c = '1234';
oca.Bank_Reference_2_Average_Balance__c = '1234';
oca.Bank_Reference_2_Contact_Name__c = 'test';
oca.Bank_Reference_2_Contact_Last_Name__c = 'test';
oca.Bank_Reference_2_Contact_Number__c = '1234';
oca.Bank_Reference_2_Name__c  = 'test';

oca.Owner_1__c = ownerList[0].id;
oca.Owner_1_of_Ownership__c = '1234';
oca.Owner_1_Annual_Income__c = '1234';
oca.Owner_1_Date_of_Birth__c = '1234';
oca.Owner_1_Drivers_Licence_Number__c = '1234';
oca.Owner_1_Drivers_License_Country__c = 'test';
oca.Owner_1_Drivers_License_State__c = '1234';
oca.Owner_1_Net_Worth__c = '1234';
oca.Owner_1_Signed__c = true;
oca.Owner_1_Social_Security_Number__c = '1234';
oca.Owner_1_Total_Net_Personal_Assets__c = '1234';
oca.Owner_1_Total_Net_Personal_Liabilities__c = '1234';
oca.Owner_2__c = ownerlist[1].id;
oca.Owner_2_of_Ownership__c = '1234';
oca.Owner_2_Annual_Income__c = '1234';
oca.Owner_2_Date_of_Birth__c = '1234';
oca.Owner_2_Drivers_Licence_Number__c = '1234';
oca.Owner_2_Drivers_License_Country__c = '1234';
oca.Owner_2_Drivers_License_State__c = '1234';
oca.Owner_2_Net_Worth__c = '1234';
oca.Owner_2_Signed__c = false;
oca.Owner_2_Social_Security_Number__c = '1234';
oca.Owner_2_Total_Net_Personal_Assets__c = '1234';
oca.Owner_2_Total_Net_Personal_Liabilities__c = '1234';
oca.Owner_3__c = ownerlist[2].id;
oca.Owner_3_of_Ownership__c = '1234';
oca.Owner_3_Annual_Income__c = '1234';
oca.Owner_3_Date_of_Birth__c = '1234';
oca.Owner_3_Drivers_Licence_Number__c = '1234';
oca.Owner_3_Drivers_License_Country__c = '1234';
oca.Owner_3_Drivers_License_State__c = '1234';
oca.Owner_3_Net_Worth__c = '1234';
oca.Owner_3_Signed__c = false;
oca.Owner_3_Social_Security_Number__c = '1234';
oca.Owner_3_Total_Net_Personal_Assets__c = '1234';
oca.Owner_3_Total_Net_Personal_Liabilities__c = '1234';
oca.Owner_4__c = ownerlist[3].id;
oca.Owner_4_of_Ownership__c = '1234';
oca.Owner_4_Annual_Income__c = '1234';
oca.Owner_4_Date_of_Birth__c = '1234';
oca.Owner_4_Drivers_Licence_Number__c = '1234';
oca.Owner_4_Drivers_License_Country__c = '1234';
oca.Owner_4_Drivers_License_State__c = '1234';
oca.Owner_4_Net_Worth__c = '1234';
oca.Owner_4_Signed__c = false;
oca.Owner_4_Social_Security_Number__c = '1234';
oca.Owner_4_Total_Net_Personal_Assets__c  = '1234';
oca.Owner_4_Total_Net_Personal_Liabilities__c = '1234';*/
        
        
        IST__SuperTRUMP_Pricing_Quote__c quote = new IST__SuperTRUMP_Pricing_Quote__c();
        //dynamically detect field name 
        String opportunityField = Schema.getGlobalDescribe()
            .get('IST__SuperTRUMP_Pricing_Quote__c')
            .getDescribe()
            .fields.getMap()
            .containsKey('IST__Opportunity__c') 
            ? 'IST__Opportunity__c' 
            : 'Opportunity__c';
        
        quote.put(opportunityField, opp.Id);
        quote.IST__FinanceType__c = 'Loan';
        quote.IST__Term__c = 24;
        
        insert quote;
        
    }
    
    
    static void CreateQQTestData(boolean isSoleTrader) {
        RecordType prospectRecordType = [select Id from RecordType where Name = 'Prospect Account Type'];
        RecordType dealerRecordType = [select Id from RecordType where Name = 'Unison Dealer Account Type'];
        Account acct = new account(Name = 'test account1', Account_country__c = 'US', BillingStreet = 'test', BillingCity = 'test', 
                                   BillingState = 'test', BillingPostalCode = 'test', BillingCountry = 'US', recordtypeId = prospectRecordType.Id,
                                   Source__c = 'test', Industry = 'test', Customer_Contact_Name__c = 'test', Customer_Classification__c = 'test',
                                   CurrencyIsoCode = 'USD', business_type__c = 'Sole Proprietor', ShippingStreet = 'test', ShippingCity = 'test',
                                   ShippingState = 'test', ShippingPostalCode = 'test', ShippingCountry = 'test' );
        if (isSoleTrader){
            acct.Customer_Classification__c = 'INDIVIDUAL';
        }
        insert acct;
        Account dealer = new Account(Name = 'test Dealer', RecordTypeId = dealerRecordType.Id);
        insert dealer;
        Opportunity opp = new Opportunity(Name = 'test opp1', AccountId = acct.Id, NextStep = 'next', currencyISOcode = 'USD', closeDate = system.today(), Dealer__c = dealer.Id,
                                          AccountCountry__c = 'test', Term_in_Months__c = 10, Origination_System__c = 'CS', Transaction_Status__c = 'test', StageName = 'test');
        insert opp;
        list<Contact> ownerList = new list<Contact>();
        integer maxOwner = 5;
        if (isSoleTrader){
            maxOwner = 1;
        }
        for (Integer i = 0; i < maxOwner; i++){
            Contact owner = new Contact(FirstName = 'test' + String.valueOf(i), LastName = 'test' + String.valueOf(i), MailingStreet = 'test' + String.valueOf(i), MailingCity = 'test' + String.valueOf(i), 
                                        MailingState = 'test' + String.valueOf(i), MailingPostalCode = 'test' + String.valueOf(i), MailingCountry = 'test' + String.valueOf(i), 
                                        email = 'test' + String.valueOf(i) + '@test.com', Phone = 'test' + String.valueOf(i), 
                                        Years_As_Owner__c = 1);
            if (i == 1){
                owner.AccountId = acct.Id;
            }
            ownerList.add(owner);
        }
        insert ownerList;
        Product2 newProduct = new Product2 (name = 'test',
                                            VMT_Asset_Id__c = '12345',
                                            isActive = true);
        Pricebook2 newPB2 = new Pricebook2(Id = Test.getStandardPricebookId(),IsActive = true);
        update newPB2;
        insert newProduct;
        
        pricebookentry pbe = [select id from pricebookentry where Product2Id =: newProduct.id and currencyISOcode = 'USD' limit 1];
        Product2 insertedProduct = [select id from Product2 where name = 'test'];
        
        TA_Country__c cntryFr = new TA_Country__c();
        cntryFr.Name='FRANCE';
        cntryFr.Country_Code__c='FR';
        cntryFr.Geo_Region__c='North America';
        cntryFr.MQA_Accelerated_Down_Payment_Products__c ='Loan';
        insert cntryFr;
        
        TA_MerchandiseProgram__c mp = new TA_MerchandiseProgram__c();
        mp.GCS_Program_Code__c = 'test';
        mp.VariancePercent__c = 10;
        mp.VarianceAmount__c = 100;
        mp.Country__c = cntryFr.id;
        
        insert mp;
        
        OpportunityLineItem testOppProd = new OpportunityLineItem (OpportunityId = opp.Id);
        testOppProd.PricebookEntryId = pbe.Id;
        testOppProd.Product2Id = insertedProduct.Id;
        testOppProd.Quantity = 2;
        testOppProd.UnitPrice = 300;
        testOppProd.OpportunityId = opp.Id;
        testOppProd.Merchandise_Program1__c = mp.Id;
        
        insert testOppProd;
        
        IST__SuperTRUMP_Pricing_Quote__c quote = new IST__SuperTRUMP_Pricing_Quote__c();
        //dynamically detect field name 
        String opportunityField = Schema.getGlobalDescribe()
            .get('IST__SuperTRUMP_Pricing_Quote__c')
            .getDescribe()
            .fields.getMap()
            .containsKey('IST__Opportunity__c') 
            ? 'IST__Opportunity__c' 
            : 'Opportunity__c';
        
        quote.put(opportunityField, opp.Id);
        quote.IST__FinanceType__c = 'Loan';
        quote.IST__Term__c = 24;
        
        insert quote;        
        
    }
}