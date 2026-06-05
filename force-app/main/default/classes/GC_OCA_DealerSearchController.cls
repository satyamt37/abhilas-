public with sharing class GC_OCA_DealerSearchController {
    @AuraEnabled
    public static String searchDealer(String token){//String searchTerm) {
        
		//System.debug('Token Search dealer~~~ '+token);
        String decryptedString = MCF_EncryptionUtility.decryptAndValidateToken(token);
        Map<String, Object> payloadMap;
        payloadMap = (Map<String, Object>) JSON.deserializeUntyped(decryptedString);
        
        
        // Extract and cast the values
        String searchTerm = (String) payloadMap.get('searchTerm');
        
        
        
        
        
        
            OCA_DealerLocatorAPI.Response returnResponse = new OCA_DealerLocatorAPI.Response();
           // system.debug('searchTerm=='+searchTerm);
        // system.debug('strCountryCode=='+strCountryCode);
        if (searchTerm != null && !searchTerm.equals('')) {
            
            if(searchTerm.isAlphaSpace()){
                
                String strCountryCode = GC_Utility.currentUser.Portal_Country__c;
               
                    String reqPayLoad = JSON.serialize( new Map<String, Object>{
                    'SearchText' => searchTerm,
                        'countryCode' => strCountryCode
                        });
                Blob reqPayLoadBinaryData = Blob.valueOf(reqPayLoad);
                
                //Step - 1 Encode Data
                String reqPayLoadEncodedData = EncodingUtil.base64Encode(reqPayLoadBinaryData);
                
                
                //Step - 2: Encrypt the encoded data	
                String reqPayLoadEncryptedString = MCF_EncryptionUtility.getsignedEncryption(reqPayLoadEncodedData);
                
                
                List<Account> accountList = GC_OnlineCreditAppController.dealerSearch(reqPayLoadEncryptedString);//searchTerm, strCountryCode);
                //System.debug('accountList: ' + accountList);
                List<OCA_DealerLocatorAPI.responseDealer> respDealerTemp = new List<OCA_DealerLocatorAPI.responseDealer>();
                
                for(Account acc: accountList){
                    OCA_DealerLocatorAPI.responseDealer dealer = new OCA_DealerLocatorAPI.responseDealer();
                    dealer.dealerName = acc.Name;
                    dealer.siteAddress = acc.BillingStreet;
                    dealer.siteCity = acc.BillingCity;
                    dealer.siteState = acc.BillingState;
                    dealer.countryCode = acc.Country__c;
                    dealer.sitePostal = acc.BillingPostalCode;
                    //dealer.parentDealerCode = dealerMap.get(distanceKeyList[i]).parentDealerCode;
                    //dealer.dealerCode = dealerMap.get(distanceKeyList[i]).dealerCode;
                    //dealer.unit = setting[0].Distance_Unit__c;
                    //dealer.distance = string.valueof(distance.setscale(2));
                    dealer.phone = acc.Phone;
                    dealer.id = acc.id;
                    dealer.enrolledPilot = acc.Enrolled_in_Pilot_Program__c;
                    respDealerTemp.add(dealer);
                }
                returnResponse.dealers = respDealerTemp;
                //System.debug('returnResponse: ' + returnResponse);                               
            }
            else{
                
                returnResponse = OCA_DealerLocatorAPI.getDealerData(searchTerm);
                List<OCA_DealerLocatorAPI.responseDealer> respDealerTemp = new List<OCA_DealerLocatorAPI.responseDealer>();
                
                String country = GC_Utility.currentUser.Portal_Country__c+ '%';
                //system.debug('dealer Portal_Country__c = ' + country);
                list<string> dealerCodes = new list<string>();
                //list<string> ParentDealerCodes = new list<string>();
               // if(returnResponse != null){
                if (returnResponse != null && returnResponse.dealers != null){
                    for (OCA_DealerLocatorAPI.responseDealer d: returnResponse.dealers){
                        string dealerCode = d.dealerCode;
                        string parentDealerCode = d.parentDealerCode;
                        if (dealerCode != null) dealerCodes.add(dealerCode);
                        if (parentDealerCode != null) dealerCodes.add(parentDealerCode);
                    }
                }
                //}
                //system.debug('dealer codes = ' + dealerCodes);
                //dealerCode = response.dealerCode;
                //string parentDealerCode = response.parentDealerCode;
                string query = '';
                list<Account> accounts = new list<Account>();

                if (country == 'GB%'){
                    country = 'UK%';
                }
                if (dealerCodes.size()>0){
                    query = 'SELECT Id, Name, Dealer_Code_del__c, Dealer_Main_Phone__c, Dealer_Email__c,Dealer_Code_Short__c, Supplier_Number__c, BillingStreet, BillingCity, BillingState, BillingCountry, Billing_Country_OCA__c, BillingPostalCode,Enrolled_in_Pilot_Program__c';
                    query = query + ' FROM Account WHERE Dealer_Code_del__c IN: dealerCodes';
                    query = query + ' AND Enabled_for_OCA__c = TRUE AND Supplier_Number__c != null';
                    query = query + ' AND SOURCE__c LIKE :country'; //10-29-2024 Account search results are displayed for dealer search hence user mode cannot be added here. 
                    //system.debug('dealer query = ' + query);
                   // accounts = Database.query(query);
                    accounts = GC_OCA_ApplicantInformation_SytemContext.executeDealerQuery(query, dealerCodes, country);
                   // system.debug('dealer accounts = ' + accounts);
                }    
                
                map<string, Account> dealerMap = new map<String, Account>();
                for (Account a: accounts){
                    dealerMap.put(a.Dealer_Code_del__c, a);
                }

                // Return all API dealer rows, and resolve each row to SF account by
                // dealerCode first and parentDealerCode as fallback.
                if (returnResponse != null && returnResponse.dealers != null){
                    for (OCA_DealerLocatorAPI.responseDealer d: returnResponse.dealers){
                        Account acct = null;
                        if (dealerMap.get(d.dealerCode) != null){
                            acct = dealerMap.get(d.dealerCode);
                        } else if (dealerMap.get(d.parentDealerCode) != null){
                            acct = dealerMap.get(d.parentDealerCode);
                        }

                        OCA_DealerLocatorAPI.responseDealer dealer = new OCA_DealerLocatorAPI.responseDealer();
                        dealer.dealerName = d.dealerName;
                        dealer.dealerCode = d.dealerCode;
                        dealer.parentDealerCode = d.parentDealerCode;
                        dealer.siteAddress = d.siteAddress;
                        dealer.siteCity = d.siteCity;
                        dealer.siteState = d.siteState;
                        dealer.countryCode = d.countryCode;
                        dealer.sitePostal = d.sitePostal;
                        dealer.unit = d.unit;
                        dealer.distance = d.distance;
                        dealer.phone = d.phone;

                        if (acct != null && acct.Id != null){
                            dealer.id = acct.id;
                            dealer.enrolledPilot = acct.Enrolled_in_Pilot_Program__c;
                        } else {
                            dealer.id = d.id;
                            dealer.enrolledPilot = d.enrolledPilot;
                        }
                        respDealerTemp.add(dealer);
                    }
                }

                returnResponse.dealers = respDealerTemp;
            }
            
        } else {
            System.debug('Search term is empty or null.');
        }
        sanitizeDealerIds(returnResponse);
        String strResponse = JSON.serialize(returnResponse);
        return strResponse; 
        
    }

    private static void sanitizeDealerIds(OCA_DealerLocatorAPI.Response responseObj){
        if (responseObj == null || responseObj.dealers == null){
            return;
        }
        for (OCA_DealerLocatorAPI.responseDealer dealer : responseObj.dealers){
            if (dealer == null || !isValidAccountId(dealer.id)){
                if (dealer != null){
                    dealer.id = null;
                }
            }
        }
    }

    private static Boolean isValidAccountId(String candidateId){
        if (String.isBlank(candidateId)){
            return false;
        }
        String normalizedId = candidateId.trim();
        if (!(normalizedId.length() == 15 || normalizedId.length() == 18)){
            return false;
        }
        if (!normalizedId.startsWith('001')){
            return false;
        }
        if (!Pattern.matches('^[a-zA-Z0-9]+$', normalizedId)){
            return false;
        }
        try {
            Id.valueOf(normalizedId);
            return true;
        } catch (Exception e){
            return false;
        }
    }
    
       
}