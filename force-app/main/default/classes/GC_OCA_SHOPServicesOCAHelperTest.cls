/*
*********************************************************
Apex Class Name    : GC_OCA_SHOPServicesOCAHelperTest
Created Date       : August 18, 2025
@description       : Test class for GC_OCA_SHOPServicesOCAHelper
@author            : Karl Houseknecht
Modification Log:
Ver   Date         Author                   Modification
1.0   08-18-2025   Karl Houseknecht         Initial Version
2.0   04-09-2026   Karl Houseknecht         Performance optimizations - reduced query count
*********************************************************
*/
@isTest
private class GC_OCA_SHOPServicesOCAHelperTest {

    @isTest
    static void testCreateOCA() {
        //create account, contact, user, and opportunity
        
        user integrationUser = GC_OCA_SHOPServicesTestData.createIntegrationRunAsUser();
        string emailAddress = GC_OCA_SHOPServicesTestData.generateRandomEmail();
        GC_OCA_SHOPServices.CreateOcaRequestBody request = GC_OCA_SHOPServicesTestData.createDefaulRequestBody('TD00',emailAddress,emailAddress);
        
        
        system.runas(integrationUser){
            TA_Country__c country = GC_OCA_SHOPServicesTestData.createTestCountryRecord(request);
            Account dealer = GC_OCA_SHOPServicesTestData.createDealerAccount('TD00');
            List<PricebookEntry> entries = GC_OCA_SHOPServicesTestData.createPricebookEntries(request);
            GC_OCA_SHOPServicesUserHelper.CreateSHOPUserResponse userResponse = GC_OCA_SHOPServicesUserHelper.createSHOPUser(request);
            Opportunity opp = GC_OCA_SHOPServicesOrderHelper.createOrder(request, userResponse);
            Id quoteId = GC_OCA_SHOPServicesQuoteHelper.createQuote(request, opp.Id, userResponse);

            test.startTest();

            Id ocaId = GC_OCA_SHOPServicesOCAHelper.createOCA(userResponse, opp);

            test.stopTest();

            //assertions
            Online_Credit_Application__c oca = [select id, 
                                               Dual_Design_OCA__c,
                                               Business_Contact__c,
                                               OCA_Locale__c,
                                               recordtypeId,
                                               Last_Saved_Step__c,
                                               Account__c,
                                               Existing_Account__c,
                                               Retail_Account__c,
                                               opportunity__c,
                                               cart_id__c,
                                               dealer_name__c,
                                               currencyisocode,
                                               ownerid,
                                               Used_or_New__c,
                                               status__c
                                               from Online_Credit_Application__c
                                               where id = :ocaId LIMIT 1];

			Contact contact = [select id, Portal_Locale__c from contact where id = :userResponse.contact.id LIMIT 1];
            opp = [select id, shop_order_number__c from opportunity where id = :opp.id LIMIT 1];
            Account account = [select id, currencyisocode from account where id = :userResponse.account.id LIMIT 1];
            
            system.assertEquals(true, oca.Dual_Design_OCA__c, 'oca.Dual_Design_OCA__c should = true'); 
            system.assertEquals(userResponse.contact.Id, oca.Business_Contact__c, 'The oca.Business_Contact__c should = user.contactId');
            system.assertEquals(contact.Portal_Locale__c, oca.OCA_Locale__c ,'The oca locale should = the contact portal locale');
            system.assertEquals(Schema.SObjectType.Online_Credit_Application__c.getRecordTypeInfosByDeveloperName().get('OCA_Retail_Record_Type').getRecordTypeId(), oca.recordtypeId, 'OCA recordtype should be retail');  
            system.assertEquals('Preliminary Questions', oca.Last_Saved_Step__c, 'The oca last saved step should be Preliminary Questions');
            system.assertEquals(userResponse.account.Id, oca.Account__c, 'The oca accountid should be the same as the contact accountid');
            //system.assertEquals(true, oca.Existing_Account__c, 'The oca existing account field should be true');
            system.assertEquals(userResponse.account.Id, oca.Retail_Account__c, 'The oca retail account field should be the contacts account id');
            system.assertEquals(opp.id, oca.opportunity__c, 'There should be an opportunity related to the OCA that was created during the SHOP integration');
            system.assertEquals(request.orderHeader.orderId, oca.cart_id__c, 'The oca.cart_id__c should = the shop order number from the integration');
            system.assertEquals(dealer.id, oca.dealer_name__c, 'The Dealer on the OCA should match the dealer code on the SHOP order');
            system.assertEquals(request.orderHeader.currencyCode, oca.currencyisocode, 'The OCAs currency code should match the currencycode from the SHOP order');
            system.assertEquals(userResponse.user.Id, oca.ownerid, 'The owner of the OCA should be the user corresponding to the SHOP order');
            system.assertEquals('New', oca.Used_or_New__c, 'The Used_or_New__c on the OCA should be New');
            system.assertEquals('Primary Application', oca.status__c, 'The OCAs status should be Primary Application');
        }
        
    }
    
