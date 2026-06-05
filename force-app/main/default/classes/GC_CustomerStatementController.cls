/*<!--
- @author  CAT FI Perficient
- @date    12 OCT 2022
- @group 
-
- @description
- This class is used for gc_customerStatement lwc component
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 12 OCT 2022     CAT FI Perficient(Prajakta)     		  Initial Creation 
-->*/
public with sharing class GC_CustomerStatementController extends GP_ContractController{
    
    public contract_c__c contDetails {
    get;
    set;
  	}
    
    public String pdfurl {
    get;
    set;
  	}
    
    public static final String CUSTOMER_STATEMENT ='Customer_Statement';
    
    @AuraEnabled
    static public Contract_c__c getContract(Id contractId) {
        contractId = string.escapeSingleQuotes(contractId);
        Contract_c__c contract;
        try {
            list<sObject> contractAccess = AccessControllUtil.AccessCheck(contractId);
            if(contractAccess.size() == 0){
                    throw new AuraHandledException(System.Label.GC_Insufficient_access);
            }
        contract = GC_Utility.getContract(contractId);
        system.debug('Contract is: ' + contract);
        return contract;
        } catch (Exception e) {
            system.debug('exception is: ' + e + ' Trace: ' + e.getStackTraceString());
            return null;
          }
    }
    
    
    public PageReference generateCustomerStatementPDF() {
        try{
            Contract_c__c contract = [SELECT name, Next_Invoice_Date__c, CCAN__c,Country_Code__c, SOURCE__c, Account__r.name, Account__r.CCAN__c FROM contract_c__c WHERE id =: contractId WITH USER_MODE];
            String ebsInstance = [SELECT EBS_Instance__c FROM EBS_Instance__mdt WHERE DeveloperName =: CUSTOMER_STATEMENT WITH USER_MODE].EBS_Instance__c;
            string searchText = '%' + contract.SOURCE__c + '%';
            list<Customer_Statement_Offset__mdt> offsetSettings = [SELECT date_to_offset__c, date_from_offset__c from Customer_Statement_Offset__mdt where source__c LIKE: searchText WITH USER_MODE];
            Date dateFrom = Date.today().addDays(-15);
            Date dateTo = Date.today().addDays(15);
            if (offsetSettings.size()>0 && offsetSettings[0].date_from_offset__c != null){
                dateFrom = Date.today().addDays(integer.valueOf(offsetSettings[0].date_from_offset__c));
            }
            if (offsetSettings.size()>0  && offsetSettings[0].date_to_offset__c != null){
                dateTo = Date.today().addDays(integer.valueOf(offsetSettings[0].date_to_offset__c));
            }    
            Integer dueDay = null;
            if(contract.Next_Invoice_Date__c!=null){dueDay=contract.Next_Invoice_Date__c.day();}
            TA_Country__c country = GC_Utility.getCountrySettings();
            String countryCode;            
            countryCode = country.Country_Code__c;
            if(!String.isBlank(contract.Country_Code__c)){
                countryCode = contract.Country_Code__c;
            }      
            String transactionId;
            transactionId = countryCode+'-'+CUSTOMER_STATEMENT+'-'+contract.name;
            Map<String, Object> paramMapInvoiceReq=new Map<String, Object>{
                            'transactionId'=>transactionId,
                            'accountNumber'=>contract.Account__r.CCAN__c,
                            'dateFrom'=>dateFrom,
                            'dateTo'=>dateTo,
                            'dueDay'=>dueDay,
                            'ebsInstance'=>ebsInstance,
                            'sourceDb' => contract.SOURCE__c,
                            'countryCode' => countryCode
                           };  
            System.debug('paramMapInvoiceReq: '+paramMapInvoiceReq);      
            GC_Web_GetCustomerStatement.WebResponse result = GC_Web_GetCustomerStatement.getCustomerStatementInfo(paramMapInvoiceReq);
            system.debug('result: ' + result);
                             
            if(result.isSuccess == true && result.resp != null && result.resp.customerStatementPDF != null){
                system.debug('@#######'+result.resp.customerStatementPDF);
                
                String linkToDoc;
                Blob data = EncodingUtil.base64Decode(result.resp.customerStatementPDF);
                System.debug('data: '+data);
                string fileName = 'CustomerStatement.pdf'; 
                list<Document> AttachmentsForDeletion=[SELECT id FROM Document WHERE folderId =: UserInfo.getUserId() AND Name =: fileName WITH USER_MODE LIMIT 1];
                //delete AttachmentsForDeletion;
                //Using SYSTEM MODE to upsert the documents since profiles dont have upsert access on Document object and we are pulling the docs using USER_MODE
                Database.delete(AttachmentsForDeletion,System.AccessLevel.SYSTEM_MODE);
                
                Document fileDoc = null;
                fileDoc = new Document();
                fileDoc.name = fileName;
                fileDoc.body = data;
                fileDoc.folderId = UserInfo.getUserId();
                fileDoc.ContentType = 'application/pdf';        
                //upsert fileDoc;
                //Using SYSTEM MODE to upsert the documents since profiles dont have upsert access on Document object and we are pulling the docs using USER_MODE
                Database.upsert(fileDoc,System.AccessLevel.SYSTEM_MODE);
                
                System.debug('file ID: ' + fileDoc.id);
                pdfurl = '/servlet/servlet.FileDownload?file=' + fileDoc.id + '&type=CustomerStatement_pdf';
                
                system.debug('linkToDoc---------------------------------------------'+pdfurl );
                return new PageReference(pdfurl);
            }
           else{
            return new PageReference(Site.getPathprefix() + '/s/exception');
        }
        }
        catch(Exception e){
            String errorMsg = e.getMessage();
            throw new AuraHandledException(ErrorMsg);
        }
    }
    
    @AuraEnabled
    public static string getPathPrefix() {
        String sitePrefix = Site.getPathPrefix();
        System.debug('sitePrefix: '+sitePrefix);
        return sitePrefix;
    }

}