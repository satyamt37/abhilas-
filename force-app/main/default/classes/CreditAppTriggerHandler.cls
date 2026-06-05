/*****************************************************************************************************
 *  Description: Creates Origination Cases from FE integration.
 *  Created By: James Collins 01/20/2014 
 *  Revision Log:
 *  Date            Modified by     Modification Details
 *  02/17/2014      James Collins   Separated the App and Decision Methods so the FE Web Service can call
 *                                  the createCreditCaseFromApp() without inserting a decision.
 *  04/01/2014      James Collins   Modified createCreditCaseFromApp to include logic to create Cases from Pended
 *                                  or Error Decisions. 
 *                                  Commented out the Trigger and the createCreditCaseFromDec
 *                                  Method.
 *                                  Added a second parameter to send to the createCreditCaseFromApp() method to 
 *                                  differentiate between Error and Pended Decisions.
 * 06/11/2014        Infosys        Changed the hardcoded value of Id of caterpillar Financial user when Case ownerId
 *                                  is null.
 * 11/20/2014       Shannon Daniels Took out logic to open a case if another case is closed, and logic to keep on creating cases
 *                                  when there is a Dealer Error.
 * 11/19/2015       Komal Dhule     Added a new method to populate 'Blanket Lien Expiration Date' on Credit App
 * 05/05/2016       Joe Lee         Added Velocity Team logic
 *******************************************************************************************************/
