public with sharing class CS_SF2CS_Create {
    public static CS_SF2CS_WSDL.buildTransactionSoap csService = new CS_SF2CS_WSDL.buildTransactionSoap();
    public static CS_SF2CS_WSDL.buildTransactionResponse_element responseElement = new CS_SF2CS_WSDL.buildTransactionResponse_element();
    public static string reqId;
    public static Integer integrateParty;
    public static Integer createPartyRelations;
    public static Integer createTransaction;
    public static final string OCA_OBJECT_NAME = 'Online_Credit_Application__c';
    public static final string OCA_OBJECT_RECORDTYPE_CATCARD = 'Cat Card Record Type';  
    
    public class addressWrapper{
        public string addressName {get; set;}
        public string addressLine1 {get; set;}
        public string addressLine2 {get; set;}
        public string addressLine3 {get; set;}
        public string addressLine4 {get; set;}
        public string city {get; set;}
        public string county {get; set;}
        public string state {get; set;}
        public string postalCode {get; set;}
        public string country {get; set;}
        public string email {get; set;}
        public string phone {get; set;}
        public string addressType {get;set;}
    }
    
    public static Opportunity getOpp(string oppId){
        Opportunity result = new Opportunity();
        try{
            result = [select Id,LeadSource, AccountId, Account.Source__c, Dealer__r.Supplier_Number__c, Dealer__r.Dealer_code_short__c,Dealer__r.Dealer_Code_del__c, Term_in_Months__c, CurrencyIsoCode, Account.Billing_Country_OCA__c,
                      Account.Industry, Account.Registry_Id__c, Account.BillingAddress, Account.BillingStreet, Account.BillingCity, Account.Customer_Contact_Name__c,Account.Name,SHOP_Order_Number__c,
                      Account.CS_CustomerNo__c, Account.Account_Ship_To_Country__c, Account.Account_Country__c, Dealer__r.Dealer_Region__c, Account.Customer_Classification__c, Account.CurrencyISOCode, Account.Cust_DBA__c,Account.CustDBA__c,
                      Origination_System__c, Transaction_Status__c, TA_Finance_Product_Type__c, Account.business_type__c, Account.Cust_Business_Start_Date__c
                      from Opportunity where Id =: oppId with user_mode Limit 1];
        }catch (Exception e){
            System.debug(e.getMessage());
        }
        return result;
    }
    
    public static list<Account> getRelatedPartyList(Opportunity opp ){
        list<Account> result = new list<Account>();
        try{
            result = [select id, name, CS_CustomerNo__c, Registry_Id__c, Billing_Country_OCA__c, Cust_DBA__c,CustDBA__c, (select id, Customer_Relation_Code__c from related_parties__r) 
                      from account where id in (select account__c from related_party__c where opportunity__c =: opp.Id) with user_mode];
        }catch (Exception e){
            System.debug(e.getMessage());
        }
        return result;
    }
    
    public static list<Account> getCreatePartyList(Opportunity opp){
        list<Account> result = new list<Account>();
        try{
            list<Account> accountFromOpp = new list<Account>();
            accountFromOpp = [select id, Source__c, name,County_Code__c,Sub_CIC_Code__c, CS_CustomerNo__c, Registry_Id__c, Customer_Classification__c, Customer_Contact_Name__c, business_type__c, Cust_Business_Start_Date__c,
                              Industry, Account_country__c,Account_Ship_To_Country__c, CurrencyISOCode, BillingStreet, BillingCity, BillingState, BillingPostalCode, BillingCountry, Billing_Country_OCA__c,
                              ShippingStreet, ShippingCity, ShippingState, ShippingCountry, ShippingPostalCode, custDBA__c, Cust_DBA__c
                              from Account where Id =: opp.AccountId  with user_mode]; 
            //and CS_CustomerNo__c = null - we are removing this condition because when OCA customer submits the 2nd OCA request with the same account which is having a CS cusotomer number we still suppose to pass all the CS Csutomer Number data.
            result.addall(accountFromOpp);
        }catch (Exception e){
            System.debug(e.getMessage());
        }
        return result;
    }
    
    private static list<Online_Credit_Application__c> getOCA(string oppId){
        list<Online_Credit_Application__c> result = new list<Online_Credit_Application__c>();
        try{
            list<Online_Credit_Application__c> result1 = new list<Online_Credit_Application__c>();
            
            result1  = [select id from Online_Credit_Application__c where Opportunity__c =: oppId with user_mode order by createddate desc limit 1];
            
            if(!result1.isEmpty()){
                ocainfo ocaobj = new ocainfo();
                result  = ocaobj.getOCA(oppId);
                        }
            else{
                system.debug('Access Denied');
            }
        }catch (Exception e){
            system.debug(e.getMessage());
        }
        return result;
    }
    
    private static list<Online_Credit_Application_Owner__c> getOcaOwners(string ocaId){
        list<Online_Credit_Application_Owner__c> result = new list<Online_Credit_Application_Owner__c>();
        try{
            list<Online_Credit_Application_Owner__c> result1 = new list<Online_Credit_Application_Owner__c>();
            
            result1 = [select id from Online_Credit_Application_Owner__c where Online_Credit_Application__c =: ocaId  with user_mode order by Is_Primary__c desc];
            
            if(!result1.isEmpty()){
                ocainfo ocaobj = new ocainfo();
                result  = ocaobj.getOcaOwnersInner(ocaId);
            }
            else{
                system.debug('Access Denied');
            }
        }catch(Exception e){
            system.debug(e.getMessage());
        }
        
        return result;
    }
    
    public static list<Online_Credit_Application_Bank_Reference__c> getOcaBanks(string ocaId){
        list<Online_Credit_Application_Bank_Reference__c> result = new list<Online_Credit_Application_Bank_Reference__c>();
        try{
            result = [select Account_Number__c, Average_Balance__c, Bank_Name__c, Contact_First_Name__c, Contact_Last_Name__c, Second_Last_Name__c, Contact_Number__c
                      from Online_Credit_Application_Bank_Reference__c where Online_Credit_Application__c =: ocaId  with user_mode];
        }catch (Exception e){
            system.debug(e.getMessage());
        }
        return result;
    }
    
    
    
    public static list<Contact> getContactList (list<Account> acctList, string primaryContact){
        list<Contact> result = new list<Contact>();
        try{
            result = [select Id, AccountId, Contact_Type__c, MailingStreet, MailingCity, MailingState, MailingPostalCode, MailingCountry, FirstName, LastName, Second_Last_Name__c, 
                      Phone, Email, fax, Middle_Name__c, MobilePhone,Account.County_Code__c,Account.Sub_CIC_Code__c
                      from Contact where AccountId IN: acctList and Id !=: primaryContact with user_mode ];
        }catch (Exception e){
            System.debug(e.getMessage());
        }
        return result;
    }
    
    public static CS_SF2CS_WSDL.contactInfo populateContact(Contact contact){
        CS_SF2CS_WSDL.contactInfo result = new CS_SF2CS_WSDL.contactInfo();
        result.FirstName = contact.FirstName;
        result.LastName = contact.LastName;
        result.secondLastName = contact.Second_Last_Name__c;
        result.contactType = contact.Contact_Type__c;
        result.Phone = contact.Phone;
        result.mobilePhone = contact.mobilePhone;
        result.Email = contact.Email;
        result.fax = contact.Fax;
        result.middleName = contact.Middle_Name__c;
        return result;
    }
    
    public static CS_SF2CS_WSDL.relatedPartyInfo populateRelatedPartyFromOwner(Online_Credit_Application_Owner__c owner){
        CS_SF2CS_WSDL.relatedPartyInfo result = new CS_SF2CS_WSDL.relatedPartyInfo();
        result.sfdcAccountId = owner.Id;
        result.ownershipPercentage = owner.of_Ownership__c;
        if (owner.Contact__r.Years_As_Owner__c != null){
            result.yearsAsOwner = ConverterUtil.tostring(owner.Contact__r.Years_As_Owner__c);
        }
        String countryName = GC_OCA_Utils.getLanguageLocale(owner.Online_Credit_Application__r.OCA_Locale__c);
        result.relationshipType = countryName == 'AU' && GC_OCA_Utils.isThisOCAOfDualType(owner.Online_Credit_Application__r.RecordTypeId) ? 'GUAR' : owner.CS_Relationship_Type__c;
        if (result.relationshipType == 'GUAR'){
            result.guaranteeType = 'AMTOFLOAN';
        }
            //    system.debug('owner== '+owner);
        // system.debug('owner.signed_agreements__r[0]== '+owner.signed_agreements__r[0]);
        // system.debug('created date'+ string.valueof(date.valueof(owner.signed_agreements__r[0].createddate)));
        if (owner.signed_agreements__r != null && owner.signed_agreements__r.size()>0){
            result.dateCreditAppSigned = string.valueof(date.valueof(owner.signed_agreements__r[0].createddate));
        }else{  
                result.dateCreditAppSigned = string.valueof(System.today()); //sag[0].createddate;
        }
        return result;
    }
    
    public static CS_SF2CS_WSDL.relatedPartyInfo populateRelatedParty(Account acct){
        CS_SF2CS_WSDL.relatedPartyInfo result = new CS_SF2CS_WSDL.relatedPartyInfo();
        return result;
    }
    
    public static CS_SF2CS_WSDL.addressInfo populateAddress(addressWrapper addVO){
        CS_SF2CS_WSDL.addressInfo result = new CS_SF2CS_WSDL.addressInfo();
        result.addressName = addVO.addressName;
        result.addressLine1 = addVO.addressLine1;
        result.addressLine2 = addVO.addressLine2;
        result.addressLine3 = addVO.addressLine3;
        result.addressLine4 = addVO.addressLine4;
        result.city = addVO.city;
        result.county = addVO.county;
        result.state = addVO.state;
        result.postalCode = addVO.postalCode;
        result.country = addVO.country;
        result.addressType = addVO.addressType;
        result.phone = addVO.phone;
        return result;
    }
    
    public static CS_SF2CS_WSDL.pricingInfo populatePricing(IST__SuperTRUMP_Pricing_Quote__c quote){
        CS_SF2CS_WSDL.pricingInfo result = new CS_SF2CS_WSDL.pricingInfo();
        result.termInMonths = ConverterUtil.toString(quote.IST__Term__c);
        system.debug('coming into populatepricing method');
        //result.termInMonths = '60';
        result.financialProductType = quote.IST__FinanceType__c;
        //result.financialProductType = 'Installment Sales Contract';
        return result;
    }
    
    public static CS_SF2CS_WSDL.assetInfo populateAsset(OpportunityLineItem oppProd){
        CS_SF2CS_WSDL.assetInfo result = new CS_SF2CS_WSDL.assetInfo();
        result.catAssetId = oppProd.Product2.VMT_Asset_Id__c;
        result.newUsedStatus = oppProd.Used_or_New__c;
        result.assetTitle = oppProd.Product2.Name;
        result.equipmentType = oppProd.Product2.Product_Division__c;
        result.productFamily = oppProd.Product2.Family;
        result.manufacturer = 'CATERPILLAR';
        result.manufacturerYear = string.valueof( system.today().year() );
        result.model = oppProd.Product2.Name;
        result.newUsedStatus = oppProd.Equipment_Status__c;
        result.assetQuantity =  '1';
        result.assetCost =  ConverterUtil.toString(oppProd.UnitPrice);
        result.stateTitled = oppProd.Opportunity.Account.Shippingstate;
        result.assetTypeCode = GC_OCA_Callout_Static_Value__mdt.getInstance('assetTypeCode_ATOM').Attribute_Value_Long__c;
        result.residualModelCount = GC_OCA_Callout_Static_Value__mdt.getInstance('residualModelCount_ATOM').Attribute_Value_Long__c;
        result.residualModelCount = GC_OCA_Callout_Static_Value__mdt.getInstance('residualModelCount_ATOM').Attribute_Value_Long__c;
        result.stdConstEnvFlag = GC_OCA_Callout_Static_Value__mdt.getInstance('stdConstEnvFlag_ATOM').Attribute_Value_Long__c;
        result.corrosiveEnvFlag = GC_OCA_Callout_Static_Value__mdt.getInstance('corrosiveEnvFlag_ATOM').Attribute_Value_Long__c;
        result.abrasiveEnvFlag = GC_OCA_Callout_Static_Value__mdt.getInstance('abrasiveEnvFlag_ATOM').Attribute_Value_Long__c;
        result.highImpactEnvFlag = GC_OCA_Callout_Static_Value__mdt.getInstance('highImpactEnvFlag_ATOM').Attribute_Value_Long__c;
        result.heavyIndusEnvFlag = GC_OCA_Callout_Static_Value__mdt.getInstance('heavyIndusEnvFlag_ATOM').Attribute_Value_Long__c;
        result.harshAbusiveEnvFlag = GC_OCA_Callout_Static_Value__mdt.getInstance('harshAbusiveEnvFlag_ATOM').Attribute_Value_Long__c;
        result.manureEnvFlag = GC_OCA_Callout_Static_Value__mdt.getInstance('manureEnvFlag_ATOM').Attribute_Value_Long__c;
        result.situatEnvFlag = GC_OCA_Callout_Static_Value__mdt.getInstance('situatEnvFlag_ATOM').Attribute_Value_Long__c;
        result.localHaulingFlag = GC_OCA_Callout_Static_Value__mdt.getInstance('localHaulingFlag_ATOM').Attribute_Value_Long__c;
        result.longHaulingFlag = GC_OCA_Callout_Static_Value__mdt.getInstance('longHaulingFlag_ATOM').Attribute_Value_Long__c;
        result.otherEnvFlag = GC_OCA_Callout_Static_Value__mdt.getInstance('otherEnvFlag_ATOM').Attribute_Value_Long__c;
        result.pwc = GC_OCA_Callout_Static_Value__mdt.getInstance('pwcFlag_ATOM').Attribute_Value_Long__c; 
        if(oppProd.Opportunity.SHOP_Order_Number__c != null && oppProd.Opportunity.SHOP_Order_Number__c != ''){
            result.assetTypeCode = GC_OCA_Callout_Static_Value__mdt.getInstance('assetTypeCode_ATOM').Attribute_Value_Long__c;
            result.residualModelCount = GC_OCA_Callout_Static_Value__mdt.getInstance('residualModelCount_ATOM').Attribute_Value_Long__c;
        }

        result.assetConfigs = new CS_SF2CS_WSDL.assetConfigs();
        result.assetConfigs.assetConfigInfo = new CS_SF2CS_WSDL.assetConfigInfo();
        result.assetConfigs.assetConfigInfo.assetConfigCode = GC_OCA_Callout_Static_Value__mdt.getInstance('assetConfigCodeFlag_ATOM').Attribute_Value_Long__c; 
        return result;
    }
    
    public static CS_SF2CS_WSDL.assetSubsidyInfo populateAssetSubsidy(OpportunityLineItem oppProd){
        CS_SF2CS_WSDL.assetSubsidyInfo result = new CS_SF2CS_WSDL.assetSubsidyInfo();
        result.gcssCode = oppProd.Merchandise_Program1__r.GCS_Program_Code__c;
        result.usedPercentage = ConverterUtil.toString(oppProd.Merchandise_Program1__r.VariancePercent__c);
        result.usedAmount = ConverterUtil.toString(oppProd.Merchandise_Program1__r.VarianceAmount__c);
        return result;
    }
    
    public static CS_SF2CS_WSDL.transactionData populateTransactionData(Opportunity opp){
        CS_SF2CS_WSDL.transactionData result = new CS_SF2CS_WSDL.transactionData();
        result.sfdcAccountId = opp.AccountId;
        result.csPartyId = opp.Account.CS_CustomerNo__c;
        result.oebsPartyId = opp.Account.Registry_Id__c;  
       //result.subSourceSystem = subSourceSystem;
        if(opp.LeadSource =='Online Credit App'){  //this is an OCA opportunity 
            result.countryCode = opp.Account.Billing_Country_OCA__c;
        }else{ //this is a QQ or Core opportunity
            if(opp.Account.Account_country__c != '' && opp.Account.Account_country__c != null){
                result.countryCode =  opp.Account.Account_country__c;
            }
            else
            {
                result.countryCode =  opp.Account.Account_Ship_To_Country__c; 
            } 
        }
        result.currencyCode = opp.CurrencyISOCode;
        result.dealerCode = opp.Dealer__r.Dealer_code_short__c;
        //result.dealerCode = opp.Dealer__r.Dealer_Code_del__c;
        result.dealerRegion = opp.Dealer__r.Dealer_Region__c;
        result.regionalOffice = getRegionalOfficeCode(opp.Dealer__r.Dealer_Region__c);
        result.dealerSupplierNum = opp.Dealer__r.Supplier_Number__c;
        system.debug('opp.SHOP_Order_Number__c = ' + opp.SHOP_Order_Number__c);
         if(opp.SHOP_Order_Number__c != null && opp.SHOP_Order_Number__c != ''){
system.debug('coming inside opp.SHOP_Order_Number__c = ' + opp.SHOP_Order_Number__c);
        result.transactionDescription = GC_OCA_Callout_Static_Value__mdt.getInstance('transactionDescriptionFlag_ATOM').Attribute_Value_Long__c;
        result.externalDealFlag = GC_OCA_Callout_Static_Value__mdt.getInstance('externalDealFlag_ATOM').Attribute_Value_Long__c;
        result.subSourceSystem = GC_OCA_Callout_Static_Value__mdt.getInstance('subSourceSystem_ATOM').Attribute_Value_Long__c;
        result.operatingUnit = GC_OCA_Callout_Static_Value__mdt.getInstance('operatingUnit_ATOM').Attribute_Value_Long__c;
        result.profitCenter = GC_OCA_Callout_Static_Value__mdt.getInstance('profitCenter_ATOM').Attribute_Value_Long__c;
        result.financeProgram = GC_OCA_Callout_Static_Value__mdt.getInstance('financeProgram_ATOM').Attribute_Value_Long__c;
        result.territoryManager = GC_OCA_Callout_Static_Value__mdt.getInstance('territoryManager_ATOM').Attribute_Value_Long__c;
        result.dealerSalesRep = GC_OCA_Callout_Static_Value__mdt.getInstance('dealerSalesRep_ATOM').Attribute_Value_Long__c;
        result.dealerSubmittalComments = GC_OCA_Callout_Static_Value__mdt.getInstance('dealerSubmittalComments_ATOM').Attribute_Value_Long__c;

       
         }
        if(opp.Account.Source__c != null){
            result.profitCenter = opp.Account.Source__c.substringbetween('_');
        }
        return result;
    }

        private static final Map<String,String> REGION_TO_RO = new Map<String,String>{
        'MountainWest' => 'NABC-MTW',
        'Midwest'      => 'NABC-MW',
        'PacificWest'  => 'NABC-PW',
        'Charlotte'    => 'NABC-CHA',
        'Jacksonville' => 'NABC-JAC',
        'Northeast'    => 'NABC-NE',
        'South'        => 'NABC-ST',
        'Central'      => 'NABC-CT', 
        'Los Angeles'  => 'NABC-LA',
        'Southeast'    => 'NABC-SE'
    };

    private static String getRegionalOfficeCode(String dealerRegion){
        if (String.isBlank(dealerRegion)) return null;
       
        String key = dealerRegion.trim();
        return REGION_TO_RO.get(key);
    }
    
    public static CS_SF2CS_WSDL.partyInfo populatePartyInfo (Account acct,Opportunity opp){
        CS_SF2CS_WSDL.partyInfo result = new CS_SF2CS_WSDL.partyInfo();
        CS_Setting__mdt indiCodes = [select value__c from CS_Setting__mdt where DeveloperName = 'Individual_Codes'   with user_mode];
        list<string> indiCodeList = new list <string>();
        if (indiCodes != null){
            indiCodeList = indiCodes.Value__c.split(';');
        }
       // system.debug('customer classification = ' + acct.Customer_Classification__c);
        result.sfdcAccountId = acct.Id;
        result.csPartyId = acct.CS_CustomerNo__c;
        if(opp.leadSource =='Mobile Quote App')
        {
            if(!String.isEmpty(acct.CS_CustomerNo__c))
            {
               // System.debug('i am here in if');
                integrateParty =0;
                createPartyRelations =0;
                createTransaction =1;
            }
            else //Adding logic to handle prospect account
            {
                //System.debug('i am here in else');
                integrateParty =1;
                createPartyRelations =0;
                createTransaction =1;
            }
        }
        
        result.oebsPartyId = acct.Registry_Id__c; 
        
        if (acct.Customer_Classification__c != null && indiCodeList.contains(acct.Customer_Classification__c))
        {
            result.entityType = '1';
        }else{
            result.entityType = '0';
        }
        system.debug('result.Custom Clasification ' + acct.Customer_Classification__c);
       //Added as part of userStory 50012
       String Business_Type_Corporation= GC_OCA_Callout_Static_Value__mdt.getInstance('Allowed_Account_Classification').Attribute_Value_Long__c;
       String Business_Type_Native = GC_OCA_Callout_Static_Value__mdt.getInstance('Allowed_Account_Classification_Native_Ba').Attribute_Value_Long__c;
       String Business_Type_SoleProp = GC_OCA_Callout_Static_Value__mdt.getInstance('Allowed_Account_Classification_Sole_Prop').Attribute_Value_Long__c;
       String Business_Type_Company = GC_OCA_Callout_Static_Value__mdt.getInstance('Allowed_Account_Classification_Company').Attribute_Value_Long__c;
       String Business_Type_Subchapter= GC_OCA_Callout_Static_Value__mdt.getInstance('Allowed_Account_Classification_Subchapte').Attribute_Value_Long__c;
       /*String GC_OCA_Private_Limited_Company_Ltd= GC_OCA_Callout_Static_Value__mdt.getInstance('GC_OCA_Private_Limited_Company_Ltd').Attribute_Value_Long__c;
       String Privately_owned_company= GC_OCA_Callout_Static_Value__mdt.getInstance('Privately_owned_company').Attribute_Value_Long__c;
       String Publicly_Traded_Company= GC_OCA_Callout_Static_Value__mdt.getInstance('Publicly_Traded_Company').Attribute_Value_Long__c; */
       if (acct.Customer_Classification__c != null && Business_Type_Corporation != null && Business_Type_Corporation.containsIgnoreCase (acct.Customer_Classification__c))
            {
                result.companyStructCode = 'CORPORATION';
            }
       
        else if (acct.Customer_Classification__c != null && Business_Type_Native != null && Business_Type_Native.containsIgnoreCase (acct.Customer_Classification__c))
            {
                result.companyStructCode = 'NATIVE BAND';
            }
        else if (acct.Customer_Classification__c != null && Business_Type_SoleProp != null && Business_Type_SoleProp.containsIgnoreCase (acct.Customer_Classification__c))
            {
                result.companyStructCode = 'INDIVIDUAL';
            }
            //Added as part of #70483
        else if (acct.Customer_Classification__c != null && Business_Type_Company != null && Business_Type_Company.containsIgnoreCase (acct.Customer_Classification__c))
            {
                result.companyStructCode = 'LIMITED LIABILITY COMPANY';
            }
        else if (acct.Customer_Classification__c != null && Business_Type_Subchapter != null && Business_Type_Subchapter.containsIgnoreCase (acct.Customer_Classification__c))
            {
                             result.companyStructCode = 'SUBCHAPTER S CORP';
            }
        else if (acct.Customer_Classification__c != null)
            {
                result.companyStructCode = acct.Customer_Classification__c.toUpperCase();
            }  
        system.debug('result.companyStructCode ' + result.companyStructCode);
        result.dateBussEstablished = acct.Cust_Business_Start_Date__c;
        //US 58373 - Using account Name instead of Customer_Contact_Name__c
        /*if (acct.Customer_Contact_Name__c != null){
            result.FirstName = acct.Customer_Contact_Name__c.substringBeforeLast(' ');
            result.LastName = acct.Customer_Contact_Name__c.substringAfterLast(' ');
        }*/
        if (acct.Name != null){
            result.FirstName = acct.Name.substringBeforeLast(' ');
            result.LastName = acct.Name.substringAfterLast(' ');
        }
        result.companyName = acct.Name;     
        result.industryType = acct.Industry;
        if(acct.Account_country__c!= '' && acct.Account_country__c != null){
            result.jurisdictionCountry = acct.Account_country__c;
        }else{
            result.jurisdictionCountry = acct.Billing_Country_OCA__c;
        }        
        result.currencyCode = acct.CurrencyISOCode;
        result.doingBusinessAs = acct.Cust_DBA__c;
       // system.debug('result.doingBusinessAs ' + result);
        return result;
    }
    
    public static CS_SF2CS_WSDL.partyInfo populatePartyInfoFromOwner (Online_Credit_Application_Owner__c owner){
        CS_SF2CS_WSDL.partyInfo result = new CS_SF2CS_WSDL.partyInfo();
        result.sfdcAccountId = owner.Id;
        if (owner.Co_Applicant_Type__c == 'Business'){
            result.entityType = '0';            
            result.companyStructCode = 'CORPORATION';
        }else{
            result.entityType = '1';
            result.companyStructCode = 'INDIVIDUAL';
        }
        if (owner.Contact__c != null){
            result.firstName = owner.Contact__r.FirstName;
            result.lastName = owner.Contact__r.LastName;
            result.middleName = owner.Contact__r.Middle_Name__c;
        }else{
            result.firstName = owner.First_Name__c;
            result.lastName = owner.Last_Name__c;
            result.middleName =  owner.Middle_Name__c;
        }                
        result.companyName = owner.Business_Name__c;
        result.secondLastName = owner.Contact__r.Second_Last_Name__c;
        result.SSN = owner.Social_Security_Number__c;        
        result.indivAnnualIncome = owner.Annual_Income__c;
        result.dateOfBirth = owner.Date_of_Birth__c;
        result.driverLicenseNum = owner.Drivers_Licence_Number__c;
        if (owner.Drivers_License_Country__c != null){
            result.driverLicenseState = owner.Drivers_License_Country__c + owner.Drivers_License_State__c;
        }else{
            result.driverLicenseState = owner.Drivers_License_State__c;
        }         
        result.indivNetWorth = owner.Net_Worth__c;
        result.stateOfBirth = owner.state_of_birth__c;
        result.countryOfBirth = owner.country_of_birth__c;
        result.gender = owner.gender__c;
        result.nationality = owner.nationality__c;
        result.Idverify = owner.ID_Check_Complete__c;
        result.sosstatus = owner.SoS_Status__c;
        if(owner.Legal_Name__c != '' && owner.Legal_Name__c != null && owner.Document_Verification_Trust_Status__c != null && owner.Document_Verification_Trust_Status__c != '' && owner.Document_Verification_Trust_Status__c == 'Y'){
        result.verifiedLegalName = owner.Legal_Name__c;
        }
        //Modified as part of UserStory#56797
        //result.position = owner.Position_of_Occupation__c;
        result.position = owner.Title__c;

        if (owner.signed_agreements__r != null && owner.signed_agreements__r.size()>0){
            result.dateCreditAppSigned = string.valueof(date.valueof(owner.signed_agreements__r[0].createddate));
        }else{
            result.dateCreditAppSigned = string.valueof(System.today()); //sag[0].createddate;
    }
        result.contacts = new CS_SF2CS_WSDL.contacts();
        result.contacts.contactInfo = new list<CS_SF2CS_WSDL.contactInfo>();
        CS_SF2CS_WSDL.contactInfo cVO = new CS_SF2CS_WSDL.contactInfo();
        cVO.addresses = new CS_SF2CS_WSDL.addresses();
        cVO.addresses.addressInfo = new list<CS_SF2CS_WSDL.addressInfo>();
        CS_SF2CS_WSDL.addressInfo addVO = new CS_SF2CS_WSDL.addressInfo();
        CS_SF2CS_WSDL.addressInfo addVO2 = new CS_SF2CS_WSDL.addressInfo();
        if (owner.Contact__c != null){
            cVO.FirstName = owner.Contact__r.FirstName;
            cVO.LastName = owner.Contact__r.LastName;
            cVO.secondLastName = owner.Contact__r.Second_Last_Name__c;
            //if (owner.Is_this_a_mobile_phone__c == 'Yes'){
            cVO.mobilePhone =  owner.Contact__r.mobilePhone;
            //}else{
            cVO.Phone = owner.Contact__r.Phone;
            //}            
            cVO.Email = owner.Contact__r.email;
            cVO.Fax = owner.Contact__r.Fax;
            cVo.middleName = owner.contact__r.Middle_Name__c;
            addVO.addressType = 'BILL_TO';
            addVO.addressName = 'Bill to 1';
            addVO.addressLine1 = owner.Contact__r.MailingStreet;
            addVO.city = owner.Contact__r.MailingCity;
           // addVO.county = owner.Contact__r.MailingCountry;
            addVO.state = owner.Contact__r.MailingState;
            addVO.postalCode = owner.Contact__r.MailingPostalCode;
            addVO.country = owner.Contact__r.MailingCountry;  
            addVO.email = owner.Contact__r.email;
            //if (owner.Is_this_a_mobile_phone__c == 'Yes'){
            addVO.mobilePhone = owner.Contact__r.mobilePhone;
            //}else{
            addVO.phone = owner.Online_Credit_Application__r.Business_Phone__c;
            //}            
            cVO.addresses.addressInfo.add(addVO);
            //result.addresses = new CS_SF2CS_WSDL.addresses();
            //result.addresses.addressInfo = new list<CS_SF2CS_WSDL.addressInfo>();
            //result.addresses.addressInfo.add(addVO);
            addVO2.addressType = 'SHIP_TO';
            addVO2.addressName = 'Docs';
            addVO2.addressLine1 = owner.Contact__r.MailingStreet;
            addVO2.city = owner.Contact__r.MailingCity;
           // addVO2.county = owner.Contact__r.MailingCountry;
            addVO2.state = owner.Contact__r.MailingState;
            addVO2.postalCode = owner.Contact__r.MailingPostalCode;
            addVO2.country = owner.Contact__r.MailingCountry;  
            addVO2.email = owner.Contact__r.email;
            //if (owner.Is_this_a_mobile_phone__c == 'Yes'){
            addVO2.mobilePhone = owner.Contact__r.mobilePhone;
            //}else{
            addVO2.phone = owner.Contact__r.phone;
            //} 
            cVO.addresses.addressInfo.add(addVO2);
            result.jurisdictionCountry = owner.Contact__r.MailingCountry;
            result.contacts.contactInfo.add(cVO);
        }
        return result;
    }
    
    public static CS_SF2CS_WSDL.bankRefInfo populateBankRefInfo(Online_Credit_Application_Bank_Reference__c bankref){
        CS_SF2CS_WSDL.bankRefInfo result = new CS_SF2CS_WSDL.bankRefInfo();
        result.accountNumber = bankref.Account_Number__c;
        result.averageMonthlyBal = bankref.Average_Balance__c;
        result.FirstName = bankref.Contact_First_Name__c;
        result.LastName = bankref.Contact_Last_Name__c;
        result.secondLastName = bankref.Second_Last_Name__c;
        result.Phone = bankref.Contact_Number__c;
        result.refName = bankref.Bank_Name__c;
        return result;
    }       
    
    public static CS_SF2CS_WSDL.transactionData buildTransPayload (Opportunity opp, Online_Credit_Application__c oca, list<Online_Credit_Application_Owner__c> ownerList, string quoteId){
        CS_SF2CS_WSDL.transactionData result = new CS_SF2CS_WSDL.transactionData();
        list<OpportunityLineItem> oppProdList = new list<OpportunityLineItem>();
        CS_SF2CS_Create.QueryUtility qr = new CS_SF2CS_Create.QueryUtility();
        oppProdList = qr.getOppProdList(opp);
       // system.debug(oppProdList);
        list<Account> rpList = new list<Account>();
        rpList = getRelatedPartyList(opp);
        list<IST__SuperTRUMP_Pricing_Quote__c> quoteList = new list<IST__SuperTRUMP_Pricing_Quote__c>();
        system.debug('quote id = ' + quoteId);
         system.debug('opp id = ' + opp);
        if (quoteId != null && quoteId != ''){
            system.debug('quote id = ' + quoteId);
            quoteList = qr.getQuote(quoteId);
        }
        if (quoteId == null || quoteId == ''){
            system.debug('coming into blank.  = ' + quoteId);
            quoteList = qr.getQuotewithopp(opp.Id);
        }
        IST__SuperTRUMP_Pricing_Quote__c quote = new IST__SuperTRUMP_Pricing_Quote__c();
        result = populateTransactionData(opp);
        result.PricingInfo = new CS_SF2CS_WSDL.pricingInfo();
        if (quoteList.size() > 0){
            quote = quoteList[0];
            system.debug('coming here into quotelist = ');
            result.PricingInfo = populatePricing(quote);
        }
        result.Assets = new CS_SF2CS_WSDL.assets();
        result.Assets.assetInfo = new list<CS_SF2CS_WSDL.assetInfo>();
        result.relatedParties = new CS_SF2CS_WSDL.relatedParties();
        result.relatedParties.relatedPartyInfo = new list<CS_SF2CS_WSDL.relatedPartyInfo>();
        for (OpportunityLineItem op:oppProdList){
            CS_SF2CS_WSDL.assetInfo aVO = new CS_SF2CS_WSDL.assetInfo();
            CS_SF2CS_WSDL.assetSubsidyInfo asVO = new CS_SF2CS_WSDL.assetSubsidyInfo();
            aVO = populateAsset(op);
            asVO = populateAssetSubsidy(op);
            aVO.assetIdentifiers = new CS_SF2CS_WSDL.assetIdentifiers();
            aVO.assetIdentifiers.assetIdentifierInfo = new list<CS_SF2CS_WSDL.assetIdentifierInfo>();
            aVO.assetSubsidies = new CS_SF2CS_WSDL.assetSubsidies();
            aVO.assetSubsidies.assetSubsidyInfo = new list<CS_SF2CS_WSDL.assetSubsidyInfo>();
            Boolean hasSubsidy =
                (asVO != null) && (
                    (asVO.gcssCode != null && asVO.gcssCode != '') ||
                    (asVO.usedPercentage != null && asVO.usedPercentage != '') ||
                    (asVO.usedAmount != null && asVO.usedAmount != '') ||
                    (asVO.programCode != null && asVO.programCode != '') ||
                    (asVO.programType != null && asVO.programType != '') ||
                    (asVO.supplier != null && asVO.supplier != '') ||
                    (asVO.rcapFlag != null && asVO.rcapFlag != '') ||
                    (asVO.marketingDescription != null && asVO.marketingDescription != '')
                );

            if (hasSubsidy) {
                aVO.assetSubsidies.assetSubsidyInfo.add(asVO);
            }
            //aVO.assetSubsidies.assetSubsidyInfo.add(asVO);
            result.Assets.assetInfo.add(aVO);           
        }
        
        for (Account acct: rpList){
            CS_SF2CS_WSDL.relatedPartyInfo rpVO = new CS_SF2CS_WSDL.relatedPartyInfo();
            rpVO = populateRelatedParty(acct);
            result.relatedParties.relatedPartyInfo.add(rpVO);
        }        
        
        if (oca.Id != null){
                  if (!(oca.Account__r.Customer_Classification__c == 'INDIVIDUAL' || oca.Account__r.Customer_Classification__c == 'Sole Proprietor' || oca.Account__r.Customer_Classification__c == 'Sole Trader')){
            if(ownerList.size() > 0){
                system.debug ('entering transaction related party section for OCA');
                for (Online_Credit_Application_Owner__c o: ownerList){
                    CS_SF2CS_WSDL.relatedPartyInfo rpVO = new CS_SF2CS_WSDL.relatedPartyInfo();
                    rpVO = populateRelatedPartyFromOwner (o);
                    result.relatedParties.relatedPartyInfo.add(rpVO);
                }
            }
        }
       }
        return result;
    }
    
    public static CS_SF2CS_WSDL.parties buildPartyPayload (Opportunity opp, Online_Credit_Application__c oca, list<Online_Credit_Application_Owner__c> ownerList){
        CS_SF2CS_WSDL.parties result = new CS_SF2CS_WSDL.parties();
        result.partyInfo = new list<CS_SF2CS_WSDL.partyInfo>();
        list<Contact> contactList = new list<Contact>();
        list<Account> createPartyList = new list<Account>();
        createPartyList = getCreatePartyList (opp);
      //  system.debug('Account'+createPartyList);
        boolean isSoleTrader = false;
        for (Account a: createPartyList){
            CS_SF2CS_WSDL.partyInfo aVO = new CS_SF2CS_WSDL.partyInfo();
            aVO = populatePartyInfo(a,opp);
            if (ownerList.size()>0){
                aVO.dateofBirth = ownerList[0].Date_of_Birth__c;
            }
            //aVO.dateofBirth = oca.Owner_1_Date_of_Birth__c;
            aVO.contacts = new CS_SF2CS_WSDL.contacts();
            aVO.contacts.contactInfo = new list<CS_SF2CS_WSDL.contactInfo>();
            //populate OCA sections
            if (oca.Id != null){
                String countryName = GC_OCA_Utils.getLanguageLocale(oca.OCA_Locale__c);
                aVO.primaryTaxId = oca.Federal_Tax_ID_Number__c; 
                aVO.acNumber = oca.ACN__c;
                //Added as part of User Story#79860
                aVO.secondaryTaxId = countryName == 'AU' && GC_OCA_Utils.isThisOCAOfDualType(oca.RecordTypeId) ? oca.ACN__c : oca.Registration_Number__c;
                aVO.stateOfIncorpotation = oca.Incorporation_State__c;
                
                aVO.totalRevenues = oca.Total_Revenues_Turnover__c;
                
                if(countryName == 'US' && (GC_OCA_Utils.isThisOCAOfDualType(oca.RecordTypeId) || GC_OCA_Utils.isThisOCAOfRetailType(oca.RecordTypeId))){
                    aVO.grossAnnualRevenue = String.valueOf(oca.Gross_Annual_Revenue__c);
                    aVO.industry = oca.Retail_Account__r.OCA_Industry__c;
                    aVO.doingBusinessAs = oca.Retail_Account__r.Cust_DBA__c;
                    aVO.numberOfEmployees = oca.Dual_Number_of_Employees__c;
                    aVO.Idverify = oca.ID_Check_Complete__c;
                    aVO.sosstatus = oca.SoS_Status__c;
                    if((oca.SoS_Status__c == 'ACTIVE' || oca.SoS_Status__c == 'INACTIVE') && oca.ID_Check_Complete__c == 'Yes' && oca.Business_Legal_Name__c != null && oca.Business_Legal_Name__c != ''){
                    aVO.verifiedLegalName = oca.Business_Legal_Name__c;
                    }
                    aVO.ocaname = oca.Name;
                    aVO.countyname = oca.Retail_Account__r.County__c;
                    aVO.countycode = oca.Retail_Account__r.County_Code__c;
                    aVO.cicsubcode = oca.Retail_Account__r.Sub_CIC_Code__c;
                    aVO.uniqueIdentifier = oca.Retail_DF_Unique_Identifier__c;
                    aVO.DoddFrankCompletionDate = String.valueOf(oca.Retail_Account__r.Last_Dodd_Frank_Collected_Date__c);
                    aVO.annualRevenueLastModifiedDate = String.valueOf(oca.Retail_Account__r.Last_Annual_Revenue_Amount_Collected_Dat__c);
                    aVO.modifiedBy = oca.LastModifiedBy.Name;
                    aVO.flagForDualApplication = String.valueOf(GC_OCA_Utils.isThisOCAOfDualType(oca.RecordTypeId));
                }
                if (oca.Prior_Bankruptcy__c == 'Yes'){
                    aVO.priorBankruptcy = '1';
                }else{
                    aVO.priorBankruptcy = '0';
                }
                
                if (oca.Sales_Tax_Exempt__c == true){
                    aVO.customerTaxExmpt = 'Yes';
                }else{
                    aVO.customerTaxExmpt = 'No';
                }
                CS_SF2CS_WSDL.contactInfo cVOPrime = new CS_SF2CS_WSDL.contactInfo();
                cVOPrime.addresses = new CS_SF2CS_WSDL.addresses();
                cVOPrime.addresses.addressInfo = new list<CS_SF2CS_WSDL.addressInfo>();
               // system.debug('business contact = ' + oca.Business_Contact__r.FirstName + ' ' + oca.Business_Contact__r.LastName);
                cVOPrime.FirstName = oca.Business_Contact__r.FirstName;
                cVOPrime.LastName = oca.Business_Contact__r.LastName;
                cVOPrime.secondLastName = oca.Business_Contact__r.Second_Last_Name__c;
                //cVOPrime.contactType;
                cVOPrime.isPrimary = '1';
                //if(oca.Business_Contact__r.MobilePhone != '' && oca.Business_Contact__r.MobilePhone != null){
                cVOPrime.mobilePhone = oca.Business_Contact__r.MobilePhone;
                //}else{
                cVOPrime.Phone = oca.Business_Contact__r.Phone;
                //}                
                cVOPrime.Email = oca.Business_Contact__r.Email;
                cVOPrime.Fax = oca.Business_Contact__r.Fax;
                cVOPrime.middleName = oca.Business_Contact__r.Middle_Name__c;
                //aVO.middleName = oca.Business_Contact__r.Middle_Name__c;
                aVO.contacts.contactInfo.add(cVOPrime);
                if ((a.Customer_Classification__c == 'INDIVIDUAL' || a.Customer_Classification__c == 'Sole Proprietor' || a.Customer_Classification__c == 'Sole Trader') && oca.Are_you_oca_owner__c == true){
                    system.debug('Sole trader scenario');
                    isSoleTrader = true;
                    aVO.SSN = ownerList[0].Social_Security_Number__c;
                    aVO.FirstName = ownerList[0].Contact__r.FirstName;
                    aVO.LastName = ownerList[0].Contact__r.LastName;
                    aVO.secondLastName = ownerList[0].Contact__r.Second_Last_Name__c;
                    aVO.indivAnnualIncome = ownerList[0].Annual_Income__c;
                    aVO.dateOfBirth = ownerList[0].Date_of_Birth__c;
                    aVO.driverLicenseNum = ownerList[0].Drivers_Licence_Number__c;
                    if (ownerList[0].Drivers_License_Country__c != null){
                        aVO.driverLicenseState = ownerList[0].Drivers_License_Country__c + ownerList[0].Drivers_License_State__c;
                    }else{
                        aVO.driverLicenseState = ownerList[0].Drivers_License_State__c;
                    }
                    if (ownerList[0].contact__c != null ){
                        aVO.middleName = ownerList[0].contact__r.Middle_Name__c;
                    }
                    aVO.indivNetWorth = ownerList[0].Net_Worth__c;
                    aVO.yearsAsOwner = ConverterUtil.tostring(ownerList[0].Contact__r.Years_As_Owner__c);
                    aVO.stateOfBirth = ownerList[0].state_of_birth__c;
                    aVO.countryOfBirth = ownerList[0].country_of_birth__c;
                    aVO.gender = ownerList[0].gender__c;
                    aVO.nationality = ownerList[0].nationality__c;
                    //Modified as part of UserStory#56797
                    //aVO.position = ownerList[0].Position_of_Occupation__c;
                    aVO.position = ownerList[0].Title__c;
                     if(ownerList[0].Legal_Name__c != '' && ownerList[0].Legal_Name__c != null && ownerList[0].Document_Verification_Trust_Status__c != null && ownerList[0].Document_Verification_Trust_Status__c != '' && ownerList[0].Document_Verification_Trust_Status__c == 'Y'){
                    aVO.verifiedLegalName = ownerList[0].Legal_Name__c;
                    }

                    aVO.Idverify = ownerList[0].ID_Check_Complete__c;
                    
                    if(ownerList[0].signed_agreements__r != null && ownerList[0].signed_agreements__r.size() > 0 ){
                        aVO.dateCreditAppSigned = string.valueof(date.valueof(ownerList[0].signed_agreements__r[0].createddate));
                    }else{
                        aVO.dateCreditAppSigned = string.valueof(System.today()); //sag[0].createddate;
                }
                    
                    if(ownerList[0].contact__c != oca.Business_Contact__c && ownerList[0].contact__c != null){
                        CS_SF2CS_WSDL.contactInfo cVO = new CS_SF2CS_WSDL.contactInfo();
                        cVO.FirstName = ownerList[0].Contact__r.FirstName;
                        cVO.LastName = ownerList[0].Contact__r.LastName;
                        cVO.secondLastName = ownerList[0].Contact__r.Second_Last_Name__c;
                        //if (ownerList[0].Is_this_a_mobile_phone__c == 'Yes'){
                        cVO.mobilePhone = ownerList[0].Contact__r.mobilePhone;
                        //}else{
                        cVO.Phone = ownerList[0].Contact__r.Phone;
                        //}                        
                        cVO.Email = ownerList[0].Contact__r.email;
                        cVO.Fax = ownerList[0].Contact__r.Fax;
                        aVO.contacts.contactInfo.add(cVO);                        
                    }
                    Online_Credit_Application_Owner__c owner = ownerList.remove(0);
                }
            }
            string primaryContactId = '';
            if(oca.Id != null && oca.Business_Contact__c != null){
                primaryContactId = oca.Business_Contact__c;
            } 
            contactList = getContactList(createPartyList, primaryContactId);
            for (Contact c: contactList){
                if (c.AccountId == a.Id){
                    CS_SF2CS_WSDL.contactInfo cVO = new CS_SF2CS_WSDL.contactInfo();
                    cVO = populateContact(c);
                    aVO.contacts.contactInfo.add(cVO);
                }
            }           
            boolean sameAddressFlag = true;
            if (a.ShippingStreet != a.BillingStreet || a.ShippingCity != a.BillingCity 
                || a.ShippingState != a.BillingState || a.ShippingCountry != a.BillingCountry
                || a.ShippingPostalCode != a.BillingPostalCode){
                    sameAddressFlag = false;
                }
            aVO.addresses = new CS_SF2CS_WSDL.addresses();
            aVO.addresses.addressInfo = new list<CS_SF2CS_WSDL.addressInfo>();
            addressWrapper accountBilling = new addressWrapper();
            accountBilling.addressName = 'Bill To 1';
            accountBilling.addressLine1 = a.BillingStreet;
            accountBilling.city = a.BillingCity;
            accountBilling.state = a.BillingState;
            accountBilling.postalcode = a.BillingPostalCode;
            accountBilling.country = a.Billing_Country_OCA__c;
            // added null check US: 85794
            accountBilling.phone = String.isNotBlank(oca.Business_Phone__c) ? oca.Business_Phone__c.replaceAll('[^0-9]', '') : '';
           // accountBilling.county = oca.Account__r.County_Code__c;

            if (accountBilling.country == 'FR'){
                accountBilling.state = 'FRILE';
            }
            accountBilling.addressType = 'BILL_TO';
            CS_SF2CS_WSDL.addressInfo billingAddVO = populateAddress(accountBilling);
            aVO.addresses.addressInfo.add(billingAddVO);
            if (!sameAddressFlag){
                accountBilling.addressName = 'Ship To 2';
                accountBilling.addressType = 'SHIP_TO';
                billingAddVO = populateAddress(accountBilling);
                aVO.addresses.addressInfo.add(billingAddVO);
            }            
            
            if (a.ShippingStreet != null){
                addressWrapper accountShipping = new addressWrapper();
                accountShipping.addressName = 'Install At 1';
                accountShipping.addressLine1 = a.ShippingStreet;
                accountShipping.city = a.ShippingCity;
                accountShipping.state = a.ShippingState;
                accountShipping.postalCode = a.ShippingPostalCode;
                accountShipping.country = a.ShippingCountry;
                accountShipping.county = oca.Retail_Account__r.County_Code__c;
                if (accountBilling.country ==  'FR'){
                    accountShipping.country = 'FR';
                    accountShipping.state = 'FRILE';
                }
                accountShipping.addressType = 'INSTALL_AT';
                CS_SF2CS_WSDL.addressInfo shippingAddVO = populateAddress(accountShipping);                
                aVO.addresses.addressInfo.add(shippingAddVO);
                accountShipping.addressType = 'SHIP_TO';
                accountShipping.addressName = 'Docs';
                shippingAddVO = populateAddress(accountShipping);                
                aVO.addresses.addressInfo.add(shippingAddVO);
            }
            result.partyInfo.add(aVO);
        }
        
        //start populating OCA Object to partyInfo
        if (ownerList.size() > 0 ){
            system.debug('entering OCA Owner Party creation');
            for (Online_Credit_Application_Owner__c o: ownerList){
                CS_SF2CS_WSDL.partyInfo ocaVO = new CS_SF2CS_WSDL.partyInfo();
                ocaVO = populatePartyInfoFromOwner(o);
                result.partyInfo.add(ocaVO);
            }
        }
        return result;
    }
    
    public static void createErrorCase (Account acct, Opportunity Opp, Online_Credit_Application__c oca, string errorMessage){
        if (oca != null){
            string errorClause = '';
            //for cat card error case
            if (oca != null && isThisCatCardRecord(oca.recordTypeID)){
                errorClause = acct.Account_Country__c + '_CA_CS_Error_Case_Creation';
                system.debug(errorClause + '= _CA_CS_Error_Case_Creation:::');
            }else{
                errorClause = acct.Account_Country__c + '_CS_Error_Case_Creation';
                system.debug(errorClause + '= _CS_Error_Case_Creation:::');
            } 
            
            //errorClause = acct.Account_Country__c + '_CS_Error_Case_Creation';
            list<CS_Error_Case_Creation__mdt> errorCase = [select Case_Queue__c, Case_Type__c,Country__c from CS_Error_Case_Creation__mdt where DeveloperName =:errorClause and Country__c =:  acct.account_country__c with user_mode ];
            system.debug('error case mdt = ' + errorCase);
            if (errorCase.size() > 0){
                GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(System.AccessLevel.USER_MODE);
                list<Group> queue = [select id from Group where name =: errorCase[0].Case_Queue__c and type = 'Queue' WITH SYSTEM_MODE];
                Case newCase = new Case();
                recordtype caseRT = [select Id from RecordType where DeveloperName = 'Origination' WITH SYSTEM_MODE];
                if(oca != null){
                    newCase.OCA_Number__c = oca.Id;
                    newCase.OCA_Contact_Name__c = oca.Business_Contact__c;
                }
                newCase.AccountId = acct.Id;
                newCase.Country__c = acct.account_country__c;
                if(opp != null)
                {
                    newCase.Opportunity__c = Opp.Id;
                }
                newCase.RecordtypeId = caseRT.Id;
                newCase.Type = errorCase[0].Case_Type__c;
                if (queue.size()>0){
                    newCase.OwnerId = queue[0].Id;
                }                   
                newCase.OCA_Error_Message__c = errorMessage;
               // system.debug('case = ' + newCase);
                //insert newCase;
                try{
                    ssv.doInsert(newCase);
                 //  insert newCase;
                } catch(Exception e){
                    system.debug(e.getMessage());
                }
                String subArea;
                system.debug('Sending email:::');
                System.debug('<<<< Select statement= select Id,email from Group where  Type = \'Queue\' AND NAME =' + errorCase[0].Case_Queue__c);
                string emailId = [select Id,email from Group where  Type = 'Queue' AND NAME =:  errorCase[0].Case_Queue__c].email;
                
                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                String[] toAddresses = new String[] {emailId};
                    mail.setToAddresses(toAddresses);
                mail.setSubject('OCA Submittal Error case in the queue');
                string body = 'OCA Submittal Error case in the queue <br/>' +
                    'Case Details: <br/>' +
                    'Case Type: ' + errorCase[0].Case_Type__c + '<br/>' +
                    //'Case Sub Type: ' + ((string.isEmpty(subArea)) ? '' : subArea) + '<br/>' +
                    'Subject: '  + '<br/><br/>' +
                    'Error Message: ' + errorMessage;
                mail.setHtmlBody(body);
                if(!Test.isRunningTest()){
                    Messaging.sendEmail(new Messaging.SingleEmailMessage[] {mail});
                }
            }
        }
    }
    
    public static string processResponse (Account acct, Opportunity Opp, CS_SF2CS_WSDL.buildTransactionResponse_element response){
        string result = system.label.CS_Opp_Update_Success;
        try{
            GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(System.AccessLevel.USER_MODE);
            system.debug('the response is: ' + response);
            list<Account> acctList = new list<Account>();
            if(response.sfdcAccountId != null)
            {
                if (response.csPartyId != '' && response.csPartyId != null){
                    CS_SF2CS_Create.QueryUtility qr = new CS_SF2CS_Create.QueryUtility();
                    Account a = new Account();
                    a.Id = response.sfdcAccountId;   
                    if(a.CS_CustomerNo__c == '' || a.CS_CustomerNo__c == null){          
                    a.CS_CustomerNo__c = response.csPartyId;
                    }
                    acctList.add(a);
                    List<Database.SaveResult>  results = qr.updateAccount(acctList);
                    if(!results.get(0).isSuccess())
                    {
                        Database.Error error = results.get(0).getErrors().get(0);
                        return error.getMessage();
                    }
                }
            }
            if(response.relParties != null && response.relParties.relPartyInfo != null && response.relParties.relPartyInfo.size()>0){
                list<Online_Credit_Application_Owner__c> olist = new list<Online_Credit_Application_Owner__c>();               
                for (CS_SF2CS_WSDL.relPartyInfo p: response.relParties.relPartyInfo){
                    id relId = p.sfdcAccountId;
                    system.debug('related id  = '+ relId);
                    //if (relId != null && relId != ''){
                    if (relId !=null && relId.getSobjectType().getDescribe().getName() == 'Online_Credit_Application_Owner__c'){
                        Online_Credit_Application_Owner__c o = new Online_Credit_Application_Owner__c();
                        o.Id = relId; 
                        if (p.csPartyId != '' && p.csPartyId != null){
                            o.CS_Party_ID__c = p.csPartyId;
                        }
                        system.debug ('owner'+o);
                        olist.add(o);
                        
                    }
                }
                if (oList.size() > 0){
                    try{
                        ssv.doUpdate(oList);
                    }catch(Exception e){
                        return e.getMessage();
                    }
                }
            }
            
            if (response.ResponseStatus.severity == 'ERROR'){
                return 'ERROR: ' + response.ResponseStatus.message;
            }
            if (response.csTrxNumber != '' && response.csTrxNumber != null){
                Opportunity upOpp = new Opportunity();
                upOpp.id = opp.Id;
                upOpp.CS_Transaction_ID__c = response.csTrxNumber;
                upOpp.Origination_System__c = 'Capitalstream';
                upOpp.Transaction_Status__c = response.csTrxStatus;
                system.debug('upOpp:::::::::::::'+upOpp);
                try{
                    ssv.doUpdate(upOpp);
                }catch(Exception e){
                    System.debug(e+'getMessage====>' + e.getMessage() +'At line' + e.getStackTraceString()); 
                    return e.getMessage();
                }
            }
        }catch (exception e){
            System.debug('getMessage====>' + e.getMessage() +'At line' + e.getStackTraceString()); 
            return 'ERROR: ' + e.getMessage();
        }
        return result;
    }
    
    public static Boolean isThisCatCardRecord(Id ocaRecordTypeID){
        ID catRecordTypeId = GC_CA_DomainLayer.getSobjectsRecordtypeId(OCA_OBJECT_NAME,OCA_OBJECT_RECORDTYPE_CATCARD);
        if(catRecordTypeId==ocaRecordTypeID){
            return true;
        } 
        return false;
    }
    
    public static string SFtoCSOppQQ(string oppId, string source, string quoteId){
        oppId = String.escapeSingleQuotes(oppId);
        list<sobject> oppRec = AccessControllUtil.AccessCheck(oppId);
        if (oppRec.size() == 0){
            throw new AuraHandledException('Access denied'); 
        }
        
        /*
    //super trump object cannot be accessed with user mode  
    list<sobject> quoteRec = AccessControllUtil.AccessCheck(quoteId);
        if (quoteRec.size() == 0){
            throw new AuraHandledException('Access denied'); 
        }*/
        list<Online_Credit_Application_Owner__c> ownerList = new list<Online_Credit_Application_Owner__c>();
        Online_Credit_Application__c oca = new Online_Credit_Application__c();
        Opportunity opp = new Opportunity();
        Account acct = new Account();
        CS_SF2CS_WSDL.parties requestParties = new CS_SF2CS_WSDL.parties();
        CS_SF2CS_WSDL.transactionData requestTrans = new CS_SF2CS_WSDL.transactionData();
        try {
            opp = getOpp(oppId);
            requestParties = buildPartyPayload(opp, oca, ownerList);
            requestTrans = buildTransPayload(opp, oca, ownerList, quoteId);
            list<CS_Setting__mdt> csEnvList = [select value__c from CS_Setting__mdt where DeveloperName = 'CS_Instance' with user_mode];
            string csEnv = '';
            if (csEnvList.size()>0){
                csEnv = csEnvList[0].value__c;
            }else{
                csEnv = 'OPPREF';
            }
            csService.timeout_x = 120000;
            responseElement = csService.buildTransaction(source, oppId, csEnv, requestParties, requestTrans);
            system.debug('the response is: ' + responseElement);
            string result = processResponse(acct, opp, responseElement);
            system.debug ('Final result is = ' + result);
            return result;
        }catch (exception e){
            system.debug('Capital Stream Error at '+e.getMessage()+' at line '+e.getStackTraceString());
            return e.getMessage();
        }
    }
    
    public static string SFtoCSOpp(string oppId, string source, string quoteId){
        reqId = String.escapeSingleQuotes(oppId);
        list<sobject> oppRec = AccessControllUtil.AccessCheck(reqId);
        if (oppRec.size() == 0){
            throw new AuraHandledException('Access denied'); 
        }
        Online_Credit_Application__c oca = new Online_Credit_Application__c();
        Opportunity opp = new Opportunity();
        CS_SF2CS_Create.QueryUtility qr = new CS_SF2CS_Create.QueryUtility();
        if(!GP_Utility.isCustomerPortalUser())
        {
            opp = getOpp(oppId);
        }
        else{
            opp = qr.getOppwithoutShare(oppId);
        }
       // system.debug( 'Opportunity ID = ' + opp);
        Account acct = [select id, CS_CustomerNo__c, Account_Country__c,Billing_Country_OCA__c from Account where Id =: opp.AccountId with SYSTEM_MODE];//should not be in USER_MODE as OCA should able to access other accounts.
      //  system.debug('acct+++++' + acct);
        list<Online_Credit_Application__c> ocaList = new list<Online_Credit_Application__c>();
        list<Online_Credit_Application_Owner__c> ownerList = new list<Online_Credit_Application_Owner__c>();
        ocaList = getOCA (opp.Id);
      //  system.debug('oca list = ' + ocaList);
        //added this check to prevent callout from catCard
        if (!ocalist.isEmpty()) {
            if (isThisCatCardRecord(ocaList[0].recordTypeID)){
                return '' ;
            }
        }
        if (ocaList.size()>0){
            oca = ocaList[0];
        }
        if (oca.id != null){
            ownerList = getOcaOwners(oca.id);
            String ocaRecordTypeName = Schema.SObjectType.Online_Credit_Application__c.getRecordTypeInfosById().get(oca.RecordTypeId).getName();
            String countryName = GC_OCA_Utils.getLanguageLocale(oca.OCA_Locale__c);
            //system.debug('countryname @@@' +countryName);
            //system.debug('ocaRecordTypeName @@@' +ocaRecordTypeName);
            List<GC_OCA_Callout_Mapping__mdt> csIntegrationConfigs = [select DeveloperName,
                                                                      (Select Code__c,Record_Type__c, User_Attributes__c,Value__c,GC_OCA_Callout_Mapping__r.CallOut__c,GC_OCA_Callout_Mapping__r.Country_Name__c 
                                                                       from GC_CA_OCA_Callout_Dynamic_Values__r where Record_Type__c =: ocaRecordTypeName) 
                                                                      from GC_OCA_Callout_Mapping__mdt where Inactive__c = false AND Country_Name__c =: countryName and CallOut__c = 'CS' with USER_MODE]; //Added inactive field by navaneeth for configuring metadata 64482
                                                                        //System.debug('csIntegrationConfigs is' + csIntegrationConfigs);          
            if(!csIntegrationConfigs.isEmpty()){
                for(GC_CA_OCA_Callout_Dynamic_Value__mdt csValue : csIntegrationConfigs[0].GC_CA_OCA_Callout_Dynamic_Values__r){
                    if(csValue.Value__c == 'integrateParty')
                        integrateParty = Integer.valueOf(csValue.Code__c);
                    if(csValue.Value__c == 'createPartyRelations')
                        createPartyRelations = Integer.valueOf(csValue.Code__c);
                    if(csValue.Value__c == 'createTransaction')
                        createTransaction = Integer.valueOf(csValue.Code__c);
                }
                //system.debug('opp shop order id = ' + opp.SHOP_Order_Number__c);
                // Modified the Condition  by harshdeep so that Retail Countries CS Call Should work properly US: 85794
                if(GC_OCA_Utils.isThisOCAOfRetailType(oca.RecordTypeId)){
                    //system.debug('coming here as retail record type');
                     if(String.isNotBlank(opp.SHOP_Order_Number__c) && countryName == 'US') {
                     //system.debug('it is 1');
                    createTransaction = 1;
                 }
                 else if(countryName != 'US')
                 {
                integrateParty = 0;
                createPartyRelations = 1;
                createTransaction = 1;
                 }
                }
                // else{
                //         system.debug('coming here because record type is not retail');
                //     createTransaction = 0;
                // }
                
            }
            else{
                 //system.debug('in else');
                integrateParty = 0;
                createPartyRelations = 1;
                createTransaction = 1;
            }
            // system.debug('integrateParty = ' + integrateParty);
            // system.debug('createPartyRelations = ' + createPartyRelations);
            // system.debug('createTransaction = ' + createTransaction);
        }
        //system.debug('oca id = ' + oca.Id);
        try {   
            CS_SF2CS_WSDL.parties requestParties = new CS_SF2CS_WSDL.parties();
            CS_SF2CS_WSDL.transactionData requestTrans = new CS_SF2CS_WSDL.transactionData();
            requestParties = buildPartyPayload(opp, oca, ownerList);
             if (oca.id != null){
                ownerList = getOcaOwners(oca.id);
            }
            requestTrans = buildTransPayload(opp, oca, ownerList, quoteId);
            // system.debug('request party = ' + requestParties);
            // system.debug('request trans = ' + requestTrans);
            list<CS_Setting__mdt> csEnvList = [select value__c from CS_Setting__mdt where DeveloperName = 'CS_Instance' with USER_MODE];
            string csEnv = '';
            if (csEnvList.size()>0){
                csEnv = csEnvList[0].value__c;
            }else{
                csEnv = 'OPPREF';
            }
            csService.timeout_x = 120000;
            responseElement = csService.buildTransaction(source, oppId, csEnv, requestParties, requestTrans);
           // system.debug('the response is: ' + responseElement);
            string result = processResponse(acct, opp, responseElement);
            //system.debug ('Final result is = ' + result);
           // system.debug('quoteId = ' + quoteId);
          // system.debug('OCA = ' + oca);
            if (result.startswith('ERROR') && (quoteId == '' || quoteId == null)){
                //system.debug('entering case creation');
                createErrorCase(acct, Opp, oca, result);
            }
            return result;
            
        }catch (exception e){
            if (quoteId == '' || quoteId == null){
                createErrorCase(acct, Opp, oca, e.getMessage());
            }       
            system.debug('Capital Stream Error at '+e.getMessage()+' at line '+e.getStackTraceString());
            return e.getMessage();
        }
    }
    
    private without sharing class QueryUtility {
        private QueryUtility(){}
        //Since the IST__SuperTRUMP_Pricing_Quote Object is in the managed package, we are querying without sharing

        private list<IST__SuperTRUMP_Pricing_Quote__c> getQuotewithopp(string oppId){
            list<IST__SuperTRUMP_Pricing_Quote__c> result = new list<IST__SuperTRUMP_Pricing_Quote__c>();
            try{
                result = [select id, IST__FinanceType__c, IST__Term__c,Opportunity__c from IST__SuperTRUMP_Pricing_Quote__c where Opportunity__c =: oppId with system_mode   limit 1];
            }catch (Exception e){
                system.debug(e.getMessage());
            }
            return result;
        }

        private list<IST__SuperTRUMP_Pricing_Quote__c> getQuote(string quoteId){
            list<IST__SuperTRUMP_Pricing_Quote__c> result = new list<IST__SuperTRUMP_Pricing_Quote__c>();
            try{
                result = [select id, IST__FinanceType__c, IST__Term__c from IST__SuperTRUMP_Pricing_Quote__c where id =: quoteId with system_mode   limit 1];
            }catch (Exception e){
                system.debug(e.getMessage());
            }
            return result;
        } 
        
        //PRODUCT Object is private, we are using SOQL without sharing 
        private list<OpportunityLineItem> getOppProdList (Opportunity opp){
            list<OpportunityLineItem> result = new list<OpportunityLineItem>();
            try{
                result = [select Id, OpportunityId, Product2.Name, Product2.VMT_Asset_Id__c, Product2.Family, Product2.Manufacturer__c, Product2.Product_Division__c, Quantity, UnitPrice, Equipment_Status__c, Opportunity.SHOP_Order_Number__c,
                          Merchandise_Program1__r.VarianceAmount__c, Merchandise_Program1__r.VariancePercent__c, Merchandise_Program1__r.GCS_Program_Code__c, Used_or_New__c, Opportunity.Account.ShippingState
                          from OpportunityLineItem where OpportunityId =: opp.Id with system_mode ];
            }catch (Exception e){
                System.debug(e.getMessage());
            }
            
            return result;
        }
        
        //the Dealer does not have access to the existing account records, we are inserting in without sharing
        private  List<Database.SaveResult>  updateAccount (List<Account> acc){
            List<Database.SaveResult> result = new List<Database.SaveResult>();
            try{
                GC_CVA_Utilities.SecureSave ssvSys = new GC_CVA_Utilities.SecureSave(System.AccessLevel.SYSTEM_MODE); 
                result= ssvSys.doUpdate(acc);
            }catch(Exception e){
                system.debug(e.getMessage());
            }
            return result;
        }
        
        //In OCA Customer cannot access dealer details i.e. SupplierNumber, code, and Name. So the below query is in without sharing
        private Opportunity getOppwithoutShare(string oppId){
            Opportunity result = new Opportunity();
            try{
                result = [select Id,LeadSource, AccountId, Account.Source__c, Dealer__r.Supplier_Number__c, Dealer__r.Dealer_code_short__c,Dealer__r.Dealer_Code_del__c, Term_in_Months__c, CurrencyIsoCode, Account.Billing_Country_OCA__c,
                          Account.Industry, Account.Registry_Id__c, Account.BillingAddress, Account.BillingStreet, Account.BillingCity, Account.Customer_Contact_Name__c, Account.Name,SHOP_Order_Number__c,
                          Account.CS_CustomerNo__c, Account.Account_Ship_To_Country__c, Account.Account_Country__c, Dealer__r.Dealer_Region__c, Account.Customer_Classification__c, Account.CurrencyISOCode, Account.Cust_DBA__c,Account.CustDBA__c,
                          Origination_System__c, Transaction_Status__c, TA_Finance_Product_Type__c, Account.business_type__c, Account.Cust_Business_Start_Date__c
                          from Opportunity where Id =: oppId with system_mode Limit 1];
            }catch (Exception e){
                System.debug(e.getMessage());
            }
            return result;
        }
    }

    private without sharing class ocainfo {
        private list<Online_Credit_Application__c> getOCA(string oppId){
        list<Online_Credit_Application__c> result = new list<Online_Credit_Application__c>();
        try{
                result  = [select id, Bankruptcy_Description__c,  Credit_Amount__c,Account__r.Customer_Classification__c, Federal_Tax_ID_Number__c, Opportunity__c, Account__c, ACN__c, Registration_Number__c, Incorporation_State__c,Business_Contact__c, Prior_Bankruptcy__c, Sales_Tax_Exempt__c, Status__c, Type_of_Equipment__c,Gross_Annual_Revenue__c,ID_Check_Complete__c,SoS_Status__c,Name,Business_Legal_Name__c,
                           Account__r.Industry,Account__r.County__c,Account__r.County_Code__c,Retail_Account__r.Industry,Retail_Account__r.County__c,Retail_Account__r.County_Code__c,Retail_Account__r.Sub_CIC_Code__c,Retail_Account__r.Cust_DBA__c,Account__r.Cust_DBA__c,Dual_Number_of_Employees__c,Retail_DF_Unique_Identifier__c,OCA_Locale__c,LastModifiedById,Account__r.OCA_Industry__c,Retail_Account__r.OCA_Industry__c,LastModifiedBy.Name,Retail_Account__r.Last_Dodd_Frank_Collected_Date__c, Retail_Account__r.Last_Annual_Revenue_Amount_Collected_Dat__c,
                           Business_Contact__r.FirstName, Business_Contact__r.LastName, Business_Contact__r.Second_Last_Name__c, Business_Contact__r.MailingStreet, Business_Contact__r.MailingCity, Business_Contact__r.MailingState, Business_Contact__r.MailingPostalCode, Business_Contact__r.MailingCountry, Business_Phone__c,
                           Business_Contact__r.email, Business_Contact__r.Phone, Business_Contact__r.MobilePhone, Business_Contact__r.Fax, Business_Contact__r.Middle_Name__c, Total_Revenues_Turnover__c, Are_you_oca_owner__c ,recordTypeID,(select id, createddate from signed_agreements__r)
                           from Online_Credit_Application__c where Opportunity__c =: oppId with system_mode order by createddate desc limit 1];
           
        }catch (Exception e){
            system.debug(e.getMessage());
        }
        return result;
    }

    private list<Online_Credit_Application_Owner__c> getOcaOwnersInner(string ocaId){
        list<Online_Credit_Application_Owner__c> result = new list<Online_Credit_Application_Owner__c>();
        try{
               result = [select of_Ownership__c, Annual_Income__c, Application_Status__c, Date_of_Birth__c, Drivers_Licence_Number__c, Drivers_License_Country__c, Online_Credit_Application__r.Business_Type__c,Document_Verification_Trust_Status__c,Online_Credit_Application__r.OCA_Locale__c,Online_Credit_Application__r.RecordTypeId,
                          Drivers_License_State__c, Net_Worth__c, Signed__c, Social_Security_Number__c, Total_Net_Personal_Assets__c, Total_Net_Personal_Liabilities__c, Online_Credit_Application__r.Account__r.Billing_Country_OCA__c,Contact__r.Account.County_Code__c,Contact__r.Account.Sub_CIC_Code__c,
                          Contact__r.FirstName, Contact__r.LastName, contact__r.Second_Last_Name__c, contact__r.Middle_Name__c, Contact__r.MailingStreet, Contact__r.MailingCity, Contact__r.MailingState, contact__c, CS_Relationship_Type__c, Online_Credit_Application__r.Business_Phone__c,
                          Contact__r.MailingPostalCode, Contact__r.MailingCountry, Contact__r.email, Contact__r.Phone, Contact__r.MobilePhone, Contact__r.Years_As_Owner__c, Contact__r.fax, Last_Name__c, First_Name__c, Middle_Name__c, Is_this_a_mobile_phone__c,
                          Country_of_Birth__c, Gender__c, Nationality__c, State_of_Birth__c, Position_of_Occupation__c, Title__c, Co_Applicant_Type__c,ID_Check_Complete__c,SoS_Status__c,Legal_Name__c, Co_Signer_Type__c, Is_Primary__c, Business_Name__c, (select id, createddate from signed_agreements__r)
                          from Online_Credit_Application_Owner__c where Online_Credit_Application__c =: ocaId  with system_mode order by Is_Primary__c desc];
                        //  system.debug('check result--' + result);
            }
        catch(Exception e){
            system.debug(e.getMessage());
        }
        return result;
    }
    }
}