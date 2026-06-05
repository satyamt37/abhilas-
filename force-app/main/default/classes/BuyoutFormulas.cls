/*****************************************************************************************************
 *  Description: Calculation formulas for Manual Buyouts
 *  Created By: James Collins 02/5/2014 
 *  Revision Log:
 *  Date            Modified by       Modification Details
 *  03/27/2014      James Collins     Removed Trigger and added calculateBuyouts Method
 *  04/02/2014      Subhayan Deb      Removed CSA Tax Amount field from calculations of Tax Buyout. 
 *                                    Modified SOQL to include Tax Buyout fields
 *  10/27/2014      Shannon Daniels   Added a calculation for SA 
 *  05/08/2015    Joe Lee        Removed Total Sales Tax from Total Post Sale Buyout for SA Manual 
 *  08/27/2019    Shashi Chettepu	  Added a Calculation for SA Manual Buyout ALM 2638
 *******************************************************************************************************/
global class BuyoutFormulas {

    //Variables used for stadard manual buyouts
    public static Decimal boManPerdiemInterest;
    public static Decimal boManDaysInterest;
    public static Decimal boManTotalCurrPastDue;
    public static Decimal boManSubTotal;
    public static Decimal boManSalesTaxAmount;
    public static Decimal boManPSTAmount;
    public static String boManPassFail;
    public static Decimal boManPassFailAmount;
    public static Decimal boManTotalBuyoutLessInsurance;
    public static Decimal boManTotalBuyout;
    public static Decimal boManTotalPastDueAmount;

    //Variables used for Special Accounts Manual Buyouts
    public static Decimal saManTotalPrincipal;
    public static Decimal saManPerDiemPreSale;
    public static Decimal saManTotalPerDiemPreSale;
    public static Decimal saManCalcPrincipal;
    public static Decimal saManPrincipalRemainingAfterSale;
    public static Decimal saManTotalFees;
    public static Decimal saManPreSaleBuyout;
    public static Decimal saManBuyout;
    public static Decimal saManPerDiemPostSaleActual;
    public static Decimal saManPerDiemPostSale;
    public static Decimal saManTotalPerDiemPostSale;
    public static Decimal saManTotalBuyout;
    public static Integer saManNumberofDaysPostSalePerDiem;
    public static Integer saManNumberofDaysPreSalePerDiem;
    Public static Decimal saManTotalPSTRate;
    Public static Decimal saManTotalSalesTaxHSTGSTRate;
    Public static Decimal saManTotalPreSalebuyout;
    Public static Decimal saManTotalPostSalebuyout;
    Public static Decimal saManPayoffCalc;
    public static Decimal saManPassFailAmount;
    public static Decimal saManTaxesTotal;
    public static String saManPassFail;


    //Variables used for Standard Tax Lease Buyouts
    public static Decimal boTaxTotalPastDueAmount;
    public static Decimal boTaxCalculatedCasualtyValue;
    public static Decimal boTaxHigherOfFMVCasualtyValue;
    public static Decimal boTaxSubTotal;
    public static Decimal boTaxSalesTaxAmount;
    public static Decimal boTaxPSTAmount;
    public static Decimal boTaxPassFailAmount;
    public static String boTaxPassFail;
    public static Decimal boTaxTotalBuyoutLessInsurance;
    public static Decimal boTaxTotalBuyout;
    public static Decimal boTaxSalesTaxOnPPT;
    public static Decimal boTaxTotalPPTDue;
    public static Decimal boTaxTotalPaymentsDue;
    
    //Variables used for Special Account Tax Lease Buyouts
    public static Decimal saTaxCasualtyValueRentalDue;
    public static Decimal saTaxTotalFee;
    public static Decimal saTaxPreSaleBuyout;
    public static Decimal saTaxTotalBuyout;
    public static Decimal saTaxTotalSalesTax;
    public static Decimal saTaxRemainingDueAfterSaleNetApplication;
    public static Decimal saTaxHigherOfFMVCasualtyValue;
    public static Decimal saTaxCalculatedCasualtyValue;
    public static Decimal saTaxPassFailAmount;
    public static String saTaxPassFail;
   

/*
*   This method accepts all types of manual buyouts and calls the respective calculation method for each type of manual 
*   buyout which set the calculated fields on the Buyout.
*/
    webservice static String calculateBuyout(Id buyoutId){
        List<Buyout__c> newBOManBuyouts = new List<Buyout__c>();
        List<Buyout__c> newBOTaxBuyouts = new List<Buyout__c>();
        List<Buyout__c> newSAManBuyouts = new List<Buyout__c>();
        List<Buyout__c> newSATaxBuyouts = new List<Buyout__c>();
        
        Buyout__c newBuyout = [SELECT Id, RecordTypeId, Good_Through_Date__c,Proceeds_Date__c, SA_Last_Full_Payment_Made__c, 
        BO_Man_Net_Present__c, Active_Asset_Cost__c,
        BO_Man_Interest_Rate__c, BO_Man_Additional_Days_Interest__c, Number_of_Payments_Due__c, Payment_Amount__c,
            Partial_Payment__c, Sales_Tax_OR_GST_HST_Rate__c, PST_Rate__c, BO_Tax_Casualty_Value__c, BO_Tax_Casualty_Value_Percent__c, BO_Tax_Gross_Contract_Amount__c,Net_Investment__c, 
            BO_Tax_Fair_Market_Value__c,
            BO_Tax_Include_Sales_Tax_on_PPT__c,
            BO_Tax_PPT_Actual__c,
            BO_Tax_Sales_Tax_Amount__c,
            BO_Tax_PPT_Estimated__c, 
            Total_Sales_Tax_OR_GST_HST_Rate__c,
            SA_Man_Principal_Remaining_After_Sale__c,
            SA_Man_Total_Principal__c,
            
            Payoff_SA_Manual__c,
            Additional_Taxes__c, Late_Charges_Due__c, Misc_Charges_Due__c, Buyout_Fee__c,
            Over_Payment__c, Suspended_Cash__c, CAT_Insurance_BO__c, Pre_Pay_premium__c, SA_Man_Principal_Balance_Remaining__c, SA_Man_Interest_Rate__c, SA_Man_Number_of_days_Pre_Sale_Per_Diem__c,
            Asset_Recovery_and_Transport_Fee__c, Repairs_and_Storage__c, Legal__c, Sale_Net__c, SA_Man_Number_of_days_Post_Sale_Per_Diem__c, SA_Tax_Casualty_Value__c, SA_Tax_Fair_Market_Value__c, SA_Tax_Unpaid_Rentals__c,
            SA_Tax_Property_Tax__c, SA_Tax_Estimated_Property_Tax__c, SA_Tax_SMM_TERP_TAX__c,Insurance_Premium_Due__c,Per_Diem_Post_Sale_Total__c  FROM Buyout__c Where Id = :buyoutId]; 
        
        Map<Id, RecordType> rTypeMap = new Map<id, RecordType>([SELECT Id, DeveloperName From RecordType]);
        String rtName;
        
        System.debug('RecordType :' + newBuyout.RecordTypeId);
        rtName = rTypeMap.get(newBuyout.RecordTypeId).DeveloperName;
        
        
        if(newBuyout.Late_Charges_Due__c == null){
            newBuyout.Late_Charges_Due__c = 0;
        }
        
            if(rtName == 'Manual_Buyout'){
                newBOManBuyouts.add(newBuyout);
            }
           else if(rtName == 'Tax_Lease_Buyout'){
                newBOTaxBuyouts.add(newBuyout);
            }
          else  if(rtName == 'SA_Manual_Buyout'){
                newSAManBuyouts.add(newBuyout);
            }
           else if(rtName == 'SA_Tax_Lease_Buyout'){
                newSATaxBuyouts.add(newBuyout);
            }
               
        String success = 'Buyout Calculated Successfully';
        String fail = 'One or more fields required to calculate the Buyout are blank';
        if(!newBOManBuyouts.isEmpty() || newBOManBuyouts.size()>0){
        try{
            calculateBOManBuyout(newBOManBuyouts);
            return success;
        }
        catch(System.NullPointerException e){
            
            return fail;
        }
        }
        else if(!newBOTaxBuyouts.isEmpty() || newBOTaxBuyouts.size()>0){
        try{            
            calculateBOTaxBuyout(newBOTaxBuyouts);
            return success;            
        }
        catch(System.NullPointerException e){
                 
                 return fail;
        }
        }
       else if(!newSAManBuyouts.isEmpty() || newSAManBuyouts.size()>0){
        try{
            calculateSAManBuyout(newSAManBuyouts);
            return success;
        }
        catch(System.NullPointerException e){
            return fail;
        }
        }
       else if(!newSATaxBuyouts.isEmpty() || newSATaxBuyouts.size()>0){
        try{
            
            calculateSATaxBuyout(newSATaxBuyouts);
            return success;
        }
        catch(System.NullPointerException e){
            system.debug('Error ' + e.getStackTraceString() + ' ' + e.getMessage());
            return fail;
        }
    }
    else{
        return fail;
    }
    }
    
    /*
     *  This Method and the Following private Methods are used to Calculate Standard Manual Buyouts
     */
    public static void calculateBOManBuyout(List<Buyout__c> buyouts){
        if(!buyouts.isEmpty() && buyouts.size()>0){

            for(Buyout__c newBuyout:buyouts){
                newBuyout.BO_Man_Perdiem_Interest__c = calcBOManPerdiemInterest(newBuyout.BO_Man_Net_Present__c, newBuyout.BO_Man_Interest_Rate__c);
                newBuyout.BO_Man_Days_Interest__c = calcBOManDaysInterest(boManperdiemInterest, newBuyout.BO_Man_Additional_Days_Interest__c);
                newBuyout.BO_Man_Amt_of_Current_Past_Due_Payment__c = calcBOManTotalCurrPastDue(newBuyout.Number_of_Payments_Due__c, newBuyout.Payment_Amount__c, newBuyout.Partial_Payment__c);
                newBuyout.BO_Man_Sub_Total__c = calcBOManSubTotal(newBuyout.Partial_Payment__c, newBuyout.BO_Man_Net_Present__c, boManTotalCurrPastDue, boManDaysInterest);
                newBuyout.BO_Man_Sales_Tax_Amount__c = calcBOManSalesTaxAmount(boManSubTotal, newBuyout.Sales_Tax_OR_GST_HST_Rate__c).setScale(2, System.RoundingMode.Half_Up);
                newBuyout.BO_Man_PST_Amount__c = calcBOManPSTAmount(boManSubTotal, newBuyout.PST_Rate__c);  
                newBuyout.BO_Man_Pass_Fail__c = calcBOManPassFailandAmount(newBuyout.Net_Investment__c, boManSubTotal);
                newBuyout.BO_Man_Pass_Fail_Amount__c = boManPassFailAmount;
                newBuyout.BO_Man_Total_Buyout_Less_Insurance__c = calcTotalBuyoutLessInsurance(boManSubTotal, boManSalesTaxAmount, newBuyout.Additional_Taxes__c, newBuyout.Late_Charges_Due__c, newBuyout.Misc_Charges_Due__c, newBuyout.Buyout_Fee__c, newBuyout.Over_Payment__c, newBuyout.Suspended_Cash__c, boManPSTAmount, newBuyout.Pre_Pay_premium__c);
              //newBuyout.BO_Man_Total_Buyout__c = calcTotalBuyout(boManTotalBuyoutLessInsurance, newBuyout.CAT_Insurance_BO__c);mudugkk alm_1750
                newBuyout.BO_Man_Total_Buyout__c = calcTotalBuyout(boManTotalBuyoutLessInsurance, newBuyout.CAT_Insurance_BO__c , newBuyout.Insurance_Premium_Due__c);//mudugkk alm_1750
                newBuyout.BO_Man_Total_Past_Due_Amount__c = calcBOManTotalPastDueAmount(newBuyout.Payment_Amount__c, newBuyout.Number_of_Payments_Due__c, newBuyout.Partial_Payment__c);
              
            update newBuyout;
            }
        }
    }
    
    //Perdiem Interest: ([Net Present] / 360) * ([Interest Rate]/100)
    private static Decimal calcBOManPerdiemInterest(Decimal netPresent, Decimal interestRate){
    system.debug('net present ' + netpresent + ' interest rate ' + interestRate);
        boManPerdiemInterest = (netPresent/360)*(interestRate/100);
        system.debug('perdiem interest ' + boManPerdiemInterest);
        return boManPerdiemInterest;
    }
    //Days Interest: [Perdiem Interest] * [Additional Days Interest]
    private static Decimal calcBOManDaysInterest(Decimal perdiemInt, Decimal addDaysInt){

        boManDaysInterest = perdiemInt*addDaysInt;
        return boManDaysInterest;
    }
    //Total Amount of Current/Past Due Payment: [Number of Current/Past due payment] * [Amount of Payments]
    private static Decimal calcBOManTotalCurrPastDue(Decimal numCurrPastDue, Decimal paymentAmount, Decimal parPayment){

        boMantotalCurrPastDue = numCurrPastDue*paymentAmount + parPayment;
        return boManTotalCurrPastDue;
    }
    //Sub Total: [Partial Payment]+[Net Present]+[Total Amount of Current/Past Due Payment]+[Days Interest]
    private static Decimal calcBOManSubTotal(Decimal parPayment, Decimal netPresent, Decimal totAmtCurrPastDue, Decimal daysInt){

        boManSubTotal = netPresent + totAmtCurrPastDue + daysInt;
        return boManSubTotal;

    }
    //Sales Tax Amount: [Sub Total] * ([Sales Tax Rate]/100)
    private static Decimal calcBOManSalesTaxAmount(Decimal subTotal, Decimal salesTaxRate){
        boManSalesTaxAmount = (subTotal*(salesTaxRate/100)).setScale(2, System.RoundingMode.Half_Up);
        return boManSalesTaxAmount;
    }
    //[Sub Total] * ([PST Rate]/100)
    private static Decimal calcBOManPSTAmount(Decimal subTotal, Decimal pstRate){

        boManPSTAmount = (subTotal*(pstRate/100)).setScale(2, System.RoundingMode.Half_Up);
        return boManPSTAmount;
    }
    //Pass/Fail: IF [Net Investment]<=[Sub Total], PASS, FAIL
    //Pass/Fail Amount: [Sub Total] - [Net Investment]
    private static String calcBOManPassFailandAmount(Decimal netInvestment, Decimal subTotal){

        boManPassFailAmount = subTotal - netInvestment;

        if(netInvestment<=subTotal){
            boManPassFail='Pass';
        }
        else{
            boManPassFail='Fail';
        }
        return boManPassFail;
    }
    //Total Buyout Less Insurance: [Sub Total] + [Sales Tax Amount] + [Additional Taxes] + [Late Charges Due] + [Misc Charges Due] + 
    //      [Buyout Fee] - [Over Payment] - [Suspended Cash] + [PST Amount] 
    private static Decimal calcTotalBuyoutLessInsurance(Decimal subTotal, Decimal salesTaxAmount, Decimal addTaxes, Decimal lateChargesDue, Decimal miscChargesDue, Decimal buyoutFee, Decimal overPayment, Decimal susCash, Decimal pstAmt, Decimal prepayPrem){

        boManTotalBuyoutLessInsurance = subTotal + salesTaxAmount + addTaxes + lateChargesDue + miscChargesDue+ buyoutFee - overPayment - susCash + pstAmt + prepayPrem;
        return boManTotalBuyoutLessInsurance;
    }
    //Total Buyout: [Total Buyout Less Insurance] + [CAT Insurance BO] +[Prepay Premium]
    /*    private static Decimal calcTotalBuyout(Decimal totBuyoutlessIns, Decimal catInsurance){

        boManTotalBuyout = totBuyoutlessIns + catInsurance;
        return boManTotalBuyout;
    } commented by mudugkk for ALM_1750
     */
    private static Decimal calcTotalBuyout(Decimal totBuyoutlessIns, Decimal catInsurance, Decimal InsPremiumDue ){

        boManTotalBuyout = totBuyoutlessIns + catInsurance + InsPremiumDue ;
        return boManTotalBuyout;
    }
    //Total Past Due Amount: ([Amount of Payments] * [Number of Current/Past Due Payments])+[Partial Payment]
    private static Decimal calcBOManTotalPastDueAmount(Decimal amtPayments, Decimal numCurrPastPayments, Decimal parPayment){

        boManTotalPastDueAmount = (amtPayments*numCurrPastPayments) + parPayment;
        return boManTotalPastDueAmount;

    }

    /*
     * This Methdod and the following private methods are used to Calculate Manual Standard Tax Lease Buyouts
    */ 
     public static void calculateBOTaxBuyout(List<Buyout__c> buyouts){

        if(!buyouts.isEmpty() && buyouts.size()>0){
            for(Buyout__c newBuyout:buyouts){
                newBuyout.BO_Tax_Total_Past_Due_Amount__c = calcBOTaxTotalPastDueAmount(newBuyout.Payment_Amount__c, newBuyout.Number_of_Payments_Due__c, newBuyout.Partial_Payment__c);
                system.debug('active cost ' + newBuyout.Active_Asset_Cost__c);
                newBuyout.BO_Tax_Calculated_Casualty_Value__c = calcBOTaxCalculatedCasualtyValue(newBuyout.BO_Tax_Casualty_Value__c, newBuyout.BO_Tax_Casualty_Value_Percent__c, newBuyout.Active_Asset_Cost__c);
                newBuyout.BO_Tax_Higher_of_FMV_Casualty_Value__c = calcBOTaxHigherOfFMVCasualtyValue(boTaxCalculatedCasualtyValue, newBuyout.BO_Tax_Fair_Market_Value__c);
                newBuyout.BO_Tax_Sub_Total__c = calcBOTaxSubTotal(boTaxTotalPastDueAmount, boTaxHigherOfFMVCasualtyValue);
                newBuyout.BO_Tax_Sales_Tax_amount__c = calcBOTaxSalesTaxAmount(boTaxSubTotal, newBuyout.Sales_Tax_OR_GST_HST_Rate__c);
                newBuyout.BO_Tax_PST_Amount__c = calcBOTaxPSTAmount(boTaxSubTotal, newBuyout.PST_Rate__c);
                newBuyout.BO_Tax_Pass_Fail__c = calcBOTaxPassFailandAmount(boTaxSubTotal, newBuyout.Net_Investment__c);
                newBuyout.BO_Tax_Pass_Fail_Amount__c = boTaxPassFailAmount;
                newBuyout.BO_Tax_Sales_Tax_on_PPT__c = calcBOTaxSalesTaxOnPPT(newBuyout.BO_Tax_Include_Sales_Tax_on_PPT__c, newBuyout.BO_Tax_PPT_Actual__c, newBuyout.BO_Tax_PPT_Estimated__c, newBuyout.Sales_Tax_OR_GST_HST_Rate__c);
                newBuyout.BO_Tax_Total_PPT_Due__c = calcBOTaxTotalPPTDue(newBuyout.BO_Tax_PPT_Actual__c, newBuyout.BO_Tax_PPT_Estimated__c, boTaxSalesTaxOnPPT);
                newBuyout.BO_Tax_Total_Buyout_Less_Insurance__c = calcBOTaxTotalBuyoutLessInsurance(boTaxSubTotal, boTaxSalesTaxAmount, boTaxtotalPPTDue, newBuyout.BO_Tax_Sales_Tax_on_PPT__c, newBuyout.Additional_Taxes__c, newBuyout.Late_Charges_Due__c, newBuyout.Misc_Charges_Due__c, newBuyout.Buyout_Fee__c, newBuyout.Over_Payment__c, newBuyout.Suspended_Cash__c, newBuyout.Pre_Pay_premium__c, boTaxPSTAmount, newBuyout.Partial_Payment__c);
               // newBuyout.BO_Tax_Total_Buyout__c = calcBOTaxTotalBuyout(boTaxTotalBuyoutLessInsurance, newBuyout.CAT_Insurance_BO__c);//mudugkk alm_1750
                newBuyout.BO_Tax_Total_Buyout__c = calcBOTaxTotalBuyout(boTaxTotalBuyoutLessInsurance, newBuyout.CAT_Insurance_BO__c , newBuyout.Insurance_Premium_Due__c);//mudugkk ALM_1750
                newBuyout.BO_Tax_Total_Payments_Due__c = calcBOTaxTotalPaymentsDue(newBuyout.Payment_Amount__c, newBuyout.Number_of_Payments_Due__c);
            
            update newBuyout;
            }
        }
    }
    //Total Past Due Amount: ([Payment Amount] * [Number of Current or Passed Due Payment]) + Partial Payment
    private static Decimal calcBOTaxTotalPastDueAmount(Decimal paymentAmount, Decimal numCurrPastDuePayment, Decimal partialPayment){
        boTaxTotalPastDueAmount = (paymentAmount*numCurrPastDuePayment) + partialPayment;
        return boTaxTotalPastDueAmount;
    }
     //Calculated Casualty Value: IF ([Casualty Value] = 0, [Casualty Value %] * [Active Asset Cost]/100, [Casualty Value]
    private static Decimal calcBOTaxCalculatedCasualtyValue(Decimal casualtyVal, Decimal casualtyValPerc, Decimal ActiveCost){
        system.debug('casualtyVal ' + casualtyVal + ' casvalPerc ' + casualtyValPerc + ' active cost ' + ActiveCost);
        if(casualtyVal == 0){
            boTaxCalculatedCasualtyValue = (casualtyValPerc * ActiveCost)/100;
        }
        else{
            boTaxCalculatedCasualtyValue = casualtyVal;
        }
        system.debug('CalculatedCasualtyValue ' + boTaxCalculatedCasualtyValue);
        return boTaxCalculatedCasualtyValue;        
    }
    //Higher of FMV/ Casualty Value: IF [Calculated Casualty Value] >= [Fair Market Value], [Calculated Casualty Value], [Fair Market Value]] 
    private static Decimal calcBOTaxHigherOfFMVCasualtyValue(Decimal calcCasVal, Decimal fairMktVal){
        if(calcCasVal >= fairMktVal){
            boTaxHigherOfFMVCasualtyValue = calcCasVal;
        }
        else{
            boTaxHigherOfFMVCasualtyValue = fairMktVal;
        }
        return boTaxHigherOfFMVCasualtyValue;
    }
    //Sub Total: [Total Past Due Amount] + [Higher of FMV/ Casualty Value]
    private static Decimal calcBOTaxSubTotal(Decimal totalPastDueAmt, Decimal higherFMVCas){

        boTaxSubTotal = totalPastDueAmt + higherFMVCas;
        return boTaxSubTotal;
    }
    //Sales Tax Amount: [Sub Total] * [Sales Tax Rate]/100
    private static Decimal calcBOTaxSalesTaxAmount(Decimal subTotal, Decimal salesTaxRate){

        boTaxSalesTaxAmount = (subTotal * salesTaxRate / 100).setScale(2, System.RoundingMode.Half_up);
        return boTaxSalesTaxAmount;
    }
    //PST Amount: [Sub Total] * [PST Rate]/100
    private static Decimal calcBOTaxPSTAmount(Decimal subTotal, Decimal pstRate){

        boTaxPSTAmount = subTotal * pstRate / 100;
        return boTaxPSTAmount;
    }
    //Pass/Fail: IF ([Net Investment]< [Sub Total], "PASS", "FAIL")
    //Pass/Fail Amount: [Sub Total] - [Net Investment]
    private static String calcBOTaxPassFailandAmount(Decimal subTotal, Decimal netInvestment){

        boTaxPassFailAmount = subTotal - netInvestment;

        if(netInvestment<subTotal){
            boTaxPassFail = 'Pass';
        }
        else{
            boTaxPassFail = 'Fail';
        }
        
        return boTaxPassFail;
    }
    //Sales Tax on PPT: if [Include Sales Tax on PPT] = "NO", 0, ([PPT Actual] + [PPT Estimated]) * [Sales Tax Rate)/100)
    //Sales Tax % * (Sum of PPT Actual + PPT Estimated)
   private static Decimal calcBOTaxSalesTaxOnPPT(String includeSalesTax, Decimal pptActual, Decimal pptEstimated, Decimal salesTaxRate){
        if(includeSalesTax=='No'){
            boTaxSalesTaxOnPPT = 0;
        }
        else{
            boTaxSalesTaxOnPPT = (pptActual + pptEstimated)*(salesTaxRate/100);
        }
        
        return boTaxSalesTaxOnPPT;
    }
    //Total PPT Due: [PPT Actual] + [PPT Estimated] + [Sales Tax on PPT]
    private static Decimal calcBOTaxTotalPPTDue(Decimal pptActual, Decimal pptEstimated, Decimal salesTaxPPT){

        boTaxtotalPPTDue = pptActual + pptEstimated;        
        return boTaxtotalPPTDue;
    }
    //Total buyout Less Insurance: [Sub Total] + [Sales Tax Amount] + [Total PPT Due] + [Additional Taxes] + [Late Charges Due] + [Misc Fee] + 
    //      [Buyout Fee] - [Over Payment] - [Suspended Cash] + [CAT Insurance Buyout] + [PST Amount] + [Partial Payment]
    private static Decimal calcBOTaxTotalBuyoutLessInsurance(Decimal subTotal, Decimal salesTaxAmt, Decimal salesTaxPPT, Decimal totalPPTDue, Decimal addTaxes, Decimal lateCharges, Decimal miscFees, Decimal buyoutFee, Decimal overPayment, Decimal susCash, Decimal prepayPrem, Decimal pstAmt, Decimal parPayment){

        boTaxTotalBuyoutLessInsurance = subTotal + salesTaxAmt + totalPPTDue + salesTaxPPT + addTaxes + lateCharges + miscFees + buyoutFee - overPayment - susCash + prepayPrem + pstAmt + parPayment;
        return boTaxTotalBuyoutLessInsurance;
    }
    //Total Buyout: [Total buyout Less Insurance] + [Prepay Premium]
   /* private static Decimal calcBOTaxTotalBuyout(Decimal totalBuyoutLessInsurance, Decimal catInsurance){

        boTaxTotalBuyout = totalBuyoutLessInsurance + catInsurance;
        return boTaxTotalBuyout;
    }*/
    private static Decimal calcBOTaxTotalBuyout(Decimal totalBuyoutLessInsurance, Decimal catInsurance , Decimal InsPremiumDue){

        boTaxTotalBuyout = totalBuyoutLessInsurance + catInsurance + InsPremiumDue;
        return boTaxTotalBuyout;
    }
    //Total Payments Due: ([Payment Amount] * [Number of Current or Past Due Payment])]
    private static Decimal calcBOTaxTotalPaymentsDue(Decimal paymentAmt, Decimal numCurrPastDue){

        boTaxTotalPaymentsDue = (paymentAmt*numCurrPastDue);
        return boTaxTotalPaymentsDue;
    }


    /*
     *  This Method and the following private methods are used to Calculate Special Account Manual Buyouts
    */
    public static void calculateSAManBuyout(List<Buyout__c> buyouts){
        if(!buyouts.isEmpty() && buyouts.size()>0){

            for(Buyout__c newBuyout:buyouts){
                
               
             newBuyout.SA_Man_Total_Principal__c = calcsaManTotalPrincipal(newBuyout.SA_Man_Principal_Balance_Remaining__c, newBuyout.Partial_Payment__c);
             newBuyout.Principal_Total__c = calcsaManTotalPrincipal(newBuyout.SA_Man_Principal_Balance_Remaining__c, newBuyout.Partial_Payment__c);
             newBuyout.SA_Man_Per_Diem_Pre_Sale__c = calcSaManPerDiemPreSale(newBuyout.SA_Man_Total_Principal__c, newBuyout.SA_Man_Interest_Rate__c);
               // --- New Formula ----to calculate Number of Days Pre Sale PerDiem
             newBuyout.SA_Man_Number_of_days_Pre_Sale_Per_Diem__c = calcSAManNumberofDaysPreSalePerDiem( newBuyout.SA_Last_Full_Payment_Made__c, newBuyout.Proceeds_Date__c);
             newBuyout.SA_Man_Total_Per_Diem_Pre_Sale__c = calcSAManTotalPerDiemPreSale(saManPerDiemPreSale, saManNumberofDaysPreSalePerDiem);  
             // --- New Formula to Calculate Total Sales Tax OR GST/HST Rate ----Principal Balance Remaining * Sales Tax OR GST/HST Rate /100               
             newBuyout.Total_Sales_Tax_OR_GST_HST_Rate__c = calcTotalSalesTaxOrGSTHSTRate(newBuyout.SA_Man_Principal_Balance_Remaining__c, newBuyout.Sales_Tax_OR_GST_HST_Rate__c,newBuyout.Partial_Payment__c,saManTotalPerDiemPreSale);
               // --- New Formula to Calculate Total PST Rate ----(Principal Balance Remaining-Partial Payment Received + Total Per Diem Pre-Sale) * PST Rate Percentage
              newBuyout.Total_PST_Rate_SA_Manual__c = calcTotalPSTRate(newBuyout.SA_Man_Total_Principal__c, newBuyout.PST_Rate__c, saManTotalPerDiemPreSale); 
             newBuyout.Taxes_Total_SA_Manual__c = calcsaManTotalSalesTax(newBuyout.Total_Sales_Tax_OR_GST_HST_Rate__c, newBuyout.Total_PST_Rate_SA_Manual__c);
             newBuyout.SA_Man_Total_Fees__c = calcSAManTotalFees(newbuyout.Asset_Recovery_and_Transport_Fee__c, newBuyout.Repairs_and_Storage__c, newBuyout.Legal__c, newBuyout.Late_Charges_Due__c, newBuyout.Buyout_Fee__c, newBuyout.Misc_Charges_Due__c, newBuyout.Total_Sales_Tax_OR_GST_HST_Rate__c);  
             newBuyout.SA_Man_Calc_Principal__c = calcSAManCalcPrincipal(newBuyout.Sale_Net__c, saManTotalPerDiemPreSale, saManTotalFees);
               // newBuyout.SA_Man_Principal_Remaining_After_Sale__c = calcPrincipalRemainAfterSale(saManTotalPrincipal, saManCalcPrincipal);
             newBuyout.SA_Man_Pre_Sale_Buyout__c = calcSAManPreSaleBuyout(saManTotalFees, saManTotalPerDiemPreSale, saManTotalPrincipal);
             
             newBuyout.SA_Man_Principal_Remaining_After_Sale__c = calcPrincipalRemainAfterSale(newBuyout.SA_Man_Total_Principal__c, newBuyout.Sale_Net__c);
             //newBuyout.Principal_Remaining_After_Sale__c = calcPrincipalRemainAfterSale(newBuyout.SA_Man_Total_Principal__c, newBuyout.Sale_Net__c);
             newBuyout.Principal_Remaining_After_Sale__c = calcPrincipalRemainAfterSale1(newBuyout.Principal_Total__c, newBuyout.Partial_Payment__c,newBuyout.Sale_Net__c);
             
             newBuyout.SA_Man_Buyout__c = calcSAManBuyout(saManTotalPrincipal, saManTotalFees, saManTotalPerDiemPreSale, newBuyout.Sale_Net__c);
             newBuyout.SA_Man_Per_Diem_Post_Sale_Actual__c = calcSAManPerDiemPostSaleActual(newBuyout.Sale_Net__c, saManPrincipalRemainingAfterSale, newBuyout.SA_Man_Interest_Rate__c,newBuyout.Partial_Payment__c);                       
                // ---- New Formula ----to calculate Number of Days Post Sale PerDiem
             newBuyout.SA_Man_Number_of_days_Post_Sale_Per_Diem__c = calcSAManNumberofDaysPostSalePerDiem( newBuyout.Good_Through_Date__c, newBuyout.Proceeds_Date__c);
              //Total Pre-Sale Buyout = Principal Balance Remaining + Total Per Diem Pre Sale + Total Sales tax Or HST/GST + Total PST Rate + Total Fees + Cat Insurance Buyout
             newBuyout.Total_Pre_Sale_Buyout_SA_Manual__c = calcTotalPreSalebuyout(saManTotalPrincipal,saManTotalPerDiemPreSale,saManTotalSalesTaxHSTGSTRate,saManTotalPSTRate,saManTotalFees, newBuyout.CAT_Insurance_BO__c);
              //Total Post-Sale Buyout = Total Pre-Sale Buyout - Sale Net  
                newBuyout.BO_Man_Pass_Fail_Amount__c = calcSAManPassFailandAmount(newBuyout.Total_Pre_Sale_Buyout_SA_Manual__c, newBuyout.Sale_Net__c);
              newBuyout.BO_Man_Pass_Fail__c = saManPassFail;
             newBuyout.Total_Post_Sale_Buyout_SA_Manual__c = calcTotalPostSaleBuyout(saManTotalPreSalebuyout, newBuyout.Sale_Net__c, newBuyout.Per_Diem_Post_Sale_Total__c); //Chetts1 Calculate saManTotalPostSalebuyout 
              // New Formula for Per Diem Post Sale = (Total Post Sale Buyout * Interest rate)/360
             newBuyout.SA_Man_Per_Diem_Post_Sale__c = calcSAManPerDiemPostSale(saManTotalPostSalebuyout, newBuyout.SA_Man_Interest_Rate__c,newBuyout.Partial_Payment__c );
           //   newBuyout.SA_Man_Per_Diem_Post_Sale__c = calcSAManPerDiemPostSale(saManPerDiemPostSaleActual);
             newBuyout.Per_Diem_Post_Sale_Total__c = calcSAManTotalPerDiemPostSale(newBuyout.SA_Man_Per_Diem_Post_Sale__c, saManNumberofDaysPostSalePerDiem); 
             newBuyout.SA_Man_Total_Buyout__c = calcSAManTotalBuyout(saManBuyout, saManTotalPerDiemPostSale);
             
             
             newBuyout.Payoff_SA_Manual__c = newBuyout.SA_Man_Total_Buyout__c;
      
       //newBuyout.Per_Diem_Post_Sale_Total__c = calcSAManTotalPerDiemPostSale(newBuyout.SA_Man_Per_Diem_Post_Sale__c, saManNumberofDaysPostSalePerDiem);
       update newBuyout;
            }
        }
    }
    //Total Principal: [Principal Balance remaining] - [Partial Payments]
    private static Decimal calcsaManTotalPrincipal(Decimal princBalRem, Decimal parPayments){

        saManTotalPrincipal = princBalRem - parPayments;
        return saManTotalPrincipal;
    }
    
    
    //Principal Remaining After Sale: [Total Principal] - [Sale Net]
    private static Decimal calcPrincipalRemainAfterSale(Decimal TotalPrincipal, Decimal SaleNet){

        saManPrincipalRemainingAfterSale = TotalPrincipal - SaleNet;
        return saManPrincipalRemainingAfterSale;
    }
    
    
     //Principal Remaining After Sale: [Total Principal] - [Partial Payment received] - [Sale Net]
    private static Decimal calcPrincipalRemainAfterSale1(Decimal TotalPrincipal, Decimal pertPay, Decimal SaleNet){
        system.debug('********TotalPrincipal: '+TotalPrincipal + '*******SaleNet: '+SaleNet +'*****pertPay: '+pertPay);
        saManPrincipalRemainingAfterSale = TotalPrincipal - SaleNet;
        return saManPrincipalRemainingAfterSale;
    }
    
    //Sales Tax or GST/HST Total + PST Total
    private static Decimal calcsaManTotalSalesTax(Decimal salestaxTotal, Decimal PSTTotal){

        saManTaxesTotal = salestaxTotal + PSTTotal;
        return saManTaxesTotal;
    }
    
     //Pass/Fail: IF ([Net Investment]< [Sub Total], "PASS", "FAIL")
    //Pass/Fail Amount: [Sub Total] - [Net Investment]
    private static Decimal calcSAManPassFailandAmount(Decimal subTotal, Decimal saleNet){
    system.debug('subtotal ' + subtotal + ' salenet ' + saleNet);
        saManPassFailAmount = subTotal - saleNet;

        if(saleNet<subTotal){
            saManPassFail = 'Pass';
        }
        else{
            saManPassFail = 'Fail';
        }
        
        return saManPassFailAmount;
    }
    
    
    //Per Diem Sale: ([Total Principal]*([Interest Rate]/100))/360
    private static Decimal calcSaManPerDiemPreSale(Decimal totalPrincipal, Decimal interestRate){

        saManPerDiemPreSale = ((totalPrincipal*(interestRate/100))/360).setScale(2, System.RoundingMode.Half_Up);
        return saManPerDiemPreSale;
    }
    
    // Number of Days Pre Sale Per Diem = Excel function Days360(Lasy Full Payment date, Proceeds date)
    private static Integer calcSAManNumberofDaysPreSalePerDiem (Date LastFullPayment, Date Proceeds) {   
    saManNumberofDaysPreSalePerDiem= (Proceeds.year()- LastFullPayment.year())*360 + (Proceeds.month()- LastFullPayment.month())*30 + (Proceeds.day()- LastFullPayment.day());
    return saManNumberofDaysPreSalePerDiem;
    }
    
    
    //Total Per Diem Pre Sale: [Per Diem Pre Sale] * [Number of days Pre Sale Per Diem]
    private static Decimal calcSAManTotalPerDiemPreSale(Decimal perDiemPreSale, Integer numDaysPreSalePerDiem){

        saManTotalPerDiemPreSale = perDiemPreSale*numDaysPreSalePerDiem;
        return saManTotalPerDiemPreSale;
    }
    
    // --- New Formula to Calculate Total Sales Tax OR GST/HST Rate ----Principal Balance Remaining * Sales Tax OR GST/HST Rate /100
     private static Decimal calcTotalSalesTaxOrGSTHSTRate(Decimal princBalRem, Decimal SalesTaxHSTGST,Decimal PartialPayment, Decimal TotalPerDiemPreSale){
       
        saManTotalSalesTaxHSTGSTRate= (princBalRem - PartialPayment) * SalesTaxHSTGST/100;
        return saManTotalSalesTaxHSTGSTRate;
    }                    
    
     //PST Total: (Total Principal + Total Per Diem Pre-Sale) * PST Rate Percentage
    private static Decimal calcTotalPSTRate(Decimal totalPrincipal, Decimal pstRate, Decimal TotalPerDiemPreSale){
        saManTotalPSTRate= (totalPrincipal + TotalPerDiemPreSale) * pstRate /100;
        return saManTotalPSTRate;
    }
    
        //Total Fees: [Asset Recovery and Transport Fee] + [Repairs and Storage] + [Legal] + [Late Fee] + [Buyout Fee] + [Other Fee]
    private static Decimal calcSAManTotalFees(Decimal assetRecTransFee, Decimal repAndStorage, Decimal legal, Decimal lateFee, Decimal buyoutFee, Decimal otherFee, Decimal TotalTaxes){

        saManTotalFees = (assetRecTransFee + repAndStorage + legal + lateFee + buyoutFee + otherFee + TotalTaxes).setScale(2, System.RoundingMode.Half_Up);
        return saManTotalFees;
    }
    //Calc Principal: [Sale Net] - [Total Per Diem Pre Sale] - [Total Fees]
    private static Decimal calcSAManCalcPrincipal(Decimal saleNet, Decimal totalPerDiemPreSale, Decimal totalFees){

        saManCalcPrincipal = saleNet - totalPerDiemPreSale - totalFees;
        return saManCalcPrincipal;
    }
    
    //Payoff: [Sale Net] + [Total Per Diem Pre Sale] + [Total Fees] 
    private static Decimal calcSAManPayoff(Decimal saleNet, Decimal totalPerDiemPreSale, Decimal totalFees, Decimal parPayment){

        saManPayoffCalc = saleNet + totalPerDiemPreSale - parPayment + totalFees;
        return saManPayoffCalc;
    }
    /*Principal Remaining After Sale: IF ([Calc Principal]>0, ([Total Principal] - [Calc Principal]), [Total Principal])
    private static Decimal calcSAManPrincipalRemainingAfterSale(Decimal totalPrincipal, Decimal calcPrincipal){
        if(calcPrincipal>0){
            saManPrincipalRemainingAfterSale = totalPrincipal-calcPrincipal;
        }
        else{
            saManPrincipalRemainingAfterSale = totalPrincipal;
        }
        return saManPrincipalRemainingAfterSale;
    }*/
    
    //Pre Sale Buyout: [Total Fees] + [Total Per Diem Pre Sale] + [Total Principal]
    private static Decimal calcSAManPreSaleBuyout(Decimal totalFees, Decimal totalPerDiemPreSale, Decimal totalPrincipal){

        saManPreSaleBuyout = (totalFees + totalPerDiemPreSale + totalPrincipal).setScale(2, System.RoundingMode.Half_Up);
        return saManPreSaleBuyout;
    }
    //Buyout: [Total principal] + [Total Fees] + [Total Per Diem Pre Sale] - [Sale Net]
    private static Decimal calcSAManBuyout(Decimal totalPrincipal, Decimal totalFees, Decimal totalPerDiemPreSale, Decimal saleNet){

        saManBuyout = totalPrincipal + totalFees + totalPerDiemPreSale - saleNet;
        return saManBuyout;
    }
     //Per Diem Post Sale Actual: IF ([Sale Net]<=0, 0, ([Principal Remaining After Sale] * ([Interest Rate]/100)/360)
     private static Decimal calcSAManPerDiemPostSaleActual(Decimal saleNet, Decimal princRemAfterSale, Decimal interestRate, Decimal PartialPayment){
    system.debug('salenet' + salenet + ' princremainingaftersale' + princRemAfterSale + 'interest rate' + interestRate + ' par payment ' + PartialPayment);
        if(saleNet<=0){
            saManPerDiemPostSaleActual = 0;
        }
        else{
            saManPerDiemPostSaleActual = ((princRemAfterSale)*(interestRate/100))/360;
        }
        return saManPerDiemPostSaleActual;
    }
       
    // Number of Days Post Sale Per Diem = Excel function Days360(Good Through Date, Proceeds date)
    Private static Integer calcSAManNumberofDaysPostSalePerDiem(Date GoodThrough, Date Proceeds){
    saManNumberofDaysPostSalePerDiem = (GoodThrough.year()- Proceeds.year())*360 + (GoodThrough.month()-Proceeds.month())*30 + (GoodThrough.day()- Proceeds.day());
    system.debug('# of days post ' + saManNumberofDaysPostSalePerDiem);
    return saManNumberofDaysPostSalePerDiem;
    }

   //Total Pre-Sale Buyout = Principal Balance Remaining + Total Per Diem Pre Sale + Total Sales tax Or HST/GST + Total PST Rate + Total Fees
     private static Decimal calcTotalPreSalebuyout(Decimal PrincipalBal, Decimal TotalPerDiemPreSale, Decimal TotalSalesTaxHSTGSTRate, Decimal TotalPSTRate, Decimal TotalFees, Decimal CatInsurance){
          
           saManTotalPreSalebuyout =   (PrincipalBal + TotalPerDiemPreSale + TotalFees + CatInsurance);
           return saManTotalPreSalebuyout;
        }
        
    //Total Post-Sale Buyout = Total Pre-Sale Buyout - Sale Net principal total instead of principal balance remaining
    //Chetts1 ALM 2638
     private static Decimal calcTotalPostSaleBuyout(Decimal TotalPreSalebuyout, Decimal salenet, Decimal PerDiemPostSaleTotal){
           saManTotalPostSalebuyout = TotalPreSalebuyout - salenet + PerDiemPostSaleTotal;
           return saManTotalPostSalebuyout ;
     }
   /* 
    //Per Diem Post Sale: IF ([Per Diem Post Sale Actual<=0, 0, [Per Diem Post Sale Actual])
    private static Decimal calcSAManPerDiemPostSale(Decimal perDiemPostSaleActual){

        if(perDiemPostSaleActual<=0){
            saManPerDiemPostSale = 0;
        }
        else{
            saManPerDiemPostSale = perDiemPostSaleActual;
        }
        return saManPerDiemPostSale;
    }*/
    // New Formula for Per Diem Post Sale = (Total Post Sale Buyout * Interest rate)/360
       private static Decimal calcSAManPerDiemPostSale( Decimal TotalPostSalebuyout, Decimal InterestRate,Decimal PartialPayment){
           saManPerDiemPostSale = ((TotalPostSalebuyout)*InterestRate/100)/360;
           return saManPerDiemPostSale;       
       }
   
    //Total Per Diem Post Sale: [Per Diem Post Sale] * [Number of days Post Sale Per Diem]
    private static Decimal calcSAManTotalPerDiemPostSale(Decimal perDiemPostSale, Integer numDaysPostSale){
    system.debug('perdiempost ' + perDiemPostSale + ' days ' + numDaysPostSale);
        saManTotalPerDiemPostSale = perDiemPostSale.setScale(2, System.RoundingMode.Half_Up)*numDaysPostSale;
        return saManTotalPerDiemPostSale;
    }
    
    
    //Total Buyout: [Buyout] + [Total Per Diem Post Sale]
    private static Decimal calcSAManTotalBuyout(Decimal buyout, Decimal totalPerDiemPostSale){

        saManTotalBuyout = buyout + totalPerDiemPostSale;
        return saManTotalBuyout;
    }
    


    /*
     * This Method and the following private methods are used for calculating Special Account Tax Lease Buyouts
    */ 
    public static void calculateSATaxBuyout(List<Buyout__c> buyouts){
        if(!buyouts.isEmpty() && buyouts.size()>0){
            for(Buyout__c newBuyout:buyouts){
                newBuyout.SA_Tax_Casualty_Value_Rental_Due__c = calcSATaxCasualtyValueRentalDue(newBuyout.SA_Tax_Casualty_Value__c, newBuyout.SA_Tax_Unpaid_Rentals__c, newBuyout.Partial_Payment__c, newBuyout.Sale_Net__c);
                newBuyout.Total_Sales_Tax_OR_GST_HST_Rate__c = calcSATaxTotalSalesTax(newBuyout.SA_Tax_Fair_Market_Value__c,newBuyout.SA_Tax_Casualty_Value__c, newBuyout.Sales_Tax_OR_GST_HST_Rate__c, newBuyout.SA_Tax_Unpaid_Rentals__c, newBuyout.Partial_Payment__c);
                newBuyout.SA_Tax_Total_Fee__c = calcSATaxTotalFee(newBuyout.Asset_Recovery_and_Transport_Fee__c, newBuyout.Repairs_and_Storage__c, newBuyout.Legal__c, newBuyout.CAT_Insurance_BO__c, newBuyout.Late_Charges_Due__c, newBuyout.Buyout_Fee__c, newBuyout.Misc_Charges_Due__c, newBuyout.SA_Tax_Property_Tax__c, newBuyout.SA_Tax_Estimated_Property_Tax__c, newBuyout.Total_Sales_Tax_OR_GST_HST_Rate__c, newBuyout.SA_Tax_SMM_TERP_TAX__c,newBuyout.SA_Tax_Casualty_Value_Rental_Due__c);
                
                
                newBuyout.SA_Tax_Remaining_Due_After_Sale_Net_App__c = calcSATaxRemainingDueAfterSaleNetApplication(saTaxCasualtyValueRentalDue, newBuyout.Sale_Net__c);
                newBuyout.SA_Tax_Total_Buyout__c = calcSATaxTotalBuyout(newBuyout.SA_Tax_Remaining_Due_After_Sale_Net_App__c, newBuyout.SA_Tax_Total_Fee__c);
                newBuyout.SA_Tax_Pre_Sale_Buyout__c = calcSATaxPreSaleBuyout(newBuyout.SA_Tax_Total_Fee__c, newBuyout.SA_Tax_Casualty_Value_Rental_Due__c);
                newBuyout.BO_Tax_Higher_of_FMV_Casualty_Value__c = saTaxHigherOfFMVCasualtyValue;
                newBuyout.BO_Tax_Calculated_Casualty_Value__c = calcSATaxCasualty(newBuyout.SA_Tax_Casualty_Value__c, newBuyout.BO_Tax_Casualty_Value_Percent__c, newbuyout.Active_Asset_Cost__c);
                 
               newBuyout.BO_Tax_Pass_Fail_Amount__c = calcSATaxPassFailandAmount(newBuyout.SA_Tax_Pre_Sale_Buyout__c, newBuyout.Sale_Net__c);
               newBuyout.BO_Tax_Pass_Fail__c = saTaxPassFail;
            update newBuyout;
            }
        }
    }
    //Casualty Value Rental Due: [Casualty Value] + [Unpaid Rentals] - [Partial Payments]
    private static Decimal calcSATaxCasualtyValueRentalDue(Decimal casVal, Decimal unpaidRentals, Decimal parPayments, Decimal saleNet){
        saTaxCasualtyValueRentalDue = casVal + unpaidRentals - parPayments;
        return saTaxCasualtyValueRentalDue;
    }
    
    private static Decimal calcSATaxCasualty(Decimal casualtyVal, Decimal casualtyValPerc, Decimal ActiveCost){
       if(casualtyVal == 0){
            saTaxCalculatedCasualtyValue = (casualtyValPerc * ActiveCost)/100;
        }
        else{
            saTaxCalculatedCasualtyValue = casualtyVal;
        }
        return saTaxCalculatedCasualtyValue;     
      
    }
    //Total Fee: [Asset Recovery and Transport] + [Repairs/Storage] + [Legal] + [Insurance] + [Late Fee] + [Buyout Fee] + [Other Fee] + [Property Tax] + [Estimated Property Tax] + [Sales Tax] + [SMM/TERP Tax]
    private static Decimal calcSATaxTotalFee(Decimal recTrans, Decimal repStorage, Decimal legal, Decimal insurance, Decimal lateFee, Decimal buyoutFee, Decimal other, Decimal propTax, Decimal estPropTax, Decimal salesTax, Decimal smmTerp, Decimal casVal){
        saTaxTotalFee = recTrans + repStorage + legal + insurance + lateFee + buyoutFee + other + propTax + estPropTax + salesTax + smmTerp;
        
        return saTaxTotalFee;
    }
    
    
    
    //Pass/Fail: IF ([Net Investment]< [Sub Total], "PASS", "FAIL")
    //Pass/Fail Amount: [Sub Total] - [Net Investment] 
    private static Decimal calcSATaxPassFailandAmount(Decimal subTotal, Decimal saleNet){

        saTaxPassFailAmount = subTotal - saleNet;

        if(saleNet<subTotal){
            saTaxPassFail = 'Pass';
        }
        else{
            saTaxPassFail = 'Fail';
        }
        
        return saTaxPassFailAmount;
    }
    
    //Total Sales Tax: Higher of FMV/Casualty Value + Unpaid Rentals - Partial Payment Received * Sales Tax Percentage
    private static Decimal calcSATaxTotalSalesTax(Decimal FMV, Decimal casVal, Decimal salesTaxPercent, Decimal unpaidRentals, Decimal parPayments){
        if(FMV > casVal){
            saTaxTotalSalesTax = (FMV + unpaidRentals - parPayments) * salesTaxPercent/100;
            system.debug('FMV greater ' + saTaxTotalSalesTax);
            saTaxHigherOfFMVCasualtyValue = FMV;
        }
        else {
            saTaxTotalSalesTax = (casVal + unpaidRentals - parPayments) * salesTaxPercent/100;
            system.debug('Cas Val greater ' + saTaxTotalSalesTax);
            saTaxHigherOfFMVCasualtyValue = casVal;
        }
        
        return saTaxTotalSalesTax;
    }
    //Pre Sale Buyout: [Total Fee] + [Casualty Value Rental Due]
    private static Decimal calcSATaxPreSaleBuyout(Decimal totalFee, Decimal casValRentalDue){
       system.debug('cas value rental due' + casValRentalDue + ' Total Fees ' + totalFee);
        saTaxPreSaleBuyout = totalFee + casValRentalDue;
        return saTaxPreSaleBuyout;
    }
    //Total Buyout: [Casualty Value Rental Due] - [Sale Net] + [Total Fee]
    private static Decimal calcSATaxTotalBuyout(Decimal RemainingDue, Decimal totalFee){
        system.debug('Remaning due after' + RemainingDue + ' Total Fees ' + totalFee);
        saTaxTotalBuyout = RemainingDue + totalFee;
        system.debug('Total Buyout' + saTaxTotalBuyout);
        return saTaxTotalBuyout;
    }
    //Remaining Due After Sale Net Application: [Casualty Value Rental Due] - [Sale Net]
    private static Decimal calcSATaxRemainingDueAfterSaleNetApplication(Decimal casValRentDue, Decimal saleNet){
        saTaxRemainingDueAfterSaleNetApplication = casValRentDue - salenet;
        return saTaxRemainingDueAfterSaleNetApplication;
    }

}