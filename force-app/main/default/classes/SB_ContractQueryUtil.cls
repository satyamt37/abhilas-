public with sharing class SB_ContractQueryUtil {

    public static String DEFAULT_DATE_FORMAT = 'MM/dd/yyyy';
    public Map<String, Schema.SObjectField> fldObjMap = schema.SObjectType.Buyout__c.fields.getMap();
    public List<Schema.SObjectField> fldObjMapValues = fldObjMap.values();
    
    public Contract_c__c getContract(SB_Contract_Letter__c serviceLetter)
    {
        Contract_c__c result = null;
        try{
            String id = serviceLetter.Contract__c;
            result = [select id, Account__r.Name, Contract_AR_Address__c, Contract_AR_City__c, Contract_AR_Country__c, Contract_AR_Zip_Postal_Code__c, 
                                Name, App_Number_IL__c, Account__r.CCAN__c, Commencement_Date__c, Def_Net_Sale_Proceeds__c, Repo_Expenses__c, 
                                Legal_Expenses__c, Def_Total_Costs__c, Deficiency_Buyout__c, Deficiency_Balance__c, Owner.FirstName, 
                                Owner.LastName, Owner.Phone, Promotion__c, Account__r.Cust_Legal_Name__c, Account__r.Phone, Account__r.Fax, 
                                Continuation_Filed_By__c, Net_Investment__c, Overage_Amount__c, Contract_Type__c, Remit_Code__c, Program_Type__c,
                                Buyout_Code__c, Owner.Email, Contract_AR_State_Province__c , Final_Payment_Date__c , SOURCE__c ,  Branch_Code__c , Purchase_Option_Late_Charge__c , Option_Balloon__c , Account__r.Customer_Classification__c  
                    
                    from Contract_c__c where  id=:id];
        }
        catch(Exception e)
        {
            System.debug(e.getMessage());
        }
        return result;
    }
    
    public list <Buyout__c> getBuyoutList (SB_Contract_Letter__c serviceLetter, list<Buyout__c> buyoutList){
        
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
            result = Database.query(theQuery);
        }
        catch(Exception e)
        {
            System.debug(e.getMessage());
        }
        
        return result;
    }

    public list <Guarantors__c> getGuarantorList (SB_Contract_Letter__c serviceLetter){
        
        list <Guarantors__c> result = new list<Guarantors__c>();
        String contractId = serviceLetter.Contract__c;
        try{
            result = [select Id, Guarantor_Name__c, Guarantor_Address__c, Guarantor_City__c, Guarantor_State__c, Guarantor_Postal_Code__c
                        FROM Guarantors__c WHERE Related_Code__c = '02' and Contract_Number__c =: contractId];
        }
        catch(Exception e)
        {
            System.debug(e.getMessage());
        }
        
        return result;
    }

    public list <Asset__c> getAssetList (SB_Contract_Letter__c serviceLetter, list<Asset__c> assetList){
        
        list <Asset__c> result = new list<Asset__c>();
        String contractId = serviceLetter.Contract__c;
        try{
            string assetQuery = 'select Id, Manufacturer__c, Model__c, SerialNumber__c, Sales_Date__c, Sales_Type__c, Year__c, Equipment_Cost_Percentage__c, Description__c,VIN__c  FROM Asset__c ';
            string whereClause = '';
            if (assetList.size() > 0)
            {
                whereClause = 'WHERE Id IN: assetList';
            }
            else
            {
                whereClause = whereClause + 'WHERE Contract_Number__c =: contractId';
            }
            
            assetQuery = assetQuery + whereClause;
            system.debug ('the asset query is: '+ assetQuery);
            result = database.query(assetQuery);
        }
        catch(Exception e)
        {
            System.debug(e.getMessage());
        }
        
        system.debug ('the asset list is: ' + result);
        return result;
    }
    
    public List<Insurance_Coverage__c> getInsuranceList(SB_Contract_Letter__c serviceLetter, list<Insurance_Coverage__c> insuranceList){
        
        List<Insurance_Coverage__c> result = new List<Insurance_Coverage__c>();
        String contractId = serviceLetter.Contract__c;
        try{
            result = [SELECT Contract__c, Coverage_Type__c, Expiration_Date__c, Fee_Amount__c
                        FROM Insurance_Coverage__c WHERE Id IN: insuranceList]; //Contract__c =: contractId and Include_in_Letter__c = true];
        }
        catch(Exception e)
        {
            System.debug(e.getMessage());
        }
        
        return result;
    }
    

    public salesforcerequestdocumentSfcontractrequ.Contract populateContractInfo(Contract_c__c contractObj)
    {   
        salesforcerequestdocumentSfcontractrequ.Contract result = new salesforcerequestdocumentSfcontractrequ.Contract();
        
        result.AppNumberIL = contractObj.App_Number_IL__c;
        result.CommencementDate = ConverterUtil.toString(contractObj.Commencement_Date__c, DEFAULT_DATE_FORMAT);
        result.CCAN = contractObj.Account__r.CCAN__c;
        result.ContractARAddress = contractObj.Contract_AR_Address__c;
        result.ContractARCity = contractObj.Contract_AR_City__c;
        result.ContractARCountry = contractObj.Contract_AR_Country__c;
        result.ContractARState = contractObj.Contract_AR_State_Province__c;
        result.ContractARZip = contractObj.Contract_AR_Zip_Postal_Code__c;
        result.ContractNumber = contractObj.Name;
        result.CustomerName = contractObj.Account__r.Name;
        result.DefBalance = ConverterUtil.toString(contractObj.Deficiency_Balance__c);
        result.DefBuyout = ConverterUtil.toString(contractObj.Deficiency_Buyout__c);
        result.DefNetSale = ConverterUtil.toString(contractObj.Def_Net_Sale_Proceeds__c);
        result.DefTotalCosts = ConverterUtil.toString(contractObj.Def_Total_Costs__c);
        result.Fax = contractObj.Account__r.Fax;
        result.FiledBy = contractObj.Continuation_Filed_By__c;
        result.LegalExpenses = ConverterUtil.toString(contractObj.Legal_Expenses__c);
        result.NetInvestment = ConverterUtil.toString(contractObj.Net_Investment__c);
        result.Phone = contractObj.Account__r.Phone;
        result.PolicyHolder = contractObj.Account__r.Cust_Legal_Name__c;
        result.Promotion = contractObj.Promotion__c;
        result.RepoExpenses = ConverterUtil.toString(contractObj.Repo_Expenses__c);
        result.UserFirstName = contractObj.Owner.FirstName;
        result.UserLastName = contractObj.Owner.LastName;
        result.UserPhone = contractObj.Owner.Phone;
        result.OverAgeAmount = ConverterUtil.toString(contractObj.Overage_Amount__c);
        result.ContractType = contractObj.Contract_Type__c;
        result.BuyoutCode = contractObj.Buyout_Code__c;
        result.RemitCode = contractObj.Remit_Code__c;
        result.ProgramType = contractObj.Program_Type__c;
        result.UserEmail = contractObj.Owner.Email;
        result.Final_Payment_Date = ConverterUtil.toString(contractObj.Final_Payment_Date__c, DEFAULT_DATE_FORMAT);//mudugkk_ALM_1750
        //1858 start
        result.OptionBalloon = ConverterUtil.toString(contractObj.Option_Balloon__c);
        result.Source = contractObj.SOURCE__c;
        result.BranchCode = contractObj.Branch_Code__c;
        result.PO_LateCharges = ConverterUtil.toString(contractObj.Purchase_Option_Late_Charge__c);
        //1858 end 
        result.CustClassification = contractObj.Account__r.Customer_Classification__c ;  //2204/2205      
        return result;
    }
    
    public salesforcerequestdocumentSfcontractrequ.Buyout populateBuyoutInfo(Buyout__c buyout)
    {
        salesforcerequestdocumentSfcontractrequ.Buyout result = new salesforcerequestdocumentSfcontractrequ.Buyout();
        
        result.AddTax = ConverterUtil.toString(buyout.Additional_Taxes__c);
        result.Amount = ConverterUtil.toString(buyout.BO_Man_Sub_Total__c);
        result.CatIns = ConverterUtil.toString(buyout.CAT_Insurance_BO__c);
        result.LateCharge = ConverterUtil.toString(buyout.Late_Charges_Due__c);
        result.MiscCharge = ConverterUtil.toString(buyout.Misc_Charges_Due__c);
        result.ProcessFee = ConverterUtil.toString(buyout.Buyout_Fee__c);
        result.Date_x = ConverterUtil.toString(buyout.Good_Through_Date__c, DEFAULT_DATE_FORMAT);
        result.Fax = buyout.Company_Fax_Number__c;
        if (buyout.Next_Payment_Due_Date__c != null){
            result.NextDueDate = ConverterUtil.toString(buyout.Next_Payment_Due_Date__c, DEFAULT_DATE_FORMAT);
        }
        else{
            result.NextDueDate = ConverterUtil.toString(buyout.Contract__r.Next_Due_Date__c, DEFAULT_DATE_FORMAT);
        }
        result.OverPayment = ConverterUtil.toString(buyout.Over_Payment__c);
        result.PaymentsMade = ConverterUtil.toString(buyout.Payments_have_been_Made__c);
        result.PerDiemInt = ConverterUtil.toString(buyout.BO_Man_Perdiem_Interest__c);
        result.PreparedBy = buyout.CreatedBy.Name;
        result.SalesTax = ConverterUtil.toString(buyout.BO_Man_Sales_Tax_Amount__c);
        result.PrePayPremium = ConverterUtil.toString(buyout.Pre_Pay_premium__c);
        result.PSTAmount = ConverterUtil.toString(buyout.BO_Tax_PST_Amount__c);
        result.PPTActual = ConverterUtil.toString(buyout.BO_Tax_PPT_Actual__c);
        result.PPTEstimate = ConverterUtil.toString(buyout.BO_Tax_PPT_Estimated__c);
        result.PPTSalesTax = ConverterUtil.toString(buyout.BO_Tax_Sales_Tax_on_PPT__c);
        result.BOSalesTax =  ConverterUtil.toString(buyout.BO_Tax_Sales_Tax_Amount__c);
        result.BuyoutType = buyout.RecordType.Name;
        result.PrincipalRemaining = ConverterUtil.toString(buyout.SA_Man_Principal_Balance_Remaining__c);
        result.PartialPayment = ConverterUtil.toString(buyout.Partial_Payment__c);
        result.TotalInterest = ConverterUtil.toString(buyout.SA_Man_Total_Per_Diem_Pre_Sale__c);
        result.AssetRecovery = ConverterUtil.toString(buyout.Asset_Recovery_and_Transport_Fee__c);
        result.Repairs = ConverterUtil.toString(buyout.Repairs_and_Storage__c);
        result.Legal = ConverterUtil.toString(buyout.Legal__c);
        result.Taxes = ConverterUtil.toString(buyout.SA_Man_Taxes__c);
        result.TotalPayoff = ConverterUtil.toString(buyout.Total_Post_Sale_Buyout_SA_Manual__c);
        result.PerDiemPreSale = ConverterUtil.toString(buyout.SA_Man_Per_Diem_Pre_Sale__c);
        result.LastFullPay = ConverterUtil.toString(buyout.SA_Last_Full_Payment_Made__c, DEFAULT_DATE_FORMAT);
        result.Insurance = ConverterUtil.toString(buyout.CAT_Insurance_BO__c);
        result.OtherFee = ConverterUtil.toString(buyout.Misc_Charges_Due__c);
        result.DateSaleProceeds = ConverterUtil.toString(buyout.SA_Date_Sales_Proceeds_Received__c);
        result.TotalPrincipal = ConverterUtil.toString(buyout.SA_Man_Total_Principal__c);
        result.PrincipalRemainingAfterSale = ConverterUtil.toString(buyout.SA_Man_Principal_Remaining_After_Sale__c);
        result.SaleNet = ConverterUtil.toString(buyout.Sale_Net__c);
        result.PresalePayoff = ConverterUtil.toString(buyout.Total_Pre_Sale_Buyout_SA_Manual__c);
        result.Payoff = ConverterUtil.toString(buyout.SA_Man_Buyout__c);
        result.TotalPDInterestPS = ConverterUtil.toString(buyout.SA_Man_Total_Per_Diem_Post_Sale__c);
        result.InterestRate = ConverterUtil.toString(buyout.SA_Man_Interest_Rate__c);
        result.PDPostSale = ConverterUtil.toString(buyout.SA_Man_Per_Diem_Post_Sale__c);
        result.Explanation = buyout.SA_Explanation_of_Misc_Charges__c;
        result.TaxSubTotal = ConverterUtil.toString(buyout.BO_Tax_Sub_Total__c);
        result.ManualPST = ConverterUtil.toString(buyout.BO_Man_PST_Amount__c);
        result.CasualtyValue = ConverterUtil.toString(buyout.BO_Tax_Higher_of_FMV_Casualty_Value__c);
        result.UnpaidRental = ConverterUtil.toString(buyout.SA_Tax_Unpaid_Rentals__c);
        result.RemainingDueAfterSaleNet = ConverterUtil.toString(buyout.SA_Tax_Remaining_Due_After_Sale_Net_App__c);
        result.EstimatedPropertyTax = ConverterUtil.toString(buyout.SA_Tax_Estimated_Property_Tax__c);
        result.GSTSalesTax = ConverterUtil.toString(buyout.Sales_Tax_OR_GST_HST_Rate__c);
        result.SMMTERP = ConverterUtil.toString(buyout.SA_Tax_SMM_TERP_TAX__c);
        result.RentalDue = ConverterUtil.toString(buyout.SA_Tax_Casualty_Value_Rental_Due__c);
        result.SATaxTotalBuyout = ConverterUtil.toString(buyout.SA_Tax_Total_Buyout__c);
        result.SATaxPresaleBuyout = ConverterUtil.toString(buyout.SA_Tax_Pre_Sale_Buyout__c);
        result.PropertyTax = ConverterUtil.toString(buyout.SA_Tax_Property_Tax__c);
        result.SATaxTotalFee = ConverterUtil.toString(buyout.SA_Tax_Total_Fee__c);
        result.ManTotalBuyout = ConverterUtil.toString(buyout.BO_Man_Total_Buyout__c);
        result.TaxTotalBuyout = ConverterUtil.toString(buyout.BO_Tax_Total_Buyout__c);
        result.SATotalPostSale = ConverterUtil.toString(buyout.Total_Post_Sale_Buyout_SA_Manual__c);
        result.TotalGSTSalesTax = ConverterUtil.toString(buyout.Total_Sales_Tax_OR_GST_HST_Rate__c);
        result.ProceedsDate = ConverterUtil.toString(buyout.Proceeds_Date__c, DEFAULT_DATE_FORMAT);
        result.InsPremiumDue = ConverterUtil.toString(buyout.Insurance_Premium_Due__c);//mudugkk_alm_1750
        result.PerDiemPostSaleTotal = ConverterUtil.toString(buyout.Per_Diem_Post_Sale_Total__c); //chetts1 2638
        return result;
    }

    public salesforcerequestdocumentSfcontractrequ.Guarantor populateGuarantorInfo(Guarantors__c guarantor)
    {
        salesforcerequestdocumentSfcontractrequ.Guarantor result = new salesforcerequestdocumentSfcontractrequ.Guarantor();
        
        result.Name = guarantor.Guarantor_Name__c;
        result.Address = guarantor.Guarantor_Address__c;
        result.City = guarantor.Guarantor_City__c;
        result.State = guarantor.Guarantor_State__c;
        result.postal = guarantor.Guarantor_Postal_Code__c;
        
        return result;
    }
    
    public salesforcerequestdocumentSfcontractrequ.Asset populateAssetInfo(Asset__c assetObj)
    {
        salesforcerequestdocumentSfcontractrequ.Asset result = new salesforcerequestdocumentSfcontractrequ.Asset();
        
        result.Manufacturer = assetObj.Manufacturer__c;
        result.Model = assetObj.Model__c;
        result.SerialNumber = assetObj.SerialNumber__c;
        result.SalesDate = ConverterUtil.toString(assetObj.Sales_Date__c, DEFAULT_DATE_FORMAT);
        result.Type_x = assetObj.Sales_Type__c;
        result.Year = assetObj.Year__c;
        result.EquipmentCostPercentage = ConverterUtil.toString(assetobj.Equipment_Cost_Percentage__c);
        result.Description =assetObj.Description__c ;//1858
        result.PIN_VIN = assetObj.VIN__c;
        return result;
    }
    
    public salesforcerequestdocumentSfcontractrequ.InsuranceCoverage populateInsuranceInfo(Insurance_Coverage__c insurance)
    {
        salesforcerequestdocumentSfcontractrequ.InsuranceCoverage result = new salesforcerequestdocumentSfcontractrequ.InsuranceCoverage();
        
        result.Type_x = insurance.Coverage_Type__c;
        result.Expiration = ConverterUtil.toString(insurance.Expiration_Date__c, DEFAULT_DATE_FORMAT);
        result.Fee = ConverterUtil.toString(insurance.Fee_Amount__c);
        
        return result;
    }
    
    public List<salesforcerequestdocumentSfcontractrequ.InsuranceCoverage> buildInsurance (SB_Contract_Letter__c serviceLetter, list<Insurance_Coverage__c> insuranceList)
    {
        list<salesforcerequestdocumentSfcontractrequ.InsuranceCoverage> result = new list<salesforcerequestdocumentSfcontractrequ.InsuranceCoverage>();
        list<Insurance_Coverage__c> insurance = this.getInsuranceList(serviceLetter, insuranceList);
        
        for (Insurance_Coverage__c i: insurance)
        {
            salesforcerequestdocumentSfcontractrequ.InsuranceCoverage inVO = populateInsuranceInfo (i);
            result.add(inVO);
        }
        
        return result;
    }

    public List<salesforcerequestdocumentSfcontractrequ.Asset> buildAsset (SB_Contract_Letter__c serviceLetter, list<Asset__c> assetList)
    {
        list<salesforcerequestdocumentSfcontractrequ.Asset> result = new list<salesforcerequestdocumentSfcontractrequ.Asset>();
        list<Asset__c> assets = this.getAssetList(serviceLetter, assetList);
        
        for (Asset__c a: assets)
        {
            salesforcerequestdocumentSfcontractrequ.Asset aVO = populateAssetInfo(a);
            result.add(aVo);
        }
        
        return result;
    }

    public List<salesforcerequestdocumentSfcontractrequ.Buyout> buildBuyouts (SB_Contract_Letter__c serviceLetter, list<Buyout__c> buyoutList)
    {
        list<salesforcerequestdocumentSfcontractrequ.Buyout> result = new list<salesforcerequestdocumentSfcontractrequ.Buyout>();
        list<Buyout__c> buyouts = this.getBuyoutList(serviceLetter, buyoutList);
        
        for (Buyout__c bo: buyouts)
        {
            salesforcerequestdocumentSfcontractrequ.Buyout boVO = populateBuyoutInfo (bo);
            result.add(boVO);
        }
        
        return result;
    }
    
    public List<salesforcerequestdocumentSfcontractrequ.Guarantor> buildGuarantors (SB_Contract_Letter__c serviceLetter)
    {
        list<salesforcerequestdocumentSfcontractrequ.Guarantor> result = new list<salesforcerequestdocumentSfcontractrequ.Guarantor>();
        list<Guarantors__c> guarantors = this.getGuarantorList(serviceLetter);
        
        for (Guarantors__c g: guarantors)
        {
            salesforcerequestdocumentSfcontractrequ.Guarantor gVO = populateGuarantorInfo (g);
            result.add(gVO);
        }

        return result;
    }
    
    public void populateClassOne(SB_Contract_Letter__c serviceLetter, salesforcerequestdocumentSfcontractrequ.SFLetters requestVO, list<Asset__c> assetList)
    {
        Contract_c__c contract = getContract (serviceLetter);
        requestVO.Contracts = new salesforcerequestdocumentSfcontractrequ.Contracts();
        requestVO.Contracts.Contract = new salesforcerequestdocumentSfcontractrequ.Contract();
        if(contract != null){
            requestVO.Contracts.Contract = populateContractInfo(contract);
        }
        
        requestVO.Contracts.Contract.Assets = new salesforcerequestdocumentSfcontractrequ.Assets();
        requestVO.Contracts.Contract.Assets.Asset = new list<salesforcerequestdocumentSfcontractrequ.Asset>();
        requestVO.Contracts.Contract.Assets.Asset = this.buildAsset(serviceLetter, assetList);
        
        requestVO.Contracts.Contract.Guarantors = new salesforcerequestdocumentSfcontractrequ.Guarantors();
        requestVO.Contracts.Contract.Guarantors.Guarantor = new list<salesforcerequestdocumentSfcontractrequ.Guarantor>();
        requestVO.Contracts.Contract.Guarantors.Guarantor = this.buildGuarantors(serviceLetter);
    }
    
    public void populateClassTwo(SB_Contract_Letter__c serviceLetter, salesforcerequestdocumentSfcontractrequ.SFLetters requestVO, list<Buyout__c> buyoutList, list<Asset__c> assetList)
    {
        Contract_c__c contract = getContract (serviceLetter);
        requestVO.Contracts = new salesforcerequestdocumentSfcontractrequ.Contracts();
        requestVO.Contracts.Contract = new salesforcerequestdocumentSfcontractrequ.Contract();
        if(contract != null){
            requestVO.Contracts.Contract = populateContractInfo(contract);
        }
        
        requestVO.Contracts.Contract.Assets = new salesforcerequestdocumentSfcontractrequ.Assets();
        requestVO.Contracts.Contract.Assets.Asset = new list<salesforcerequestdocumentSfcontractrequ.Asset>();
        requestVO.Contracts.Contract.Assets.Asset = this.buildAsset(serviceLetter, assetList);
        
        requestVO.Contracts.Contract.Buyouts = new salesforcerequestdocumentSfcontractrequ.Buyouts();
        requestVO.Contracts.Contract.Buyouts.Buyout = new list<salesforcerequestdocumentSfcontractrequ.Buyout>();
        requestVO.Contracts.Contract.Buyouts.Buyout = this.buildBuyouts(serviceLetter, buyoutList);
    }

    public void populateClassThree(SB_Contract_Letter__c serviceLetter, salesforcerequestdocumentSfcontractrequ.SFLetters requestVO, list<Asset__c> assetList, list<Insurance_Coverage__c> insuranceList)
    {
        Contract_c__c contract = getContract (serviceLetter);
        requestVO.Contracts = new salesforcerequestdocumentSfcontractrequ.Contracts();
        requestVO.Contracts.Contract = new salesforcerequestdocumentSfcontractrequ.Contract();
        if(contract != null){
            requestVO.Contracts.Contract = populateContractInfo(contract);
        }
        
        requestVO.Contracts.Contract.Assets = new salesforcerequestdocumentSfcontractrequ.Assets();
        requestVO.Contracts.Contract.Assets.Asset = new list<salesforcerequestdocumentSfcontractrequ.Asset>();
        requestVO.Contracts.Contract.Assets.Asset = this.buildAsset(serviceLetter, assetList);
        
        requestVO.Contracts.Contract.InsuranceCoverages = new salesforcerequestdocumentSfcontractrequ.InsuranceCoverages();
        requestVO.Contracts.Contract.InsuranceCoverages.InsuranceCoverage = new list<salesforcerequestdocumentSfcontractrequ.InsuranceCoverage>();
        requestVO.Contracts.Contract.InsuranceCoverages.InsuranceCoverage = this.buildInsurance(serviceLetter, insuranceList);
    }

    public void populateClassFour(SB_Contract_Letter__c serviceLetter, salesforcerequestdocumentSfcontractrequ.SFLetters requestVO, list<Buyout__c> buyoutList, list<Asset__c> assetList)
    {
        Contract_c__c contract = getContract (serviceLetter);
        requestVO.Contracts = new salesforcerequestdocumentSfcontractrequ.Contracts();
        requestVO.Contracts.Contract = new salesforcerequestdocumentSfcontractrequ.Contract();
        if(contract != null){
            requestVO.Contracts.Contract = populateContractInfo(contract);
        }
        
        requestVO.Contracts.Contract.Assets = new salesforcerequestdocumentSfcontractrequ.Assets();
        requestVO.Contracts.Contract.Assets.Asset = new list<salesforcerequestdocumentSfcontractrequ.Asset>();
        requestVO.Contracts.Contract.Assets.Asset = this.buildAsset(serviceLetter, assetList);
        //requestVO.Contracts.Contract.Assets.Asset = this.buildPartialAsset(serviceLetter, assetList);
        
        requestVO.Contracts.Contract.Buyouts = new salesforcerequestdocumentSfcontractrequ.Buyouts();
        requestVO.Contracts.Contract.Buyouts.Buyout = new list<salesforcerequestdocumentSfcontractrequ.Buyout>();
        requestVO.Contracts.Contract.Buyouts.Buyout = this.buildBuyouts(serviceLetter, buyoutList);
        //requestVO.Contracts.Contract.Buyouts.Buyout = this.buildPartialBuyouts(serviceLetter);
        
    }
}