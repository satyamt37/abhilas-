/*
*********************************************************
Apex Class Name    : GC_OCA_SHOPServicesQuoteHelperTest
Created Date       : August 25, 2025
@description       : Tests the creation of the Supertrump Pricing Quote
@author            : Niraj
Modification Log:
Ver   Date         Author                   Modification
1.2   10-02-2025   Karl Houseknecht         Rewritten for passing tests and coverage using pattern from OCAHelperTest
2.0   04-09-2026   Karl Houseknecht         Performance optimizations - reduced query count
*********************************************************
*/
@IsTest
private class GC_OCA_SHOPServicesQuoteHelperTest {  
   
    @isTest
    public static void createQuoteTest(){
        //create account, contact, user, and opportunity
        
        user integrationUser = GC_OCA_SHOPServicesTestData.createIntegrationRunAsUser();
        string emailAddress = GC_OCA_SHOPServicesTestData.generateRandomEmail();
        GC_OCA_SHOPServices.CreateOcaRequestBody request = GC_OCA_SHOPServicesTestData.createDefaulRequestBody('TD00',emailAddress,emailAddress);
        
        
        system.runas(integrationUser){
            TA_Country__c country = GC_OCA_SHOPServicesTestData.createTestCountryRecord(request);
            Account dealer = GC_OCA_SHOPServicesTestData.createDealerAccount('TD00');
            List<PricebookEntry> entries = GC_OCA_SHOPServicesTestData.createPricebookEntries(request);
            GC_OCA_SHOPServicesUserHelper.CreateSHOPUserResponse userResponse = GC_OCA_SHOPServicesUserHelper.createSHOPUser(request);
            Id opportunityId = GC_OCA_SHOPServicesOrderHelper.createOrder(request, userResponse).id;
            

            test.startTest();

            Id quoteId = GC_OCA_SHOPServicesQuoteHelper.createQuote(request, opportunityId, userResponse);

            test.stopTest();

            //assertions
            system.assertNotEquals(null, quoteId, 'A SuperTrump Pricing Quote should have been created');

            IST__SuperTRUMP_Pricing_Quote__c quote = [select id,
                                                        IST__Description__c,
                                                        IST__FinanceType__c,
                                                        ownerid,
                                                        IST__Term__c,
                                                        Opportunity__c
                                                        from IST__SuperTRUMP_Pricing_Quote__c
                                                        where id = :quoteId WITH SYSTEM_MODE LIMIT 1];
            
            system.assertEquals('NameValue', quote.IST__Description__c, 'Quote.IST_Description__c should be set to NameValue');
            system.assertEquals('Installment Sales Contract', quote.IST__FinanceType__c, 'quote.IST__FinanceType__c should be Installment Sales Contract');
            system.assertEquals([select id from user where federationIdentifier = :request.customerDetails.catRecId WITH USER_MODE limit 1].id, quote.ownerid, 'Quote.ownerid should be the user created from the SHOP integration');
            system.assertEquals(request.orderAttributes.estimatedTerm, quote.IST__Term__c, 'quote.IST__Term__c should be equal to the payload value of request.orderAttributes.estimatedTerm');
            system.assertEquals(opportunityId, quote.Opportunity__c, 'quote.Opportunity__c should be the SHOP created Opportunity Id');
            
        }
        
    }

     @isTest
    static void testCreateQuoteException(){
        user integrationUser = GC_OCA_SHOPServicesTestData.createIntegrationRunAsUser();

        system.runas(integrationUser){
            test.startTest();
            GC_Exception gcException;

            try{
                Id quoteId = GC_OCA_SHOPServicesQuoteHelper.createQuote(null, null, null);
            }
            catch(GC_Exception ex){
                gcException = ex;
            }
                
            //assertions
            system.assertNotEquals(null, gcException, 'There should be an exception raised when a null request and opportunityid is passed');
            test.stopTest();
        }
    }
   
}