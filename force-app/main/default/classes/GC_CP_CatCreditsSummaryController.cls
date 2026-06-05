/*
<!--
- @author  CAT FI Perficient
- @date    12 JUNE 2024
- @area    Customer Portal View
- @group
-
- @description
- This controller is used in Cat Credits Summary page
- @log
- =======================================================================================
- Date            Developer                            Description
- =======================================================================================
- 12 JUNE 2024    CAT FI Perficient (Sakshi Sayre)     Initial Creation
- 30 AUG 2024     CAT FI Perficient (Sakshi Sayre)     Added method `getCPCAccountContactDetails`
- 03 SEPT 2024    CAT FI Perficient (Prajakta Themdeo) Added method `createSMC`
- 26 DEC 2024     CAT FI Perficient (Sakshi Sayre)     Added method `shareVirtualAccs`
- 09 JAN 2025     CAT FI Perficient (Sakshi Sayre)     Added method `getCatCreditDataNA|getExportDataNA`
-->
*/
public with sharing class GC_CP_CatCreditsSummaryController {
    public static final String INDIVIDUALACCOUNT = 'Individual';    

    //Get Intl data to the balance boxes on summary and detail page
    @AuraEnabled
    public static VirtualAccountDetailsWrapper getCatCreditAccountData(String accountID, String contactID){
        String acctId = String.escapeSingleQuotes(accountID);
        String contId = String.escapeSingleQuotes(contactID);

        // Base case: If both acctId and contId are blank, nothing much to do here
        if (String.isBlank(acctId) && String.isBlank(contId)) {
            return null;
        }
        List<String> accountIDList = new List<String>();
       
        try{
            // If prepaidAccountID is blank, query it from Contact
            if(String.isBlank(acctId)) {
                List<AccountContactRelation> relatedAccounts = [
                    SELECT AccountId, ContactId
                    FROM AccountContactRelation
                    WHERE ContactId = :contId
                    WITH USER_MODE
                ];
                for (AccountContactRelation rel : relatedAccounts){
                    accountIDList.add(rel.AccountId);
                }
            }else{
                accountIDList.add(acctId);
            }
            if(accountIDList.isEmpty()){
                return null;
            }
            List<Account> acc = [
                SELECT Id, Name, SOURCE__c,
                    CPC_Prepaid_Credit_Account_Balance__c,
                    AccountNumber,
                    CurrencyIsoCode
                    FROM Account
                    WHERE Id =: accountIDList
                    AND SOURCE__c LIKE '%CPC%'
                    AND RecordType.DeveloperName = 'Prepaid_Credit_Account_Type'
                    WITH USER_MODE
                    LIMIT 1
                ];
                String country = acc[0].SOURCE__c.left(2);
                // Call the method to check if the received country is international or not based on source of CPC
                GC_CP_Countries_Config__mdt countryData = isInternationalCountry(country);
                Boolean isNAUser = countryData.Is_North_America_Enabled__c;
                if(acc.isEmpty()){
                    return null;
                }
            //return acc[0];  // Get only 1 cat credit account returned 
            VirtualAccountDetailsWrapper virtualAccountDetails = new VirtualAccountDetailsWrapper(acc[0].CPC_Prepaid_Credit_Account_Balance__c, acc[0].CurrencyIsoCode, acc[0].Id, acc[0].AccountNumber, acc[0].Name, isNAUser, country);
            return virtualAccountDetails;
        }catch (Exception e){
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    //Get Intl data to the Datatable on detail page
    @AuraEnabled
    public static List<CPC_Prepaid_Credit__c> getCatCreditsData(String prepaidAccountID) {
        String prepaidAcctId = String.escapeSingleQuotes(prepaidAccountID);
        if(String.isNotBlank(prepaidAcctId)) {
            Account acc = new Account();
            acc = [SELECT Name,
                    CPC_Prepaid_Credit_Account_Balance__c,
                    AccountNumber,
                    CurrencyIsoCode
                    FROM Account
                    WHERE Id =: prepaidAcctId
                    AND SOURCE__c LIKE '%CPC%'
                    WITH USER_MODE];
            if(acc != null){
                return new AccountUtil().getPrepaidCatCreditsData(prepaidAcctId);
            }else{
                return null;
            }
        }
        // If we ever come here, there is nothing to send back to LWC
        return null;
    }

    //Get the Misc.Prepaid virtual account data associated with cat credit consolidated account
    @AuraEnabled
    public static List<Account> getCatCreditDataNA(Id consolidatedAccId) {
        List<Account> catCreditsDataNA = new List<Account>();
        if(consolidatedAccId != null || consolidatedAccId != ''){
            list<sObject> accCheck = AccessControllUtil.AccessCheck(consolidatedAccId);
            if(accCheck.size() > 0){
                try {
                    catCreditsDataNA = [
                        SELECT ID,
                        VAN__c,
                        Effective_Start_Date__c,
                        Credit_Type__c,
                        Program_Name__c,
                        Prepaid_Currency__c,
                        CurrencyIsoCode,
                        Prepaid_Credit_Amount__c,
                        Available_Amount__c,
                        Credit_Expiration_Date__c,
                        GC_CA_Virtual_Account_Status__c,
                        Serial_Number__c
                        FROM Account
                        WHERE Cat_Credit_Account_ID__c = :consolidatedAccId
                        AND SOURCE__c LIKE 'TSYS_VPP%'
                        AND Account_Status__c = 'ACTIVE'
                        AND GC_CA_Virtual_Account_Status__c IN ('ACTIVE', 'EXPIRED')
                        AND Credit_Type__c IN ('Misc. Prepaids')
                        AND Available_Amount__c >= 0
                        WITH USER_MODE
                    ];
                    /*if (Test.isRunningtest()) {
                      Integer i = 1 / 0;
                  	}*/
                } catch (Exception e) {
                    throw new AuraHandledException(e.getMessage());
                }
            }else{
                throw new AuraHandledException('Invalid Accesss');
            } 
        }
        return catCreditsDataNA;
    }

    //Get Export to spreadsheet data for Intl
    @AuraEnabled
    public static List<CPC_Prepaid_Credit_Transaction__c> getExportData(String prepaidAccountID) {
        String prepaidAcctId = String.escapeSingleQuotes(prepaidAccountID);
        if(String.isNotBlank(prepaidAcctId)) {
            Account acc = new Account();
            acc = [SELECT Name,
                    CPC_Prepaid_Credit_Account_Balance__c,
                    AccountNumber,
                    CurrencyIsoCode
                    FROM Account
                    WHERE Id =: prepaidAcctId
                    AND SOURCE__c LIKE '%CPC%'
                    WITH USER_MODE];
            if(acc != null){
                return new AccountUtil().getExportActiveData(prepaidAcctId);
            }else{
                return null;
            }
        }
        // If we ever come here, there is nothing to send back to LWC
        return null;
    }

    //Get NA data to the balance boxes on summary and detail page
    @AuraEnabled
    public static VirtualAccountDetailsWrapper getVirtualAccountData(String accountID, String contactID){
        String acctId = String.escapeSingleQuotes(accountID);
        String contId = String.escapeSingleQuotes(contactID);

        // Base case: If both acctId and contId are blank, nothing much to do here
        if (String.isBlank(acctId) && String.isBlank(contId)) {
            return null;
        }

        // Share Virtual Accounts
        try{
            String response = new AccountUtil().shareVirtualAccs(contId);
        } catch(exception e){
            throw new AuraHandledException(e.getMessage());
        }

        List<String> parentAccountId = new List<String>();
        try{
            // If prepaidAccountID is blank, query it from Contact
            if(String.isBlank(acctId)) {
                List<AccountContactRelation> relatedAccounts = [
                    SELECT AccountId, ContactId
                    FROM AccountContactRelation
                    WHERE ContactId = :contId
                    WITH USER_MODE
                ];
                for (AccountContactRelation rel : relatedAccounts){
                    parentAccountId.add(rel.AccountId);
                }

            }else{
                parentAccountId.add(acctId);
            }
            if(parentAccountId.isEmpty()){
                return null;
            }

            Account parentConsolidatedAccount = [Select Id, Name, AccountNumber, CurrencyISOCode, SOURCE__c FROM Account 
                                                    WHERE Id =: parentAccountId AND RecordType.DeveloperName = 'Prepaid_Credit_Account_Type' 
                                                        WITH USER_MODE];

            String country = parentConsolidatedAccount.SOURCE__c.left(2);
            // Call the method to check if the received country is international or not
            GC_CP_Countries_Config__mdt countryData = isInternationalCountry(country);
            Boolean isNAUser = countryData.Is_North_America_Enabled__c;
            
            String consolidatedAccCurrency = parentConsolidatedAccount.CurrencyISOCode;

            List<Account> consoliatedVirtualAccounts = [
                SELECT  Available_Amount__c
                FROM Account
                WHERE Cat_Credit_Account_ID__c =: parentAccountId
                AND recordtype.developerName = 'Virtual_Account_Type'
                AND Account_Status__c = 'Active'
                AND GC_CA_Virtual_Account_Status__c = 'Active'
                AND Available_Amount__c >= 0
                WITH USER_MODE
            ];
            
            Decimal totalSum = 0;
            if (!consoliatedVirtualAccounts.isEmpty()) {
                for (Account account : consoliatedVirtualAccounts) {
                    totalSum += account.Available_Amount__c;
                }
            }

            VirtualAccountDetailsWrapper virtualAccountDetails = new VirtualAccountDetailsWrapper(totalSum, consolidatedAccCurrency, parentConsolidatedAccount.Id, parentConsolidatedAccount.AccountNumber, parentConsolidatedAccount.Name, isNAUser, country);
            return virtualAccountDetails;

            } catch (Exception e){
                throw new AuraHandledException(e.getMessage());
            }
        }

    //Get Export to spreadsheet data for NA
    @AuraEnabled
    public static List<Transaction_History__c> getExportDataNA(Id consolidatedAccountID) {
        if(consolidatedAccountID != null || consolidatedAccountID != ''){
            list<sObject> accCheck = AccessControllUtil.AccessCheck(consolidatedAccountID);
            if(accCheck.size() > 0){
                Account acc = new Account();
                acc = [SELECT Name,
                        CPC_Prepaid_Credit_Account_Balance__c,
                        AccountNumber,
                        CurrencyIsoCode
                        FROM Account
                        WHERE Id =: consolidatedAccountID
                        AND SOURCE__c LIKE '%CPC%'
                        WITH USER_MODE];
                if(acc != null){
                    return new AccountUtil().getExportActiveDataNA(consolidatedAccountID);
                }else{
                    return null;
                }
            }
        }
        // If we ever come here, there is nothing to send back to LWC
        return null;
    }

    //Get related contacts (direct and indirect) to the Cat Credits account from AccountContactRelation
    @AuraEnabled
    public static ContactDetailsWrapper getCPCAccountContactDetails(Id prepaidAccountID, Id catCreditRowId){
        try {
            List<Contact> contacts = new List<Contact>();
            
            // Check if user is international or not
            String userId = UserInfo.getUserId();
            User userCountry = [SELECT Id, Portal_Country__c, Country__c FROM User WHERE Id =: userId WITH USER_MODE LIMIT 1];
            GC_CP_Countries_Config__mdt countryData = isInternationalCountry(userCountry.Portal_Country__c);
            Boolean isNAUser = countryData.Is_North_America_Enabled__c;
            //Check if Internal user or not
            Boolean isInternalUser = GC_Utility.isInternalPortalUser();

            if(prepaidAccountID != null || catCreditRowId != null){
                list<sObject> accCheck = AccessControllUtil.AccessCheck(prepaidAccountID);
                if(accCheck.size() > 0){
                    if(!isNAUser){
                        if(isInternalUser){
                            List<Contact> contactList = new List<Contact>();
                            //Fetching the all contacts related to the CPC Account
                            contactList = [
                                SELECT Id, 
                                Name, 
                                Email,
                                GC_MCF_Created_Contact__c
                                FROM Contact 
                                WHERE Email != Null 
                                AND Id IN (
                                    SELECT ContactId 
                                    FROM AccountContactRelation 
                                    WHERE AccountId =: prepaidAccountID
                                )
                                WITH USER_MODE
                            ];

                            if(contactList.isEmpty()){
                                return null;
                            }
                            // Use a map to group contacts by email and remove duplicates if necessary
                            Map<String, Contact> filteredContactsByEmail = new Map<String, Contact>();
                            
                            for(Contact contact : contactList) {
                                // Check if map having contacts
                                if(filteredContactsByEmail.containsKey(contact.Email)){
                                    Contact existingContact = filteredContactsByEmail.get(contact.Email);
                                    // Compare existing contact with queried contacts to prioritize contact with GC_MCF_Created_Contact__c = true for same email
                                    if(!existingContact.GC_MCF_Created_Contact__c && contact.GC_MCF_Created_Contact__c){
                                        // Replace the existing contact if the current one has GC_MCF_Created_Contact__c = true
                                        filteredContactsByEmail.put(contact.Email, contact);
                                    }                         
                                }
                                else{
                                    // If a contact with the same email doesn't exist in the map, add it
                                    filteredContactsByEmail.put(contact.Email, contact);
                                }
                            }
                            // Convert the map values back to a list
                            contacts = new List<Contact>(filteredContactsByEmail.values());
                        }
                        else{
                            //Send a default single contact for current logged in MCF User
                            List<User> currUserContact = [Select id, ContactId From User where Id =: UserInfo.getUserId() AND ContactId != null WITH USER_MODE LIMIT 1];
                            if(!currUserContact.isEmpty()){
                                contacts = [
                                    SELECT Id, 
                                    FirstName, 
                                    LastName, 
                                    Email
                                    FROM Contact
                                    WHERE Id = :currUserContact[0].ContactId 
                                    WITH USER_MODE
                                    LIMIT 1
                                ];
                            }
                        }   
                    }
                    else{
                        contacts = new AccountUtil().getContactInformationShare(catCreditRowId);
                    }
                }   
            }  
            return new ContactDetailsWrapper(contacts, isInternalUser);
        } catch(Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    //Get the consolidated data for detail page
    @AuraEnabled
    public static VirtualAccountDetailsWrapper getConsolidatedDetails(Id accountId){ // accountId - either CPC or CCC returned based on a internal search
        try {
            Boolean isNAUser;
            VirtualAccountDetailsWrapper accountDetails;

            if(accountId != null){
                list<sObject> accCheck = AccessControllUtil.AccessCheck(accountId);
                if(accCheck.size() > 0){
                    // Get the CPC/CCC Account details
                    List<Account> acc = [SELECT Id, Name, SOURCE__c, CPC_Prepaid_Credit_Account_Balance__c, AccountNumber, CurrencyIsoCode
                                            FROM Account WHERE Id =: accountId AND SOURCE__c LIKE '%CPC%' AND RecordType.DeveloperName = 'Prepaid_Credit_Account_Type'
                                                WITH USER_MODE LIMIT 1];
                    if(acc.size() > 0){
                        // Get the source value to decide which data to load based on country
                        String country = acc[0].SOURCE__c.left(2);
                        // Call the method to check if the received country is international or not
                        GC_CP_Countries_Config__mdt countryData = isInternationalCountry(country);
                        isNAUser = countryData.Is_North_America_Enabled__c;
                    }
                    
                    if(isNAUser){
                        accountDetails = getVirtualAccountData(accountId, '');
                    }
                    else{
                        accountDetails = getCatCreditAccountData(accountId, '');
                    }
                }   
            }  
            return accountDetails;
        } catch(Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
    
	//Call for either SMC or Marketing Certificate
    @AuraEnabled
    public static void createSMC (String catCreditId, String contactId, Boolean isSMCEnabled, Boolean isNA){
        try{ 
            //Check if Internal user or not
            Boolean isInternalUser = GC_Utility.isInternalPortalUser();
        
            List<String> catCreditIdList = new List<String>();
            catCreditIdList.add(catCreditId);
            // collections Initialization
            Map<User, List<String>> catCreditIdUserMap = new Map<User, List<String>>();
            List<CPC_Prepaid_Credit__c> catCreditDetails = new List<CPC_Prepaid_Credit__c>();
            List<Account> vppAccountDetails = new List<Account>();
            List<Contact> contactDetail = new List<Contact>();
            // If North America
            if(isNA){
                // Virtual Account details
                vppAccountDetails = [SELECT Id, Name, GC_CA_Email_Certificate_Status__c, Effective_Start_Date__c, Credit_Expiration_Date__c,
                                        Email_to_send_Certificate__c, Cat_Credit_Account_ID__c FROM Account WHERE Id =: catCreditId AND
                                            RecordTypeId =: GC_Constants.VIRTUAL_ACCOUNT_RECORDTYPEID WITH USER_MODE];
                // Rewards Contact tied to the CCC Account             
                contactDetail = new AccountUtil().getContactInformationShare(catCreditId);
                // Get mcf user Details - For NA might be possible logged in MCF User may or may not have rewards contact tied directly
                List<User> userDetails = new AccountUtil().getUserDetailShare(contactDetail[0]);
                
                //Data to be pass for SMC Creation
                if(!userDetails.isEmpty()){
                    catCreditIdUserMap.put(userDetails[0], catCreditIdList);
                }

                //Initialize collections for contact update
                List<Contact> allContactList = new List<Contact>();//To collect all the contacts
                List<Contact> contactToUpdate = new List<Contact>();

                //query all the contacts where email matches with rewards contact email and update
                allContactList = new AccountUtil().getContactShare(contactDetail[0].Email);
                if(!allContactList.isEmpty()){
                    for(Contact con : allContactList){
                        con.Eligible_for_SMC__c = true;
                        contactToUpdate.add(con);
                    }
                }

                if(!userDetails.isEmpty() && isSMCEnabled){
                    // Create/Send SMC
                    if(isInternalUser){
                        GC_RR_smcController.sendSMC(catCreditIdUserMap, GC_Constants.CAT_CREDIT_CUST_SVC_RESENT);
                    }
                    else{
                        GC_RR_smcController.sendSMC(catCreditIdUserMap, GC_Constants.CAT_CREDIT_CUST_RESENT);
                    }
                    //Update Email Certificate Status virtual Account  
                    vppAccountDetails[0].GC_CA_Email_Certificate_Status__c = GC_Constants.CERTIFICATE_RESENT;
                    new AccountUtil().setEmailCertificateNA(vppAccountDetails);
                    
                    //Update contacts
                    new AccountUtil().updateContactInfo(contactToUpdate);
                }
                else{
                    // Update VPP Email Certificate Status
                    vppAccountDetails[0].GC_CA_Email_Certificate_Status__c = GC_Constants.CERTIFICATE_RESEND;
                    new AccountUtil().setEmailCertificateNA(vppAccountDetails);
                    // Send MC Email Certificate Status
                    GC_CP_SendCatCreditsCertInvocation.sendIntlCatCreditsEmail(catCreditIdList, contactId);
                    // Update contacts
                    contactDetail[0].Eligible_for_SMC__c = false;
                    new AccountUtil().updateContactInfo(contactDetail);    
                }
            }
            else{
                // Cat credits details
                catCreditDetails = [SELECT Id, Name, CPC_Email_Certificate_Status__c FROM CPC_Prepaid_Credit__c 
                                        WHERE Id =: catCreditId WITH USER_MODE];
                // Received contact details
                contactDetail = [SELECT Id, Name, Eligible_for_SMC__c, Email FROM Contact 
                                    WHERE Id =: contactId WITH USER_MODE LIMIT 1];
            
                if(isInternalUser){
                    //User for selected Contact Id from dropdown on MCF - Internal User has a choice to select the contacts
                    List<User> userDetails = new AccountUtil().getUserDetailShare(contactDetail[0]);
                    if(!userDetails.isEmpty()){ //Selected contact have MCF user
                        catCreditIdUserMap.put(userDetails[0], catCreditIdList);
                        // Create/Send SMC
                        GC_RR_smcController.sendSMC(catCreditIdUserMap, GC_Constants.CAT_CREDIT_CUST_SVC_RESENT);
                        // Update Cat Credits Email Certificate Status
                        catCreditDetails[0].CPC_Email_Certificate_Status__c = GC_Constants.CERTIFICATE_RESENT;
                        new AccountUtil().setEmailCertificate(catCreditDetails);
                        // Update Contact
                        contactDetail[0].Eligible_for_SMC__c = true;
                        new AccountUtil().updateContactInfo(contactDetail);
                    }
                    else{ // Selected contact doesn't have MCF user
                        // Update Cat Credits Email Certificate Status
                        catCreditDetails[0].CPC_Email_Certificate_Status__c = GC_Constants.CERTIFICATE_RESEND;
                        new AccountUtil().setEmailCertificate(catCreditDetails);
                        // Send MC Email Certificate Certificate
                        GC_CP_SendCatCreditsCertInvocation.sendIntlCatCreditsEmail(catCreditIdList, contactId);   
                        // Update Contact
                        contactDetail[0].Eligible_for_SMC__c = false;
                        new AccountUtil().updateContactInfo(contactDetail);
                    }
                }
                else{
                    //Fetch current logged in user details
                    List<User> currUserDetails = [SELECT Id, ContactId, AccountId, Portal_Country__c, LanguageLocaleKey From User 
                                                    WHERE Id =: UserInfo.getUserId() AND ContactId != null WITH USER_MODE LIMIT 1];
                    if(!currUserDetails.isEmpty()){
                        catCreditIdUserMap.put(currUserDetails[0], catCreditIdList);
                    }
                    // Create/Send SMC
                    GC_RR_smcController.sendSMC(catCreditIdUserMap, GC_Constants.CAT_CREDIT_CUST_RESENT);
                    // Update Cat Credits Email Certificate Status
                    catCreditDetails[0].CPC_Email_Certificate_Status__c = GC_Constants.CERTIFICATE_RESENT;
                    new AccountUtil().setEmailCertificate(catCreditDetails);
                    // Update Contact
                    contactDetail[0].Eligible_for_SMC__c = true;
                    new AccountUtil().updateContactInfo(contactDetail);
                }
            }
            /*if (test.isRunningtest()) {
          		Integer i = 1 / 0;
      		}*/
        } catch(Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static TA_Country__c countryDetails(String userPortalCountry, String accID){
        try {
            //Check if Internal user or not
            Boolean isInternalUser = GC_Utility.isInternalPortalUser();
            if(isInternalUser){
                List<Account> accList = [Select Id, SOURCE__c From Account Where Id =: accID WITH USER_MODE];
                if(!accList.isEmpty()){
                    userPortalCountry = accList[0].SOURCE__c.left(2);
                }
            }
            TA_Country__c userCountryRecord = [Select Id, Cat_Credits_Certificate_SMC__c FROM TA_Country__c WHERE Country_Code__c =: userPortalCountry WITH USER_MODE LIMIT 1];
            if (test.isRunningtest()) {
                Integer i = 1 / 0;
            }
            return userCountryRecord;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    // Method to get Custom Metadata for international Check
    @AuraEnabled(cacheable=true)
    public static GC_CP_Countries_Config__mdt isInternationalCountry(String userPortalCountry){
        if(String.isBlank(userPortalCountry)){
            return null;
        }
        GC_CP_Countries_Config__mdt userCountryRecord = [SELECT Id, DeveloperName, Is_North_America_Enabled__c 
                                                            FROM GC_CP_Countries_Config__mdt 
                                                                WHERE DeveloperName =: userPortalCountry 
                                                                    WITH USER_MODE LIMIT 1];
        return userCountryRecord;
    }
     
    without sharing class AccountUtil{        
        //Secure Save Definition
        GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(System.AccessLevel.SYSTEM_MODE);
        
        private  List<CPC_Prepaid_Credit__c> getPrepaidCatCreditsData(String prepaidAccountID) {
            try {
                List<CPC_Prepaid_Credit__c> catCreditsData = [
                    SELECT Id, 
                    Name,
                    CPC_Effective_Start_Date__c, 
                    CPC_Prepaid_Program__r.Name,
                    CPC_Amount_Issued__c, 
                    CPC_Amount_Remaining__c, 
                    CPC_Expiration_Date__c, 
                    CPC_Status__c, 
                    CurrencyIsoCode, 
                    LastModifiedDate, 
                    LastModifiedBy.name
                    FROM CPC_Prepaid_Credit__c
                    WHERE Account__c = : prepaidAccountID
                    AND CPC_Status__c IN ('Active','Expired') 
                    WITH SECURITY_ENFORCED
                ];
                /*if (test.isRunningtest()) {
          			Integer i = 1 / 0;
      			}*/
                return catCreditsData;
            } catch (Exception e) {
                throw new AuraHandledException(e.getMessage());
            }
        }

        private List<CPC_Prepaid_Credit_Transaction__c> getExportActiveData(String prepaidAccountID) {
            try{
                List<CPC_Prepaid_Credit_Transaction__c> catCreditsActiveData = [Select CPC_Prepaid_Credit_POS_Order__r.Account__r.AccountNumber,CPC_Transacting_Account_Number__c,CPC_Prepaid_Credit__r.Name,CPC_Prepaid_Credit__r.CPC_Amount_Issued__c,CPC_Prepaid_Credit__r.CPC_Amount_Remaining__c,CPC_Prepaid_Credit__r.CPC_Expiration_Date__c, CPC_Transaction_Date__c,CPC_Prepaid_Credit_POS_Order__r.Dealer_Name__c,CPC_Prepaid_Credit_POS_Order__r.CPC_Dealer_Invoice_Number__c,CPC_Transaction_Amount__c,CPC_Prepaid_Credit__r.CPC_Status__c,CurrencyIsoCode from CPC_Prepaid_Credit_Transaction__c where CPC_Prepaid_Credit_POS_Order__r.Account__r.Id =: prepaidAccountID and CPC_Prepaid_Credit__r.CPC_Status__c = 'Active' WITH SECURITY_ENFORCED order by CPC_Prepaid_Credit__r.Name, CPC_Transaction_date__c desc];
                return catCreditsActiveData;
            }catch (Exception e) {
                throw new AuraHandledException(e.getMessage());
            }
        }

        private List<Transaction_History__c> getExportActiveDataNA(Id consolidatedAccountID) {
            try{
                // Query the virtual accounts tied to the CCC account received.
                List<String> catCreditsIDList = new List<String>();
                List<Account> catCredits = [SELECT Id, Name FROM Account WHERE RecordType.DeveloperName = 'Virtual_Account_Type' AND Cat_Credit_Account_ID__c =: consolidatedAccountID WITH USER_MODE];
                for(Account acc : catCredits){
                    catCreditsIDList.add(acc.Id);
                }
                //Replacing WITH USER_MODE with WITH SECURITY_ENFORCED due to issues in retrieving the queried data.
                List<Transaction_History__c> catCreditsActiveData = [SELECT Virtual_Account__c, Virtual_Account__r.Cat_Credit_Account_ID__r.AccountNumber, Virtual_Account__r.Credit_Expiration_Date__c, Virtual_Account__r.Prepaid_Credit_Amount__c, Virtual_Account__r.Available_Amount__c, Virtual_Account__r.VAN__c, Transaction_Date__c, Transacting_Dealer_Number_TSYS__c, 
                    Transacting_Dealer_Name_TSYS__c, Dealer_Inv_Number_TSYS__c, Original_Amount_TSYS__c, Transaction_Type_TSYS__c, Transaction_Description_TSYS__c, CurrencyIsoCode
                        FROM Transaction_History__c WHERE Virtual_Account__c IN :catCreditsIDList
                            AND Account__r.Account_Classification_TSYS__c =: INDIVIDUALACCOUNT WITH SECURITY_ENFORCED];
                return catCreditsActiveData;
            }catch (Exception e) {
                throw new AuraHandledException(e.getMessage());
            }
        }
        
        public void setEmailCertificate(List<CPC_Prepaid_Credit__c> catCreditDetails){
            try{
                ssv.doUpdate(catCreditDetails);
                
            }catch (Exception e) {
                throw new AuraHandledException(e.getMessage());
            }
        }

        private void setEmailCertificateNA(List<Account> vppAccountDetails){
            try{
                ssv.doUpdate(vppAccountDetails);
            }catch (Exception e) {
                throw new AuraHandledException(e.getMessage());
            }
        }      
        
        public void updateContactInfo(List<Contact> conList){
            try{
                ssv.doUpdate(conList);
            }catch (Exception e) {
                throw new AuraHandledException(e.getMessage());
            }
        }

        private List<Contact> getContactShare(String email){
            List<Contact> allContactList = new List<Contact>();
            try{
                allContactList = [SELECT Id, Name, Email, Eligible_for_SMC__c From Contact Where Email =: email AND Email <> null  WITH SECURITY_ENFORCED];
                return allContactList;
            }
            catch(Exception e){
                return new List<Contact>(); 
            }
        }
        
        private List<User> getUserDetailShare(Contact selectedContact){
            String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
            List<User> mcfUser = new List<User>();
            try{
                //Check if Rewards Contact is MCF User Contact or not and Get the Active MCF User whose email matches with rewards contact
                mcfUser = [SELECT Id, Email, ContactId, Portal_Country__c, LanguageLocaleKey FROM User Where IsActive = true And ProfileId = :profileId AND ContactId =: selectedContact.Id AND Email =: selectedContact.Email WITH SECURITY_ENFORCED LIMIT 1];
                if(mcfUser.isEmpty()){
                    mcfUser = [SELECT Id, Email, ContactId, Portal_Country__c, LanguageLocaleKey FROM User Where IsActive = true And ProfileId = :profileId AND Email =: selectedContact.Email WITH SECURITY_ENFORCED LIMIT 1];
                }
                return mcfUser;
            }
            catch(Exception e){
                return new List<User>(); 
            }
        }

        //Get related contact (Rewards) to the Cat Credits Consolidated Account from AccountContactRelation
        private List<Contact> getContactInformationShare(String catCreditRowId){
            List<Contact> queryResult = new List<Contact>();
            queryResult = [SELECT Id, Email, Name, Account.RecordType.DeveloperName, Account.Name, Account.Id, Eligible_for_SMC__c 
                            FROM Contact WHERE 
                                AccountId =: catCreditRowId
                                AND Contact_Type__c = 'Other'
                                AND Role__c = 'Rewards'
                                AND Email <> null
                                AND Inactive__c = false
                                WITH SECURITY_ENFORCED
                                ORDER BY Account.RecordType.DeveloperName DESC
                                LIMIT 1];
                return queryResult;
            }
        
        //Sharing CCC linked VPPs on summary 
        public String shareVirtualAccs(String contactID){
            String response = '';
            //Grab CCC Account related to current user's Contact
            List<AccountContactRelation> currConAcc = [Select AccountID From AccountContactRelation where ContactId =: contactID AND account.RecordType.DeveloperName = 'Prepaid_Credit_Account_Type' WITH USER_MODE LIMIT 1];
            //If CCC Account Exists
            if(CurrConAcc.size() != 0){
                ID consolidatedAccID = currConAcc[0].AccountID;

                List<AccountShare> updatedVppAccs = new List<AccountShare>();
                List<AccountShare> readVppAccs = [SELECT AccountID FROM AccountShare WHERE UserOrGroupID =: UserInfo.GetUserId() AND AccountAccessLevel = 'Read' AND account.RecordType.DeveloperName = 'Virtual_Account_Type' AND account.Cat_Credit_Account_ID__c =:consolidatedAccID WITH USER_MODE];
                if(readVppAccs.size() != 0 || Test.isRunningTest()){
                    for(AccountShare accS : readVppAccs){
                        accS.AccountAccessLevel = 'Edit';
                        updatedVppAccs.add(accS);
                    }
                    if(Schema.SObjectType.AccountShare.isUpdateable()){
                        SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.UPDATABLE, updatedVppAccs);
                        update securityDecision.getRecords();
                        updatedVppAccs = securityDecision.getRecords();
                        response = 'Updated Shares!';
                    } 
                    else {
                        response = 'error is not updatable';
                    }
                }

                //Grab Virtual Accounts related to the CCC account and NOT shared with the user
                List<Account> vppAccs = [SELECT Id FROM Account WHERE Cat_Credit_Account_ID__c =: consolidatedAccID and RecordType.DeveloperName = 'Virtual_Account_Type' AND ID NOT IN (SELECT AccountID from AccountShare where UserOrGroupID =: UserInfo.GetUserId() AND AccountAccessLevel <> 'Edit') WITH SECURITY_ENFORCED];
                List<AccountShare> shareVPPAccs = new List<AccountShare>();
                //Share Virtual Accounts with the user
                for(Account vppAcc : vppAccs){
                    AccountShare shareVPPAcc = new AccountShare(
                        accountId = vppAcc.Id,
                        UserOrGroupId = UserInfo.getUserId(),
                        AccountAccessLevel = 'Edit',
                        OpportunityAccessLevel = 'None'
                    );
                    shareVPPAccs.add(shareVPPAcc);
                }
                if(shareVPPAccs.size() != 0){
                    if(Schema.SObjectType.AccountShare.isCreateable()){
                        SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.CREATABLE, shareVPPAccs);
                        insert securityDecision.getRecords();
                        shareVPPAccs = securityDecision.getRecords();
                        response = 'Inserted Shares!';
                    }
                    else{
                        System.debug('Insufficient access');
                    }
                }
            } else {
                response = 'No share records created!';
            }
            return response;
        }
    }
        
    public Class ContactDetailsWrapper{
        @AuraEnabled public List<Contact> contacts;
        @AuraEnabled public boolean isInternal;
        public ContactDetailsWrapper(List<Contact> contacts, boolean isInternal){
            this.contacts = contacts;
            this.isInternal = isInternal;
        } 
    }

    public Class VirtualAccountDetailsWrapper{
        @AuraEnabled public Decimal totalSum;
        @AuraEnabled public String currencyIsoCode;
        @AuraEnabled public Id consolidatedAccId;
        @AuraEnabled Public String accountNumber;
        @AuraEnabled Public String accountName;
        @AuraEnabled public Boolean isNAUser;
        @AuraEnabled Public String country;
        public VirtualAccountDetailsWrapper(Decimal totalSum, String currencyIsoCode, Id consolidatedAccId, String accountNumber, String accountName, Boolean isNAUser, String country){
            this.totalSum = totalSum;
            this.currencyIsoCode = currencyIsoCode;
            this.consolidatedAccId = consolidatedAccId;
            this.accountNumber = accountNumber;
            this.accountName = accountName;
            this.isNAUser = isNAUser;
            this.country = country;
        } 
    }
}