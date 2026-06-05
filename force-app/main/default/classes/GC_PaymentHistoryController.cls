public with sharing class GC_PaymentHistoryController {
    public static List < GP_RelatedReceipts_Brazil.ReceiptType > relatedReceiptsOffSystem {
        get;
        set;
    }
    
    public static List < GC_Utility.vsDecimalOpenItem > decimalrelatedReceiptsList {
        get;
        set;
    }
    
    public static List < GC_Utility.vsDecimalOpenItemOffSystem > decimalrelatedReceiptsOffSystemList {
        get;
        set;
    }

    @AuraEnabled
    public static string currencyCode {
        get;
        set;
    }
    
    @AuraEnabled
	public static List < GC_Utility.vsDecimalOpenItem > getRelatedReciepts(String contractId) {
        try {
        //set default values
        system.debug('userlocale 2: '+UserInfo.getLocale());
        List < GP_CustomerLibRelatedreceipts.RelatedReceiptsList > relatedReceipts = new List < GP_CustomerLibRelatedreceipts.RelatedReceiptsList >();
        
        //String encodedContractId = EncodingUtil.urlEncode(contractId, 'UTF-8');
        
        Contract_c__c contract = Database.query('SELECT id, name, Active_Assets__c,Next_Invoice_Date__c, Oldest_Reportable_Open_Billable_Date__c,Balance_Remaining__c, Commencement_Date__c, Next_Due_Date__c,Term__c, contract_status_code__c,'+
      	'Net_Investment__c,Principal_Balance__c, Contract_AR_Country__c, source__c, currencyisocode, Past_Due_Total__c,'+
      	'Program_Type__c, Past_Due_Rental__c,Mask_NetInvestment__c from Contract_c__c WHERE id = \'' + String.escapeSingleQuotes(contractId) + '\''+'WITH USER_MODE');
        
        System.debug('Contracts list: '+contract);
        GC_Utility.vsDecimalOpenItem vsDecimalOpenItem;
        List < GC_Utility.vsDecimalOpenItem > decimalrelatedReceiptsList = new List < GC_Utility.vsDecimalOpenItem > ();
        relatedReceipts = getrelatedReceiptsHistory(contract);
       
        if (relatedReceipts != null && !relatedReceipts.isEmpty()) {
             CountrySettingsWrapper countrySettingsWrapper = getCountrySettings(contractId);
             TA_Country__c country  = countrySettingsWrapper.country;
            
             if(country.GC_CEA_PayHistoryView__c){
            // Group by dueDate and streamGroupName (Item)
            Map<String, List<GP_CustomerLibRelatedreceipts.RelatedReceiptsList>> groupedReceipts = new Map<String, List<GP_CustomerLibRelatedreceipts.RelatedReceiptsList>>();
            for (GP_CustomerLibRelatedreceipts.RelatedReceiptsList oid : relatedReceipts) {
                String groupKey;
                if (UserInfo.getLocale().startsWithIgnoreCase('en_')) {
                    groupKey = oid.dueDate + '|' + oid.streamGroupNameEnglish;
                    
                } else {
                    groupKey = oid.dueDate + '|' + oid.streamGroupNameLocal;
                }
                 
                if (!groupedReceipts.containsKey(groupKey)) {
                    
                    groupedReceipts.put(groupKey, new List<GP_CustomerLibRelatedreceipts.RelatedReceiptsList>());
                   
                }
                groupedReceipts.get(groupKey).add(oid);
            }
            
            // Process grouped receipts
            Integer listId = 0;
            for (String key : groupedReceipts.keySet()) {
                List<GP_CustomerLibRelatedreceipts.RelatedReceiptsList> groupRelatedReceipts = groupedReceipts.get(key);
                if (!groupRelatedReceipts.isEmpty()) {
                    // Sum applied amounts
                    Decimal summedAmount = 0;
                    for (GP_CustomerLibRelatedreceipts.RelatedReceiptsList oid : groupRelatedReceipts) {
                        if (String.isNotBlank(oid.appliedAmount)) {
                            summedAmount += Decimal.valueOf(oid.appliedAmount);
                        }
                    }
                    
                    String summedAmountString = summedAmount.setScale(2).toPlainString();
                    
                    // Use the first item for other fields
                    GP_CustomerLibRelatedreceipts.RelatedReceiptsList firstOid = groupRelatedReceipts[0];
                    if (UserInfo.getLocale().startsWithIgnoreCase('en_')) {
                        vsDecimalOpenItem = new GC_Utility.vsDecimalOpenItem(
                            String.valueOf(listId), 
                            firstOid.receiptNumber, 
                            firstOid.dueDate, 
                            summedAmountString, 
                            firstOid.receiptDate, 
                            firstOid.receiptStatus, 
                            firstOid.paymentMethod, 
                            firstOid.streamGroupNameEnglish, 
                            '', 
                            ''
                        );
                    } else {
                        vsDecimalOpenItem = new GC_Utility.vsDecimalOpenItem(
                            String.valueOf(listId), 
                            firstOid.receiptNumber, 
                            firstOid.dueDate, 
                            summedAmountString, 
                            firstOid.receiptDate, 
                            firstOid.receiptStatus, 
                            firstOid.paymentMethodLocal, 
                            firstOid.streamGroupNameLocal, 
                            '', 
                            ''
                        );
                    }
                    decimalrelatedReceiptsList.add(vsDecimalOpenItem);
                    listId++;
                }
            }
        	}
            else{
                Integer listId = 0;
                for (GP_CustomerLibRelatedreceipts.RelatedReceiptsList oid: relatedReceipts) {
                if (UserInfo.getLocale().startsWithIgnoreCase('en_')) {
                    vsDecimalOpenItem = new GC_Utility.vsDecimalOpenItem(String.valueOf(listId), oid.receiptNumber, oid.dueDate, oid.appliedAmount, oid.receiptDate, oid.receiptStatus, oid.paymentMethod, oid.streamGroupNameEnglish, '', '');
                } else {
                    vsDecimalOpenItem = new GC_Utility.vsDecimalOpenItem(String.valueOf(listId), oid.receiptNumber, oid.dueDate, oid.appliedAmount, oid.receiptDate, oid.receiptStatus, oid.paymentMethodLocal, oid.streamGroupNameLocal, '', '');
            	}
                decimalrelatedReceiptsList.add(vsDecimalOpenItem);
                listId++;
            }
            }
        }
        
        return decimalrelatedReceiptsList; 
        }catch (Exception e) {
         throw new AuraHandledException(e.getMessage());
        }     
    }

    
    @AuraEnabled
  	public static List < GC_Utility.vsDecimalOpenItemOffSystem > getRelatedRecieptsOffSystem(String contractId) {
        try{
        
        //String encodedContractId = EncodingUtil.urlEncode(contractId, 'UTF-8');
        
        Contract_c__c contract = Database.query('SELECT id, name, Active_Assets__c,Next_Invoice_Date__c, Oldest_Reportable_Open_Billable_Date__c,Balance_Remaining__c, Commencement_Date__c, Next_Due_Date__c,Term__c, contract_status_code__c,'+
      'Net_Investment__c,Principal_Balance__c, Contract_AR_Country__c, source__c, currencyisocode, Past_Due_Total__c,'+
      'Program_Type__c, Past_Due_Rental__c,Mask_NetInvestment__c from Contract_c__c WHERE id = \'' + String.escapeSingleQuotes(contractId) + '\''+'WITH USER_MODE');
       
        //set pagination values and return pagination object       
        GC_Utility.vsDecimalOpenItemOffSystem vsDecimalOpenItem;
        decimalrelatedReceiptsOffSystemList = new List < GC_Utility.vsDecimalOpenItemOffSystem > ();
        relatedReceiptsOffSystem = getrelatedReceiptsHistoryforBrazil(contract);
        if (relatedReceiptsOffSystem != null) {
            Integer listId = 0;
            for (GP_RelatedReceipts_Brazil.ReceiptType oid: relatedReceiptsOffSystem) {
                if (UserInfo.getLocale().startsWithIgnoreCase('en_')) {
                    vsDecimalOpenItem = new GC_Utility.vsDecimalOpenItemOffSystem(String.valueOf(listId), oid.dueDate, oid.invoiceNumber, oid.receiptDate, oid.AppliedAmount, '', '');
                } else {
                    vsDecimalOpenItem = new GC_Utility.vsDecimalOpenItemOffSystem(String.valueOf(listId), oid.dueDate, oid.invoiceNumber, oid.receiptDate, oid.AppliedAmount, '', '');
                }
                decimalrelatedReceiptsOffSystemList.add(vsDecimalOpenItem);
                listId++;
            }
        }
        
        return decimalrelatedReceiptsOffSystemList;
        }catch (Exception e) {
         throw new AuraHandledException(e.getMessage());
        }   
    }

    public class CountrySettingsWrapper {
        @AuraEnabled public String currencyIsoCode {get;set;}
        @AuraEnabled public TA_Country__c country {get;set;}
    }


    @AuraEnabled
    public static CountrySettingsWrapper getCountrySettings(Id contractId) {
        try{
        CountrySettingsWrapper countrySettingsWrapper = new CountrySettingsWrapper();
        countrySettingsWrapper.country = GC_Utility.getCountrySettings();

        Contract_c__c contract = [SELECT CurrencyIsoCode FROM Contract_c__c WHERE Id = :contractId WITH USER_MODE];
        countrySettingsWrapper.currencyIsoCode = contract.CurrencyIsoCode;

        return countrySettingsWrapper;
        } catch (Exception e) {
         throw new AuraHandledException(e.getMessage());
        }   
    }
    
    public static List<Object> slice(List<Object> input, Integer ge, Integer l)
    {
        List<Object> output = input.clone();
        for (Integer i = 0; i < ge; i++) output.remove(0);
        Integer elements = l - ge;
        while (output.size() > elements) output.remove(elements);
        return output;
    }
    
    public static List < GP_CustomerLibRelatedreceipts.RelatedReceiptsList > getrelatedReceiptsHistory(Contract_c__c contract) {
        GP_CustomerLibEbsCustomerservice.EBS_CustomerServiceExport_EBS_CustomerServiceHttpPort service = new GP_CustomerLibEbsCustomerservice.EBS_CustomerServiceExport_EBS_CustomerServiceHttpPort();
        service.timeout_x = 60000;
        
        GP_CustomerLibRelatedreceipts.RelatedReceiptsRequest request = new GP_CustomerLibRelatedreceipts.RelatedReceiptsRequest();
        request.contractNumber = contract.Name;
        //request.contractNumber = '835-700430124';
        
        GP_CustomerLibRelatedreceipts.RelatedReceiptsResponse response = service.getRelatedReceipts(request);

        System.debug('response:' + response);
        System.debug('response:' + response.RelatedReceiptsList);
        
        if (response == null || response.RelatedReceiptsList == null) {
            //isError = true;
            return null;
        }

        currencyCode = contract.CurrencyIsoCode;

        return response.RelatedReceiptsList;
    }
    
    public static List <GP_RelatedReceipts_Brazil.ReceiptType> getrelatedReceiptsHistoryforBrazil(Contract_c__c contract) {
        GP_RelatedReceipts_Brazil.iib_APP_DWH_getNonEBSRelatedReceiptsSOAP request= new GP_RelatedReceipts_Brazil.iib_APP_DWH_getNonEBSRelatedReceiptsSOAP();
        request.timeout_x = 60000;
        GP_RelatedReceipts_Brazil.RelatedReceiptsResponseType  response = request.getNonEBSRelatedReceipts(/*'MOP50781'*/Contract.Name,'1026');

        System.debug('response:' + response);
        System.debug('response:' + response.RelatedReceipts);
        
        if (response == null || response.RelatedReceipts == null) {
            return null;
        }
        currencyCode = contract.CurrencyIsoCode;
        return response.RelatedReceipts.Receipt;
    }
    
    @AuraEnabled
    public static Contract_c__c getContractDetails(ID cId) {
        return [select Account__r.Name, Name, Account__r.CCAN__c,Balance_Remaining_Local_gap__c,Legal_Status_Code__c,UnisonDealer__c, ccan__c,Balance_Remaining__c,Commencement_date__c, Payment_Amount__c, Next_Due_Date__c,Principal_Balance__c, Net_investment__c, Last_Payment_Date__c,
            Invoice_Date__c, Contract_Type__c, Final_Payment_Date__c, Term__c, Gross_Equipment_Cost__c, Past_Due_Total__c, Variable_Payment__c, Contract_status_code__c, 
            Active_Assets__c, Past_Due_Rental__c, Program_Type__c, Next_Invoice_Date__c,Termination_Date__c, Oldest_Reportable_Open_Billable_Date__c, Contract_Status__c from Contract_c__c where id = :cId WITH USER_MODE];
    }
    
    @AuraEnabled
    public static string getPathPrefix() {
        try{
        String sitePrefix = Site.getPathPrefix();
        System.debug('sitePrefix: '+sitePrefix);
        return sitePrefix;
        }catch (Exception e) {
         throw new AuraHandledException(e.getMessage());
        }   
    }
    
    @AuraEnabled
    public static string getUrlToRedirect() {
        try{
        String redirectUrl = GP_Properties__c.getInstance('MCF_ErrorPageURL').long_value__c;
        System.debug('redirectUrl: '+redirectUrl);
        return redirectUrl;
        }catch (Exception e) {
         throw new AuraHandledException(e.getMessage());
        }   
    }
}