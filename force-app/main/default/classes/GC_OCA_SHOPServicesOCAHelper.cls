/*
*********************************************************
Apex Class Name    : GC_OCA_SHOPServicesOCAHelper
Created Date       : August 18, 2025
@description       : Creates an Online Credit Application record for the SHOP-OCA integration
@author            : Karl Houseknecht
Modification Log:
Ver   Date         Author                   Modification
1.0   08-18-2025   Karl Houseknecht         Initial Version
2.0   04-09-2026   Karl Houseknecht         Performance optimizations - reduced query count
*********************************************************
*/
public with sharing class GC_OCA_SHOPServicesOCAHelper {

    /*
    *********************************************************
    @Method Name    : createOCA
    @author         : Karl Houseknecht
    @description    : Creates the base OCA record for the SHOP integration
                      This was taken from GC_OCA_CommonUtils.createOCA(). Only needed functionality kept, and SHOP specific functionality added.
                      In some cases, much of original logic is no longer needed because of the assumed state of the related records that are 
                      either created or updated in the SHOP integration process.  
                      As such, this method should only be called by:  GC_OCA_SHOPServices.createOca() after the Account, Contact, User, and Opportunity have been created.
    @param          : userResponse - account, contact, and user objects
	@param          : opp - opportunity to associate to OCA
    @return         : Id of the created OCA record
    ********************************************************
    */
    public static Id createOCA(GC_OCA_SHOPServicesUserHelper.CreateSHOPUserResponse userResponse, Opportunity opp){
        Id ocaId;

        try{
            //if there is an existing OCA for this user, and that OCA status is 'Primary Application', 
            //delete that OCA and any related owner, opportunity, and opportunitylineitem
            deleteExistingIncompleteOCA(userResponse.account.id);

            //initializing new oca
            //for field mapping, we are assuming that the values in User, Contact, and Account have been updated in GC_OCA_SHOPServicesUserHelper from the incoming payload
            Online_Credit_Application__c oca = new Online_Credit_Application__c();
            oca.Dual_Design_OCA__c = true; 
            oca.Business_Contact__c = userResponse.contact.id;
            oca.OCA_Locale__c = userResponse.contact.Portal_Locale__c;
            oca.recordtypeId = Schema.SObjectType.Online_Credit_Application__c.getRecordTypeInfosByDeveloperName().get('OCA_Retail_Record_Type').getRecordTypeId();  
            oca.Last_Saved_Step__c = 'Preliminary Questions';
            oca.Account__c = userResponse.account.Id;
            //oca.Account__r = account;

            String prospectAccountRecordTypeId = SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Prospect_Account_Type').getRecordTypeId();
            if(userResponse.account.recordtypeid == prospectAccountRecordTypeId){
                oca.Existing_Account__c = false;
            }
            else{
                oca.Existing_Account__c = true;
            }
            
            oca.Retail_Account__c = userResponse.account.Id;
            oca.opportunity__c = opp.id;
            oca.cart_id__c = opp.shop_order_number__c;
            oca.dealer_name__c = opp.Dealer__c;
            oca.currencyisocode = userResponse.account.currencyisocode;
            oca.ownerid = userResponse.user.id;
            oca.Used_or_New__c = 'New';
            oca.Equipment__c = true;            
            oca.status__c = 'Primary Application';

            //create account-contact relations and retail account
            oca = GC_OCA_Utils.processAccountUpdate(oca);

            //Original code used security.stripInaccessible which removes fields the user doesn't have access to.
            //The integration user will have access to all the fields so we will perform this insert in user mode.
            Database.SaveResult insertResult = Database.insert(oca, true, AccessLevel.USER_MODE);
            ocaId = insertResult.getId();  
        }
        catch(Exception ex){
            //TODO: log the error

            //throw appropriate exception to be caught in service method
            throw new GC_Exception(ex.getMessage(), ex); 
        }

        return ocaId;
    }
    
    /*
    *********************************************************
    @Method Name    : deleteExistingIncompleteOCA
    @author         : Karl Houseknecht
    @description    : if there is an existing OCA for this user, and that OCA status is 'Primary Application', 
                      delete that OCA and any related owner, opportunity, and opportunitylineitem
    @param          : accountId - the account id to check for existing incomplete OCA records
    @return         : void
    ********************************************************
    */
    @TestVisible
    private static void deleteExistingIncompleteOCA(Id accountId){
        

        // Query all related data in TWO SOQL statements
        // First, OCA and OCA Related Party
        List<Online_Credit_Application__c> ocaList = [
            SELECT Id,
                   Opportunity__c,
                   (SELECT Id FROM Online_Credit_Application_Owners__r)
            FROM Online_Credit_Application__c
            WHERE Account__c = :accountId
            AND Status__c = 'Primary Application'
            WITH USER_MODE
        ];


        //create a list of OCA Related Party to delete and get a list of Opportunity Ids to query
        List<Online_Credit_Application_Owner__c> ownersToDelete = new List<Online_Credit_Application_Owner__c>();
        Set<Id> opportunityIds = new Set<Id>();

        for (Online_Credit_Application__c oca : ocaList) {
            if (oca.Online_Credit_Application_Owners__r != null && !oca.Online_Credit_Application_Owners__r.isEmpty()) {
                ownersToDelete.addAll(oca.Online_Credit_Application_Owners__r);
            }

            if (oca.Opportunity__c != null) {
                opportunityIds.add(oca.Opportunity__c);
            }
        }

        //Query Opportunity, Opportunity Line Item, and Quotes
        List<Opportunity> opps = opportunityIds.isEmpty()
            ? new List<Opportunity>()
            : [
                SELECT Id,
                       (SELECT Id FROM OpportunityLineItems),
                       (SELECT Id FROM SuperTRUMP_Pricing_Quotes__r)
                FROM Opportunity
                WHERE Id IN :opportunityIds
              ];

        List<IST__SuperTRUMP_Pricing_Quote__c> quotesToDelete = new List<IST__SuperTRUMP_Pricing_Quote__c>();
        List<OpportunityLineItem> olisToDelete = new List<OpportunityLineItem>();

        for (Opportunity opp : opps) {
            if (opp.SuperTRUMP_Pricing_Quotes__r != null && !opp.SuperTRUMP_Pricing_Quotes__r.isEmpty()) {
                quotesToDelete.addAll(opp.SuperTRUMP_Pricing_Quotes__r);
            }

            if (opp.OpportunityLineItems != null && !opp.OpportunityLineItems.isEmpty()) {
                olisToDelete.addAll(opp.OpportunityLineItems);
            }
        }

        //Delete in correct dependency order
        if (!ownersToDelete.isEmpty()) {
            Database.delete(ownersToDelete, true, AccessLevel.USER_MODE);
        }

        if (!quotesToDelete.isEmpty()) {
            Database.delete(quotesToDelete, true, AccessLevel.USER_MODE);
        }

        if (!olisToDelete.isEmpty()) {
            Database.delete(olisToDelete, true, AccessLevel.USER_MODE);
        }

        if (!opps.isEmpty()) {
            Database.delete(opps, true, AccessLevel.USER_MODE);
        }
    
        if (!ocaList.isEmpty()){
            Database.delete(ocaList, true, AccessLevel.USER_MODE);
        }
    }
}