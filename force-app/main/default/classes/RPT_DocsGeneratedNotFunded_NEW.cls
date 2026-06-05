public with sharing class RPT_DocsGeneratedNotFunded_NEW {
  
  public string currentDate {get; set;}
  public string currentTime {get; set;}
  public list<reportWrapper> listRW{get;set;}
  public String dealerregion{get;set;}
  public Boolean isnondealer{get; set;}
  
  public RPT_DocsGeneratedNotFunded_NEW(){
    currentDate =  AdminUtility.getCurrentDate();
    currentTime =  datetime.now().format('HH:mm:ss');
    listRW = new list<reportWrapper>();
    
    if(ApexPages.currentPage().getParameters().get('isnondealer') != null){

        isnondealer = Boolean.valueOf(ApexPages.currentPage().getParameters().get('isnondealer'));
        if(isnondealer){
          if(ApexPages.currentPage().getParameters().get('dealerregion') != null)
          {
            dealerregion = ApexPages.currentPage().getParameters().get('dealerregion');
          }
        }
      }
    
    if(isnondealer && dealerregion != 'ALL'){
        for(list<Credit_App__c> crapps: [Select Doc_Generated_Date__c, Days_Pending__c, Report_Customer_Name__c, Credit_Decision_Amount__c, 
              Credit_App_Number__c,Dealer_Code__c,CO_Number__c,Report_Days_Pending__c,CurrencyIsoCode, (Select id From Deals__r) From Credit_App__c where Last_Decision_Date__c = LAST_N_DAYS:120 AND 
              Exclude_from_Pending_Reports__c != true and Doc_Generated_Date__c!= null and Dealer_Region__c = :dealerregion AND 
              Report_Days_Pending__c < 60]){
          for(Credit_App__c c: crapps)
          {
              if(c.Deals__r.size() == 0)
              listRW.add(new reportWrapper(c));
          }
        }
    }
    else
    {
      for(list<Credit_App__c> crapps: [Select Doc_Generated_Date__c, Days_Pending__c, Report_Customer_Name__c, Credit_Decision_Amount__c, 
              Credit_App_Number__c,Dealer_Code__c,CO_Number__c,Report_Days_Pending__c,CurrencyIsoCode, (Select id From Deals__r) From Credit_App__c where 
              Last_Decision_Date__c = LAST_N_DAYS:120 AND Exclude_from_Pending_Reports__c != true and Doc_Generated_Date__c!= null and 
              Report_Days_Pending__c < 60]){
          for(Credit_App__c c: crapps)
          {
              if(c.Deals__r.size() == 0)
              listRW.add(new reportWrapper(c));
          }
        }
    }
          
  }
  
    public class reportWrapper{
      
    public Credit_App__c capp {get; set;}
    public String curramt {get; set;}
    
    public reportWrapper(Credit_App__c capp){
      this.capp = capp;
      if(capp.Credit_Decision_Amount__c != null)
      {
          curramt = processCurrency(String.valueOf(capp.Credit_Decision_Amount__c));
          curramt = capp.CurrencyIsoCode +'  '+ curramt; 
      }
    }
    private String processCurrency(String unprocessedAmt)
    {
      String s = ( Decimal.valueOf(unprocessedAmt==null||unprocessedAmt.trim()==''?'0':unprocessedAmt).setScale(2) + 0.001 ).format();
      unprocessedAmt = s.substring(0,s.length()-1);
      return unprocessedAmt;
    }
    
    }

}