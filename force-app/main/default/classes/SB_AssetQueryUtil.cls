public with sharing class SB_AssetQueryUtil {
    public static String DEFAULT_DATE_FORMAT = 'MM/dd/yyyy';
    
    public salesforcerequestdocumentSfassetrequest.ManualFields PopulateManualFields (SB_Asset_Letter__c assetLetter){
        salesforcerequestdocumentSfassetrequest.ManualFields result = new salesforcerequestdocumentSfassetrequest.ManualFields();
        result.CountryofOrigin = assetLetter.Country_of_Origin__c;
        result.v9118 = assetLetter.X9118__c;
        result.v9915 = assetLetter.X9915__c;
        result.v9030 = assetLetter.X9030__c;
        result.v9984 = assetLetter.X9984__c;
        result.v9974 = assetLetter.X9974__c;
        result.v9210 = assetLetter.X9210__c;
        result.v9921 = assetLetter.X9921__c;
        result.OtherDebits = assetLetter.Other_Debits__c;
        result.UnS031 = assetLetter.Un_S_031__c;
        result.CanadianTaxType = assetLetter.Canadian_Tax_Type__c;
        result.CanadianTaxRate = assetLetter.Canadian_Tax_Rate__c;
        result.SalesPrice = assetLetter.Sales_Price__c;
        result.V4504 = assetLetter.X4504__c;
        result.V4503 = assetLetter.X4503__c;
        result.V016 = assetLetter.X016__c;
        result.V9052 = assetLetter.X9052__c;
        result.V9100 = assetLetter.X9100__c;
        result.UAS018 = assetLetter.UAS018__c;
        result.FPDNotariesGroup = assetLetter.FPD_Notaries_Group_List__c;//659
        //ALM_2516_2517
        result.GST_P =ConverterUtil.toString( assetLetter.GST__c);
        result.GSTAmount =ConverterUtil.toString (assetLetter.GST_Amount__c);
        result.HST_P = ConverterUtil.toString(assetLetter.HST__c);
        result.HSTAmount= ConverterUtil.toString(assetLetter.HST_Amount__c);
        result.PST_P =ConverterUtil.toString( assetLetter.PST__c);
        result.QST_P =ConverterUtil.toString( assetLetter.QST__c);
        result.PSTAmount =ConverterUtil.toString( assetLetter.PST_Amount__c);
        result.QSTAmount =ConverterUtil.toString( assetLetter.QST_Amount__c);
        //ALM_2516_2517
        result.State = assetLetter.State__c;//3056
        result.UfficialeGiudiziariodelTribunaledi = assetLetter.Ufficiale_Giudiziario_del_Tribunale_di__c;//MED 151
        result.Deposito = assetLetter.Deposito__c;//MED 151
        result.Other = assetLetter.Other__c;
        result.Payment_Amount = ConverterUtil.toString(assetLetter.Payment_Amount__c);//MED 170 
        result.AdvanceInvoice = assetLetter.Che_la_fattura_di_anticipo_N__c;//MED 170
        result.SalesInvoice = assetLetter.Che_la_fattura_di_vendita__c;//MED 170
        result.Payoff_Amount = ConverterUtil.toString(assetLetter.Payoff_Amount__c);//MED 170 Changes
        result.ContractInResolutionDate = ConverterUtil.toString(assetLetter.Contract_In_Resolution_Date__c,DEFAULT_DATE_FORMAT); // MED SV2 Changes
        result.ChelafatturadianticipoN = assetLetter.Che_la_fattura_di_anticipo_N__c; // MED SV2 Changes
       	result.LastPaymentReceivedOnAsset = ConverterUtil.toString(assetLetter.Last_Payment_Received_on_Asset__c,DEFAULT_DATE_FORMAT); // MED SV2 Changes
        return result;
    }
    
    
    public Asset__c getAsset(SB_Asset_Letter__c serviceLetter)
    {
        Asset__c result = null;
        try{
            String theQuery = 'SELECT ';
            String id = serviceLetter.Asset__c;
            Map<String, Schema.SObjectField> fldObjMap = schema.SObjectType.Asset__c.fields.getMap();
            List<Schema.SObjectField> fldObjMapValues = fldObjMap.values();
            for(Schema.SObjectField s : fldObjMapValues)
            {
                String theName = s.getDescribe().getName();
                theQuery = theQuery + theName + ',';
            }
            theQuery = theQuery + 'Contract_Number__r.Name, Account__r.CCAN__c, Account__r.Name, Account__r.Phone, Account__r.Fax, ';
            theQuery = theQuery + 'Release_Dealer__r.Name, Sold_To_Customer_Name__r.Name, Sold_To_Customer_name__r.Account_AR_Address__c, Sold_To_Customer_name__r.Account_AR_City__c, ';
            theQuery = theQuery + 'Sold_To_Customer_name__r.Account_AR_State__c, Sold_To_Customer_name__r.Account_AR_Zip__c, Contract_Number__r.Termination_Date__c, ';
            theQuery = theQuery + ' Commission_Dealer__r.Name, Account__r.Account_AR_Address__c, Account__r.Account_AR_City__c, Account__r.Account_AR_State__c, ';
            theQuery = theQuery + 'Account__r.Account_AR_Country__c, Account__r.Account_AR_Zip__c, Sold_To_Customer_Name__r.BillingStreet, ';
            theQuery = theQuery + 'Sold_To_Customer_Name__r.BillingCity, Sold_To_Customer_Name__r.BillingState, Sold_To_Customer_Name__r.BillingPostalCode, Sales_Rep_Lookup__r.Name  , Contract_Number__r.CurrencyIsoCode, ' ;
            theQuery = theQuery + 'Contract_Number__r.Contract_Bill_To_Address1__c , Contract_Number__r.Contract_Bill_To_Address2__c, Contract_Number__r.Contract_Bill_To_Address3__c,Contract_Number__r.Assets_Financed__c, Contract_Number__r.Contract_Bill_To_Address4__c,Contract_Number__r.SOURCE__c, ';
            theQuery = theQuery + 'Contract_Number__r.Contract_Bill_To_City__c, Contract_Number__r.Contract_Bill_To_State_Province__c, Contract_Number__r.Contract_Bill_To_Zip_Postal_Code__c,Account__r.Cust_DBA__c,Contract_Number__r.Contract_Addressee_Name__c,Contract_Number__r.Contract_Bill_To_Region__c,Contract_Number__r.Last_Contract_Payment_Paid__c '; // US ORacle 
            theQuery = theQuery + 'FROM Asset__c WHERE Id =: id WITH USER_MODE' ;
            system.debug('the asset query = ' + theQuery);
            result = Database.query(String.escapeSingleQuotes(theQuery));
            
        }
        catch(Exception e)
        {
            System.debug(e.getMessage());
        }
        return result;
    }
    
    public list<Payables__c> getPayables(Asset__c asset)
    {
        list<Payables__c> result = new list<Payables__c>();
        try{
            result = [select id, Asset__c, REP_or_CATU__c, Invoice_Date__c, Customer_PO__c, Sale_Price__c, Down_Payment__c, Extended_Warranty__c, Freight__c, 
                                Sales_Tax__c, Other__c, Documentation_Fee__c, Attachments__c, Commission_Rate__c, Canadian_Tax_Rate__c, Canadian_Tax_Type__c, 
                                Contact__c, Located_In__c
                        from Payables__c where Asset__c =: asset.Id and Include_In_Letter__c = true WITH USER_MODE];
        }
        catch(Exception e)
        {
            System.debug(e.getMessage());
        }
        return result;
    }
    
    public list<Preventative_Maintenance__c> getPrevMain(Asset__c asset){
        list<Preventative_Maintenance__c> result = new list<Preventative_Maintenance__c>();
        try{
            result = [select id,Asset__c,Name,Completion_Date__c,Cost__c,Dealer_Invoice_Amount__c 
                      FROM Preventative_Maintenance__c where Asset__c =: asset.Id WITH USER_MODE];
        }
        catch(Exception e)
        {
            System.debug(e.getMessage());
        }
        return result;
    
    }
    
    public list<Remarketing_CAT_Used__c> getRemarketing(Asset__c asset)
    {
        list<Remarketing_CAT_Used__c> result = new list<Remarketing_CAT_Used__c>();
        try{
            result = [select id, Asset__c, Commission_Rate__c, Retail_Asking_Price__c, Allowable_Discount_Price__c, Resale__c, Quick_Sale__c, 
                                Wholesale__c, Average_Auction__c, High_Auction__c, Low_Auction__c, Dealer_Inspection_Cost__c, Repair_Cost__c, 
                                Average_Auction_Less_Commission__c, Avg_Auction_Net_Proceeds__c, Advertised_Retail_Less_Commission__c, 
                                Advertised_Retail_Net_Proceeds__c, Gain_Over_Average_Auction__c, X95_of_Average_Retail__c, 
                                X95_Retail_Less_Commission__c, X95_Average_Retail_Net_Proceeds__c, X95_Gain_Over_Average_Auction__c, 
                                DPO_Average_Retail__c, DPO_Net_Proceeds__c
                                
                        from Remarketing_CAT_Used__c where Asset__c =: asset.Id WITH USER_MODE];
        }
        catch(Exception e)
        {
            System.debug(e.getMessage());
        }
        return result;
    }
    
    public list<Notice_of_Sale__c> getNOS(Asset__c asset)
    {
        list<Notice_of_Sale__c> result = new list<Notice_of_Sale__c>();
        try{
            result = [select id, Asset__c,LastModifiedBy.name, NOS_Sale_Date__c, Date_Requested__c, Auction_Date__c,Date_NOS_sent__c
                        from Notice_of_Sale__c where Asset__c =: asset.Id WITH USER_MODE order by CreatedDate desc limit 1]; //659        
        }
        catch(Exception e) 
        {
            System.debug(e.getMessage());
        }
        return result;
    }
    
    public list<Asset_Write_down__c> getAssetWritedowns(Asset__c asset)
    {
        list<Asset_Write_down__c> result = new list<Asset_Write_down__c>();
        try{
            result = [select id,Asset__c,Net_Investment__c,OLV_del__c,Green_Guide_Value__c
                      from Asset_Write_down__c where Asset__c =: asset.Id WITH USER_MODE order by CreatedDate desc limit 1];       
        }
        catch(Exception e) 
        {
            System.debug(e.getMessage());
        }
        return result;
    }
    
    public list<Notice_of_Sale_Letter__c> getNOSLetters(List<Notice_of_Sale__c> NOS)
    {
        list<Notice_of_Sale_Letter__c> result = new list<Notice_of_Sale_Letter__c>();
        try{
            result = [select Notice_of_Sale__c, Attn_Name__c, Recipient_Type__c, Street_Address__c, Street_Address_2__c, City__c,Country__c, State__c, Zip__c, Report_Type__c ,
                        Guarantors__r.Guarantor_Name__c,Guarantors__r.Guarantor_Bill_To_Address_1__c,Guarantors__r.Guarantor_Bill_To_Address_2__c,Guarantors__r.Guarantor_Bill_To_Address_3__c, 
                        Guarantors__r.Guarantor_Bill_To_Address_4__c,Guarantors__r.Guarantor_City__c,Guarantors__r.Guarantor_State__c,Guarantors__r.Guarantor_Postal_Code__c 
                            from Notice_of_Sale_Letter__c where Notice_of_Sale__c IN :NOS and Do_Not_Print__c = false WITH USER_MODE order by CreatedDate asc ];
        }
        catch(Exception e)
        {
            System.debug(e.getMessage());
        }
        return result;
    }
    
    public salesforcerequestdocumentSfassetrequest.Asset populateAssetInfo(Asset__c asset)
    {
        salesforcerequestdocumentSfassetrequest.Asset result = new salesforcerequestdocumentSfassetrequest.Asset();
        
        result.CatUsedModel = asset.CAT_Used_Model__c;
        result.CatUsedYear = asset.CAT_Used_Year__c;
        result.DispositionDate = ConverterUtil.toString(asset.Disposition_Date__c, DEFAULT_DATE_FORMAT);
        result.Manufacturer = asset.Manufacturer__c;
        result.Model = asset.Model__c;
        result.MotorNumber = asset.Motor_Number__c;//3803
        result.LicenseNumber = asset.License_Number__c;//3803
        result.SerialNumber = asset.SerialNumber__c;
        result.AccountARAddress1 = asset.Account__r.Account_AR_Address__c;
        result.AccountARCity = asset.Account__r.Account_AR_City__c;
        result.AccountARCountry = asset.Account__r.Account_AR_Country__c;
        result.AccountARState = asset.Account__r.Account_AR_State__c;
        result.AccountARZip = asset.Account__r.Account_AR_Zip__c;
        result.AccountPhone = asset.Account__r.Phone;
        result.AmountOutstanding = ConverterUtil.toString(asset.Amount_Outstanding__c);
        result.AssetDescription = asset.Description__c;
        result.Attachments = ConverterUtil.toString(asset.Attachments__c);
        result.AuctionCity = asset.Auction_City__c;
        result.AuctionState = asset.Auction_State__c;
        result.Auctioneer = asset.Auctioneer__c;
        result.AuctionType = asset.Auction_Type__c;
        result.CashDown = ConverterUtil.toString(asset.Cash_Down__c);
        result.CashReceiptAmount = ConverterUtil.toString(asset.Cash_Receipt_Amount__c);
        result.CashReceiptDate = ConverterUtil.toString(asset.Cash_Receipt_Date__c, DEFAULT_DATE_FORMAT);
        result.CCAN = asset.Account__r.CCAN__c;
        result.CFSCFinancing = ConverterUtil.toString(asset.CFSC_Financing__c);
        result.Comments = asset.Sales_Record_Comments__c;
        result.CommissionAmount = ConverterUtil.toString(asset.Commission_Amount__c);
        result.CommissionDealer = asset.Commission_Dealer__r.Name;
        result.CommissionDealerContract = asset.Commission_Dealer_Contact__c;
        result.CommissionDealerPhone = asset.Commission_Dealer_Phone__c;
        result.CommissionPO = asset.Commission_PO__c;
        result.ContractNumber = asset.Contract_Number__r.Name;
        result.ContractTerminationDate = ConverterUtil.toString(asset.Contract_Term_Date__c, DEFAULT_DATE_FORMAT);
        result.Cosignedby = asset.Consigned_By__c;
        result.CosignedDate = ConverterUtil.toString(asset.Consigned_Date__c, DEFAULT_DATE_FORMAT);
        result.CrossBorderVIN = asset.Cross_Border_VIN__c;
        result.CRSICommission = ConverterUtil.toString(asset.CRSI_Commission__c);
        result.DateInvoiced = ConverterUtil.toString(asset.Date_Invoiced__c, DEFAULT_DATE_FORMAT);
        result.DeficiencyAuctionNet = ConverterUtil.toString(asset.Deficiency_Auction_Net__c);
        result.DeliveryTerms = asset.Delivery_Terms__c;
        result.DocFees = ConverterUtil.toString(asset.Doc_Fees__c);
        result.ExtendedWarranty = ConverterUtil.toString(asset.Extended_Warranty__c);
        result.FreightAmount = ConverterUtil.toString(asset.Freight_Amount__c);
        result.InvoiceDate = ConverterUtil.toString(asset.Invoice_Date__c, DEFAULT_DATE_FORMAT);
        result.NonCFSCCustomerAttn = asset.Non_CFSC_Customer_Attn__c;
        result.NonCFSCCustomerFirstName = asset.Non_CFSC_Customer_First_Name__c;
        result.NonCFSCCustomerLastName = asset.Non_CFSC_Customer_Last_Name__c;
        result.NonCFSCCustomerPhone = asset.Non_CFSC_Customer_Phone__c;
        result.NonCFSCPrimaryCity = asset.Non_CFSC_Primary_City__c;
        result.NonCFSCPrimaryState = asset.Non_CFSC_Primary_State__c;
        result.NonCFSCPrimaryStreetAddress1 = asset.Non_CFSC_Primary_Street_Address_1__c;
        result.NonCFSCPrimaryStreetAddress2 = asset.Non_CFSC_Primary_Street_Address_2__c;
        result.NonCFSCPrimaryZip = asset.Non_CFSC_Primary_Zip__c;
        result.Other = ConverterUtil.toString(asset.Other__c);
        result.PONumber = asset.PO_Number__c;
        result.PrimaryAssetCity = asset.Primary_Asset_City__c;
        result.PrimaryAssetState = asset.Primary_Asset_State__c;
        result.PrimaryStreetAddress = asset.Primary_Street_Address__c;
        result.PrimaryStreetAddress2 = asset.Primary_Street_Address_2__c;
        result.ReleaseDealer = asset.Release_Dealer__r.Name;
        result.ReleaseDealerAddress = asset.Release_Dealer_Address__c;
        result.ReleaseDealerCity = asset.Release_Dealer_City__c;
        result.ReleaseDealerCode = asset.Release_Dealer_Code__c;
        result.ReleaseDealerContact = asset.Release_Dealer_Contact__c;
        result.ReleaseDealerEmail = asset.Release_Dealer_Email__c;
        result.ReleaseDealerFax = asset.Release_Dealer_Fax__c;
        result.ReleaseDealerPhone = asset.Release_Dealer_Phone__c;
        result.ReleaseDealerState = asset.Release_Dealer_State__c;
        result.ReleaseDealerZip = asset.Release_Dealer_Zip__c;
        result.RequestedBy = asset.Requested_By__c;
        result.SalesClassification = asset.Sales_Classification__c;
        result.SalesDate = ConverterUtil.toString(asset.Sales_Date__c, DEFAULT_DATE_FORMAT);
        result.SalesFactor = asset.Sales_Factor__c;
        //result.SalesRep = asset.Sales_rep__c;1941
        result.SalesRep = asset.Sales_Rep_Lookup__r.Name ;//1941
        result.SalesType = asset.Sales_Type__c;
        result.SoldStatus = asset.Sold_Status__c;
        result.SoldToAddress1 = asset.Sold_To_Customer_name__r.Account_AR_Address__c;
        result.SoldToAttn = asset.Sold_To_Attn__c;
        result.SoldToCity = asset.Sold_To_Customer_name__r.Account_AR_City__c;
        result.SoldToCustomerName = asset.Sold_To_Customer_Name__r.Name;
        result.SoldToPhone = asset.Sold_To_Phone__c;
        result.SoldToState = asset.Sold_To_Customer_name__r.Account_AR_State__c;
        result.SoldToZip = asset.Sold_To_Customer_name__r.Account_AR_Zip__c;
        result.TotalInvoiced = ConverterUtil.toString(asset.Total_Invoiced__c);
        result.TotalSalesValue = ConverterUtil.toString(asset.Total_Sale_Value__c);
        result.Year = asset.Year__c;
        result.AccountName = asset.Account__r.Name;
        result.SoldToPO = asset.Sold_To_PO__c;
        result.FreightPO = asset.Freight_PO__c;
        result.SalesTax = ConverterUtil.toString(asset.Sales_Tax__c);
        result.InvoiceSalesTax = ConverterUtil.toString(asset.Invoice_Sales_Tax__c);
        result.SalesPrice = ConverterUtil.toString(asset.Sales_Price__c);
        result.PrimaryAssetZip = asset.Primary_Asset_Zip__c;
        //result.AssetStatus = asset.Asset_Status__c;
        result.Quantity = ConverterUtil.toString(asset.Quantity__c);
        result.AssetNumber = asset.Name;
        result.SoldToMainAddress = asset.Sold_To_Customer_name__r.BillingStreet;
        result.SoldToMainCity = asset.Sold_To_Customer_name__r.BillingCity;
        result.SoldToMainState = asset.Sold_To_Customer_name__r.BillingState;
        result.SoldToMainZip = asset.Sold_To_Customer_name__r.BillingPostalCode;
        result.SourceDB = asset.SOURCE__c;
        result.SoldToAddress2 = asset.Sold_To_Address2__c;
        result.AddAssetDesc = asset.ASSETDETAILDESCR__c;
        result.SoldTo = asset.Sold_To__c;
        result.NetSalesPrice = ConverterUtil.toString(asset.Net_Sales_Price__c);
        result.AddExtendedWarranty = ConverterUtil.toString(asset.Additional_Extended_Warranty__c);
        result.Currency_x = asset.Contract_Number__r.CurrencyIsoCode ;//Canada change
        result.TotalSaleAmount = ConverterUtil.toString(asset.Total_Sale_Amount_calc__c);//2285
        result.InvoiceNumber = asset.Invoice_Number__c;
        result.OverhourCharges = ConverterUtil.toString(asset.Overhour_Charges__c);
        result.SalesRecordPO = asset.Sales_Record_PO__c;//US
        result.Commission = ConverterUtil.toString(asset.Commission__c);//US
        result.SourceDatabase = asset.Contract_Number__r.SOURCE__c;//2886
        result.AssetsFinanced = ConverterUtil.toString(asset.Contract_Number__r.Assets_Financed__c);//3419
        result.PIN_VIN = asset.VIN__c;
        //US-OEBS
        result.ContractBill2AddresseeName = asset.Contract_Number__r.Contract_Addressee_Name__c;
        result.ContractBill2Address1 = asset.Contract_Number__r.Contract_Bill_To_Address1__c ; 
        result.ContractBill2Address2 = asset.Contract_Number__r.Contract_Bill_To_Address2__c;
        result.ContractBill2Address3 = asset.Contract_Number__r.Contract_Bill_To_Address3__c;
        result.ContractBill2Address4 = asset.Contract_Number__r.Contract_Bill_To_Address4__c;
        result.ContractBill2City = asset.Contract_Number__r.Contract_Bill_To_City__c;
        result.ContractBill2State = asset.Contract_Number__r.Contract_Bill_To_State_Province__c;
        result.ContractBill2Zip = asset.Contract_Number__r.Contract_Bill_To_Zip_Postal_Code__c;//MED 170 Changes
        result.ContractBill2Region = asset.Contract_Number__r.Contract_Bill_To_Region__c;//MED 170 Changes
        result.LastContractPaymentPaid = ConverterUtil.toString(asset.Contract_Number__r.Last_Contract_Payment_Paid__c,DEFAULT_DATE_FORMAT);//MED 170 Changes
        result.DBA = asset.Account__r.Cust_DBA__c;
        result.EqConfig = asset.Equipment_Configuration__c;
        result.CVAMonths = asset.CVA_Years__c;
        result.CVAPMHours = ConverterUtil.toString(asset.CVA_Hours__c);
        
        //US-OEBS
        return result;
    }
    
    public salesforcerequestdocumentSfassetrequest.NoticeOfSale populateNOSInfo(Notice_of_Sale__c nos)
    {
        salesforcerequestdocumentSfassetrequest.NoticeOfSale result = new salesforcerequestdocumentSfassetrequest.NoticeOfSale();
        
        result.SaleDate = ConverterUtil.toString(nos.NOS_Sale_Date__c, DEFAULT_DATE_FORMAT);
        result.AuctionDate = ConverterUtil.toString(nos.Auction_Date__c, DEFAULT_DATE_FORMAT);
        result.DateNOSsent = ConverterUtil.toString(nos.Date_NOS_sent__c, DEFAULT_DATE_FORMAT); 
        result.Lastmodified = nos.LastModifiedBy.name; //659
        system.debug('kranthi1'+nos.LastModifiedBy.name);
        
        if (nos.Auction_Date__c != null){
            result.AuctionMiuns10 = ConverterUtil.toString(nos.Auction_Date__c.addDays(-10), DEFAULT_DATE_FORMAT);  
        }
        result.NOSRequestDate = ConverterUtil.toString(nos.Date_Requested__c, DEFAULT_DATE_FORMAT);
        
        return result;
    }
    // addded as part of ALM 3950 //
    public salesforcerequestdocumentSfassetrequest.AssetWritedown populateAWDInfo(Asset_Write_down__c awd)
    {
        salesforcerequestdocumentSfassetrequest.AssetWritedown result = new salesforcerequestdocumentSfassetrequest.AssetWritedown();
        
        result.NetInvestment = ConverterUtil.toString(awd.Net_Investment__c);
        result.OLV = ConverterUtil.toString(awd.OLV_del__c);
        result.CollateralValue = ConverterUtil.toString(awd.Green_Guide_Value__c); //Add Collateral Value - ADO56486 - Hacknh
        
       return result;
        
    }
    
    public salesforcerequestdocumentSfassetrequest.NOSLetter populateNOSLetterInfo(Notice_of_Sale_Letter__c nosletter)
    {
        salesforcerequestdocumentSfassetrequest.NOSLetter result = new salesforcerequestdocumentSfassetrequest.NOSLetter();
        
        result.AttnName = nosletter.Attn_Name__c;
        result.City = nosletter.City__c;
        result.Country = nosletter.Country__c;
        result.RecipientType = nosletter.Recipient_Type__c;
        result.State = nosletter.State__c;
        result.StreetAddress = nosletter.Street_Address__c;
        result.StreetAddress2 = nosletter.Street_Address_2__c;
        result.Zip = nosletter.Zip__c;
        result.ReportType = nosletter.Report_Type__c;
        result.GuarantorName = nosletter.Guarantors__r.Guarantor_Name__c;
        result.GuarantorB2Add1 =nosletter.Guarantors__r.Guarantor_Bill_To_Address_1__c;
        result.GuarantorB2Add2 =nosletter.Guarantors__r.Guarantor_Bill_To_Address_2__c;
        result.GuarantorB2Add3 =nosletter.Guarantors__r.Guarantor_Bill_To_Address_3__c;
        result.GuarantorB2Add4 =nosletter.Guarantors__r.Guarantor_Bill_To_Address_4__c;
        result.GuarantorB2City =nosletter.Guarantors__r.Guarantor_City__c;
        result.GuarantorB2State =nosletter.Guarantors__r.Guarantor_State__c;
        result.GuarantorB2Zip =nosletter.Guarantors__r.Guarantor_Postal_Code__c;
        
        return result;
    }
    
    public salesforcerequestdocumentSfassetrequest.RemarketingCatUsed populateRCUInfo(Remarketing_CAT_Used__c rcu)
    {
        salesforcerequestdocumentSfassetrequest.RemarketingCatUsed result = new salesforcerequestdocumentSfassetrequest.RemarketingCatUsed();
        
        result.AskingPrice = ConverterUtil.toString(rcu.Retail_Asking_Price__c);
        result.AverageAuction = ConverterUtil.toString(rcu.Average_Auction__c);
        result.AvgNetProceeds = ConverterUtil.toString(rcu.Avg_Auction_Net_Proceeds__c);
        result.CommissionAmount = ConverterUtil.toString(rcu.Average_Auction_Less_Commission__c);
        result.CommissionRate = ConverterUtil.toString(rcu.Commission_Rate__c);
        result.DealerInspectionCost = ConverterUtil.toString(rcu.Dealer_Inspection_Cost__c);
        result.DiscountPrice = ConverterUtil.toString(rcu.Allowable_Discount_Price__c);
        result.DPOAverageRetail = ConverterUtil.toString(rcu.DPO_Average_Retail__c);
        result.DPONetProceeds = ConverterUtil.toString(rcu.DPO_Net_Proceeds__c);
        result.GainOverAverageAuction = ConverterUtil.toString(rcu.Gain_Over_Average_Auction__c);
        result.HighAuction = ConverterUtil.toString(rcu.High_Auction__c);
        result.LowAuction = ConverterUtil.toString(rcu.Low_Auction__c);
        result.QuickSale = ConverterUtil.toString(rcu.Quick_Sale__c);
        result.RepairCost = ConverterUtil.toString(rcu.Repair_Cost__c);
        result.Resale = ConverterUtil.toString(rcu.Resale__c);
        result.RetailLessCommission = ConverterUtil.toString(rcu.Advertised_Retail_Less_Commission__c);
        result.RetailNetProceeds = ConverterUtil.toString(rcu.Advertised_Retail_Net_Proceeds__c);
        result.WholeSale = ConverterUtil.toString(rcu.Wholesale__c);
        result.x95ofAverageRetail = ConverterUtil.toString(rcu.X95_of_Average_Retail__c);
        result.x95ofAverageRetailNetProceeds = ConverterUtil.toString(rcu.X95_Average_Retail_Net_Proceeds__c);
        result.x95ofGainOverAverageAuction = ConverterUtil.toString(rcu.X95_Gain_Over_Average_Auction__c);
        result.x95ofRetailLessCommission = ConverterUtil.toString(rcu.X95_Retail_Less_Commission__c);
        
        return result;
    }
    public salesforcerequestdocumentSfassetrequest.PreventativeMaintenance populatePreventiveMain(Preventative_Maintenance__c PreMain){
        salesforcerequestdocumentSfassetrequest.PreventativeMaintenance result = new  salesforcerequestdocumentSfassetrequest.PreventativeMaintenance();
        result.PMName = PreMain.Name;
        result.CompletionDate = ConverterUtil.toString(PreMain.Completion_Date__c,DEFAULT_DATE_FORMAT);
        result.cost = ConverterUtil.toString(PreMain.Cost__c);
        result.DealerInvoice = ConverterUtil.toString(PreMain.Dealer_Invoice_Amount__c);
        return result;
    }
    public salesforcerequestdocumentSfassetrequest.Payable populatePayableInfo(Payables__c pay)
    {
        salesforcerequestdocumentSfassetrequest.Payable result = new salesforcerequestdocumentSfassetrequest.Payable();
        
        result.Attachments = ConverterUtil.toString(pay.Attachments__c);
        result.CustomerPO = pay.Customer_PO__c;
        result.DocumentationFee = ConverterUtil.toString(pay.Documentation_Fee__c);
        result.DownPayment = ConverterUtil.toString(pay.Down_Payment__c);
        result.ExtendedWarranty = ConverterUtil.toString(pay.Extended_Warranty__c);
        result.Freight = ConverterUtil.toString(pay.Freight__c);
        result.InvoiceDate = ConverterUtil.toString(pay.Invoice_Date__c, DEFAULT_DATE_FORMAT);
        result.Other = ConverterUtil.toString(pay.Other__c);
        result.REPCATU = pay.REP_or_CATU__c;
        result.SalesPrice = ConverterUtil.toString(pay.Sale_Price__c);
        result.SalesTax = ConverterUtil.toString(pay.Sales_Tax__c);
        result.CommissionRate = ConverterUtil.toString(pay.Commission_Rate__c);
        result.Location = pay.Located_In__c;
        result.CATaxRate = ConverterUtil.toString(pay.Canadian_Tax_Rate__c);
        result.CATaxType = pay.Canadian_Tax_Type__c;
        result.Contact = pay.Contact__c;
        
        return result;
    }
    
    public salesforcerequestdocumentSfassetrequest.Asset BuildAssets(SB_Asset_Letter__c serviceLetter)
    {
        salesforcerequestdocumentSfassetrequest.Asset result = new salesforcerequestdocumentSfassetrequest.Asset();
        Asset__c asset = this.getAsset(serviceLetter);
        list<Payables__c> allpay = this.getPayables(asset);
        list<Remarketing_CAT_Used__c> allRCU = this.getRemarketing(asset);
        list<Notice_of_Sale__c> allNOS = this.getNOS(asset);
        list<Asset_Write_down__c> allAWD = this.getAssetWritedowns(asset);
        list<Notice_of_Sale_Letter__c> allNOSLetters = this.getNOSLetters(allNOS);
        list<Preventative_Maintenance__c> allPreMain = this.getPrevMain(asset);
       //US Oracle
       // list<Guarantors__c> allGuarantors = this.getGuarantorslist(asset,serviceLetter);
        //US Oracle
        result = populateAssetInfo(asset);
        result.Payables = new salesforcerequestdocumentSfassetrequest.Payables();
        result.Payables.Payable = new list<salesforcerequestdocumentSfassetrequest.Payable>();
        
        for (Payables__c p: allpay)
        {
            salesforcerequestdocumentSfassetrequest.Payable pVO = new salesforcerequestdocumentSfassetrequest.Payable();
            pVO = this.populatePayableInfo(p);
            result.Payables.Payable.add(pVO);
        }
        
        result.PreventativeMaintenances = new salesforcerequestdocumentSfassetrequest.PreventativeMaintenances();
        result.PreventativeMaintenances.PreventativeMaintenance = new list<salesforcerequestdocumentSfassetrequest.PreventativeMaintenance>();
        for (Preventative_Maintenance__c  p: allPreMain ){
            salesforcerequestdocumentSfassetrequest.PreventativeMaintenance mVO = new salesforcerequestdocumentSfassetrequest.PreventativeMaintenance();
            mVO = this.populatePreventiveMain(p);
            result.PreventativeMaintenances.PreventativeMaintenance.add(mVO);
        }
        result.AssetWritedowns = new salesforcerequestdocumentSfassetrequest.AssetWritedowns();
        result.AssetWritedowns.AssetWritedown = new list<salesforcerequestdocumentSfassetrequest.AssetWritedown>();
        
        for (Asset_Write_down__c a: allAWD)
        {
            salesforcerequestdocumentSfassetrequest.AssetWritedown aVO = new salesforcerequestdocumentSfassetrequest.AssetWritedown();
            aVO = this.populateAWDInfo(a);
            result.AssetWritedowns.AssetWritedown.add(aVO);
        }
        
        result.RemarketingCatUsedValues = new salesforcerequestdocumentSfassetrequest.RemarketingCatUsedValues();
        result.RemarketingCatUsedValues.RemarketingCatUsed = new list<salesforcerequestdocumentSfassetrequest.RemarketingCatUsed>();
        
        for (Remarketing_CAT_Used__c r: allRCU)
        {
            salesforcerequestdocumentSfassetrequest.RemarketingCatUsed rVO = new salesforcerequestdocumentSfassetrequest.RemarketingCatUsed();
            rVO = this.populateRCUInfo(r);
            result.RemarketingCatUsedValues.RemarketingCatUsed.add(rVO);
        }
        
        result.NoticeOfSales = new salesforcerequestdocumentSfassetrequest.NoticeOfSales();
        result.NoticeOfSales.NoticeOfSale = new list<salesforcerequestdocumentSfassetrequest.NoticeOfSale>();
        
      
        for (Notice_of_Sale__c n: allNOS)
        {
            salesforcerequestdocumentSfassetrequest.NoticeOfSale nVO = new salesforcerequestdocumentSfassetrequest.NoticeOfSale();
            nVO = this.populateNOSInfo(n);
            
            nVO.NOSLetters = new salesforcerequestdocumentSfassetrequest.NOSLetters();
            nVO.NOSLetters.NOSLetter = new list<salesforcerequestdocumentSfassetrequest.NOSLetter>();
            
            for (Notice_of_Sale_Letter__c l: allNOSLetters)
            {
                if (l.Notice_of_Sale__c == n.id)
                {
                    salesforcerequestdocumentSfassetrequest.NOSLetter lVO = new salesforcerequestdocumentSfassetrequest.NOSLetter();
                    lVO = this.populateNOSLetterInfo(l);
                    nVO.NOSLetters.NOSLetter.add(lVO);
                }
            }           
            result.NoticeOfSales.NoticeOfSale.add(nVO);
        }       

        return result;
    }
    
    public void populateAssetClass(SB_Asset_Letter__c serviceLetter, salesforcerequestdocumentSfassetrequest.SFLetters requestVO)
    {
        requestVO.Assets = new salesforcerequestdocumentSfassetrequest.Assets();
        requestVO.Assets.Asset = new salesforcerequestdocumentSfassetrequest.Asset();
        requestVO.Assets.Asset = this.BuildAssets(serviceLetter);
    }
    // End of Class
    
}