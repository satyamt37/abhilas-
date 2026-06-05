public with sharing class API_POS_AccountSearchHandler extends API_POS_AbstractHandler {
   
    // This entry point for Cat Credit Commerce
    public static void handle(RestRequest req, RestResponse rsp) {
        //Integration_Logs__c eventLog = new Integration_Logs__c();
        try{
            API_POS_AbstractHandler.handle(req,rsp); 
            
            if(API_POS_AbstractHandler.err != null){
                system.debug('**calling Job**');
                System.enqueueJob(new IntegrationLogQueueable(req,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'validation errors'));
                return;
            }
            Request reqst = API_POS_AbstractHandler.requestTyped;
            list<Account> lstAccount = [select Id,Name,accountNumber,Account_Country__c,CurrencyIsoCode,CPC_Prepaid_Credit_Account_Balance__c from account where accountNumber =: reqst.accountNumber and recordtype.Name = :API_POS_Constants.CATCREDITACCOUNTTYPE WITH USER_MODE]; //Added USER_MODE under US 56141
            system.debug('***lstAccount***'+lstAccount);
            if(lstAccount.isEmpty()){
                rsp.statusCode = 400;
                rsp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('accountNumber'));
                System.enqueueJob(new IntegrationLogQueueable(req,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'Account not found'));
                return;
            }
            system.debug('***requestUntyped***'+API_POS_AbstractHandler.requestUntyped);
            if(API_POS_AbstractHandler.requestUntyped.get('accountCountry') != lstAccount[0].Account_Country__c){
                rsp.statusCode = 400;
                rsp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('accountCountry'));
                System.enqueueJob(new IntegrationLogQueueable(req,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'AccountCountry mismatch'));
                return;
            }
            list<Contact> lstContact =  API_POS_Utility.populateContactList(lstAccount[0].Id,reqst.userEmail);
            if(lstContact.isEmpty()){
                rsp.statusCode = 400;
                rsp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('userEmail'));
                System.enqueueJob(new IntegrationLogQueueable(req,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'userEmail not found'));
                return;
            }
            API_POS_AccountSearchHandler.Response response = new API_POS_AccountSearchHandler.Response();
            response.accountId = lstAccount[0].Id;
            response.accountBalance = String.valueOf(lstAccount[0].CPC_Prepaid_Credit_Account_Balance__c);
            response.accountCurrencyCode = lstAccount[0].CurrencyIsoCode;
            response.accountName = lstAccount[0].Name;
            response.country = lstAccount[0].Account_Country__c;
            response.accountLast4 = String.ValueOf(lstAccount[0].accountNumber).right(4);
            rsp.responseBody = API_POS_Utility.serializeJson(response);
            rsp.statusCode = 200;
           System.enqueueJob(new IntegrationLogQueueable(req,rsp,null,true,API_POS_Utility.Source,API_POS_Utility.trackingId,''));
            return;
            
            
        }catch(exception e){
            System.debug('***Message: ' + e.getMessage());    
            System.debug('***Cause: ' + e.getCause());    
            System.debug('****Line number: ' + e.getLineNumber());    
            System.debug('****Stack trace: ' + e.getStackTraceString());
            rsp.statusCode = 400;
            // TODO: need to change this error message
            rsp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse(''));
        	System.enqueueJob(new IntegrationLogQueueable(req,rsp,e,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'code exception'));
            return;
        }
        
    }

    // Common entry point for Dealer request
    public static void handleDealerRequest(RestRequest req, RestResponse rsp) {
       // Integration_Logs__c eventLog = new Integration_Logs__c();
        System.debug('[SB] URI: '+ req.requestURI);
        try {
            // Very first, let's determine whether this dealer request is for Credit or Card
            // Control flag will be API_POS_Utility.IS_CREDIT_DEALER
            API_POS_Utility.getApiInfo(req.requestURI);

            // Then, validate the required fields
            API_POS_AbstractHandler.handle(req, rsp);
            Request reqTyped = API_POS_AbstractHandler.requestTyped;
            system.debug('*reqTyped**'+reqTyped);
            if (API_POS_AbstractHandler.err != null) {
           		System.enqueueJob(new IntegrationLogQueueable(req,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'validation errors'));
                return;
            }
            
            Map<String, String> reqUntyped = new Map<String, String>();
            for (String fieldName : API_POS_AbstractHandler.requestUntyped.keySet()) {
                reqUntyped.put(fieldName, String.valueOf(API_POS_AbstractHandler.requestUntyped.get(fieldName)));
            }

            /*
            Upon receipt of the above information, Salesforce should then once again VALIDATE the following:
            1. `dealerLocationId` exists in SF and IS VALID:
                a) can be found in SF
                b) country of the Dealer Location record found in SF is NOT BLANK
                c) country of the Dealer Location record found in SF is MATCHED TO that of the `accountCountry` obtained in the request
            2. `accountCountry` being searched matches that of the Country field value on the existing Dealer Location record
            */
            List<Dealer_Location__c> dealerLocationList = [
                SELECT ID, Country__c
                FROM Dealer_Location__c
                WHERE ID = :reqTyped.dealerLocationId
                AND Country__c = :reqTyped.accountCountry
                WITH USER_MODE
                LIMIT 1
            ];
            // 1a. Dealer Location record can be found in SF
            // 1b. Country of the Dealer Location record found in SF is NOT BLANK
            // 1c. Country of the Dealer Location record found in SF is MATCHED TO that of the `accountCountry` obtained in the request
            //if (dealerLocationList.isEmpty() || String.isBlank(dealerLocationList[0].Country__c) || dealerLocationList[0].Country__c != reqTyped.accountCountry) {
            if (dealerLocationList.isEmpty()) {
                rsp.statusCode = 400;
                rsp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('dealerLocationId'));
             	System.enqueueJob(new IntegrationLogQueueable(req,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'dealerLocationId error'));
                return;
            }

            // Until here, validation is common for both Credit or Card.
            // Now, we need to handle them separately.
            if (API_POS_Utility.IS_CREDIT_DEALER) {
                handleCreditDealerRequest(req, rsp, reqTyped, reqUntyped);
            } else {
                handleCardDealerRequest(req, rsp, reqTyped, reqUntyped);
            }

        } catch (exception e) {
            System.debug('[SB] Search API Exception: ' + e.getMessage());
            rsp.statusCode = 400;
            // TODO: need to change this error message
            rsp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse(''));
          	System.enqueueJob(new IntegrationLogQueueable(req,rsp,e,false,API_POS_Utility.Source,API_POS_Utility.trackingId,''));
        }        
    }

    // Handler for Card Dealer Request
    private static void handleCardDealerRequest(
        RestRequest req,
        RestResponse rsp,
        Request reqTyped,
        Map<String, String> reqUntyped
    ) {
        // Integration_Logs__c eventLog = new Integration_Logs__c();
        // Build a dynamic query for the optional fields obtained in the request
        GC_CA_Country_API_Configuration__mdt countryConfig = API_POS_Utility.getCountryAPIConfigs(reqTyped.accountCountry);
        if (countryConfig == null) {
                rsp.statusCode = 400;
                rsp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse(''));
                System.enqueueJob(new IntegrationLogQueueable(req,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'accountCountry not found in metadata'));
                return;
        }
        Map<String, Object> constraintBindMap = new Map<String, Object>{
            'accRecordType' => API_POS_Constants.COMMERCIALACCOUNTTYPE,
            'accClassification' => API_POS_Constants.INDIVIDUAL,
            'accSourceDatabase' => countryConfig.Database_Source__c,//'TSYS_' + reqTyped.accountCountry
            'closedTSYS' => false    
        };
        List<String> queryFieldList= new List<String>{
            'Id',
            'Name',
            'AccountNumber',
            'Account_Classification_TSYS__c',
            'CurrencyIsoCode',
            'SOURCE__c',
            'Parent.Credit_Revoked_TSYS__c', // US 46599
            'Parent.Name',
            'Parent.AccountNumber',
            'Parent.Account_Classification_TSYS__c',
            'Parent.Account_AR_Address__c',
            'Parent.Account_AR_City__c',
            'Parent.Account_AR_State__c',
            'Parent.Account_AR_Country__c',
            'Parent.Account_AR_Zip__c'
        };

        String queryCmd = 'SELECT ';
        queryCmd += String.join(queryFieldList, ', ');
        queryCmd += ' FROM Account';
        queryCmd += ' WHERE RecordType.Name = :accRecordType';
        queryCmd += ' AND SOURCE__c = :accSourceDatabase';
        queryCmd += ' AND Account_Classification_TSYS__c = :accClassification';
        queryCmd += ' AND Closed_TSYS__c = :closedTSYS';
        queryCmd += ' AND Parent_Closed_TSYS__c = :closedTSYS';

        // If Contact info (firstName and/or lastName) is provided, use it in the query
        if (String.isNotBlank(reqUntyped.get('firstName')) || String.isNotBlank(reqUntyped.get('lastName'))) {
            queryCmd += ' AND Id IN (SELECT AccountId FROM Contact WHERE';
            if (String.isNotBlank(reqUntyped.get('firstName'))) {
                constraintBindMap.put('contactFirstName', reqUntyped.get('firstName'));
                queryCmd += ' FirstName = :contactFirstName';
                if (String.isNotBlank(reqUntyped.get('lastName'))) {
                    queryCmd += ' AND';
                }
            }
            if (String.isNotBlank(reqUntyped.get('lastName'))) {
                constraintBindMap.put('contactLastName', reqUntyped.get('lastName'));
                queryCmd += ' LastName = :contactLastName';
            }
            queryCmd += ')';
        }

        // If accountNumber is provided, use it in the query
        if (String.isNotBlank(reqTyped.accountNumber)) {
            if (reqTyped.accountNumber.length() != 16) {
				successResponse(req,rsp); //US 80607: send empty array in response with SUCCESS msg
                return;
            }
            constraintBindMap.put('accNumber', reqTyped.accountNumber);
            //shankar.V US 47764 Accepting Corporate Acc Number to return individual 
            list<account> acclst = [select Id,Account_Classification_TSYS__c from Account where AccountNumber = :reqTyped.accountNumber with User_mode];
            if (acclst.isEmpty()) {
                successResponse(req,rsp); //US 80607: if accList is empty send empty array in response with SUCCESS msg
				return;
            }
            if(acclst[0].Account_Classification_TSYS__c == 'Corporate'){
                
                queryCmd += ' AND ( parent.AccountNumber = :accNumber OR parent.parent.AccountNumber = :accNumber )';
            }
            else if( acclst[0].Account_Classification_TSYS__c == API_POS_Constants.INDIVIDUAL){
                queryCmd += ' AND AccountNumber = :accNumber';
            }

            if (String.isNotBlank(reqUntyped.get('accountLast4')) && (reqUntyped.get('accountLast4') != reqTyped.accountNumber.right(4))) {
                successResponse(req,rsp); //US 80607: send empty array in response with SUCCESS msg
                return;
            }
        } else if (String.isNotBlank(reqUntyped.get('accountLast4'))) {
            // If accountNumber is NOT provided but accountLast4 is provided, use accountLast4 in the query
            if (reqUntyped.get('accountLast4').length() != 4) {
                successResponse(req,rsp); //US 80607: send empty array in response with SUCCESS msg
                return;
            }
            constraintBindMap.put('accLast4', '%' + reqUntyped.get('accountLast4'));
            queryCmd += ' AND AccountNumber LIKE :accLast4';
        }

        // If individualAccountName is provided and it is 3 or more characters, use it in the query with LIKE
        if (String.isNotBlank(reqUntyped.get('individualAccountName'))) {
            if (reqUntyped.get('individualAccountName').length() < 3) {
                rsp.statusCode = 400;
                rsp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('individualAccountName'));
                System.enqueueJob(new IntegrationLogQueueable(req,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'individualAccountName char less than 3'));
                return;
            }
            constraintBindMap.put('accName', '%' + reqUntyped.get('individualAccountName') + '%');
            queryCmd += ' AND Name LIKE :accName';
        }

        queryCmd += ' ORDER BY Name ASC NULLS LAST';

        if (String.isNotBlank(reqUntyped.get('corporateAccountName'))) {
            if (reqUntyped.get('corporateAccountName').length() < 3) {
                rsp.statusCode = 400;
                rsp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('corporateAccountName'));
                System.enqueueJob(new IntegrationLogQueueable(req,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'corporateAccountName char less than 3'));
                return;
            }
        } else {
            // Max 25 if No Corporate Account name is provided
            queryCmd += ' LIMIT 25';
        }

        System.debug('[SB] queryCmd: ' + queryCmd);
        List<Account> accountList = Database.queryWithBinds(String.escapeSingleQuotes(queryCmd), constraintBindMap, AccessLevel.USER_MODE);

        System.debug('[SB] accountList: ' + accountList);
        if (accountList.isEmpty()) {
            successResponse(req,rsp); // US 80607: if accList is empty send empty array in response with SUCCESS msg
            return;
        }

        // Now, populate the response list
        List<Response> responseList = getResponseListForCardDealer(accountList, reqUntyped.get('corporateAccountName'));
        Map<String, List<Response>> responsePayload = new Map<String, List<Response>>{'accounts' => responseList};
        rsp.statusCode = 200;
        rsp.responseBody = Blob.valueOf(JSON.serialize(responsePayload, true));
        System.enqueueJob(new IntegrationLogQueueable(req,rsp,null,true,API_POS_Utility.Source,API_POS_Utility.trackingId,''));
        
    }

    // Handler for Credit Dealer Request
    private static void handleCreditDealerRequest(
        RestRequest req,
        RestResponse rsp,
        Request reqTyped,
        Map<String, String> reqUntyped
    ) {
        //Integration_Logs__c eventLog = new Integration_Logs__c();
        // Build a dynamic query for the optional fields obtained in the request
        Map<String, Object> constraintBindMap = new Map<String, Object>{
            'accRecordType' => API_POS_Constants.CATCREDITACCOUNTTYPE,
            'accCountry' => reqTyped.accountCountry
        };
        List<String> queryFieldList= new List<String>{
            'Id',
            'Name',
            'AccountNumber',
            'Account_Country__c',
            'Account_Status__c',
            'CurrencyIsoCode',
            'Company_Name__c',
            'BillingStreet',
            'BillingCity',
            'BillingState',
            'BillingCountry',
            'BillingPostalCode'
        };

        String queryCmd = 'SELECT ';
        queryCmd += String.join(queryFieldList, ', ');
        queryCmd += ' FROM Account';
        queryCmd += ' WHERE RecordType.Name = :accRecordType';
        queryCmd += ' AND Account_Country__c = :accCountry';

        // If Contact info (firstName and/or lastName) is provided, use it in the query
        if (String.isNotBlank(reqUntyped.get('firstName')) || String.isNotBlank(reqUntyped.get('lastName'))) {
            queryCmd += ' AND Id IN (SELECT AccountId FROM Contact WHERE';
            if (String.isNotBlank(reqUntyped.get('firstName'))) {
                constraintBindMap.put('contactFirstName', reqUntyped.get('firstName'));
                queryCmd += ' FirstName = :contactFirstName';
                if (String.isNotBlank(reqUntyped.get('lastName'))) {
                    queryCmd += ' AND';
                }
            }
            if (String.isNotBlank(reqUntyped.get('lastName'))) {
                constraintBindMap.put('contactLastName', reqUntyped.get('lastName'));
                queryCmd += ' LastName = :contactLastName';
            }
            queryCmd += ')';
        }

        // If accountNumber is provided, use it in the query
        if (String.isNotBlank(reqTyped.accountNumber)) {
            if (reqTyped.accountNumber.length() != 16) {    
                successResponse(req,rsp); //US 80607: send empty array in response with SUCCESS msg
				return;
            }
            constraintBindMap.put('accNumber', reqTyped.accountNumber);
            queryCmd += ' AND AccountNumber = :accNumber';
            if (String.isNotBlank(reqUntyped.get('accountLast4')) && (reqUntyped.get('accountLast4') != reqTyped.accountNumber.right(4))) {
                successResponse(req,rsp); //US 80607: send empty array in response with SUCCESS msg
				return;
            }
        } else if (String.isNotBlank(reqUntyped.get('accountLast4'))) {
            // If accountNumber is NOT provided but accountLast4 is provided, use accountLast4 in the query
            if (reqUntyped.get('accountLast4').length() != 4) {
                successResponse(req,rsp); //US 80607: send empty array in response with SUCCESS msgg
                return;
            }
            constraintBindMap.put('accLast4', '%' + reqUntyped.get('accountLast4'));
            queryCmd += ' AND AccountNumber LIKE :accLast4';
        }

        // If accountName is provided and it is 3 or more characters, use it in the query with LIKE
        if (String.isNotBlank(reqUntyped.get('accountName'))) {
            if (reqUntyped.get('accountName').length() < 3) {
                rsp.statusCode = 400;
                rsp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('accountName'));
                System.enqueueJob(new IntegrationLogQueueable(req,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'accountName length less than 3'));
                return;
            }
            constraintBindMap.put('accName', '%' + reqUntyped.get('accountName') + '%');
            queryCmd += ' AND Name LIKE :accName';
        }

        queryCmd += ' ORDER BY Name ASC NULLS LAST';
        queryCmd += ' LIMIT 25';

        System.debug('[SB] queryCmd: ' + queryCmd);
        List<Account> accountList = Database.queryWithBinds(String.escapeSingleQuotes(queryCmd), constraintBindMap, AccessLevel.USER_MODE);

        System.debug('[SB] accountList: ' + accountList);
        if (accountList.isEmpty()) {
            successResponse(req,rsp); //US 80607: if accList is empty send empty array in response with SUCCESS msg
			return;
        }

        // Now, populate the response list
        List<Response> responseList = getResponseListForCreditDealer(accountList);
        Map<String, List<Response>> responsePayload = new Map<String, List<Response>>{'accounts' => responseList};
        rsp.statusCode = 200;
        rsp.responseBody = Blob.valueOf(JSON.serialize(responsePayload, true));
        System.enqueueJob(new IntegrationLogQueueable(req,rsp,null,true,API_POS_Utility.Source,API_POS_Utility.trackingId,''));
    }

    // Helper method to populate the response list for Card Dealer request
    private static List<Response> getResponseListForCardDealer(List<Account> accountList, String corpAccountName) {
        // If Corporate Account name is provided, we need to filter the result even further
        // Therefore, we will pre-fetch the list of grand-parent accounts if the parent is Sub Account
        Map<Id, Account> subAccountMap = new Map<ID, Account>();
        List<Id> subAccountIdList = new List<Id>();
        for (Account acc : accountList) {
            if (acc.Parent != null && acc.Parent.Account_Classification_TSYS__c == API_POS_Constants.SUB_ACCOUNT) {
                subAccountIdList.add(acc.Parent.Id);
            }
        }
        if (subAccountIdList.size() > 0) {
            subAccountMap = new Map<Id, Account>([
                SELECT Id, Parent.Name, Parent.AccountNumber, Parent.Account_Classification_TSYS__c, Parent.Credit_Revoked_TSYS__c  // US 46599 Add Parent.Credit_Revoked_TSYS__c 
                FROM Account
                WHERE Id IN :subAccountIdList
                WITH USER_MODE
            ]);
        }
        // Now, let's populate the response list
        Integer counter = 0;
        List<Response> responseList = new List<Response>();
        for (Account acc : accountList) {
            Response item = new Response();
            // If the parent exists
            if (acc.Parent != null) {
                if (acc.Parent.Account_Classification_TSYS__c == null) {
                    continue;  // Parent didn't meet the criteria. Skip!!!
                }
                // If the parent is Sub Account, use the pre-fetched list to populate Corporate Account fields
                if (acc.Parent.Account_Classification_TSYS__c == API_POS_Constants.SUB_ACCOUNT) {
                    // Fields from Sub Account
                    item.financeOfficeAccountName = acc.Parent.Name;
                    item.financeOfficeAccountLast4 = (acc.Parent.AccountNumber != null) ? String.ValueOf(acc.Parent.AccountNumber).right(4) : null;
                    // Check if the parent of Sub Account is Corporate Account
                    Account sub = subAccountMap.get(acc.Parent.Id);
                    // If Corporate Account name is provided, we need to filter the result even further
                    if (String.isNotBlank(corpAccountName)) {
                        if (sub == null || sub.Parent == null || sub.Parent.Name == null || !sub.Parent.Name.containsIgnoreCase(corpAccountName)) {
                            continue;  // Parent didn't meet the criteria when Corporate Account name is provided. Skip!!!
                        }
                    }
                    if (sub != null && sub.Parent != null && sub.Parent.Account_Classification_TSYS__c == API_POS_Constants.CORPORATE) {
                        // Fields from Corporate account
                        item.companyName = sub.Parent.Name;
                        item.corporateAccountNumberLast4 = (sub.Parent.AccountNumber != null) ? String.ValueOf(sub.Parent.AccountNumber).right(4) : null;
                        item.accountStatus = (sub.Parent.Credit_Revoked_TSYS__c == true) ? 'Revoked': 'Active';  // US 46599
                    }
                } else if (acc.Parent.Account_Classification_TSYS__c == API_POS_Constants.CORPORATE) {
                    // If Corporate Account name is provided, we need to filter the result even further
                    if (String.isNotBlank(corpAccountName)) {
                        if (acc.Parent.Name == null || !acc.Parent.Name.containsIgnoreCase(corpAccountName)) {
                            continue;  // Parent didn't meet the criteria when Corporate Account name is provided. Skip!!!
                        }
                    }
                    // Fields from Corporate account
                    item.companyName = acc.Parent.Name;
                    item.corporateAccountNumberLast4 = (acc.Parent.AccountNumber != null) ? String.ValueOf(acc.Parent.AccountNumber).right(4) : null;
                    item.accountStatus = (acc.Parent.Credit_Revoked_TSYS__c == true) ? 'Revoked': 'Active';  // US 46599
                } else {
                    // It shouldn't come here, but just in case it does.
                    continue;  // Parent didn't meet the criteria. Skip!!!
                }
            }
            // Fields from Individual account
            item.accountId = acc.Id;
            item.accountName = acc.Name;
            item.accountCurrencyCode = acc.CurrencyIsoCode;
            item.accountLast4 = (acc.accountNumber != null) ? String.ValueOf(acc.accountNumber).right(4) : null;
            // Address fields are always for the Parent of the Individual account  -- whether it is Sub or Corporate
            if (acc.Parent != null) {
                item.addressLine1 = acc.Parent.Account_AR_Address__c;
                item.addressLine2 = null;  // ???
                item.addressLine3 = null;  // ???
                item.addressLine4 = null;  // ???
                item.city = acc.Parent.Account_AR_City__c;
                item.state = acc.Parent.Account_AR_State__c;
                item.country = acc.Parent.Account_AR_Country__c;
                item.postalZipCode = acc.Parent.Account_AR_Zip__c;
            }
            responseList.add(item);
            counter += 1;
            if (counter >= 25) {
                break; // LIMIT 25
            }
        }
        return responseList;
    }

    // Helper method to populate the response list for Credit Dealer request
    private static List<Response> getResponseListForCreditDealer(List<Account> accountList) {
        List<Response> responseList = new List<Response>();
        for (Account acc : accountList) {
            Response item = new Response();
            item.accountId = acc.Id;
            item.accountName = acc.Name;
            item.accountStatus = 'Active';// US 46599
            item.accountCurrencyCode = acc.CurrencyIsoCode;
            item.accountLast4 = (acc.accountNumber != null) ? String.ValueOf(acc.accountNumber).right(4) : null;
            item.companyName = acc.Company_Name__c;
            item.addressLine1 = acc.BillingStreet;
            item.addressLine2 = null;  // ???
            item.addressLine3 = null;  // ???
            item.addressLine4 = null;  // ???
            item.city = acc.BillingCity;
            item.state = acc.BillingState;
            item.country = acc.BillingCountry;
            item.postalZipCode = acc.BillingPostalCode;
            responseList.add(item);
        }
        return responseList;
    }
    
    //Method to populate SUCCESS msg and empty array as response 
    private static void successResponse(RestRequest req,RestResponse rsp){
        Map<String, List<Response>> responsePayload = new Map<String, List<Response>>{'accounts' => new List<Response>()};
        rsp.statusCode = 200;
        rsp.responseBody = Blob.valueOf(JSON.serialize(responsePayload, true));
        System.enqueueJob(new IntegrationLogQueueable(req,rsp,null,true,API_POS_Utility.Source,API_POS_Utility.trackingId,''));
        return;
    }
}