public with sharing class GC_ValidateContractController {

    @AuraEnabled
    public static GC_Utility.DetailedResponse addContract(String token) {

        String decryptedString = MCF_EncryptionUtility.decryptAndValidateToken(token);
        withoutSharingWrapper wsWrapper = new withoutSharingWrapper();
        // Parse the JSON string back to an object if necessary
        Map<String, Object> payloadMap = (Map<String, Object>) JSON.deserializeUntyped(decryptedString);
		
        // Extract and cast the values
        String contractNum = (String) payloadMap.get('contractNum');
        String effectiveMonth = (String) payloadMap.get('effectiveMonth');
        String effectiveYear = (String) payloadMap.get('effectiveYear');
        String serialNum = (String) payloadMap.get('serialNum');
        // system.debug('No matching contracts1'+contractNum);
        // system.debug('No matching contracts1'+effectiveMonth);
        // system.debug('No matching contracts2'+effectiveYear);
        //  system.debug('No matching contracts3'+serialNum);

        String countryCode = GC_Utility.currentUser.Portal_Country__c;
		Id deleteAccount =null;
        contact contRecord= new contact();
        // get the current country settings
        TA_Country__c currentSettings = GC_Utility.getCountrySettings(countryCode);
		Id mycontactId = GC_Utility.currentUser.ContactId;
        GC_Utility.DetailedResponse response = new GC_Utility.DetailedResponse();
        response.isSuccess = false;
        //response.message =  Label.Registration_Validation + ' ' + Label.GP_Unable_to_Add_Contract + ' ' + GC_Utility.getSupportPhone(countryCode);
        response.message = Label.GP_Registration_Validation + ' ' + GC_Utility.getSupportPhone(countryCode); // Cannot have distint error messages that can increase brute force search csirt #888
        //system.debug('before cont');
		contRecord = [select id,accountId,CommunityUserValidation__c from contact where id = :mycontactId limit 1];
        //system.debug('contRecord' + contRecord);
        //system.debug('nEffectiveYear' + effectiveYear);
        Contract_c__c requestedContract;
        User user = GC_Utility.currentUser;
        
        // Change for 51668 BC 888 starts
        if(MCF_Rate_Limit_Utility.requestLogExceedsLimit()){
            response.message =system.Label.GC_RequestLimitErrorMessage;
            return response;
        }
        // Change for 51668 BC 888 ends
                
        String contractNumUnformatted = contractNum.replace(' ', '').replace('-', '').replace('_', '');
        String serialNumUnformatted = serialNum.replace(' ', '').replace('-', '').replace('_', '');
        Integer nEffectiveYear = Integer.valueOf(effectiveYear);
        Integer nEffectiveMonth = Integer.valueOf(effectiveMonth);

        requestedContract = wsWrapper.locateContract(contractNumUnformatted, nEffectiveYear, nEffectiveMonth); // Chetts1 ALM 2571
        // if a contract was found, verify we can link to it
        if(requestedContract != null){
            //system.debug('if');
            // non portal users cannot add contracts
            if (GC_Utility.isCustomerPortalUser() || GC_Utility.isProspectivePortalUser()) {
                
                // check that the contract is valid
                GC_Utility.DetailedResponse isValidResponse = wsWrapper.isValidContract(currentSettings, requestedContract, serialNumUnformatted, nEffectiveYear, nEffectiveMonth);
                if(!isValidResponse.isSuccess){
                    //response.message = isValidResponse.message; // Cannot have distint error messages that can increase brute force search csirt #888
                    return response; //cannot show a different response time csirt #888
                }

                // check if the contract is eligible to be added - business rules checking
                GC_Utility.DetailedResponse isEligibleResponse = wsWrapper.isEligibleContractToAdd(currentSettings, requestedContract);
                if(!isEligibleResponse.isSuccess){
                    //response.message = isEligibleResponse.message; // Cannot have distint error messages that can increase brute force search csirt #888
                    return response; //cannot show a different response time csirt #888
                }

                // check if the contract has already been shared
                if (wsWrapper.isContractAdded(requestedContract.Id)) {
                    //response.message = system.label.GP_Contract_Already_Added; // Cannot have distint error messages that can increase brute force search csirt #888
                    return response; //cannot show a different response time csirt #888
                }
            
            
                // If the running user is part of a prospective account, we need to relink their user if they do not have any OCA
                String RecordType = '';

                if(GC_Utility.isProspectivePortalUser()){
             
                   List<Online_Credit_Application__c> ocas = [SELECT Id, RecordTypeid FROM Online_Credit_Application__c WHERE Account__c = :GC_Utility.currentUser.AccountId WITH USER_MODE];
                  // system.debug('ocas 85'+ocas);
                   ID CatCardRecordTypeId = AdminUtility.getAccountRecordTypeId('Cat_Card_Record_Type');
                   ID OcaRetailRecordType = AdminUtility.getAccountRecordTypeId('OCA_Retail_Record_Type');


                    // if there are any OCA related to the user's Account they must contact support before the contract can be linked

                    if(ocas.size() > 0 ){
                        //commenting if condition as a part of 71627 US
                       // RecordType = ocas[0].RecordTypeid; 

                        //check with wesley whats happening here??

                      //  if (RecordType == OcaRetailRecordType){

                        //    response.message = Label.GP_Registration_Validation + ' ' + GC_Utility.getSupportPhone(countryCode);
                          //  return response;// cannot show a different response time csirt #888
                        //}else{
                            //18644 san - portal role optimization change to not delete or replace the prospect account. 05 Jan 2023


                            //if oca record type is cat card record type we dont update the contact we will add a Account contact relationship. The prospect account will still be the primary acocunt on contact. 
                           // system.debug('RecordType IN 108');

                            wsWrapper.addAccountToAccountContactRelationship(requestedContract.Account__c);  

                      
                          //  }

                    }
                    else{
                      // system.debug('RecordType IN 117');

                         //18644 san - portal role optimization change to not delete or replace the prospect account. 05 Jan 2023
                         //if oca size not greater than 0 we will add a Account contact relationship. The prospect account will still be the primary acocunt on contact. 
                         wsWrapper.addAccountToAccountContactRelationship(requestedContract.Account__c);  


                       }
                }
                else{
                   // system.debug('RecordType IN 127');

                    //added this else for 8016 user story in similar to link cat card functionality
                    wsWrapper.addAccountToAccountContactRelationship(requestedContract.Account__c);  
                }

                // Share the contract to the user
                wsWrapper.createAccountAndContractShare(user, requestedContract);


                 //Shashi P OAM Changes begins ALM 2659.
                //wsWrapper.updateAccount(requestedContract.Account__c);
                /*List<Account> UserAccount = [SELECT Id, My_Account__c FROM Account Where id=: requestedContract.Account__c WITH USER_MODE LIMIT 1];
                if(UserAccount.size() > 0 && !UserAccount[0].My_Account__c) {
                    UserAccount[0].My_Account__c = true;
                    update UserAccount[0];
                }*/
                //Shashi P OAM Changes ends ALM 2659.
                
                //Login -- B2C Project
                /*if(deleteAccount != null)
                {
                    try{
                        //system.debug('Contact update starting'+contRecord);
        	            updateContact(contRecord.Id);
                        //system.debug('Account Delete starting');
                        List<Account> delAcc = [SELECT ID FROM Account WHERE Id = :deleteAccount WITH USER_MODE]; 
						Database.deleteResult[] srList = Database.delete(delAcc, false, AccessLevel.USER_MODE);
    	                
                    }catch(Exception e){
                        system.debug('Generic Catch Error');
                        response.isSuccess = true;
                		response.message = 'There was an error in registration. please contact your administration ';
                		return response;
                    }
               }*/
                
                response.isSuccess = true;
                response.message = null;
                return response;
            }
            else {
                //system.debug('else');
                response.message = Label.Registration_Validation + ' ' + system.Label.Note_Internal_users_do_not_add_accounts;
            }
        }
        else{
            AdminUtility.wait(Integer.valueof((Math.random() * 1000)));
        }
        //system.debug('response: '+response);
        return response;
    }
    
    private without sharing class withoutSharingWrapper{
        private contract_c__c locateContract (String unformattedContractNumber, Integer effectiveYear, Integer effectiveMonth ) {
            List<Contract_c__c> contracts;
            try{
                contracts = [
                    SELECT Name, Contract_Number_Unformatted__c, Legal_Case_Open__c, Active_Assets__c, Book_Classification__c, Commencement_Date__c,
                    UnisonDealer__c, Dealer_Code__c, Contract_AR_Zip_Postal_Code__c, Branch__c, Branch_Code__c, Branch_Code_Short__c,
                    Contract_Status_Code__c, Contract_Status__c, Account__c, Blocked_From_Portal__c, Source__c, Legal_Status_Code__c, (
                        SELECT Name, Asset_Status__c, Model__c, SerialNumber__c, SerialNumber_Unformatted__c, Return_Type__c
                        FROM Assets2__r
                    )
                    FROM Contract_c__c
                    WHERE Contract_Number_Unformatted__c = :String.escapeSingleQuotes(unformattedContractNumber) AND CALENDAR_YEAR(Commencement_Date__c) = :effectiveYear AND CALENDAR_MONTH(Commencement_Date__c) = :effectiveMonth
                    
                    LIMIT 1 ];  // chetts1 ALM 2571 
            }catch(Exception e){system.debug('Generic Catch Exception on Contract Query');}
            if (contracts!= null && contracts.size() > 0) {
                return contracts[0];
            }
            else {
                return null;
            }
        }

        private GC_Utility.DetailedResponse isValidContract(TA_Country__c settings, Contract_c__c con, String contractSerial, Integer commYear, Integer commMonth) {
            Integer contractCommencementDate;
            GC_Utility.DetailedResponse response = new GC_Utility.DetailedResponse();
            if(UserInfo.getLocale() == 'th_TH')
            {
                contractCommencementDate=con.Commencement_Date__c.year()-543;
            }
            else
            {
                contractCommencementDate =con.Commencement_Date__c.year();
            }
            if (con.Commencement_Date__c.month() != commMonth || contractCommencementDate != commYear) {
                system.debug('No matching contracts!');
                response.isSuccess = false;
                response.message = System.Label.GP_Registration_Validation; //cannot show a different response time csirt #888
                return response;
            }
            
            if (!(Integer.valueOf(con.Active_Assets__c) > 0)) {
                system.debug('Inactive Contract!');
                response.isSuccess = false;
                response.message = System.Label.GP_Registration_Validation; //cannot show a different response time csirt #888
                return response;
            }
            if (contractSerial != null) {
                Asset__c[] assets = [Select id From Asset__c where Contract_Number__c = :con.id and SerialNumber_Unformatted__c = :String.escapeSingleQuotes(contractSerial)];
                system.debug('Serial Number is matched if the above row returns 1!');
                if (!(assets.size() > 0)) {
                    Asset__c[] assets1 = [Select id From Asset__c where Contract_Number__c = :con.id and CCAN_Unformatted__c = :String.escapeSingleQuotes(contractSerial)];
                    
                    if (!(assets1.size() > 0)) {
                        system.debug('Serial Number and CCAN is not matched!');
                        response.isSuccess = false;
                        response.message = System.Label.GP_Registration_Validation; //cannot show a different response time csirt #888
                        return response;
                    }
                }
            }
            
            response.isSuccess = true;
            return response;
        }

        private GC_Utility.DetailedResponse isEligibleContractToAdd(TA_Country__c userSettings, Contract_c__c con){
            GC_Utility.DetailedResponse response = new GC_Utility.DetailedResponse();
        
            if (con.Blocked_From_Portal__c ) {
                System.debug('Contract Blocked from portal');
                response.isSuccess = false;
                response.message = System.Label.GP_Registration_Validation; //cannot show a different response time csirt #888
                return response;
            }
            
            if (!(con.Source__c != null && userSettings.GP_Operating_Unit__c != null
                && GP_Utility.isListContains(userSettings.GP_Operating_Unit__c, con.Source__c, ';'))) {
                    System.debug('Operating Unit Mismatch');
                    response.isSuccess = false;
                    response.message = System.Label.GP_Registration_Validation; //cannot show a different response time csirt #888
                    return response;
                }
            //System.debug('Valid Operating Unit');
            
            if ((con.Legal_Status_Code__c != null && userSettings.GP_Restricted_Legal_Status_Codes__c != null
                && GP_Utility.isListContains(userSettings.GP_Restricted_Legal_Status_Codes__c, con.Legal_Status_Code__c.trim(), ';')) ||
                ( con.Contract_Status__c != null && userSettings.GP_Restricted_Legal_Status_Codes__c != null
                && GP_Utility.isListContains(userSettings.GP_Restricted_Legal_Status_Codes__c, con.Contract_Status__c.trim(), ';')
                )) {
                    System.debug('restricted legal code...');
                    response.isSuccess = false;
                    response.message = System.Label.GP_Registration_Validation; //cannot show a different response time csirt #888
                    return response;
                }
            
            if (userSettings.GP_Legal_Case_Enabled__c && con.Legal_Case_Open__c) {
                System.debug('legal case open...');
                response.isSuccess = false;
                response.message = System.Label.GP_Registration_Validation; //cannot show a different response time csirt #888
                return response;
            }
            //System.debug('Valid legal code...');
            
            if ((con.Branch__c != null || con.Branch_Code__c != null) && userSettings.GP_Restricted_Branch_Code__c != null
                && (GP_Utility.isListContains(userSettings.GP_Restricted_Branch_Code__c, con.Branch_Code__c, ';')
                    || GP_Utility.isListContains(userSettings.GP_Restricted_Branch_Code__c, con.Branch__c, ';'))) {
                        
                        System.debug('Restricted branch Codes...');
                        response.isSuccess = false;
                        response.message = System.Label.GP_Registration_Validation; //cannot show a different response time csirt #888
                        return response;
                    }
            //System.debug('Valid branch Codes...');
            
            if (con.UnisonDealer__c != null && userSettings.GP_Restricted_Dealer_Codes__c != null
                && GP_Utility.isListContains(userSettings.GP_Restricted_Dealer_Codes__c, con.UnisonDealer__c, ';')) {
                    response.isSuccess = false;
                    response.message = System.Label.GP_Registration_Validation; //cannot show a different response time csirt #888
                    return response;
                }
            //System.debug('Valid Dealer Codes...');
            
            if (userSettings.GP_Exclude_Terminated_Assets__c) {
                List<Asset__c> relatedAssets;
                if (con.Assets2__r != null && con.Assets2__r.size() > 0) {
                    relatedAssets = con.Assets2__r;
                    for (Asset__c a : relatedAssets) {
                        if ((a.Return_Type__c != null && a.Return_Type__c.equalsIgnoreCase('REPOS_REQUEST'))
                            || (a.Return_Type__c != null && a.Return_Type__c.equalsIgnoreCase('NOTIFY_OF_INTENT_TO_RETURN'))) {
                                //System.debug('Terminated Assets Found...');
                                response.isSuccess = false;
                                response.message = System.Label.GP_Registration_Validation; //cannot show a different response time csirt #888
                                return response;
                            }
                    }
                }
            }
            
            response.isSuccess = true;
            return response;
        }
        private void addAccountToAccountContactRelationship(String accId){
            GC_CA_Utility.addAccountToAccountContactRelationship(accId);
        }
        private void createAccountAndContractShare(User user, Contract_c__c contract){
            new GP_ContractSharing().createAccountAndContractShare(user, contract);
        }
        private boolean isContractAdded(String conId){
            if (UserInfo.getFirstName() != 'CustomerPortal' && UserInfo.getFirstName() != 'DealerPortal' && UserInfo.getFirstName() != 'catfinancialna') {
                list < Contract_c__Share > cons = [select id from Contract_c__Share where ParentId = :conId and UserOrGroupId = :UserInfo.getUserId()];
                if (cons.size() > 0) {
                    return true;
                }
            }
            return false;
        }
        private void updateAccount(Id accountId){
            List<Account> UserAccount = [SELECT Id, My_Account__c FROM Account Where id=: accountId LIMIT 1];
            if(UserAccount.size() > 0 && !UserAccount[0].My_Account__c) {
                UserAccount[0].My_Account__c = true;
                update UserAccount[0];
            }
        }
        private void updateContact(Id contId){
            contact contRecord = [SELECT id,CommunityUserValidation__c FROM contact WHERE id = : contId];
            contRecord.CommunityUserValidation__c = false;
            update contRecord;
        }
    }
    
    @future (callout=true)
	public static void updateContact(Id contId) {
        //system.debug(contId + 'contId');
        withoutSharingWrapper wsWrapper = new withoutSharingWrapper();
        wsWrapper.updateContact(contId);
    
	}

 
}