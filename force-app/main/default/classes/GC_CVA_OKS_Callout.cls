/**
 * class to build a request and make a callout to stage records to OKS and update the staging object in Salesforce with the response
 * 
 * @author Perficient
 * @date 8/31/2023
 */
public with sharing class GC_CVA_OKS_Callout implements Database.AllowsCallouts {
    public static final String OPERATING_UNIT = GC_CVA_Utilities.getSetting('Setting', 'oks_ou', 'GC_CVA_OKS_Callout');
    public static final String XML_PURPOSE = GC_CVA_Utilities.getSetting('Setting', 'oks_xml_purpose', 'GC_CVA_OKS_Callout');
    public static final String TEMPLATE_NAME = GC_CVA_Utilities.getSetting('Setting', 'oks_template_name', 'GC_CVA_OKS_Callout');
    public static final String PERIOD = GC_CVA_Utilities.getSetting('Setting', 'oks_period', 'GC_CVA_OKS_Callout');
    public static final String CURRENCY_CODE = GC_CVA_Utilities.getSetting('Setting', 'oks_currency_code', 'GC_CVA_OKS_Callout');
    public static final String CUSTOMER_ROLE_TYPE = GC_CVA_Utilities.getSetting('Setting', 'oks_customer_role', 'GC_CVA_OKS_Callout');
    public static final String DEALER_ROLE_TYPE = GC_CVA_Utilities.getSetting('Setting', 'oks_dealer_role', 'GC_CVA_OKS_Callout');
    public static final String DEALER_INCENTIVE = GC_CVA_Utilities.getSetting('Setting', 'oks_dealer_incentive', 'GC_CVA_OKS_Callout');
    public static final String EPP_ROLE_TYPE = GC_CVA_Utilities.getSetting('Setting', 'oks_epp_role', 'GC_CVA_OKS_Callout');
    public static final String EPP_ROLE_PARTY = GC_CVA_Utilities.getSetting('Setting', 'oks_epp_party', 'GC_CVA_OKS_Callout');
    public static final String EPP_ROLE_VENDOR = GC_CVA_Utilities.getSetting('Setting', 'oks_epp_vendor', 'GC_CVA_OKS_Callout');
    public static final String DS_ROLE_TYPE = GC_CVA_Utilities.getSetting('Setting', 'oks_ds_role', 'GC_CVA_OKS_Callout');
    public static final String DS_ROLE_PARTY = GC_CVA_Utilities.getSetting('Setting', 'oks_ds_party', 'GC_CVA_OKS_Callout');
    public static final String DS_ROLE_VENDOR = GC_CVA_Utilities.getSetting('Setting', 'oks_ds_vendor', 'GC_CVA_OKS_Callout');
    public static final String CATFI_ROLE_TYPE = GC_CVA_Utilities.getSetting('Setting', 'oks_catfi_role', 'GC_CVA_OKS_Callout');
    public static final String CATFI_ROLE_PARTY = GC_CVA_Utilities.getSetting('Setting', 'oks_catfi_party', 'GC_CVA_OKS_Callout');
    public static final String CATFI_ROLE_VENDOR = GC_CVA_Utilities.getSetting('Setting', 'oks_catfi_vendor', 'GC_CVA_OKS_Callout');
    public static final String FMP_ROLE_TYPE = GC_CVA_Utilities.getSetting('Setting', 'oks_fmp_role', 'GC_CVA_OKS_Callout');
    public static final String FMP_ROLE_PARTY = GC_CVA_Utilities.getSetting('Setting', 'oks_fmp_party', 'GC_CVA_OKS_Callout');
    public static final String EBS_INSTANCE = GC_CVA_Utilities.getSetting('Setting', 'oks_ebs_instance', 'GC_CVA_OKS_Callout');
    
    @AuraEnabled
    public static void doOksCallout(Id stagingId) {
        try {
            //Access check here
            List<SObject> accCheck = new List<SObject>();
			accCheck = AccessControllUtil.AccessCheck(stagingId);
            if(accCheck.size() > 0) {
                oksRequest req = generateRequest(accCheck[0].Id);
                oksResponse resp = sendRequest(req);
                if(resp != null) {
                    updateEbsStagingObj(accCheck[0].Id, resp);
                } else {
                    System.debug('Error: response was null');
                }
            } else {
                throw new AuraHandledException('Error accessing staging object.');
            }
        } catch(Exception e) {
            System.debug(e.getMessage());
            throw new AuraHandledException(e.getMessage());
        }
    }

    private static oksRequest generateRequest(Id stagingId) {
        //Query is in user mode
        CVA_EBS_Staging__c stagingObj = [
            SELECT Id, Serial_Number__c, Model__c, CVA_Cost_Id__c, CVA_Price_Id__c, Effective_Date__c, Term__c, Start_Date__c, CS_Customer_Number__c,
                    Contract_Type__c, Sales_Channel__c, Bill_To_Location_ID__c, Ship_To_Location_ID__c, Install_At_Location_ID__c, Registry_ID__c, Machine_Connectivity__c,
                    Dealer_Discount__c, Dealer_Program_Code__c, CFSC_Program_Code__C, FPD_Discount__c, Merchandising__c, NACD_Program_Code__c, CVA_Source__c,
                    CVA_Starting_Hours__c, Equipment_Configuration__c, Customer_Price_Adjustment__c, Customer_Price_Adjustment_Reason__c, Revenue_Adjustment__c,
                    Revenue_Adjustment_Reason__c, Internal_Adjustment__c, Internal_Adjustment_Reason__c, Sales_Tax_Adjustment__c, Sales_Tax_Adjustment_Reason__c,
                    CVA_State_Tax__c, Filter_Discount_Code__c, CVA_County_Tax__c, CVA_City_Tax__c, CVA_District_Tax__c, Opportunity_Name__r.Dealer__r.Supplier_Number__c, Opportunity_Name__r.Id,
                    Opportunity_Name__r.CVA_Reference_Number_Auto__c, Opportunity_Name__r.Renewal__c, Opportunity_Name__r.Renewal_Batch_Status__c, Customer_Cost__c, Dealer_Supplier_Number__c
            FROM CVA_EBS_Staging__c 
            WHERE Id = :String.escapeSingleQuotes(stagingId)
            WITH USER_MODE
            LIMIT 1
        ];

        oksRequest req = new oksRequest();

        req.operatingUnit = OPERATING_UNIT;
        string trxId = String.valueOf(System.currentTimeMillis());
        req.transactionId = trxId.substring(trxId.length()-10);
        req.XML_PURPOSE = XML_PURPOSE;

        serviceContract stagingSC = new serviceContract();

        stagingSC.sourceId = stagingObj.Id;
        stagingSC.templateName = TEMPLATE_NAME;
        stagingSC.machineSerialNumber = stagingObj.Serial_Number__c;
        stagingSC.machineModelNumber = stagingObj.Model__c;
        stagingSC.cvaId = stagingObj.CVA_Price_Id__c;
        stagingSC.cvaCostId = stagingObj.CVA_Cost_Id__c;
        stagingSC.effectiveDate = String.valueOf(stagingObj.Effective_Date__c);
        stagingSC.duration = (stagingObj.Opportunity_Name__r.Renewal__c && stagingObj.Opportunity_Name__r.Renewal_Batch_Status__c != null) ? '2' : String.valueOf(stagingObj.Term__c); //if the originating Opportunity is an auto-renewal, always set the duration to 2 years
        stagingSC.period = PERIOD;
        stagingSC.startDate = String.valueOf(stagingObj.Start_Date__c);
        stagingSC.currencyCode = CURRENCY_CODE;
        stagingSC.custAccountNumber = stagingObj.CS_Customer_Number__c;
        stagingSC.contractType = stagingObj.Contract_Type__c;
        stagingSC.salesChannel = stagingObj.Sales_Channel__c;
        stagingSC.billToSiteUseId = stagingObj.Bill_To_Location_ID__c;
        stagingSC.shipToSiteUseId = stagingObj.Ship_To_Location_ID__c;
        stagingSC.installAtSiteUseId = stagingObj.Install_At_Location_ID__c;
        stagingSC.filterDiscountCode = stagingObj.Filter_Discount_Code__c;

        req.serviceContracts = new List<serviceContract>();
        req.serviceContracts.add(stagingSC);
        req.serviceContracts[0].adjustRec = new oksAdjustRec();

        req.serviceContracts[0].adjustRec.contractSource = stagingObj.CVA_Source__c;
        req.serviceContracts[0].adjustRec.dealerIncentiveYN = DEALER_INCENTIVE;
        req.serviceContracts[0].adjustRec.machineConnectivity = stagingObj.Machine_Connectivity__c;
        req.serviceContracts[0].adjustRec.cvaStartingHours = String.valueOf(stagingObj.CVA_Starting_Hours__c);
        req.serviceContracts[0].adjustRec.equipmentConfiguration = stagingObj.Equipment_Configuration__c;
        req.serviceContracts[0].adjustRec.quoteId = stagingObj.Opportunity_Name__r.CVA_Reference_Number_Auto__c;
        req.serviceContracts[0].adjustRec.custPriceAdjAmt = stagingObj.Customer_Price_Adjustment__c != 0 ? String.valueOf(stagingObj.Customer_Price_Adjustment__c) : null;
        req.serviceContracts[0].adjustRec.custPriceAdjReason = stagingObj.Customer_Price_Adjustment_Reason__c;
        req.serviceContracts[0].adjustRec.revenueAdjAmt = String.valueOf(stagingObj.Revenue_Adjustment__c);
        req.serviceContracts[0].adjustRec.revenueAdjReason = stagingObj.Revenue_Adjustment_Reason__c;
        req.serviceContracts[0].adjustRec.internalAdjAmt = stagingObj.Internal_Adjustment__c != null ? String.valueOf(stagingObj.Internal_Adjustment__c * -1) : null;
        req.serviceContracts[0].adjustRec.internalAdjReason = stagingObj.Internal_Adjustment_Reason__c;
        req.serviceContracts[0].adjustRec.salesTaxAdjAmt = String.valueOf(stagingObj.Sales_Tax_Adjustment__c);
        req.serviceContracts[0].adjustRec.salesTaxAdjReason = stagingObj.Sales_Tax_Adjustment_Reason__c;
        req.serviceContracts[0].adjustRec.stateSalesTax = String.valueOf(stagingObj.CVA_State_Tax__c);
        req.serviceContracts[0].adjustRec.countySalesTax = String.valueOf(stagingObj.CVA_County_Tax__c);
        req.serviceContracts[0].adjustRec.citySalesTax = String.valueOf(stagingObj.CVA_City_Tax__c);
        req.serviceContracts[0].adjustRec.districtSalesTax = String.valueOf(stagingObj.CVA_District_Tax__c);
        
        req.serviceContracts[0].roles = new List<oksRole>();

        oksRole custRole = new oksRole();
        custRole.roleType = CUSTOMER_ROLE_TYPE;
        custRole.roleParty = stagingObj.Registry_ID__c;
        custRole.roleSplitAmt = stagingObj.Customer_Cost__c != 0 ? String.valueOf(stagingObj.Customer_Cost__c) : null;
        req.serviceContracts[0].roles.add(custRole);

        oksRole dealerRole = new oksRole();
        dealerRole.roleType = DEALER_ROLE_TYPE;
        dealerRole.roleVendor = stagingObj.Dealer_Supplier_Number__c;
        dealerRole.roleSplitAmt = stagingObj.Dealer_Discount__c != 0 ? String.valueOf(stagingObj.Dealer_Discount__c) : null;
        dealerRole.programCode = stagingObj.Dealer_Program_Code__c;
        req.serviceContracts[0].roles.add(dealerRole);

        oksRole eppRole = new oksRole();
        eppRole.roleType = EPP_ROLE_TYPE;
        eppRole.roleVendor = EPP_ROLE_VENDOR;
        eppRole.roleParty = EPP_ROLE_PARTY;
        req.serviceContracts[0].roles.add(eppRole);

        oksRole dsRole = new oksRole();
        dsRole.roleType = DS_ROLE_TYPE;
        dsRole.roleParty = DS_ROLE_PARTY;
        dsRole.roleVendor = DS_ROLE_VENDOR;
        req.serviceContracts[0].roles.add(dsRole);

        oksRole catFiRole = new oksRole();
        catFiRole.roleType = CATFI_ROLE_TYPE;
        catFiRole.roleParty = CATFI_ROLE_PARTY;
        catFiRole.roleVendor = CATFI_ROLE_VENDOR;
        catFiRole.roleSplitAmt = stagingObj.FPD_Discount__c != 0 ? String.valueOf(stagingObj.FPD_Discount__c) : null;
        catFiRole.programCode = stagingObj.CFSC_Program_Code__C;
        req.serviceContracts[0].roles.add(catFiRole);

        oksRole fmpRole = new oksRole();
        fmpRole.roleType = FMP_ROLE_TYPE;
        fmpRole.roleParty = FMP_ROLE_PARTY;
        fmpRole.roleSplitAmt = stagingObj.Merchandising__c != 0 ? String.valueOf(stagingObj.Merchandising__c) : null;
        fmpRole.programCode = stagingObj.NACD_Program_Code__c;
        req.serviceContracts[0].roles.add(fmpRole);

        req.ebsInstance = EBS_INSTANCE;

        return req;
    }

    private static oksResponse sendRequest(oksRequest req) {
        oksResponse result = new oksResponse();

        Http http = new Http();
        HttpRequest request = new HttpRequest();
        String timeoutString = GC_CVA_Utilities.getSetting('Setting', 'oks_timeout', 'GC_CVA_OKS_Callout');
		Integer timeoutValue = (timeoutString!=null) ? Integer.valueOf(timeoutString) : 30000;
        String endpoint = GC_CVA_Utilities.getSetting('Setting', 'GC_CVA_OKS_CalloutURL', 'GC_CVA_OKS_Callout');
        request.setMethod('POST');
        request.setBody(JSON.serialize(req));
        request.setTimeout(timeoutValue);
        request.setEndpoint(endpoint);
        System.debug('Request body: ' + JSON.serializePretty(req));
        System.debug('Request: ' + request);
        try{
            HttpResponse response = http.send(request);
            System.debug('got response? ' + JSON.serializePretty(JSON.deserializeUntyped(response.getBody())));
            
            String jsonStr = response.getBody();  

            Integer resStatusCode = response.getStatusCode();
            System.debug(jsonStr);
            if (resStatusCode != 200){
                result.serviceContractResponse[0].statusMessage = response.getStatus();
                result.serviceContractResponse[0].statusCode = 'E';
            }
            if (String.isNotBlank(response.getBody())){
                result = (oksResponse)JSON.deserialize(jsonStr,oksResponse.class);
            }
        }catch (Exception e){
            system.debug('Error:' + e.getMessage());
            result.serviceContractResponse[0].statusMessage = e.getMessage();
            result.serviceContractResponse[0].statusCode = 'E';
            return result;
        }
        return result;
    }

    private static void updateEbsStagingObj(Id stagingId, oksResponse resp) {
        GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave();
        CVA_EBS_Staging__c stagingObj = [SELECT Id, Service_Contract_Number__c, Staging_Status__c, Staging_Message__c FROM CVA_EBS_Staging__c WHERE Id = :String.escapeSingleQuotes(stagingId) WITH USER_MODE LIMIT 1];
        stagingObj.Service_Contract_Number__c = resp.serviceContractResponse[0].serviceContractNumber;
        stagingObj.Staging_Status__c = resp.serviceContractResponse[0].statusCode;
        if(stagingObj.Staging_Status__c =='S')
        stagingObj.Staging_Completion_Time__c = Datetime.now();
        stagingObj.Staging_Message__c = resp.serviceContractResponse[0].statusMessage;
        try{
            List<Database.SaveResult> saveResult = ssv.doUpdate(stagingObj);
        } catch(Exception e) {
            System.debug('Error updating EBS Staging object');
            System.debug(e.getMessage());
        }
    }

    //check if any CVA field is missing	
    @AuraEnabled
    public static Boolean checkMissingRequiredFields(Id stagingId){
        try {
            CVA_EBS_Staging__c staging = [SELECT Id, Machine_Status__c, Model__c, Serial_Number__c, Machine_Connectivity__c, Digital_Service__c, PM_Description__c, Equipment_Configuration__c, 
            Effective_Date__c, Term__c, CVA_Hours__c, Generation__c, Contract_Type__c, CVA_Starting_Hours__c, Validation_Balance__c FROM CVA_EBS_Staging__c WHERE Id =:String.escapeSingleQuotes(stagingId) WITH USER_MODE];

            if(staging.Validation_Balance__c != 0) {
                return true;
            }
            
            if((staging.Machine_Status__c != null && staging.Machine_Status__c != '') &&
               (staging.Model__c != null && staging.Model__c != '') &&
               (staging.Serial_Number__c != null && staging.Serial_Number__c != '') &&
               (staging.Machine_Connectivity__c != null && staging.Machine_Connectivity__c != '') &&
               (staging.Digital_Service__c != null && staging.Digital_Service__c != '') &&
               (staging.PM_Description__c != null && staging.PM_Description__c != '') &&
               (staging.Equipment_Configuration__c != null && staging.Equipment_Configuration__c != '') &&
               (staging.Effective_Date__c != null && !String.isBlank(String.valueOf(staging.CVA_Starting_Hours__c))) &&
               (staging.Term__c != null && !String.isBlank(String.valueOf(staging.Term__c))) &&
               (staging.CVA_Hours__c != null && staging.CVA_Hours__c != '') &&
               (staging.Generation__c != null && staging.Generation__c != '') &&
               (staging.Contract_Type__c != null && staging.Contract_Type__c != '') &&
               (staging.CVA_Starting_Hours__c != null && !String.isBlank(String.valueOf(staging.CVA_Starting_Hours__c)))
            ) {
                return false;
            } else {
                return true;
            }
        } catch (Exception e) {
            System.debug(e.getMessage());
            throw new AuraHandledException(e.getMessage());
        }
    }

	//35550 change start
    @AuraEnabled
    public static void validatePaymentDate(Id stagingId) {
        String missingPaymentDate = System.Label.GC_CVA_Missing_Payment_Date;
        String futurePaymentDate = System.Label.GC_CVA_Future_Payment_Date;
        CVA_EBS_Staging__c staging = new CVA_EBS_Staging__c();
 
        try {
            staging = [SELECT Id, Payment_Received_Date__c, Quote_Name__r.CVA_Equipment_Total_Price__c FROM CVA_EBS_Staging__c WHERE Id = :String.escapeSingleQuotes(stagingId) WITH USER_MODE];
        } catch(Exception e) {
            System.debug(e.getMessage());
            throw new AuraHandledException(e.getMessage());
        }
 
        /*if(staging != null) {
            if(staging.Quote_Name__r.CVA_Equipment_Total_Price__c <= 0 || staging.Quote_Name__r.CVA_Equipment_Total_Price__c == null) {
                System.debug('Total price: ' + staging.Quote_Name__r.CVA_Equipment_Total_Price__c);
            } else {
                if(staging.Payment_Received_Date__c == null) {
                    throw new AuraHandledException(missingPaymentDate);
                } else if(staging.Payment_Received_Date__c > Date.today()) {
                    throw new AuraHandledException(futurePaymentDate);
                }
            }
        }*/
        if (staging != null) {
        Boolean isQuoteMissing = (staging.Quote_Name__r == null);
        Boolean isTotalPriceValid = (staging.Quote_Name__r!=null && staging.Quote_Name__r.CVA_Equipment_Total_Price__c != null && staging.Quote_Name__r.CVA_Equipment_Total_Price__c > 0);
    
        if (isQuoteMissing || isTotalPriceValid) {
            if (staging.Payment_Received_Date__c == null) {
                throw new AuraHandledException(missingPaymentDate);
            } else if (staging.Payment_Received_Date__c > Date.today()) {
                throw new AuraHandledException(futurePaymentDate);
            }
        }
    
}
    }
    //35550 change end
    
    //Checking if deal is staged?
    @AuraEnabled
    public static Boolean checkIfDealIsAlreadyStaged(Id stageId){
        try {
            String contractNumber = [SELECT Id, Service_Contract_Number__c FROM CVA_EBS_Staging__c WHERE Id =:String.escapeSingleQuotes(stageId) WITH USER_MODE].Service_Contract_Number__c;
            if(contractNumber == null) {
                return false;
            } else {
                return true;
            }
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    //Checking if dealer field has been updated since the last time the staging wizard was run. Added for US102932.
    @AuraEnabled
    public static Boolean verifyDealer(Id stagingId){
        try {
            return [SELECT Id, Wizard_Complete__c FROM CVA_EBS_Staging__c WHERE Id =:String.escapeSingleQuotes(stagingId) WITH USER_MODE].Wizard_Complete__c;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    public inherited sharing class oksRequest {
        public String transactionId;
        String ebsId;
        public String operatingUnit;
        public String XML_PURPOSE;
        public List<serviceContract> serviceContracts;
        public String ebsInstance;
    }

    public inherited sharing class oksResponse {
        public String transactionId;
        public String operatingUnit;
        public List<serviceContractResponse> serviceContractResponse;
    }

    public inherited sharing class serviceContractResponse {
        public String sourceId;
        public String serviceContractNumber;
        public String serialNumber;
        public String statusCode;
        public String statusMessage;
    }

    public inherited sharing class serviceContract {
        public String sourceId;
        public String templateName;
        public String machineSerialNumber;
        public String machineModelNumber;
        public String machineManufactureYear;
        public String cvaId;
        public String cvaCostId;
        public String effectiveDate;
        public String duration;
        public String period;
        public String startDate;
        public String endDate;
        public String currencyCode;
        public String custAccountNumber;
        public String contractType;
        public String  salesChannel;
        public String billToSiteUseId;
        public String shipToSiteUseId;
        public String installAtSiteUseId;
        public String filterDiscountCode;
        public List<oksRole> roles;
        public oksAdjustRec adjustRec;
    }

    public inherited sharing class oksRole {
        public String roleType;
        public String roleParty;
        public String roleVendor;
        public String roleSplitAmt;
        public String programCode;
    }

    public inherited sharing class oksAdjustRec {
        public String contractSource;
        public String dsDeferredBilling;
        public String dealerIncentiveYN;
        public String machineConnectivity;
        public String cvaStartingHours;
        public String equipmentConfiguration;
        public String quoteId;
        public String custPriceAdjAmt;
        public String custPriceAdjReason;
        public String revenueAdjAmt;
        public String revenueAdjReason;
        public String internalAdjAmt;
        public String internalAdjReason;
        public String salesTaxAdjAmt;
        public String salesTaxAdjReason;
        public String stateSalesTax;
        public String countySalesTax;
        public String citySalesTax;
        public String districtSalesTax;
    }
}