    @isTest
    static void testOCAException(){
        //create account, contact, user, and opportunity
        
        user integrationUser = GC_OCA_SHOPServicesTestData.createIntegrationRunAsUser();
        string emailAddress = GC_OCA_SHOPServicesTestData.generateRandomEmail();
        GC_OCA_SHOPServices.CreateOcaRequestBody request = GC_OCA_SHOPServicesTestData.createDefaulRequestBody('TD00',emailAddress,emailAddress);
        
        
        system.runas(integrationUser){
            TA_Country__c country = GC_OCA_SHOPServicesTestData.createTestCountryRecord(request);
            Account dealer = GC_OCA_SHOPServicesTestData.createDealerAccount('TD00');
            List<PricebookEntry> entries = GC_OCA_SHOPServicesTestData.createPricebookEntries(request);
            GC_OCA_SHOPServicesUserHelper.CreateSHOPUserResponse userResponse = GC_OCA_SHOPServicesUserHelper.createSHOPUser(request);
            Opportunity opp = GC_OCA_SHOPServicesOrderHelper.createOrder(request, userResponse);
            Id quoteId = GC_OCA_SHOPServicesQuoteHelper.createQuote(request, opp.id, userResponse);

            GC_Exception gcException;
            
            test.startTest();

            try{
                //create an error by making some data invalid
                userResponse = null; //this should create various problems that result in an exception
                Id ocaId = GC_OCA_SHOPServicesOCAHelper.createOCA(userResponse, opp);
            }
            catch(GC_Exception ex){
                gcException = ex;
            }
     
            test.stopTest();

            //assertions
            system.assertNotEquals(null, gcException, 'There should be an exception raised when the dealer code has no matching account');
        }
    }
    
    @isTest
    static void testDeleteExistingOCA(){
        //create account, contact, user, and opportunity
        
        user integrationUser = GC_OCA_SHOPServicesTestData.createIntegrationRunAsUser();
        string emailAddress = GC_OCA_SHOPServicesTestData.generateRandomEmail();
        GC_OCA_SHOPServices.CreateOcaRequestBody request = GC_OCA_SHOPServicesTestData.createDefaulRequestBody('TD00',emailAddress,emailAddress);
        
        
        system.runas(integrationUser){
            TA_Country__c country = GC_OCA_SHOPServicesTestData.createTestCountryRecord(request);
            Account dealer = GC_OCA_SHOPServicesTestData.createDealerAccount('TD00');
            List<PricebookEntry> entries = GC_OCA_SHOPServicesTestData.createPricebookEntries(request);
            GC_OCA_SHOPServicesUserHelper.CreateSHOPUserResponse userResponse = GC_OCA_SHOPServicesUserHelper.createSHOPUser(request);
            Opportunity opp = GC_OCA_SHOPServicesOrderHelper.createOrder(request, userResponse);
            Id quoteId = GC_OCA_SHOPServicesQuoteHelper.createQuote(request, opp.id, userResponse);

            test.startTest();

            Id ocaId = GC_OCA_SHOPServicesOCAHelper.createOCA(userResponse, opp);
            //create at least one owner to delete
            Online_Credit_Application_Owner__c owner = GC_OCA_SHOPServicesTestData.createOwner(ocaId, userResponse.account.id, userResponse.contact.id);
            
            //assertions
            List<IST__SuperTRUMP_Pricing_Quote__c> quotes = [select id from IST__SuperTRUMP_Pricing_Quote__c where opportunity__c = :opp.id];
            List<Opportunity> opps = [select id from opportunity where id = :opp.id];
            List<OpportunityLineItem> items = [select id from opportunitylineitem where opportunityid = :opp.id];
            List<Online_Credit_Application_Owner__c> owners = [select id from Online_Credit_Application_Owner__c where id = :owner.id];
            List<Online_Credit_Application__c> apps = [select id from Online_Credit_Application__c where id = :ocaId];
            
            system.assertEquals(1,quotes.size(), 'There should be 1 quote to delete');
            system.assertEquals(1,opps.size(), 'There should be 1 opportunity to delete');
            system.assertEquals(1, items.size(), 'There should be 1 opportunitylineitem to delete');
            system.assertEquals(1, owners.size(), 'There should be 1 OCA Related Party to delete');
            system.assertEquals(1, apps.size(), 'There should be 1 OCA to delete');
            
            GC_OCA_SHOPServicesOCAHelper.deleteExistingIncompleteOCA(userResponse.account.Id);

            test.stopTest();

            //assertions
            quotes = [select id from IST__SuperTRUMP_Pricing_Quote__c where opportunity__c = :opp.id];
            opps = [select id from opportunity where id = :opp.id];
            items = [select id from opportunitylineitem where opportunityid = :opp.id];
            owners = [select id from Online_Credit_Application_Owner__c where id = :owner.id];
            apps = [select id from Online_Credit_Application__c where id = :ocaId];
            
            system.assertEquals(0,quotes.size(), 'The quote should have been deleted');
            system.assertEquals(0,opps.size(), 'The opportunity should have been deleted');
            system.assertEquals(0, items.size(), 'The opportunitylineitems should have been deleted');
            system.assertEquals(0, owners.size(), 'The OCA Related Party should have been deleted');
            system.assertEquals(0, apps.size(), 'The OCA should have been deleted');
        }
    }

 
   
}