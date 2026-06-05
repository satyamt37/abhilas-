/****************************************************************************************************
 *  Description: Pending Funding report controller.
 *  Created By: Infosys Ltd
 *  Created Date: 05/06/2014
 *  Revision History:
 *  Date        Modified by     Modification Details
 *  05/06/2014  Infosys Ltd.    Created. 
 ****************************************************************************************************/
public with sharing class RPT_PendingFunding_NEW {    
    //Class variables declaration used in Visualforce page.       
    public list<reportWrapper> listRW{get;set;}
    public string currentDate {get; set;}
    public string currentTime {get; set;}
    public boolean logincountry {get; set;}
    
    //Class variables declaration
    //static map<id,Deal> mapDeal;
    static map<id, list<Deal_Detail__c>> mapDeal_Detail = new map<id, list<Deal_Detail__c>>();
    
    public static Decimal total = 0;
    static map<id, Deal__c> mapDeal = new map<id, Deal__c>();
    public String dealerregion{get;set;}
    public Boolean isnondealer{get; set;}   
    public static final String RETAIL = 'Retail';
    public static final String CORPORATE_ACCOUNTS = 'Corporate Accounts';
    public static String currentUserCountry { get; set; }
    //Contructor to build data for report Visualforce page.
    public RPT_PendingFunding_NEW(){
        listRW = new list<reportWrapper>();
        try{
            logincountry = CheckLoginUserCountry();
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
            system.debug('isnondealer:::::::::::::::::::'+isnondealer);
            system.debug('dealerregion:::::::::::::::::::'+dealerregion);
            Map<Id,Deal__c> mapDealQry = new map<id, Deal__c>();
            if(isnondealer && dealerregion!='ALL'){//First_Customer_Interaction_Date__c
            mapDealQry =new map<id, Deal__c> ([Select id, Name, Business_Division__c, Count_of_Pending_Reaosn__c,CurrencyIsoCode,Dealer_Code__c,Decision_Amount__c,
                                               DealerSalesRep__c,Report_Customer_Name__c,Doc_Generated_Date__c,
                                               CS_Transaction_ID__c,Deal_Received_Date__c, CO_Number__c,Total_Deal_Funding_Amount__c,
                                               (Select id, Name, Responsible_Party__c , Delivery_Date__c, Pending_Reason__c,
                                                Comments__c, Date_Requested__c, Date_Received__c
                   From Pending_Reasons__r Where Date_Received__c = NULL) 
                    From Deal__c  Where Source_System__c='CS' and Dealer_Region__c = :dealerregion and 
                                               deal_status__c IN ('Pending', 'Document Audit') and 
                                               Credit_Decision_Notification_Date__c =  LAST_N_DAYS:200 order by Dealer_Code__c,DealerSalesRep__c,Deal_Received_Date__c asc]);
            }
            else
            {
             mapDealQry = new map<id, Deal__c> ([Select id, Name, Business_Division__c, Decision_Amount__c,Count_of_Pending_Reaosn__c,CurrencyIsoCode,Dealer_Code__c,DealerSalesRep__c,Report_Customer_Name__c,Doc_Generated_Date__c,CS_Transaction_ID__c,Deal_Received_Date__c,Total_Deal_Funding_Amount__c, CO_Number__c, (Select id, Name, Responsible_Party__c , Delivery_Date__c, Pending_Reason__c, Comments__c, Date_Requested__c, Date_Received__c 
                   From Pending_Reasons__r Where Date_Received__c = NULL) 
                    From Deal__c  Where Source_System__c='CS' and deal_status__c IN ('Pending', 'Document Audit')
                    and  Credit_Decision_Notification_Date__c =  LAST_N_DAYS:200 order by Dealer_Code__c,DealerSalesRep__c ,Deal_Received_Date__c asc limit 50000]);
            }
            
            system.debug('mapDealQry::::::::'+mapDealQry);
            for(Deal__c d: mapDealQry.values()){
                if(d.Pending_Reasons__r.size() > 0){
                    mapDeal.put(d.Id, d);
                }           
            }
            for(Deal__c d: mapDealQry.values()){
                total = d.Decision_Amount__c;
            }
            set<id> caIdSet = mapDeal.keySet();
            childRecords cr = new childRecords();
            cr.childList(caIdSet);
            for(Id ca: caIdSet){
                		//listRW.add(new reportWrapper(ca));  Old design 
                        List<Pending_Reason__c> prLst = mapDeal.get(ca).Pending_Reasons__r;
                        for(Pending_Reason__c  p: prLst){
                        	listRW.add(new reportWrapper(mapDeal.get(ca),p));
                        }
            }
            if(currentUserCountry == 'US'){
                listRw.sort();
            }
        }catch(Exception e){
            System.debug('exception:'+e.getStackTraceString());
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR,'No records to display in the report'));
        }

        if(total>0){
            String s = ((Decimal.valueOf(String.valueOf(total)==null||String.valueOf(total).trim()==''?'0':String.valueOf(total)).setScale(2) + 0.001 ).format());
            s  = s.substring(0,s.length()-1);
            listRW.add(new reportWrapper('Total:','$'+ s));
        }
    }

    public with sharing  class childRecords{     
        public void childList(set<id> caIdSet){
            list<Deal_Detail__c> listCA = [Select id, name, Serial__c, VIN__c,Deal__c,Model__c  From Deal_Detail__c Where Deal__c IN :caIdSet
                                            limit 50000];
            for(Deal_Detail__c ca: listCA){
                if(mapDeal_Detail.containsKey(ca.Deal__c)){
                    mapDeal_Detail.get(ca.Deal__c).add(ca);
                }else{
                    list<Deal_Detail__c> lca = new list<Deal_Detail__c>();
                    lca.add(ca);
                    mapDeal_Detail.put(ca.Deal__c, lca);
                }
            }
            system.debug('mapDeal_Detail with model'+mapDeal_Detail);
            system.debug('mapDeal_Detail size'+mapDeal_Detail.size());
        }
    }

    //Wrapper class to wrap up the data.
    public class reportWrapper implements Comparable{
        public Opportunity  capp{get;set;}
        public Deal__c d{get;set;}
        public list<Deal_Detail__c> ca{get;set;}
        public list<Deal_Detail__c> dealDetail{get;set;}
        public integer daysPending{get;set;}
        public string csTrx{get;set;}
        public String customerName{get;set;}
        public Datetime recDate{get;set;}
		public String serNum{get;set;}
        public String modelNum{get;set;}
        public String vinNum{get;set;}
        public String coNum{get;set;}
        public string responsibleParty{get;set;}
        public String reason{get;set;}
        public String comment{get;set;}
		public String dealerRep{get;set;}
		public Decimal decisionAmt{get;set;}
        public Datetime dateRequested{get;set;}
        public Datetime dateReceived{get;set;}
        public String dealerCode{get;set;}
        public string custName{get;set;}
        public String convertedDecisionAmount{get;set;}
        public String CurrencyIsoCode{get;set;}
        public reportWrapper(String custName1, String totalamt){
            this.custName = custName1;
            this.convertedDecisionAmount = String.valueOf(totalamt);
        }
        //New Design
        public reportWrapper(Deal__c dealRec, Pending_Reason__c p){
                    this.d = dealRec;
                    csTrx = dealRec.CS_Transaction_ID__c;
                    customerName= dealRec.Report_Customer_Name__c;
                    recDate= dealRec.Deal_Received_Date__c;
                    coNum= dealRec.CO_Number__c;
            		dealerRep= dealRec.DealerSalesRep__c;
                    responsibleParty = p.Responsible_Party__c;
                    reason = p.Pending_Reason__c;
                    comment= p.Comments__c;
                    dateRequested = p.Date_Requested__c;
                    dateReceived = p.Date_Received__c;
					decisionAmt= dealRec.Decision_Amount__c;                    
            		dealerCode= dealRec.Dealer_Code__c;            
            		CurrencyIsoCode =dealRec.CurrencyIsoCode;
            		if(dealRec.Deal_Received_Date__c<>null)
            			daysPending = dealRec.Deal_Received_Date__c.date().daysBetween(date.Today());
                       
            	if(mapDeal_Detail.containsKey(dealRec.Id)){
						ca = mapDeal_Detail.get(dealRec.Id);
						system.debug('ca:::::::::'+ca);
                    	serNum ='';vinNum='';
						for(Deal_Detail__c c:ca){
							system.debug('ser:::::::::'+c.Serial__c);
							if(c.Serial__c!=null)
								serNum = serNum +', '+(wrapstring(c.Serial__c));
							if(c.VIN__c!=null)
								vinNum = vinNum +', '+ (wrapstring(c.VIN__c));
                            if(c.Model__c!=null)
                                modelNum=c.Model__c;
							}
                    		if(serNum.length()>0)
                    		serNum = serNum.substring(1, serNum.length() );
                    		if(vinNum.length()>0)
                    		vinNum = vinNum.substring(1, vinNum.length() );
                    	
						 }
               }
       /*  old design
        
        public reportWrapper(id caId){
            try{
                customizedserialnum = new list<String>();
                customizedvin = new list<String>();
                //custName = mapCredApp.get(caId).Account.Name;
                //capp = mapCredApp.get(caId);

                if(mapDeal.containsKey(caId) && (mapDeal.get(caId).Deal_Received_Date__c) <> NULL)
                    daysPending = mapDeal.get(caId).Deal_Received_Date__c.date().daysBetween(date.Today());
                deals = mapDeal.get(caId);
                prstring ='<table>';
                CurrencyIsoCode =deals.CurrencyIsoCode;
                //CurrencyIsoCode,Dealer_Code__c,Report_Customer_Name__c,Doc_Generated_Date__c,CS_Transaction_ID__c, Dealer_Rep__c,Deal_Received_Date__c
                if(deals.Pending_Reasons__r.size()>0){
                    for(Pending_Reason__c p: deals.Pending_Reasons__r){
                        prstring = prstring + '<tr>';
                        prstring = prstring + '<td>' +p.Responsible_Party__c + '</td>'; 
                        prstring = prstring + '<td><b>Reason:</b>' +p.Pending_Reason__c + '<br/>' + '<b>Comments:</b>' +p.Comments__c + '</td>';
                        prstring = prstring + '</tr>';
                    }
                }
                if(mapDeal_Detail.containsKey(caId)){
                    ca = mapDeal_Detail.get(caId);
                    system.debug('ca:::::::::'+ca);
                for(Deal_Detail__c c:ca){
                    system.debug('ser:::::::::'+c.Serial__c);
                    if(c.Serial__c!=null)
                        customizedserialnum.add(wrapstring(c.Serial__c));
                    if(c.VIN__c!=null)
                        customizedvin.add(wrapstring(c.VIN__c));
                    }
                 }
            }catch(Exception e){
            }
        }*/
        public Integer compareTo(Object compareTo) {
            reportWrapper compareToEmp = (reportWrapper)compareTo;
            if (this.d.Business_Division__c == RETAIL &&  compareToEmp.d.Business_Division__c != RETAIL){return -1;} 
            else if (this.d.Business_Division__c != RETAIL &&  compareToEmp.d.Business_Division__c == RETAIL){return 1;} 
            else if (this.d.Business_Division__c == CORPORATE_ACCOUNTS &&  compareToEmp.d.Business_Division__c != CORPORATE_ACCOUNTS){return -1;} 
            else if (this.d.Business_Division__c != CORPORATE_ACCOUNTS &&  compareToEmp.d.Business_Division__c == CORPORATE_ACCOUNTS){return 1;} 
            else {return (this.d.Business_Division__c != null && compareToEmp.d.Business_Division__c != null) ? this.d.Business_Division__c.compareTo(compareToEmp.d.Business_Division__c) : 1; }
          }
        public String wrapstring(String serial){
            String newsrial='';
            system.debug('serial:::::::::::::::::::'+ serial);
            if(serial.length()<=17){
                newsrial = serial;
            }
            else
            {
                do {
                     newsrial = newsrial + serial.subString(0,17) +'<br/>';
                     serial = serial.substring(17,serial.length());
                    } while (serial.length()>17);
                newsrial = newsrial + serial;
            }
            return newsrial;
        }
    }
    public static boolean CheckLoginUserCountry()
   {
    List<User> usrlst = New List<User>();
    Id usrid=UserInfo.getUserId() ;
     usrlst=[SELECT Id, Name,Portal_Locale__c,Country__c,Portal_Country__c,email,MobilePhone FROM User WHERE id =:usrid];
     currentUserCountry =usrlst[0].Portal_Country__c;
        boolean currentUserResult=false;
        if(currentUserCountry=='US')
        {
           currentUserResult=false;
        }
        else if(currentUserCountry=='CA'){
            currentUserResult=true;
        }
        System.debug('log in country '+currentUserResult);
        return currentUserResult;
    }
}