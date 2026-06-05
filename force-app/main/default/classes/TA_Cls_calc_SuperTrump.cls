public with sharing class TA_Cls_calc_SuperTrump{
    //VARIABLES DECLARATION
    public  merchVarianceWrpr varianceMerch;
    //ALM 3142 SP
    public Static map<String,List<TA_Quote_FinanceSetting__c>> TA_Quote_FinanceSettingMap ;
    
     /************************************************************
    * Name             : calcPropertyTax
    * Description      : static utility method.
    *                    Calculates Property Tax for Japanese Quotes.         
    * Input Parameters : Decimal,String
    * Return           : String
    ************************************************************/ 
    public static String calcFinanceConfig(Decimal machinePrice,String trmMnths,String qsID ){
     Decimal trm = Decimal.valueof(trmMnths);   
     Decimal configVal= 0;
	List<TA_Quote_FinanceSetting__c >  lstTmp ;
     
        //ALM 3142 SP
        if(TA_Quote_FinanceSettingMap == null){
            TA_Quote_FinanceSettingMap = new  map<String,List<TA_Quote_FinanceSetting__c>>();
            for(TA_Quote_FinanceSetting__c TA_Quote_FinanceSetting :  [SELECT End_Term__c,QuoteSetting__c, Rate__c , Start_Term__c FROM TA_Quote_FinanceSetting__c WITH SECURITY_ENFORCED]){
                if(!TA_Quote_FinanceSettingMap.containsKey(TA_Quote_FinanceSetting.QuoteSetting__c)){
                    TA_Quote_FinanceSettingMap.put(TA_Quote_FinanceSetting.QuoteSetting__c,new List<TA_Quote_FinanceSetting__c > {TA_Quote_FinanceSetting});
                }else{
                    TA_Quote_FinanceSettingMap.get(TA_Quote_FinanceSetting.QuoteSetting__c).add(TA_Quote_FinanceSetting);  
                }
            }
        }
        if(TA_Quote_FinanceSettingMap.containsKey(qsID)){
            lstTmp = TA_Quote_FinanceSettingMap.get(qsID);
        }else{
            lstTmp = [SELECT End_Term__c, Rate__c , Start_Term__c FROM TA_Quote_FinanceSetting__c 
                      WHERE QuoteSetting__c =: qsID WITH SECURITY_ENFORCED];
        }
        
        //List<TA_Quote_FinanceSetting__c >  lstTmp = [select End_Term__c, Rate__c , Start_Term__c from TA_Quote_FinanceSetting__c where QuoteSetting__c =: qsID ];
		//ALM 3142 SP    
         
     lstTmp.sort();
     for(TA_Quote_FinanceSetting__c stngs : lstTmp){
       if(stngs.Start_term__c <=trm){
        configVal= machinePrice * (stngs.rate__c) ;
           //set scale to 2 to avoid more decimals US10632 by Udhay
        if(configVal != null && configVal != 0)
            configVal= configVal.setScale(2);
      }
     }
     return String.valueof(Integer.valueof(configVal));
    }        //END METHOD
      
      
    /************************************************************
    * Name             : calcPropertyTax
    * Description      : static utility method.
    *                    Calculates Property Tax for Japanese Quotes.         
    * Input Parameters : Decimal,String
    * Return           : String
    ************************************************************/ 
    public static String calcPropertyTax(Decimal machinePrice,String trmMnths){
     Decimal trm = Decimal.valueof(trmMnths);   
     Decimal prprtyTax = 0;
     List<TA_Advance_QuoteSettings__c>  lstTmp = TA_Advance_QuoteSettings__c.getAll().values();
     lstTmp.sort();
     for(TA_Advance_QuoteSettings__c stngs : lstTmp){
      if(stngs.name.startsWith('JapanPropertyTax')){
       if(stngs.Start_term__c <=trm){
        prprtyTax += machinePrice * (stngs.rate__c/100) * (stngs.Multiplication_Factor__c/100);         
       }
      }
     }
     return String.valueof(Integer.valueof(prprtyTax));
    }        //END METHOD
      
    /************************************************************
    * Name             : calcInsuranceCost
    * Description      : static utility method.
    *                    Calculates Insurance Cost for Japanese Quotes.         
    * Input Parameters : NA
    * Return           : void
    ************************************************************/
      public static String calcInsuranceCost(Decimal machinePrice,String trmMnths,String residlVal){  
      Decimal yrs = (Decimal.valueof(trmMnths)/12).round(System.RoundingMode.UP);
      Decimal rsdl = residlVal == null ? 0 :Decimal.valueof(residlVal);  
      Decimal dprctnRate = (12/Decimal.valueof(trmMnths));
      Decimal prmiumRate = TA_Advance_QuoteSettings__c.getInstance('JapanInsurancePremiumRate').rate__c;
      Decimal insPremium = 0;
      Decimal decrsngVal = 0;
      
      for(Integer i=0;i<yrs;i++){
          dprctnRate = i*(12/Decimal.valueof(trmMnths)); 
          System.debug('dprctnRate '+dprctnRate);
          decrsngVal = machinePrice - ((machinePrice - rsdl) * dprctnRate);  
          insPremium += (prmiumRate/100)  * decrsngVal;          
      }  
          system.debug(' insPremium '+Integer.valueof(insPremium));
     return String.valueof(Integer.valueof(insPremium));  
    }            //END METHOD 
    
    //WRAPPER CLASS TO HANDLE MERCHANDISE PROGRAMS VARIANCE
    public class merchVarianceWrpr{
      public String vrncVal;
      public String vrnceType; 
      
      public merchVarianceWrpr(){
      }
      public merchVarianceWrpr(String val,String type){
        vrncVal = val;
        vrnceType = type;   
      }       
    }
    /************************************************************
    * Name             : calcInsuranceCost
    * Description      : static utility method.
    *                    Calculates Insurance Cost for Japanese Quotes.         
    * Input Parameters : NA
    * Return           : void
    ************************************************************/
      public static String calcInsuranceCost(Decimal machinePrice,String trmMnths,String residlVal,String skipMonths){
      Integer totalMonths = Integer.valueOf(trmMnths)+Integer.valueOf(skipMonths);
      System.debug('Total Months = '+totalMonths);
      Decimal yrs = Decimal.valueof(totalMonths)/12;
      Decimal rsdl = residlVal == null ? 0 : Decimal.valueof(residlVal) ; 
      //Decimal dprctnRate = (12/Decimal.valueof(trmMnths));
      Decimal prmiumRate = TA_Advance_QuoteSettings__c.getInstance('JapanInsurancePremiumRate').rate__c;
      Decimal totPremium = 0;
      Decimal yrPremium = 0;
      Decimal decrsngVal = 0;
      Decimal adtnlMonthsInsrPremum= 0;
      System.debug('rsdl '+rsdl);   
     
      for(Integer i=0;i<yrs.intValue();i++){ 
          Decimal dprctnRate = (i*12)/Decimal.valueof(totalMonths);
          //System.debug('Year '+i+' dprctnRate '+dprctnRate.setScale(2));
          //Decimal Temp=(machinePrice-rsdl) * dprctnRate;
          //System.debug('Depvalue '+ Temp);
          decrsngVal =  machinePrice- ((machinePrice-rsdl) * dprctnRate);
          //System.debug('Year '+i+' decrsngVal '+decrsngVal);
          yrPremium = prmiumRate * (decrsngVal) ; //this will store recent term premium
          //System.debug('Year '+i+' insPremium '+yrPremium); 
          totPremium = totPremium+yrPremium;
          
      }  
         // System.debug('Total Premium '+totPremium);
        //calculate additional moth premium based on prior year year premium.
        Integer adtnlMonths =totalMonths-Integer.valueof(yrs.intValue()*12); 
        System.debug('adtnlMonths '+adtnlMonths);
        if(adtnlMonths >0){
           adtnlMonthsInsrPremum =  (yrPremium/12)*adtnlMonths;
            System.debug('Additional moths '+skipMonths +' Premium '+adtnlMonthsInsrPremum);
            totPremium = totPremium+ adtnlMonthsInsrPremum;
            System.debug('Final Premium '+totPremium);
        }
        
     return String.valueof(Integer.valueof(totPremium));  
    }  
 
   }