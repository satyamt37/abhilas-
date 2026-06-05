/* This is a controller class for GC_DirectDebit Lightning component that is used to allow community users set up
Direct Debit for their payment. The page accept Bank account information detials, validates the format of the entrees and 
finally creates a Case for the appropriate customer service queue so that the setup can be completed. */
public with sharing class GC_DirectDebitController {

    /**
    *
    * @description This method is called when the page initializes for the first time and accepts paramters that are passed
    * to the page as url query parameters
    *
    * @param contractId the salesforce Id of the Contract if the setup is for a single contract
    * @param contractIds the ist of contract Ids if the setup is for multiple contracts
    * @param changeBank a boolean that represents if it is an update to an existing setup(true) or it is a new enrollment (false)
    *
    * @return a InitializationWrapper object that contains data uses to initialize the page
    *
    */
    @AuraEnabled
    public static InitializationWrapper getInitializationData(string contractId, string contractIds, string changeBank){
        InitializationWrapper wrapper = new InitializationWrapper();
        try{
            wrapper.userLocale = UserInfo.getLocale();
            wrapper.contractIds = !String.isBlank(contractIds) ? contractIds : contractId;

            if(!String.isBlank(changeBank))
            {
                wrapper.changeBank = Boolean.valueof(changeBank);
            }
            else
            {
                wrapper.changeBank = false;
            }

            if(contractId != null)
            {
                list<sObject> accCheck = AccessControllUtil.AccessCheck(contractId);
                if (accCheck.size()> 0){
                    wrapper.contract = [SELECT id,Name,Account__r.Id,Direct_Debit__c,Account__r.Name FROM Contract_c__c WHERE id=:accCheck[0].Id WITH USER_MODE];
                }                
            }

            wrapper.currentUser = [SELECT id,Email,Name,Phone,contactid,Contact.Accountid,Contact.Account.Name FROM User where id=:Userinfo.getUserid() WITH USER_MODE];
            wrapper.isSuccess = true;
        }
        catch(Exception ex){
            wrapper.isSuccess = false;
            wrapper.message = system.Label.GP_Unable_to_process;
        }
        return wrapper;

    }

    /**
    *
    * @description Creates a Case for Customer Support Team so that Direct Debit is setup.
    *
    * @param payorAccountNumberEncrypted the encrypted Bank Account Number
    * @param payorConfirmAccountNumberEncrypted the encrypted Confirm Bank Account Number
    * @param payorName the name of the Bank Account Holder
    * @param payorBankName the name of the bank
    * @param payorTransitRoutingNumber the routing number for the account
    * @param contractName the name of the Contract if the setup is for a single contract
    * @param contractAccountId the Salesforce Id of the Contract if the setup is for a single Contract
    * @param contractIds the ist of contract Ids if the setup is for multiple contracts
    * @param changebank a boolean that represents if it is an update to an existing setup(true) or it is a new enrollment (false)
    * @param specialInstructions special instrcutions for the setup
    *
    * @return a GC_Utility.DetailedResponse object that reflects the success/failure of the case creation and any associated messages
    * security reviewed, these arguments doesn't need to be sanitized
    */

    @AuraEnabled
    public static GC_Utility.DetailedResponse submit(string payorAccountNumberEncrypted, string payorConfirmAccountNumberEncrypted,
            string payorName, string payorBankName, string payorTransitRoutingNumber, string contractName,
            string contractAccountId, string contractIds, boolean changebank, string specialInstructions)
        
    {
        GC_Utility.DetailedResponse response = new GC_Utility.DetailedResponse();
        try{
          
            
            if(Schema.sObjectType.Case.isCreateable()){
                
            

            string payorAccountNumber = GC_Utility.decryptParameters(payorAccountNumberEncrypted);
            string payorConfirmAccountNumber = GC_Utility.decryptParameters(payorConfirmAccountNumberEncrypted);

            String paynam = payorName.replace(' ','');
            String bankName= payorBankName.replace(' ','');
            if(payorAccountNumber != payorConfirmAccountNumber){
                response.isSuccess = false;
                response.message = system.Label.Account_number_mismatch_checking;
                return response;
            }

            string country = GC_Utility.currentUser.Portal_Country__c != null ? GC_Utility.currentUser.Portal_Country__c : GC_Utility.currentUser.Country__c;


            String srOwner = getSROwner(country);

            string queueId = findCaseQueue(srOwner.replace('-', '_'));

            String Case_Portfolio_Management =  [Select Id from RecordType where sObjectType ='Case' AND DeveloperName=:'Portfolio_Management' ].ID;

            String achdetails = 'Name: '+payorName+'\r\n';
            achdetails += 'Bank: '+payorBankName+'\r\n';
            achdetails += 'Routing #: '+payorTransitRoutingNumber+'\r\n';
            achdetails += 'Account #: '+payorAccountNumber;

            String des = GC_Utility.currentUser.Name+'\r\n';
            if(!String.isBlank(GC_Utility.currentUser.phone))
            {
                des += GC_Utility.currentUser.Phone +'\r\n';
            }
            des += GC_Utility.currentUser.Email +'\r\n';
          /*  if(!String.isBlank(contractName))
            {
                des += 'Contract Number: '+ contractName + '\r\n';
            }*/
            if(!String.isBlank(contractIds))
            {
                des += 'Contract Number: '+ contractIds + '\r\n';
            }
            if(changebank == true)
            {
                des +='Change Bank Account';
            }
            else
            {
                des +='Enroll for Direct Pay';
            }

            if (!String.isBlank(specialInstructions))
            {
                des += '\r\n'+'******** Special Instructions Below ****************'+'\r\n';
                des +=  specialInstructions+'\r\n';
            }

            Case c = new Case();
            if(String.isNotBlank(contractName) && String.isNotBlank(contractAccountId))
            {
                c.AccountId = contractAccountId;
            }
            else if(!String.isBlank(contractIds) && GC_Utility.currentUser.Contactid!=null && GC_Utility.currentUser.Accountid!=null)
            {
                c.Accountid = GC_Utility.currentUser.Accountid;
            }
            c.Subject = 'Direct Debit Request';
            c.Ownerid = queueId;
            c.Type = 'Cash Apps Instructions';
            c.Sub_Type__c = 'Direct Debit/WU – US';
            c.Sub_Type_1__c = 'DD Authorization Form';
            c.Date_Due__c = System.Today();
            c.Origin = 'Portal';
            c.Country__c = country;
            c.Office__c = 'NABC';
            c.Description = des;
            c.Business_Division__c = 'Customer Relations';
            c.RecordTypeid = Case_Portfolio_Management;
            c.Transit_Routing_Number__c = payorTransitRoutingNumber;
            c.Account_Number__c = payorAccountNumber;
            c.Confirm_Account_Number__c = payorConfirmAccountNumber;
            c.BankName__c = payorBankName;
            c.Name_on_Account__c = payorName;
            //c.Contactid = GC_Utility.currentUser.Contactid;
            c.ACH_Details__c = achdetails;
            c.Bank_Account_Number__c = payorAccountNumber;
            Insert as User c;              
            response.isSuccess = true;
            }
            else{
                
            response.isSuccess = false;
            response.message = system.Label.GP_Unable_to_process;
                
            }

           
        }catch(Exception ex){
            response.isSuccess = false;
            response.message = system.Label.GP_Unable_to_process;
            system.debug('directDebitexception'+ ex.getMessage());
        }
        return response;

    }


    private static string findCaseQueue(string Owner){
        if(!Test.isRunningTest())
        {
            Group groupRec = [Select Id From Group Where type ='Queue' and DeveloperName = :Owner ];
            return  groupRec.Id;
        }else
        {
            return [Select Id From Group Where type ='Queue' and DeveloperName = 'CBC_CUSTREL' ].Id;
        }
    }

    private static String getSROwner(String countryCode) {
        TA_Country__c countrySetting = [select GP_Customer_Relations_Queue__c, GP_Enroll_Direct_Debit_Queue__c
        from TA_Country__c
        where Country_Code__c = : countryCode limit 1];

        if(countrySetting.GP_Enroll_Direct_Debit_Queue__c != null){
            return countrySetting.GP_Enroll_Direct_Debit_Queue__c;
        }
        else{
            return countrySetting.GP_Customer_Relations_Queue__c;
        }

    }

    public class InitializationWrapper {
        @AuraEnabled
        public Contract_c__c contract {get;set;}
        @AuraEnabled
        public String contractIds {get;set;}
        @AuraEnabled
        public string userLocale {get;set;}
        @AuraEnabled
        public boolean isSuccess {get;set;}
        @AuraEnabled
        public string message {get;set;}
        @AuraEnabled
        public boolean changeBank {get;set;}
        @AuraEnabled
        public User currentUser {get;set;}
    }

}