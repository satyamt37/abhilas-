@RestResource(urlMapping='/AccountVPPupdate/*')
global with sharing class GC_CA_AccountNumberUpdate {
    @HttpPost
    global static ResponseClass doPost() {
        string requestBody = RestContext.request.requestBody.toString();
        accountWrapper accDetails = (accountWrapper) System.JSON.deserialize(requestBody, accountWrapper.class);
        String RequestStatus = '';
        String MessageCode = '';
        String Message = '';
        system.debug('**accDetails**'+accDetails);
        try{
            Account acc = new Account();
            acc.Id = accDetails.accountId;
            if(accDetails.accountNumber != null && accDetails.accountNumber != ''){
                acc.VAN__c = accDetails.accountNumber;
                acc.ACCOUNT_EXT_ID__c = 'PORTAL_VA_'+accDetails.accountNumber;
                acc.Error_Messages__c = requestBody;
                RequestStatus = 'SUCCESS';
                MessageCode = '200';
                Message = 'Account Updated Successfully';
                
            }else{ 
                acc.Error_Messages__c = requestBody;
                if(accDetails.errorText == null || accDetails.errorText == ''){
                    acc.TYSYS_Callout__c = false;
                }
                RequestStatus = 'FAILED';
                MessageCode = '300.1';
                Message = 'Error Message from TSYS';
            }
            update acc;
            return getResponse(RequestStatus,MessageCode,Message);
        }catch(exception e){
            if(e.getMessage().contains('UNABLE_TO_LOCK_ROW')){
            	return getResponse('FAILED', '300.2',e.getMessage());    
            }else{
            	return getResponse('FAILED', '300',e.getMessage());    
            }
            
        }
    }
    
    public static ResponseClass getResponse(String RequestStatus,String MessageCode,String Message){
        ResponseClass RC = new ResponseClass();
        RC.RequestStatus  = RequestStatus;
        RC.MessageCode = MessageCode;
        RC.Message = Message;
        return RC;
    } 
    global class ResponseClass{
        public string RequestStatus;
        public String MessageCode;
        public String Message;
    }
    global class accountWrapper{
        global string accountNumber;
        global string accountId;
        global string status;
        global string title;
        global string detail;
        global string errorText;
    }
}