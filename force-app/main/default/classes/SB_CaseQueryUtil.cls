public with sharing class SB_CaseQueryUtil {
   
    public static String DEFAULT_DATE_FORMAT = 'MM/dd/yyyy';
    public String buyoutAmount {get; set;}
    public String dealerName {get; set;}


    //public SB_Ref_Table__c refClass {get; set;} //1664
    public Letter_Reference_Table__mdt refClass {get; set;}
    public Case getCase(SB_Case_Letter__c serviceLetter)
    {
        Case result = null;
        try{
            String id = serviceLetter.Case__c;
            result = [select id, CaseNumber, CreatedBy.Name, Account.Name,Account.Phone, Account.CCAN__c, Account.AccountNumber, 
                            Account.Disputed_Charges_AFI_TSYS__c, Account.Outstanding_Balance__c,
                            Account.Customer_Since__c, Account.Product_Type_TSYS__c, Account.Source__c,
                            Owner.FirstName, Owner.LastName, Owner.Title, Summary__c, Priority,
                            Owner.Phone, Months_Due__c, Date_Due__c, Amount_Due__c, Approved_By__c,
                            Account.Account_AR_Address__c, Account.Account_AR_City__c, Account.Account_AR_State__c,
                            Account.Account_AR_Zip__c,Dealer_Region__c,Account.CurrencyIsoCode, Account.Customer_Division__c, 
                            Account.Account_Ship_To_Address1__c , Account.Account_Ship_To_Address2__c , Account.Account_Ship_To_Address3__c, Account.Account_Ship_To_Address4__c ,
                            Account.Account_Ship_To_City__c, Account.Account_Ship_To_State_Province__c, Account.Account_Ship_To_Zip_Postal_Code__c ,
                            Account.Account_Oldest_Reportable_Open_Billable__c , Account.Account_Days_Past_Due__c , Account.Account_Total_Due__c ,
                            Account.Prior_Interest_Charged_YTD__c,
                            Account.Prior_Interest_Charges_Paid_YTD__c

                        from Case where  id=:id WITH USER_MODE];//anzi_opl
        }
        catch(Exception e)
        {
            System.debug(e.getMessage());
        }
        return result;
    }
    
     public list <Contract_c__c> getSelectedContractList (Set<String> conIds){
     
      return [select Id,Account__r.Address1__c, Account__r.Address2__c , Account__r.Address3__c ,Account__r.Name,
                            Account__r.billingstreet, Account__r.billingcity , Account__r.billingstate , 
                            Account__r.billingPostalCode, Account__r.BillingCountry, Contract_AR_City__c, Contract_AR_State_Province__c,  Dealer_Name__r.Name,
                            Contract_AR_Country__c, Contract_AR_Zip_Postal_Code__c, Contract_Type__c,
                            Commencement_Date__c, Name, Net_Investment__c, Remaining_Ins_Premium__c,
                            App_Number_IL__c, Contract_AR_Address__c, Program_Type__c, Payment_Amount__c, Disposition_Date__c,
                            Total_Late_Charges_Due__c, Total_Miscellaneous_Items_Due__c,Branch__c,Contract_AR_Address1__c,Contract_AR_Address2__c,Contract_AR_Address3__c,
                            CCAN__c,Account__r.Past_Due_Total__c,Total_OEBS_Contract_Due__c,CurrencyIsoCode,Product_Description__c, Book_Classification__c, SHARING_CMF__c, Total_Insurance_Due__c,SHARING_CPF__c, Actual_Expired_Termination_Date__c ,Days__c, Past_Due_Total__c,  
                            Contract_Bill_To_Address1__c , Contract_Bill_To_Address2__c , Contract_Bill_To_Address3__c, Contract_Bill_To_City__c, Contract_Bill_To_State_Province__c,Contract_Bill_To_Zip_Postal_Code__c,Next_Payment_Amount__c , Last_Deficiency_Payment_Date__c,Payment_Method__c,Regional_Office__c 
                             
                            
                        FROM Contract_c__c WHERE  id IN: conIds WITH USER_MODE];
     }
    
    public list <Contract_c__c> getContractList (SB_Case_Letter__c serviceLetter){
        list <Contract_c__c> result = new list<Contract_c__c>();
        List<CaseContract__c> caseContract = new list<CaseContract__c>();
        String CaseId = serviceLetter.Case__c;
        list<string> contractId = new list<string>();
        try{
            caseContract = [select Id, Case__c, Contract__c from CaseContract__c where Case__c =: CaseId WITH USER_MODE];
            for (CaseContract__c c:caseContract){
                contractId.add(c.Contract__c);
            }
        }
        catch(Exception e)
        {
            System.debug(e.getMessage());
        }
        try{
            result = [select Id,Account__r.Address1__c, Account__r.Address2__c , Account__r.Address3__c ,Account__r.Name,
                            Account__r.billingstreet, Account__r.billingcity , Account__r.billingstate , 
                            Account__r.billingPostalCode, Account__r.BillingCountry, Contract_AR_City__c, Contract_AR_State_Province__c,  Dealer_Name__r.Name,
                            Contract_AR_Country__c, Contract_AR_Zip_Postal_Code__c, Contract_Type__c,
                            Commencement_Date__c, Name, Net_Investment__c, Remaining_Ins_Premium__c,
                            App_Number_IL__c, Contract_AR_Address__c, Program_Type__c, Payment_Amount__c, Disposition_Date__c,
                            Total_Late_Charges_Due__c, Total_Miscellaneous_Items_Due__c,Branch__c,Contract_AR_Address1__c,Contract_AR_Address2__c,Contract_AR_Address3__c,
                            CCAN__c,Account__r.Past_Due_Total__c,Total_OEBS_Contract_Due__c,CurrencyIsoCode,Product_Description__c, Book_Classification__c, SHARING_CMF__c, Total_Insurance_Due__c,SHARING_CPF__c, Actual_Expired_Termination_Date__c , 
                            Contract_Bill_To_Address1__c , Contract_Bill_To_Address2__c , Contract_Bill_To_Address3__c, Contract_Bill_To_City__c, Contract_Bill_To_State_Province__c,Contract_Bill_To_Zip_Postal_Code__c,   Next_Payment_Amount__c ,Last_Deficiency_Payment_Date__c,Payment_Method__c,Regional_Office__c , Days__c, Past_Due_Total__c,  
                            (select Buyout_Amount__c, Dealer_Name__c, Total_Open_Payments__c from CaseContracts__r where Case__c =: CaseID) 
                            
                        FROM Contract_c__c WHERE  id IN: contractId WITH USER_MODE];//anzi (select Remaining__c, Due_Date__c from Open_Billables__r where Contract__c =: contractId)
        }
        catch(Exception e)
        {
            System.debug(e.getMessage());
        }
        
        return result;
    }
    
    public List<Asset__c> getAssetList(List<Contract_c__c> contracts){
        
        List<Asset__c> result = new List<Asset__c>();
        try{
            result = [SELECT Contract_Number__c, Year__c, Model__c, Manufacturer__c, Equipment_Type__c, SOURCE__c,
                            SerialNumber__c,VIN__c, Dealer_Name__r.Name, Disposition_Date__c, Attachments__c, ASSETDETAILDESCR__c, 
                            Cat_Used_Model__c, Cat_Used_Year__c, Description__c, Purchase_Option_Amount__c,Motor_Number__c,ProductFamily__c
                        FROM Asset__c WHERE Contract_Number__c IN :contracts WITH USER_MODE];//Edited for anzi case letters
        }
        catch(Exception e)
        {
            System.debug(e.getMessage());
        }
        
        return result;
    }
    
     //3383
    public List<Asset__c> getAssetListInfo(list<Asset__c> assetList){
        system.debug ('selected asset is ' + assetList);
        List<Asset__c> result = new List<Asset__c>();
        Set<id> assetIds = new Set<id>();
        
        for(Asset__c a:assetList){
        assetIds.add(a.id);
        }
        try{
            result = [SELECT Contract_Number__c, Year__c, Model__c, Manufacturer__c, Equipment_Type__c, SOURCE__c,
                            SerialNumber__c,VIN__c, Dealer_Name__r.Name, Disposition_Date__c, Attachments__c, ASSETDETAILDESCR__c, 
                            Cat_Used_Model__c, Cat_Used_Year__c, Description__c, Purchase_Option_Amount__c,Motor_Number__c,ProductFamily__c
                        FROM Asset__c WHERE Id IN :assetids WITH USER_MODE];
        }
        catch(Exception e)
        {
            System.debug(e.getMessage());
        }
        
        return result;
    }//3383
    
    
    public List<Asset__c> getAssetListFromCaseAsset(SB_Case_Letter__c serviceLetter){
        
        List<Asset__c> result = new List<Asset__c>();
        List<CaseAssets__c> caseAssets = new list<CaseAssets__c>();
        String CaseId = serviceLetter.Case__c;
        list<string> assetId = new list<string>();
        try{
            caseAssets = [select Id, Case__c, Asset__c from CaseAssets__c where Case__c =: CaseId WITH USER_MODE];
            for (CaseAssets__c a:caseAssets){
                assetId.add(a.Asset__c);
            }
        }
        catch(Exception e)
        {
            System.debug(e.getMessage());
        }
        try{
            result = [SELECT Contract_Number__c, Year__c, Model__c, Manufacturer__c, Equipment_Type__c, 
                            SerialNumber__c,VIN__c, Dealer_Name__r.Name, Disposition_Date__c, Purchase_Option_Amount__c,
                            Cat_Used_Model__c, Cat_Used_Year__c, Description__c, ASSETDETAILDESCR__c, SOURCE__c,Motor_Number__c,ProductFamily__c
                        FROM Asset__c WHERE Id IN :assetId WITH USER_MODE];
        }
        catch(Exception e)
        {
            System.debug(e.getMessage());
        }
        
        return result;
    }
    
    public List<Guarantors__c> getGuarantorList(List<Contract_c__c> contracts){
        
        List<Guarantors__c> result = new List<Guarantors__c>();
        try{
            result = [SELECT Contract_Number__c,Guarantor_Name__c,Guarantor_Country__c,Guarantor_Province__c, 
                        Guarantor_County__c, Guarantor_City__c, Guarantor_Address1__c,Guarantor_Address2__c,
                        Guarantor_Address3__c,Guarantor_Address4__c,Guarantor_Address__c,Guarantor_Postal_Code__c,
                        Guarantor_Phone__c, Guarantor_State__c, Guarantor_Bill_To_Address_1__c, Guarantor_Bill_To_Address_2__c,Guarantor_Bill_To_Address_3__c,Guarantor_Bill_To_Address_4__c 
                        FROM Guarantors__c 
                        where Contract_Number__c IN : contracts WITH USER_MODE];//edited for ALM 721
                            //removed where condition for indonesia case letters 
                            //WHERE (Related_Code__c = '02' or Related_Code__c = '14' or Related_Code__c = '21' or Related_Code__c = '11') and

        }
        catch(Exception e)
        {
            System.debug(e.getMessage());
        }
        
        return result;
    }
    
    
    public List<Open_Billables__c> gOpenBillablelist (List<Contract_c__c> contracts) 
    {
         List<Open_Billables__c> result = new List<Open_Billables__c>();
         try{
            result = [SELECT Id,Invoice_Number__c,Due_Date__c,Remaining__c, Name, Invice_Date__c,Contract__r.id FROM Open_Billables__c  WHERE Contract__r.id IN :contracts and Stream_Type_Purpose__c  != 'SUBSIDY' and Aging__c != 'Current' WITH USER_MODE order by Due_Date__c asc ];
            }
        catch(Exception e)
           {
            System.debug(e.getMessage());
            }
        
         return result;
    }
    //1664start
    //public List<Asset_Location__c> getassetlocation (List<Asset__c> assetlist , SB_Case_Letter__c serviceLetter , SB_Ref_Table__c refClass) {
    public List<Asset_Location__c> getassetlocation (List<Asset__c> assetlist , SB_Case_Letter__c serviceLetter ,Letter_Reference_Table__mdt refClass) {
        List<Asset_Location__c> result = new List<Asset_Location__c>();
        
         try{
             if (serviceLetter.Letter_Type__c == 'AU.AGENTLTR1'){
            result = [SELECT Id,Install_At_Address_1__c,Install_At_Address_2__c,Install_At_Address_3__c, 
            Install_At_City__c,Install_At_State_Province__c,Install_At_Zip_Postal_Code__c,Asset__r.id from Asset_Location__c  WHERE Asset__r.id IN :assetlist WITH USER_MODE order by LastModifiedDate desc limit 1];
             }}
        catch(Exception e)
           {
            System.debug(e.getMessage());
            }
        
        system.debug ('assetlocation result is: ' + result);
            system.debug ('Letter Type is ' + serviceLetter.Letter_Type__c );
    return result;
        }
    public salesforcedocumentlibSfcaserequest.assetlocation populateassetlocationsInfoToClass(Asset_Location__c Astloc)
    {
    salesforcedocumentlibSfcaserequest.assetlocation result = new salesforcedocumentlibSfcaserequest.assetlocation();
    
     result.Address1 = Astloc.Install_At_Address_1__c;
     result.Address2 = Astloc.Install_At_Address_2__c;
     result.Address3 = Astloc.Install_At_Address_3__c;
     result.City = Astloc.Install_At_City__c;
     result.State = Astloc.Install_At_State_Province__c;
     result.ZIP = Astloc.Install_At_Zip_Postal_Code__c;
        system.debug ('assetlocation result is: ' + result);
     return result;
    }
      //1664end
        
    public salesforcedocumentlibSfcaserequest.Case_x populateCaseInfoToClass(Case caseObj)
    {   
        salesforcedocumentlibSfcaserequest.Case_x result = new salesforcedocumentlibSfcaserequest.Case_x();
        
        result.CaseNumber = caseObj.CaseNumber;
        result.AccountName = caseObj.Account.Name;
        result.AccountPhone = caseObj.Account.Phone;
        result.CCAN = caseObj.Account.CCAN__c;
        result.OwnerFirstName = caseObj.Owner.FirstName;
        result.OwnerLastName = caseObj.Owner.LastName;
        result.UserPhone = caseObj.Owner.Phone;
        result.OwnerTitle = caseObj.Owner.Title;
        result.UserDivision = 'dummy division';
        result.MonthsDue = caseObj.Months_Due__c;
        result.DateDue = ConverterUtil.toString(caseObj.Date_Due__c, DEFAULT_DATE_FORMAT);
        result.AmountDue = ConverterUtil.toString(caseObj.Amount_Due__c);
        result.Summary = caseObj.Summary__c;
        result.Priority = caseObj.Priority;
        result.ApprovedBy = caseObj.Approved_By__c;
        result.AccountNumber = caseObj.Account.AccountNumber;
        result.DisputedCharges = ConverterUtil.toString(caseObj.Account.Disputed_Charges_AFI_TSYS__c);
        result.Source = caseObj.Account.Source__c;
        result.OutstandingBalance = ConverterUtil.toString(caseObj.Account.Outstanding_Balance__c);
        result.CustomerSince = ConverterUtil.toString(caseObj.Account.Customer_Since__c, DEFAULT_DATE_FORMAT);
        result.ProductType = caseObj.Account.Product_Type_TSYS__c;
        result.AccountARAddress = caseObj.Account.Account_AR_Address__c;
        result.AccountARCity = caseObj.Account.Account_AR_City__c;
        result.AccountARState = caseObj.Account.Account_AR_State__c;
        result.AccountARZip = caseObj.Account.Account_AR_Zip__c;
        result.DealerRegion = caseObj.Dealer_Region__c; 
        result.Currency_x = caseobj.Account.CurrencyIsoCode;//anzi
        result.Accountship2Address1 = caseobj.Account.Account_Ship_To_Address1__c;//anzi_opl
        result.Accountship2Address2=caseobj.Account.Account_Ship_To_Address2__c;//anzi_opl
        result.Accountship2Address3=caseobj.Account.Account_Ship_To_Address3__c;//anzi_opl
        result.Accountship2City=caseobj.Account.Account_Ship_To_City__c;//anzi_opl
        result.Accountship2State=caseobj.Account.Account_Ship_To_State_Province__c;//anzi_opl
        result.AccountPriorInterestCharged=String.ValueOf(caseobj.Account.Prior_Interest_Charged_YTD__c);//US_77009
        result.AccountPriorInterestPaid=String.ValueOf(caseobj.Account.Prior_Interest_Charges_Paid_YTD__c);//US_77009
        
        result.Accountship2Zip=caseobj.Account.Account_Ship_To_Zip_Postal_Code__c;//anzi_opl
        result.CustomerDivision = caseobj.Account.Customer_Division__c;
        result.OldestReportableOpenBillable = ConverterUtil.toString(caseObj.Account.Account_Oldest_Reportable_Open_Billable__c,DEFAULT_DATE_FORMAT); //3685 ALM
        result.AccountDaysPastDue = ConverterUtil.toString(caseObj.Account.Account_Days_Past_Due__c); //3685 ALM
        result.AccountTotalDue = ConverterUtil.toString(caseObj.Account.Account_Total_Due__c); // 3685 ALM
        result.CreatedBy = String.valueOf(caseObj.CreatedBy.Name);
        return result;
    }
    
    public void populateContractInfoToClass(Contract_c__c contract, salesforcedocumentlibSfcaserequest.Contract vo)
    {
        list<CaseContract__c> caseContract = contract.CaseContracts__r;

        //anzi
        list<Open_Billables__c> openbillables = contract.Open_Billables__r;
        vo.ContractARAddress = contract.Contract_AR_Address__c;
        vo.ContractArCity = contract.Contract_AR_City__c;
        vo.ContractArState = contract.Contract_AR_State_Province__c;
        vo.ContractArZip = contract.Contract_AR_Zip_Postal_Code__c;
        vo.ContractType = contract.Contract_Type__c;
        vo.CommencementDate = ConverterUtil.toString(contract.Commencement_Date__c, DEFAULT_DATE_FORMAT);
        vo.ContractNumber = contract.Name;
        vo.NetInvestment = ConverterUtil.toString(contract.Net_Investment__c);
        vo.RemainingPremium = ConverterUtil.toString(contract.Remaining_Ins_Premium__c);
        vo.AppNumberIL = contract.App_Number_IL__c;
        vo.ProgramType = contract.Program_Type__c;//opl_hidden
        vo.PaymentAmount = ConverterUtil.toString(contract.Payment_Amount__c);
        vo.DispositionDate = ConverterUtil.toString(contract.Disposition_Date__c, DEFAULT_DATE_FORMAT);
        vo.LateCharges = ConverterUtil.toString(contract.Total_Late_Charges_Due__c);
        vo.DaysDue = ConverterUtil.toString(contract.Days__c);//3435
        vo.PastTotal = ConverterUtil.toString(contract.Past_Due_Total__c);//3435
        vo.MiscPastDue = ConverterUtil.toString(contract.Total_Miscellaneous_Items_Due__c);
        vo.Branch = contract.Branch__c;
        vo.TotalInsuranceDue = ConverterUtil.toString(contract.Total_Insurance_Due__c);//1973
        //anzi start       

        vo.ProductDescription = contract.Product_Description__c;//OPL new field
        vo.Currency_x = contract.CurrencyIsoCode;
        vo.CCAN = Contract.CCAN__c;
        vo.PastDueTotal = ConverterUtil.tostring(contract.Account__r.Past_Due_Total__c);
        vo.TotalOEBSContractDue = ConverterUtil.tostring(contract.Total_OEBS_Contract_Due__c);
        vo.BookClassification = contract.Book_Classification__c;
        //vo.AcCity  = contract.Account__r.billingcity;
        //vo.AcState = contract.Account__r.billingstate;
        //vo.AcZip   = contract.Account__r.billingPostalCode;
        //vo.AcAddress1 = contract.Account__r.Address1__c;//opl
        //vo.AcAddress2 = contract.Account__r.Address2__c; //opl
        //vo.AcAddress3 = contract.Account__r.Address3__c;//opl
        
        vo.AcName     = contract.Account__r.Name;
        vo.CMF = ConverterUtil.tostring(contract.SHARING_CMF__c );//1841
        //anzi end
        //nacanada
        vo.TerminationDate = ConverterUtil.toString(contract.Actual_Expired_Termination_Date__c ,DEFAULT_DATE_FORMAT);
        vo.CPF = ConverterUtil.tostring(contract.SHARING_CPF__c );
        vo.ContractBill2Address1 = contract.Contract_Bill_To_Address1__c;
        vo.ContractBill2Address2 = contract.Contract_Bill_To_Address2__c;
        vo.ContractBill2Address3 = contract.Contract_Bill_To_Address3__c;
        vo.ContractBill2City = contract.Contract_Bill_To_City__c;
        vo.ContractBill2State = contract.Contract_Bill_To_State_Province__c;
        vo.ContractBill2Zip = contract.Contract_Bill_To_Zip_Postal_Code__c;
        vo.NPA = ConverterUtil.tostring(contract.Next_Payment_Amount__c);//50040
        vo.LastDefPaymentDate = ConverterUtil.toString(contract.Last_Deficiency_Payment_Date__c, DEFAULT_DATE_FORMAT);//3340
        //nacanada
        //NA-US ALM_50005
        vo.ConPaymentMethod = contract.Payment_Method__c;
        vo.ConRegOffice = contract.Regional_Office__c;
        //NA-US
        if (caseContract.size()>0)
        {
            vo.buyoutAmount = ConverterUtil.toString(caseContract[0].Buyout_Amount__c);
            vo.DealerName = caseContract[0].Dealer_Name__c;
            vo.TotalOpenPayment = ConverterUtil.toString(caseContract[0].Total_Open_Payments__c);
                        
        } 
        if (vo.DealerName == null)
        {
            vo.DealerName = contract.Dealer_Name__r.Name;
        }

    }
    
    public salesforcedocumentlibSfcaserequest.Asset populateAssetInfoToClass(Asset__c asst){
        
        salesforcedocumentlibSfcaserequest.Asset result = new salesforcedocumentlibSfcaserequest.Asset();
        result.Year = asst.Year__c;
        
        if (asst.Manufacturer__c != null && asst.SOURCE__c == 'FCC')
        {
            string[] manu = asst.Manufacturer__c.split(' ', 2);
            if (manu.size() >= 2){
                result.Manufacturer = manu[1];
            }
        }
        else
        {
            result.Manufacturer = asst.Manufacturer__c;
        }
        result.Model = asst.Model__c;
        result.Type_x = asst.Equipment_Type__c;
        result.SerialNumber = asst.SerialNumber__c;
        result.DispositionDate = ConverterUtil.toString(asst.Disposition_Date__c,DEFAULT_DATE_FORMAT);
        result.CatUsedModel = asst.CAT_Used_Model__c;
        result.CatUsedYear = asst.CAT_Used_Year__c;
        result.Description = asst.Description__c;
        result.PurchasedOptionAmount = ConverterUtil.toString(asst.Purchase_Option_Amount__c);
        result.AddlAssetDesc = asst.ASSETDETAILDESCR__c;
        result.Motornumber = asst.Motor_Number__c;//anzi
        result.ProductFamily = asst.ProductFamily__c;//2579
        result.VIN = asst.VIN__c;
        
        
        
        system.debug ('asset result is: ' + result);
        
        return result;
    }
    
    public salesforcedocumentlibSfcaserequest.Guarantor populateGuarantorInfoToClass(Guarantors__c guarantor){
        
        salesforcedocumentlibSfcaserequest.Guarantor result = new salesforcedocumentlibSfcaserequest.Guarantor();
        result.Name = guarantor.Guarantor_Name__c;
        result.Address = guarantor.Guarantor_Address__c;
        result.GBill2Address1 = guarantor.Guarantor_Bill_To_Address_1__c;//new field created for OPL
        result.GBill2Address2 = guarantor.Guarantor_Bill_To_Address_2__c;//new field created for OPL
        result.GBill2Address3 = guarantor.Guarantor_Bill_To_Address_3__c;//new field created for OPL
        result.GBill2Address4 = guarantor.Guarantor_Bill_To_Address_4__c;//new field created for OPL
        result.City = guarantor.Guarantor_City__c;
        result.State = guarantor.Guarantor_State__c;
        result.Postal = guarantor.Guarantor_Postal_Code__c;
        system.debug ('guarantor result is: ' + result);
        return result;
    }
    
    //anzi
    
    public salesforcedocumentlibSfcaserequest.OpenBillable populateOpenBillableInfoToClass(Open_Billables__c inv)
    {
    salesforcedocumentlibSfcaserequest.OpenBillable result = new salesforcedocumentlibSfcaserequest.OpenBillable();
    
      result.DueDate = ConverterUtil.toString(inv.Due_Date__c, DEFAULT_DATE_FORMAT);
      result.Remaining = ConverterUtil.toString(inv.Remaining__c);
    
     system.debug ('OpenBillables result is: ' + result);
     return result;
    }
     
    public salesforcedocumentlibSfcaserequest.MultiplePayoffs populatePayoffFields(SB_Case_Letter__c caseLetter) {
        salesforcedocumentlibSfcaserequest.MultiplePayoffs wrapper =
            new salesforcedocumentlibSfcaserequest.MultiplePayoffs();
        wrapper.MultiplePayoff = new List<salesforcedocumentlibSfcaserequest.MultiplePayoff>();
        
        String jsonString = caseLetter.Contract_Data__c;
        if (String.isBlank(jsonString)) {
            return wrapper;
        }
        
        try {
            Object parsed = JSON.deserializeUntyped(jsonString);
            if (!(parsed instanceof List<Object>)) {
                return wrapper;
            }
            
            for (Object o : (List<Object>) parsed) {
                if (!(o instanceof Map<String, Object>)) continue;
                Map<String, Object> row = (Map<String, Object>) o;
                
                Map<String, Object> norm = new Map<String, Object>();
                for (String key : row.keySet()) {
                    norm.put(key.toLowerCase(), row.get(key));
                }
                
                salesforcedocumentlibSfcaserequest.MultiplePayoff payoff =
                    new salesforcedocumentlibSfcaserequest.MultiplePayoff();
                payoff.PayoutAmount      = safeGet(norm, 'payoutamount');
                payoff.QuoteNumber       = safeGet(norm, 'quotenumber');
                payoff.ContractNumber    = safeGet(norm, 'contractnumber');
                payoff.ExpiryDate        = safeGet(norm, 'expirydate');
                payoff.AssetVINSerialDes = safeGet(norm, 'assetdata');
                
                System.debug('---- PAYOFF RECORD ----');
                System.debug('PayoutAmount => ' + payoff.PayoutAmount);
                System.debug('QuoteNumber  => ' + payoff.QuoteNumber);
                System.debug('ContractNumber => ' + payoff.ContractNumber);
                System.debug('ExpiryDate => ' + payoff.ExpiryDate);
                System.debug('-----------------------');
                
                wrapper.MultiplePayoff.add(payoff);
            }
            
        } catch (Exception e) {
        }
        
        return wrapper;
    } 
    
    // Helper
    private static String safeGet(Map<String, Object> norm, String key) {
                        system.debug('what are we getting???'+norm+'*****key'+key);

        Object val = norm.get(key);
        if (val == null) return null;
        String s = String.valueOf(val).trim();
        return s == 'null' ? null : s;
    }
        
    public class MultiplePayoffsWrapper 
    {
        public List<salesforcedocumentlibSfcaserequest.multiplePayoffs> MultiplePayoff;
        
        public MultiplePayoffsWrapper() {
            MultiplePayoff = new List<salesforcedocumentlibSfcaserequest.multiplePayoffs>();
        }
    }   
    //anzi
    
    public salesforcedocumentlibSfcaserequest.ManualFields populateManualFields (SB_Case_Letter__c caseLetter){
        
        String userId = UserInfo.getUserId();
        User user = [select Name, Phone,Extension, Title , Email from User where Id =: userId WITH USER_MODE];
        salesforcedocumentlibSfcaserequest.ManualFields result = new salesforcedocumentlibSfcaserequest.ManualFields();
        result.InvoiceNumber = caseLetter.Invoice_Number__c;//US_60452
        result.InvoiceAmount = caseLetter.Invoice_Amount__c;//US_60452
        result.RestAmount = caseLetter.Rest_Amount__c;//US_60452
        result.CurrencyX = caseLetter.CurrencyIsoCode;//US_60452  
        result.CreatedBy = caseLetter.Created_By__c;
        result.CustomerEmail = caseLetter.Customer_Email__c;
        result.Address1 = caseLetter.Address1__c;
        result.Address2 = caseLetter.Address2__c;
        result.CustomerContact = caseLetter.Customer_Contact__c;
        result.GovAuth = caseLetter.Government_Authority__c;
        result.SecurityDoc = caseLetter.Security_Document__c;
        result.Date_Range = ConverterUtil.toString(caseLetter.Date_Range__c, DEFAULT_DATE_FORMAT);//US_77009
        result.ContractNumber = caseLetter.Contract_Number__c;//3738
        result.CreditAmount = ConverterUtil.toString(caseLetter.Credit_Amount__c);
        result.DefaultOption = caseLetter.Default_Option__c;
        if (user.Phone!= null){
            result.UserExtension = user.Phone.replaceAll('[^0-9]', '');

            result.UserExtension1 = user.Extension;}
            result.RepoAgent = caseLetter.Repo_Agent__c;//1664
            result.UserEmail = user.Email;//1664
            result.UserName = user.name;
        //1972start
        result.UserTitle = user.Title;
        result.TotalDue  =  ConverterUtil.toString(caseLetter.Total_Due__c);
        result.DueDate   =   ConverterUtil.toString(caseLetter.Due_Date__c, DEFAULT_DATE_FORMAT);
        result.Attention = caseLetter.Attention__c ;
        //1972end
        result.MonthsDue = caseLetter.Months_Due__c;//1974/1975
       
        result.VesselDesc = caseLetter.Description__c;//USOracle
        result.OfficialNo = caseLetter.Official_Number__c;//USOracle
        result.VesselName = caseLetter.Vessel_Name__c;//USOracle
        result.TP = caseLetter.Third_Party__c;//USOracle
        //52553
        result.TRE_Address1 = caseletter.Address1__c;
        result.TRE_Address2 = caseletter.Address2__c;
        result.TRE_Name = caseletter.Attention__c;
        result.TRE_Title = caseletter.Text_field1__c;
        result.TRE_Date = ConverterUtil.toString(caseletter.ExpiryDate__c,DEFAULT_DATE_FORMAT);
        result.TRR_Title =caseletter.Text_field2__c;
        result.Date_x= ConverterUtil.toString(caseletter.date__c,DEFAULT_DATE_FORMAT);
        result.TerminationValue = ConverterUtil.toString(caseLetter.Termination_Value__c); //3946
        //52553
        if(caseLetter.Selected_Guarantor__c != null){
            Guarantors__c selectedGuarantor = [SELECT Guarantor_Name__c,Guarantor_Address__c,Guarantor_Bill_To_Address_1__c, Guarantor_Bill_To_Address_2__c,Guarantor_Bill_To_Address_3__c,Guarantor_Bill_To_Address_4__c, Guarantor_City__c, Guarantor_State__c, Guarantor_Postal_Code__c FROM Guarantors__c WHERE Id =: caseLetter.Selected_Guarantor__c WITH USER_MODE];
            result.SelectedGuarantor = populateGuarantorInfoToClass(selectedGuarantor);
        }

        if(caseLetter.Letter_Type__c.contains('ID.GuarantorLetter')){
            result.GuarantorDate14 = ConverterUtil.toString(caseLetter.Letter_Date__c.date().addDays(14),DEFAULT_DATE_FORMAT);
       }
 //anzi
    String caseid = caseLetter.Case__c;
    for(SB_Case_Letter__c CL : [select Id, name , Case__c,CreatedDate from SB_Case_Letter__c where Case__c =:caseid WITH USER_MODE] )
    {
         
    IF(CL.name == 'ID.WAR1')
      {
     result.WL1Date = ConverterUtil.toString(CL.CreatedDate.date(),DEFAULT_DATE_FORMAT);
     system.debug('WL1Datemkr'+ CL.CreatedDate );
     }
    IF(CL.name == 'ID.WAR2')
     {
      result.WL2Date = ConverterUtil.toString(CL.CreatedDate.date(),DEFAULT_DATE_FORMAT);
     }
    IF(CL.name == 'ID.WAR3')
     {
      result.WL3Date = ConverterUtil.toString(CL.CreatedDate.date(),DEFAULT_DATE_FORMAT);
     }
    }
       result.ExpiryDate   = ConverterUtil.toString(caseLetter.ExpiryDate__c,DEFAULT_DATE_FORMAT);
       result.QuoteNumber  = ConverterUtil.toString(caseLetter.Quote_Number__c);
       result.PayoutFigure = ConverterUtil.toString(caseLetter.Payout_Figure__c);
      
    List<CaseContract__c> caseContract = [SELECT Id, Case__c, Contract__r.Total_Late_Charges_Due__c, Contract__r.Past_Due_Total__c, Contract__r.Total_OEBS_Contract_Due__c FROM CaseContract__c WHERE Case__c =: caseid WITH USER_MODE];
    Decimal totalOEBSSum = 0;
    Decimal totalPastDueSum = 0;
    Decimal totalLateChargesSum = 0;
    for (CaseContract__c cc: caseContract) {
        totalOEBSSum += cc.Contract__r.Total_OEBS_Contract_Due__c;
        totalPastDueSum += cc.Contract__r.Past_Due_Total__c;
        totalLateChargesSum += cc.Contract__r.Total_Late_Charges_Due__c;
    }
    
    result.TotalTotalOBESContractDue = String.valueOf(totalOEBSSum);
    result.TotalPastDue = String.valueOf(totalPastDueSum);
    result.TotalTotalLateChargesDue = String.valueOf(totalLateChargesSum);
        
 //anzi
   return result;
    }
    
    public List<salesforcedocumentlibSfcaserequest.Contract> buildContractClassHierarchy (SB_Case_Letter__c serviceLetter,list<Asset__c> assetList)
    {
    
        system.debug('serviceLetter'+serviceLetter);
        system.debug('assetList'+assetList);
        
        list<salesforcedocumentlibSfcaserequest.Contract> result = new list<salesforcedocumentlibSfcaserequest.Contract>();
        list<Contract_c__c> allContracts = new list<Contract_c__c>();
        allContracts = this.getContractList(serviceLetter);
        list<Asset__c> allAssets = new list<Asset__c>();
        set<Id> contractSet = new set<Id>();//3383
        system.debug ('the letter class is ' + serviceLetter.Class__c);
        //system.debug ('selected contract is ' + selectedcontractList);
        system.debug ('selected asset is ' + assetList);
        if (serviceLetter.Class__c == '1'){
            allAssets = this.getAssetList(allContracts);
        }
        else if (serviceLetter.Class__c == '4'){
           allAssets= this.getAssetListInfo(assetList);
           set<String> selectedCon = new  set<String> ();
           for(Asset__c asset:allAssets){
           if(asset.Contract_Number__c!=null){
           selectedCon.add(asset.Contract_Number__c);
           }
           }
           allContracts = this.getSelectedContractList(selectedCon);
       }
        else{
            allAssets = this.getAssetListFromCaseAsset(serviceLetter);
        }
        
        
        
        list<Guarantors__c> allGuarantors = this.getGuarantorList(allContracts);
        List<Open_Billables__c> allOpenBillables = this.gOpenBillablelist(allContracts);//mkr9/14
        List<Asset_Location__c> assetLocations1 = this.getassetlocation(allAssets , serviceLetter ,  refClass);//1664
        
        for (Contract_c__c c: allContracts)
        {
            salesforcedocumentlibSfcaserequest.Contract cVO = new salesforcedocumentlibSfcaserequest.Contract();
            cVO.Assets = new salesforcedocumentlibSfcaserequest.Assets();
            cVO.Guarantors = new salesforcedocumentlibSfcaserequest.Guarantors();
           //mkr9/14 added this @ line 391 List<Open_Billables__c> allOpenBillables = this.gOpenBillablelist(allContracts);
            cVO.OpenBillables = new salesforcedocumentlibSfcaserequest.OpenBillables();
            
            
            cVO.OpenBillables.OpenBillable = new list<salesforcedocumentlibSfcaserequest.OpenBillable>();
            cVO.Assets.Asset = new list<salesforcedocumentlibSfcaserequest.Asset>();
            cVO.Guarantors.Guarantor = new list<salesforcedocumentlibSfcaserequest.Guarantor>();

            populateContractInfoToClass (c, cVO);
            
            for (Asset__c a: allAssets)
            {
                if (c.Id == a.Contract_Number__c)
                {
                    salesforcedocumentlibSfcaserequest.Asset aVO = new salesforcedocumentlibSfcaserequest.Asset();

                    aVO = this.populateAssetInfoToClass (a);
                     //1664 start
                    //List<Asset_Location__c> assetLocations1 = this.getassetlocation(allAssets);//1664
                    if(assetLocations1.size()>0){
 
                    for (Asset_Location__c loc : assetLocations1)
                    {
                    aVO.Assetlocations  = new salesforcedocumentlibSfcaserequest.Assetlocations();
                    aVO.Assetlocations.Assetlocation = new list<salesforcedocumentlibSfcaserequest.Assetlocation>();
                    salesforcedocumentlibSfcaserequest.Assetlocation aso = new salesforcedocumentlibSfcaserequest.Assetlocation();
                    aso = this.populateassetlocationsInfoToClass(loc);
                    aVO.Assetlocations.Assetlocation.add(aso); 
                        System.debug('assetlocations.assetlocation' + aVO.Assetlocations.Assetlocation);
                    }
                    }//1664 end
                    
                    cVO.Assets.Asset.add (aVO);
                }
            }
            for (Guarantors__c g: allGuarantors)
            {
                if (c.Id == g.Contract_Number__c)
                {
                    salesforcedocumentlibSfcaserequest.Guarantor gVO = new salesforcedocumentlibSfcaserequest.Guarantor();
                    gVO = this.populateGuarantorInfoToClass (g);
                    cVO.Guarantors.Guarantor.add(gVO);
                }
            }
            //anzi
     for (Open_Billables__c inv: allOpenBillables)
    {
         if (c.Id == inv.Contract__r.Id)
        {
          salesforcedocumentlibSfcaserequest.OpenBillable oVO = new salesforcedocumentlibSfcaserequest.OpenBillable();
          oVO = this.populateOpenBillableInfoToClass(inv);
          cVO.OpenBillables.OpenBillable.add(oVO);
       }
    } 
            //anzi
            result.add(cVO);
        }
        
        
        return result;
    }
    
    public void populateToClass(SB_Case_Letter__c serviceLetter, salesforcedocumentlibSfcaserequest.SFLetters requestVO, list<Asset__c> assetList)
    {
        Case caseObj = getCase (serviceLetter);
        if(caseObj != null){
            requestVO.Case_x = populateCaseInfoToClass(caseObj);
        }
        requestVO.Contracts = new salesforcedocumentlibSfcaserequest.Contracts();
        requestVO.Contracts.Contract = new list<salesforcedocumentlibSfcaserequest.Contract>();
         if(!assetlist.isEmpty()){
        requestVO.Contracts.Contract = this.buildContractClassHierarchy(serviceLetter,assetlist);
        }else{
          requestVO.Contracts.Contract = this.buildContractClassHierarchy(serviceLetter,new list<Asset__c>());
        }
    }
}