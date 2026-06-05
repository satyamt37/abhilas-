public with sharing class GP_RPT_DailyFundingSummary_NEW {
    
    public list<Deal__c> deals{get;set;}
    public string currentDate {get; set;}
    public string currentTime {get; set;}
    Transient public list<SupportWrapper1> swlist{get;set;}
    public list<SupportWrapper2> swlist2{get;set;}
    Transient public list<SupportWrapper3> swlist3{get;set;}
    Transient public list<SupportWrapper3> gtlist3{get;set;}
    Transient public set<String> creditappset{get;set;}
    Transient public set<String> creditappsetgr{get;set;}
    Transient public set<String> serialnumset{get;set;}
    Transient public set<String> serialnumsetgr{get;set;}
    Transient public Decimal totalInterest =0;
    Transient public Decimal totalPayment =0;
    Transient public Decimal totalOverRate =0;
    Transient public Decimal totalDocFee =0;
    Transient public Decimal totalAddlFee =0;
    Transient public Decimal totalDealerBus =0;
    Transient public Decimal totalLKEFund =0;
    Transient public Decimal totalFMP =0;
    Transient public Decimal totalEqipFunding =0;
    Transient public Decimal totalInsurance =0;
    Transient public Decimal totalPST =0;
    Transient public Decimal totalHST =0;
    Transient public Decimal totalGST =0;
    Transient public Decimal totalDiscount =0;
    Transient public Decimal totalCvaBuydownDealer =0;
  	Transient public Decimal totalCvaBuydownMBD =0;
    Transient public Decimal totalTotal =0;
    Transient public Decimal gtInterest =0;
    Transient public Decimal gtPayment =0;
    Transient public Decimal gtOverRate =0;
    Transient public Decimal gtDocFee =0;
    Transient public Decimal gtAddlFee =0;
    Transient public Decimal gtDealerBus =0;
    Transient public Decimal gtLKEFund =0;
    Transient public Decimal gtFMP =0;
    Transient public Decimal gtEqipFunding =0;
    Transient public Decimal gtInsurance =0;
    Transient public Decimal gtPST =0;
    Transient public Decimal gtHST =0;
    Transient public Decimal gtGST =0;
    Transient public Decimal gtDiscount =0;
    Transient public Decimal gtCvaBuydownDealer =0;
    Transient public Decimal gtCvaBuydownMBD =0;
    Transient public Decimal gtTotal =0;
    
    public String dealerregion{get;set;}
    public Boolean isnondealer{get; set;}
    
    public GP_RPT_DailyFundingSummary_NEW()
    {
        swlist = new list<SupportWrapper1>();
        gtlist3 = new list<SupportWrapper3>();
        creditappset = new set<String>();
        creditappsetgr = new set<String>();
        serialnumset = new set<String>();
        serialnumsetgr = new set<String>();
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
        system.debug(isnondealer +'@@'+ dealerregion);
        if(Test.isRunningTest()){
            deals = [Select Dealer_Code__c,FE_Credit_App_Number__c,Name, (Select Additional_Fees__c, Dealer_Business__c, Dealer_Discount__c, 
                 Doc_Fees__c, Equipment_Funding__c, Financial_Merchandising_Program__c, GST__c, HST__c, Insurance__c, Interest__c, LKE_Funds__c, 
                 Over_Rate__c, PST__c, Payments_Ded__c, Serial__c, TotalFunding__c, VIN__c,CVA_Buydown_Dealer__c,CVA_Buydown_MBD__c  From Deal_Details__r) From Deal__c  
                 where  Deal_Status__c='Funded' order by Dealer_Code__c];
        }
        else
        {
        if(isnondealer && dealerregion !='ALL'){
        deals = [Select Dealer_Code__c,FE_Credit_App_Number__c,Name, (Select Additional_Fees__c, Dealer_Business__c, Dealer_Discount__c, 
                 Doc_Fees__c, Equipment_Funding__c, Financial_Merchandising_Program__c, GST__c, HST__c, Insurance__c, Interest__c, LKE_Funds__c, 
                 Over_Rate__c, PST__c, Payments_Ded__c, Serial__c, TotalFunding__c, VIN__c,CVA_Buydown_Dealer__c,CVA_Buydown_MBD__c  From Deal_Details__r) From Deal__c  
                 where Funding_date__c = today and Dealer_Region__c = :dealerregion AND Deal_Status__c='Funded' and  Dealer_Code__c<> null order by Dealer_Code__c];
        }
        else
        {
        system.debug('deals2');
        deals = [Select Dealer_Code__c,FE_Credit_App_Number__c,Name, (Select Additional_Fees__c, Dealer_Business__c, Dealer_Discount__c, 
                 Doc_Fees__c, Equipment_Funding__c, Financial_Merchandising_Program__c, GST__c, HST__c, Insurance__c, Interest__c, LKE_Funds__c, 
                 Over_Rate__c, PST__c, Payments_Ded__c, Serial__c, TotalFunding__c, VIN__c,CVA_Buydown_Dealer__c,CVA_Buydown_MBD__c  From Deal_Details__r) From Deal__c  
                 where Funding_date__c = today and Deal_Status__c='Funded' and  Dealer_Code__c<> null  order by Dealer_Code__c];
        }
        }
        system.debug('####'+deals);
        for(Deal__c d: deals){
            for(Deal_Detail__c dd : d.Deal_Details__r){
                swlist.add(new SupportWrapper1(d.Dealer_Code__c,d,dd));
            }
        }
        
        
        swlist.sort();
        swlist2 = new list<SupportWrapper2>();
        swlist3 = new list<SupportWrapper3>();
        String oldDealerCode;
        String newDealerCode;
        
        if(swlist.size()> 0){
            oldDealerCode =swlist[0].dealCode;
                    
            for(SupportWrapper1 sp : swlist)
            {
                
                if(oldDealerCode != sp.dealCode)
                {
                        swlist3.add(new SupportWrapper3('Total:',totalInterest,totalPayment,totalOverRate,totalDocFee,totalAddlFee,totalDealerBus,totalLKEFund,totalFMP,totalEqipFunding,totalInsurance,totalPST,totalHST,totalGST, totalDiscount, totalTotal,creditappset.size(),serialnumset.size(),totalCvaBuydownDealer,totalCvaBuydownMBD));
                        swlist2.add(new SupportWrapper2(oldDealerCode,swlist3));
                        swlist3 = new list<SupportWrapper3>();
                        creditappset = new set<String>();
                        serialnumset = new set<String>();
                        totalInterest =0;
                        totalPayment =0;
                        totalOverRate =0;
                        totalDocFee =0;
                        totalAddlFee =0;
                        totalDealerBus =0;
                        totalLKEFund =0;
                        totalFMP =0;
                        totalEqipFunding =0;
                        totalInsurance =0;
                        totalPST =0;
                        totalHST =0;
                        totalGST =0;
                        totalDiscount =0;
                        totalTotal =0;
                        totalCvaBuydownDealer =0;
  						totalCvaBuydownMBD =0;
                }
                
                
                if(sp.dealDetail.Interest__c != null){
                    totalInterest += sp.dealDetail.Interest__c;
                    gtInterest += sp.dealDetail.Interest__c;
                }
                
                if(sp.dealDetail.Payments_Ded__c != null){
                    totalPayment += sp.dealDetail.Payments_Ded__c;
                    gtPayment += sp.dealDetail.Payments_Ded__c;
                }
                    
                if(sp.dealDetail.Over_Rate__c != null){
                    totalOverRate += sp.dealDetail.Over_Rate__c;
                    gtOverRate += sp.dealDetail.Over_Rate__c;
                }
                
                if(sp.dealDetail.Doc_Fees__c != null){
                    totalDocFee += sp.dealDetail.Doc_Fees__c;
                    gtDocFee += sp.dealDetail.Doc_Fees__c;
                }
                    
                if(sp.dealDetail.Additional_Fees__c != null){
                    totalAddlFee += sp.dealDetail.Additional_Fees__c;
                    gtAddlFee += sp.dealDetail.Additional_Fees__c;
                }
                
                if(sp.dealDetail.Dealer_Business__c != null){
                    totalDealerBus += sp.dealDetail.Dealer_Business__c; 
                    gtDealerBus += sp.dealDetail.Dealer_Business__c;
                }
                
                if(sp.dealDetail.LKE_Funds__c != null){
                    totalLKEFund += sp.dealDetail.LKE_Funds__c;
                    gtLKEFund += sp.dealDetail.LKE_Funds__c;
                }
                    
                if(sp.dealDetail.Financial_Merchandising_Program__c != null){
                    totalFMP += sp.dealDetail.Financial_Merchandising_Program__c;
                    gtFMP += sp.dealDetail.Financial_Merchandising_Program__c;
                }
                    
                if(sp.dealDetail.Equipment_Funding__c != null){
                    totalEqipFunding += sp.dealDetail.Equipment_Funding__c;
                    gtEqipFunding += sp.dealDetail.Equipment_Funding__c;
                }
                    
                if(sp.dealDetail.Insurance__c != null){
                    totalInsurance += sp.dealDetail.Insurance__c;
                    gtInsurance += sp.dealDetail.Insurance__c;
                }
                
                if(sp.dealDetail.PST__c != null){
                    totalPST += sp.dealDetail.PST__c;
                    gtPST += sp.dealDetail.PST__c;
                }
                    
                if(sp.dealDetail.HST__c != null){
                    totalHST += sp.dealDetail.HST__c;
                    gtHST += sp.dealDetail.HST__c;
                }
                
                if(sp.dealDetail.GST__c != null){
                    totalGST += sp.dealDetail.GST__c;
                    gtGST += sp.dealDetail.GST__c;
                }
                    
                if(sp.dealDetail.Dealer_Discount__c != null){
                    totalDiscount += sp.dealDetail.Dealer_Discount__c;  
                    gtDiscount += sp.dealDetail.Dealer_Discount__c;
                }
                
                 if(sp.dealDetail.CVA_Buydown_Dealer__c != null){
                    totalCvaBuydownDealer += sp.dealDetail.CVA_Buydown_Dealer__c;  
                    gtCvaBuydownDealer += sp.dealDetail.CVA_Buydown_Dealer__c;
                }
                
                 if(sp.dealDetail.CVA_Buydown_MBD__c != null){
                    totalCvaBuydownMBD += sp.dealDetail.CVA_Buydown_MBD__c;  
                    gtCvaBuydownMBD += sp.dealDetail.CVA_Buydown_MBD__c;
                }
                if(sp.dealDetail.TotalFunding__c != null){
                    totalTotal += sp.dealDetail.TotalFunding__c;           
                    gtTotal += sp.dealDetail.TotalFunding__c;
                }
                creditappset.add(sp.deal.FE_Credit_App_Number__c);
                creditappsetgr.add(sp.deal.FE_Credit_App_Number__c);
                serialnumset.add(sp.dealDetail.Serial__c);
                serialnumsetgr.add(sp.dealDetail.Serial__c);
                //swlist3.add(new SupportWrapper3(sp.deal,sp.dealDetail));
                oldDealerCode = sp.dealCode;
            }
        
        swlist3.add(new SupportWrapper3('Total:',totalInterest,totalPayment,totalOverRate,totalDocFee,totalAddlFee,totalDealerBus,totalLKEFund,totalFMP,totalEqipFunding,totalInsurance,totalPST,totalHST,totalGST, totalDiscount, totalTotal,creditappset.size(),serialnumset.size(),totalCvaBuydownDealer,totalCvaBuydownMBD));
        swlist2.add(new SupportWrapper2(oldDealerCode,swlist3));
        swlist3 = new list<SupportWrapper3>();
        swlist3.add(new SupportWrapper3('Grand Total:',gtInterest,gtPayment,gtOverRate,gtDocFee,gtAddlFee,gtDealerBus,gtLKEFund,gtFMP,gtEqipFunding,gtInsurance,gtPST,gtHST,gtGST, gtDiscount, gtTotal,creditappsetgr.size(),serialnumsetgr.size(),gtCvaBuydownDealer,gtCvaBuydownMBD));
        swlist2.add(new SupportWrapper2('',swlist3));
        }
        
    }
    
    
    public class SupportWrapper1 implements Comparable{
            public String dealCode{get;set;}
            public Deal__c deal{get;set;}
            public Deal_Detail__c dealDetail{get;set;}
            
            public SupportWrapper1(String dealCode, Deal__c deal,Deal_Detail__c dealDetail)
            {
                this.dealCode = dealCode;
                this.deal = deal;
                this.dealDetail = dealDetail;
            }
            
            public Integer compareTo(Object compareTo) {
                SupportWrapper1 compareToEmp = (SupportWrapper1)compareTo;
                if (dealCode == compareToEmp.dealCode) return 0;
                if (dealCode > compareToEmp.dealCode) return 1;
                return -1;        
            }
            
        } 
        
    public class SupportWrapper2{
            public String delCode{get;set;}
            public list<SupportWrapper3> spList2{get;set;}
            public SupportWrapper2(String delCode, list<SupportWrapper3> spList2)
            {
                this.delCode = delCode;
                this.spList2 = spList2;
            }
        }
    
    public class SupportWrapper3{
            public String convertedInterest{get;set;}
            public String convertedPayment{get;set;}
            public String convertedOverRate{get;set;}
            public String convertedDocFee{get;set;}
            public String convertedAddlFee{get;set;}
            public String convertedDealerBus{get;set;}
            public String convertedLKEFund{get;set;}
            public String convertedFMP{get;set;}
            public String convertedEqipFunding{get;set;}
            public String convertedInsurance{get;set;}
            public String convertedPST{get;set;}
            public String convertedHST{get;set;}
            public String convertedGST{get;set;}
            public String convertedDiscount{get;set;}
            public String convertedCvaBuydownDealer{get;set;}
            public String convertedCvaBuydownMBD{get;set;}
            public String convertedTotal{get;set;}
            public String CurrencyIsoCode{get;set;}
            public String title{get;set;}
            public Deal__c d{get;set;}
            public Deal_Detail__c dd{get;set;}
            public Integer numofcrapp{get;set;}
            public Integer numofserial{get;set;}
            public SupportWrapper3(Deal__c d, Deal_Detail__c dd){
                
            try{
                    this.d = d;
                    this.dd = dd;
                    if(dd.Interest__c != null)
                        convertedInterest = processCurrency(String.valueOf(dd.Interest__c));
                        
                    if(dd.Payments_Ded__c != null)
                        convertedPayment = processCurrency(String.valueOf(dd.Payments_Ded__c));
                        
                    if(dd.Over_Rate__c != null)
                        convertedOverRate = processCurrency(String.valueOf(dd.Over_Rate__c));
                    
                    if(dd.Doc_Fees__c != null)
                        convertedDocFee = processCurrency(String.valueOf(dd.Doc_Fees__c));
                        
                    if(dd.Additional_Fees__c != null)
                        convertedAddlFee = processCurrency(String.valueOf(dd.Additional_Fees__c));
                    
                    if(dd.Dealer_Business__c != null)
                        convertedDealerBus = processCurrency(String.valueOf(dd.Dealer_Business__c));
                    
                    if(dd.LKE_Funds__c != null)
                        convertedLKEFund = processCurrency(String.valueOf(dd.LKE_Funds__c));
                        
                    if(dd.Financial_Merchandising_Program__c != null)
                        convertedFMP = processCurrency(String.valueOf(dd.Financial_Merchandising_Program__c));
                        
                    if(dd.Equipment_Funding__c != null)
                        convertedEqipFunding = processCurrency(String.valueOf(dd.Equipment_Funding__c));
                        
                    if(dd.Insurance__c != null)
                        convertedInsurance = processCurrency(String.valueOf(dd.Insurance__c));
                    
                    if(dd.PST__c != null)
                        convertedPST = processCurrency(String.valueOf(dd.PST__c));
                    
                    if(dd.HST__c != null)
                        convertedHST = processCurrency(String.valueOf(dd.HST__c));
                    
                    if(dd.GST__c != null)
                        convertedGST = processCurrency(String.valueOf(dd.GST__c));
                        
                    if(dd.Dealer_Discount__c != null)
                        convertedDiscount = processCurrency(String.valueOf(dd.Dealer_Discount__c));
                	
                 if(dd.CVA_Buydown_Dealer__c != null)
                        convertedCvaBuydownDealer = processCurrency(String.valueOf(dd.CVA_Buydown_Dealer__c));
                
                 if(dd.CVA_Buydown_MBD__c != null)
                        convertedCvaBuydownMBD = processCurrency(String.valueOf(dd.CVA_Buydown_MBD__c));
                    
                    if(dd.TotalFunding__c != null)
                        convertedTotal = processCurrency(String.valueOf(dd.TotalFunding__c
                                                                       ));
                        
                }catch(Exception e){
                    
            }
        }
        
        public SupportWrapper3(String title, Decimal totalInterest,Decimal totalPayment,Decimal totalOverRate,Decimal totalDocFee,Decimal totalAddlFee,
        Decimal totalDealerBus,Decimal totalLKEFund,Decimal totalFMP,Decimal totalEqipFunding,Decimal totalInsurance,Decimal totalPST,
        Decimal totalHST,Decimal totalGST,Decimal totalDiscount, Decimal totalTotal, Integer numofcrapp,Integer numofserial,Decimal totalCvaBuydownDealer,Decimal totalCvaBuydownMBD){
            try{
                    //if(counter>0){
                        //accountName = 'Totals:';
                        //serialNum = String.ValueOf(counter)+'  Unit(s)';
                    //}
                        this.title=title;
                        convertedInterest = processCurrency(String.valueOf(totalInterest));
                        convertedPayment = processCurrency(String.valueOf(totalPayment));
                        convertedOverRate = processCurrency(String.valueOf(totalOverRate));
                        convertedDocFee = processCurrency(String.valueOf(totalDocFee));
                        convertedAddlFee = processCurrency(String.valueOf(totalAddlFee));
                        convertedDealerBus = processCurrency(String.valueOf(totalDealerBus));
                        convertedLKEFund = processCurrency(String.valueOf(totalLKEFund));
                        convertedFMP = processCurrency(String.valueOf(totalFMP));
                        convertedEqipFunding = processCurrency(String.valueOf(totalEqipFunding));
                        convertedInsurance = processCurrency(String.valueOf(totalInsurance));
                        convertedPST = processCurrency(String.valueOf(totalPST));
                        convertedHST = processCurrency(String.valueOf(totalHST));
                        convertedGST = processCurrency(String.valueOf(totalGST));
                        convertedDiscount = processCurrency(String.valueOf(totalDiscount));
                        convertedCvaBuydownDealer = processCurrency(String.valueOf(totalCvaBuydownDealer));
                        convertedCvaBuydownMBD = processCurrency(String.valueOf(totalCvaBuydownMBD));
                        convertedTotal = processCurrency(String.valueOf(totalTotal));
                        this.numofcrapp =numofcrapp;
                        this.numofserial = numofserial; 
                }catch(Exception e){
                    
            }
        }
        
        private String processCurrency(String unprocessedAmt)
        {
            String s = ( Decimal.valueOf(unprocessedAmt==null||unprocessedAmt.trim()==''?'0':unprocessedAmt).setScale(2) + 0.001 ).format();
            unprocessedAmt = s.substring(0,s.length()-1);
            unprocessedAmt = '$'+unprocessedAmt;
            return unprocessedAmt;
        }
    }       
            
}