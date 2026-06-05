public with sharing class GC_CatCentral_CommonHandler {
     public static GC_MCF_API_Utility.ApiResponse handleGetAccountList(RestRequest req) {
        GC_MCF_API_Utility.ApiResponse apiResponse;
        list <Account> accounts = [SELECT Id, Name, AccountNumber, CCAN__c, Account_Type__c, Product_Type_TSYS__c
                                          FROM Account WHERE  My_Account__c = true and Recordtype.Name != 'Prospect Account Type' 
                                            WITH USER_MODE];
        
        if(accounts.size() == 0){
            apiResponse = new GC_MCF_API_Utility.ApiResponse(
                GC_MCF_API_Constants.HTTP_404,
                GC_MCF_API_Constants.ERROR_SUB_CODE_404_001,
                GC_MCF_API_Constants.MSG_ACCOUNT_NOT_FOUND
                );
            return apiResponse;
        }
        GC_CatCentral_CommonApiModels.GetAccountsResponse accountsResponse = new GC_CatCentral_CommonApiModels.GetAccountsResponse();
        accountsResponse.accounts = new List<GC_CatCentral_CommonApiModels.accountDetails>();
        for (Account acc : accounts) {  
            GC_CatCentral_CommonApiModels.accountDetails accDetails = new GC_CatCentral_CommonApiModels.accountDetails();
            accDetails.accountId = acc.Id;
                accDetails.accountName = acc.Name;
                accDetails.customerNumber = acc.CCAN__c;
                accDetails.accountType = acc.Account_Type__c; 
                accDetails.billingType = acc.Product_Type_TSYS__c;
                if (acc.AccountNumber != null && acc.AccountNumber.length() >= 4)
                {
                    accDetails.catCardLastFourDigits = acc.AccountNumber.substring(acc.AccountNumber.length() - 4);
                } else {
                    accDetails.catCardLastFourDigits = null;
                }
            accountsResponse.accounts.add(accDetails);
        }
        return new GC_MCF_API_Utility.ApiResponse(accountsResponse);
    }
    public static GC_MCF_API_Utility.ApiResponse handleGetCountry(RestRequest req) {
        TA_Country__c countryConfig = GC_Utility.getCountrySettings();
        if (countryConfig != null) {
            
            GC_CatCentral_CommonApiModels.GetCountriesResponse countryResponse = new GC_CatCentral_CommonApiModels.GetCountriesResponse();
            
            countryResponse.isCatCommercialAvailable = countryConfig.GC_CA_Enable_Cat_Card__c ? true : false;
            countryResponse.currencyCode = countryConfig.GP_Currency_Code__c;
            
            countryResponse.featureFlags = new GC_CatCentral_CommonApiModels.paymentFeatures();
            countryResponse.featureFlags.isRetailPayment = countryConfig.GC_Make_a_Payment_Enabled__c ? true : false;          
            countryResponse.featureFlags.isRetailPaymentOptions = countryConfig.GC_Enable_Contract_Wire_Instructions__c && countryConfig.GC_Enabled_Wire_Instruction_s__c == 'Make a Payment'? true : false; 
            countryResponse.featureFlags.isCatCommercialPayment = countryConfig.CatCard_Enable_MakeAPayment__c ? true : false;
            countryResponse.featureFlags.isCatCommercialPaymentOptions = countryConfig.CatCard_Enable_PaymentOptions__c ? true : false;
            countryResponse.featureFlags.isRetailOpenItems = countryConfig.GP_OpenItemDetails__c ? true : false;
            countryResponse.featureFlags.isRetailPayoff = countryConfig.GP_Buyout__c ? true : false;
            countryResponse.featureFlags.isRetailAmortization = countryConfig.GP_Amortization__c ? true : false;
            countryResponse.featureFlags.isRetailContractDocuments = countryConfig.Enable_Documents__c ? true : false;
            countryResponse.featureFlags.isTaxInfo = countryConfig.GP_TaxInformation__c ? true : false;

            

            User user = [SELECT Portal_Country__c, LanguageLocaleKey FROM User WHERE Id = :UserInfo.getUserId()];
            String countryLocale= user.Portal_Country__c + '_'+ user.LanguageLocaleKey;
            List<GC_LoginTiles__mdt> privacySettingsList = [SELECT privacypolicyurl__c, countryLocale__c 
                                                                FROM GC_LoginTiles__mdt 
                                                                    WHERE countryLocale__c =: countryLocale AND title__c= 'LT_URLONLY' 
                                                                            WITH USER_MODE
                                                                                ORDER BY sortOrder__c LIMIT 1];
            if (!privacySettingsList.isEmpty()) {
                GC_LoginTiles__mdt privacySettings = privacySettingsList[0];
                countryResponse.privacyNoticeUrl = privacySettings.privacypolicyurl__c;
            }
            countryResponse.termsHtml = '<h1>Terms & Conditions</h1>';

            countryResponse.officeAddress = new GC_CatCentral_CommonApiModels.officeAddress();
            countryResponse.officeAddress.streetAddress = countryConfig.GP_CorpAddress1__c;
            countryResponse.officeAddress.stateCode = countryConfig.GP_CorpAddress2__c;
            countryResponse.officeAddress.zipCode = countryConfig.GP_CorpAddress3__c;
            countryResponse.officeAddress.supportPhone = countryConfig.GP_SupportPhone__c;

            return new GC_MCF_API_Utility.ApiResponse(countryResponse);
        } else {
            GC_MCF_API_Utility.ApiResponse apiResponse = new GC_MCF_API_Utility.ApiResponse(
                GC_MCF_API_Constants.HTTP_404,
                GC_MCF_API_Constants.ERROR_SUB_CODE_404_001,
                GC_MCF_API_Constants.MSG_COUNTRY_CONFIG_NOT_FOUND
                );
            return apiResponse;
        }
    }

    /**
     * @description       : GET /users/termsAcceptance
     *                      Returns whether the current user has accepted MCF Terms & Conditions.
     *                      Response example:
     *                      {
     *                          "isTermsAccepted": true
     *                      }
     */
    public static GC_MCF_API_Utility.ApiResponse handleGetUserAcceptance(RestRequest req) {
        try {
            User user = [SELECT ContactId FROM User WHERE Id = :UserInfo.getUserId() WITH USER_MODE LIMIT 1];
            if (user == null){// || user.ContactId == null) {
                GC_MCF_API_Utility.ApiResponse apiResponse = new GC_MCF_API_Utility.ApiResponse(
                    GC_MCF_API_Constants.HTTP_401,
                    GC_MCF_API_Constants.ERROR_SUB_CODE_401_001,
                    GC_MCF_API_Constants.MSG_INVALID_ACCESS_TOKEN
                );
                return apiResponse;
            }
            Id contactId = user.ContactId;
            if (contactId == null) {
                contactId = [select Id from Contact where Id = '003O200000yKwpvIAC' limit 1].Id;
            }
            if (contactId == null) {
                GC_MCF_API_Utility.ApiResponse apiResponse = new GC_MCF_API_Utility.ApiResponse(
                    GC_MCF_API_Constants.HTTP_404,
                    GC_MCF_API_Constants.ERROR_SUB_CODE_404_001,
                    GC_MCF_API_Constants.MSG_RESOURCE_NOT_FOUND
                );
                return apiResponse;
            }

            // Read Terms & Conditions flag from Contact (GC_MCF_Terms_Conditions__c).
            Contact c;
            try {
                c = [
                    SELECT GC_MCF_Terms_Conditions__c
                    FROM Contact
                    WHERE Id = :contactId
                    WITH USER_MODE
                    LIMIT 1
                ];
            } catch (QueryException e) {
                GC_MCF_API_Utility.ApiResponse apiResponse = new GC_MCF_API_Utility.ApiResponse(
                    GC_MCF_API_Constants.HTTP_404,
                    GC_MCF_API_Constants.ERROR_SUB_CODE_404_001,
                    GC_MCF_API_Constants.MSG_RESOURCE_NOT_FOUND
                );
                return apiResponse;
            }

            GC_CatCentral_CommonApiModels.UserAcceptanceResponse resp = new GC_CatCentral_CommonApiModels.UserAcceptanceResponse();
            resp.isTermsAccepted = c.GC_MCF_Terms_Conditions__c;
            return new GC_MCF_API_Utility.ApiResponse(resp);
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'handleGetUserAcceptance: ' + e.getStackTraceString());
            GC_MCF_API_Utility.ApiResponse apiResponse = new GC_MCF_API_Utility.ApiResponse(
                GC_MCF_API_Constants.HTTP_500,
                GC_MCF_API_Constants.ERROR_SUB_CODE_500_001,
                GC_MCF_API_Constants.MSG_UNCAUGHT_ERROR
            );
            return apiResponse;
        }
    }

    /**
     * @description       : PATCH /users/termsAcceptance (Common API PATCH /contact)
     *                      Updates the Terms & Conditions acceptance flag on the current user's Contact.
     *                      Expected request body:
     *                      {
     *                          "isTermsAccepted": true
     *                      }
     *                      Response mirrors the GET payload.
     */
    public static GC_MCF_API_Utility.ApiResponse handleUpdateUserAcceptance(RestRequest req) {
        try {
            User user = [SELECT ContactId FROM User WHERE Id = :UserInfo.getUserId() WITH USER_MODE LIMIT 1];
            if (user == null){//} || user.ContactId == null) {
                GC_MCF_API_Utility.ApiResponse apiResponse = new GC_MCF_API_Utility.ApiResponse(
                    GC_MCF_API_Constants.HTTP_401,
                    GC_MCF_API_Constants.ERROR_SUB_CODE_401_001,
                    GC_MCF_API_Constants.MSG_INVALID_ACCESS_TOKEN
                );
                return apiResponse;
            }

            Id contactId = user.ContactId;
            if (contactId == null) {
                contactId = [select Id from Contact where Id = '003O200000yKwpvIAC' limit 1].Id;
            }
            if (contactId == null) {
                GC_MCF_API_Utility.ApiResponse apiResponse = new GC_MCF_API_Utility.ApiResponse(
                    GC_MCF_API_Constants.HTTP_404,
                    GC_MCF_API_Constants.ERROR_SUB_CODE_404_001,
                    GC_MCF_API_Constants.MSG_RESOURCE_NOT_FOUND
                );
                return apiResponse;
            }

            if (req == null || req.requestBody == null || String.isBlank(req.requestBody.toString())) {
                GC_MCF_API_Utility.ApiResponse apiResponse = new GC_MCF_API_Utility.ApiResponse(
                    GC_MCF_API_Constants.HTTP_400,
                    GC_MCF_API_Constants.ERROR_SUB_CODE_400_001,
                    GC_MCF_API_Constants.MSG_MISSING_REQUIRED_FIELDS
                );
                return apiResponse;
            }

            GC_CatCentral_CommonApiModels.UserAcceptanceRequest body;
            try {
                body = (GC_CatCentral_CommonApiModels.UserAcceptanceRequest)
                    JSON.deserialize(req.requestBody.toString(), GC_CatCentral_CommonApiModels.UserAcceptanceRequest.class);
            } catch (Exception e) {
                GC_MCF_API_Utility.ApiResponse apiResponse = new GC_MCF_API_Utility.ApiResponse(
                    GC_MCF_API_Constants.HTTP_400,
                    GC_MCF_API_Constants.ERROR_SUB_CODE_400_002,
                    GC_MCF_API_Constants.MSG_INVALID_FIELD_VALUE
                );
                return apiResponse;
            }

            if (body == null || body.isTermsAccepted == null) {
                GC_MCF_API_Utility.ApiResponse apiResponse = new GC_MCF_API_Utility.ApiResponse(
                    GC_MCF_API_Constants.HTTP_400,
                    GC_MCF_API_Constants.ERROR_SUB_CODE_400_001,
                    GC_MCF_API_Constants.MSG_MISSING_REQUIRED_FIELDS
                );
                return apiResponse;
            }

            Datetime timeStamp = System.now();
            Contact toUpdate = new Contact(
                Id = contactId,
                GC_MCF_Terms_Conditions__c = body.isTermsAccepted,
                GC_MCF_Terms_Conditions_Time__c = timeStamp
                );
            if (body.isTermsAccepted) {
                toUpdate.GC_Cat_Central_Connected__c = true;
                toUpdate.GC_Cat_Central_Connected_Time__c = timeStamp;
                
            }
            updateContact updater = new updateContact();
            updater.updateContact(toUpdate);
            GC_MCF_API_Utility.ApiResponse apiResponse = GC_MCF_API_Utility.buildNoContentResponse();
            return apiResponse;
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'handleUpdateUserAcceptance: ' + e.getStackTraceString());
            GC_MCF_API_Utility.ApiResponse apiResponse = new GC_MCF_API_Utility.ApiResponse(
                GC_MCF_API_Constants.HTTP_500,
                GC_MCF_API_Constants.ERROR_SUB_CODE_500_001,
                GC_MCF_API_Constants.MSG_UNCAUGHT_ERROR
            );
            return apiResponse;
        }
    }
    
    private without sharing class updateContact{
            private void updateContact(contact contactToUpdate){
                update contactToUpdate;
            } 
    }
}