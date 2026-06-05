public with sharing class GC_CVA_OffersController {  
    @AuraEnabled(cacheable=true)
    public static List<CVA_Quote_Catalog__c> getCvaOfferModel(String searchString){
        CVAOfferData cvaOffers = new CVAOfferData();
        return cvaOffers.getCvaModels(searchString);
    }
    @AuraEnabled(cacheable=true)
    public static List<CVA_Quote_Catalog__c> getCvaOffersFiltered(String model, String termMin, String termMax, String hoursMin, String hoursMax, String digitalServices, Boolean defaultOffering, String dealerId, String status, Boolean internalCvaOverride){
        CVAOfferData cvaOffers = new CVAOfferData();
        return cvaOffers.getFilteredOffers(model, termMin, termMax, hoursMin, hoursMax, digitalServices, defaultOffering, dealerId, status, internalCvaOverride);
    }
    //Removing this method from controller since we are not using it anywhere
    /*@AuraEnabled
    public static GC_CVA_BuydownCallout.BuydownResponse getNewStatusCVADiscount(String model,String dealerid,string modelstatus){
        //CVADiscountData cvaDiscounts = new CVADiscountData();
        //return cvaDiscounts.getDiscount(model,modelstatus);
        //US 28704
        GC_CVA_BuydownCallout.BuydownResponse response = new GC_CVA_BuydownCallout.BuydownResponse();
        response = GC_CVA_BuydownCallout.getPrograms(model,dealerid,modelstatus);
        System.debug(response);
        return response;
    }*/
    @AuraEnabled
    public static string getRecordToDelete(String id){
        try{
            Quote recordToDelete = [SELECT Id FROM Quote WHERE Id = :String.escapeSingleQuotes(id) WITH USER_MODE];
            Database.delete(recordToDelete, System.AccessLevel.SYSTEM_MODE);
        } catch(Exception e){
            System.debug(e.getMessage());
            System.debug(e.getLineNumber());
        }
        return id;
    }

    private without sharing class CVAOfferData {
        public List<CVA_Quote_Catalog__c> getCvaModels(String searchString){
            List<CVA_Quote_Catalog__c> cvaSearchResults = new List<CVA_Quote_Catalog__c> ();
            if(GC_CVA_Utilities.isCvaUser() || Test.isRunningTest()){
                String cvaOffersRecordType = GC_CVA_Utilities.getSetting('Record Type', 'CVA Quote Catalog Offers', null);
                if(searchString!=null){
                    searchString += '%';
                    try {
                        cvaSearchResults = [
                            SELECT Id, Name, Model__c, Description__c, Total_Price__c
                            FROM CVA_Quote_Catalog__c
                            WHERE Model__c LIKE :searchString
                            AND RecordType.DeveloperName = :cvaOffersRecordType WITH SECURITY_ENFORCED
                        ];
                    } catch(System.Exception e) { 
                            System.debug('ERROR: '+ e); 
                            throw e; 
                    }
                }
            }
            return cvaSearchResults;
        }

public List<CVA_Quote_Catalog__c> getFilteredOffers(String model, String termMin, String termMax, String hoursMin, String hoursMax, String digitalServices, Boolean defaultOffering, String dealerId, String status, Boolean internalCvaOverride){
        List<CVA_Quote_Catalog__c> cvaSearchResults = new List<CVA_Quote_Catalog__c>();
        
        if(GC_CVA_Utilities.isCvaUser() || Test.isRunningTest()) {
            System.debug('filters: ' + model + termMin + termMax + hoursMin + hoursMax + digitalServices + defaultOffering + dealerId + status);
            
            Decimal decTermMin = (termMin != null) ? Decimal.valueOf(termMin) : null;
            Decimal decTermMax = (termMax != null) ? Decimal.valueOf(termMax) : null;
            Decimal decHoursMin = (hoursMin != null) ? Decimal.valueOf(hoursMin) : null;
            Decimal decHoursMax = (hoursMax != null) ? Decimal.valueOf(hoursMax) : null;

            User currentUser = [SELECT Id, IsPortalEnabled, AccountId, Account.IsPartner FROM User WHERE Id = :UserInfo.getUserId() WITH SYSTEM_MODE];
            Boolean isDealer = currentUser.IsPortalEnabled && currentUser.AccountId != null && currentUser.Account.IsPartner;
            Boolean hasDealerProfile = false;
            
            Dealer_Preference_Profile__c dealerProfile;
            if(isDealer) {
                dealerProfile = this.getDealerProfile(currentUser.AccountId);
            } else if(dealerId != null) {
                dealerId = String.escapeSingleQuotes(dealerId);
                dealerProfile = this.getDealerProfile(dealerId);
            }
            
            hasDealerProfile = dealerProfile != null;
            String cvaOffersRecordType = GC_CVA_Utilities.getSetting('Record Type', 'CVA Quote Catalog Offers', null);
            Boolean runQuery = true;
            
            status = (status != null) ? status : '';
            if(status != 'New') {
                status = 'Not New';
            }

            Map<String, Object> bindVars = new Map<String, Object>{
                'modelVar' => model,
                'cvaOffersRecordTypeVar' => cvaOffersRecordType,
                'statusVar' => status,
                'decTermMinVar' => decTermMin,
                'decTermMaxVar' => decTermMax,
                'decHoursMinVar' => decHoursMin,
                'decHoursMaxVar' => decHoursMax,
                'digitalServicesVar' => digitalServices
            };

            String queryString = 
                'SELECT Id, Name, Model__c, Description__c, PM_Description__c, Total_Price__c, Term_in_Numbers__c, Hours_In_Numbers__c, Digital_Service__c, Machine_Status__c, Product_Group__c, Product_Category__c, Effective_Date__c, Expiration_Date__c, Default_Offer__c ' +
                'FROM CVA_Quote_Catalog__c ' +
                'WHERE Model__c = :modelVar ' +
                'AND RecordType.DeveloperName = :cvaOffersRecordTypeVar ' +
                'AND Effective_Date__c <= TODAY ' +
                'AND (Expiration_Date__c >= TODAY OR Expiration_Date__c = null)';

            if((!hasDealerProfile || (!dealerProfile.CVA_Participant__c && (isDealer || !internalCvaOverride)))) {
                runQuery = false;
            }
            if(model == null){
                runQuery = false;
            }

            if(hasDealerProfile) {
                if(dealerProfile.Machine_Status_New__c && status == 'New') {
                    queryString += ' AND Machine_Status__c = \'New\' ';
                } else if((dealerProfile.Machine_Status_Used__c || dealerProfile.Machine_Status_Rental_Conversion__c) && status == 'Not New') {
                    queryString += ' AND Machine_Status__c = \'Not New\' ';
                } else {
                    queryString += ' AND (NOT Machine_Status__c = \'Not New\') AND (NOT Machine_Status__c = \'New\') ';
                }

                if(!dealerProfile.BCP_Core__c) {
                    queryString += ' AND (NOT Product_Group__c = \'BCP Core\') ';
                }
                if(!dealerProfile.CCE__c) {
                    queryString += ' AND (NOT Product_Group__c = \'CCE\') ';
                }
                if(!dealerProfile.GCI__c) {
                    queryString += ' AND (NOT Product_Group__c = \'GCI\') ';
                }

                // Labor/TTM handling
                queryString += ' AND (';
                queryString += 'Product_Category__c LIKE \'%w/out labor\'';
                if(dealerProfile.With_Labor_And_TTM__c) {
                    queryString += ' OR PM_Description__c LIKE \'%TT&M%\' ';
                }
                if(dealerProfile.With_Labor_Offer__c) {
                    queryString += ' OR (Product_Category__c LIKE \'%w/labor\'';
                    if(!dealerProfile.With_Labor_And_TTM__c) {
                        queryString += ' AND (NOT PM_Description__c LIKE \'%&TT&M%\') ';
                    }
                    queryString += ')';
                }
                queryString += ')';
            } else {
                queryString += ' AND Machine_Status__c = :statusVar ';
            }

            if(defaultOffering != null && defaultOffering) {
                queryString += ' AND Default_Offer__c = TRUE';
            } else {
                if(decTermMin != null) queryString += ' AND Term_in_Numbers__c >= :decTermMinVar ';
                if(decTermMax != null) queryString += ' AND Term_in_Numbers__c <= :decTermMaxVar ';
                if(decHoursMin != null) queryString += ' AND Hours_In_Numbers__c >= :decHoursMinVar ';
                if(decHoursMax != null) queryString += ' AND Hours_In_Numbers__c <= :decHoursMaxVar ';
                if(String.isNotBlank(digitalServices)) queryString += ' AND Digital_Service__c = :digitalServicesVar';
            }

            if(runQuery){
                try {
                    System.debug('Final Query: ' + queryString);
                    System.debug('Final Map: ' + bindVars);
                    cvaSearchResults = (List<CVA_Quote_Catalog__c>) Database.queryWithBinds(queryString, bindVars, AccessLevel.SYSTEM_MODE);
                } catch(System.Exception e) {
                    System.debug('ERROR: ' + e);
                    throw e;
                }
            }
        }

        return cvaSearchResults;
    }
        @TestVisible
        private Dealer_Preference_Profile__c getDealerProfile(String dealerId){
            Dealer_Preference_Profile__c dealerProfile;
            try {
                dealerProfile = [
                    SELECT CVA_Participant__c, Machine_Status_New__c, Machine_Status_Used__c, Machine_Status_Rental_Conversion__c, 
                    BCP_Core__c, CCE__c, GCI__c, With_Labor_Offer__c, With_Labor_And_TTM__c 
                    FROM Dealer_Preference_Profile__c WHERE Dealer__c = :dealerId WITH SYSTEM_MODE LIMIT 1
                ];
            } catch(System.Exception e){
                try {
                    String dealerCode = [
                        SELECT Id, Dealer_Code_del__c FROM Account WHERE Id = :dealerId
                    ].Dealer_Code_del__c;
                    if(dealerCode!=null){
                        if(dealerCode.startsWith('00') && dealerCode.length()>=6){
                            dealerCode = dealerCode.substring(2, 6); // strip the leadig '00' and grab the next 4 characters
                        }
                        dealerProfile = this.getDealerProfileByDealerCode(new Set<String>{dealerCode});
                        if(dealerProfile==null){
                            Map<String, Set<String>> dealerCodeMap = GC_CVA_DealerCodeGroupController.getDealerCodeMap();
                            Set<String> codes = dealerCodeMap.get(dealerCode);
                            if(codes!=null && codes.size()>1){
                                dealerProfile = this.getDealerProfileByDealerCode(codes);
                            }
                        }
                    }
                } catch(System.Exception e2){
                    // no dealer preference record to return
                }
            }
            return dealerProfile;
        }
        private Dealer_Preference_Profile__c getDealerProfileByDealerCode(Set<String> dealerCodes){
            Dealer_Preference_Profile__c dealerProfile;
            try {
                dealerProfile = [
                    SELECT CVA_Participant__c, Machine_Status_New__c, Machine_Status_Used__c, Machine_Status_Rental_Conversion__c, 
                    BCP_Core__c, CCE__c, GCI__c, With_Labor_Offer__c, With_Labor_And_TTM__c 
                    FROM Dealer_Preference_Profile__c WHERE Dealer__r.Dealer_Code_del__c IN :dealerCodes WITH SYSTEM_MODE LIMIT 1
                ];
            } catch(System.Exception e2){
                // no dealer preference record to return
            }
            return dealerProfile;
        }
    }
    /*
    private without sharing class CVADiscountData {
        public List<CVA_Quote_Catalog__c> getDiscount(String model,string modelstatus){
            List<CVA_Quote_Catalog__c> cvaDiscountResults = new List<CVA_Quote_Catalog__c>();
            if(GC_CVA_Utilities.isCvaUser() || Test.isRunningTest()){
                String cvaDiscountsRecordType = GC_CVA_Utilities.getSetting('Record Type', 'CVA Quote Catalog Discounts', null);
                if(model!=null && modelstatus!=null){
                    string searchmodel = model;
                    string status = modelstatus; 
                    try {
                        if(status=='New')
                    {
                        cvaDiscountResults = [
                                    SELECT downloaded__C, Program_Code__C , Machine_Status__c, Model__C, Discount_Amount__c 
                                    FROM CVA_Quote_Catalog__c 
                                    WHERE RecordType.DeveloperName = :cvaDiscountsRecordType  AND Model__C LIKE:searchmodel AND Effective_Date__c <= TODAY AND Expiration_Date__c >=TODAY AND Machine_Status__c='New'
                                ];
                    }
                        else
                    {
                        cvaDiscountResults = [
                                    SELECT downloaded__C, Program_Code__C ,Machine_Status__c, Discount_Amount__c 
                                    FROM CVA_Quote_Catalog__c 
                                    WHERE RecordType.DeveloperName = :cvaDiscountsRecordType AND Model__C Like:searchmodel AND Effective_Date__c <= TODAY AND Expiration_Date__c >=TODAY AND Machine_Status__c='Not New'
                                ];
                    }
                
                    } catch(System.Exception e) { 
                        System.debug('ERROR: '+ e); 
                        throw e; 
                    }
                }
            }
            return cvaDiscountResults;
         }
    }
    */
    /*Method Name: searchSerialNoForModelNumber
    //Method Return Type: String
    //Created By: Anupam Shrivastava
    //Description: This method will return Model Number upon Serial Number search*/
    @AuraEnabled
    public static String searchSerialNoForModelNumber(String searchString) {
        return GC_CVA_StagingCostDetails.searchSerialNo(searchString);
    }
}