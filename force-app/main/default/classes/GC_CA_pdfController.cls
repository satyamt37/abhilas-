//Cat Card - MCF Cat Card User, Internal Users only - Statements, Invoices PDF View
public with sharing class GC_CA_pdfController extends GC_CA_DomainLayer {
    
    public String pdfBase64 { get; private set; }
    
    public GC_CA_pdfController() {
     
    }

    public void generatePdf(){
        String cardNumber; 
        String stmtId;
        //81624
        if(ApexPages.currentPage().getParameters().containsKey('AccountStatement')){
            String encryptedData = EncodingUtil.urlDecode(ApexPages.currentPage().getParameters().get('AccountStatement').escapeHtml4(), 'UTF-8');
            // Fix Base64 encoding issue where + becomes space during URL decode
            encryptedData = encryptedData.replace(' ', '+');
            String decryptedString = MCF_EncryptionUtility.decryptAndValidateToken(encryptedData);
            // Parse the JSON string back to an object if necessary
            Map<String, Object> payloadMap = (Map<String, Object>) JSON.deserializeUntyped(decryptedString);
            // Extract and cast the values
            cardNumber = payloadMap.containsKey('cardNumber') ? (String) payloadMap.get('cardNumber') : null;
            stmtId = payloadMap.containsKey('stmtId') ? (String) payloadMap.get('stmtId') : null;
        } else {
            cardNumber = String.escapeSingleQuotes(ApexPages.currentPage().getParameters().get('cardNo').escapeHtml4());
            stmtId = String.escapeSingleQuotes(ApexPages.currentPage().getParameters().get('statementId').escapeHtml4());
        }
      System.debug('cardNumber: '+cardNumber);
      System.debug('stmtId: '+stmtId);
       // pdfBase64='';
        //80214 - Added withsharing to class level and checking user has access to account by using USER_MODE.
       List<Account> accounts = [SELECT Id FROM Account WHERE CCAN__c =: cardNumber WITH USER_MODE];
        try{  
            if(cardNumber !=null && stmtId != null && !accounts.isEmpty()){
                if (!Pattern.matches('\\d+', String.escapeSingleQuotes(cardNumber)) || stmtId.containsIgnoreCase('.') || stmtId.containsIgnoreCase('/')|| stmtId.containsIgnoreCase('%')) {
                    System.debug('Do Nothing');
                }//09_26_4B_BC_900_Fix
                else {
                    Map<String, Object> paramMap=new Map<String, Object>();
                    paramMap.put('cardNumber', String.escapeSingleQuotes(cardNumber));
                    paramMap.put('statementId',String.escapeSingleQuotes(stmtId));
                    //85786 Heap Size fix - populates pdfBytes from API service response.
                    pdfBase64 = GC_CA_Web_GetStmtDocData.getStmtDocDataById(paramMap);
                }
            }
            
           
        }
        catch(Exception e){
            System.debug('In  catch');
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'generatePdf','');
            throw new AuraHandledException(e.getMessage());
        }
    } 
}