/*
 * This is for VAT Schedule 
*/
public class GC_VAT_ScheduleController {
    private static GP_PDF_Utility toolkit = new GP_PDF_Utility();
    @AuraEnabled
    static public Contract_c__c getContract(String contractId) {
        list<sObject> accCheck = AccessControllUtil.AccessCheck(contractId);
        if (accCheck.size() > 0){
            Contract_c__c contract = [
                SELECT Id, Name, Account__r.Name, Source__c, Branch__c, Oldest_Reportable_Open_Billable_Date__c, Branch_Code__c, Country_Code__c, CurrencyIsoCode, Active_Assets__c, Product_Name__c, Next_Invoice_Date__c, Invoice_Lead_Days__c
                FROM Contract_c__c
                WHERE Id = :contractId
                WITH USER_MODE LIMIT 1
            ];
            return contract;

        }else {
            System.debug('Access check : Insufficient Access');
        }
       
        return null;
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
    static public String generateLetter(String contractId) {
        String result;
        String blobData;
        Map<String, String> successResult;
        GC_WebService_VATSchedule.documentResponse wsresponse;
        GC_WebService_VATSchedule.Letter letterRequest = new GC_WebService_VATSchedule.Letter();
        GC_WebService_VATSchedule.VATSchedule scheduleRequest;
        list < GP_CountrySettings__c > vals = GP_CountrySettings__c.getall().values();
        vals.sort();
        Contract_c__c contDetails = getContract(contractId);
        for (GP_CountrySettings__c con: vals) {
            System.debug('con = ' + con.GP_Country_Code__c + ' condetails = ' + contDetails.Country_Code__c);
            
            if (con.GP_Country_Code__c == contDetails.Country_Code__c) {
                letterRequest.RequestId = '' + System.currentTimeMillis();
                letterRequest.CompanyCode = con.GP_CompanyCode__c;
                letterRequest.CountryCode = con.GP_Country_Code__c;
                //letterRequest.RequestYear = requestYear;
                letterRequest.ebsInstance = GP_Properties__c.getInstance('GP VAT schedule url').value__c;
                
                scheduleRequest = new GC_WebService_VATSchedule.VATSchedule();
                scheduleRequest.ContractNumber = contDetails.name;
                scheduleRequest.OperatingUnit = contDetails.Source__c;
                if(String.isNotBlank(con.GP_LetterCode__c)){
                    for (String lang: con.GP_LetterCode__c.split(';')) {
                        if (lang != null) {
                            String[] lcode = lang.split('~');
                            if (lcode[0] == UserInfo.getLocale())
                                letterRequest.LetterCode = lcode[1];
                        }
                    }
                }
                //system.debug('########## Web service Request ##################' + letterRequest.RequestId + '#' + letterRequest.LetterCode + '#' + letterRequest.CompanyCode + '#' + letterRequest.CountryCode);
            }
        }
        GC_WebService_VATSchedule.VATScheduleLetterRequestType request = new GC_WebService_VATSchedule.VATScheduleLetterRequestType();
        request.Letter = letterRequest;
        request.VATSchedule = scheduleRequest;
        system.debug('############### Web service Request #############' +request );
        wsresponse = getLetterDocument(request);
        system.debug('############### Web service Response #############' +wsresponse );
        String pageURL = GP_Properties__c.getInstance('GP_Exception').Long_Value__c;
        String errMsg = (letterRequest.CountryCode =='UK' || letterRequest.CountryCode =='IE' || letterRequest.CountryCode =='GB')? Label.GC_VAT_Schedule_ErrorMsg : '';
        if (wsresponse != null){
            result = toolkit.getError(wsresponse);
            System.debug('!!result!! ' + result);
            if (wsresponse == null || result != null) { //Failure
                doException(pageURL,errMsg);
            } else if (wsresponse != null || result == null) {
                System.debug('!!Success - Write an attachment!! ' + wsresponse);
                successResult = toolkit.getScheduleAttachment(wsresponse);
                system.debug('**successResult**'+successResult);
                if(successResult.isEmpty()){
                   doException(pageURL,errMsg); 
                }
                  
                Blob data;
                for (String docKey : successResult.keySet()) {
                  data = EncodingUtil.base64Decode(successResult.get(docKey));
                }

                if(data == null){
                    doException(pageURL,errMsg);
                }else{
                    pageURL = EncodingUtil.base64Encode(data);
                }

                return pageURL;
            }
        }else{
            doException(pageURL,errMsg);
        }
        
        return null;
    }
    
    public static void doException(String pageURL,String errMsg){
        System.debug('In Error |pageURL :'+errMsg);
        if(String.isNotBlank(errMsg)){
            pageURL = pageURL+ '?errMsg=' + errMsg;
        }
        System.debug('**pageURL**'+pageURL);
        throw new AuraHandledException(pageURL);    
    }
    public static GC_WebService_VATSchedule.documentResponse getLetterDocument(GC_WebService_VATSchedule.VATScheduleLetterRequestType letterReq) {
        GC_WebService_VATSchedule.documentResponse response = null;        
        GC_WebService_VATSchedule.iib_APP_EBS_getVATScheduleLetterSFDCSOAP service = new GC_WebService_VATSchedule.iib_APP_EBS_getVATScheduleLetterSFDCSOAP();
        service.timeout_x=120000;
        try {
            system.debug('letterReq'+letterReq);
            response = service.getVATScheduleLetter(letterReq);
            system.debug('response'+response);            
        } catch (Exception e) {
            system.debug('response'+response);            
            system.debug('Schedule Letter Webservice Exception ' + e);
        }        
        return response;
    } 
}