/*
*********************************************************
Apex Class Name    : GC_OCA_SHOPServicesOrderHelperTest
Created Date       : August 25, 2025
@description       : Creates Opportunity and line items for the SHOP-OCA integration
@author            : Niraj
Modification Log:
Ver   Date         Author                   Modification
1.0   08-25-2025   Niraj                    Initial Version
1.1   08-28-2025   Aishwarya         		Created test methods and setup data to cover the test coverage
1.2   10-02-2025   Karl Houseknecht         Rewritten for passing tests and coverage using pattern from OCAHelperTest
2.0   04-09-2026   Karl Houseknecht         Performance optimizations - reduced query count
*********************************************************
*/
@isTest
public class GC_OCA_SHOPServicesOrderHelperTest {

     @isTest
    static void testCreateOrder() {
        //create account, contact, user and request
        user integrationUser = GC_OCA_SHOPServicesTestData.createIntegrationRunAsUser();
        string emailAddress = GC_OCA_SHOPServicesTestData.generateRandomEmail();
        GC_OCA_SHOPServices.CreateOcaRequestBody request = GC_OCA_SHOPServicesTestData.createDefaulRequestBody('TD00',emailAddress,emailAddress);
        
        
        system.runas(integrationUser){
            TA_Country__c country = GC_OCA_SHOPServicesTestData.createTestCountryRecord(request);
            Account dealer = GC_OCA_SHOPServicesTestData.createDealerAccount('TD00');
            List<PricebookEntry> entries = GC_OCA_SHOPServicesTestData.createPricebookEntries(request);
            GC_OCA_SHOPServicesUserHelper.CreateSHOPUserResponse userResponse = GC_OCA_SHOPServicesUserHelper.createSHOPUser(request);
            
            test.startTest();

            Id opportunityId = GC_OCA_SHOPServicesOrderHelper.createOrder(request, userResponse).id;

            test.stopTest();

            //assertions
            system.assertNotEquals(null, opportunityId, 'An opportunity should have been created');

            Account account = [select id, name, currencyisocode from account where id = :userResponse.account.Id LIMIT 1];
            Opportunity opp = [select id, 
                                recordtypeid, 
                                accountid, 
                                LeadSource, 
                                name, 
                                StageName, 
                                ForecastCategoryName, 
                                dealer__c, 
                                currencyisocode, 
                                pricebook2Id, 
                                shop_order_number__c, 
                                CloseDate, 
                                ownerid 
                                from opportunity where id = :opportunityId LIMIT 1];
            
            OpportunityLineItem oli = [select id,
                                        PricebookEntryId,
                                        Quantity,
                                        Equipment_Status__c,
                                        unitprice
                                        from OpportunityLineItem
                                        where opportunityid = :opportunityId LIMIT 1];

            system.assertEquals(Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('Standard_Opportunity_Record_Type').getRecordTypeId(), opp.recordtypeid, 'Opportunity.recordtypeid should be for the Standard Opportunity Record Type');
            system.assertEquals(userResponse.account.Id, opp.accountid, 'Opportunity.accountid should be the users account');
            system.assertEquals('Online Credit App', opp.LeadSource, 'Opportunity.LeadSource should be Online Credit App');
            system.assertEquals(account.name + ' - OCA', opp.name, 'Opportunity.name should be the account name + - OCA');
            system.assertEquals(Gc_onlinecreditAppController.DEFAULT_OPPORTUNITY_STAGENAME, opp.stagename, 'Opportunity.stagename should be the default opportunity stage name');
            system.assertEquals(Gc_onlinecreditAppController.DEFAULT_OPPORTUNITY_FORECAST, opp.forecastcategoryname, 'Opportunity.forecastcategoryname should be the default opportunity forecast name');
            system.assertEquals(dealer.id, opp.dealer__c, 'Opportunity Dealer should be the dealer selected from the SHOP payload');
            system.assertEquals(account.currencyisocode, opp.currencyisocode, 'Opportunity.currencyisocode should be the accounts currencyisocode');
            system.assertEquals(Test.getStandardPricebookId(), opp.pricebook2id, 'Opportunity.pricebook2id should be the standardpricebook id');
            system.assertEquals(request.orderHeader.orderId, opp.shop_order_number__c, 'Opportunity.shop_order_number__c should be the orderId from the SHOP payload');
            system.assertEquals(Date.ValueOf(request.OrderHeader.orderPlacedTime).addMonths(1), opp.closedate, 'Opportunity.closedate should be one month from the order placed time from the SHOP payload');
            system.assertEquals([select id from user where federationIdentifier = :request.customerDetails.catRecId WITH USER_MODE limit 1].id, opp.ownerid, 'Opportunity.ownerid should be the user created from the SHOP integration');

            system.assertNotEquals(null, oli, 'OpportunityLineItem should have been created');

            PricebookEntry pbe = [Select id from PricebookEntry 
                where pricebook2Id = :opp.Pricebook2Id and 
                IsActive = true and 
                currencyisocode = :opp.currencyisocode and 
                product2.name = :request.configurations[0].partNumber LIMIT 1];

            system.assertEquals(pbe.id, oli.PricebookEntryId, 'PricebookEntry should match the incoming configuration partnumber');
            system.assertEquals(1, oli.Quantity, 'Quantity is always 1');
            system.assertEquals('New', oli.Equipment_Status__c, 'Equipment Status is always New');
            system.assertEquals(72350 + 610 + 850, oli.unitprice, 'Unitprice is the sum of the product and attachement prices');
        }
        
    }

    @isTest
    static void testCreateOrderException(){
        user integrationUser = GC_OCA_SHOPServicesTestData.createIntegrationRunAsUser();

        system.runas(integrationUser){
            test.startTest();
            GC_Exception gcException;

            try{
                Id opportunityId = GC_OCA_SHOPServicesOrderHelper.createOrder(null, null).id;
            }
            catch(GC_Exception ex){
                gcException = ex;
            }
                
            //assertions
            system.assertNotEquals(null, gcException, 'There should be an exception raised when a null request and account is passed');
            test.stopTest();
        }
    }
 
 
}