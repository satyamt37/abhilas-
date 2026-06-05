public with sharing class GP_RPT_DailyFundingDetail_NEW {
  
  public list<Deal__c> deals{get;set;}
  public string currentDate {get; set;}
  public string currentTime {get; set;}
  Transient public list<SupportWrapper1> swlist{get;set;}
  public list<SupportWrapper2> swlist2{get;set;}
  Transient public list<SupportWrapper3> swlist3{get;set;}

  public Decimal totalInterest =0;
  public Decimal totalCvaBuydownDealer =0;
  public Decimal totalCvaBuydownMBD =0;
  public Decimal totalPayment =0;
  public Decimal totalOverRate =0;
  public Decimal totalDocFee =0;
  public Decimal totalAddlFee =0;
  public Decimal totalDealerBus =0;
  public Decimal totalLKEFund =0;
  public Decimal totalFMP =0;
  public Decimal totalEqipFunding =0;
  public Decimal totalInsurance =0;
  public Decimal totalPST =0;
  public Decimal totalHST =0;
  public Decimal totalGST =0;
  public Decimal totalDiscount =0;
  public Decimal totalTotal =0;
  public integer counter =0;
  public Boolean last7days {get; set;}
  
  public String dealerregion{get;set;}
  public Boolean isnondealer{get; set;}  
  public String currentUserCountry { get; set; }
  public static final String RETAIL = 'Retail';
  public static final String CORPORATE_ACCOUNTS = 'Corporate Accounts';
  
  public GP_RPT_DailyFundingDetail_NEW(){
    swlist = new list<SupportWrapper1>();
  try{
    currentDate =  AdminUtility.getCurrentDate();
    currentTime =  datetime.now().format('HH:mm:ss');
    
    last7days = Boolean.valueOf(ApexPages.currentPage().getParameters().get('last7days'));
    if(ApexPages.currentPage().getParameters().get('isnondealer') != null){

        isnondealer = Boolean.valueOf(ApexPages.currentPage().getParameters().get('isnondealer'));
        if(isnondealer){
          if(ApexPages.currentPage().getParameters().get('dealerregion') != null)
          {
            dealerregion = ApexPages.currentPage().getParameters().get('dealerregion');
          }
        }
      }
      
      System.debug('dealerregion:'+dealerregion);
    if(isnondealer && dealerregion!='ALL'){
      if(last7Days){
        deals = [Select Dealer_Code__c,Dealer_Region__c, Business_Division__c, CS_Transaction_ID__c, Contract_Number__c, Report_Customer_Name__c, CO_Number__c, Funding_Date__c,CurrencyIsoCode,(Select Additional_Fees__c, Dealer_Business__c, Dealer_Discount__c, 
           Doc_Fees__c, Equipment_Funding__c, Financial_Merchandising_Program__c, GST__c, HST__c, Insurance__c, Interest__c, LKE_Funds__c,CVA_Buydown_Dealer__c,CVA_Buydown_MBD__c,
           Over_Rate__c, PST__c, Payments_Ded__c, Serial__c, TotalFunding__c, VIN__c  From Deal_Details__r) From Deal__c  where Funding_Date__c = LAST_N_DAYS:8
           and  Dealer_Region__c = :dealerregion AND Funding_Date__c < today and Deal_Status__c='Funded' order by Funding_Date__c,Report_Customer_Name__c, CurrencyIsoCode ];
      }
      else{
        deals = [Select Dealer_Code__c,Dealer_Region__c, DealerSalesRep__c, Business_Division__c, CS_Transaction_ID__c, Contract_Number__c, Report_Customer_Name__c, CO_Number__c,Funding_Date__c,CurrencyIsoCode, (Select Additional_Fees__c, Dealer_Business__c, Dealer_Discount__c, 
           Doc_Fees__c, Equipment_Funding__c, Financial_Merchandising_Program__c, GST__c, HST__c, Insurance__c, Interest__c, LKE_Funds__c,CVA_Buydown_Dealer__c,CVA_Buydown_MBD__c,
           Over_Rate__c, PST__c, Payments_Ded__c, Serial__c, TotalFunding__c, VIN__c, Model__c From Deal_Details__r) From Deal__c  where Funding_Date__c = today
             and Dealer_Region__c = :dealerregion AND Deal_Status__c='Funded' order by Dealer_Code__c, Report_Customer_Name__c, CurrencyIsoCode];
      }
    }
    else{
      
      if(last7Days){
        deals = [Select Dealer_Code__c, Dealer_Region__c, Business_Division__c, CS_Transaction_ID__c, Contract_Number__c, Report_Customer_Name__c, CO_Number__c, Funding_Date__c,CurrencyIsoCode,(Select Additional_Fees__c, Dealer_Business__c, Dealer_Discount__c, 
           Doc_Fees__c, Equipment_Funding__c, Financial_Merchandising_Program__c, GST__c, HST__c, Insurance__c, Interest__c, LKE_Funds__c, CVA_Buydown_Dealer__c,CVA_Buydown_MBD__c,
           Over_Rate__c, PST__c, Payments_Ded__c, Serial__c, TotalFunding__c, VIN__c  From Deal_Details__r) From Deal__c  where Funding_Date__c = LAST_N_DAYS:8
           and Funding_Date__c < today and Deal_Status__c='Funded' order by Funding_Date__c,Report_Customer_Name__c, CurrencyIsoCode];
      }
      else{
        deals = [Select Dealer_Code__c, Dealer_Region__c, DealerSalesRep__c, Business_Division__c, CS_Transaction_ID__c, Contract_Number__c, Report_Customer_Name__c, CO_Number__c,Funding_Date__c,CurrencyIsoCode, (Select Additional_Fees__c, Dealer_Business__c, Dealer_Discount__c, 
           Doc_Fees__c, Equipment_Funding__c, Financial_Merchandising_Program__c, GST__c, HST__c, Insurance__c, Interest__c, LKE_Funds__c, CVA_Buydown_Dealer__c,CVA_Buydown_MBD__c,
           Over_Rate__c, PST__c, Payments_Ded__c, Serial__c, TotalFunding__c, VIN__c, Model__c From Deal_Details__r) From Deal__c  where Funding_Date__c = today
            and Deal_Status__c='Funded' order by Dealer_Code__c, Report_Customer_Name__c, CurrencyIsoCode];
      }
    }

    if(currentUserCountry == null){ //27699
      currentUserCountry = GC_Utility.currentUserCountry;
    }
      
    
    for(Deal__c d: deals){
      for(Deal_Detail__c dd : d.Deal_Details__r){
        swlist.add(new SupportWrapper1((d.Funding_Date__c).format('MM/dd/yyyy'),d,dd));
      }
    }
    
    swlist.sort();
    swlist2 = new list<SupportWrapper2>();
    swlist3 = new list<SupportWrapper3>();
    String oldfundingdate;
    String newfundingdate;
    
    if(swlist.size()> 0){
      oldfundingdate = swlist[0].funddate;
      
      for(SupportWrapper1 sp : swlist)
      {
        
        if(oldfundingdate != sp.funddate)
        {
          swlist3.add(new SupportWrapper3('Total:',totalInterest,totalPayment,totalOverRate,totalDocFee,totalAddlFee,totalDealerBus,totalLKEFund,totalFMP,totalEqipFunding,totalInsurance,totalPST,totalHST,totalGST, totalDiscount, totalTotal,0,totalCvaBuydownDealer,totalCvaBuydownMBD));
          swlist2.add(new SupportWrapper2(oldfundingdate,swlist3));
          swlist3 = new list<SupportWrapper3>();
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
        
        if(sp.dd.Interest__c != null){totalInterest += sp.dd.Interest__c;}
        if(sp.dd.Payments_Ded__c != null){totalPayment += sp.dd.Payments_Ded__c;}
        if(sp.dd.Over_Rate__c != null){totalOverRate += sp.dd.Over_Rate__c;}
        if(sp.dd.Doc_Fees__c != null){totalDocFee += sp.dd.Doc_Fees__c;}
        if(sp.dd.Additional_Fees__c != null){totalAddlFee += sp.dd.Additional_Fees__c;}
        if(sp.dd.Dealer_Business__c != null){totalDealerBus += sp.dd.Dealer_Business__c;}
        if(sp.dd.LKE_Funds__c != null){totalLKEFund += sp.dd.LKE_Funds__c;}
        if(sp.dd.Financial_Merchandising_Program__c != null){totalFMP += sp.dd.Financial_Merchandising_Program__c;}
        if(sp.dd.Equipment_Funding__c != null){totalEqipFunding += sp.dd.Equipment_Funding__c;}
        if(sp.dd.Insurance__c != null){totalInsurance += sp.dd.Insurance__c;}
        if(sp.dd.PST__c != null){totalPST += sp.dd.PST__c;}
        if(sp.dd.HST__c != null){totalHST += sp.dd.HST__c;}
        if(sp.dd.GST__c != null){totalGST += sp.dd.GST__c;}
        if(sp.dd.Dealer_Discount__c != null){totalDiscount += sp.dd.Dealer_Discount__c;}
        if(sp.dd.CVA_Buydown_Dealer__c != null){totalCvaBuydownDealer += sp.dd.CVA_Buydown_Dealer__c;}
        if(sp.dd.CVA_Buydown_MBD__c != null){totalCvaBuydownMBD += sp.dd.CVA_Buydown_MBD__c;}
        if(sp.dd.TotalFunding__c != null){totalTotal += sp.dd.TotalFunding__c;}
        
        swlist3.add(new SupportWrapper3(sp.d,sp.dd));
        if(currentUserCountry =='US') {//27686 Sort deals by Profit Center. Only for US
          swlist3.sort();
        }
        oldfundingdate = sp.funddate;
      }
      swlist3.add(new SupportWrapper3('Total:',totalInterest,totalPayment,totalOverRate,totalDocFee,totalAddlFee,totalDealerBus,totalLKEFund,totalFMP,totalEqipFunding,totalInsurance,totalPST,totalHST,totalGST, totalDiscount, totalTotal,0,totalCvaBuydownDealer,totalCvaBuydownMBD));
      swlist2.add(new SupportWrapper2(oldfundingdate,swlist3));
      //swlist3 = new list<SupportWrapper3>();
      //swlist3.add(new SupportWrapper3('Grand Total:',gtInterest,gtPayment,gtOverRate,gtDocFee,gtAddlFee,gtDealerBus,gtLKEFund,gtFMP,gtEqipFunding,gtInsurance,gtPST,gtHST,gtGST, gtDiscount, gtTotal,0));
      //swlist2.add(new SupportWrapper2('',swlist3));
    }
           
    }catch(Exception e){
    }
      
    
    
  }


  public class SupportWrapper3 implements Comparable{
    
    
    public Deal__c d{get;set;}
    public Deal_Detail__c dd{get;set;}
    public String accountName{get;set;}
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
    public String customizedserialnum{get;set;}
    public String customizedvin{get;set;}
    public String title{get;set;}
    

    public SupportWrapper3(Deal__c deal, Deal_Detail__c dealDetail){
      try{
          this.d = deal;
          this.dd = dealDetail;
          
          CurrencyIsoCode = d.CurrencyIsoCode;
          accountName = d.Report_Customer_Name__c;
          
          if(dd.Interest__c != null) { convertedInterest = processCurrency(String.valueOf(dd.Interest__c)); }
          if(dd.Payments_Ded__c != null) { convertedPayment = processCurrency(String.valueOf(dd.Payments_Ded__c)); }            
          if(dd.Over_Rate__c != null) { convertedOverRate = processCurrency(String.valueOf(dd.Over_Rate__c)); }          
          if(dd.Doc_Fees__c != null) { convertedDocFee = processCurrency(String.valueOf(dd.Doc_Fees__c)); }            
          if(dd.Additional_Fees__c != null) { convertedAddlFee = processCurrency(String.valueOf(dd.Additional_Fees__c)); }          
          if(dd.Dealer_Business__c != null) { convertedDealerBus = processCurrency(String.valueOf(dd.Dealer_Business__c)); }          
          if(dd.LKE_Funds__c != null) { convertedLKEFund = processCurrency(String.valueOf(dd.LKE_Funds__c)); }            
          if(dd.Financial_Merchandising_Program__c != null) { convertedFMP = processCurrency(String.valueOf(dd.Financial_Merchandising_Program__c)); }
          if(dd.Equipment_Funding__c != null) { convertedEqipFunding = processCurrency(String.valueOf(dd.Equipment_Funding__c)); }            
          if(dd.Insurance__c != null) { convertedInsurance = processCurrency(String.valueOf(dd.Insurance__c)); }          
          if(dd.PST__c != null) { convertedPST = processCurrency(String.valueOf(dd.PST__c)); }          
          if(dd.HST__c != null) { convertedHST = processCurrency(String.valueOf(dd.HST__c)); }          
          if(dd.GST__c != null) { convertedGST = processCurrency(String.valueOf(dd.GST__c)); }            
          if(dd.Dealer_Discount__c != null) { convertedDiscount = processCurrency(String.valueOf(dd.Dealer_Discount__c)); }        
          if(dd.CVA_Buydown_Dealer__c != null) { convertedCvaBuydownDealer = processCurrency(String.valueOf(dd.CVA_Buydown_Dealer__c)); }          
          if(dd.CVA_Buydown_MBD__c != null) { convertedCvaBuydownMBD = processCurrency(String.valueOf(dd.CVA_Buydown_MBD__c)); }          
          if(dd.TotalFunding__c != null) { convertedTotal = processCurrency(String.valueOf(dd.TotalFunding__c)); }
          
          customizedserialnum = wrapstring(dd.Serial__c);
          customizedvin = wrapstring(dd.VIN__c);
          
        }catch(Exception e){
          
      }
    }
    
    public SupportWrapper3(String title,Decimal totalInterest,Decimal totalPayment,Decimal totalOverRate,Decimal totalDocFee,Decimal totalAddlFee,
    Decimal totalDealerBus,Decimal totalLKEFund,Decimal totalFMP,Decimal totalEqipFunding,Decimal totalInsurance,Decimal totalPST,
    Decimal totalHST,Decimal totalGST,Decimal totalDiscount, Decimal totalTotal,integer counter,Decimal totalCvaBuydownDealer,Decimal totalCvaBuydownMBD){
      try{
            accountName = title;
            //customizedserialnum = String.ValueOf(counter)+'  Unit(s)';
            //this.title=title;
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
            convertedTotal = processCurrency(String.valueOf(totalTotal));
          	convertedCvaBuydownDealer = processCurrency(String.valueOf(totalCvaBuydownDealer));
            convertedCvaBuydownMBD = processCurrency(String.valueOf(totalCvaBuydownMBD));
            
        }catch(Exception e){
          
      }
    }

    public Integer compareTo(Object compareTo) {
      SupportWrapper3 compareToEmp = (SupportWrapper3)compareTo;
      if (this.d.Business_Division__c == RETAIL &&  compareToEmp.d.Business_Division__c != RETAIL){return -1;} 
      else if (this.d.Business_Division__c != RETAIL &&  compareToEmp.d.Business_Division__c == RETAIL){return 1;} 
      else if (this.d.Business_Division__c == CORPORATE_ACCOUNTS &&  compareToEmp.d.Business_Division__c != CORPORATE_ACCOUNTS){return -1;} 
      else if (this.d.Business_Division__c != CORPORATE_ACCOUNTS &&  compareToEmp.d.Business_Division__c == CORPORATE_ACCOUNTS){return 1; } 
      else {return (this.d.Business_Division__c != null && compareToEmp.d.Business_Division__c != null) ? this.d.Business_Division__c.compareTo(compareToEmp.d.Business_Division__c) : 1;}
    }
    
    private String processCurrency(String unprocessedAmt)
    {
      String s = ( Decimal.valueOf(unprocessedAmt==null||unprocessedAmt.trim()==''?'0':unprocessedAmt).setScale(2) + 0.001 ).format();
      unprocessedAmt = s.substring(0,s.length()-1);
      unprocessedAmt = '$'+unprocessedAmt;
      return unprocessedAmt;
    }
    
    private String wrapstring(String serial){
      String newsrial='';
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
  
  public class SupportWrapper1 implements Comparable{
      public String funddate{get;set;}
      public Deal__c d{get;set;}
      public Deal_Detail__c dd{get;set;}
      
      public SupportWrapper1(String funddate, Deal__c d,Deal_Detail__c dd)
      {
        this.funddate = funddate;
        this.d = d;
        this.dd = dd;
      }
      
      public Integer compareTo(Object compareTo) {
            SupportWrapper1 compareToEmp = (SupportWrapper1)compareTo;
            if (funddate == compareToEmp.funddate) return 0;
            if (funddate > compareToEmp.funddate) return 1;
            return -1;        
        }
      
    } 
    
    public class SupportWrapper2{
      public String  fundingdate{get;set;}
      public list<SupportWrapper3> spList2{get;set;}
      public SupportWrapper2(String delCode, list<SupportWrapper3> spList2)
      {
        this.fundingdate = delCode;
        this.spList2 = spList2;
      }
    }
  
}