public with sharing class CreditAppTriggerHandler{
  User u = [SELECT Id,Name from User where Alias = 'sadmi' WITH SECURITY_ENFORCED];  
  RecordType creditCase = [SELECT Id FROM RecordType Where Name = 'NABC Origination' WITH SECURITY_ENFORCED];
  public List<Case> casesToCreate = new List<Case>();

    /** 
     *   Method calls createCreditCase method and insets cases related to a credit app from an inserted Credit App
     *   This is called from the inbound webservice when the credit decision is in error or is pended.
     */
    public void createCreditCaseFromApp(List<Credit_App__c> apps, String decStatus, String RoleType, boolean CMF){

        List<Credit_App__c> finalAppLst = new List<Credit_App__c>();

        List<Id> appIds = new List<Id>();
        for(Credit_App__c app:apps){
            if(app.Source_System__c == 'FinancExpress'){
            appIds.add(app.id);
            }
        }
        
        system.debug('CMF case' + CMF);

        List<Credit_App__c> appLst = [SELECT id, Dealer_Name__c, Dealer_Name__r.Dealer_Credit_Analyst__c, Source_System__c, 
                                        Division__c, Country__c, Amount_Requested__c, Dealer_Region__c, Potential_Exposure_Amount__c, Velocity_Transaction__c
                                        From Credit_App__c Where id IN :appIds WITH SECURITY_ENFORCED];
        
        // Check all apps to see if a case is already created. If not, create case.             
            List<Case> caseCounts = [SELECT id, Credit_App__c from Case WHERE Credit_App__c IN :appIds WITH SECURITY_ENFORCED];

            if(caseCounts.size()>0){
                for(Credit_App__c app:appLst){
                    Integer match = 0;
                    for(Case c:caseCounts){
                        if(c.Credit_App__c==app.id){
                            match++;
                        }
                    }
                    if(match==0){
                        finalAppLst.add(app);
                    }
                }
            }
            else{
                finalAppLst = appLst;
            }
        
        
 
        if(!finalAppLst.isEmpty() || finalAppLst.size()>0){
            Map<id,Credit_App__c> appMap = new Map<id,Credit_App__c>();
            for(Credit_App__c ca:finalAppLst){
                appMap.put(ca.Id, ca);
            }

            for(Credit_App__c app:finalAppLst){

                String sourceSystem = app.Source_System__c;
                // Only create Cases if the Credit App is generated in FinancExpress
                

                    String creditAppid = app.id;
                    String bu = app.Division__c;
                    String country = app.Country__c;
                    String dealerId = app.Dealer_Name__c;
                    String dealerCreditAnalyst = appMap.get(app.id).Dealer_Name__r.Dealer_Credit_Analyst__c;
                    decimal amountRequested = app.Amount_Requested__c;
                    decimal PEA = app.Potential_Exposure_Amount__c;
                    String dealerRegion = app.Dealer_Region__c;
                	Boolean VelocityTrans = app.Velocity_Transaction__c;

                    addCreditCase(creditAppId, bu, sourceSystem, dealerId, dealerCreditAnalyst, decStatus, country, CMF, amountRequested, PEA, dealerRegion,VelocityTrans);
            }            
        }
        if(!casesToCreate.isEmpty() && casesToCreate.size() > 0){
            //Added by Ashwini as part of tech dept - US 21783
            if(Schema.sObjectType.Case.isCreateable() || Schema.sObjectType.Case.isUpdateable()){
            SObjectAccessDecision securityDecisionInsert = Security.stripInaccessible(AccessType.CREATABLE, casesToCreate);
            SObjectAccessDecision securityDecisionUpdate = Security.stripInaccessible(AccessType.UPDATABLE, securityDecisionInsert.getRecords());
            upsert securityDecisionUpdate.getRecords();
            System.debug('Before Security Strip'+ casesToCreate);
            System.debug('After Security Strip' + securityDecisionUpdate.getRecords());
            }
            // insert casesToCreate;
        }
    }
    /**
     * Method creates a case related to a Credit App from an inserted Credit Decision

    public void createCreditCaseFromDec(List<Credit_Decision__c> decisions)
    {
        if(decisions.size()>0){

            List<Credit_App__c> finalAppLst = new List<Credit_App__c>();

            List<Id> appIds = new List<Id>();
            for(Credit_Decision__C dec:decisions){
                appIds.add(dec.Credit_App__c);
            }

            List<Credit_App__c> appLst = [SELECT id, Dealer_Name__c, Source_System__c, Division__c From Credit_App__c Where id IN :appIds];

            //Only create a case if there are no other open cases on the app
            List<Case> caseCounts = [SELECT id, Credit_App__c from Case WHERE Credit_App__c IN :appIds AND IsClosed = FALSE];

            if(caseCounts.size()>0){

                for(Credit_App__c app:appLst){
                    Integer match = 0;
                    for(Case c:caseCounts){
                        if(c.Credit_App__c==app.id){
                            match++;
                        }
                    }
                    if(match==0){
                        finalAppLst.add(app);
                    }
                }
            }
            else{
                finalAppLst = appLst;
            }
            createCreditCaseFromApp(finalAppLst);
        }
    }*/ 
    
    /*
    *   Creates a origination Case type and uses logic to assign the case either to a user or a 
    */
    private void addCreditCase(String appId, String div, String source, String dealer, String analyst, String decStatus, String Country, boolean CMF, decimal amt, decimal pea, string deal, Boolean VelTrans)
    {       
        //Set case fields
        Case caseToAdd = new Case();
        caseToAdd.Credit_App__c = appId;
        caseToAdd.Dealer_Name__c = dealer; 
        caseToAdd.RecordTypeID = creditCase.Id;
        caseToAdd.Source_System__c = 'FinancExpress';
        system.debug('CMF Case 2 ' + CMF);
        
        caseToAdd.Credit_Submission__c = '';
        
        system.debug('decision status case: ' + decStatus);
        caseToAdd.Type = 'Credit Application';
        caseToAdd.Subject = decStatus;
        caseToAdd.Office__c = 'NABC';
        caseToAdd.Country__c = Country;
        caseToAdd.Credit_Potential_Credit_Loss__c = pea;
        caseToAdd.Credit_Amount_Requested__c = amt;

        //Assignment Rules are by-passed when inserting Cases through API.
        //These IF statements Assign the Owner of the Case; a workflow sends the owner an Email.
        //If BU is not sent to a specified Queue then Case is assigned to the Dealer's assigned Credit Analyst 
        
        integer isVelo = [select count() from Credit_Queues__c where Name =: deal WITH SECURITY_ENFORCED];
        
        
        
        if(div == 'CBC' && VelTrans == true && isVelo > 0){
            Credit_Queues__c vtQueue = new Credit_Queues__c();
            vtQueue = Credit_Queues__c.getValues(deal.touppercase());
            if (vtQueue != null)
                caseToAdd.OwnerId = vtQueue.QueueId__c;
            caseToAdd.Priority = 'High';
        }else{
            Credit_Queues__c csQueue = Credit_Queues__c.getValues(div);
            if(analyst != null){
                caseToAdd.OwnerId = analyst;
            }
            else{
                caseToAdd.OwnerId = csQueue.QueueId__c;
            }
            if(caseToAdd.OwnerId == null){
                caseToAdd.OwnerId = u.id;
                //'005A0000000Zy3c';
            }
        }
        casesToCreate.add(caseToAdd);
    }    
    
     public void udpateDealCurrency(List<Credit_App__c> apps){
        if(!apps.isEmpty() && apps.size()>0){
        
            List<Id> dealIds = new List<Id>();
            List<Deal__c> dealsToUpdate = new List<Deal__c>();

             List<Id> appIds = new List<Id>();
        for(Credit_App__c app:apps){
            
            appIds.add(app.id);
             
        }

            List<Credit_App__c> capps = [SELECT Id, CurrencyIsoCode, (SELECT Deal__c.Id, Deal__c.App__c FROM Credit_App__c.Deals__r) FROM Credit_App__c WHERE Id IN :appIds WITH SECURITY_ENFORCED];
            
            Map<id, Credit_App__c> mapApp = new Map<id, Credit_App__c>();
            
            
            for(Credit_App__c app:capps){
                mapApp.put(app.id,app);
                for(Deal__c deal:app.Deals__r){
                    dealIds.add(deal.id);
                }
            
            }
            
            Map<id, Deal__c> mapDeals = new Map<id, Deal__c>();
            List<id> dealDetailIds = new List<Id>();
            List<Deal__c> deals = [SELECT CurrencyISOCode, App__c, (Select Deal_Detail__c.Id From Deal__c.Deal_Details__r) from Deal__c  where Id IN :dealIds WITH SECURITY_ENFORCED];     
            try{
            for(Deal__c d:deals){
                mapDeals.put(d.id, d);
                d.CurrencyIsoCode = mapApp.get(d.App__c).CurrencyIsoCode;
                dealsToUpdate.add(d);
                
                for (Deal_Detail__c dd: d.deal_details__r){
                    dealDetailIds.add(dd.Id);
                }
            }

            //Added by Ashwini as part of tech dept - US 21783
            List<Deal__c> listdealsToUpdate = new List<Deal__c>(dealsToUpdate );
            SObjectAccessDecision securityDecisionOCAUpdate = Security.stripInaccessible(AccessType.UPDATABLE, listdealsToUpdate);
            update securityDecisionOCAUpdate.getRecords();
            //Confirm Before and After results are the same
            System.debug('Before Security Strip = '+dealsToUpdate);
            System.debug('After Security Strip ='+securityDecisionOCAUpdate.getRecords());
            // update dealsToUpdate;
            } catch (exception e){
                
            }
            
            List<Deal_Detail__c> dealDetails = [Select CurrencyISoCode, Deal__c from Deal_Detail__c where Id IN :dealDetailIds WITH SECURITY_ENFORCED];
            List<Deal_Detail__c> dealDetailsToUpdate = new List<Deal_Detail__c>();
            try{
            for (Deal_Detail__c ddetail:dealDetails){
                ddetail.CurrencyIsoCode = mapDeals.get(ddetail.Deal__c).CurrencyISoCode;
                dealDetailsToUpdate.add(ddetail);
            }
            //  Added by Ashwini as part of tech dept - US 21783
             List<Deal_Detail__c> listdealDetailsToUpdate = new List<Deal_Detail__c>(dealDetailsToUpdate);
             SObjectAccessDecision securityDecisionOCAUpdate = Security.stripInaccessible(AccessType.UPDATABLE, listdealDetailsToUpdate);
             update securityDecisionOCAUpdate.getRecords();
             //Confirm Before and After results are the same
             System.debug('Before Security Strip = '+dealDetailsToUpdate);
             System.debug('After Security Strip ='+securityDecisionOCAUpdate.getRecords());
        // update dealDetailsToUpdate;
            } catch (exception e){
                
            }
     }  
     }
     
     public void populateBlanketLienExpiryDate(List<Credit_App__c> newCreditAppList){
         List<Id> accountRecordTypeId = new List<Id>();
         List<Case> caseList = new List<Case>();
         Map<Id,date> dateMap = new Map<Id,date>();
         List<Id> accId = new List<Id>();
         
         //Id NABCOrgRTypeId = UtilityCRMService.getRecordTypeIdByName(Case.sObjectType, 'NABC Origination');
         Id NABCOrgRTypeId = UtilityCRMService.getRecordTypeBySobjAndDevName('Case', 'NABC_Origination').id;
         
         //accountRecordTypeId.add(UtilityCRMService.getRecordTypeIdByName(Account.sObjectType, 'Prospect Account Type'));
         accountRecordTypeId.add(UtilityCRMService.getRecordTypeBySobjAndDevName('Account', 'Prospect_Account_Type').id);
         
         //accountRecordTypeId.add(UtilityCRMService.getRecordTypeIdByName(Account.sObjectType, 'Customer Account Type'));
         accountRecordTypeId.add(UtilityCRMService.getRecordTypeBySobjAndDevName('Account', 'Customer_Account_Type').id);
         
         //system.debug('******NABCOrgRTypeId: '+NABCOrgRTypeId);
         //system.debug('******accountRecordTypeId: '+accountRecordTypeId);
         
         for(Credit_App__c appObj :newCreditAppList){
             if(appObj.Customer_Name__c != null)
                accId.add(appObj.Customer_Name__c);
         }
         caseList = [select id,Blanket_Lien_Expiration_Date__c,AccountId from case where AccountId in :accId and recordtypeId=:NABCOrgRTypeId and Blanket_Lien_Expiration_Date__c != null and type='Lien' and Sub_Type__c='Blanket' and Blanket_Lien_Expiration_Date__c > TODAY and Account.recordtypeId in :accountRecordTypeId WITH SECURITY_ENFORCED];
         if(caseList != null && caseList.size() > 0){
             for(case caseObj: caseList){
                 if(dateMap.get(caseObj.AccountId) == null){ 
                    dateMap.put(caseObj.AccountId,caseObj.Blanket_Lien_Expiration_Date__c);
                 }   
                 else{
                     if(dateMap.get(caseObj.AccountId) < caseObj.Blanket_Lien_Expiration_Date__c){
                         dateMap.put(caseObj.AccountId,caseObj.Blanket_Lien_Expiration_Date__c);
                     }
                 }   
             }
             system.debug('******dateMap: '+dateMap);
             for(Credit_App__c appObj :newCreditAppList){
                 system.debug('******dateMap.get(appObj.Customer_Name__c): '+dateMap.get(appObj.Customer_Name__c));
                 appObj.Blanket_Lien_Expiration_Date__c = dateMap.get(appObj.Customer_Name__c);
             }
         }
     }
}