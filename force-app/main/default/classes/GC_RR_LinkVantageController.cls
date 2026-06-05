/*
* Author:Sanfiya Begum (Perficient)
* Year: 2023
* Description : This class used in the functionality of Enroll and Manage Cat vantage
* 
*/
public with sharing class GC_RR_LinkVantageController extends GC_CA_DomainLayer{
    @AuraEnabled
    public static String getCCID() {
        String ccid;
        Id currentuserid = GC_Utility.currentUser.Id;
        User u = [SELECT ID, ccid__C, Cat_Affiliation_Class__c, Cat_Affiliation_Code__c, Cat_Affiliation_Org_Code__c, Cat_Top_Level_Organization_Code__c, Company_Associated_in_B2C__c FROM User Where ID =: currentuserid WITH USER_MODE];
                ccid = u.Cat_Affiliation_Org_Code__c;
                system.debug(ccid + 'ccid');
        
        return ccid;
    }
    @AuraEnabled 
    public static List<String> getEnrollOrgnizationDetails(String ccid){
        List< String> enrlResult =New  List<String>();
        try{ 
            String businessname='';                       
           GC_RR_Web_Enroll_CCID_API.WebResponse getenroll= New GC_RR_Web_Enroll_CCID_API.WebResponse();
           List<GC_RR_Web_Enroll_CCID_API.customerAddresses> cda= New List<GC_RR_Web_Enroll_CCID_API.customerAddresses>();
           GC_RR_Web_Enroll_CCID_API.CustomerOrganizationDetails cod = New GC_RR_Web_Enroll_CCID_API.CustomerOrganizationDetails();
            getenroll= GC_RR_Web_Enroll_CCID_API.getEnrollOrgDetails(ccid);
            //System.debug('check 22 '+getenroll);
            if(getenroll.isSuccess==true)
            {
                cod=getenroll.resp.customerOrganizationDetails;//1
                cda=getenroll.resp.customerAddresses;//5
                // enrlResult.add('successfully data ');
                if(cod!=null)
                {
                    businessname= cod.customerOrganizationBusinessName;
                    enrlResult.add(businessname);
                }
                if(cda!=null && cda.size()>0)
                {
                    String address1 = cda[0].address1;
                    enrlResult.add(address1);
                    String cityname= cda[0].cityName;
                    enrlResult.add(cityname);
                    String stateName= cda[0].stateOrProvinceCode;
                    enrlResult.add(stateName);
                    String postalcode= cda[0].postalCode;
                    enrlResult.add(postalcode);
                    String countrycode= cda[0].countryCode;
                    enrlResult.add(countrycode);
                }
            }
            else if(getenroll.isSuccess==false)
            {
                enrlResult.add('false');
            }
            //System.debug('enroll result data '+enrlResult);
            return enrlResult;
        }
        catch(Exception e)
        {
            System.debug(Logginglevel.ERROR, e.getMessage());
            throw new AuraHandledException(e.getMessage());
        }
    }
    @AuraEnabled 
    public static string CheckingExistingLoyaltyAccountBeforeCreation(){
       // List<AccountContactRelation> AccountContactList = New List<AccountContactRelation>();
        List<Account> AccountList = New List<Account>();
        String ccidCreation;
        Id currentuserid = GC_RegistrationUtil.currentUser.Id;
        String currentuserCountry='';
        User u = [SELECT ID, ccid__C, Cat_Affiliation_Class__c, Cat_Affiliation_Code__c, Cat_Affiliation_Org_Code__c, Cat_Top_Level_Organization_Code__c, Company_Associated_in_B2C__c,Portal_Locale__c,Portal_Country__c FROM User Where ID =: currentuserid WITH USER_MODE];
        ccidCreation = u.Cat_Affiliation_Org_Code__c;
        currentuserCountry=u.Portal_Country__c;
        TA_Country__c settings = GC_CA_Utility.getCountrySettings(currentuserCountry);
        string LoyaltyStatusResult='';
        Id contactid = GC_RegistrationUtil.currentUser.ContactId;
        //AccountContactList=[select Id,AccountId,ContactId from AccountContactRelation where ContactId =:contactid];
        Id LoyaltyAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Loyalty_Account_Type').getRecordTypeId();
        if(currentuserCountry==settings.Country_Code__c)
        {
        AccountList=[Select Id,Name,SOURCE__c,RR_Loyalty_Account_Status__c,RR_Loyalty_Account_ID__c,recordtype.name,recordtype.Id from Account where RR_CCID__c=:ccidCreation AND recordtype.Id =:LoyaltyAccountRecordTypeId AND SOURCE__c =: settings.GC_RR_Source_DB__c WITH USER_MODE];
        }
       if(currentuserCountry==settings.Country_Code__c)
        {
            AccountList=[Select Id,Name,SOURCE__c,RR_Loyalty_Account_Status__c,RR_Loyalty_Account_ID__c,recordtype.name from Account where RR_CCID__c=:ccidCreation AND recordtype.Id =:LoyaltyAccountRecordTypeId AND SOURCE__c =:settings.GC_RR_Source_DB__c WITH USER_MODE];
        }
        try{
            if(AccountList!=null)
            {
                    if(AccountList[0].RR_Loyalty_Account_Status__c=='Active')
                    {
                        LoyaltyStatusResult='ActiveResult';
                    }
                    else if(AccountList[0].RR_Loyalty_Account_Status__c=='InActive')
                    {
                        LoyaltyStatusResult='InActiveResult';
                    }
                    else{
                        LoyaltyStatusResult='Noresult';
                    }
            }
            return LoyaltyStatusResult;
        }
        catch (Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e, 'isAccountExists', '');
            throw new AuraHandledException(e.getMessage());
        }
       
    }
    @AuraEnabled 
    public static boolean getBusinessLocation(String Countrycode){
        List<User> usrlst = New List<User>();
        boolean resultCode=false;
        String portalcountry='';
        Id usrid=UserInfo.getUserId() ;
        usrlst=[SELECT Id, Name,Portal_Locale__c,Portal_Country__c FROM User WHERE id =:usrid WITH USER_MODE];
        if(usrlst!=null)
        {
         portalcountry=usrlst[0].Portal_Country__c;
        }
        if(portalcountry==Countrycode)
        {
           resultCode=true;
        }
        else
        {
           resultCode=false;
        }
        return resultCode;
    }
    @AuraEnabled 
    public static string checkExistingLoyaltyAccount(){
        List<User> usrlst = New List<User>();
        List<AccountContactRelation> AccountContactList = New List<AccountContactRelation>();
        List<Account> AccountList = New List<Account>();
        String portalcountry='';
        Id contactId;
        String StatusResult;

      Id usrid=UserInfo.getUserId() ;
        usrlst=[SELECT Id, Name,CCID__c,Portal_Country__c, Cat_Affiliation_Org_Code__c,ContactId FROM User WHERE id =:usrid WITH USER_MODE];
        if(usrlst!=null)
        {
              portalcountry=usrlst[0].Portal_Country__c;
              contactId=usrlst[0].ContactId;
       
        }

        TA_Country__c settings = GC_CA_Utility.getCountrySettings(portalcountry);
        // system.debug(settings.GC_RR_Source_DB__c + 'settings.GC_RR_Source_DB__c');

        
        Id LoyaltyAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Loyalty_Account_Type').getRecordTypeId();
        Id CommercialAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Commercial_Account_Type').getRecordTypeId();
        system.debug(LoyaltyAccountRecordTypeId + 'LoyaltyAccountRecordTypeId');

        AccountContactList=[select Id,AccountId, Account.recordtypeid, ContactId from AccountContactRelation where ContactId =:contactId and (Account.recordtypeid =:LoyaltyAccountRecordTypeId OR Account.recordtypeid =:CommercialAccountRecordTypeId) WITH USER_MODE Order By Account.recordtype.developername desc];
        //System.debug('[DM] AccountContactRelations = ' + AccountContactList);
        //select Id,AccountId, Account.recordtypeid, ContactId from AccountContactRelation where ContactId = '0030400000VU1g2' and Account.recordtypeid = '01204000000Hi8KAAS'

          if(AccountContactList.size() > 0)
          {
             AccountList=[Select Id,Name,SOURCE__c,RR_Loyalty_Account_Status__c,RR_Loyalty_Account_ID__c, recordtypeid from Account where Id=:AccountContactList[0].AccountId AND ((recordtypeid =:LoyaltyAccountRecordTypeId AND SOURCE__c=: settings.GC_RR_Source_DB__c) OR (recordtypeid =:CommercialAccountRecordTypeId)) with USER_MODE Order by recordtype.developername desc];
             if(AccountList.size() > 0)
             {
                if(AccountList[0].RR_Loyalty_Account_Status__c=='Active'){
                    StatusResult= 'Active';
                } 
                else if(AccountList[0].RR_Loyalty_Account_Status__c=='Inactive'){
                    StatusResult= 'Inactive';
                }
                else if(AccountList[0].recordtypeid==CommercialAccountRecordTypeId){
                    StatusResult='CatCard';
                }
             }
          
        }
        return StatusResult;
    }

    @AuraEnabled 
    public static String CreateLoyaltyAccount(String BusinessName,String AddressName,String CityName,String StateName,String PinCode,String CountryName){
        Account ac=New Account();
        Contact con=New Contact();
        Id AccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Loyalty_Account_Type').getRecordTypeId();
        Id CommercialAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Commercial_Account_Type').getRecordTypeId();
        String ccidCreation;
         String LoyaltyAcctNumber='';
        String currencyISOCode='';
        List<AccountContactRelation> RelatedAccountList= New List<AccountContactRelation>();
        List<Contact> RelatedContactList= New List<Contact>();
        Id currentusrContactId;
        List<Id> contactIds = New List<Id>();
        string sourceResult = CountryName+'_LTY';
        Id currentuserid = GC_Utility.currentUser.Id;
        string currentusercountry = GC_Utility.currentUser.Portal_Country__c;
        try{
            /* used to get Account number from GC_RR_GenerateLoyaltyAccountNumber - start */
            //List<Account> accLAT = [SELECT Id, Name, AccountNumber FROM Account WHERE RecordType.Id=:AccountRecordTypeId];
            List<String> checkDuplicate = new List<String>();
            /*
            for(Integer i=0; i < accLAT.size(); i++){
                checkDuplicate.add(accLAT[i].AccountNumber);
            }*/
            List<String> accountNumbers = new List<String>(GC_RR_GenerateLoyaltyAccountNumber.getBatchNewLoyaltyAccountNumber(1,1,checkDuplicate));
            String newAccountNumber = accountNumbers[0];
             /* End - generate the account number*/
            User u = [SELECT ID, ccid__C, Cat_Affiliation_Class__c,	ContactId, Cat_Affiliation_Code__c, Cat_Affiliation_Org_Code__c, Cat_Top_Level_Organization_Code__c, Company_Associated_in_B2C__c,
            firstname, lastname,Mobile_Country_Code__c,MobilePhone,email FROM User Where ID =: currentuserid WITH USER_MODE];
            TA_Country__c settings = GC_CA_Utility.getCountrySettings(CountryName);
            currentusrContactId=u.ContactId;
            currencyISOCode=settings.GP_Currency_Code__c;
            ccidCreation = u.Cat_Affiliation_Org_Code__c;
            String loyaltyExtId= sourceResult+'_'+ccidCreation;
            //Creation of Loyalty Account - starts
            ac.RecordTypeId=AccountRecordTypeId;
            ac.Name=BusinessName;
            ac.SOURCE__c=sourceResult;
            ac.Account_Country__c=CountryName;
            ac.AccountNumber=newAccountNumber;
            ac.RR_Loyalty_Account_Number__c=newAccountNumber;
            ac.ACCOUNT_EXT_ID__c=newAccountNumber+'_'+sourceResult;
            ac.RR_CCID__c=ccidCreation;
            ac.CurrencyIsoCode=currencyISOCode;
            ac.Account_Ship_To_Address1__c=AddressName;
            ac.Account_Ship_To_City__c=cityName;
            ac.Account_Ship_To_State_Province__c=stateName;
            ac.Account_Ship_To_Zip_Postal_Code__c=PinCode;
            ac.Account_Ship_To_Country__c=CountryName;
            ac.RR_Loyalty_External_ID__c=loyaltyExtId;
            ac.RR_Loyalty_Account_Status__c='Active';
            ac.RR_Loyalty_Origination__c = 'PCC';
            
            //will  revisit the checkmarx validation later for Account Insertion
            //Added for tech debt - Checkmarx vadidation    
            // List<Account> testAccount = new List<Account>();
            // testAccount.add(ac);
            // if(Schema.SObjectType.Account.isCreateable()){
            //     SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.CREATABLE, testAccount);
            //     insert securityDecision.getRecords();
            //     System.debug('Before Security Strip');
            //     System.debug(testAccount);
            //     System.debug('After Security Strip');
            //     System.debug(securityDecision.getRecords());
            //     testAccount = securityDecision.getRecords(); //Reapply the ID to the List
            //                 ac = testAccount[0];
            // }

            if(Schema.SObjectType.Account.isCreateable()){
                Insert ac;
            }
            // System.debug('Account Insert Success '+ac);

              /*Creation of Loyalty Account - ends*/
            LoyaltyAcctNumber=ac.AccountNumber;
             /*Creation or upadting of contact record with account contact relation object- starts*/
            RelatedAccountList=[select Id,AccountId,ContactId from AccountContactRelation where ContactId =:currentusrContactId AND  Account.RecordTypeId=:CommercialAccountRecordTypeId AND Account.RR_CCID__c=:ccidCreation WITH USER_MODE];
            // System.debug('realted account and contact  225 '+RelatedAccountList+ ' '+RelatedAccountList.size());
            if(RelatedAccountList.size()>0)
            {
                for(AccountContactRelation acr:RelatedAccountList)
                {
                    contactIds.add(acr.ContactId);
                }
            }
           RelatedContactList=[Select Id,Name,Role__c from Contact where Id IN:contactIds AND Role__c ='Rewards' WITH USER_MODE];
         //    System.debug('related contact 238 '+RelatedContactList + '  '+RelatedContactList.size());
           if(RelatedContactList.size()>0)
           {
            AccountContactRelation acr =New AccountContactRelation(AccountId = ac.Id, ContactId =RelatedContactList[0].Id);
            
            //Added for tech debt - Checkmarx vadidation
            List<AccountContactRelation> testAccount2 = new List<AccountContactRelation>();
            testAccount2.add(acr);
            
            SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.CREATABLE,testAccount2);
            testAccount2 = securityDecision.getRecords();
            Database.insert(testAccount2, true, Accesslevel.USER_MODE);    
            
            if(Schema.SObjectType.Account.isCreateable()){
                Insert acr;   
            }
           }
           else if(RelatedContactList.size()==0)
           {
                con.AccountId=ac.Id;
                con.Contact_Type__c='Other';//other
                con.Role__c='Rewards';//Rewards Role
                con.FirstName=u.firstname;
                con.LastName=u.lastname;
                con.Email=u.email;  
                if(u.Mobile_Country_Code__c!='')
                {
                con.Mobile_Country_Code__c=u.Mobile_Country_Code__c;
                }
                else
                {
                    con.Mobile_Country_Code__c=''; 
                }
                if(u.MobilePhone!='')
                {
                    con.MobilePhone=u.MobilePhone;
                }
                else
                {
                con.MobilePhone='';
                }

                //Added for tech debt - Checkmarx vadidation    
                List<Contact> testContact = new List<Contact>();
                testContact.add(con);

                SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.CREATABLE,testContact);
                testContact = securityDecision.getRecords();
                Database.insert(testContact, true, Accesslevel.USER_MODE);        

                if(Schema.SObjectType.Contact.isCreateable()){
                    Insert con;
                }
                GC_CA_Utility.addAccountToAccountContactRelationship(ac.Id);  
            }           
           /*Creation or upadting of contact record with account contact relation object- ends*/
        }
        catch (Exception e) {
             LoyaltyAcctNumber='Error';
            //System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e, 'isAccountExists', '');
            // throw new AuraHandledException(e.getMessage());
        }
        // System.debug('Create account result '+LoyaltyAcctNumber);
         return LoyaltyAcctNumber;
       
    }
    @AuraEnabled 
    public static String GetSupportPhoneNumber()
    {
        Id currentuserid = GC_Utility.currentUser.Id;
        string currentusercountry = GC_Utility.currentUser.Portal_Country__c;
        TA_Country__c settings = GC_CA_Utility.getCountrySettings(currentusercountry);
        String SupportphoneNumber = settings.GC_RR_Cat_Vantage_Support_Phone_Number__c;
        // System.debug('support no '+SupportphoneNumber);
        return SupportphoneNumber;


    }

    @AuraEnabled
    public static string GetFormattedSubHeader(){
        try {
            string currentusercountry = GC_Utility.currentUser.Portal_Country__c;
            TA_Country__c settings = new TA_Country__c();
            if(currentusercountry == null || currentusercountry == ''){
                 settings = GC_CA_Utility.getCountrySettings('us');
            } else{
                 settings = GC_CA_Utility.getCountrySettings(currentusercountry);
            }
            String SupportphoneNumber = settings.GC_RR_Cat_Vantage_Support_Phone_Number__c;

            String unformattedLabel = System.Label.GC_RR_Enroll_SubHeader;
            List<Object> parameters = new List<Object> {SupportphoneNumber};

            String customLabel = String.format(unformattedLabel, parameters);
            return customLabel;
            
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }


    @AuraEnabled
    public static GC_Utility.DetailedResponse isEligible(String token) {

        String decryptedString = MCF_EncryptionUtility.decryptAndValidateToken(token);

        system.debug(decryptedString + 'decryptedString');
        
        // Parse the JSON string back to an object if necessary
        Map<String, Object> payloadMap;
        try {
            payloadMap = (Map<String, Object>) JSON.deserializeUntyped(decryptedString);
        } catch (Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
            return GC_CA_Utility.initialiseResponse(false, Label.GC_CA_AccountNotFound);
        }
        system.debug(payloadMap + 'payloadMap');

        // Extract and cast the values
        Boolean authorized = (Boolean) payloadMap.get('authorized');
        String cardNumber = (String) payloadMap.get('cardNumber');


        List<Account> accList = new List<Account>();
        List<Account> accountPresentList = new List<Account>();
        GC_Utility.DetailedResponse response = new GC_Utility.DetailedResponse();
        User currentUser = new User();
        currentUser.Id = UserInfo.getUserId();
        String locale = String.isNotBlank(GC_Utility.currentUser.Portal_Locale__c) ? GC_Utility.currentUser.Portal_Locale__c : GC_Utility.currentUser.LocaleSidKey;

        String CatAffliationOrgCode = getCCID();
        // System.debug('You CatAffliationOrgCode' + CatAffliationOrgCode);

        // {SAN} CHECK FOR EXISTING LOYALTY ACCOUNT THAT ARE ALREADY SHARED SHOW ERROR BASED ON LOYALTY ACCOUNT STATUS:

        // {SAN} If the CCID of the user doesnt match with the loyalty accounts's User ID we throw Acocunt Not Eligible error

        if (isAccountExists(cardNumber.replace('-', '').replace(' ', ''), accountPresentList)) {    

            if(accountPresentList[0].RR_Loyalty_Account_Status__c  == 'Active'){
                System.debug('You already have CAT VANTAGE Rewards account linked to your user');
                return GC_CA_Utility.initialiseResponse(false, label.GC_RR_Already_Linked_Account);
            }else if (accountPresentList[0].RR_Loyalty_Account_Status__c  == 'Inactive'){
                System.debug('Account is not eligible for Cat Vantage Rewards Program. For information about the Cat Vantage program, please visit www.cat.com/GetRewarded');
                return GC_CA_Utility.initialiseResponse(false, label.GC_RR_AccountNotEligible);
            }else if (accountPresentList[0].RR_CCID__c  != CatAffliationOrgCode){
                System.debug('You are not a managed user');
                return GC_CA_Utility.initialiseResponse(false, label.GC_RR_AccountNotEligible);
            }
           
        } else {
            // accList value will be set by the below method which can be used in sharing  
            response = GC_CA_Utility.isEligibleCatVantageAccount(accList, cardNumber, authorized, locale); 
        }

        if (response.isSuccess != null && response.isSuccess) {
            // Add Sharing
            GC_CA_Utility.createAccountShare(currentUser, accList[0]);            
            //Update Contact's Account of it is prospect //Added this conditon on 02 June 2021 Amit Behere
            if(GC_Utility.isProspectivePortalUser()){
                if(!accList.isEmpty() && accList!=null){
                     //18644 san - portal role optimization change to not delete or replace the prospect account. 05 Jan 2023
                    GC_CA_Utility.addAccountToAccountContactRelationship(accList[0].Id);  
                }
            } else {
                //this is used to add account to AccountContactRelationship on contact
                if(!accList.isEmpty() && accList!=null){
                    GC_CA_Utility.addAccountToAccountContactRelationship(accList[0].Id);  
                }
            }
        }
        
        return response;
    }

    //to check if sharing is already present
    public static Boolean isAccountExists(String cardNumber, List < Account > accountPresentList) {
        try {

            List < Account > accountList = new List < Account > ();
            Account accObj = new Account();
            if (cardNumber != null ) {

        	    QueryEditor accountQueryResult = new QueryEditor('Account', ' WHERE AccountNumber =  \'' + cardNumber + '\'');
                accountList = (List < Account > ) accountQueryResult.ResultSet;

                System.debug(accountList + '/*/**//**** */ */  accountList');
                if (accountList.size() != 0) {
                    accObj = accountList[0];
                    accountPresentList.add(accObj);
                    return true;
                }

            } else {
                System.debug('Card Number or Card Name is Null');

            }
            return false;

        } catch (Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e, 'isAccountExists', '');
            throw new AuraHandledException(e.getMessage());
        }
    }
}