/* sldsValidatorIgnore
- @author  CAT FI Perficient
- @date    20 AUG 2025
- @area    Internal User View
- @group
-
- @description
- This controller is used to Generate Cat Credit Invoices and related action to it.
- @log
- =======================================================================================
- Date             Developer                               Description      
- =======================================================================================
- 20 AUG 2025     CAT FI Perficient(Sakshi Sayre)         Initial Creation
*/
public with sharing class GC_CPC_CatCreditInvoiceGeneration {
   	// To get the program in dualbox as per the month and year (CreatedDate).
    @AuraEnabled
    public static List<AggregateResult> getProgramsByFilters(String month, String year, String countryCode) {
        if (String.isBlank(countryCode)) return new List<AggregateResult>();
        Integer yearInt = Integer.valueOf(year);
        Integer monthInt = Integer.valueOf(month);

        Date startDt = Date.newInstance(yearInt, monthInt, 1);
        Date endDt = startDt.addMonths(1).addDays(-1);

        String searchPattern = 'TSYS_' + countryCode;
        // Query using dynamic date range
        List<AggregateResult> pgms = [
            SELECT Account__r.Id, Account__r.Name
            FROM Transaction_History__c
            WHERE Processing_Date__c >= :startDt AND Processing_Date__c <= :endDt
                AND Account__r.Account_Classification_TSYS__c = 'Individual'
                AND Account__r.Product_Type_TSYS__c = 'Prepaid'
                AND Virtual_Account__c != null AND Account__r.Program_Name__c != null
                AND Account__r.Source__c = :searchPattern WITH USER_MODE
            GROUP BY Account__r.Id, Account__r.Name
        ];
        return pgms;
    }

    //To display data in datatable - Cat Credit Invoices and line item on retrieve button.
    @AuraEnabled
    public static List<InvoiceWrapper> getCatCreditInvoices(String month, String year, List<Id> programIds, String countryCode){
        if (String.isBlank(countryCode)) return new List<InvoiceWrapper>();

        DateTime selectedDate = Date.newInstance(Integer.valueOf(year), Integer.valueOf(month), 1).addMonths(1);
        String searchPrefix = selectedDate.format('MMM') + year.substring(year.length() - 2);
        String oracleInvNumStr = String.escapeSingleQuotes(searchPrefix) + '%';
    
        // Fetch invoices invoice and its line items
        List<CPC_Invoice__c> invoiceData = [SELECT Id, Name, OEBS_Inv_Num__c, Invoice_Status__c, CurrencyIsoCode, Invoice_Amount__c, Program_Name__c, Invoice_Party_Type__c, Account_Program_ID__c, (SELECT Id, Name, Account_Number__c, Account_Name__c, CurrencyIsoCode, Transaction_Amount__c, Split_Proportion__c, Billed_Amount__c FROM Cat_Credit_Invoice_Line_Items__r) FROM CPC_Invoice__c WHERE Invoice_Status__c = 'Under Review' AND  
                                                OEBS_Inv_Num__c LIKE :oracleInvNumStr AND Account_Program_ID__c IN: programIds AND Country__c = :countryCode WITH USER_MODE];
        //Final List to be return to lwc for data in table
        List<InvoiceWrapper> invoiceDetails = new List<InvoiceWrapper>();
        for(CPC_Invoice__c invoice : invoiceData){
            // Invoices
            InvoiceWrapper invoiceDetail = new InvoiceWrapper();
            invoiceDetail.id = invoice.Id;
            invoiceDetail.name = invoice.Name;
            invoiceDetail.invoiceNumber = invoice.OEBS_Inv_Num__c;
            invoiceDetail.invoiceStatus = invoice.Invoice_Status__c;
            invoiceDetail.invCurrency = invoice.CurrencyIsoCode;
            invoiceDetail.invoiceAmount = (invoice.Invoice_Amount__c != null) ? invoice.Invoice_Amount__c : 0;
            invoiceDetail.invoiceProgram = invoice.Program_Name__c;
            invoiceDetail.invoicePartyType = invoice.Invoice_Party_Type__c;
            // Invoice Line Items
            List<CPC_Invoice_Line_Item__c> lineItemDetails = new List<CPC_Invoice_Line_Item__c>();
            lineItemDetails = invoice.Cat_Credit_Invoice_Line_Items__r;

            List<LineItem> lineItemList = new List<LineItem>();
            for(CPC_Invoice_Line_Item__c lineItem : lineItemDetails){
                LineItem lineItemRecord = new LineItem();
                lineItemRecord.id = lineItem.Id;
                lineItemRecord.lineItemNumber = lineItem.Name;
                lineItemRecord.accountNumber = lineItem.Account_Number__c;
                lineItemRecord.accountName = lineItem.Account_Name__c;
                lineItemRecord.lineItemCurrency = lineItem.CurrencyIsoCode;
                lineItemRecord.transactionAmount = (lineItem.Transaction_Amount__c != null) ? lineItem.Transaction_Amount__c : 0;
                lineItemRecord.splitProportion = (lineItem.Split_Proportion__c != null) ? lineItem.Split_Proportion__c : 0;
                lineItemRecord.billAmount = (lineItem.Billed_Amount__c != null) ? lineItem.Billed_Amount__c : 0;
                lineItemList.add(lineItemRecord);
            }
            invoiceDetail.lineItems = lineItemList;
            invoiceDetails.add(invoiceDetail);
        }
        return invoiceDetails;
    }

    // Method to Generate Invoices
    @AuraEnabled
    public static List<String> generateCatCreditInvoices(String month, String year, List<Id> programIds, String countryCode){
        try {
            if (String.isBlank(countryCode)) throw new AuraHandledException('Country must be selected to generate invoices.');
            // Convert strings to integers
            Integer yearInt = Integer.valueOf(year);
            Integer monthInt = Integer.valueOf(month);  

            DateTime selectedDate = Date.newInstance(yearInt, monthInt, 1).addMonths(1);
            String searchPrefix = selectedDate.format('MMM') + year.substring(year.length() - 2);
            String oracleInvNumStr = String.escapeSingleQuotes(searchPrefix) + '%';

            List<String> displayMessage = new List<String>();
            String message;

            List<CPC_Invoice__c> sentInvoices = new List<CPC_Invoice__c>();
            List<CPC_Invoice__c> underReviewInvoices = new List<CPC_Invoice__c>();

            // Querying the data for invoices received to handle generate
            List<CPC_Invoice__c> invoiceData = new List<CPC_Invoice__c>();
            // We may or may not have program Ids from from the UI Selection hence querying with without it.
            if(!programIds.isEmpty()){
                invoiceData = [SELECT Id, Name, OEBS_Inv_Num__c, Invoice_Status__c, Invoice_Amount__c,
                                    Invoice_Party_Type__c, Account_Program_ID__c 
                                        FROM CPC_Invoice__c 
                                            WHERE Account_Program_ID__c IN: programIds AND 
                                                Country__c = :countryCode AND OEBS_Inv_Num__c LIKE :oracleInvNumStr 
                                                    WITH USER_MODE]; 
            }
            else{
                invoiceData = [SELECT Id, Name, OEBS_Inv_Num__c, Invoice_Status__c, Invoice_Amount__c,
                                    Invoice_Party_Type__c, Account_Program_ID__c 
                                        FROM CPC_Invoice__c 
                                            WHERE Country__c = :countryCode AND OEBS_Inv_Num__c LIKE :oracleInvNumStr 
                                                WITH USER_MODE];
            }

            for(CPC_Invoice__c invoice : invoiceData){
                if(invoice.Invoice_Status__c == 'Sent'){
                    sentInvoices.add(invoice);
                } else if(invoice.Invoice_Status__c == 'Under Review'){
                    underReviewInvoices.add(invoice);
                }
            }

            if(!sentInvoices.isEmpty()){
                message = System.Label.GC_CPC_ExistSentInvoicesError;
                displayMessage.add(message);
            }
            if(!underReviewInvoices.isEmpty()){
                message = System.Label.GC_CPC_ExistUnderReviewInvoicesError;
                displayMessage.add(message);
            }
            if(sentInvoices.isEmpty() && underReviewInvoices.isEmpty()){
                //Call the batch to generate invoices
                try {
                    GC_CPC_CatCreditInvoiceService invoiceService = new GC_CPC_CatCreditInvoiceService(monthInt, yearInt, programIds, new List<String>{countryCode});
                    invoiceService.processInvoices();
                    message = System.Label.GC_CPC_InvoicesProcessed;
                    displayMessage.add(message);
                } catch (Exception e) {
                    message = System.Label.GC_CPC_ProcessingError;
                    displayMessage.add(message);
                }
            }
            return displayMessage;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    //Cancel the invoices that are under review displayed in the table
    @AuraEnabled
    public static void cancelUnderReviewInvoices(List<Id> invoices){
        GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(System.AccessLevel.SYSTEM_MODE); 
        try {
            List<CPC_Invoice__c> invoiceData = [SELECT Id, Name, OEBS_Inv_Num__c,Invoice_Status__c FROM CPC_Invoice__c WHERE Id IN: invoices WITH USER_MODE];
            List<CPC_Invoice__c> invoicesToCancel = new List<CPC_Invoice__c>();
            
            String timestamp = Datetime.now().format('yyyy-MM-dd-HH:mm:ss');
            for(CPC_Invoice__c invoice : invoiceData){
                invoice.Invoice_Status__c = 'Cancelled';
                invoice.OEBS_Inv_Num__c = invoice.OEBS_Inv_Num__c + timestamp;
                invoicesToCancel.add(invoice);
            }
            if (!invoicesToCancel.isEmpty()) {
                ssv.doUpdate(invoicesToCancel);
            }
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static List<InvoiceDataWrapper> getInvoiceDataForExport(List<Id> invoiceIds, String countryCode) {
        if (invoiceIds == null || invoiceIds.isEmpty() || String.isBlank(countryCode)) {
            throw new AuraHandledException('No invoices or country specified for processing.');
        }

        if (countryCode != 'US' && countryCode != 'CA') {
            throw new AuraHandledException('Invalid Country Code specified.');
        }

        // Query for the invoices that match ALL criteria.
        List<CPC_Invoice__c> invoicesToExport = [
            SELECT
                Id, Name, OEBS_Inv_Num__c, Invoice_Date__c, CurrencyIsoCode, Invoice_Amount__c, Due_Date__c,
                Invoice_Header_Text__c, Invoice_Footer_Text__c, Invoice_Note_Text__c, Billed_To__c,
                Billed_To_Account_Number__c, Billed_To_Division_Name__c, Remit_To__c, Billed_To_Program_Owner__c,
                Invoice_To_Email_List__c, Billed_To_Dealer_Code__c, Accounting_Distribution_Number_Expense__c,
                Program_Name__c, OEBS_Invoice_Entry__c, OEBS_Source__c, OEBS_Operating_Unit__c, OEBS_Type__c, Print_Invoice__c,
                (SELECT
                    Name, Account_Name__c, Account_Number__c, CCID__c, DCN__c, Transaction_Date__c,
                    Dealer_Invoice_Number__c, Serial_Number__c, Transaction_History_ID__r.CurrencyIsoCode,
                    Transaction_Amount__c, Split_Proportion__c, CurrencyIsoCode, Billed_Amount__c
                FROM Cat_Credit_Invoice_Line_Items__r)
            FROM CPC_Invoice__c
            WHERE Id IN :invoiceIds
            AND Invoice_Status__c = 'Under Review'
            AND (OEBS_Invoice_Entry__c = true OR Print_Invoice__c = true)
            AND Consolidate_Invoice__c = false
            AND Country__c = :countryCode
            WITH USER_MODE
        ];
        
        // Map the data to the wrapper class and return it
        List<InvoiceDataWrapper> resultsForCsv = new List<InvoiceDataWrapper>();
        for (CPC_Invoice__c inv : invoicesToExport) {
            for (CPC_Invoice_Line_Item__c line : inv.Cat_Credit_Invoice_Line_Items__r) {
                InvoiceDataWrapper wrapper = new InvoiceDataWrapper();
                wrapper.invoiceId = inv.Id;
                // --- Map Parent Invoice Fields ---
                wrapper.invoiceNumber = inv.Name;
                wrapper.oracleInvoiceNumber = inv.OEBS_Inv_Num__c;
                wrapper.invoiceDate = inv.Invoice_Date__c;
                wrapper.invoiceCurrency = inv.CurrencyIsoCode;
                wrapper.invoiceAmount = inv.Invoice_Amount__c != null ? inv.Invoice_Amount__c.setScale(2, RoundingMode.HALF_UP) : null;
                wrapper.dueDate = inv.Due_Date__c;
                wrapper.invoiceHeaderText = inv.Invoice_Header_Text__c;
                wrapper.invoiceFooterText = inv.Invoice_Footer_Text__c;
                wrapper.invoiceNote = inv.Invoice_Note_Text__c;
                wrapper.billedTo = inv.Billed_To__c;
                wrapper.billedToAccountNumber = inv.Billed_To_Account_Number__c;
                wrapper.divisionName = inv.Billed_To_Division_Name__c;
                wrapper.remitTo = inv.Remit_To__c;
                wrapper.programOwner = inv.Billed_To_Program_Owner__c;
                wrapper.emailList = inv.Invoice_To_Email_List__c;
                wrapper.billedToDealerCode = inv.Billed_To_Dealer_Code__c;
                wrapper.accountingDistro = inv.Accounting_Distribution_Number_Expense__c;
                wrapper.programName = inv.Program_Name__c;
                wrapper.oracleInvoiceEntry = inv.OEBS_Invoice_Entry__c;
                wrapper.oracleSource = inv.OEBS_Source__c;
                wrapper.oracleOperatingUnit = inv.OEBS_Operating_Unit__c;
                wrapper.oracleType = inv.OEBS_Type__c;
                wrapper.printInvoice = inv.Print_Invoice__c;

                // --- Map Child Invoice Line Item Fields ---
                wrapper.lineItemNumber = line.Name;
                wrapper.accountName = line.Account_Name__c;
                wrapper.accountNumber = line.Account_Number__c;
                wrapper.customerCCID = line.CCID__c;
                wrapper.dealerDCN = line.DCN__c;
                wrapper.transactionDate = line.Transaction_Date__c;
                wrapper.dealerInvoiceNumber = line.Dealer_Invoice_Number__c;
                wrapper.serialNumber = line.Serial_Number__c;
                wrapper.transactionCurrency = line.Transaction_History_ID__r?.CurrencyIsoCode;
                wrapper.transactionAmount = line.Transaction_Amount__c != null ? line.Transaction_Amount__c.setScale(2, RoundingMode.HALF_UP) : null;
                wrapper.splitProportion = line.Split_Proportion__c != null ? line.Split_Proportion__c.setScale(4, RoundingMode.HALF_UP) : null;
                wrapper.billedCurrency = line.CurrencyIsoCode;
                wrapper.billedAmount = line.Billed_Amount__c != null ? line.Billed_Amount__c.setScale(2, RoundingMode.HALF_UP) : null;

                resultsForCsv.add(wrapper);
            }
        }
        return resultsForCsv;
    }

    @AuraEnabled
    public static void updateInvoicesToSent(List<Id> sentInvoiceIds) {
        if (sentInvoiceIds == null || sentInvoiceIds.isEmpty()) {
            return; // Nothing to update
        }

        List<CPC_Invoice__c> invoicesToUpdate = new List<CPC_Invoice__c>();
        for(Id invoiceId : sentInvoiceIds) {
            invoicesToUpdate.add(new CPC_Invoice__c(Id = invoiceId, Invoice_Status__c = 'Sent'));
        }

        try {
            if (!invoicesToUpdate.isEmpty()) {
                update as user invoicesToUpdate;
            }
        } catch (Exception e) {
            throw new AuraHandledException('Failed to update invoice statuses: ' + e.getMessage());
        }
    }

    //Wrapper to collect Invoice and its line items
    public class InvoiceWrapper {
        @AuraEnabled public String id;
        @AuraEnabled public String name;
        @AuraEnabled public String invoiceNumber;
        @AuraEnabled public String invoiceStatus;
        @AuraEnabled public String invCurrency;
        @AuraEnabled public Decimal invoiceAmount;
        @AuraEnabled public String invoiceProgram;
        @AuraEnabled public String invoicePartyType;
        @AuraEnabled public List<LineItem> lineItems;
    }

    public class LineItem {
        @AuraEnabled public String id;
        @AuraEnabled public String lineItemNumber;
        @AuraEnabled public String accountNumber; 
        @AuraEnabled public String accountName;
         @AuraEnabled public String lineItemCurrency;
        @AuraEnabled public Decimal transactionAmount;
        @AuraEnabled public Decimal splitProportion;
        @AuraEnabled public Decimal billAmount;
    }

    // New, comprehensive wrapper class that holds all 36 fields for the export.
    public class InvoiceDataWrapper {
        // Invoice Fields
        @AuraEnabled public Id invoiceId;
        @AuraEnabled public String invoiceNumber;
        @AuraEnabled public String oracleInvoiceNumber;
        @AuraEnabled public Date invoiceDate;
        @AuraEnabled public String invoiceCurrency;
        @AuraEnabled public Decimal invoiceAmount;
        @AuraEnabled public Date dueDate;
        @AuraEnabled public String invoiceHeaderText;
        @AuraEnabled public String invoiceFooterText;
        @AuraEnabled public String invoiceNote;
        @AuraEnabled public String billedTo;
        @AuraEnabled public String billedToAccountNumber;
        @AuraEnabled public String divisionName;
        @AuraEnabled public String remitTo;
        @AuraEnabled public String programOwner;
        @AuraEnabled public String emailList;
        @AuraEnabled public String billedToDealerCode;
        @AuraEnabled public String accountingDistro;
        @AuraEnabled public String programName;
        @AuraEnabled public Boolean oracleInvoiceEntry;
        @AuraEnabled public String oracleSource;
        @AuraEnabled public String oracleOperatingUnit;
        @AuraEnabled public String oracleType;
        @AuraEnabled public Boolean printInvoice;

        // Invoice Line Item Fields
        @AuraEnabled public String lineItemNumber;
        @AuraEnabled public String accountName;
        @AuraEnabled public String accountNumber;
        @AuraEnabled public String customerCCID;
        @AuraEnabled public String dealerDCN;
        @AuraEnabled public Date transactionDate;
        @AuraEnabled public String dealerInvoiceNumber;
        @AuraEnabled public String serialNumber;
        @AuraEnabled public String transactionCurrency;
        @AuraEnabled public Decimal transactionAmount;
        @AuraEnabled public Decimal splitProportion;
        @AuraEnabled public String billedCurrency;
        @AuraEnabled public Decimal billedAmount;
    }
}