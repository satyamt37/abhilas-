public with sharing class SB_AccountQueryUtil {
    
    public static String DEFAULT_DATE_FORMAT = 'MM/dd/yyyy';
    public Transient String Lettertype;
    
    public Account getAccount(SB_Account_Letter__c serviceLetter)
    {
        Account result = null;
        try{
            String id = serviceLetter.Account__c;
            result = [select id, Name, BillingStreet, BillingCity, BillingState, BillingPostalCode, CustDBA__c, Phone, Customer_Since__c,
                            CCAN__c, Total_Past_Due__c, Source__c, Customer_Contact_Fax__c, Cust_Legal_Name__c, Cust_Number_of_Contracts__c,
                            SumPDAging030__c, SumPDAging3060__c, SumPDAging6090__c, SumPDAging90plus__c, Total_Past_Due_Contracts__c,
                            AccountNumber,  Outstanding_Balance__c, Last_Payment_Date_AFI_TSYS__c, Last_Payment_Amount_AFI_TSYS__c,
                            Actual_Days_Past_Due_TSYS__c, High_Credit_Amount_AFI_TSYS__c, Account_AR_Address__c, Account_AR_City__c, 
                            Account_AR_State__c, Account_AR_Zip__c,Total_Miscellaneous_Item_A__c,Total_Late_Charges_Due_A__c,Total_Insurance_Due_A__c,Total_Past_Due_Rental_A__c,
                            My_Account__c,Disposed_Contracts_Flag__c, Disposed_Assets_Flag__c, 
                            Account_Ship_To_Address1__c,Account_Ship_To_Address2__c,Account_Ship_To_Address3__c,Account_Ship_To_City__c,Account_Ship_To_Country__c,Account_Ship_To_State_Province__c,Account_Ship_To_Zip_Postal_Code__c,Account_Ship_To_Region__c,Account_Ship_To_County__c,Account_Addressee_Name__c,
                            Past_Due_Total__c,Prior_Interest_Charges_Paid_YTD__c,Prior_Interest_Charged_YTD__c,Account_Total_Late_Charges_Due__c,Account_Total_Past_Due_Miscellaneous__c,Account_Total_Due__c,Registry_ID__c,  
                            (select Phone_Type__c , Phone_Number__c from Customer_Phone_Numbers__r)  
                        from Account where  id=:id WITH USER_MODE]; // Security Changes - Haseeb
        }
        catch(Exception e)
        {
            System.debug(e.getMessage());
        }
        return result;
    }
    //ALM 3876 - Added escapseSingleQuotes
    public list <Contract_c__c> getContractList (SB_Account_Letter__c serviceLetter, set<Id> contractSet, Letter_Reference_Table__mdt letterDetails ) //1697
    {
        system.debug('letterDetails.Class__c'+letterDetails.Class__c+'||getContractList--->'+contractSet);
        this.lettertype = letterDetails.Letter_name__c ;//51382
        list <Contract_c__c> result = new list<Contract_c__c>();
        
                system.debug('resultresultresultresultresultresultresult'+result);

        String accountId = serviceLetter.Account__c;
        list<string> contractId = new list<string>();
        try{
            String contractQuery = 'select Id, Name, Commencement_Date__c, ';
            if(letterDetails.Letter_Code__c == 'MXPAYHISTRPRTINTOLM'){
             contractQuery = contractQuery + 'ConvertCurrency(Gross_Equipment_Cost__c),ConvertCurrency(Net_Investment__c),Termination_Date__c, Last_Payment_Date__c, Term__c, Payment_Amount__c, Unison_Dealer_Code__c, ';
            }else
            {
             contractQuery = contractQuery + 'Gross_Equipment_Cost__c,Net_Investment__c,Termination_Date__c, Last_Payment_Date__c, Term__c, Payment_Amount__c, Unison_Dealer_Code__c, ';
            }
            contractQuery = contractQuery + 'Next_Due_Date__c, Promotion__c, Payments_Made__c, Late_Charges_Due__c, Total_Past_Due__c, Past_Due_Misc_Items__c, ';
            contractQuery = contractQuery + 'Previous_YE_Interest_Paid__c, Previous_YE_Prin_Bal__c, Float_Rate__c, Annual_Rate__c, Late_Charges__c, ';
            contractQuery = contractQuery + 'PD_Aging_1_30__c, PD_Aging_31_60__c, PD_Aging_61_90__c, PD_Aging_91__c,PD_Aging_91_120__c, PD_Aging_121__c, Contract_Type__c, Program_Type__c, ';
            contractQuery = contractQuery + 'Customer_Rate__c, Variable_Payment__c, Contract_Status__c, Past_Due_Months__c, Dealer_Name__r.Name, Next_Invoice_Date__c, ';
            contractQuery = contractQuery + 'Total_Insurance_Due__c,Total_Late_Charges_Due__c,Total_Miscellaneous_Items_Due__c, ';//1454
            contractQuery = contractQuery + 'Non_Accrual_Flag__c ,Interest_Rate_Type__c,Product_Name__c,Balance_Remaining__c,Residual__c,Principal_Balance__c, '; // CAoebsaudit //68776
            contractQuery = contractQuery + 'Contract_Bill_To_Address1__c,Contract_Bill_To_Address2__c,Contract_Bill_To_City__c, Contract_Bill_To_State_Province__c,Contract_Bill_To_Region__c,Contract_Bill_To_Zip_Postal_Code__c,Contract_Bill_To_Country__c,Product_Description__c,Contract_Addressee_Name__c, '; //USOEBS
            contractQuery = contractQuery + 'Next_Payment_Amount__c,Oldest_Reportable_Open_Billable_Date__c,Past_Due_Total__c , Fixed_or_Non_level_Payments__c, Legal_Status_Code__c,SOURCE__c, ';//USOEBS
            contractQuery = contractQuery + 'Active_Assets__c, Disposition_Code__c, Dealer_Region__c,Past_Due_Rental__c,Disposition_Date__c,Buyout_Amount__c,Book_Classification__c ,Branch__c,Actual_Expired_Termination_Date__c  FROM Contract_c__c ';
           
            String whereClause = 'Where ';
            
            if (contractset.size()<= 0){
                if (letterDetails.Class__c == '1' || letterDetails.Class__c == '4' || letterDetails.Class__c == '5'||letterDetails.Class__c == '3')
                {
                    whereClause = whereClause + ' Account__c =: accountId ';
                    //whereClause = whereClause + 'and (Active_Assets__c >0 or(Disposition_Date__c > '+ string.valueOf(system.today().year()-3) + '-01-01 and Active_Assets__c = 0)) ';
                   //55857
                   //if (letterDetails.Class__c == '1' && letterDetails.Is_Audit__c == True)
                    //{
                        
                       // whereClause = whereClause + 'and (Active_Assets__c >0 or ((Disposition_Date__c > '+ string.valueOf(system.today().year()-3) + '-01-01 or  Actual_Expired_Termination_Date__c > '+ string.valueOf(system.today().year()-3) + '-01-01) and Active_Assets__c = 0)) ' ;
                       // whereClause = whereClause + 'and Commencement_Date__c < ' + string.valueOf(serviceLetter.Audit_Date__c);
                    //}
                    //55857
                      if (letterDetails.Class__c == '1')
                    {
                        whereClause = whereClause + 'and (Active_Assets__c >0 or(Disposition_Date__c > '+ String.escapeSingleQuotes(string.valueOf(system.today().year()-3)) + '-01-01 and Active_Assets__c = 0)) ';
                        whereClause = whereClause + 'and Commencement_Date__c < ' + String.escapeSingleQuotes(string.valueOf(serviceLetter.Audit_Date__c));
                    }

                    
                    if (letterDetails.Class__c == '5')
                    {
                        whereClause = whereClause + 'and (Active_Assets__c >0 or(Disposition_Date__c > '+ string.valueOf(serviceLetter.Audit_Date__c.addYears(-1)) + ' and Active_Assets__c = 0)) ';
                        whereClause = whereClause + 'and Commencement_Date__c < ' + String.escapeSingleQuotes(string.valueOf(serviceLetter.Audit_Date__c));
                    }
                           if (letterDetails.Class__c == '3')
                    {
                        whereClause = whereClause + 'and (Active_Assets__c >0 or(Disposition_Date__c > '+ String.escapeSingleQuotes(string.valueOf(serviceLetter.Audit_Date__c.year()-1)) + '-01-01 and Active_Assets__c = 0)) ';
                        whereClause = whereClause + 'and Commencement_Date__c < ' + String.escapeSingleQuotes(string.valueOf(serviceLetter.Audit_Date__c));
                    }

                    
                    if (letterDetails.Class__c == '4')
                    {
                        whereClause = whereClause + 'and (Active_Assets__c >0 or(Disposition_Date__c > '+ String.escapeSingleQuotes(string.valueOf(system.today().year()-3)) + '-01-01 and Active_Assets__c = 0)) ';
                        whereClause = whereClause + 'and Commencement_Date__c < ' + String.escapeSingleQuotes(string.valueOf(system.today().year()-1)) + '-12-31';
                    }
                }
                else if (letterDetails.Class__c == '6')
                {
                  whereClause = whereClause + 'Active_Assets__c > 0 and  Account__c =: accountId WITH USER_MODE Order by Dealer_Name__r.Name' ;
                }  
               
              else if ( letterDetails.Class__c == '9' )
             {  
              
                  whereClause = whereClause + 'Id IN: contractSet';
              
             } 
                          
                else{
                    whereClause = whereClause + 'Account__c =: accountId';
                }
            }
            else{
                whereClause = whereClause + 'Id IN: contractSet';
            }
            
            //if (letterDetails.Letter_Code__c == 'USACCREPOSLTR'){ whereClause = whereClause + ' Id IN: selectedcontractList.id '; } ////1697
            // SOQL Injection not possible as we are using Id to compare the fields and also the absolute reference of the fields - SM - ALM 3197 10/08
            
            if (letterDetails.Class__c == '6')
            {
            	contractQuery = contractQuery + whereClause;
            }
            else{
                contractQuery = contractQuery + whereClause + ' WITH USER_MODE';
            }
            
            System.debug('medar heap before query: ' + Limits.getHeapSize() ); 
            system.debug('the query = ' + contractQuery);
            
            //list <Contract_c__c> result = new list<Contract_c__c>();
        //    for (Contract_c__c  cc : [:contractQuery])
       //     {
        //        result.add(cc);
       //     }
            
            result = Database.query(String.escapeSingleQuotes(contractQuery));
            System.debug('medar heap after query: ' + Limits.getHeapSize() ); 
             
        }
        catch(Exception e)
        {
            System.debug(e.getMessage());
        }
        
        return result;
    }
    
    public list <Task> getNoteList (SB_Account_Letter__c serviceLetter){
        list <Task> result = new list<Task>();
        String accountId = serviceLetter.Account__c;
        list<string> notesId = new list<string>();
        try{
            result = [select Created_By_Name__c, ActivityDate, Description from Task where WhatId =: accountId and RecordType.developerName = 'General_Note' WITH USER_MODE order by ActivityDate desc];
        }
        catch(Exception e)
        {
            System.debug(e.getMessage());
        }
        
        return result;
    }      
    
    public list <Covenant__c> getCovenantList (SB_Account_Letter__c serviceLetter){
        list <Covenant__c> result = new list<Covenant__c>();
        String accountId = serviceLetter.Account__c;
        list<string> contractId = new list<string>();
        try{
            result = [select Id, Account__r.Name, Covenants_Description__c, Due_Date__c, Contracts__c, Covenant_Type__c,
                            Financial_Statements_Due__c, Analyst__c, Region__c, Email__c, Telephone__c
                        FROM Covenant__c WHERE  Account__c =: accountId WITH USER_MODE];
        }
        catch(Exception e)
        {
            System.debug(e.getMessage());
        }
        
        return result;
    }
    /*
    // Method to get unique due dates for a list of contracts
    public static Set<String> getUniqueDueDatesForContracts(List<Id> contractIds) {
        // Create a set to store unique due date strings
        Set<String> uniqueDueDateStrings = new Set<String>();
        // Query Open Billables for the list of contracts
        List<Open_Billables__c> openBillables = [
            SELECT Due_Date__c
            FROM Open_Billables__c
            WHERE Contract__c IN :contractIds AND Aging__c != 'Current'
        ];
        // Loop through the results, convert the due dates to strings, and add to the set
        for (Open_Billables__c billable : openBillables) {
            if(billable.Due_Date__c != NULL){
            uniqueDueDateStrings.add(String.valueOf(billable.Due_Date__c));
            }
        }
        // Return the set of unique due date strings
        return uniqueDueDateStrings;
    } */
    
    public List<Asset__c> getAssetList(List<Contract_c__c> contracts, list<Asset__c> assetList){
        
        List<Asset__c> result = new List<Asset__c>();
        try{
            String assetQuery = 'SELECT Contract_Number__c, Year__c, ASSETDETAILDESCR__c,Manufacturer__c, Model__c,Purchase_Option_Amount__c,Purchase_Option__c, SerialNumber__c, Name, Net_Investment__c, Option_Balloon__c, Description__c,Disposition_Date__c,  Asset_Status__c,Equipment_Cost__c,Residual_Amount__c  FROM Asset__c ';
            String assetQuery1 = 'Select Contract_Number__c, Model__c,SerialNumber__c,Disposition_Date__c,  Asset_Status__c from Asset__c '; // MED Changes - SM
            String whereClause = 'where ';
            if(assetList.size()<=0){
                whereClause = whereClause + 'Contract_Number__c IN :contracts';
            }
            else{
                whereClause = whereClause + 'Id IN: assetList';
            }
           // if(this.lettertype == 'USAUDLTROLM' ){ whereClause = whereClause + ' and Asset_status__c !=  ;}
            /***55824
            if (this.lettercode == 'USAUDLTROLM'){
                assetQuery = assetQuery1 + whereClause;
            }
            /55824***/
            
                assetQuery = assetQuery + whereClause;
                result = Database.query(String.escapeSingleQuotes(assetQuery));
        }
        catch(Exception e)
        {
            System.debug(e.getMessage());
        }
        
        return result;
    }
    
    public List<Buyout__c> getBuyoutList(set<Id> contracts){
        
        List<Buyout__c> result = new List<Buyout__c>();
        try{
            result = [SELECT Contract__c, BO_Man_Total_Buyout__c, Good_Through_Date__c, BO_Man_Perdiem_Interest__c
                        FROM Buyout__c WHERE Contract__c IN :contracts and RecordType.DeveloperName = 'Manual_Buyout' WITH USER_MODE
                        order by CreatedDate desc limit 1];
        }
        catch(Exception e)
        {
            System.debug(e.getMessage());
        }
        
        return result;
    }
    //Added by Asha
     public List<Guarantors__c > getguarantorsList(set<Id> contracts){
        
        List<Guarantors__c> result = new List<Guarantors__c>();
        try{
            result = [SELECT id,Guarantor_Name__c,Guarantor_Bill_To_Address_1__c,Guarantor_City__c,Guarantor_Postal_Code__c,Contract_Number__r.name, Account_Name__c from Guarantors__c WHERE Contract_Number__c IN :contracts WITH USER_MODE];
            for(Guarantors__c r : result){
                
                System.debug('Print getguarantorsList result'+r);
            }
          } 
        
        catch(Exception e)
        {
            System.debug('Print getguarantorsList'+e.getMessage());
        }
         
        
        return result;
         
    }
    
    public salesforcerequestdocumentSfaccountreque.Account populateAccountInfo(Account acct)
    {
  
        salesforcerequestdocumentSfaccountreque.Account result = new salesforcerequestdocumentSfaccountreque.Account();
        list<Customer_Phone_Number__c> CPhoneFax = acct.Customer_Phone_Numbers__r ;//52540
        result.AccountName = acct.Name;
        result.CCAN = acct.CCAN__c;
        result.Registry = acct.Registry_ID__c;//3320
        result.Address = acct.BillingStreet;
        result.City = acct.BillingCity;
        result.State = acct.BillingState;
        result.Zip = acct.BillingPostalCode;
        result.Fax = acct.Customer_Contact_Fax__c;
        result.TotalPastDue = ConverterUtil.toString(acct.Total_Past_Due__c);
        result.SourceDatabase = acct.Source__c;
        result.CustDBA = acct.CustDBA__c;
        result.CustomerLegalName = acct.Cust_Legal_Name__c;
        result.Phone = acct.Phone;
        result.ActiveContracts = ConverterUtil.toString(acct.Cust_Number_of_Contracts__c);
        result.AccountNumber = acct.AccountNumber;
        result.CombinedOutstandingBalance = ConverterUtil.toString(acct.Outstanding_Balance__c);
        result.PastDueAmount = ConverterUtil.toString(acct.Total_Past_Due__c);
        result.LastPaymentDate = ConverterUtil.toString(acct.Last_Payment_Date_AFI_TSYS__c, DEFAULT_DATE_FORMAT);
        result.LastPaymentAmount = ConverterUtil.toString(acct.Last_Payment_Amount_AFI_TSYS__c);
        result.ActualDaysPastDue = ConverterUtil.toString(acct.Actual_Days_Past_Due_TSYS__c);
        result.HighCreditAmount = ConverterUtil.toString(acct.High_Credit_Amount_AFI_TSYS__c);
        result.CustomerSince = ConverterUtil.toString(acct.Customer_Since__c, DEFAULT_DATE_FORMAT);
        result.AccountARAddress = acct.Account_AR_Address__c;
        result.AccountARCity = acct.Account_AR_City__c;
        result.AccountARState = acct.Account_AR_State__c;
        result.AccountARZip = acct.Account_AR_Zip__c;
        result.TotalInsuranceDue = ConverterUtil.toString(acct.Total_Insurance_Due_A__c);
        result.TotalLateChargesDue = ConverterUtil.toString(acct.Total_Late_Charges_Due_A__c);
        result.TotalMiscellaneousItem = ConverterUtil.toString(acct.Total_Miscellaneous_Item_A__c);
        result.TotalPastDueRental = ConverterUtil.toString(acct.Total_Past_Due_Rental_A__c);
        //1673
        result.AccountShipToAddress1 = acct.Account_Ship_To_Address1__c;
        result.AccountShipToAddress2 = acct.Account_Ship_To_Address2__c;
        result.AccountShipToAddress3 = acct.Account_Ship_To_Address3__c;
        result.AccountShipToCity = acct.Account_Ship_To_City__c;
        result.AccountShipToCountry = acct.Account_Ship_To_Country__c;
        result.AccountShipToState = acct.Account_Ship_To_State_Province__c;
        result.AccountShipToZip = acct.Account_Ship_To_Zip_Postal_Code__c;//1673 
        result.AccountShiptoCounty = acct.Account_Ship_To_County__c;
        result.AccountShipToRegion = acct.Account_Ship_To_Region__c;
        result.AccountAddresseeName = acct.Account_Addressee_Name__c;
        result.InterestPaid = ConverterUtil.toString(acct.Prior_Interest_Charged_YTD__c);
        result.InterestCharged=ConverterUtil.toString(acct.Prior_Interest_Charges_Paid_YTD__c);
        for(Customer_Phone_Number__c cnum:CPhoneFax)
        {
        if(cnum!=NULL){
        if(cnum.Phone_Type__c == 'PHONE')//52540
            { result.CPhone = cnum.Phone_Number__c;}
        if(cnum.Phone_Type__c == 'FAX')
            { result.CFax = cnum.Phone_Number__c;}}}
        result.AccPastDueTotal = ConverterUtil.toString(acct.Past_Due_Total__c);//52541
        result.AccTotalLateChargesDue = ConverterUtil.toString(acct.Account_Total_Late_Charges_Due__c);
        result.AccTotalPastDueMisc = ConverterUtil.toString(acct.Account_Total_Past_Due_Miscellaneous__c);
        result.AccTotalDue = ConverterUtil.toString(acct.Account_Total_Due__c);      
        
        //result.MYAccount = ConverterUtil.toString(acct.My_Account__c);//1833
        //result.Disposed_Contracts = ConverterUtil.toString(acct.Disposed_Contracts_Flag__c);//1833
        //result.Disposed_Assets = ConverterUtil.toString(acct.Disposed_Assets_Flag__c);//1833
        return result;
    }
    
    public void populateContractInfo (Contract_c__c contractObj, salesforcerequestdocumentSfaccountreque.Contract vo,list <contract_c__c> ConList1)
    {
        vo.ContractNumber = contractObj.Name;
        vo.CommencementDate = ConverterUtil.toString(contractObj.Commencement_Date__c, DEFAULT_DATE_FORMAT);
        vo.DealerCode = contractObj.Unison_Dealer_Code__c;
        vo.GrossEquipmentAmount = ConverterUtil.toString(contractObj.Gross_Equipment_Cost__c);
        vo.NetInvestment = ConverterUtil.toString(contractObj.Net_Investment__c);
        vo.Term = ConverterUtil.toString(contractObj.Term__c);
        vo.TerminationDate = ConverterUtil.toString(contractObj.Termination_Date__c, DEFAULT_DATE_FORMAT);
        vo.MonthlyPayment = ConverterUtil.toString(contractObj.Payment_Amount__c);
        vo.NextDueDate = ConverterUtil.toString(contractObj.Next_Due_Date__c, DEFAULT_DATE_FORMAT);
        vo.Promotion = contractObj.Promotion__c;
        vo.LastPaymentDay = ConverterUtil.toString(contractObj.Last_Payment_Date__c, DEFAULT_DATE_FORMAT);
        vo.PaymentsMade = ConverterUtil.toString(contractObj.Payments_Made__c);
        vo.LateChargesDue = ConverterUtil.toString(contractObj.Late_Charges_Due__c);
        vo.TotalPastDue = ConverterUtil.toString(contractObj.Total_Past_Due__c);
        vo.PrevYeIntrest = ConverterUtil.toString(contractObj.Previous_YE_Interest_Paid__c);
        vo.PrevYePrinBal = ConverterUtil.toString(contractObj.Previous_YE_Prin_Bal__c);
        vo.InterestRate = ConverterUtil.toString(contractObj.Annual_Rate__c);
        vo.FloatRate = contractObj.Float_Rate__c;
        vo.PastDue1to30 = ConverterUtil.toString(contractObj.PD_Aging_1_30__c);
        vo.PastDue31to60 = ConverterUtil.toString(contractObj.PD_Aging_31_60__c);
        vo.PastDue61to90 = ConverterUtil.toString(contractObj.PD_Aging_61_90__c);
        vo.PastDue91 = ConverterUtil.toString(contractObj.PD_Aging_91__c);
        vo.PastDue91to120 = ConverterUtil.toString(contractObj.PD_Aging_91_120__c);//52541
        vo.PastDue121P = ConverterUtil.toString(contractObj.PD_Aging_121__c);//52541
        vo.ContractType = contractObj.Contract_Type__c;
        vo.CustomerRate =  ConverterUtil.toString(contractObj.Customer_Rate__c);
        vo.VariablePayment = ConverterUtil.toString(contractObj.Variable_Payment__c);
        // Added by Avinash starts ALM 2961
        vo.DispositionDate = ConverterUtil.toString(contractObj.Disposition_Date__c, DEFAULT_DATE_FORMAT);
        // Added by Avinash ends
        vo.ActualExpiredTermination = ConverterUtil.toString(contractObj.Actual_Expired_Termination_Date__c, DEFAULT_DATE_FORMAT);//3251
        if (contractObj.Contract_Status__c != null && contractObj.Contract_Status__c.substring(0,1).isNumeric()){
            vo.ContractStatus = contractObj.Contract_Status__c.substring(0,2);
        }
        else{
            vo.ContractStatus = contractObj.Contract_Status__c;
        }
        vo.PastDueMonths = contractObj.Past_Due_Months__c;
        vo.DealerName = contractObj.Dealer_Name__r.Name;
        vo.MiscPastDue = ConverterUtil.toString(contractObj.Past_Due_Misc_Items__c);
        vo.LateCharges = ConverterUtil.toString(contractObj.Late_Charges__c);
        vo.ProgramType = contractObj.Program_Type__c;
        vo.ActiveAssets = ConverterUtil.toString(contractObj.Active_Assets__c);
        vo.DispositionCode = contractObj.Disposition_Code__c;
        vo.DealerRegion = contractObj.Dealer_Region__c;
        vo.PaymentAmount = ConverterUtil.toString(contractObj.Payment_Amount__c);//1454 start
        vo.TotalInsuranceDue = ConverterUtil.toString(contractObj.Total_Insurance_Due__c);
        vo.TotalLateChargesDue = ConverterUtil.toString(contractObj.Total_Late_Charges_Due__c);
        vo.TotalMiscellaneousItemsDue = ConverterUtil.toString(contractObj.Total_Miscellaneous_Items_Due__c);//1454 end
        vo.PastDueRentalPayments = ConverterUtil.toString(contractObj.Past_Due_Rental__c);
        vo.Branch = contractObj.Branch__c; //ALM_2239
        vo.BookClassification = contractobj.Book_Classification__c;//na-canda
        vo.IsNonAccrual = ConverterUtil.toString(contractobj.Non_Accrual_Flag__c) ; //na- canada audit letter
        vo.InterestRateType = contractobj.Interest_Rate_Type__c; //na-canada audit letter
        //USOEBS
        vo.ProductName =    contractobj.Product_Name__c; // US Auditletter
        vo.ContractBill2Address1 = contractobj.Contract_Bill_To_Address1__c;
        vo.ContractBill2Address2 = contractobj.Contract_Bill_To_Address2__c;
        vo.ContractBill2Region = contractobj.Contract_Bill_To_Region__c;
        vo.ContractBill2City = contractobj.Contract_Bill_To_City__c;
        vo.ContractBill2State = contractobj.Contract_Bill_To_State_Province__c;
        vo.ContractBill2Zip = contractobj.Contract_Bill_To_Zip_Postal_Code__c;
        vo.ContractBill2Country = contractobj.Contract_Bill_To_Country__c;
        vo.ContractAddresseeName = contractobj.Contract_Addressee_Name__c;//3106
        vo.ProductDescription = contractobj.Product_Description__c;
        vo.NextPaymentAmount = ConverterUtil.toString(contractobj.Next_Payment_Amount__c);//50020
        vo.OldRepOpenBillableDate = ConverterUtil.toString(contractobj.Oldest_Reportable_Open_Billable_Date__c,DEFAULT_DATE_FORMAT);
        vo.PastDueTotal = ConverterUtil.toString(contractobj.Past_Due_Total__c); 
        vo.BuyoutAmount = ConverterUtil.toString(contractobj.Buyout_Amount__c);
        vo.FixOrNonLevel = contractobj.Fixed_or_Non_level_Payments__c;
        vo.LegalStatusCode = contractobj.Legal_Status_Code__c;//52541
        vo.BalanceRemaining = ConverterUtil.toString(contractobj.Balance_Remaining__c);
        vo.Residual = ConverterUtil.toString(contractobj.Residual__c);
        System.debug('****Principal Balance***'+contractobj.Principal_Balance__c);
        //68776 Start -- Added by Veeru
        vo.PrincipalBalance = ConverterUtil.toString(contractobj.Principal_Balance__c);
        //68776 End -- Added by Veeru
        System.debug('****Principal Balance VO***'+vo.PrincipalBalance);
        vo.CsourceDB= contractobj.SOURCE__c;
        vo.NextPaymentDate=ConverterUtil.toString(contractobj.Next_Invoice_Date__c,DEFAULT_DATE_FORMAT); // MED SV2 Changes
        /*List<Id> contractIds = new List<Id>();
        for(contract_c__c c1:ConList1){
        contractIds.add(c1.id);
        }
        Set<String> uniqueDueDates = getUniqueDueDatesForContracts(contractIds); // MED SV2 Changes
        vo.OpenBillablesDueDate = String.join(new List<String>(uniqueDueDates), ','); */
        //***51382
        try{
        if (lettertype == GP_CountrySettings__c.getinstance('US').GP_Tax_Letter_Type__c ){
          // List<Asset__C> TerminatedAssets = new list<Asset__c>();
        //list <contract_c__c> ConList1 = [select id,Contract_Status__c ,(select id, asset_status__c from Assets2__r where asset_status__c = 'Terminated' limit 1 ) from Contract_c__c where id =: contractObj.id and Contract_Status__c in ('BOOKED' , 'EVERGREEN')]; Commented to fix SOQL Error
        List<Asset__C>  TerminatedAssets  = new List<Asset__C>(); 
                 for(contract_c__c c1:ConList1){
                   
                   if(c1.id == contractObj.id){
                   
                    TerminatedAssets = c1.Assets2__r;
                   }
                 
                 }
            system.debug('TerminatedAssets ' + TerminatedAssets.size() );
            if(TerminatedAssets!= NULL && TerminatedAssets.size()>0)
        {
            vo.partialTermFlag = TRUE;  
        //system.debug(ConList1[0].name +' HasTerminatedAsset ' + vo.partialTermFlag );

        }
            TerminatedAssets.Clear();
            ConList1.clear();
            system.debug('TerminatedAssets ' + TerminatedAssets.size() );
        }}
        catch(Exception e)
        {
            System.debug(e.getMessage());
        }
        //51382 ***/
   
    }
    
    public void populateNoteInfo (Task note, salesforcerequestdocumentSfaccountreque.Note vo)
    {       
        vo.Body = note.Description;
        vo.CreatedBy = note.Created_By_Name__c;
        vo.CreatedDate =  ConverterUtil.toString(note.ActivityDate, DEFAULT_DATE_FORMAT);
        vo.Type_x = 'Note';
    }
    
    public void populateCovenantInfo (Covenant__c cov, salesforcerequestdocumentSfaccountreque.Covenant vo)
    {
        vo.Analyst = cov.Analyst__c;
        vo.Contracts = cov.Contracts__c;
        vo.CustomerName = cov.Account__r.Name;
        vo.Description = cov.Covenants_Description__c;
        vo.DueDate = ConverterUtil.toString(cov.Due_Date__c, DEFAULT_DATE_FORMAT);
        vo.Email = cov.Email__c;
        vo.FSDue = ConverterUtil.toString(cov.Financial_Statements_Due__c);
        vo.Phone = cov.Telephone__c;
        vo.Region = cov.Region__c;
        vo.CovenantType = cov.Covenant_Type__c;
    }
    
    public salesforcerequestdocumentSfaccountreque.Asset populateAssetInfo(Asset__c asst)
    {    
       salesforcerequestdocumentSfaccountreque.Asset result = new salesforcerequestdocumentSfaccountreque.Asset();
        //try{
             
        result.SerialNumber = asst.SerialNumber__c;
        result.Model = asst.Model__c;
        result.Assetdesc = asst.Description__c ; //nacaoebs 
        result.ILDispDate = ConverterUtil.toString(asst.Disposition_Date__c, DEFAULT_DATE_FORMAT);//55857
        result.AssetStatus = asst.Asset_Status__c;//55857
        result.PurchaseOptionAmount = ConverterUtil.toString(asst.Purchase_Option_Amount__c);
        result.Balloon = ConverterUtil.toString(asst.Option_Balloon__c);
        result.NetInvestment = ConverterUtil.toString(asst.Net_Investment__c);
        result.AddAssetDesc = asst.ASSETDETAILDESCR__c;
        result.AssetNumber = asst.Name;//1454
        result.Make = asst.Manufacturer__c ; // 1454  
        result.Year = asst.Year__c ; 
        result.PurchaseOptionType = asst.Purchase_Option__c;
        result.EquipmentCost = ConverterUtil.toString(asst.Equipment_Cost__c);
        result.Residual = ConverterUtil.toString(asst.Residual_Amount__c);
        return result;
    }
    
    public salesforcerequestdocumentSfaccountreque.Buyout populateBuyoutInfo (Buyout__c buyout)
    {
        salesforcerequestdocumentSfaccountreque.Buyout result = new salesforcerequestdocumentSfaccountreque.Buyout();
        result.GoodThroughDate = ConverterUtil.toString(buyout.Good_Through_Date__c, DEFAULT_DATE_FORMAT);
        result.ManTotalAmount = ConverterUtil.toString(buyout.BO_Man_Total_Buyout__c);
        result.PerDiemInt = ConverterUtil.toString(buyout.BO_Man_Perdiem_Interest__c);
        return result;
    }
    
    //Added by Asha
    public salesforcerequestdocumentSfaccountreque.Guarantor populateGuarantorsInfo (Guarantors__c guarantor)
    {
        salesforcerequestdocumentSfaccountreque.Guarantor result = new salesforcerequestdocumentSfaccountreque.Guarantor();
        result.GuarantorName = guarantor.Guarantor_Name__c;
        result.GuarantorBillToAddress = guarantor.Guarantor_Bill_To_Address_1__c;
        result.GuarantorCity = guarantor.Guarantor_City__c;
        result.GuarantorPostalCode = guarantor.Guarantor_Postal_Code__c;
        result.ContractNumber = guarantor.Contract_Number__r.name;
        result.Account_Name = guarantor.Account_Name__c;
        return result;
    }
    
    public List<salesforcerequestdocumentSfaccountreque.Note> populateNotes (SB_Account_Letter__c serviceLetter)
    {
        list<salesforcerequestdocumentSfaccountreque.Note> result = new list<salesforcerequestdocumentSfaccountreque.Note>();
        list<Task> notes = this.getNoteList(serviceLetter);
        
        for (Task n: notes)
        {
            salesforcerequestdocumentSfaccountreque.Note nVO = new salesforcerequestdocumentSfaccountreque.Note();
            populateNoteInfo (n, nVO);
            result.add(nVO);
        }
        
        return result;
    }
    
    public List<salesforcerequestdocumentSfaccountreque.Covenant> populateCovenants (SB_Account_Letter__c serviceLetter)
    {
        list<salesforcerequestdocumentSfaccountreque.Covenant> result = new list<salesforcerequestdocumentSfaccountreque.Covenant>();
        list<Covenant__c> cov = this.getCovenantList(serviceLetter);
        
        for (Covenant__c c: cov)
        {
            salesforcerequestdocumentSfaccountreque.Covenant cVO = new salesforcerequestdocumentSfaccountreque.Covenant();
            populateCovenantInfo (c, cVO);
            result.add(cVO);
        }
        
        return result;
    }
    
    public List<salesforcerequestdocumentSfaccountreque.Contract> buildContractClassHierarchy (SB_Account_Letter__c serviceLetter, list<Asset__c> assetList, Letter_Reference_Table__mdt letterDetails, list<Contract_c__c> selectedcontractList)//1697
    {
        system.debug(assetList+'build contract --->'+selectedcontractList);
        list<salesforcerequestdocumentSfaccountreque.Contract> result = new list<salesforcerequestdocumentSfaccountreque.Contract>();
        set<Id> contractSet = new set<Id>();
         list<Contract_c__c> allContracts = new list<Contract_c__c>();
         list<Asset__c> allAssets = new list<Asset__c>();
         list<Asset__c> allSubAssets = new list<Asset__c>();
         list<Buyout__c> allBuyouts = new list<Buyout__c>();
        //Added by Shravya Channamadhavuni for CPU Limit-March 2025
         Map<Id,List<Asset__c>> assetIdMap =new Map<Id,List<Asset__c>>();

        //Added by Asha
        list<Guarantors__c> allGuarantors = new list<Guarantors__c>();
        set<Id> guarantorSet = new set<Id>();
        //1697
       // if (letterDetails.Letter_Code__c == 'USACCREPOSLTR')
        if (letterDetails.Class__c == '7'|| letterDetails.Class__c == '9') // added for ALM_2272
        {
           for (Contract_c__c sc :selectedcontractList)
          { 
           contractSet.add(sc.id);
        
           }
         } //1697
        
       
            
        for (Asset__c a: assetList){
            contractSet.add(a.Contract_Number__c);
        }
        
         allContracts = this.getContractList(serviceLetter, contractSet, letterDetails);
         allAssets = this.getAssetList(allContracts, assetList);
        system.debug('result is '+allContracts+'|||'+allAssets);
        allBuyouts = this.getBuyoutList(contractSet);
        
        allGuarantors = this.getGuarantorsList(contractSet);
        system.debug('result is '+allGuarantors+'|||'+allGuarantors);
        
       // contractSet.clear();//55824
       
       //3638 starts ALM
       Set<String> contractid = new set<String>();
       
       for (Contract_c__c c: allContracts)
        {
          contractid.add(c.id);
        }
        
        list <contract_c__c> ConList1 = [select id,Contract_Status__c ,(select id, asset_status__c from Assets2__r where 
                                           asset_status__c = 'Terminated' limit 1 ) from Contract_c__c where id IN : contractid and
                                           Contract_Status__c in ('BOOKED' , 'EVERGREEN') WITH USER_MODE];
       
       //3638 ends ALM
       
        //Added by Shravya Channamadhavuni for US 60773 start
       for (Asset__c a: allAssets)
       {
          if(assetIdMap.get(a.Contract_Number__c) == null)
          {
              assetIdMap.put(a.Contract_Number__c,new List<Asset__c>{a});
          } else 
          {
          assetIdMap.get(a.Contract_Number__c).add(a);
          }
         
       }
       //Added by Shravya Channamadhavuni for US 60773 end

        for (Contract_c__c c: allContracts)
        {
            salesforcerequestdocumentSfaccountreque.Contract cVO = new salesforcerequestdocumentSfaccountreque.Contract();
            cVO.Assets = new salesforcerequestdocumentSfaccountreque.Assets();
            cVO.Assets.Asset = new list<salesforcerequestdocumentSfaccountreque.Asset>();
            //Added by Asha
            cVO.Guarantors = new salesforcerequestdocumentSfaccountreque.Guarantors();
            cVO.Guarantors.Guarantor = new list<salesforcerequestdocumentSfaccountreque.Guarantor>();
            
     
            
            //mkrSystem.debug('medar heap before populateContractInfo call: '+ Limits.getHeapSize() );      
            populateContractInfo (c, cVO,ConList1);
            //mkrSystem.debug('medar heap after populateContractInfo call: ' + Limits.getHeapSize() ); 
                    
             //for loop Commented by Shravya Channamadhavuni for US 60773
            //for (Asset__c a: allAssets)
            //{
            //Added by Shravya Channamadhavuni for US 60773 

                if (assetIdMap != null && assetIdMap.get(c.Id) != null)
                {
                    salesforcerequestdocumentSfaccountreque.Asset aVO = new salesforcerequestdocumentSfaccountreque.Asset();
                    
                   //mkr System.debug('medar heap before populateAssetInfo call:' + Limits.getHeapSize() );  
                    for(Asset__c a:assetIdMap.get(c.Id))
                    {
                        
                    
                    aVO = this.populateAssetInfo (a);
                    //System.debug('medar Heap after populateAssetInfo call: ' + Limits.getHeapSize() );
                    //mkrsystem.debug('medar Heap size is: ' + Limits.getHeapSize());
                    cVO.Assets.Asset.add (aVO);
                    System.debug('medar after cVO.Assets.Asset.add (aVO)' );
                    //mkrsystem.debug('medar Heap size is before null aVO: ' + Limits.getHeapSize());
                    aVO = null;//medar attempting to reduce heap
                    //mkrsystem.debug('medar Heap size is after null aVO: ' + Limits.getHeapSize());
                    }
                }
            //}
            
            
            // Added by Asha
            if (letterDetails.Class__c == '9'){
            
            for (Guarantors__c g: allGuarantors)
            {
                cVO.Guarantors = new salesforcerequestdocumentSfaccountreque.Guarantors();
                cVO.Guarantors.Guarantor = new list<salesforcerequestdocumentSfaccountreque.Guarantor>();
                if (c.Id == g.Contract_Number__c)
                { 
                    salesforcerequestdocumentSfaccountreque.Guarantor gVO = new salesforcerequestdocumentSfaccountreque.Guarantor();
                    System.debug('medar before gVO = this.populateGuarantorsInfo(g)' );  
                    gVO = this.populateGuarantorsInfo (g);
                    System.debug('medar after gVO = this.populateGuarantorsInfo(g)' );
                    cVO.Guarantors.Guarantor.add (gVO);
                    gVO = null;
                    system.debug('medar  Heap size after gVO is nulled: ' + Limits.getHeapSize());
                    System.debug('medar after cVO.Guarantors.Guarantor.add(gVO);' );
                }
            }
            }
            
            if (letterDetails.Class__c == '2')
            {
                cVO.Buyouts = new salesforcerequestdocumentSfaccountreque.Buyouts();
                cVO.Buyouts.Buyout = new list<salesforcerequestdocumentSfaccountreque.Buyout>();
                for (Buyout__c b: allBuyouts)
                {
                    if (c.Id == b.Contract__c)
                    {
                        salesforcerequestdocumentSfaccountreque.Buyout bVO = new salesforcerequestdocumentSfaccountreque.Buyout();
                        System.debug('medar before bVO = this.populateBuyoutInfo(b)' );  
                        bVO = this.populateBuyoutInfo(b);
                        System.debug('medar after bVO = this.populateBuyoutInfo(b)' );  
                        cVO.Buyouts.Buyout.add(bVO);
                        system.debug('medar  Heap size before bVO is nulled: ' + Limits.getHeapSize());
                        bVO = null;//medar trying to reduce heap
                        system.debug('medar  Heap size after bVO is nulled: ' + Limits.getHeapSize());
                        System.debug('medar after cVO.Buyouts.Buyout.add(bVO);' );  
                    }
                }
            }
            System.debug('medar before result.add(cVO);' );
            result.add(cVO);
            System.debug('medar after result.add(cVO);' );
        } 
        
        return result;   
    }
  
   
    public void populateToClass(SB_Account_Letter__c serviceLetter, Letter_Reference_Table__mdt letterDetails, salesforcerequestdocumentSfaccountreque.SFLetters requestVO, list<Asset__c> assetList , list<Contract_c__c> selectedcontractList)
    {
        Account acct = getAccount (serviceLetter);
        if(acct != null){
            requestVO.Account = populateAccountInfo(acct);
        }
        system.debug('medar Heap size is: ' + Limits.getHeapSize());
        acct = null;//medar trying to reduce heap
        system.debug('medar Heap size is: ' + Limits.getHeapSize());
        
        requestVO.Contracts = new salesforcerequestdocumentSfaccountreque.Contracts();
        requestVO.Contracts.Contract = new list<salesforcerequestdocumentSfaccountreque.Contract>();
        requestVO.Contracts.Contract = this.buildContractClassHierarchy(serviceLetter, assetList, letterDetails , selectedcontractList);//1697
       
        system.debug('requestVO.Contracts.Contract ' + requestVO.Contracts.Contract);
        

        requestVO.Covenants = new salesforcerequestdocumentSfaccountreque.Covenants();
        requestVO.Covenants.Covenant = new list<salesforcerequestdocumentSfaccountreque.Covenant>();
        requestVO.Covenants.Covenant = this.populateCovenants(serviceLetter);
        
        requestVO.Notes = new salesforcerequestdocumentSfaccountreque.Notes();
        requestVO.Notes.Note = new list<salesforcerequestdocumentSfaccountreque.Note>();
        requestVO.Notes.Note = this.populateNotes(serviceLetter);
            
    } 
    
}