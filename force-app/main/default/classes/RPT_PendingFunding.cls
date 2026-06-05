/****************************************************************************************************
 *  Description: Pending Funding report controller.
 *  Created By: Infosys Ltd
 *  Created Date: 05/06/2014
 *  Revision History:
 *  Date        Modified by     Modification Details
 *  05/06/2014  Infosys Ltd.    Created.
 ****************************************************************************************************/
public with sharing class RPT_PendingFunding  {    
    //Class variables declaration used in Visualforce page.       
    public List<Credit_Decision__c> listCredDecisn {get;set;}
    public List<Lien_Search__c>  listLienSearch{get;set;}
    public List<Subordination__c> listSubordntn{get;set;}
    public list<reportWrapper> listRW{get;set;}

    //Class variables declaration
    static map<id, Credit_App__c> mapCredApp;
    static map<id, list<Lien_Search__c>> mapLienSearch = new map<id, list<Lien_Search__c>>();
    static map<id, Credit_Decision__c> mapCreditDecision = new map<id, Credit_Decision__c>();
    static map<id, list<Credit_Asset__c>> mapCreditAsset = new map<id, list<Credit_Asset__c>>();
    static map<id, list<Subordination__c>> mapSubordination = new map<id, list<Subordination__c>>();
    static map<id, Deal__c> mapDeal = new map<id, Deal__c>();

    //Custom exception declaration.
    //public class customException extends Exception{}

    //Contructor to build data for report Visualforce page.
    public RPT_PendingFunding(){
        listRW = new list<reportWrapper>();
        try{
            Id rtId = UtilityCRMService.getRecordTypeBySobjAndDevName('Credit_App__c', 'Credit_App').id;
            mapCredApp = new map<id, Credit_App__c>([SELECT Id, Name, Credit_App_Number__c, CO_Number__c, customer_name__r.Name, Prospect__c, Doc_Generated_Date__c 
                                                     from Credit_App__c Where recordTypeId =:rtId AND CreatedDate >= :System.today() - 120 AND Source_System__c = 'FinancExpress'
                                                     order by Credit_App_Request_Received__c desc 
                                                     limit 50000]);
            if(mapCredApp.isEmpty())
                return;
            set<id> caIdSet = mapCredApp.keySet();
            system.debug('Credit App:::' + caIdSet);

            list<Deal__c> dList = [Select id, Name, App__c, Deal_Received_Date__c, CO_Number__c, (Select id, Name, Responsible_Party__c , Delivery_Date__c, Pending_Reason__c/**,Comments__c**/, Date_Requested__c, Date_Received__c 
                    From Pending_Reasons__r Where Date_Received__c = NULL) 
                    From Deal__c Where App__c IN :caIdSet and deal_status__c IN ('Pending', 'Document Audit')
            order by createdDate desc];

            for(Deal__c d: dList){
                if(!mapDeal.containsKey(d.App__c) && d.Pending_Reasons__r.size() > 0){
                    mapDeal.put(d.App__c, d);
                }           
            }

            map<id, Deal__c> dealExcludeMap = new map<id, Deal__c>(); 
            list<Deal__c> dExcludeList = [Select id, Name, App__c, Deal_Received_Date__c
                                          From Deal__c Where App__c IN :caIdSet and deal_status__c IN ('Dead', 'Funded')
            order by createdDate desc];

            for(Deal__c rec: dExcludeList){
                dealExcludeMap.put(rec.App__c, rec);            
            }

            childRecords cr = new childRecords();
            cr.childList(caIdSet);      //Call inner class to get related list data using 'without sharing'.

            //Wrap the data for Visualforce use.
            for(Id ca: caIdSet){
                if(!dealExcludeMap.containsKey(ca)){
                    if( (mapLienSearch.containsKey(ca) && mapSubordination.containsKey(ca)) || mapDeal.containsKey(ca) ){
                        listRW.add(new reportWrapper(ca));
                    }
                }
            }
        }catch(Exception e){
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR,'No records to display in the report'));
        }

        system.debug('Total records :::' + listRW.size());
    }

    //Inner class to get data on without sharing basis.
    private without sharing class childRecords{     
        private void childList(set<id> caIdSet){
            //Lien Search information
            list<Lien_Search__c> listLS = [SELECT Id, Name, Credit_App__c ,Ordered_Date__c,Lien_Search_Status__c, Credit_Condition_Project__c 
                                           from Lien_Search__c where Credit_App__c IN :caIdSet AND Lien_Search_Status__c IN ('Blanket', 'In Progress') 
            limit 50000];
            for(Lien_Search__c ls: listLS){
                if(mapLienSearch.containsKey(ls.Credit_App__c)){
                    mapLienSearch.get(ls.Credit_App__c).add(ls);
                }else{
                    list<Lien_Search__c> lca = new list<Lien_Search__c>();
                    lca.add(ls);
                    mapLienSearch.put(ls.Credit_App__c, lca);
                }                   
            }

            //Subordination information
            list<Subordination__c> listSub = [SELECT Id, Name, Credit_App__c,Secured_Party__c/**,Comments__c**/,Date_Subord_Sent__c 
                                              from Subordination__c where Credit_App__c IN :caIdSet AND Subordination_Pending__c = 'Yes'
                                              limit 50000];
            for(Subordination__c sub: listSub){
                if(mapSubordination.containsKey(sub.Credit_App__c)){
                    mapSubordination.get(sub.Credit_App__c).add(sub);
                }else{
                    list<Subordination__c> lsub = new list<Subordination__c>();
                    lsub.add(sub);
                    mapSubordination.put(sub.Credit_App__c, lsub);
                }
            }            

            //Credit Decision information. Bring latest Credit Decision created.
            list<Credit_Decision__c> listCD = [SELECT Id,Name,Decision_Amount__c,Decision_Date__c,Credit_App__c, CurrencyIsoCode
                                               from Credit_Decision__c where Credit_App__c IN :caIdSet 
                                               order by Decision_Date__c desc limit 50000];
            for(Credit_Decision__c cd: listCD){
                if(!mapCreditDecision.containsKey(cd.Credit_App__c)){
                    mapCreditDecision.put(cd.Credit_App__c, cd);
                }
            }

            //Credit Asset - All
            list<Credit_Asset__c> listCA = [Select id, name, Serial_Number__c, VIN__c, Credit_App__c 
                                            From Credit_Asset__c Where Credit_App__c IN :caIdSet
                                            limit 50000];
            for(Credit_Asset__c ca: listCA){
                if(mapCreditAsset.containsKey(ca.Credit_App__c)){
                    mapCreditAsset.get(ca.Credit_App__c).add(ca);
                }else{
                    list<Credit_Asset__c> lca = new list<Credit_Asset__c>();
                    lca.add(ca);
                    mapCreditAsset.put(ca.Credit_App__c, lca);
                }
            }            


        }
    }

    //Wrapper class to wrap up the data.
    public class reportWrapper{
        public Credit_App__c capp{get;set;}
        public list<Lien_Search__c> ls{get;set;}
        public Credit_Decision__c cd{get;set;}
        public list<Credit_Asset__c> ca{get;set;}
        public list<Subordination__c> sub{get;set;}
        public integer daysPending{get;set;}
        public Deal__c deals{get;set;}
        public string custName{get;set;}
        public String convertedDecisionAmount{get;set;}
        public String CurrencyIsoCode{get;set;}

        public reportWrapper(id caId){
            system.debug('Check 4.0 :::');
            try{

                system.debug('Check 4.1 :::');
                custName = (mapCredApp.get(caId).customer_name__r.Name != NULL)? mapCredApp.get(caId).customer_name__r.Name: mapCredApp.get(caId).Prospect__c;
                system.debug('Check 4.2 :::');

                capp = mapCredApp.get(caId);

                if(mapDeal.containsKey(caId) && (mapDeal.get(caId).Deal_Received_Date__c) <> NULL)
                    daysPending = mapDeal.get(caId).Deal_Received_Date__c.date().daysBetween(date.Today());

                if(mapLienSearch.containsKey(caId) && mapSubordination.containsKey(caId)){
                    ls = mapLienSearch.get(caId);
                    if(mapSubordination.get(caId) != null)
                    sub = mapSubordination.get(caId);               
                }

                if(mapCreditDecision.containsKey(caId)){
                    cd = mapCreditDecision.get(caId);
                        if(cd.Decision_Amount__c != null){
                            convertedDecisionAmount = String.valueOf(cd.Decision_Amount__c);
                            String s = ( Decimal.valueOf(convertedDecisionAmount==null||convertedDecisionAmount.trim()==''?'0':convertedDecisionAmount).setScale(2) + 0.001 ).format();
                            convertedDecisionAmount = s.substring(0,s.length()-1);
                            CurrencyIsoCode = cd.CurrencyIsoCode;
                        }
                }

                if(mapCreditAsset.containsKey(caId))
                    ca = mapCreditAsset.get(caId);

                deals = mapDeal.get(caId);
            }catch(Exception e){
            }
        }
    }
}