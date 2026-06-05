public with sharing class GC_MakePaymentController extends GC_WesternUnion {
	
    
    @AuraEnabled
    public static GC_Utility.DetailedResponse deletePayment(String paymentId_del, Id contractId) {
        return GC_WesternUnion.deletePayment(paymentId_del, contractId);
    }

    @AuraEnabled
    public static boolean isInternalUser()//String firstName, String lastName
    {
        return GC_Utility.isInternalPortalUser();
    }

    @AuraEnabled
    public static TA_Country__c getCountrySettings(){
        return GC_Utility.getCountrySettings(); 
    }
    
    @AuraEnabled
    public static GC_Utility.GtmAcctInfo getAccountInfo(Id contractId){
        contractId = String.escapeSingleQuotes(contractId);
        Id acctId = [SELECT Account__c FROM Contract_c__c WHERE id =: contractId WITH USER_MODE].Account__c;
        GC_Utility.GtmAcctInfo result = new GC_Utility.GtmAcctInfo();
        if (acctId != null){
            result = GC_Utility.getAccountInfo(acctId);
        }
        return result;
    }
    
    @AuraEnabled
    public static Contract_c__c getContract(String contractId) { 
        try{
            if(contractId != null){
                contractId = String.escapeSingleQuotes(contractId);
                Contract_c__c contract = [SELECT Name, Last_Payment_Received_Amount__c, Source__c, Last_Payment_Date__c, Contract_AR_Address__c, 
                                                    Total_Contract_Future_Paid__c, Contract_AR_City__c, Contract_AR_State_Province__c, Contract_AR_Zip_Postal_Code__c, 
                                                    Account__r.Name, Account__r.Account_Country__c,Branch__c 
                                            FROM Contract_c__c where Id = :contractId WITH USER_MODE LIMIT 1];
                return contract;
            }
            return null;
        }
        catch(DmlException e){
           throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static List <GC_OpenItemDetailsController.DecimalOpenItem> getOpenItemsHistory(ID contractId) {
        return new List <GC_OpenItemDetailsController.DecimalOpenItem>(); 
    }
    @AuraEnabled
    public static OpenItemsDataWrapper getInitialData(Id contractId, Boolean speedPay, String browserLanguage, String localeCookie) {
        OpenItemsDataWrapper openItemsDataWrapper = new OpenItemsDataWrapper();
        list<sObject> accCheck = AccessControllUtil.AccessCheck(contractId);
        if(accCheck.size() > 0){
            openItemsDataWrapper.payHistoryItemsWrapper = GC_WesternUnion.getPaymentHistory(contractId);
            openItemsDataWrapper.openItemResponse = setupOpenItems(contractId, speedPay, browserLanguage, localeCookie);
        }else {
            System.debug('Access check : Insufficient Access');
        }
        return openItemsDataWrapper;
    }
    //Added by Amit Behere START July 30, 2021
    @AuraEnabled
    public static openDataWithInitPayDetailsWrapper getInitialAllData(Id contractId, Boolean speedPay, String browserLanguage, String localeCookie) {
        try{
            openDataWithInitPayDetailsWrapper  openDataWithInitPayDetailsObj=new openDataWithInitPayDetailsWrapper();
            openDataWithInitPayDetailsObj.openItemsDataObj = getInitialData(contractId, speedPay, browserLanguage, localeCookie);
            openDataWithInitPayDetailsObj.initPayObj = GC_WesternUnion.initSpeedPay(contractId, speedPay);
            
            return openDataWithInitPayDetailsObj;   
        } catch (Exception e) {
           
            throw new AuraHandledException(System.Label.Error_occured_processing_request);
        }
    } 
     public class openDataWithInitPayDetailsWrapper {
        @AuraEnabled public openItemsDataWrapper openItemsDataObj {get;set;}
        @AuraEnabled public GC_WesternUnion.WesternUnionInitPayResponse initPayObj {get;set;}
    }
    //Added by Amit Behere END on July 30, 2021
    
     public class openItemsDataWrapper {
        @AuraEnabled public GC_WesternUnion.PayHistoryItemsWrapper payHistoryItemsWrapper {get;set;} //Made changes for ALM 3157
        @AuraEnabled public List <DecimalOpenItem> openItemResponse {get;set;} //changed private to public
        @AuraEnabled public Decimal quickpaytotalamount {get;set;}
    }
    public class OpenItemResponse {
        @AuraEnabled public Boolean isSuccess { get; set; }
        @AuraEnabled public String message { get; set; }

        @AuraEnabled public CP_IL_PaymentResp.CustomerData customerData {get;set;}
        @AuraEnabled public CP_IL_PaymentResp.PaymentRequest paymentRequest {get;set;}
        //@AuraEnabled public LockboxAddress lockboxAddress {get;set;}
        @AuraEnabled public Decimal lastPaymentAmount {get; set;}
        @AuraEnabled public Date lastPaymentDateReceived {get; set;}
        @AuraEnabled public Integer openItemCount {get; set;}
        @AuraEnabled public String currencyCode {get; set;}
        @AuraEnabled public String QuickpayTotal {get;set;}
        //@AuraEnabled public String overnightAddress {get;set;}
        //@AuraEnabled public String wireAddress {get;set;}
        @AuraEnabled public Decimal quickpayamount {get;set;}

        @AuraEnabled public List<OpenItem> openItemData {get;set;}
    }

    public class LockboxAddress {
        @AuraEnabled public String addressLine1 { get; set; }
        @AuraEnabled public String addressLine2 { get; set; }
        @AuraEnabled public String city { get; set; }
        @AuraEnabled public String state { get; set; }
        @AuraEnabled public String postalCode { get; set; }
        
    }
    public class OpenItem {
        @AuraEnabled public Decimal invoiceAmount {get;set;}
        @AuraEnabled public Date chargeDueDate {get;set;}
        @AuraEnabled public String chargeDescription {get;set;}
        @AuraEnabled public integer openItemNumber {get;set;}
    }

    @AuraEnabled
    public static Decimal quickpayamount{get;set;}
    
    @AuraEnabled
    public static  List <DecimalOpenItem> setupOpenItems(Id contractId, Boolean speedPay, String browserLanguage, String localeCookie) {
        // Verify Access to Contract
        list<sObject> accCheck = AccessControllUtil.AccessCheck(contractId);
        if(accCheck.size() == 0){
            System.debug('Access check : Insufficient Access');
            return null;
        }

        OpenItemResponse openItemResponse = new OpenItemResponse(); 
                
        
        Contract_c__c contract = getContract(contractId);
        String user_locale = GC_Utility.getLocale(browserLanguage, localeCookie);

        if (contract != null && contract.source__c != 'CN_CCFL_OU'){
            GP_CustomerLibEbsCustomerservice.EBS_CustomerServiceExport_EBS_CustomerServiceHttpPort service = new GP_CustomerLibEbsCustomerservice.EBS_CustomerServiceExport_EBS_CustomerServiceHttpPort();
            service.timeout_x = 60000;

            GP_CustomerLibOpenbillables.OpenBillablesRequest request = new GP_CustomerLibOpenbillables.OpenBillablesRequest();
            request.contractNumber = new list < String >{
                    contract.Name
            };

            GP_CustomerLibOpenbillables.OpenBillablesResponse response = service.getOpenBillables(request);
            
            if (response == null || response.OpenBillablesList == null) {
                return null;
            }

            List < GP_CustomerLibOpenbillables.OpenBillablesList > openItems = response.OpenBillablesList;
                                        

            List <DecimalOpenItem> decimalOpenItemsList = new List < DecimalOpenItem > ();
            if (openItems != null) {
                integer listId = 0;
                Decimal quickpayamount = 0;
                
                for (GP_CustomerLibOpenbillables.OpenBillablesList oid : openItems) {                    
                    quickpayamount = quickpayamount+  Decimal.ValueOf(oid.remainingAmount); 
                        
                }
                
                for (GP_CustomerLibOpenbillables.OpenBillablesList oid : openItems) {
                    decimalOpenItemsList.add(new DecimalOpenItem(String.valueOf(listId), oid, quickpayamount));
                    listId++;
                }
            }
                        

            return decimalOpenItemsList;

        }else {
            return null;
        }
    }

    public class DecimalOpenItem {
        @AuraEnabled public string Id {get;set;}
        @AuraEnabled public Long dueDate {get;set;}
        @AuraEnabled public Decimal lineAmount {get;set;}
        @AuraEnabled public Decimal lineTaxAmount {get;set;}
        @AuraEnabled public Decimal totalDueAmount {get;set;}
        @AuraEnabled public String invoiceLineType {get;set;}
        @AuraEnabled public Decimal lineAmountApplied {get;set;}
        @AuraEnabled public Decimal remainingAmount {get;set;}
        @AuraEnabled public String invoiceNumber {get;set;}
    	@AuraEnabled public String invoiceNumbers {get;set;}
        @AuraEnabled public Decimal invoiceAmount {get;set;}
        @AuraEnabled public Decimal quickpayamount {get;set;}



        @TestVisible private DecimalOpenItem(string vListId, GP_OpenBIllables_Brazil.BillableType oid) {
            setParameters(vListId, oid.dueDate, null, null, null, null, null, null, oid.invoiceNumbers, oid.InvoiceAmount, null);
        }

        @TestVisible private DecimalOpenItem(string vListId, GP_CustomerLibOpenbillables.OpenBillablesList oid) {
            setParameters(vListId, oid.dueDate, oid.lineAmount, oid.lineTaxAmount, oid.totalDueAmount, UserInfo.getLocale().startsWithIgnoreCase('en_') ? oid.streamGroupNameEnglish : oid.streamGroupNameLocal, oid.lineAmountApplied, oid.remainingAmount, oid.invoiceNumbers, null, null);
        }
    
     	@TestVisible private DecimalOpenItem(string vListId, GP_CustomerLibOpenbillables.OpenBillablesList oid, Decimal quickpayamount ) {
            setParameters(vListId, oid.dueDate, oid.lineAmount, oid.lineTaxAmount, oid.totalDueAmount, UserInfo.getLocale().startsWithIgnoreCase('en_') ? oid.streamGroupNameEnglish : oid.streamGroupNameLocal, oid.lineAmountApplied, oid.remainingAmount, oid.invoiceNumbers, null, quickpayamount);
        }

        @TestVisible private DecimalOpenItem(string vListId, String vdueDate, Decimal vlineAmount, Decimal vlineTaxAmount, String vtotalDueAmount, String vinvoiceLineType, String vlineAmountApplied, String vremainingAmount) {
            setParameters(vListId, vdueDate, vlineAmount, vlineTaxAmount, vtotalDueAmount, vinvoiceLineType, vlineAmountApplied, vremainingAmount, null, null, null);
        }

       
        @TestVisible private DecimalOpenItem(string vListId, String vdueDate, String vinvoiceNumber, String vinvoiceAmount) {
            setParameters(vListId, vdueDate, null, null, null, null, null, null, vinvoiceNumber, vinvoiceAmount, null);
        }

        // Translate properties into decimal versions for currency
        @TestVisible private Void setParameters(string vListId, String vdueDate, Decimal vlineAmount, Decimal vlineTaxAmount, String vtotalDueAmount, String vinvoiceLineType, String vlineAmountApplied, String vremainingAmount, String vinvoiceNumbers, String vinvoiceAmount, Decimal vquickpayamount) {
            Id = vListId;

            if (!String.isEmpty(vdueDate)) {
                dueDate = DateTime.newInstanceGmt(Date.ValueOf(vdueDate), Time.newInstance(0, 0, 0, 0)).getTime();
            }
            lineAmount = vlineAmount;
            lineTaxAmount = vlineTaxAmount;
            if (!String.isEmpty(vtotalDueAmount)) {
                totalDueAmount = Decimal.ValueOf(vtotalDueAmount);
            }
            invoiceLineType = vinvoiceLineType;
            if (!String.isEmpty(vlineAmountApplied)) {
                lineAmountApplied = Decimal.ValueOf(vlineAmountApplied);
            }

            if (!String.isEmpty(vremainingAmount)) {
                remainingAmount = Decimal.ValueOf(vremainingAmount);
            }
            if (!String.isEmpty(vinvoiceAmount)) {
                invoiceAmount = Decimal.ValueOf(vinvoiceAmount);
            }
            invoiceNumbers = vinvoiceNumbers != null ? vinvoiceNumbers : '';
            
            quickpayamount = vquickpayamount;
            
        }
    }

}