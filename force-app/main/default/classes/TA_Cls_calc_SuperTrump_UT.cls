/*****************************************************************
* Created Date 	: July 31, 2015 
* Created By 	: Infosys Limited
* Class Name	: TA_Cls_calc_SuperTrump_UT
* Version    	: v1.0
* Description 	: Test class for Super Trump Engine to perform specific calculations
* Modified date	: December 8, 2017
* Description 	: Included system.assert method - Suprotim.
******************************************************************/
@IsTest(SeeAllData = true)
public class TA_Cls_calc_SuperTrump_UT {
    static Decimal machPrice = 10000000;
    static String term = '24';
    static String rsdl = '0';
    static String value = '20';
    static String skipMonths='1';
    static String type = 'test';
    
    static testMethod void calcTaxes_UT(){
        //Decimal prmiumRate = TA_Advance_QuoteSettings__c.getInstance('JapanInsurancePremiumRate').rate__c;
        TA_Cls_calc_SuperTrump.calcPropertyTax(machPrice, term);
        String res = TA_Cls_calc_SuperTrump.calcInsuranceCost(machPrice, term,rsdl);
        //Added the actual calculation ALM3427
        Decimal yrs = (Decimal.valueof(term)/12).round(System.RoundingMode.UP);
        Decimal dprctnRate = (12/Decimal.valueof(term));
        Decimal prmiumRate = TA_Advance_QuoteSettings__c.getInstance('JapanInsurancePremiumRate').rate__c;
        Decimal rsdlDec = rsdl == null ? 0 :Decimal.valueof(rsdl);
        Decimal insPremium = 0;
        Decimal decrsngVal = 0;
        for(Integer i=0;i<yrs;i++){
            dprctnRate = i*(12/Decimal.valueof(term)); 
            decrsngVal = machPrice - ((machPrice - rsdlDec) * dprctnRate);  
            insPremium += (prmiumRate/100)  * decrsngVal;          
        }  
        String expectedResult = String.valueof(Integer.valueof(insPremium));  
        //End of calculation ALM3427
        //Added system.assert method.140700.00000
        System.assertEquals(expectedResult, res);
        
        
        //Second Test case ALM3427
        
        String res1 = TA_Cls_calc_SuperTrump.calcInsuranceCost(machPrice, term,rsdl,skipMonths);
        //Added system.assert method.
        //Added the actual Calculations 
        Integer totalMonths = Integer.valueOf(term)+Integer.valueOf(skipMonths);
        System.debug('Total Months = '+totalMonths);
        yrs = Decimal.valueof(totalMonths)/12;
        rsdlDec = rsdl == null ? 0 : Decimal.valueof(rsdl) ; 
        //Decimal dprctnRate = (12/Decimal.valueof(term));
        Decimal totPremium = 0;
        Decimal yrPremium = 0;
        decrsngVal = 0;
        Decimal adtnlMonthsInsrPremum= 0;
        System.debug('rsdl '+rsdl);   
        
        for(Integer i=0;i<yrs.intValue();i++){ 
            dprctnRate = (i*12)/Decimal.valueof(totalMonths);
            decrsngVal =  machPrice - ((machPrice-rsdlDec) * dprctnRate);
            yrPremium = prmiumRate * (decrsngVal) ;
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
        
        expectedResult =  String.valueof(Integer.valueof(totPremium));  
        //End of Actual Calculations ALM3427
        System.assertEquals(expectedResult, res1);
        //System.assertEquals(String.valueof(Integer.valueof(106306.66666666666666666666666666667)), res1);
        TA_Cls_calc_SuperTrump.merchVarianceWrpr test = new TA_Cls_calc_SuperTrump.merchVarianceWrpr(value,type);
        TA_Cls_calc_SuperTrump.merchVarianceWrpr test1 = new TA_Cls_calc_SuperTrump.merchVarianceWrpr(value,type);
    }    
}