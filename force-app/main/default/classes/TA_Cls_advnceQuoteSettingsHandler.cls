public with sharing class TA_Cls_advnceQuoteSettingsHandler {
    //VARIABLE DECLARATION
    public static List<TA_Advance_QuoteSettings__c> ratesList{get;set;}
    public static Decimal machPrice{get;set;}
    public static Decimal trm{get;set;}
    public String calcCost{get;set;}
    public static String DbField{get;set;}
    public static String recId{get;set;}
    public static String cntry{get;set;}
    public static Decimal residualVal{get;set;}
    public static Decimal skipmnths{get;set;}
    public static String financeType{get;set;}
    //adding comment for techdebt userstory.
    //STANDARD CONSTRUCTOR
    public TA_Cls_advnceQuoteSettingsHandler() {}
    
    //PARAMETERIZED CONSTRUCTOR
    public TA_Cls_advnceQuoteSettingsHandler(ApexPages.StandardController controller) {
     TA_QuoteSetting__c qtSetting = (TA_QuoteSetting__c)controller.getRecord();
     if(ApexPages.currentPage().getParameters().get('type') == 'Tax1')
      populateValues(); 
     if(ApexPages.currentPage().getParameters().get('type') == 'PhysicalDamageInsurance')
      ratesList = new List<TA_Advance_QuoteSettings__c>{TA_Advance_QuoteSettings__c.getInstance('JapanInsurancePremiumRate')};  
    }
    
    /************************************************************
    * Name             : populateValues
    * Description      : static utility method.
    *                    populates values from custom settings for 
    *                    Japan property tax.         
    * Input Parameters : NA
    * Return           : void
    ************************************************************/
    public static void populateValues(){    
     List<TA_Advance_QuoteSettings__c> listTemp = new List<TA_Advance_QuoteSettings__c>();    
     for(TA_Advance_QuoteSettings__c stngs : TA_Advance_QuoteSettings__c.getAll().values()){
      if(stngs.name.startsWith('JapanPropertyTax'))
        listTemp.add(stngs);    
     }  
     listTemp.sort(); 
     ratesList = listTemp;
    }

    /************************************************************
    * Name             : checkCalculation
    * Description      : Does relevant calculations
    *                    populates values from custom settings for 
    *                    Japan property tax.         
    * Input Parameters : NA
    * Return           : void
    ************************************************************/    
    public void checkCalculation(){   
    if(ApexPages.currentPage().getParameters().get('type') == 'PhysicalDamageInsurance')
      calcCost = TA_Cls_calc_SuperTrump.calcInsuranceCost(machPrice,String.valueof(trm),String.valueof(residualVal),String.valueof(skipmnths));
    if(ApexPages.currentPage().getParameters().get('type') == 'Tax1')
      calcCost = TA_Cls_calc_SuperTrump.calcPropertyTax(machPrice,String.valueof(trm));
    }
    
    /************************************************************
    * Name             : saveConfig
    * Description      : static utility method.
    *                    populates values from custom settings for 
    *                    Japan property tax.         
    * Input Parameters : NA
    * Return           : void
    ************************************************************/
     public PageReference saveConfig(){   
     //update ratesList; 
     return null;       
    }

}