public with sharing class PushtoCS {
	 @AuraEnabled
    public static wrapData  OnloadReq(ID recId) {
        list<sObject> sObj = AccessControllUtil.AccessCheck(recId);
        if(sObj == null || sObj.isEmpty() ){
            system.debug('No access');
            return null;
        }
        system.debug('recId=='+recId);
        WrapData obj = new WrapData();
        Opportunity opp = new opportunity();
        opp =[select id,CS_Transaction_ID__c from opportunity where id=:recId];
        if(opp.CS_Transaction_ID__c != null)
        {
            obj.IsError = true;
            obj.strMsg ='You can not perform this opertaion!';
        }
        else
        {
            string result = CS_SF2CS_Create.SFtoCSOpp(recid,'SFDC_OCA',null);
			//sforce.apex.execute("CS_SF2CS_Create", "SFtoCSOpp",{oppId: reqId, source: "SFDC_OCA",quoteId: ""}); 
			
			 obj.IsError = false;
            //obj.strMsg ='success!';
            obj.strMsg =result;
        }
        return obj;
        
            
    }
    
     @AuraEnabled
    public static wrapData  CreateOpportunity(ID recId) {
        list<sObject> sObj = AccessControllUtil.AccessCheck(recId);
        if(sObj == null || sObj.isEmpty() ){
            system.debug('No access');
            return null ;
        }
        system.debug('recId======'+recId);
        WrapData obj = new WrapData();
        Online_Credit_Application__c creditApplication = new Online_Credit_Application__c();
        creditApplication =[select id,Account__r.Name,recordtypeid,Account__r.ShippingCountry,Account__r.BillingCountry,
        Dealer_Email__c,TM_Email__c,Account__r.Customer_Classification__c,
        Account__r.Customer_Contact_Name__c,Are_you_oca_owner__c ,Equipment_Model__c,
        Business_Contact__r.Email,Business_Contact__r.FirstName,
        Business_Contact__r.lastname,Account__c,Dealer_Name__c,Business_Contact__c,Business_Type__c,
        CurrencyIsoCode,Product__c,Product_Price__c,Used_or_New__c from Online_Credit_Application__c
         where id=:recId WITH user_mode];
        List<Online_Credit_Application_Owner__c> ocaOwners = new List<Online_Credit_Application_Owner__c>();
       ocaOwners =[SELECT Id, Name, Online_Credit_Application__c, Submitter_has_Owner_Information__c, Middle_Name__c, 
                        of_Ownership__c, Annual_Income__c, Home_Owner__c, Date_of_Birth__c, Net_Worth__c, Social_Security_Number__c,
                        Drivers_Licence_Number__c, Drivers_License_Country__c, Drivers_License_State__c,Country_of_Birth__c,Gender__c,
                        Mortgage__c,Nationality__c,Position_of_Occupation__c,Previous_Home_City__c,Previous_Home_Country__c,
                        Previous_Home_Postal_Code__c,Previous_Home_State__c,Previous_Home_Street__c,Property_Value__c,State_of_Birth__c,
                        Total_Net_Personal_Assets__c, Total_Net_Personal_Liabilities__c, Signed__c, Net_Income__c,
                        Contact__c, Contact__r.Name, Contact__r.FirstName, Contact__r.LastName,Contact__r.Second_Last_Name__c, Contact__r.Email,
                        Contact__r.Phone, Contact__r.MailingCountry, Contact__r.MailingStreet, Contact__r.MailingCity,
                        Contact__r.MailingState, Contact__r.MailingPostalCode, Contact__r.Years_As_Owner__c, is_Primary__c,
                      //  Encrypted_String__c, 
                        Primary_Applicant_Name__c,Is_this_a_mobile_phone__c, Are_you_a_Homeowner__c, Have_you_resided_at_this_address_for_3__c, User_Locale__c, 
                        Business_Email__c, CS_Relationship_Type__c, Co_Applicant_Type__c
                        FROM Online_Credit_Application_Owner__c where Online_Credit_Application__c=:recId WITH user_mode ];
        system.debug('ocaOwners=='+ocaOwners);
           system.debug('creditApplication=='+creditApplication);
        try{
            // list<sObject> sObj1 = AccessControllUtil.AccessCheck(creditApplication.Id);
            // if(sObj1 == null || sObj1.isEmpty() ){
            //     system.debug('No access');
            //     return null ;
            // }
        GC_OCA_DetailController.OCAInformationWrapper result = GC_OnlineCreditAppController.submitApplication(creditApplication,ocaOwners);
			//sforce.apex.execute("CS_SF2CS_Create", "SFtoCSOpp",{oppId: reqId, source: "SFDC_OCA",quoteId: ""}); 
			system.debug('result=='+result);
			 obj.IsError = false;
            //obj.strMsg ='success!';
            obj.strMsg ='Opportunity Created!';
        }
        catch(Exception e){
             obj.IsError = true;
            //obj.strMsg ='success!';
            obj.strMsg ='Internal Error';
        }
        return obj;
        
            
    }
     public class WrapData{
        @AuraEnabled public boolean IsError;
        @AuraEnabled public string strMsg;
      
        public WrapData()
        {
            IsError = false;
            strMsg ='';
           
        }
    }
}