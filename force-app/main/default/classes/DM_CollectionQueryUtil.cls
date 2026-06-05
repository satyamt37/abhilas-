public with sharing class DM_CollectionQueryUtil {
    
    public static String DEFAULT_DATE_FORMAT = 'MM/dd/yyyy';
    public Map<String, Schema.SObjectField> fldObjMap = schema.SObjectType.Buyout__c.fields.getMap();//naca
    public List<Schema.SObjectField> fldObjMapValues = fldObjMap.values();//naca
    
    public Contract_c__c getContract(Contract_Letter__c contractLetter)
    {
        Contract_c__c result = null;
        try{
            String id = contractLetter.Contract__c;
            result = [select id, Unison_Dealer__c,Total_Late_Charges_Due__c, Contract_AR_Country__c, Commencement_Date__c, Contract_AR_State_Province__c, Contract_AR_County__c, Contract_AR_City__c, 
                      Contract_AR_Address1__c, Contract_AR_Address2__c, Contract_AR_Address3__c, Contract_AR_Address4__c, Contract_AR_Zip_Postal_Code__c, 
                      Contract_Type__c, Past_Due_Total__c, Oldest_Open_Rental_Date__c, Program_Type__c, Name, PastDueSansSubsidy__c, Termination_Date__c,
                      Account__r.CCAN__c, Account__r.Name, Account__r.Phone,Account__r.Account_Ship_To_Country__c, Account__r.Address1__c,Account__r.Account_Ship_To_State_Province__c, Account__r.Account_Ship_To_City__c,Account__r.Account_Ship_To_County__c, Account__r.BILLINGSTREET,Account__r.Account_Addressee_Name__c,Account__r.Account_Ship_To_Address4__c, Account__r.BILLINGCITY, Account__r.BILLINGPOSTALCODE,Account__r.Account_Manager__r.Name,
                      Account__r.BILLINGCOUNTRY,Account__r.Account_Ship_To_Zip_Postal_Code__c, Account__r.BILLINGSTATE, CurrencyIsoCode, Booking_Date__c, Final_Payment_Date__c, Legal_Status_Date__c, Last_Payment_Date__c, Residual__c,  
                      Contract_Bill_To_Address1__c,Account__r.Account_Site_Email__c,Account__r.Federation_Id__c,Contract_Bill_To_Address2__c, Contract_Bill_To_Address3__c , Contract_Bill_To_Address4__c,Contract_Bill_To_City__c, Contract_Bill_To_Country__c, Product_Name__c, 
                      Contract_Bill_To_County__c, Contract_Bill_To_State_Province__c, Contract_Bill_To_Zip_Postal_Code__c, Book_Classification__c, Product_Description__c, Oldest_Reportable_Open_Billable_Date__c ,
                      Option_Balloon__c, Next_Payment_Amount__c  , Total_OEBS_Contract_Due__c, Account__r.Account_Ship_To_Address1__c , Account__r.Fax,   Remit_Code__c,Account_Manager__c , Next_Invoice_Date__c,
                      Purchase_Option_Amount__c,Account__r.Cust_Legal_Name__c,Account__r.Customer_Classification__c,Last_Payment_Received_Amount__c,Def_Net_Sale_Proceeds__c,Deficiency_Buyout__c,SA_Remaining_Balance__c,
                      Days__c,Repo_Expenses__c,Total_Buyout_Additional_Cost__c,Legal_Expenses__c,Deficiency_Due_Date__c,Deficiency_Total_Expenses__c,Dealer_Name__r.name,SA_Beginning_Balance__c,SOURCE__c,Net_Investment__c    
                      ,Customer_Rate__c,Term__c,Gross_Equipment_Cost__c,Payment_Frequency__c,Balance_Remaining__c,Contract_Bill_To_Region__c,Actual_Expired_Termination_Date__c,Last_Contract_Payment_Paid__c,Effective_Date__c
                      
                      FROM Contract_c__c WHERE  id=:id WITH USER_MODE]; // US 63918 - SM - Add Security check
        }
        catch(Exception e)
        {
            System.debug(e.getMessage());
        }
        return result;
    }    
    
    public List<Guarantors__c> getGuarantorList (Contract_Letter__c contractLetter)
    {
        List<Guarantors__c> result = new List<Guarantors__c>();
        try{
            String id = contractLetter.Contract__c;
            String gQuery = 'SELECT Id, Guarantee_Type__c, Guarantor_Name__c,Guarantor_Country__c, Guarantor_Province__c, Guarantor_County__c, ';
            gQuery = gQuery + 'Guarantor_City__c,Guarantor_Addressee_Name__c,Account_Name__c, Guarantor_Address1__c, Guarantor_Address2__c, Guarantor_Address3__c, Guarantor_Address4__c, Guarantor_State__c, ';
            gQuery = gQuery + 'Guarantor_Postal_Code__c, Guarantor_Phone__c, Guarantor_Bill_To_Address_1__c FROM Guarantors__c WHERE Contract_Number__c=:id';
            
           
            if((contractLetter.Letter_Type__c == 'CN-External Letter of Demand with Guarantor')){
                gQuery = gQuery + ' AND Guarantee_Type__c != \'PARTIAL\'';
            }
            
            result = Database.query(gQuery);
        }
        catch(Exception e)
        {
            System.debug(e.getMessage());
        }        
        return result;  
    }
    
    public List<Asset__c> getAssetList (Contract_Letter__c contractLetter)
    {
        List<Asset__c> result = new List<Asset__c>();
        try{
            String id = contractLetter.Contract__c;
            //SP 08/23 added Asset_Status__c
            result = [SELECT Id, Name, Model__c, SerialNumber__c, Description__c, Repossession_agent__c, Year__c, Residual_Amount__c, Manufacturer__c, Motor_Number__c, Repossessed_Date__c, Equipment_Cost_Percentage__c ,Equipment_Cost__c, ASSETDETAILDESCR__c, Asset_Status__c,VIN__c,New_Used__c,Net_Investment__c
                      from Asset__c WHERE Contract_Number__c=:id WITH USER_MODE]; //US 63918 - SM - Add Security check
        }
        catch(Exception e)
        {
            System.debug(e.getMessage());
        }        
        return result;  
    }
    
    public List<Open_Billables__c> getInvoiceList (Contract_Letter__c contractLetter)
    {
        List<Open_Billables__c> result = new List<Open_Billables__c>();
        try{
            String id = contractLetter.Contract__c;
            String iQuery = 'SELECT Id,Invoice_Number__c,Due_Date__c,Total_Transaction__c,Tax_Amount__c,Tax_Amount_Remaining__c, Name, Invice_Date__c,';
            iQuery = iQuery + 'Stream_Type__c,Past_Due_Date__c,Invoice_Amount__c,Invoiced_Amount_Remaining__c, aging__c, France_Stream_Type__c, Dutch_Stream_Type__c, Line_Amount__c, Line_Tax_Amount__c,Remaining__c '; // Added Dutch_Stream_Type__c for BE Letter US98835
            iQuery = iQuery + 'FROM Open_Billables__c WHERE Contract__r.Id=:id ';
            
            iQuery = iQuery + ' and Stream_Type_Purpose__c  != \'SUBSIDY\' '; //ALM_2134
            
            if (contractLetter.Letter_Type__c == 'FR - Summon Letter for Payment ISC' || contractLetter.Letter_Type__c == 'FR - Summon Letter for Payment Leases')
            { iQuery = iQuery + ' and Due_Date__c < Today order by France_Stream_Type__c, Due_Date__c asc';}
            //cea
            if (contractLetter.Letter_Type__c.contains('CEA') )
            { iQuery = iQuery + ' and Due_Date__c < Today order by Due_Date__c asc '; }//cea 
            result = Database.query(iQuery);
        }
        catch(Exception e)
        {
            System.debug(e.getMessage());
        }        
        return result;  
    }
    
    public List<Insurance_Coverage__c> getInsuranceList(Contract_Letter__c contractLetter, list<Insurance_Coverage__c> insuranceList){
        
        List<Insurance_Coverage__c> result = new List<Insurance_Coverage__c>();
        String contractId = contractLetter.Contract__c;
        try{
            result = [SELECT Contract__c, Coverage_Type__c, Expiration_Date__c
                      FROM Insurance_Coverage__c WHERE Id IN: insuranceList WITH USER_MODE]; //Contract__c =: contractId and Include_in_Letter__c = true];
        }
        catch(Exception e)
        {
            System.debug(e.getMessage());
        }
        
        return result;
    }
    
    public List<Related_Receipts__c> getReceiptList (Contract_Letter__c contractLetter)
    {
        List<Related_Receipts__c> result = new List<Related_Receipts__c>();
        try{
            String id = contractLetter.Contract__c;
            result = [SELECT Id,Receipt_Date__c,Amount__c,Due_Date__c,Cash_Applied_Date__c,Stream_Type__c,Invoice_Number__c,Invoice_Amount__c FROM Related_Receipts__c WHERE Contract__r.Id=:id WITH USER_MODE order by Receipt_Date__c desc ]; // US 63918 - SM - Add Security check
        }
        catch(Exception e)
        {
            System.debug(e.getMessage());
        }        
        return result;  
    }
    //naca start
    public list <Buyout__c> getBuyoutList (Contract_Letter__c serviceLetter, list<Buyout__c> buyoutList)
    {
        
        list <Buyout__c> result = new list<Buyout__c>();
        
        try{
            String theQuery = 'SELECT ';
            for(Schema.SObjectField s : fldObjMapValues)
            {
                String theName = s.getDescribe().getName();
                theQuery = theQuery + theName + ',';
            }
            theQuery = theQuery + 'CreatedBy.Name, Recordtype.Name, Contract__r.Next_Due_Date__c FROM Buyout__c WHERE Id IN: buyoutList';
            system.debug('the buyout query = ' + theQuery);
            result = Database.query(String.escapeSingleQuotes(theQuery));
        }
        catch(Exception e)
        {
            System.debug(e.getMessage());
            system.debug ('Something went wrong with the Buyout quey');
        }
        
        return result;
    }
    //naca end
    public List<salesforcerequestdocumentSalesforcedmre.Asset> buildAsset (Contract_Letter__c serviceLetter)
    {
        list<salesforcerequestdocumentSalesforcedmre.Asset> result = new list<salesforcerequestdocumentSalesforcedmre.Asset>();
        list<Asset__c> assets = this.getAssetList(serviceLetter);
        
        for (Asset__c a: assets)
        {
            salesforcerequestdocumentSalesforcedmre.Asset aVO = populateAssetInfo(a);
            result.add(aVo);
        }
        
        return result;
    }
    
    public List<salesforcerequestdocumentSalesforcedmre.Asset> buildSelectedAsset (list<Asset__c> selectedAssetList)
    {
        list<salesforcerequestdocumentSalesforcedmre.Asset> result = new list<salesforcerequestdocumentSalesforcedmre.Asset>();
        
        for (Asset__c a: selectedAssetList)
        {
            salesforcerequestdocumentSalesforcedmre.Asset aVO = populateAssetInfo(a);
            result.add(aVo);
        }
        
        return result;
    }
    
    public List<salesforcerequestdocumentSalesforcedmre.Guarantors> buildGuarantors (Contract_Letter__c serviceLetter)
    {
        list<salesforcerequestdocumentSalesforcedmre.Guarantors> result = new list<salesforcerequestdocumentSalesforcedmre.Guarantors>();
        list<Guarantors__c> guarantors = this.getGuarantorList(serviceLetter);
        
        for (Guarantors__c g: guarantors)
        {
            salesforcerequestdocumentSalesforcedmre.Guarantors gVO = populateGuarantorInfo (g);
            result.add(gVO);
        }
        
        return result;
    }
    
    public List<salesforcerequestdocumentSalesforcedmre.Invoices> buildInvoices (Contract_Letter__c serviceLetter)
    {
        list<salesforcerequestdocumentSalesforcedmre.Invoices> result = new list<salesforcerequestdocumentSalesforcedmre.Invoices>();
        list<Open_Billables__c> invoices = this.getInvoiceList(serviceLetter);
        
        for (Open_Billables__c i: invoices)
        {
            salesforcerequestdocumentSalesforcedmre.Invoices iVO = populateInvoiceInfo (i);
            result.add(iVO);
        }
        
        return result;
    }
    
    public List<salesforcerequestdocumentSalesforcedmre.RelatedReceipt> buildReceipts (Contract_Letter__c serviceLetter)
    {
        list<salesforcerequestdocumentSalesforcedmre.RelatedReceipt> result = new list<salesforcerequestdocumentSalesforcedmre.RelatedReceipt>();
        list<Related_Receipts__c> receipts = this.getReceiptList(serviceLetter);
        
        for (Related_Receipts__c r: receipts)
        {
            salesforcerequestdocumentSalesforcedmre.RelatedReceipt rVO = populateReceiptInfo (r);
            result.add(rVO);
        }
        
        return result;
    }
    //start NaCa
    public List<salesforcerequestdocumentSalesforcedmre.Buyout> buildBuyouts (Contract_Letter__c serviceLetter, list<Buyout__c> buyoutList)
    {
        list<salesforcerequestdocumentSalesforcedmre.Buyout> result = new list<salesforcerequestdocumentSalesforcedmre.Buyout>();
        list<Buyout__c> buyouts = this.getBuyoutList(serviceLetter, buyoutList);
        if(buyouts.size() > 0 ){
            for (Buyout__c bo: buyouts)
            {
                salesforcerequestdocumentSalesforcedmre.Buyout boVO = populateBuyoutInfo (bo);
                result.add(boVO);
            }
        }
        return result;
    }
    public salesforcerequestdocumentSalesforcedmre.Buyout populateBuyoutInfo(Buyout__c buyout)
    {
        salesforcerequestdocumentSalesforcedmre.Buyout result = new salesforcerequestdocumentSalesforcedmre.Buyout();
        
        result.Amount = ConverterUtil.toString(buyout.BO_Man_Sub_Total__c);
        result.LateCharge = ConverterUtil.toString(buyout.Late_Charges_Due__c); 
        result.MiscCharge = ConverterUtil.toString(buyout.Misc_Charges_Due__c);
        result.ProcessFee = ConverterUtil.toString(buyout.Buyout_Fee__c);
        result.Date_x = ConverterUtil.toString(buyout.Good_Through_Date__c, DEFAULT_DATE_FORMAT);
        if (buyout.Next_Payment_Due_Date__c != null){
            result.NextDueDate = ConverterUtil.toString(buyout.Next_Payment_Due_Date__c, DEFAULT_DATE_FORMAT);
        }
        else{
            result.NextDueDate = ConverterUtil.toString(buyout.Contract__r.Next_Due_Date__c, DEFAULT_DATE_FORMAT);
        }
        result.SalesTax = ConverterUtil.toString(buyout.BO_Man_Sales_Tax_Amount__c);//NA-CA Buyoutletters
        result.OverPayment = ConverterUtil.toString(buyout.Over_Payment__c);
        result.PaymentsMade = ConverterUtil.toString(buyout.Payments_have_been_Made__c);
        result.PerDiemInt = ConverterUtil.toString(buyout.BO_Man_Perdiem_Interest__c);
        result.PreparedBy = buyout.CreatedBy.Name;
        result.BuyoutType = buyout.RecordType.Name;
        result.ManualPST = ConverterUtil.toString(buyout.BO_Man_PST_Amount__c);
        //USOracle start
        result.CasualtyValue = ConverterUtil.toString(buyout.BO_Tax_Higher_of_FMV_Casualty_Value__c);
        result.UnpaidRental = ConverterUtil.toString(buyout.SA_Tax_Unpaid_Rentals__c);
        result.RentalDue = ConverterUtil.toString(buyout.SA_Tax_Casualty_Value_Rental_Due__c);
        result.PropertyTax = ConverterUtil.toString(buyout.SA_Tax_Property_Tax__c);
        result.EstimatedPropertyTax = ConverterUtil.toString(buyout.SA_Tax_Estimated_Property_Tax__c);
        result.TotalGSTSalesTax = ConverterUtil.toString(buyout.Total_Sales_Tax_OR_GST_HST_Rate__c);
        result.SMMTERP = ConverterUtil.toString(buyout.SA_Tax_SMM_TERP_TAX__c);
        result.SATaxTotalBuyout = ConverterUtil.toString(buyout.SA_Tax_Total_Buyout__c);
        result.SATaxTotalFee = ConverterUtil.toString(buyout.SA_Tax_Total_Fee__c);
        result.RemainingDueAfterSaleNet = ConverterUtil.toString(buyout.SA_Tax_Remaining_Due_After_Sale_Net_App__c);
        result.ProceedsDate = ConverterUtil.toString(buyout.Proceeds_Date__c, DEFAULT_DATE_FORMAT);
        result.SATaxPresaleBuyout = ConverterUtil.toString(buyout.SA_Tax_Pre_Sale_Buyout__c);
        result.CatIns = ConverterUtil.toString(buyout.CAT_Insurance_BO__c);
        result.PrincipalRemaining = ConverterUtil.toString(buyout.SA_Man_Principal_Balance_Remaining__c);
        result.PartialPayment = ConverterUtil.toString(buyout.Partial_Payment__c);
        result.AssetRecovery = ConverterUtil.toString(buyout.Asset_Recovery_and_Transport_Fee__c);
        result.Repairs = ConverterUtil.toString(buyout.Repairs_and_Storage__c);
        result.Legal = ConverterUtil.toString(buyout.Legal__c);
        result.OtherFee = ConverterUtil.toString(buyout.Misc_Charges_Due__c);
        result.PerDiemPreSale = ConverterUtil.toString(buyout.SA_Man_Per_Diem_Pre_Sale__c);
        result.TotalPrincipal = ConverterUtil.toString(buyout.SA_Man_Total_Principal__c);
        result.PrincipalRemainingAfterSale = ConverterUtil.toString(buyout.SA_Man_Principal_Remaining_After_Sale__c);
        result.SaleNet = ConverterUtil.toString(buyout.Sale_Net__c);
        result.TotalInterest = ConverterUtil.toString(buyout.SA_Man_Total_Per_Diem_Pre_Sale__c);
        result.Payoff = ConverterUtil.toString(buyout.SA_Man_Buyout__c);
        result.TotalPDInterestPS = ConverterUtil.toString(buyout.SA_Man_Total_Per_Diem_Post_Sale__c);
        result.InterestRate = ConverterUtil.toString(buyout.SA_Man_Interest_Rate__c);
        result.PDPostSale = ConverterUtil.toString(buyout.SA_Man_Per_Diem_Post_Sale__c);
        result.Explanation = buyout.SA_Explanation_of_Misc_Charges__c;
        //sv2.1
        result.TotalPayoff = ConverterUtil.toString(buyout.Total_Post_Sale_Buyout_SA_Manual__c);
        result.DateSaleProceeds = ConverterUtil.toString(buyout.SA_Date_Sales_Proceeds_Received__c);
        result.PresalePayoff = ConverterUtil.toString(buyout.Total_Pre_Sale_Buyout_SA_Manual__c);
        result.AddTax = ConverterUtil.toString(buyout.Additional_Taxes__c);
        result.PrePayPremium = ConverterUtil.toString(buyout.Pre_Pay_premium__c);
        result.PPTActual = ConverterUtil.toString(buyout.BO_Tax_PPT_Actual__c);
        result.PPTEstimate = ConverterUtil.toString(buyout.BO_Tax_PPT_Estimated__c);
        result.PPTSalesTax = ConverterUtil.toString(buyout.BO_Tax_Sales_Tax_on_PPT__c);
        result.BOSalesTax = ConverterUtil.toString(buyout.BO_Tax_Sales_Tax_Amount__c);
        result.TaxSubTotal = ConverterUtil.toString(buyout.BO_Tax_Sub_Total__c);
        result.InsPremiumDue = ConverterUtil.toString(buyout.Insurance_Premium_Due__c);
        result.TaxTotalBuyout = ConverterUtil.toString(buyout.BO_Tax_Total_Buyout__c);
        result.ManTotalBuyout = ConverterUtil.toString(buyout.BO_Man_Total_Buyout__c);//54613
        result.LastFullPay = ConverterUtil.toString(buyout.SA_Last_Full_Payment_Made__c, DEFAULT_DATE_FORMAT);//sv2.1      
        // USOracle end 
        return result;}
    
    
    public List<salesforcerequestdocumentSalesforcedmre.Insurance> buildInsurance (Contract_Letter__c serviceLetter, list<Insurance_Coverage__c> insuranceList)
    {
        list<salesforcerequestdocumentSalesforcedmre.Insurance> result = new list<salesforcerequestdocumentSalesforcedmre.Insurance>();
        list<Insurance_Coverage__c> insurance = this.getInsuranceList(serviceLetter, insuranceList);
        
        for (Insurance_Coverage__c i: insurance)
        {
            salesforcerequestdocumentSalesforcedmre.Insurance inVO = populateInsuranceInfo (i);
            result.add(inVO);
        }
        
        return result;
    }
    
    public salesforcerequestdocumentSalesforcedmre.Contract PopulateContractInfo (Contract_c__c contractObj)
    {
        salesforcerequestdocumentSalesforcedmre.Contract result = new salesforcerequestdocumentSalesforcedmre.Contract();
        
        result.ContractNumber = contractObj.Name;
        if(result.ContractNumber != null && result.ContractNumber.startsWith('835-0'))
        {
            result.ContractNumber = result.ContractNumber.substring(4);
        }
        //result.Name = contractObj.Name;
        result.Account = contractObj.Account__r.Name;
        //result.Account_Address1 = contractObj.Account__r.Address1__c;//FR
        result.Account_Address1 = contractObj.Account__r.Account_Ship_To_Address1__c;//opl new field for FR letters
        result.Account_Addressee_Name = contractObj.Account__r.Account_Addressee_Name__c;//3535
        result.Account_Address4 = contractObj.Account__r.Account_Ship_To_Address4__c;//3535
        result.Account_Street = contractObj.Account__r.BILLINGSTREET;//BR andFR letters
        result.Account_City = contractObj.Account__r.BILLINGCITY;//BR and FR letters
        result.Account_County = contractObj.Account__r.Account_Ship_To_County__c;
        result.Account_Country = contractObj.Account__r.BILLINGCOUNTRY;//BR and FR letters
        result.AccountManager = contractObj.Account__r.Account_Manager__r.Name;//AU Letters
        result.Account_State = contractObj.Account__r.BillingState;//BR and FR letters
        result.Account_PostalCode = contractObj.Account__r.BILLINGPOSTALCODE;//BR and FR letters
        result.CCAN = contractObj.Account__r.CCAN__c;
        result.Phone = contractObj.Account__r.Phone;
        result.Commencement_Date = ConverterUtil.toString(contractObj.Commencement_Date__c, DEFAULT_DATE_FORMAT);
        result.Account_Ship_City = contractObj.Account__r.Account_Ship_To_City__c;
        result.Account_State_Province = contractObj.Account__r.Account_Ship_To_State_Province__c;
        result.Account_Ship_PostalCode = contractObj.Account__r.Account_Ship_To_Zip_Postal_Code__c;
        result.Account_Ship_County = contractObj.Account__r.Account_Ship_To_County__c;
        result.Account_Ship_Country = contractObj.Account__r.Account_Ship_To_Country__c;
        result.Account_Site_Email = contractObj.Account__r.Account_Site_Email__c;
        result.Account_Federation_ID = contractObj.Account__r.Federation_Id__c;
        
        //the following fields are commented due to OPL change
        //result.Contract_AR_Address1 = contractObj.Contract_AR_Address1__c;
        //result.Contract_AR_Address2 = contractObj.Contract_AR_Address2__c;
        //result.Contract_AR_Address3 = contractObj.Contract_AR_Address3__c;
        //result.Contract_AR_Address4 = contractObj.Contract_AR_Address4__c;
        //result.Contract_AR_City = contractObj.Contract_AR_City__c;
        //result.Contract_AR_Country = contractObj.Contract_AR_Country__c;
        //result.Contract_AR_County = contractObj.Contract_AR_County__c;
        //result.Contract_AR_State_Province = contractObj.Contract_AR_State_Province__c;
        //result.Contract_AR_Zip_Postal_Code = contractObj.Contract_AR_Zip_Postal_Code__c;
        //result.Contract_Type = contractObj.Contract_Type__c;
        //result.Program_Type = contractObj.Program_Type__c;
        //result.OldestOpenRentalDate = ConverterUtil.toString(contractObj.Oldest_Open_Rental_Date__c, DEFAULT_DATE_FORMAT);
        
        result.OldestOpenRentalDate = ConverterUtil.toString(contractObj.Oldest_Reportable_Open_Billable_Date__c, DEFAULT_DATE_FORMAT);
        result.Contract_AR_Address1 = contractObj.Contract_Bill_To_Address1__c;//opl new field
        result.Contract_AR_Address2 = contractObj.Contract_Bill_To_Address2__c;//opl new field
        result.Contract_AR_Address3 = contractObj.Contract_Bill_To_Address3__c;//opl new field
        result.Contract_AR_Address4 = contractObj.Contract_Bill_To_Address4__c;//opl new field
        result.Contract_AR_City = contractObj.Contract_Bill_To_City__c;//opl new field
        result.Contract_AR_Country = contractObj.Contract_Bill_To_Country__c;//opl new field
        result.Contract_AR_County = contractObj.Contract_Bill_To_County__c;//opl new field
        result.Contract_AR_State_Province = contractObj.Contract_Bill_To_State_Province__c;//opl new field
        result.Contract_AR_Zip_Postal_Code = contractObj.Contract_Bill_To_Zip_Postal_Code__c;//opl new field
        result.Contract_Type = contractObj.Book_Classification__c; //opl new field (replacing contract type)
        result.Program_Type = contractObj.Product_Name__c ;//opl new field (replacing program type)
        
        result.Currency_x = contractObj.CurrencyIsoCode;
        result.Booking_Date = ConverterUtil.toString(contractObj.Booking_Date__c, DEFAULT_DATE_FORMAT);
        result.Final_Payment_Date = ConverterUtil.toString(contractObj.Final_Payment_Date__c, DEFAULT_DATE_FORMAT);
        result.Past_Due_Total = ConverterUtil.toString(contractObj.Past_Due_Total__c);
        result.CustomerRate = ConverterUtil.toString(contractObj.Customer_Rate__c);
        result.NetInvestment = ConverterUtil.toString(contractObj.Net_Investment__c);
        result.Term = ConverterUtil.toString(contractObj.Term__c);
        result.LegalStatusDate = ConverterUtil.toString(contractObj.Legal_Status_Date__c, DEFAULT_DATE_FORMAT);
        //result.PastDueSansSubsidy = ConverterUtil.toString(contractObj.PastDueSansSubsidy__c);
        result.PastDueSansSubsidy = ConverterUtil.toString(contractObj.Total_OEBS_Contract_Due__c);//ALMS 2140/41/42/43/44
        result.TerminationDate = ConverterUtil.toString(contractObj.Termination_Date__c, DEFAULT_DATE_FORMAT);
        result.EffectiveDate = ConverterUtil.toString(contractObj.Effective_Date__c,DEFAULT_DATE_FORMAT);
        result.LastPaymentDate = ConverterUtil.toString(contractObj.Last_Payment_Date__c, DEFAULT_DATE_FORMAT);
        result.Dealer = contractobj.Unison_Dealer__c;//ANZI
        result.TotalLateChargesDue = ConverterUtil.toString(contractobj.Total_Late_Charges_Due__c);//ANZI
        result.Residual = ConverterUtil.toString(contractobj.Residual__c);//ANZI
        result.Option_Balloon = ConverterUtil.toString(contractobj.Option_Balloon__c);//au.final1 and nz.final1
        result.NextPaymentAmount = ConverterUtil.toString(contractobj.Next_Payment_Amount__c);//au.final1 and nz.final1
        result.AccountFax = contractobj.Account__r.Fax;//naca
        result.Remitcode =  contractobj.Remit_Code__c;
        //sv2.1
        
        result.Contract_Bill_To_Address1 = contractObj.Contract_Bill_To_Address1__c; 
        result.Contract_Bill_To_Address2 = contractObj.Contract_Bill_To_Address2__c;
        result.Contract_Bill_To_Address3 = contractObj.Contract_Bill_To_Address3__c;
        result.Contract_Bill_To_Address4  = contractObj.Contract_Bill_To_Address4__c;
        result.Contract_Bill_To_City = contractObj.Contract_Bill_To_City__c;
        result.Contract_Bill_To_County = contractObj.Contract_Bill_To_County__c;
        result.Contract_Bill_To_Zip_Postal_Code = contractObj.Contract_Bill_To_Zip_Postal_Code__c;
        result.Contract_Bill_To_Country = contractObj.Contract_Bill_To_Country__c;
        result.Contract_Bill_To_Region = contractObj.Contract_Bill_To_Region__c;
        result.PurchaseOptionAmount = ConverterUtil.toString(contractobj.Purchase_Option_Amount__c);
        result.PolicyHolder = contractobj.Account__r.Cust_Legal_Name__c;
        result.CustClassification = contractobj.Account__r.Customer_Classification__c;
        result.LastConPayRecAmount = ConverterUtil.toString(contractobj.Last_Payment_Received_Amount__c) ; 
        //sv3 50034/35
        result.ProductDescription = contractobj.Product_Description__c;
        result.DefNetSale= ConverterUtil.toString(contractobj.Def_Net_Sale_Proceeds__c);
        result.DefBuyout = ConverterUtil.toString(contractobj.Deficiency_Buyout__c);
        result.SARemainingBal = ConverterUtil.toString(contractobj.SA_Remaining_Balance__c);
        result.Contract_Past_Days = ConverterUtil.toString(contractobj.Days__c);
        result.RepoExpenses = ConverterUtil.toString(contractobj.Repo_Expenses__c);
        result.TotalBuyoutCost = ConverterUtil.toString(contractobj.Total_Buyout_Additional_Cost__c);
        result.LegalExpenses = ConverterUtil.toString(contractobj.Legal_Expenses__c);
        result.DefeciencyDueDate = ConverterUtil.toString(contractobj.Deficiency_Due_Date__c,DEFAULT_DATE_FORMAT);//3363
        result.DealerName = contractobj.Dealer_Name__r.Name;
        //result.DefTotalExp = ConverterUtil.toString(contractobj.Deficiency_Total_Expenses__c);
        result.SABeginBal = ConverterUtil.toString(contractobj.SA_Beginning_Balance__c);//ALM_54720_50034_35 commneted DefTotalExp
        result.TerritoryManager1=contractobj.Account_Manager__c;//2695
        result.SourceDatabase=contractobj.SOURCE__c;//2944
        result.NextPaymentDate=ConverterUtil.toString(contractobj.Next_Invoice_Date__c,DEFAULT_DATE_FORMAT);//3345
        result.OriginalFinancedAmount=ConverterUtil.toString(contractobj.Gross_Equipment_Cost__c);
        result.RemainingBalance=ConverterUtil.toString(contractobj.Balance_Remaining__c);
        result.BookingDate = ConverterUtil.toString(contractobj.Booking_Date__c,DEFAULT_DATE_FORMAT);
        result.FederationID = contractObj.Account__r.Federation_Id__c;
        result.PaymentFrequency = contractObj.Payment_Frequency__c; // Med SV2 Changes
        result.LastContractPaymentPaid = ConverterUtil.toString(contractObj.Last_Contract_Payment_Paid__c,DEFAULT_DATE_FORMAT); // Med SV2 Changes
        return result;
    }
    
    public salesforcerequestdocumentSalesforcedmre.Asset PopulateAssetInfo (Asset__c assetObj)
    {
        salesforcerequestdocumentSalesforcedmre.Asset result = new salesforcerequestdocumentSalesforcedmre.Asset();
        
        result.Asset_Description = assetObj.Description__c;
        result.Asset_Name = assetObj.Name;
        result.Model = assetObj.Model__c;
        //SP 08/23
        result.Status = assetObj.Asset_Status__c;
        result.Repossesion_agent = assetObj.repossession_agent__c;
        result.SerialNumber = assetObj.serialnumber__c;
        result.AssetYear = assetObj.Year__c;
        result.ResidualAmount = ConverterUtil.toString(assetObj.Residual_Amount__c);
        result.Manufacturer = assetObj.Manufacturer__c;
        result.MotorNumber = assetobj.Motor_Number__c;//anzi
        result.EquipmentCostPercentage = ConverterUtil.toString(assetobj.Equipment_Cost_Percentage__c);//nacabuyout
        result.EquipmentCost = ConverterUtil.toString(assetobj.Equipment_Cost__c); // US 63918 - SM - Add Equipment Cost to the mapping
        result.AddAssetDesc = assetobj.ASSETDETAILDESCR__c;
        result.AdditionalAssetDesc=assetObj.ASSETDETAILDESCR__c;
        result.PIN_VIN=assetObj.VIN__c;
        result.NewUsed = assetObj.New_Used__c;
        result.NetInvestment = ConverterUtil.toString(assetObj.Net_Investment__c);
        return result;
    }
    
    public salesforcerequestdocumentSalesforcedmre.Guarantors PopulateGuarantorInfo (Guarantors__c guarantor)
    {
        salesforcerequestdocumentSalesforcedmre.Guarantors result = new salesforcerequestdocumentSalesforcedmre.Guarantors();
        
        result.Guarantor_Address1 = guarantor.Guarantor_Address1__c;
        result.Guarantor_Address2 = guarantor.Guarantor_Address2__c;
        result.Guarantor_Address3 = guarantor.Guarantor_Address3__c;
        result.Guarantor_Address4 = guarantor.Guarantor_Address4__c;
        result.GuarantorBill2Address1 = guarantor.Guarantor_Bill_To_Address_1__c;
        result.Guarantor_City = guarantor.Guarantor_City__c;
        result.Guarantor_Country = guarantor.Guarantor_Country__c;
        result.Guarantor_County = guarantor.Guarantor_County__c;
        result.Guarantor_Name = guarantor.Guarantor_Name__c;
        result.Guarantor_Addressee_Name = guarantor.Guarantor_Addressee_Name__c;
        result.Account_Name = guarantor.Account_Name__c;
        result.Guarantor_Phone = guarantor.Guarantor_Phone__c;
        result.Guarantor_Postal_Code = guarantor.Guarantor_Postal_Code__c;
        result.Guarantor_Province = guarantor.Guarantor_Province__c;
        result.Guarantor_State = guarantor.Guarantor_State__c;
        
        return result;
    }
    
    public salesforcerequestdocumentSalesforcedmre.Invoices PopulateInvoiceInfo (Open_Billables__c invoice)
    {
        salesforcerequestdocumentSalesforcedmre.Invoices result = new salesforcerequestdocumentSalesforcedmre.Invoices();
        
        result.Invoice_Date = ConverterUtil.toString(invoice.Invice_Date__c, DEFAULT_DATE_FORMAT);
        result.Invoice_Number = invoice.Invoice_Number__c;
        result.Invoice_Amount = ConverterUtil.toString(invoice.Invoice_Amount__c);
        result.DueDate = ConverterUtil.toString(invoice.Due_Date__c, DEFAULT_DATE_FORMAT);
        result.Name = invoice.Name;
        result.PastDueDate = ConverterUtil.toString(invoice.Past_Due_Date__c, DEFAULT_DATE_FORMAT);
        result.StreamType = invoice.Stream_Type__c;
        result.TaxAmount = ConverterUtil.toString(invoice.Tax_Amount__c);
        result.TotalTransactions = ConverterUtil.toString(invoice.Total_Transaction__c);
        result.Aging = invoice.Aging__c;
        result.FrenchStreamType = invoice.France_Stream_Type__c;
        result.DutchStreamType = invoice.Dutch_Stream_Type__c; // Added Dutch_Stream_Type__c for BE Letter US98835
        result.LineAmount = ConverterUtil.toString(invoice.Line_Amount__c);
        result.LineTaxAmount = ConverterUtil.toString(invoice.Line_Tax_Amount__c);
        result.Remaining = ConverterUtil.tostring(invoice.Remaining__c);//CEA  
        result.InvoicedAmountRemainingwithoutVAT = ConverterUtil.toString(invoice.Invoiced_Amount_Remaining__c); //51316
        result.TaxAmountRemaining = ConverterUtil.toString(invoice.Tax_Amount_Remaining__c); //51316
        
        return result;
    }
    
    public salesforcerequestdocumentSalesforcedmre.RelatedReceipt PopulateReceiptInfo (Related_Receipts__c receipt)
    {
        salesforcerequestdocumentSalesforcedmre.RelatedReceipt result = new salesforcerequestdocumentSalesforcedmre.RelatedReceipt();
        
        result.AppliedAmount = ConverterUtil.toString(receipt.Amount__c);
        result.ReceiptDate = ConverterUtil.toString(receipt.Receipt_Date__c, DEFAULT_DATE_FORMAT);
        result.DueDate = ConverterUtil.toString(receipt.Due_Date__c, DEFAULT_DATE_FORMAT);
        result.CashAppliedDate = ConverterUtil.toString(receipt.Cash_Applied_Date__c, DEFAULT_DATE_FORMAT);
        result.StreamType = receipt.Stream_Type__c;
        result.InvoiceNumber = receipt.Invoice_Number__c;
        result.InvoiceAmount = ConverterUtil.toString(receipt.Invoice_Amount__c);
        return result;
    }
    
    public salesforcerequestdocumentSalesforcedmre.Insurance populateInsuranceInfo(Insurance_Coverage__c insurance)
    {
        salesforcerequestdocumentSalesforcedmre.Insurance result = new salesforcerequestdocumentSalesforcedmre.Insurance();
        
        result.Type_x = insurance.Coverage_Type__c;
        result.ExpirationDate = ConverterUtil.toString(insurance.Expiration_Date__c, DEFAULT_DATE_FORMAT);
        
        return result;
    }
    
    public salesforcerequestdocumentSalesforcedmre.ManualFields PopulateManualFields (Contract_Letter__c contractLetter)
    {
        salesforcerequestdocumentSalesforcedmre.ManualFields result = new salesforcerequestdocumentSalesforcedmre.ManualFields();
        
        result.AgingDate = ConverterUtil.toString(contractLetter.Aging_Date__c, DEFAULT_DATE_FORMAT);
        result.AgreedDueDate = ConverterUtil.toString(contractLetter.Agreed_Due_Date__c, DEFAULT_DATE_FORMAT);
        result.AmountField = ConverterUtil.toString(contractLetter.Amount_field__c);
        result.AmountPaidToDate = ConverterUtil.toString(contractLetter.Amount_Paid_to_Date__c);
        result.AmountPayOnAgree = ConverterUtil.toString(contractLetter.Amount_Payable_on_Agreement__c);
        result.AmountTerminationUnderRights = ConverterUtil.toString(contractLetter.Amount_from_Termination_Under_Rights__c);
        result.Attorney = contractLetter.Attorney_At_Law__c;
        result.CaterpillarName = contractLetter.Caterpillar_Name__c;
        result.CaterpillarTitle = contractLetter.Caterpillar_Title__c;
        result.CaterpillarPhoneNumber = contractLetter.Caterpillar_Phone_Number__c;
        result.ContactName = contractLetter.Contact_Name__c;
        result.ContactPhone = contractLetter.Contact_Phone__c;
        result.CurrentDate = ConverterUtil.toString(System.now(), DEFAULT_DATE_FORMAT);
        result.CustomerName = contractLetter.Customer_Name__c;
        result.ContactEmail = contractLetter.Contact_Email__c;
        result.CaseOwner = contractLetter.Case_Owner__c;
        result.DateOfDefault = ConverterUtil.toString(contractLetter.Date_of_Default__c, DEFAULT_DATE_FORMAT);
        result.DateOfIssue = ConverterUtil.toString(contractLetter.Date_of_Issuance__c, DEFAULT_DATE_FORMAT);
        result.DateOfRepo = ConverterUtil.toString(contractLetter.Date_of_Repossession__c, DEFAULT_DATE_FORMAT);
        result.DateTermRegulated = ConverterUtil.toString(contractLetter.Date_on_Term_of_Rights_Regulated__c, DEFAULT_DATE_FORMAT);
        result.DealerBranch = contractLetter.Branch_Name_Of_Dealer__c;
        result.DetailOfEvent = contractLetter.Detail_of_Event__c;
        result.FullPaymentBeforeDate = ConverterUtil.toString(contractLetter.Full_Payment_Before_Date__c, DEFAULT_DATE_FORMAT);
        result.LawFirm = contractLetter.Law_Firm__c;
        result.LawFirmPhone = contractLetter.Telephone_number_of_the_Law_Firm__c;
        result.MxEmail = contractLetter.Mx_Email__c;
        result.MxTollFree = contractLetter.Mx_TollFree__c;
        result.OmanPastDue = ConverterUtil.toString(contractLetter.Oman_Past_Due__c);
        result.OutstandingAmount = ConverterUtil.toString(contractLetter.Outstanding_Amount__c);
        result.PastDueChargeAmount = ConverterUtil.toString(contractLetter.Past_Due_Charge_Amount__c);
        result.PastDueLatestMonth = ConverterUtil.toString(contractLetter.Latest_Month_of_Past_Due__c, DEFAULT_DATE_FORMAT);
        result.PastDueMonthsNumber = ConverterUtil.toString(contractLetter.Number_Of_Months_Past_Due__c);
        result.PastDueOldestMonth = ConverterUtil.toString(contractLetter.Oldest_Month_of_Past_Due__c, DEFAULT_DATE_FORMAT);
        result.RebateAmountOnSettlement = ConverterUtil.toString(contractLetter.Rebate_Amount_calculated_on_Settlement__c);
        result.RepoAgency = contractLetter.Repo_Agency__c;
        result.RepoAgencyAddress = contractLetter.Repo_Agency_Address_Line__c;
        result.RepoAgencyCounty = contractLetter.Repo_Agency_County__c;
        result.RepoAgencyPost = contractLetter.Repo_Agency_Postcode__c;
        result.RepoAgencyVillageA = contractLetter.Repo_Agency_Village1__c;
        result.RepoAgencyVillageB = contractLetter.Repo_Agency_Village2__c;
        result.RepoAgent = contractLetter.Repo_Agent__c;
        result.RepoAgentName = contractLetter.Repo_Agent_Name__c;
        result.TermsOfContract = contractLetter.Terms_of_Contract__c;
        result.TotalArrearsTermReg = ConverterUtil.toString(contractLetter.Total_Arrears_on_Term_of_Right_Regulated__c);
        result.TotalBalanceTermReg = ConverterUtil.toString(contractLetter.Total_Balance_on_Term_of_Right_Regulated__c);
        result.Attention_To = contractLetter.Attn_To__c;
        result.Hire_Purchase_Agreement_Date = ConverterUtil.toString(contractLetter.Hire_Purchase_Agreement_Date__c, DEFAULT_DATE_FORMAT);
        result.Contract_Date = ConverterUtil.toString(contractLetter.Contract_Date__c, DEFAULT_DATE_FORMAT);
        result.Settle_By_Date = ConverterUtil.toString(contractLetter.Settle_By_Date__c, DEFAULT_DATE_FORMAT);
        result.Settlement_Date = ConverterUtil.toString(contractLetter.Settlement_Date__c, DEFAULT_DATE_FORMAT);
        result.Agreement_Date = ConverterUtil.toString(contractletter.Agreement_Date__c, DEFAULT_DATE_FORMAT);
        //Added by Avinash for US_93791 Starts
        result.Signature_Date = ConverterUtil.toString(contractletter.Signature_Date__c, DEFAULT_DATE_FORMAT);
        result.Contract_Signature_Date = ConverterUtil.toString(contractletter.Contract_Signature_Date__c, DEFAULT_DATE_FORMAT); //Added by Avinash for US_97012
        result.Description = contractLetter.Description__c;
        result.Purchase_Amount = contractLetter.Purchase_Amount__c;
        result.Tax = contractLetter.Tax__c;
        result.Tax_Exempt = contractLetter.Tax_Exempt__c;
        result.Mandate_ID = contractLetter.Mandate_ID__c;

        //Added by Avinash for US_93791 End
        //Added by Avinash for US_97000 Starts
        result.Date_de_mise_en_demeure = ConverterUtil.toString(contractletter.Date_de_mise_en_demeure__c, DEFAULT_DATE_FORMAT);
        //Added by Avinash for US_97000 End
        result.Termination_Date = ConverterUtil.toString(contractLetter.Termination_Date__c, DEFAULT_DATE_FORMAT);
        result.Amount_Due = ConverterUtil.toString(contractLetter.Amount_Due__c);
        result.Doc_No = contractLetter.Document_No__c;
        result.Engine_No = contractLetter.Engine_No__c;
        result.Legal_Address = contractLetter.Legal_Address__c;
        result.Contract_Type = contractLetter.Contract_Type__c;
        result.RepName = contractLetter.Customer_Service_Rep_Name__c;
        result.RepEmail = contractLetter.Customer_Service_Rep_Email__c;
        result.RepPhone = contractLetter.Customer_Service_Rep_Phone__c;
        result.TermAmount = ConverterUtil.toString(contractLetter.Termination_Amount__c);
        result.TermTax = ConverterUtil.toString(contractLetter.Termination_Tax__c);
        result.TermTotal = ConverterUtil.toString(contractLetter.Termination_Total__c);
        result.Date_x = ConverterUtil.toString(contractLetter.Date__c, DEFAULT_DATE_FORMAT);
        result.CustomerContact = contractLetter.Customer_Contact__c;
        result.CreatedBy = contractLetter.Created_By__c;
        result.TotalAmountWords = contractLetter.Total_Amount_Words__c;
        result.NumAssets = ConverterUtil.toString(contractLetter.Number_of_Assets__c);
        // result.Phone = contractLetter.Phone__c.replaceAll('[^0-9]', '');
        result.Phone = contractLetter.Phone__c;
        result.DocName = contractLetter.Doc_Name__c;
        result.MailReason = contractLetter.Mail_Reason__c;
        result.TotalAmount = ConverterUtil.toString(contractLetter.Amount_field__c);
        result.DealerName = contractLetter.Dealer_Name__c;
        result.Street = contractLetter.Street__c;
        result.StreetNo = contractLetter.Street_Number__c;
        result.City = contractLetter.City__c;
        result.State = contractLetter.State__c;
        result.AmountDueWords = contractLetter.Amount_Due_Words__c;
        result.Amount = ConverterUtil.toString(contractLetter.Amount__c);
        result.DueDate = ConverterUtil.toString(contractLetter.Due_Date__c, DEFAULT_DATE_FORMAT);
        result.Term = contractLetter.Term__c;
        result.MonthlyPayment = ConverterUtil.toString(contractLetter.Monthly_Payment_Amount__c);
        result.FirstPayment = ConverterUtil.toString(contractLetter.First_Payment_Date__c, DEFAULT_DATE_FORMAT);
        result.MonthlyInterest = ContractLetter.Monthly_Interest_Rate__c;
        result.Collateral = contractLetter.Collateral__c;
        result.MedCompName = contractLetter.MED_Company_Name__c;
        result.CurrentMonthlyPayment = ConverterUtil.toString(contractLetter.Current_Monthly_Payment_Value__c);
        result.MonthtoStart = contractLetter.Month_to_start_payments__c;
        result.YeartoStart = contractLetter.Year_to_start_payments__c;
        result.InsCoName = contractLetter.Insurance_Company_Name__c;
        result.EmailDate = ConverterUtil.toString(contractLetter.Customer_Email_Date__c, DEFAULT_DATE_FORMAT);
        result.InsuranceDocNumber = contractLetter.Ins_Doc_No__c;
        result.InsuranceDate = ConverterUtil.toString(contractLetter.Insurance_Date__c, DEFAULT_DATE_FORMAT);
        result.FullPaymentDate = ConverterUtil.toString(contractLetter.Full_Payment_Date__c, DEFAULT_DATE_FORMAT);
        result.CommencementDate = ConverterUtil.toString(contractLetter.Commencement_Date__c, DEFAULT_DATE_FORMAT);
        result.DocDueDate = ConverterUtil.toString(contractLetter.Document_Due_Date__c, DEFAULT_DATE_FORMAT);
        result.RefinanceDates = contractletter.Installments_Refinance__c;
        result.DealerList = contractletter.Dealer_List__c;
        result.Fax = contractletter.Fax__c;
        // result.Fax = contractletter.Fax__c.replaceAll('[^0-9]', '');
        result.Title = contractletter.Title__c;
        result.ExpirationDate = ConverterUtil.toString(contractletter.Expiration_Date__c, DEFAULT_DATE_FORMAT);
        result.LegalEntity = contractletter.Legal_Entity__c;
        result.LetterSentDate = ConverterUtil.toString(contractletter.Letter_Sent_Date__c, DEFAULT_DATE_FORMAT);
        result.BuyoutDate = ConverterUtil.toString(contractLetter.Buyout_Date__c, DEFAULT_DATE_FORMAT);//1446
        result.InsuranceAmount = ConverterUtil.toString(contractLetter.Insurance_Amount__c);//1446
        result.InsuranceAmountWords = contractLetter.Insurance_Amount_Words__c;//1446
        result.FairMarketValue  = ConverterUtil.toString(contractLetter.Fair_Market_Value__c);//anzi
        result.AgreementInstruction =  contractLetter.Agreement_Instruction__c;//au.final1 and nz.final1
        result.PPA = ConverterUtil.toString(contractLetter.Principal_Payment_Amount__c);//52155
        result.NPA = ConverterUtil.toString(contractLetter.New_Payment_Amount__c);//52155
        result.NTD = ConverterUtil.toString(contractLetter.New_Termination_Date__c,DEFAULT_DATE_FORMAT);//52155
        //result.StatusDate = ConverterUtil.toString(contractLetter.Contract_Status_Date__c, DEFAULT_DATE_FORMAT);
        //result.Dealeraddress = contractLetter.Dealer_Address__c ; 
        result.MaterialReturnDate = ConverterUtil.toString(contractLetter.Material_Return_Date__c, DEFAULT_DATE_FORMAT);//2579
        result.MaterialStipulatedHours  = ConverterUtil.toString(contractLetter.Material_Stipulated_Hours__c);//2579
        result.MaterialCurrentHours =ConverterUtil.toString(contractLetter.Material_Current_Hours__c);//2579
        result.salutation=contractletter.Salutation__c;//2579
        result.NumberOfdays=ConverterUtil.toString(contractletter.Number_Of_Days__c);//2579
        result.GrossSalesPrice = ConverterUtil.toString(contractLetter.Gross_Sales_Price__c); //2957
        result.AdditionalExtendedWarranty = ConverterUtil.toString(contractLetter.Additional_Extended_Warranty__c);
        result.LateCharges= ConverterUtil.toString(contractLetter.Late_Charges__c);
        result.SalesTax = ConverterUtil.toString(contractLetter.Sales_Tax__c);
        result.PersonalPropertyTaxPPT = ConverterUtil.toString(contractLetter.Personal_Property_Tax_PPT__c);
        result.RemainingRent = ConverterUtil.toString(contractLetter.Remaining_Rent__c);
        result.Other = ConverterUtil.toString(contractLetter.Other__c);
        result.Total = ConverterUtil.toString(contractLetter.Total__c);
        result.PO = contractLetter.PO__c;
        result.DueDate1 = ConverterUtil.toString(contractletter.Due_Date_c__c, DEFAULT_DATE_FORMAT);
        result.Termination= ConverterUtil.toString(contractletter.OEBS_Termination_Quote__c); //3345
        result.CaseOwnerTitle = contractLetter.Case_Owner_Title__c;
        result.Guarantor = ConverterUtil.toString(contractLetter.Guarantor__c); //3868
        //result.RepaymentAmount = ConverterUtil.toString(contractLetter.Repayment_Amount__c); //3868
        result.DateofBreachNotice = ConverterUtil.toString(contractLetter.Date_of_Breach_Notice__c,DEFAULT_DATE_FORMAT); //3868
        result.ResolveDate = ConverterUtil.toString(contractLetter.Resolve_Date__c,DEFAULT_DATE_FORMAT); //3868
        result.AUNZDealerAddress = contractLetter.AUNZ_Dealer_Address__c; //3868
        result.PayoutAmount = ConverterUtil.toString(contractLetter.Payout_Amount__c);
        result.Brand = contractLetter.Brand__c;
        result.PurchaseOptionValue = ConverterUtil.toString(contractLetter.Purchase_Option_Value__c);
        result.PolicyNumber = contractLetter.Policy_Number__c;
        result.PowerOfAttorneyGrantedDate = ConverterUtil.toString(contractLetter.Power_Of_Attorney_Granted_Date__c,DEFAULT_DATE_FORMAT); // MED SV2 Changes
        result.CommunicationDate = ConverterUtil.toString(contractLetter.Communication_Date__c,DEFAULT_DATE_FORMAT); // MED SV2 Changes
        result.DateBuyoutIsRequested = ConverterUtil.toString(contractLetter.Date_Buyout_is_Requested__c,DEFAULT_DATE_FORMAT); // MED SV2 Changes
        result.InstallmentFeeAmount = ConverterUtil.toString(contractLetter.Installment_Fee_Amount__c); // MED SV2 Changes
        result.InsuranceFeeAmount = ConverterUtil.toString(contractLetter.Insurance_Fee_Amount__c); // MED SV2 Changes

        If(contractLetter.Dealer_Address__c != null)
        {
            list<string> Dealeraddress = contractLetter.Dealer_Address__c.split('@');
            result.Dealeraddress1 = Dealeraddress[0];
            result.Dealeraddress2 = Dealeraddress[1];
            result.ZipandCity = Dealeraddress[2];
        }
        
        return result;
    }
    
    public salesforcerequestdocumentSalesforcedmre.Contract populateCollectionLetter(Contract_Letter__c serviceLetter)
    {
        salesforcerequestdocumentSalesforcedmre.Contract requestVO = new salesforcerequestdocumentSalesforcedmre.Contract();
        Contract_c__c contract = getContract (serviceLetter);
        system.debug ('selected contract = ' + contract);
        if(contract != null){
            requestVO = populateContractInfo(contract);
        }
        
        system.debug ('request VO is now ' + requestVO);
        
        requestVO.Asset = new list<salesforcerequestdocumentSalesforcedmre.Asset>();
        requestVO.Asset = this.buildAsset(serviceLetter);
        
        requestVO.Guarantors = new list<salesforcerequestdocumentSalesforcedmre.Guarantors>();
        requestVO.Guarantors = this.buildGuarantors(serviceLetter);
        
        requestVO.Invoice = new list<salesforcerequestdocumentSalesforcedmre.Invoices>();
        requestVO.Invoice = this.buildInvoices(serviceLetter);
        
        requestVO.RelatedReceipt = new list<salesforcerequestdocumentSalesforcedmre.RelatedReceipt>();
        requestVO.RelatedReceipt = this.buildReceipts(serviceLetter);
        
        system.debug ('request VO Asset is now ' + requestVO.Asset);
        system.debug ('request VO Guarantors is now ' + requestVO.Guarantors);
        system.debug ('request VO Invoice is now ' + requestVO.Invoice);
        
        return requestVO;
    }
    
    public salesforcerequestdocumentSalesforcedmre.Contract populateCollectionLetterWithSelectedInsurance(Contract_Letter__c serviceLetter, list<Insurance_Coverage__c> selectedinsurancelist)
    {
        salesforcerequestdocumentSalesforcedmre.Contract requestVO = new salesforcerequestdocumentSalesforcedmre.Contract();
        Contract_c__c contract = getContract (serviceLetter);
        system.debug ('selected contract = ' + contract);
        if(contract != null){
            requestVO = populateContractInfo(contract);
        }
        
        requestVO.Insurance = new list<salesforcerequestdocumentSalesforcedmre.Insurance>();
        requestVO.Insurance = this.buildInsurance(serviceLetter, selectedinsurancelist);
        
        return requestVO;
        
    }
    
    public salesforcerequestdocumentSalesforcedmre.Contract populateCollectionLetterWithSelectedAsset(Contract_Letter__c serviceLetter, list<Asset__c> selectedAssetlist)
    {
        salesforcerequestdocumentSalesforcedmre.Contract requestVO = new salesforcerequestdocumentSalesforcedmre.Contract();
        Contract_c__c contract = getContract (serviceLetter);
        system.debug ('selected contract = ' + contract);
        if(contract != null){
            requestVO = PopulateContractInfo(contract);
        }
        
        system.debug ('request VO is now ' + requestVO);
        
        requestVO.Asset = new list<salesforcerequestdocumentSalesforcedmre.Asset>();
        requestVO.Asset = this.buildSelectedAsset(selectedAssetlist);
        
        requestVO.Guarantors = new list<salesforcerequestdocumentSalesforcedmre.Guarantors>();
        requestVO.Guarantors = this.buildGuarantors(serviceLetter);
        
        requestVO.Invoice = new list<salesforcerequestdocumentSalesforcedmre.Invoices>();
        requestVO.Invoice = this.buildInvoices(serviceLetter);
        
        requestVO.RelatedReceipt = new list<salesforcerequestdocumentSalesforcedmre.RelatedReceipt>();
        requestVO.RelatedReceipt = this.buildReceipts(serviceLetter);
        
        system.debug ('request VO Asset is now ' + requestVO.Asset);
        system.debug ('request VO Guarantors is now ' + requestVO.Guarantors);
        system.debug ('request VO Invoice is now ' + requestVO.Invoice);
        system.debug('request VO related is now'+requestVo.RelatedReceipt);
        
        return requestVO;
    }
    //naca
    public salesforcerequestdocumentSalesforcedmre.Contract populateCollectionLetterwithbuyoutAsset(Contract_Letter__c serviceLetter, list<Asset__c> Assetlist , list<Buyout__c> Buyoutlist)
    {
        salesforcerequestdocumentSalesforcedmre.Contract requestVO = new salesforcerequestdocumentSalesforcedmre.Contract();
        Contract_c__c contract = getContract (serviceLetter);
        system.debug ('selected contract = ' + contract);
        if(contract != null){
            requestVO = populateContractInfo(contract);
        }
        
        system.debug ('request VO is now ' + requestVO);
        
        requestVO.Asset = new list<salesforcerequestdocumentSalesforcedmre.Asset>();
        requestVO.Asset = this.buildSelectedAsset(Assetlist);
        
        //naca
        requestVO.Buyouts = new salesforcerequestdocumentSalesforcedmre.Buyouts();
        requestVO.Buyouts.Buyout = new list<salesforcerequestdocumentSalesforcedmre.Buyout>();
        requestVO.Buyouts.Buyout = this.buildBuyouts(serviceLetter , buyoutlist );
        
        
        system.debug ('request VO Asset is now ' + requestVO.Asset);
        system.debug ('request VO Buyouts are ' + requestVO.Buyouts.Buyout);
        
        return requestVO;
    } //naca end 
    
}