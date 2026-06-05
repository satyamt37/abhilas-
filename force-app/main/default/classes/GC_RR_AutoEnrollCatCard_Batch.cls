/*
 * Author: Niraj Baghele (Perficient)
 * 20/02/2023
 * Description : Auto Enroll Batch job for new Cat Cards
 * Only FPD - Integration Profile will be given access to the class
 */

public with sharing class GC_RR_AutoEnrollCatCard_Batch implements Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts {

    // Global Variables
    String cycleBatch;
    List<GC_RR_Countries_Config__mdt> autoEnrollData = new List<GC_RR_Countries_Config__mdt>();
    Map<String, GC_RR_Countries_Config__mdt> autoEnrollRecordByCommAccSource = new Map<String, GC_RR_Countries_Config__mdt>();
    List<String> getSources = new List<String>();
    List<String> accountNumbers = new List<String>();
    List<Account> accsToInsert = new List<Account>();
    //DM Test Class changes. New Variable to be set during Test.StartTest(), will override our metadata config
    @TestVisible Private Boolean apiCheckTestOverride = false;
    List<Database.SaveResult> accsLTYInsertionResults = new List<Database.SaveResult>();
    
    public GC_RR_AutoEnrollCatCard_Batch(String cycleBatch){
        this.cycleBatch = cycleBatch;
    }
     
    public Database.QueryLocator start(Database.BatchableContext bc){
        // Get GC_RR_Countries_Config__mdt records
        autoEnrollData = [SELECT GC_RR_Batch_Run_Cycle__c, GC_RR_CVR_Source__c, GC_RR_ProcessAccruals_Setting__c, GC_RR_Enable_CCID_Related_APIs__c FROM GC_RR_Countries_Config__mdt WHERE GC_RR_Batch_Run_Cycle__c =: cycleBatch WITH USER_MODE];

        // Get the Auto Enroll Setting by the Commercial Account Source 
        for(GC_RR_Countries_Config__mdt autoEnrollMtdRecord : autoEnrollData){
            autoEnrollRecordByCommAccSource.put(autoEnrollMtdRecord.GC_RR_ProcessAccruals_Setting__c, autoEnrollMtdRecord);

            /* Store Country Sources from 'GC_RR_Countries_Config__mdt' */
            String source = String.escapeSingleQuotes(autoEnrollMtdRecord.GC_RR_ProcessAccruals_Setting__c.escapeHTML4());
            getSources.add('SOURCE__c LIKE \'%'+source+'%\' OR');
            //getSources += 'SOURCE__c LIKE \'%'+source+'\' OR';
        }

        // Get rid of the last 'OR' statement
        getSources[getSources.size()-1] = getSources[getSources.size()-1].replace('OR', '');

        /* Manage 'Rewards Transaction' object fields for query */
        List<String> fieldsToQuery = new List<String>{
            'Id',
            'Name',
            'RecordType.DeveloperName',
            'Product_Type_TSYS__c',
            'Closed_TSYS__c',
            'CurrencyIsoCode',
            'CreatedDate',
            'RR_CCID__c',
            'RR_Loyalty_Create_Error_Msg__c',
            'RR_Loyalty_Account_ID__c',
            'RR_Loyalty_Account_Status__c',
            'RR_Loyalty_Account_Inactive_Reason__c',
            'Account_Classification_TSYS__c',
            'Account_Ship_To_Address1__c',
            'Account_Ship_To_City__c',
            'Account_Ship_To_State_Province__c',
            'Account_Ship_To_Zip_Postal_Code__c',
            'Account_Ship_To_Country__c',
            'Account_AR_Address__c',
            'Account_AR_City__c',
            'Account_AR_State__c',
            'Account_AR_Zip__c',
            'Account_AR_Country__c',
            'Address2__c',
            'Address3__c',
            'GC_CA_ManagedAccount__c',
            'Dealer_Code_del__c',
            'SOURCE__c',
            'ACCOUNT_EXT_ID__c',
            'Business_Type__c'
        };

        String accountCatCardData;
        string sourceUS = '%US%';
        string sourceCA = '%CA%';
        if (Test.isRunningTest()){
             accountCatCardData = 'SELECT '+ String.join(fieldsToQuery, ', ') +' FROM Account WHERE (RecordType.DeveloperName = \'Commercial_Account_Type\') AND (Account_Classification_TSYS__c = \'Corporate\') AND (Closed_TSYS__c = false)  AND (Product_Type_TSYS__c = \'Statement Bill\' OR Product_Type_TSYS__c = \'Invoice Bill\') AND (SOURCE__c LIKE \''+ sourceUS +'\' OR SOURCE__c LIKE \''+ sourceCA +'\') ORDER BY CreatedDate ASC LIMIT 50';
        }  
        else{   
            accountCatCardData = 'SELECT '+ String.join(fieldsToQuery, ', ') +' FROM Account WHERE (RecordType.DeveloperName = \'Commercial_Account_Type\') AND (Account_Classification_TSYS__c = \'Corporate\') AND (Closed_TSYS__c = false)  AND (Product_Type_TSYS__c = \'Statement Bill\' OR Product_Type_TSYS__c = \'Invoice Bill\') AND ('+String.join(getSources,' ')+') AND RR_Loyalty_Account_ID__c = null AND CreatedDate >= YESTERDAY ORDER BY CreatedDate ASC'; 

        }
        return Database.getQueryLocator(accountCatCardData);
    }

    public void execute(Database.BatchableContext bc, List<Account> accountCatCardList){
        String staticValueOne = 'PRIMARY';
        List<Account> updateCatCardAccounts = new List<Account>();
        Set<String> ltyAccsIDs = new Set<String>();
        Set<String> catCardAccsIDs = new Set<String>();

        // Get all the Loyalty and Commercial Account's IDs
        for(Account catCardAccRecord : accountCatCardList){
            ltyAccsIDs.add(catCardAccRecord.RR_Loyalty_Account_ID__c);
            catCardAccsIDs.add(catCardAccRecord.Id);
        }

        // Get all the Rewards Contacts realated to the LTY and Cat Card Accounts
        List<Contact> rewardContacts = new List<Contact>();
        rewardContacts = [
                            SELECT Id, AccountId, Email, Complete_Mobile_Number__c 
                            FROM Contact 
                            WHERE (AccountId IN :ltyAccsIDs OR AccountId IN :catCardAccsIDs)
                            AND Contact_Type__c = 'Other'
                            AND Role__c = 'Rewards'
                            AND Email <> null
                            AND Inactive__c = false
                            WITH USER_MODE
                        ];
        
        // Fill a Map with the LTY/Cat Card Id as a key and the Reward Contact as a value
        Map<String, Contact> rewardsCTCsByAccRefNo = new Map<String, Contact>();

        for(Contact ctcRecord : rewardContacts) {
            rewardsCTCsByAccRefNo.put(ctcRecord.AccountId, ctcRecord);
        }

        // Getting a list with brand new account numbers
        accountNumbers = GC_RR_GenerateLoyaltyAccountNumber.getBatchNewLoyaltyAccountNumber(accountCatCardList.size(),accountCatCardList.size(), new List<String>());
        
        Integer forIteration = 0;
        Map<String, Account> ccidByCatCardAccount = new Map<String, Account>();
        Map<String, String> newNameByCCID = new Map<String, String>();
        Map<String, Account> ltyAccountToCreateByCCID = new Map<String, Account>();
        MAP<String, Account> commAcctoLTYAcc = new Map<String, Account>();

        for(Account accCatCard: accountCatCardList){
            if(accCatCard.RR_CCID__c != null){
                    ccidByCatCardAccount.put(accCatCard.RR_CCID__c, accCatCard);
            }
            /* This used in query, to get details from contact */
            String refAccNo = accCatCard.Id;
            //Boolean relatedAPIsEnabled = autoEnrollRecordByCommAccSource.get(accCatCard.SOURCE__c).GC_RR_Enable_CCID_Related_APIs__c;
            //DM Test Class Changes - New method to swap between Override and actual custom metadata value, may not need a separate method here
            Boolean relatedAPIsEnabled = !apiCheckTestOverride 
                ? autoEnrollRecordByCommAccSource.get(accCatCard.SOURCE__c).GC_RR_Enable_CCID_Related_APIs__c 
                : apiCheckTestOverride;

            //Boolean relatedAPIsEnabled = getAPICheck();

            /* Initialize values */
            accCatCard.RR_Loyalty_Create_Error_Flag__c = false;

            if(accCatCard.RR_Loyalty_Create_Error_Msg__c != null){
                accCatCard.RR_Loyalty_Create_Error_Msg__c = '';
            }

            String sourceCatCardAcc = accCatCard.SOURCE__c.right(2) + '_LTY';
            
            /* Initialize values for the loyalty Account that might get created */
            Account accLYT = new Account();
            accLYT.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Loyalty_Account_Type').getRecordTypeId();
            accLYT.Name = accCatCard.Name; 
            accLYT.SOURCE__c = autoEnrollRecordByCommAccSource.get(accCatCard.SOURCE__C).GC_RR_CVR_Source__c;
            accLYT.Account_Country__c = accCatCard.SOURCE__c.right(2);
            accLYT.AccountNumber = accountNumbers[forIteration];
            accLYT.RR_Loyalty_Account_Number__c = accountNumbers[forIteration];
            accLYT.ACCOUNT_EXT_ID__c = accountNumbers[forIteration] + '_' + sourceCatCardAcc;
            accLYT.CurrencyIsoCode = accCatCard.CurrencyIsoCode;
            accLYT.Account_Ship_To_Address1__c = accCatCard.Account_AR_Address__c;
            accLYT.Account_Ship_To_City__c = accCatCard.Account_AR_City__c;
            accLYT.Account_Ship_To_State_Province__c = accCatCard.Account_AR_State__c;
            accLYT.Account_Ship_To_Zip_Postal_Code__c = accCatCard.Account_AR_Zip__c;
            accLYT.Account_Ship_To_Country__c = accCatCard.Account_AR_Country__c;
            accLYT.Business_Type__c = accCatCard.Business_Type__c;
            //accLYT.RR_Loyalty_Origination__c = 'Cat Card';
            // Set Effective Start Date when creating a new Loyalty Account
            accLYT.Effective_Start_Date__c = accCatCard.CreatedDate.date();
            
            if (accCatCard.GC_CA_ManagedAccount__c == true) {
                accLYT.RR_Loyalty_Account_Status__c = 'Inactive';
                accLYT.RR_Loyalty_Account_Inactive_Reason__c = 'Managed Account';
            }
            else {
                accLYT.RR_Loyalty_Account_Status__c = 'Active';
            }

            try{
                
                /* If the Account's country has enabled API's calls*/
                if(relatedAPIsEnabled && accCatCard.RR_CCID__c == null){
                    /* Map Account data for web service parameter */
                    String customerOrganizationBusinessName = accCatCard.Name;
                    String customerOrganizationAlternateName = accCatCard.Name;
                    String address1 = accCatCard.Account_AR_Address__c;
                    String cityName = accCatCard.Account_AR_City__c;
                    String stateOrProvinceCode = accCatCard.Account_AR_State__c;
                    String postalCode = accCatCard.Account_AR_Zip__c;
                    String countryCode = accCatCard.Account_AR_Country__c;
                    String dealerCode = accCatCard.Dealer_Code_del__c;
                    String address2 = accCatCard.Address2__c != null ? accCatCard.Address2__c : '';
                    String address3 = accCatCard.Address3__c != null ? accCatCard.Address3__c : '';
                    String subdivisionCode = accCatCard.Account_AR_Country__c +'-'+ accCatCard.Account_AR_State__c;

                    /* Map Static data for web service parameter */
                    Boolean topLevelIndicator = true;
                    String internalCustomer = 'N';
                    String status = 'Active';
                    String addressType = staticValueOne;
                    String emailType = staticValueOne;
                    String phoneType = staticValueOne;
                    String CCID = null;
                    String newName;

                    Boolean resultPrescriptiveSearchStatus = false;
                    Boolean resultCreateOrgStatus = false;

                    GC_RR_Web_PrescriptiveSearch_API.WebResponse resultPrescriptiveSearch;
                    resultPrescriptiveSearch = GC_RR_Web_PrescriptiveSearch_API.SearchOrgDetails(customerOrganizationBusinessName, address1, cityName, stateOrProvinceCode, postalCode, countryCode);
                    resultPrescriptiveSearchStatus = resultPrescriptiveSearch.isSuccess;
                    if(resultPrescriptiveSearchStatus == true){
                        /* Call PrescriptiveSearch API to get CCID */
                        CCID = resultPrescriptiveSearch.resp.CustomerOrganizationDetails.customerOrganizationIdentifier;
                        newName = resultPrescriptiveSearch.resp.CustomerOrganizationDetails.customerOrganizationBusinessName;
                    }

                    if(resultPrescriptiveSearchStatus != true){

                        String emailAddress;
                        String phoneNumber;
                        
                        /* Map Contact data for web service parameter */
                        if(rewardsCTCsByAccRefNo.get(refAccNo) != null){
                            emailAddress = rewardsCTCsByAccRefNo.get(refAccNo).Email == null ? '' : rewardsCTCsByAccRefNo.get(refAccNo).Email;
                            phoneNumber = rewardsCTCsByAccRefNo.get(refAccNo).Complete_Mobile_Number__c == null ? '' : rewardsCTCsByAccRefNo.get(refAccNo).Complete_Mobile_Number__c;
                        }

                        /* Call CreateOrg API to get CCID */
                        GC_RR_Web_CreateOrg_API.WebResponse resultCreateOrg;
                        resultCreateOrg = GC_RR_Web_CreateOrg_API.CreateOrgDetails(dealercode, customerOrganizationBusinessName, customerOrganizationBusinessName, topLevelIndicator, internalCustomer, status, addressType, address1, address2, address3, cityName, postalCode, stateOrProvinceCode, subdivisionCode, countryCode, emailType, emailAddress, phoneType, phoneNumber);
                        
                        /* Assigned CCID from CreateOrg API */
                        CCID = String.escapeSingleQuotes(resultCreateOrg.resp.CustomerOrganizationDetails.customerOrganizationIdentifier);
                        newName = String.escapeSingleQuotes(resultCreateOrg.resp.CustomerOrganizationDetails.customerOrganizationBusinessName);
                        resultCreateOrgStatus = resultCreateOrg.isSuccess;
                    }
                        /* Filling my map with the found/created CCID and its Cat Card Account */
                        ccidByCatCardAccount.put(CCID,accCatCard);
                        newNameByCCID.put(CCID, newName);
                        ltyAccountToCreateByCCID.put(CCID, accLYT);
                    	commAcctoLTYAcc.put(accCatCard.id,accLYT);
                }
                /* If the Account's country hasn't enabled API's calls*/
                else{
                    //IF the cat card came into the batch with a CCID already
                    if(accCatCard.RR_CCID__c != null){
                        ltyAccountToCreateByCCID.put(accCatCard.RR_CCID__c,accLYT);
                    } 
                    if(accCatCard.RR_CCID__c == null){
                    	updateCatCardAccounts.add(accCatCard);
                    }
                    commAcctoLTYAcc.put(accCatCard.id,accLYT);
                    
                    if(accountNumbers[forIteration] != null && accCatCard.RR_CCID__c == null){
                        accsToInsert.add(accLYT);                          
                    }
                }
            }
            catch(Exception e){
                accCatCard.RR_Loyalty_Create_Error_Flag__c = true;
                accCatCard.RR_Loyalty_Create_Error_Msg__c = e.getMessage();
                updateCatCardAccounts.add(accCatCard);
            }
            forIteration +=1;
        }

        /* Get ONLY the Loyalty Accounts with a CCID that matches the founds/created on the API Calls */
        List<Account> accLAT = [
                                SELECT Id, Name, RR_CCID__c, SOURCE__c, Effective_Start_Date__c
                                FROM Account 
                                WHERE RecordType.DeveloperName = 'Loyalty_Account_Type'
                                AND RR_CCID__c IN :ccidByCatCardAccount.keySet()
                                WITH USER_MODE
                                ];

        
        /* Aggruping loyalty Accounts with their respective CCID in a map */
        Map<String, Account> existingLTYAccsByCCID = new Map<String, Account>();
        
        for(Account ltyAccRecord :accLAT){
            existingLTYAccsByCCID.put(ltyAccRecord.RR_CCID__c, ltyAccRecord);
        }

        for(String ccid : ccidByCatCardAccount.keySet()){
            //If LTY exists already
            if (existingLTYAccsByCCID.keySet().contains(ccid)) {
                Account accCatCard =  ccidByCatCardAccount.get(ccid);
                String sourceLoyaltyAcc = existingLTYAccsByCCID.get(ccid).SOURCE__c;
                String sourceCatCardAcc = accCatCard.SOURCE__c.right(2) + '_LTY';
                if(sourceCatCardAcc == sourceLoyaltyAcc){
                    Account linkedLty = existingLTYAccsByCCID.get(CCID);
                    accCatCard.RR_Loyalty_Account_ID__c = linkedLty.Id;
                    accCatCard.RR_CCID__c = ccid;
                    // Adjust Effective Start Date on existing Loyalty when linking
                    Date accCreatedDate = accCatCard.CreatedDate != null ? accCatCard.CreatedDate.date() : Date.today();
                    if(linkedLty.Effective_Start_Date__c == null || linkedLty.Effective_Start_Date__c > accCreatedDate){
                        // stage change; will persist after we gather all updates to avoid partial DML
                        linkedLty.Effective_Start_Date__c = accCreatedDate;
                    }
                    updateCatCardAccounts.add(accCatCard);
                }
            }
            else {//If Loyalty Does not Already exist
                 Account accCatCard =  ccidByCatCardAccount.get(ccid);
                Account accLYT = ltyAccountToCreateByCCID.get(ccid);
                accLYT.Name = newNameByCCID.get(ccid) == null ? ccidByCatCardAccount.get(ccid).Name : newNameByCCID.get(ccid); 
                accLYT.RR_CCID__c = ccid;
                accLYT.RR_Loyalty_External_ID__c = accLYT.source__c + '_' + ccid;
                accCatCard.RR_CCID__c = ccid;
                updateCatCardAccounts.add(accCatCard);
                
                    accsToInsert.add(accLYT);  
            } // IF the ccid was already populated (Before Batch) -> ltyAccountToCreateByCCID is not populated but accsToInsert already has the account
        }

        // Insert created Loyalty Accounts and Update failed Cat Card Accounts
        if(Schema.SObjectType.Account.isCreateable() && Schema.SObjectType.Account.isUpdateable()){
            accsLTYInsertionResults = Database.insert(accsToInsert,false);
            
            // Persist any Effective_Start_Date__c adjustments made to existing LTYs during linking
            List<Account> existingLtyToUpdate = new List<Account>();
            for(Account ltyAdj : existingLTYAccsByCCID.values()){
                // Only update if field was modified in memory
                if(ltyAdj != null && ltyAdj.Effective_Start_Date__c != null){
                    existingLtyToUpdate.add(new Account(
                        Id = ltyAdj.Id,
                        Effective_Start_Date__c = ltyAdj.Effective_Start_Date__c
                    ));
                }
            }
            if(!existingLtyToUpdate.isEmpty()){
                update existingLtyToUpdate;
            }
            
            //We need to avoid adding our cat card to updateCatCardAccounts WHEN Cat Card ccid already exists AND LTY Does not exist
            for(Account comAcc : updateCatCardAccounts){
                if(comAcc.RR_Loyalty_Account_ID__c == null){
                    Account tempLtyAcc = commAcctoLTYAcc.get(comAcc.Id);
                    if(tempLtyAcc != null){
                        comAcc.RR_Loyalty_Account_ID__c  = tempLtyAcc.Id;
                    } else if(existingLTYAccsByCCID.get(comAcc.RR_CCID__c) != null){
                        comAcc.RR_Loyalty_Account_ID__c  = existingLTYAccsByCCID.get(comAcc.RR_CCID__c).id;
                    }
                } 
            }
            update updateCatCardAccounts;

            // Update Loyalty Credated Accounts to trigger GC_LMP_loyaltyMember_Creation's Flow
            List<Account> ltyAccsToUpdate = new List<Account>();

            for(Database.SaveResult ltyAccResult : accsLTYInsertionResults){
                // Check if the insert was succesfull
                if(ltyAccResult.isSuccess()){
                    Account newAcc = new Account(
                        Id = ltyAccResult.getId(),
                        RR_Loyalty_Origination__c = 'Cat Card'
                    );
                    // Adding to the update list only the Accounts that were successfully created
                    ltyAccsToUpdate.add(newAcc);
                }
            }

            // Check if the list is not empty
            if(!ltyAccsToUpdate.isEmpty()){
                update ltyAccsToUpdate;
            }
        }
        
    }
    public void finish(Database.BatchableContext bc){}
}