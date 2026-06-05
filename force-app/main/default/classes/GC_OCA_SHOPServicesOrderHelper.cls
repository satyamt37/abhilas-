/*
*********************************************************
Apex Class Name    : GC_OCA_SHOPServicesOrderHelper
Created Date       : August 18, 2025
@description       : Creates Opportunity and line items for the SHOP-OCA integration
@author            : Karl Houseknecht
Modification Log:
Ver   Date         Author                   Modification
1.0   08-18-2025   Karl Houseknecht         Initial Version
1.1   08-20-2025   Shravani Chadda          updated createOrder,createOpportunity
1.2   08-27-2025   Karl Houseknecht         logic for incentives and attachments
2.0   04-09-2026   Karl Houseknecht         Performance optimizations - reduced query count
*********************************************************
*/
public with sharing class GC_OCA_SHOPServicesOrderHelper {

    /*
    *********************************************************
    @Method Name    : createOrder
    @author         : Karl Houseknecht
    @description    : Creates the Opportunity structure to hold the SHOP order information
    @param          : request - the request payload from the SHOP integration service
    @param          : userResponse - user/account/contact objects
    @return         : Opportunity - the created opportunity
    ********************************************************
    */
    public static Opportunity createOrder(GC_OCA_SHOPServices.CreateOcaRequestBody request, GC_OCA_SHOPServicesUserHelper.CreateSHOPUserResponse userResponse){
        Opportunity opp;

        try{
            opp = createOpportunity(request, userResponse.account, userResponse.user);
            createOpportunityLineItems(request, opp);
        }
        catch(Exception ex){
            //TODO: log the error

            //throw appropriate exception to be caught in service method
            throw new GC_Exception(ex.getMessage(), ex); 
        }

        return opp;
    }
   
    /*
    *********************************************************
    @Method Name    : createOpportunity
    @author         : Karl Houseknecht
    @description    : Creates the Opportunity from the incoming request
    @param          : request - the request payload from the SHOP integration service
    @param          : accountId - the account.id of the SHOP user
    @return         : Opportunity - the created opportunity record
    ********************************************************
    */
    private static Opportunity createOpportunity(GC_OCA_SHOPServices.CreateOcaRequestBody request, Account account, User user){
        Opportunity opp = new Opportunity();
        opp.recordtypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('Standard_Opportunity_Record_Type').getRecordTypeId();  
        opp.AccountId = account.id;
        opp.LeadSource ='Online Credit App';
        opp.Name = account.name + ' - OCA';
        opp.StageName = Gc_onlinecreditAppController.DEFAULT_OPPORTUNITY_STAGENAME;  
        opp.ForecastCategoryName = Gc_onlinecreditAppController.DEFAULT_OPPORTUNITY_FORECAST;
        opp.Dealer__c = [select id from account where dealer_code_del__c =:account.Dealer_Code_del__c and recordtype.developername = 'Unison_Dealer_Account_Type' and Enabled_for_OCA__c = true WITH USER_MODE LIMIT 1].id;
        opp.CurrencyIsoCode=  account.currencyisocode;
        Id pricebook2Id;
        if(Test.isRunningTest()){
            pricebook2Id = Test.getStandardPricebookId();
        }
        else{
            pricebook2Id = [select id from pricebook2 where isstandard = true limit 1].id;
        }
        opp.Pricebook2Id = pricebook2Id;
        opp.SHOP_Order_Number__c= request.orderHeader.orderId;
        opp.CloseDate = Date.ValueOf(request.OrderHeader.orderPlacedTime).addMonths(1); 

        String federationIdentifier = request.customerDetails.catRecId;
        opp.ownerId = user.id;
        Database.insert(opp, true, AccessLevel.USER_MODE);
       
        return opp;
    }

    /*
    *********************************************************
    @Method Name    : createOpportunityLineItems
    @author         : Karl Houseknecht
    @description    : Creates the Opportunity Line Items that represent the order information from the incoming request
    @param          : request - the request payload from the SHOP integration service
    @param          : opp - opportunity record to associate the items
    @return         : void
    ********************************************************
    */
    private static void createOpportunityLineItems(GC_OCA_SHOPServices.CreateOcaRequestBody request, Opportunity opp){
        //get a set of part numbers to query pricebookentry in one query
        set<string> partNums = new set<string>();
        for(GC_OCA_SHOPServices.Configurations config : request.configurations){
            partNums.add(config.partnumber);
        }
        
        //get pricebookentries and map them by product code
        map<string,PricebookEntry> pbeByProductCode = new map<string,PricebookEntry>();

        if(!partNums.isEmpty()){
            for(PricebookEntry pe:[Select id,product2.name 
                                    from PricebookEntry 
                                    where pricebook2Id=: opp.Pricebook2Id and 
                                    IsActive = true and 
                                    product2.vmt_asset_id__c != null and 
                                    currencyisocode = :opp.currencyisocode and 
                                    product2.name in :partNums WITH USER_MODE]){
                pbeByProductCode.put(pe.product2.name, pe);
            }
        }

        //insert OpportunityLineItem one per config     
        //NOTE: there will only be one item from SHOP, but this will support multiple     
        List<OpportunityLineItem> items = new  List<OpportunityLineItem>();
        for(GC_OCA_SHOPServices.Configurations config : request.configurations){
            OpportunityLineItem item = new OpportunityLineItem();
            item.opportunityid = opp.id;
            item.PricebookEntryId = pbeByProductCode.get(config.partnumber).id;
            item.Quantity = 1;
            item.Equipment_Status__c = 'New';
            item.unitprice = config.price;

            //attachments get summed into the unit price of the line item
            if(config.attachments != null){
                for(GC_OCA_SHOPServices.attachment att : config.attachments){
                    item.unitprice += att.price;
                }
            }

            items.add(item);
        }

        if(items.size() != 0){
            Database.insert(items, true, AccessLevel.USER_MODE);
        }
    }
    
}