public with sharing class GC_CVA_PaymentInfoController {

    //Properties Exposed to vf Page to generate pdf
    public String accountName { get; set; }
    public String model { get; set; }
    public String serial { get; set; }
    public String status { get; set; }
    public String preventativeMaintenance { get; set; }
    public List<PaymentHistoryWrapper> paymentHistoryList { get; set; }
    public List<PaymentWrapper> paymentList { get; set; } 
    
    //Creating Constructor for vf Page
    public GC_CVA_PaymentInfoController(){
        initData();        
    }
    
    private void initData(){
        Id assetId = ApexPages.currentPage().getParameters().get('assetId');
        if(assetId!=null){
            AssetWrapper assetWrapper = getPaymentHistory(assetId);
            accountName = assetWrapper.accountName;   
            model = assetWrapper.model;
            serial = assetWrapper.serialNumber;
            status = assetWrapper.cvaStatus;
            preventativeMaintenance = assetWrapper.preventativeMaintenance;
            paymentHistoryList = getPaymentHistory(assetId).paymentHistoryList;//assetWrapper.paymentHistoryList;
            paymentList = getPayments(assetId).paymentList;
        }else{
            paymentHistoryList = new List<PaymentHistoryWrapper>();
            paymentList = new List<PaymentWrapper>();
        }
    }
    
    @AuraEnabled
    public static AssetWrapper getPaymentHistory(Id assetId){
        try {
            Asset__c asset = [SELECT Id, Account__r.name, Contract_Number__r.Name, Contract_Number__r.CVA_Status__c, Equipment_Configuration__c, 
                                Contract_Number__r.CVA_Dealer_Code__c, Preventative_Maintenance__c, Model__c, SerialNumber__c
                                FROM Asset__c WHERE Id =: String.escapeSingleQuotes(assetId) WITH USER_MODE];
            AssetWrapper result = new AssetWrapper(asset.Account__r.Name, asset.Contract_Number__r.Name, asset.Contract_Number__r.CVA_Status__c,
                                                    asset.Preventative_Maintenance__c, asset.Model__c, asset.SerialNumber__c);
            result.paymentHistoryList = getPaymentHistoryList(asset.Id);
            return result;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static AssetWrapper getPaymentHistoryFromContract(Id contractId){
        try {
            Asset__c asset = [SELECT Id, Account__r.name, Contract_Number__r.Name, Contract_Number__r.CVA_Status__c, Equipment_Configuration__c, 
                                Contract_Number__r.CVA_Dealer_Code__c, Preventative_Maintenance__c, Model__c, SerialNumber__c
                                FROM Asset__c WHERE Contract_Number__r.Id =: String.escapeSingleQuotes(contractId) WITH USER_MODE LIMIT 1];
            AssetWrapper result = new AssetWrapper(asset.Account__r.Name, asset.Contract_Number__r.Name, asset.Contract_Number__r.CVA_Status__c,
                                                    asset.Preventative_Maintenance__c, asset.Model__c, asset.SerialNumber__c);
            result.paymentHistoryList = getPaymentHistoryList(asset.Id);
            return result;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    //Added for generating PDF
    @AuraEnabled(cacheable=false)
    public static String generatePaymentHistoryPDF(Id assetId){
        assetId = String.escapeSingleQuotes(assetId);
        list<sobject> assetRec = AccessControllUtil.AccessCheck(assetId);
        if (assetRec.size() == 0){
            throw new AuraHandledException('Access denied'); 
        }
        PageReference pdfPage = Page.GC_CVA_PaymentHistoryPDF;
        pdfPage.getParameters().put('assetId', String.valueOf(assetId));
        Blob pdfBlob;
        try{
            pdfBlob = pdfPage.getContentAsPDF();
        }catch(Exception e){
            throw new AuraHandledException('Error Generating PDF'+e.getMessage());
        }
        return EncodingUtil.base64Encode(pdfBlob);
    }
    
    @AuraEnabled(cacheable=false)
    public static String generateContractPaymentHistoryPDF(Id contractId){
        Asset__c asset = new Asset__c();
        try {
            asset = [SELECT Id FROM Asset__c WHERE Contract_Number__r.Id =: String.escapeSingleQuotes(contractId) WITH USER_MODE LIMIT 1];
        } catch(Exception e) {
            throw new AuraHandledException('Access denied'); 
        }
        PageReference pdfPage = Page.GC_CVA_PaymentHistoryPDF;
        pdfPage.getParameters().put('assetId', String.valueOf(asset.Id));
        Blob pdfBlob;
        try{
            pdfBlob = pdfPage.getContentAsPDF();
        }catch(Exception e){
            throw new AuraHandledException('Error Generating PDF'+e.getMessage());
        }
        return EncodingUtil.base64Encode(pdfBlob);
    }
    
     @AuraEnabled(cacheable=false)
    public static String generatePaymentDuePDF(Id assetId){
        assetId = String.escapeSingleQuotes(assetId);
        list<sobject> assetRec = AccessControllUtil.AccessCheck(assetId);
        if (assetRec.size() == 0){
            throw new AuraHandledException('Access denied'); 
        }
        PageReference pdfPage = Page.GC_CVA_PaymentDuePDF;
        pdfPage.getParameters().put('assetId', String.valueOf(assetId));
        Blob pdfBlob;
        try{
            pdfBlob = pdfPage.getContentAsPDF();
        }catch(Exception e){
            throw new AuraHandledException('Error Generating PDF'+e.getMessage());
        }
        return EncodingUtil.base64Encode(pdfBlob);
    }
    @AuraEnabled
    public static AssetWrapper getPayments(Id assetId){
        try {
            Asset__c asset = [SELECT Id, Account__r.name, Contract_Number__r.Name, Contract_Number__r.CVA_Status__c, Equipment_Configuration__c, 
                                Contract_Number__r.CVA_Dealer_Code__c, Preventative_Maintenance__c, Model__c, SerialNumber__c
                                FROM Asset__c WHERE Id =: String.escapeSingleQuotes(assetId) WITH USER_MODE];
            AssetWrapper result = new AssetWrapper(asset.Account__r.Name, asset.Contract_Number__r.Name, asset.Contract_Number__r.CVA_Status__c,
                                                    asset.Preventative_Maintenance__c, asset.Model__c, asset.SerialNumber__c);
            result.paymentList = getPaymentList(asset.Id);
            return result;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    //this method currently generates test data. It will be updated to pull real data in a future release
    private static List<PaymentHistoryWrapper> getPaymentHistoryList(Id assetId){
        List<PaymentHistoryWrapper> paymentHistoryList = new List<PaymentHistoryWrapper>();
        for(Integer i = 0; i < 10; i++) {
            PaymentHistoryWrapper phw = new PaymentHistoryWrapper();
            phw.paymentMethod = 'US001 JPMC USD SPEEDPAY';
            phw.appliedAmount = 7788.53;
            paymentHistoryList.add(phw);
        }
        paymentHistoryList[0].dueDate = Date.newInstance(2025, 7, 27);
        paymentHistoryList[0].receiptDate = Date.newInstance(2025, 7, 25);
        paymentHistoryList[0].receiptNumber = 'SP-3751009';
        paymentHistoryList[1].dueDate = Date.newInstance(2025, 6, 27);
        paymentHistoryList[1].receiptDate = Date.newInstance(2025, 6, 27);
        paymentHistoryList[1].receiptNumber = 'SP-3694660';
        paymentHistoryList[2].dueDate = Date.newInstance(2025, 5, 27);
        paymentHistoryList[2].receiptDate = Date.newInstance(2025, 5, 28);
        paymentHistoryList[2].receiptNumber = 'SP-3625645';
        paymentHistoryList[3].dueDate = Date.newInstance(2025, 4, 27);
        paymentHistoryList[3].receiptDate = Date.newInstance(2025, 4, 29);
        paymentHistoryList[3].receiptNumber = 'SP-3565307';
        paymentHistoryList[4].dueDate = Date.newInstance(2025, 3, 27);
        paymentHistoryList[4].receiptDate = Date.newInstance(2025, 3, 27);
        paymentHistoryList[4].receiptNumber = 'SP-3506035';
        paymentHistoryList[5].dueDate = Date.newInstance(2025, 2, 27);
        paymentHistoryList[5].receiptDate = Date.newInstance(2025, 2, 28);
        paymentHistoryList[5].receiptNumber = 'SP-3448024';
        paymentHistoryList[6].dueDate = Date.newInstance(2025, 1, 27);
        paymentHistoryList[6].receiptDate = Date.newInstance(2025, 1, 27);
        paymentHistoryList[6].receiptNumber = 'SP-3383981';
        paymentHistoryList[7].dueDate = Date.newInstance(2024, 12, 27);
        paymentHistoryList[7].receiptDate = Date.newInstance(2024, 12, 20);
        paymentHistoryList[7].receiptNumber = 'SP-3327161';
        paymentHistoryList[8].dueDate = Date.newInstance(2024, 11, 27);
        paymentHistoryList[8].receiptDate = Date.newInstance(2024, 11, 29);
        paymentHistoryList[8].receiptNumber = 'SP-3266702';
        paymentHistoryList[9].dueDate = Date.newInstance(2024, 10, 27);
        paymentHistoryList[9].receiptDate = Date.newInstance(2024, 10, 21);
        paymentHistoryList[9].receiptNumber = 'SP-3201683';
        return paymentHistoryList;
    }

    //this method currently generates test data. It will be updated to pull real data in a future release
    private static List<PaymentWrapper> getPaymentList(Id assetId){
        List<PaymentWrapper> paymentList = new List<PaymentWrapper>();
        for(Integer i = 0; i < 5; i++) {
            PaymentWrapper pw = new PaymentWrapper();
            pw.dueDate = Date.newInstance(2025, 6 + i, 15);
            pw.paymentAmount = 2165.00;
            pw.taxAmount = 178.61;
            pw.totalDue = 2343.61;
            pw.appliedAmount = 0.00;
            pw.remainingAmount = 2343.61;
            paymentList.add(pw);
        }
        return paymentList;
    }

    public class AssetWrapper {
        @AuraEnabled 
        public String accountName;
        @AuraEnabled
        public String contractNumber;
        @AuraEnabled
        public String cvaStatus;
        @AuraEnabled
        public String preventativeMaintenance;
        @AuraEnabled
        public String model;
        @AuraEnabled
        public String serialNumber;
        @AuraEnabled
        public List<PaymentHistoryWrapper> paymentHistoryList;
        @AuraEnabled
        public List<PaymentWrapper> paymentList;

        public AssetWrapper(String accName, String conNumber, String status, String pm, String model, String serialNo) {
            this.accountName = accName;
            this.contractNumber = conNumber;
            this.cvaStatus = status;
            this.preventativeMaintenance = pm;
            this.model = model;
            this.serialNumber = serialNo;
            this.paymentHistoryList = new List<PaymentHistoryWrapper>();
            this.paymentList = new List<PaymentWrapper>();
        }
    }

    public class PaymentHistoryWrapper {
        @AuraEnabled 
        public String receiptNumber { get; set; }
        @AuraEnabled 
        public Date dueDate { get; set; }
        @AuraEnabled 
        public Date receiptDate { get; set; }
        @AuraEnabled 
        public String paymentMethod { get; set; }
        @AuraEnabled 
        public Decimal appliedAmount { get; set; }
    }

    public class PaymentWrapper {
        @AuraEnabled 
        public Date dueDate { get; set; }
        @AuraEnabled 
        public Decimal paymentAmount { get; set; }
        @AuraEnabled 
        public Decimal taxAmount { get; set; }
        @AuraEnabled 
        public Decimal totalDue { get; set; }
        @AuraEnabled 
        public Decimal appliedAmount { get; set; }
        @AuraEnabled 
        public Decimal remainingAmount { get; set; }
    }
}