/*****************************************************************
* Created Date : June 17, 2015 
* Created By : Infosys Limited
* Class Name : TA_Cls_Web_insertAccount
* Version : v1.0
* Description : This class is used to handle the rest API Requests from
*               Financial Quote Web App to insert Prospect Accounts
into the system.        
******************************************************************/

public with sharing class TA_Cls_Web_insertAccount{
    public inherited sharing class Request{
        public String firstName;
        public String lastName;
        public String accountName;
        public String businessType;
        public String DBA;
        public String billingStreet;
        public String billingCity;
        public String billingPostalCode;
        public String billingCountry;
        public String billingState;
        public String phone;
        public String mobilePhone;
        public String email;
        public String siren;
    }
    
    /************************************************************
    * Name             : insertAccount
    * Description      : Http Post rest method.
    *                    Creates a new prospect Account with the 
    *                    relevant details from Transactional Mobile App.         
    * Input Parameters : accDetailsRequest  
    * Return           : AccountResponse
    ************************************************************/   
    public static List<Response>  insertAccount(List<Request> req){
        Response resp = new Response();
        List<Response> res = new List<Response>();
        
        Map<String,String> statesMap = new Map<String,String>();
        GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(System.AccessLevel.USER_MODE);
        Request usrRequest = req[0];
        try{
            
            for(TA_Country__c tac: [SELECT id,Name,Country_Code__c,(SELECT id,Name,Abbreviation__c FROM State_or_Territory__r) FROM TA_Country__c WHERE Country_Code__c = :usrRequest.billingCountry WITH USER_MODE]){
                for(State_or_Territory__c st: tac.State_or_Territory__r){
                    statesMap.put(st.Name,st.Abbreviation__c);
                }
            }
            
            String prntDlrAcntId = CP_Utility.isDealerPortalUser() ? TA_Cls_GenericUtility.getDealerParentAccount() : null;   
            System.debug('prntDlrAcntId---------->' + prntDlrAcntId);
            Account acc = new Account();
            if(prntDlrAcntId == null){
                Id recType = TA_Cls_GenericUtility.getRTypeIdAccounts().get('Prospect Account Type');
                acc.RecordTypeId = recType;
            }
            if(!String.isBlank(usrRequest.accountName))
                acc.Name = usrRequest.accountName;
            if(!String.isBlank(usrRequest.firstName) || !String.isBlank(usrRequest.lastName))
                acc.Customer_Contact_Name__c = usrRequest.firstName+' '+usrRequest.LastName; 
            if(!String.isBlank(usrRequest.accountName))
                acc.Phone = usrRequest.Phone;    
            if(!String.isBlank(usrRequest.mobilePhone))
                acc.Customer_Contact_Phone__c = usrRequest.mobilePhone;
            if(!String.isBlank(usrRequest.email))
                acc.Contact_Email__c = usrRequest.email;
            if(!String.isBlank(usrRequest.billingStreet))
                acc.BillingStreet = usrRequest.billingStreet;
            if(!String.isBlank(usrRequest.billingCity))
                acc.BillingCity = usrRequest.billingCity;
            if(!String.isBlank(usrRequest.billingPostalCode))
                acc.BillingPostalCode = usrRequest.billingPostalCode;
            if(statesMap.get(usrRequest.billingState)!=null)
                acc.BillingState = statesMap.get(usrRequest.billingState);//usrRequest.billingState;    
            if(!String.isBlank(usrRequest.BillingCountry))
                acc.BillingCountry = usrRequest.billingCountry;
            if(!String.isBlank(usrRequest.businessType))
                acc.Business_Type__c = usrRequest.businessType;
            if(!String.isBlank(usrRequest.DBA))
                acc.Doing_Business_As_if_any__c = usrRequest.DBA;
            if(prntDlrAcntId <>null)      //IF A DEALER USER THEN ADD THE PARENT DEALER ON THE PROSPECT ACCOUNT CREATED
                acc.Dealer_Account__c = prntDlrAcntId;
            system.debug(' QWERTY usrRequest.siren'+usrRequest.siren);
            acc.Federation_Id__c = usrRequest.siren;
            system.debug(usrRequest.billingCountry);
            
            if(usrRequest.billingCountry != null){
                TA_CountryCode__c mc = TA_CountryCode__c.getValues(TA_Cls_GenericUtility.getCountry(usrRequest.billingCountry));
                if(mc.Country_Code__c != null)
                    acc.Billing_Country_OCA__c = mc.Country_Code__c;
            }
            
            
            //POPULATE THE COUNTRY ON THE PROSPECT ACCOUNT BASED ON USER's LOCALE BE IT INTERNAL OR EXTERNAL USER
            acc.Account_Country__c = TA_Cls_GenericUtility.getCountryCode(UserInfo.getLocale());             
            try{
                acc.BillingCountry = TA_Cls_GenericUtility.getCountry(usrRequest.billingCountry);
                system.debug(' acc.BillingCountry : '+ acc.BillingCountry );
            }
            catch(Exception e)
            {
                system.debug(e);
            }
            system.debug('###############'+acc);
            List<Database.SaveResult> updateResult;
            try{
                updateResult = ssv.doInsert(acc);
            }catch(Exception e){
                system.debug( e.getMessage());
            }
            for(Database.SaveResult dsr : updateResult){
                if(dsr.isSuccess()){             //RECORD SUCCESSFULLY INSERTED
                    resp.success = true;
                    resp.message = 'Record inserted and shared successfully';
                    resp.accId = dsr.getId();
                    resp.address = acc.billingStreet;
                    resp.province = acc.billingCity;
                } 
                else{                            //RECORD INSERTED
                    resp.success = false;
                    resp.message = 'Record not inserted.';
                    for(Database.Error error : dsr.getErrors()){
                        resp.message += error.getMessage();
                    }
                }
            }
        }
        catch(Exception e){                   //EXCEPTION HANDLING 
            resp.success = false;
            resp.message = 'Exception :'+e.getMessage()+e.getLineNumber();    
        }
        res.add(resp);
        return res;
    }    
    
    //WRAPPER CLASS FOR RESPONSE
    public inherited sharing class Response{
        public String accId;
        public Boolean success;
        public String message;
        public String address;
        public String province;   
    }
}