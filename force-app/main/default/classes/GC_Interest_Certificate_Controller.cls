/**
* @File Name : GC_Interest_Certificate_Controller.cls
* @Description :
	This class is used for gc_InterestCertificate lwc component
* @Author : CAT FI Preficient 
* @Last Modified By :
* @Last Modified On : June 19, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | June 19, 2025 |   | Initial Version
**/

public with sharing class GC_Interest_Certificate_Controller {
	public String pdfurl {
    get;
    set;
  	}
    public static final String CUSTOMER_STATEMENT ='Customer_Statement';
	@AuraEnabled
    static public Contract_c__c getContract(Id contractId) {
        Contract_c__c contract;
        try {
            list<sObject> contractAccess = AccessControllUtil.AccessCheck(contractId);
            if(contractAccess.size() == 0){
                    throw new AuraHandledException(System.Label.GC_Insufficient_access);
            }
        contract = GC_Utility.getContract(contractId);
        return contract;
        } catch (Exception e) {
            system.debug('exception is: ' + e + ' Trace: ' + e.getStackTraceString());
            return null;
          }
    }
	

	public PageReference getInterestCertificate(){
	try{
        Id contractId = ApexPages.currentPage().getParameters().get('contractId'); 
        string startDateFrom = ApexPages.currentPage().getParameters().get('startDate');
        string endDateTo = ApexPages.currentPage().getParameters().get('endDate');
        list<sObject> contractAccess = AccessControllUtil.AccessCheck(contractId);
        if(contractAccess.size() == 0){
                    throw new AuraHandledException(System.Label.GC_Insufficient_access);
        }
        Contract_c__c contract = [SELECT name,CCAN__c,Country_Code__c, SOURCE__c, Account__r.name, Account__r.CCAN__c FROM contract_c__c WHERE id =: contractId WITH USER_MODE];
        String ebsInstance = [SELECT EBS_Instance__c FROM EBS_Instance__mdt WHERE DeveloperName =: CUSTOMER_STATEMENT WITH USER_MODE].EBS_Instance__c;
        
        List<Letter_Reference_Table__mdt> refClassList = [
                select Letter_Name__c, Class__c, Letter_Code__c, Country_Code__c, Company_Code__c, Is_Audit__c, Letter_Description__c, Manual_Fields__c
                from Letter_Reference_Table__mdt 
                where Letter_Name__c = :'IN_InterestCertificate_Letter' WITH USER_MODE
                limit 1
        ];
        TA_Country__c country = GC_Utility.getCountrySettings();
            String countryCode;            
            countryCode = country.Country_Code__c;
            if(!String.isBlank(contract.Country_Code__c)){
                countryCode = contract.Country_Code__c;
            }      
            String transactionId;
            transactionId = countryCode+'-'+CUSTOMER_STATEMENT+'-'+contract.name;
            Map<String, Object> paramMapInterestletterReq =new Map<String, Object>{
                            'transactionId'=>transactionId,
                            'accountNumber'=>contract.Account__r.CCAN__c,
                            'dateFrom'=>startDateFrom,
                            'dateTo'=>endDateTo,
                            'ebsInstance'=>ebsInstance,
                            'sourceDb' => contract.SOURCE__c,
                            'countryCode' => countryCode,
                            'letterCode' =>refClassList[0].Letter_Code__c
                           };  
                               
            GC_Web_GetCustomerStatement.WebResponse result = GC_Web_GetCustomerStatement.getCustomerStatementInfo(paramMapInterestletterReq);
            if(result.isSuccess == true && result.resp != null && result.resp.customerStatementPDF != null){
                Blob data = EncodingUtil.base64Decode(result.resp.customerStatementPDF);
                string fileName = 'CustomerStatement.pdf'; 
                list<Document> AttachmentsForDeletion=[SELECT id FROM Document WHERE folderId =: UserInfo.getUserId() AND Name =: fileName WITH USER_MODE LIMIT 1];
                Document fileDoc = null;
                fileDoc = new Document();
                fileDoc.name = fileName;
                fileDoc.body = data;
                fileDoc.folderId = UserInfo.getUserId();
                fileDoc.ContentType = 'application/pdf';        
                Database.upsert(fileDoc,System.AccessLevel.SYSTEM_MODE);
                pdfurl = '/servlet/servlet.FileDownload?file=' + fileDoc.id + '&type=CustomerStatement_pdf';  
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