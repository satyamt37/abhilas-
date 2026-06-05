public class DealTriggerHandler
{

    //Method accepts list of Deals and creates a Case
    public void createDealCases(List<Deal__c> deals)
    {
        if(!deals.isEmpty() && deals.size()>0){
            List<Case> casesToCreate = new List<Case>();
            RecordType creditCase = [SELECT Id FROM RecordType WHERE DeveloperName = 'NABC_Origination'];

            String currentUser = UserInfo.getUserId();
            User U = [SELECT ManagerId FROM User where id = :currentUser];
            String manager = U.ManagerId;

            for(Deal__c deal:deals)
            {
                
                Case caseToadd = new Case();
                caseToadd.Deal__c = deal.id;
                caseToadd.AccountId = deal.Customer_Name__c;
                caseToAdd.Prospect__c = deal.Prospect__c;
                caseToAdd.Dealer_Name__c = deal.Dealer_Name__c;
                caseToAdd.RecordTypeID = creditCase.Id;
                caseToAdd.Type = 'Document Audit';

                if(manager == '' || manager == null){      
                    caseToadd.OwnerId = currentUser;
                }
                else{
                    caseTOAdd.OwnerID = manager;
                }        

                casesToCreate.add(caseToadd);    
            }             

            if(!casesToCreate.isEmpty() && casesToCreate.size()>0){
                insert casesToCreate;
            }
        }      
    }

    //This Method checks for any open Document Audit Cases on the Deal Object and prevents the Deal from being moved to a Funded Stage.
    public void checkCaseStatus(List<Deal__c> deals){
        if(!deals.isEmpty() && deals.size()>0){

            Set<Id> dealIds = Trigger.newmap.keySet();

            List<Case> casesToCheck = [SELECT id, Deal__c FROM Case WHERE Deal__c IN :dealIds AND Type = 'Document Audit'  AND isClosed = FALSE];

            Map<id, Case> caseMap = new Map<id, Case>();
            for(Case c:casesToCheck){
                caseMap.put(c.Deal__c, c);
            }

            for(Deal__c d:deals){
                Case c = caseMap.get(d.id);
                if(c != null){
                    d.addError('All Document Audit and Deal Review Cases must be closed before this Deal can be Funded');
                }

            }
        }
    }

    //This Method creates a Deal_Detail__c record for each of the Credit_Asset__c recods from the Credit App which the Deal was created from.
    public void createDealDetail(List<Deal__c> deals){

        if(!deals.isEmpty() && deals.size()>0){

            List<Deal_Detail__c> detailsToCreate = new List<Deal_Detail__c>();

            List<Id> appIds = new List<Id>();
            for(Deal__c deal:deals){
                appIds.add(deal.Opportunity__c);
            }
			//VIN__c,GST__c, HST__c, PST__c, 
            List<OpportunityLineItem> oppLineItem = [SELECT Id, Description, VIN_Number__c, Manufacturer__c, Model__c, Year__c, Description__c, Opportunity.id,UnitPrice FROM OpportunityLineItem WHERE Opportunity.id IN :appIds];

            if(oppLineItem.size()>0){
                for(Deal__c deal:deals){
                    for(OpportunityLineItem ca:oppLineItem){
                        if(deal.Opportunity__c == ca.Opportunity.Id){

                            Deal_Detail__c detailToAdd = new Deal_Detail__c();
                            detailToAdd.Deal__c = deal.Id;
                            detailToAdd.Serial__c = ca.Description;
                            detailToAdd.Manufacturer__c = ca.Manufacturer__c;
                            detailToAdd.Model__c = ca.Model__c;
                            detailToAdd.Year__c = ca.Year__c;
                            detailToAdd.Description__c = ca.Description__c;
                            detailToAdd.CurrencyIsoCode = deal.CurrencyIsoCode;
                            //detailToAdd.Equipment_Funding__c = ca.UnitPrice;
 							//detailToAdd.GST__c = ca.GST__c;
                            // detailToAdd.HST__c = ca.HST__c;
                            // detailToAdd.PST__c = ca.PST__c; 
                            detailToAdd.VIN__c = ca.VIN_Number__c;
                           
                            detailsToCreate.add(detailToAdd);
                        }           
                    }   
                }
                if(!detailsToCreate.isEmpty() && detailsToCreate.size()>0){
                   insert detailsToCreate;
                }
            }
        }
    }
    /*
     * Maps Dealer Name from Credit App to Deal
     */
    public void updateDeal(List<Deal__c> deals){
        if(!deals.isEmpty() && deals.size()>0){

            List<id> appIds = new List<Id>();

            for(Deal__c deal:deals){

                appIds.add(deal.Opportunity__c);         
            }
			//Dealer_Name__c, Prospect__c, Customer_Name__c from credit app
            List<Opportunity> Apps = [SELECT Id,dealer__c,Dealer_Branch_Code__c, OwnerId,SF2SF_Dealer_Name__c,Invoice_Number__c,DealerSalesRep__c,CurrencyIsoCode,AccountId,Account.createdBy.Name,eSignature__c  FROM Opportunity WHERE Id IN :appIds];
            //Account acc = [select name, (select name from opportunities) from account limit 1];
            system.debug('##########'+Apps);

            Map<id, Opportunity> mapApp = new Map<id, Opportunity>();
			
            
            for(Opportunity a:Apps){
                mapApp.put(a.id,a);
            }

            for(Deal__c d:deals){
                d.Dealer_Name__c = mapApp.get(d.Opportunity__c).dealer__c;
                d.Customer_Name__c = mapApp.get(d.Opportunity__c).AccountId;
                d.CurrencyIsoCode = mapApp.get(d.Opportunity__c).CurrencyIsoCode;
                String username = [select id,name from user where id =:mapApp.get(d.Opportunity__c).ownerId].name;
                d.Account_Manager__c = username;
                d.E_SignatureDeal__c = mapApp.get(d.Opportunity__c).eSignature__c;
                String dealerSalesRep = mapApp.get(d.Opportunity__c).DealerSalesRep__c;
                d.CO_Number__c =  mapApp.get(d.Opportunity__c).Invoice_Number__c;
                d.Dealer_Branch__c= mapApp.get(d.Opportunity__c).Dealer_Branch_Code__c;             	 	 	
            }
        }   
    }
    
    public void updateDealCurrency(List<Deal_Detail__c> dealdetails){
        if(!dealdetails.isEmpty() && dealdetails.size()>0){

            List<id> dealIds = new List<Id>();

            for(Deal_Detail__c deal:dealdetails){

                dealIds.add(deal.Deal__c);         
            }

            List<Deal__c> deals = [SELECT Id, CurrencyIsoCode FROM deal__c WHERE Id IN :dealIds];

            Map<id, Deal__c> mapDeal = new Map<id, Deal__c>();

            for(Deal__c a:deals){
                mapDeal.put(a.id,a);
            }
			system.debug('mapDeal'+mapDeal);
            
            for(Deal_Detail__c d:dealdetails){
                d.CurrencyIsoCode = mapDeal.get(d.Deal__c).CurrencyIsoCode;
                system.debug('d====>'+d);
                
            }
            
        }   
    }
    
    //JTM 11/2/16 - Change for ALM 562
    /*public void createCaDealFunded(List<Deal__c> deals)
    {
       
        if(!deals.isEmpty() && deals.size()>0){
            List<Case> casesToCreate = new List<Case>();
            RecordType recType = [SELECT Id FROM RecordType WHERE DeveloperName = 'Customer_Services'];
        
          //  String currentUser = UserInfo.getUserId();
           // User U = [SELECT ManagerId FROM User where id = :currentUser];
           // String manager = U.ManagerId;

            List<id> accIds = new List<Id>();

            for(Deal__c deal:deals){
                accIds.add(deal.Dealer_Name__c);         
            }
                    
            Map<id, Account> mapDeal = new Map<id, Account>([SELECT Id, SOURCE__c FROM Account WHERE Id IN :accIds]);

      
            for(Deal__c deal:deals)
            {
                if(mapDeal.get(deal.Dealer_Name__c).SOURCE__c == 'CA'){
                
                Case caseToadd = new Case();
                caseToadd.Deal__c = deal.id;
               // caseToadd.AccountId = deal.Customer_Name__c;
               // caseToAdd.Prospect__c = deal.Prospect__c;
               // caseToAdd.Dealer_Name__c = deal.Dealer_Name__c;
                caseToAdd.RecordTypeID = recType.Id;
                caseToAdd.Type = 'Dealer CFSL Invoice';
                caseToAdd.ownerId = deal.ownerId;

                casesToCreate.add(caseToadd); 
              }
            }             

            if(!casesToCreate.isEmpty() && casesToCreate.size()>0){
                insert casesToCreate;
            }
        }      
    }*/
}