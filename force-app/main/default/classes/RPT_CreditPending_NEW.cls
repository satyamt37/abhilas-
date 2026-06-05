/****************************************************************************************************
*  Description: Credit Pending report controller.
*  Created By: Infosys Ltd
*  Created Date: 05/13/2014
*  Revision History:
*  Date        Modified by     Modification Details
*  05/06/2014  Infosys Ltd.    Created.
****************************************************************************************************/
public with sharing class RPT_CreditPending_NEW  {    
    //Class variables declaration used in Visualforce page.
    public List<reportWrapper> listRW{get;set;}
    public Integer distictCreditApp{get;set;}
    public decimal totalAmountRequested{get;set;}
    public decimal avgPendingDays{get;set;}
    
    //Class variables declaration
    static map<id, Credit_App__c> mapCredApp;
    static map<id, Credit_App__c> mapCredAppFinal = new map<id, Credit_App__c>();
    static map<id, Deal__c> mapDeal = new map<id, Deal__c>(); 
    static map<id, list<Case>> mapCase = new map<id, list<Case>>();
    static list<Case> caseList = new list<Case>();
    static map<id, list<Credit_Asset__c>> mapCreditAsset = new map<id, list<Credit_Asset__c>>(); 
    
    public string currentDate {get; set;}
  public string currentTime {get; set;}
  
  public String dealerregion{get;set;}
  public Boolean isnondealer{get; set;}
  
    //Custom exception declaration.
    public class customException extends Exception{}
    
    //Contructor to build data for report Visualforce page.
    public RPT_CreditPending_NEW(){
      
      currentDate =  AdminUtility.getCurrentDate();
    currentTime =  datetime.now().format('HH:mm:ss');
      
      if(ApexPages.currentPage().getParameters().get('isnondealer') != null){

        isnondealer = Boolean.valueOf(ApexPages.currentPage().getParameters().get('isnondealer'));
        if(isnondealer){
          if(ApexPages.currentPage().getParameters().get('dealerregion') != null)
          {
            dealerregion = ApexPages.currentPage().getParameters().get('dealerregion');
          }
        }
      }
      
        listRW = new list<reportWrapper>();
        try{
          
            Id rtId = UtilityCRMService.getRecordTypeBySobjAndDevName('Credit_App__c', 'Credit_App').id;
            Date todayDate = date.Today();
            system.debug('******isnondealer: ' +isnondealer + '********dealerregion: ' +dealerregion + '***rtId: '+rtId);
            if(isnondealer && dealerregion != 'ALL'){
            mapCredApp = new map<id, Credit_App__c>([SELECT Id, Name,CurrencyIsoCode, Credit_App_Number__c, customer_name__r.Name, Prospect__c, Amount_Requested__c, Dealer_Code__c, Dealer_Name__r.Name, FE_Credit_App_Created_Date__c 
                                From Credit_App__c Where recordTypeId =:rtId AND FE_Credit_App_Created_Date__c = LAST_N_DAYS:120 AND Dealer_Region__c = :dealerregion AND Source_System__c = 'FinancExpress'
                                order by Dealer_Code__c desc limit 50000]);
            }
            else
            {
              mapCredApp = new map<id, Credit_App__c>([SELECT Id, Name,CurrencyIsoCode, Credit_App_Number__c, customer_name__r.Name, Prospect__c, Amount_Requested__c, Dealer_Code__c, Dealer_Name__r.Name, FE_Credit_App_Created_Date__c 
                                From Credit_App__c Where recordTypeId =:rtId AND FE_Credit_App_Created_Date__c = LAST_N_DAYS:120 AND Source_System__c = 'FinancExpress'
                                order by Dealer_Code__c desc limit 50000]);
              
            }
            if(mapCredApp.isEmpty())
                return;
            set<id> caIdSet = mapCredApp.keySet();
            
            list<Deal__c> dList = [Select id, Name, App__c From Deal__c Where App__c IN :caIdSet];
            
            for(Deal__c d: dList){
                if(!mapDeal.containsKey(d.App__c)){
                    mapDeal.put(d.App__c, d);
                }           
            }
            
            childRecords cr = new childRecords();
            cr.childList(caIdSet);      //Call inner class to get related list data using 'without sharing'.
            
            //Wrap the data for Visualforce use.
				system.debug('+++++caseList:' +caseList + '+++++caseList.size(): ' +caseList.size());
            for(Case rec: caseList){
				system.debug('+++++rec.Credit_App__c: ' +rec.Credit_App__c + '+++++rec.KCP_Activities__r.size(): ' +rec.KCP_Activities__r.size());				
                if(!mapDeal.containsKey(rec.Credit_App__c) && rec.KCP_Activities__r.size() > 0){
                   listRW.add(new reportWrapper(rec.Credit_App__c, rec));
                }
            }
            
            calculateTotals();            
            
        }catch(Exception e){
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR,e.getMessage()));
        }
        
    }
    
    //Inner class to get data on without sharing basis.
    private without sharing class childRecords{     
        //Method to get child data.
        private void childList(set<id> caIdSet){            
            list<String> includeKCP = new list<String>{'TM Activity', 'Requested Remarketing Value', 'Requested Financials (EXT)', 'Requested Credit App (EXT)', 'Requested Work on Hand(EXT)', 'Requested References (EXT)', 'Requested Formation Documents/Agreements(EXT)', 'Other Wait (EXT)', 'Engine Utilization Form (EXT)', 'CVT Addendum/Build Sheet (EXT)', 'Requested Industry Story(EXT)', 'Awaiting Customer Response'};
            caseList = [SELECT Id, Type, Credit_App__c, Credit_App__r.Credit_App_Number__c ,Credit_App__r.Dealer_Code__c,Credit_App__r.Dealer_Name__r.Name, ( Select id, Name, Type__c, Description__c, KCP_Activity_Name__c 
                                                    From KCP_Activities__r Where Actual_Start__c <> NULL AND Actual_Completion__c = NULL AND KCP_Activity_Name__c IN :includeKCP) 
                        From Case Where Credit_App__c IN :caIdSet AND Type IN ('Credit Application', 'Credit Rehash') AND Status IN ('Pending') 
                        order by Credit_App__r.Credit_App_Number__c Limit 5000];
                        
            for(list<Credit_Asset__c> listCA : [Select id, name, Serial_Number__c, VIN__c, Credit_App__c From Credit_Asset__c Where Credit_App__c IN :caIdSet]){
              for(Credit_Asset__c rec: listCA){
                  if(mapCreditAsset.containsKey(rec.Credit_App__c)){
                      mapCreditAsset.get(rec.Credit_App__c).add(rec);
                  }else{
                      list<Credit_Asset__c> listRec = new list<Credit_Asset__c>();
                      listRec.add(rec);
                      mapCreditAsset.put(rec.Credit_App__c, listRec);
                  }
              }
            }
        }
    }
    
    private void calculateTotals(){
        decimal tmpAmount = 0;
        decimal tmpPendingDays = 0;
        distictCreditApp = 0;
        totalAmountRequested = 0;
        try{
			system.debug('+++++mapCredAppFinal.size(): ' + mapCredAppFinal.size());
            if(mapCredAppFinal.keySet().size() == 0)
                return;
            for(Credit_App__c rec: mapCredAppFinal.values()){
                distictCreditApp++;
                totalAmountRequested = totalAmountRequested + ((rec.Amount_Requested__c == NULL)? 0:rec.Amount_Requested__c);
                if((rec.FE_Credit_App_Created_Date__c) <> NULL)
                    tmpPendingDays = tmpPendingDays + Date.valueOf(rec.FE_Credit_App_Created_Date__c).daysBetween(date.Today());            
            }
            //AmountRequested = (tmpAmount/distictCreditApp).setScale(2);
            avgPendingDays = (tmpPendingDays/distictCreditApp).setScale(2);
        }catch(Exception e){
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR,e.getMessage()));
        }
    }
    
    public list<reportWrapper> getReportData(){
        list<reportWrapper> reportData = new list<reportWrapper>();
        
        try{
            for(integer i=0; i<1000; i++){
                reportData.add(listRW.get(i));
            }
            reportData.sort();
            return reportData;
        }catch(Exception e){ 
            reportData.sort();
            return reportData;
        }
    }    
    
    //Wrapper class to wrap up the data.
    public class reportWrapper implements Comparable{
        public Credit_App__c capp{get;set;}
        public Case cases{get;set;}
        public list<Credit_Asset__c> ca{get;set;}
        public integer daysPending{get;set;}
        public string custName{get;set;}
        public string cAppNumber{get;set;}
        public string dealerName{get;set;}
        public string amtreq{get;set;}
        
        public reportWrapper(id caId, Case caseRec){
            try{
                custName = (mapCredApp.get(caId).customer_name__r.Name != NULL)? mapCredApp.get(caId).customer_name__r.Name: mapCredApp.get(caId).Prospect__c;
                 
                capp = mapCredApp.get(caId);
                dealerName = capp.Dealer_Name__c;
                cAppNumber = capp.Credit_App_Number__c;
                if((mapCredApp.get(caId).FE_Credit_App_Created_Date__c) <> NULL)
                    daysPending = mapCredApp.get(caId).FE_Credit_App_Created_Date__c.date().daysBetween(date.Today())    ;
                if(mapCreditAsset.containsKey(caId))
                  ca = mapCreditAsset.get(caId);
                cases = caseRec;
                if(capp.Amount_Requested__c > 0)
                {
                  amtreq = processCurrency(String.valueOf(capp.Amount_Requested__c));
          amtreq = capp.CurrencyIsoCode +'  '+ amtreq;
                }
                mapCredAppFinal.put(caId, capp);
            }catch(Exception e){}
        }
        
        private String processCurrency(String unprocessedAmt)
    {
      String s = ( Decimal.valueOf(unprocessedAmt==null||unprocessedAmt.trim()==''?'0':unprocessedAmt).setScale(2) + 0.001 ).format();
      unprocessedAmt = s.substring(0,s.length()-1);
      return unprocessedAmt;
    }
    
        //Method to sort data based on selected fields for sorting.
        public Integer compareTo(Object rwIn){    
            reportWrapper rw = (reportWrapper)rwIn;
            
            try{                    
                return ((cAppNumber <> NULL && rw.cAppNumber <> NULL && cAppNumber < rw.cAppNumber) ? -1:1);
                //return 0;
            }catch(Exception e){
                return -1;
            }
        }        
    }
}