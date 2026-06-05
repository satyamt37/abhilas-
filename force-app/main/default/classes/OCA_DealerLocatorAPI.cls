/*Author: Santhosh Saravanan
Extension controller for Dealer Zip Code API
*/

public with sharing class OCA_DealerLocatorAPI {
    public static string CountryCodeVal{ get; set;}
    public String DealerCountryCode {get;set;}   
    public String DealerStreet {get;set;}
    public String DealerCity {get;set;}
    public String DealerState {get;set;}
    public String DealerPostal {get;set;}
    public class responseDealer {
        public String dealerName; //Capture the dealer name from the webservice line 102
        public string parentDealerCode; //capture the parent dealer code.,the webservice returns the parentdealercode 184
        public string dealerCode; //capture the dealer code line., the webservice returns the dealercode 253
        public String countryCode;
        public String siteAddress;
        public String siteCity;
        public String siteState;
        public String sitePostal;
        public String phone;
        public String distance;
        public String unit;
        public String id;
        public Boolean enrolledPilot;
    }
    public class Response {
        public list <responseDealer> dealers; //success/failure of the call
        public String message; //success/failure of the call
        
    }
    public String countryCode {get;set;}
    public String siteAddress {get;set;}
    public String siteCity {get;set;}
    public String siteState {get;set;}
    public String sitePostal {get;set;}
    public static String zipcode {get;set;}
    
    private static String getDealerLocator(string zipcode, String CountryCodeVal){
        list<GC_Credit_App_Setting__mdt> setting = [SELECT Id, Maximum_Dealers__c, Distance_Unit__c FROM GC_Credit_App_Setting__mdt
                                                        WHERE Country_Code__c = :GC_Utility.currentUser.Portal_Country__c and default__c = true WITH USER_MODE
                                                        LIMIT 1];
        string unit = 'km';
        if (setting.size()> 0 && setting[0].Distance_Unit__c == 'Miles'){
            unit = 'mi';
        }   
        
        Http http = new Http();
        HttpRequest req = new HttpRequest();

        String Szipcode = zipcode.replaceAll('\\s+', '');
        String addUri = GP_Properties__c.getInstance('GC_OCA_DL_URI').long_value__c;
        String namedCred = 'callout:DealerLocator';
        String endpoint = namedCred + addUri;
        req.setEndpoint(endpoint);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        req.setHeader('X-Cat-API-Tracking-Id', '33aa372a-a4e4-11ea-bb37-0242ac130002');

        // Build v4 search request body
        JSONGenerator gen = JSON.createGenerator(false);
        gen.writeStartObject();
        // filter (singular object) containing filters (array)
        gen.writeFieldName('filter');
        gen.writeStartObject();
        gen.writeFieldName('filters');
        gen.writeStartArray();
        // brandId filter (required)
        gen.writeStartObject();
        gen.writeStringField('type', 'integerEquals');
        gen.writeStringField('propertyName', 'brandId');
        gen.writeFieldName('values');
        gen.writeStartArray();
        gen.writeNumber(1);
        gen.writeEndArray();
        gen.writeEndObject();
        // address filter (zip code search)
        gen.writeStartObject();
        gen.writeStringField('type', 'stringEquals');
        gen.writeStringField('propertyName', 'address');
        gen.writeFieldName('values');
        gen.writeStartArray();
        gen.writeString(Szipcode);
        gen.writeEndArray();
        gen.writeEndObject();
        gen.writeEndArray();
        gen.writeEndObject();
        gen.writeNumberField('searchDistance', 500);
        gen.writeStringField('distanceUnit', unit);
        gen.writeFieldName('responseAttributes');
        gen.writeStartArray();
        gen.writeString('dealerLocationId');
        gen.writeString('territoryName');
        gen.writeString('address');
        gen.writeString('geometry');
        gen.writeString('distance');
        gen.writeString('dealerCode');
        gen.writeString('parentDealerCode');
        gen.writeEndArray();
        gen.writeEndObject();

        String requestBody = gen.getAsString();
        req.setBody(requestBody);

        system.debug('=== DEALER LOCATOR API v4 DEBUG START ===');
        system.debug('Endpoint: ' + endpoint);
        system.debug('Zipcode (raw): ' + zipcode);
        system.debug('Zipcode (cleaned): ' + Szipcode);
        system.debug('Country Code: ' + CountryCodeVal);
        system.debug('Distance Unit: ' + unit);
        system.debug('Request Body: ' + requestBody);

        HTTPResponse res = http.send(req);

        system.debug('HTTP Status Code: ' + res.getStatusCode());
        system.debug('HTTP Status: ' + res.getStatus());
        system.debug('Response Body (first 3000 chars): ' + (res.getBody() != null ? res.getBody().left(3000) : 'NULL'));
        system.debug('=== DEALER LOCATOR API v4 DEBUG END ===');
        return res.getBody();
    }
    @AuraEnabled    
    public static Response getDealerData(string zipcode) {
        System.debug('***received zipcode: '+ zipcode);
        Response resp = new Response();
        resp.dealers = new list<responseDealer>();
        String dealerCodeblob;
        String parentDealerCodeblob;
        String CountryCodeVal;		
        String DealerCountryCode;
        String DealerStreet;
        String DealerCity;
        String DealerState;
        String DealerPostal;
        System.debug('CountryCodeVal@@'+CountryCodeVal);
        
        //added on 07/02 by Chetts1 to revert back country settings
          if(CountryCodeVal == null){
              String countryCode = 'AU';
              User usercountry = [select Portal_Country__c from User where id = : UserInfo.getUserId()];
              System.debug('usercountry.Portal_Country__c:' + usercountry);
              if (usercountry.Portal_Country__c != null) {
                  countryCode = usercountry.Portal_Country__c;
              }
             CountryCodeVal = countryCode;
            System.debug('CountryCodeVal--->' + CountryCodeVal);
             
          }
        //String countrycode;
        //System.debug('countrycode--->' + countrycode);
        list<GC_Credit_App_Setting__mdt> setting = [SELECT Id, Maximum_Dealers__c, Distance_Unit__c FROM GC_Credit_App_Setting__mdt
                                                        WHERE Country_Code__c = :GC_Utility.currentUser.Portal_Country__c and default__c = true
                                                        WITH USER_MODE
                                                        LIMIT 1];
        
        String res = getDealerLocator(zipcode,CountryCodeVal);
        String jsonStr;
        try {
            if (res != null) {
                jsonStr = res;
                system.debug('jsonStr =' + jsonStr);
                
                JSONParser parser = JSON.createParser(jsonStr);
                
                String dealerName;
               /* 
                while (parser.nextToken() != null) {
                    if ((parser.getCurrentToken() == JSONToken.FIELD_NAME) &&
                        (parser.getText() == 'dealerName')) {
                            // Get the value.
                            parser.nextToken();
                            dealerName = parser.getText();
                        }
                    
                    if ((parser.getCurrentToken() == JSONToken.FIELD_NAME) &&
                        (parser.getText() == 'dealerCode')) {
                            // Get the value.
                            parser.nextToken();
                            dealerCodeblob = parser.getText();
                        }
                    if ((parser.getCurrentToken() == JSONToken.FIELD_NAME) &&
                        (parser.getText() == 'parentDealerCode')) {
                            // Get the value.
                            parser.nextToken();
                            parentDealerCodeblob = parser.getText();
                        }
                }
                
                resp.dealerName = dealerName;
                system.debug('dealerName=' + dealerName);
                system.debug('dealerCode=' + dealerCodeblob);
                system.debug('parentDealerCode=' + parentDealerCodeblob); */
                
                // Chetts1 Changes ALM 2557 — Updated for v4 API response format
                List<dealerInformationWrapper> dealerWrapper = parseV4Response(jsonStr);
                system.debug('=== DESERIALIZATION RESULTS ===');
                system.debug('Total dealers returned from API: ' + dealerWrapper.size());
                for(Integer idx = 0; idx < dealerWrapper.size(); idx++){
                    system.debug('Dealer[' + idx + ']: name=' + dealerWrapper[idx].dealerName 
                        + ', code=' + dealerWrapper[idx].dealerCode 
                        + ', countryCode=' + dealerWrapper[idx].countryCode 
                        + ', distance=' + dealerWrapper[idx].distance);
                }
                    Map<Decimal,dealerInformationWrapper> dealerMap = new Map<Decimal,dealerInformationWrapper>();
                    Set<String> seenAddresses = new Set<String>();
                	for(dealerInformationWrapper dealerwrap : dealerWrapper){
                        System.debug('******dealerwrap.countryCode:' +dealerwrap.countryCode);
                        if(dealerwrap.countryCode == CountryCodeVal){
                            // Deduplicate by address to avoid showing same physical location twice
                            String addrKey = (dealerwrap.siteAddress != null ? dealerwrap.siteAddress : '') + '|' 
                                + (dealerwrap.siteCity != null ? dealerwrap.siteCity : '') + '|' 
                                + (dealerwrap.sitePostal != null ? dealerwrap.sitePostal : '');
                            if (seenAddresses.contains(addrKey)) {
                                continue;
                            }
                            seenAddresses.add(addrKey);
                            Decimal dist = Decimal.valueOf(dealerwrap.distance);
                            while(dealerMap.containsKey(dist)){
                                dist = dist + 0.0001;
                            }
                        	dealerMap.put(dist, dealerwrap);
                        }//end if
                    }//end for
                    System.debug('Dealers after country filter (CountryCodeVal=' + CountryCodeVal + '): ' + dealerMap.size());
                    System.debug('***Final dealerMap Result:'+dealerMap);

                    if (dealerMap.isEmpty()) {
                        System.debug('No dealers matched country filter. CountryCodeVal=' + CountryCodeVal);
                        resp.message = 'No dealers found for the given postal code and country.';
                        return resp;
                    }

                    List<Decimal> distanceKeyList = new List<Decimal>();
                    distanceKeyList.addAll(dealerMap.keySet());
                    distanceKeyList.sort();
                    system.debug('distance key size = ' + distanceKeyList);
                    Decimal shortestDistance = distanceKeyList[0];
                    
                    Decimal numOfDealer = 5;
                    if (setting.size() > 0 && setting[0].Maximum_Dealers__c != null){
                        numOfDealer = setting[0].Maximum_Dealers__c;
                    }
                    list<responseDealer> dealerList = new list<responseDealer>();
                    Integer maxDealers = (Integer)Math.min(numOfDealer, distanceKeyList.size());
                    for (Integer i = 0; i < maxDealers; i++){
                        responseDealer dealer = new responseDealer();
                        dealer.dealerName = dealerMap.get(distanceKeyList[i]).dealerName;
                        dealer.siteAddress = dealerMap.get(distanceKeyList[i]).siteAddress;
                        dealer.siteCity = dealerMap.get(distanceKeyList[i]).siteCity;
                        dealer.siteState = dealerMap.get(distanceKeyList[i]).siteState;
                        dealer.countryCode = dealerMap.get(distanceKeyList[i]).countryCode;
                        dealer.sitePostal = dealerMap.get(distanceKeyList[i]).sitePostal;
                        dealer.parentDealerCode = dealerMap.get(distanceKeyList[i]).parentDealerCode;
                        dealer.dealerCode = dealerMap.get(distanceKeyList[i]).dealerCode;
                        dealer.id = dealerMap.get(distanceKeyList[i]).dealerLocationId;
                        //system.debug('~~~~: Distance key list '+dealerMap.get(distanceKeyList[i]));'
                        if (dealerMap.get(distanceKeyList[i]).stores != null && dealerMap.get(distanceKeyList[i]).stores.size()>0 && dealerMap.get(distanceKeyList[i]).stores[0].phoneNumbers != null && dealerMap.get(distanceKeyList[i]).stores[0].phoneNumbers.size()>0){
                            for (phoneNumberWrapper phw: dealerMap.get(distanceKeyList[i]).stores[0].phoneNumbers){
                                if (phw.phoneNumberTypeId == 2){
                                    dealer.phone = phw.phoneNumber;
                                }
                            }
                        }else{
                            dealer.phone = dealerMap.get(distanceKeyList[i]).locationPhone;
                        }
                            
                        
                        decimal distance = distanceKeyList[i];
                        dealer.unit = (setting.size() > 0 && setting[0].Distance_Unit__c != null) ? setting[0].Distance_Unit__c : 'Kilometers';
                        String unitAbbr = (dealer.unit == 'Miles') ? 'mi' : 'km';
                        dealer.distance = string.valueof(distance.setscale(1)) + ' ' + unitAbbr;
                        system.debug('site address = ' + dealer.siteAddress);
                        dealerList.add(dealer);
                    }
                    resp.dealers = dealerList;
                    if (resp.dealers.size()>0){
                        resp.message = 'SUCCESS';
                    }
                    //set result variables
                    /*dealerName = dealerMap.get(shortestDistance).dealerName;
                    dealerCodeblob = dealerMap.get(shortestDistance).dealerCode;
                    parentDealerCodeblob = dealerMap.get(shortestDistance).parentDealerCode;
                    DealerStreet =  dealerMap.get(shortestDistance).siteAddress;
                    DealerCity = dealerMap.get(shortestDistance).siteCity;
                    DealerState =  dealerMap.get(shortestDistance).siteState;
                    DealerCountryCode =  dealerMap.get(shortestDistance).countryCode;
                    DealerPostal =  dealerMap.get(shortestDistance).sitePostal;
                    resp.siteAddress = DealerStreet;
                    resp.siteCity = DealerCity;
                    resp.siteState = DealerState;
                    resp.countryCode = DealerCountryCode;
                    resp.sitePostal = DealerPostal;
                    resp.parentDealerCode = parentDealerCodeblob;
                    resp.dealerCode = dealerCodeblob;
                    resp.message = 'SUCCESS';
                    System.debug('****dealerName: '+ dealerName);
                    System.debug('****dealerCodeblob: '+ dealerCodeblob);
                    System.debug('****parentDealerCodeblob: '+ parentDealerCodeblob);
                    System.debug('****DealerStreet: '+ DealerStreet);*/
                   
                //end of Chetts1 changes ALM 2557
            }
        }
        catch(Exception e){
            System.debug('=== DEALER LOCATOR PARSE ERROR ===');
            System.debug('Exception Type: ' + e.getTypeName());
            System.debug('Exception Message: ' + e.getMessage());
            System.debug('Stack Trace: ' + e.getStackTraceString());
            System.debug('Raw API Response (first 3000 chars): ' + (res != null ? res.left(3000) : 'NULL'));
            System.debug('=== END PARSE ERROR ===');
        }
        return resp;
        /*
        //this webservice decodes the parent dealer code and provides decrypted code
        HttpRequest req1 = new HttpRequest();
        
        system.debug('parentDealerCode=' + parentDealerCodeblob);
        
        String dealercodeapi = 'callout:GISDataPower_FPDMiddleware_OEBS' + GP_Properties__c.getInstance('EIS_Decrypt').long_value__c;
        req1.setEndpoint(dealercodeapi);
        system.debug('URL End=' + dealercodeapi);
        req1.setMethod('POST');
        req1.setHeader('Content-Type', 'application/assets-v1+json');
        req1.setHeader('Accept', 'application/json');
        
        system.debug('parentDealerCode=' + parentDealerCodeblob);
        
        jsonWrapper wrap = new jsonWrapper();
        
        wrap.encryptedString = parentDealerCodeblob;
        wrap.encryptionMethod = 'DealerLocation';
        
        String jsonBody1 = json.serialize(wrap);
        System.debug('jsonBody1 : ' + jsonBody1);
        
        req1.setBody(jsonBody1);
        
        Http http1 = new Http();
        HTTPResponse res1;
        
        String jsonStr1;
        
        res1 = http1.send(req1);
        system.debug('res1 =' + res1);
        system.debug('res1.getBody()=' + res1.getBody());
        
        try {
            if (res1 != null) {
                
                system.debug('******res1.getBody()=' + res1.getBody());
                jsonStr1 = res1.getBody();
                system.debug('******jsonStr1 =' + jsonStr1);
                
                JSONParser parser1 = JSON.createParser(jsonStr1);
                
                String encryptedString;
                String ParentdecryptedString;
                String Status;
                
                while (parser1.nextToken() != null) {
                    if ((parser1.getCurrentToken() == JSONToken.FIELD_NAME) &&
                        (parser1.getText() == 'encryptedString')) {
                            parser1.nextToken();
                            encryptedString = parser1.getText();
                            system.debug('encryptedString=' + encryptedString);
                        }
                    
                    if ((parser1.getCurrentToken() == JSONToken.FIELD_NAME) &&
                        (parser1.getText() == 'decryptedString')) {
                            parser1.nextToken();
                            ParentdecryptedString = parser1.getText();
                            system.debug('ParentdecryptedString =' + ParentdecryptedString);
                        }
                    
                    if ((parser1.getCurrentToken() == JSONToken.FIELD_NAME) &&
                        (parser1.getText() == 'status')) {
                            parser1.nextToken();
                            status = parser1.getText();
                            system.debug('status=' + status);
                        }
                }
                
                resp.message = status;
                
                if (status == 'SUCCESS') {
                    resp.parentDealerCode = ParentdecryptedString;
                }
                else {
                    resp.message = status;
                }
                resp.siteAddress = DealerStreet;
                resp.siteCity = DealerCity;
                resp.siteState = DealerState;
                resp.countryCode = DealerCountryCode;
                resp.sitePostal = DealerPostal;
            }
        }
        catch(Exception e){
            System.debug(e.getMessage());
            System.debug(e.getStackTraceString());
        }
        
        //this webservice decodes the dealer code and provides decrypted code
        
        HttpRequest req2 = new HttpRequest();
        system.debug('dealerCode=' + dealerCodeblob);
        String dealercodeapi1 = 'callout:GISDataPower_FPDMiddleware_OEBS' + GP_Properties__c.getInstance('EIS_Decrypt').long_value__c;
        req2.setEndpoint(dealercodeapi1);
        system.debug('URL End=' + dealercodeapi1);
        req2.setMethod('POST');
        
        req2.setHeader('Content-Type', 'application/assets-v1+json');
        req2.setHeader('Accept', 'application/json');
        system.debug('dealerCode=' + dealerCodeblob);
        jsonWrapper wrap1 = new jsonWrapper();
        
        wrap1.encryptedString = dealerCodeblob;
        wrap1.encryptionMethod = 'DealerLocation';
        
        String jsonbody2 = json.serialize(wrap1);
        System.debug('jsonbody2 : ' + jsonbody2);
        
        req.setBody(jsonbody2);
        
        Http http2 = new Http();
        HTTPResponse res2;
        
        String jsonstr2;
        
        res2 = http2.send(req1);
        system.debug('res2 =' + res2);
        system.debug('res2.getBody()=' + res2.getBody());
        
        try {
            if (res2 != null) {
                system.debug('******res2.getBody()=' + res2.getBody());
                jsonstr2 = res2.getBody();
                system.debug('******jsonstr2 =' + jsonstr2);
                
                JSONParser parser2 = JSON.createParser(jsonstr2);
                
                String encryptedString;
                String dealerdecryptedString;
                String Status;
                
                while (parser2.nextToken() != null) {
                    if ((parser2.getCurrentToken() == JSONToken.FIELD_NAME) &&
                        (parser2.getText() == 'encryptedString')) {
                            parser2.nextToken();
                            encryptedString = parser2.getText();
                            system.debug('encryptedString=' + encryptedString);
                        }
                    
                    if ((parser2.getCurrentToken() == JSONToken.FIELD_NAME) &&
                        (parser2.getText() == 'decryptedString')) {
                            parser2.nextToken();
                            dealerdecryptedString = parser2.getText();
                            system.debug('dealerdecryptedString =' + dealerdecryptedString);
                        }
                    
                    if ((parser2.getCurrentToken() == JSONToken.FIELD_NAME) &&
                        (parser2.getText() == 'status')) {
                            parser2.nextToken();
                            status = parser2.getText();
                            system.debug('status=' + status);
                        }
                }
                
                resp.message = status;
                
                if (status == 'SUCCESS') {
                    resp.dealerCode = dealerdecryptedString;
                }
                else {
                    resp.message = status;
                }
                resp.siteAddress = DealerStreet;
                resp.siteCity = DealerCity;
                resp.siteState = DealerState;
                resp.countryCode = DealerCountryCode;
                resp.sitePostal = DealerPostal;
            }
        }
        catch(Exception e){
            System.debug(e.getMessage());
            System.debug(e.getStackTraceString());
        }
        
        return resp;*/
        
    }

    // Parse v4 API response into existing dealerInformationWrapper format
    private static List<dealerInformationWrapper> parseV4Response(String jsonStr) {
        List<dealerInformationWrapper> dealerList = new List<dealerInformationWrapper>();
        Map<String, Object> v4Response = (Map<String, Object>)JSON.deserializeUntyped(jsonStr);
        List<Object> locations = (List<Object>)v4Response.get('locations');
        if (locations == null) return dealerList;

        Integer idx = 0;
        for (Object loc : locations) {
            Map<String, Object> locMap = (Map<String, Object>)loc;
            dealerInformationWrapper diw = new dealerInformationWrapper();

            Map<String, Object> addr = (Map<String, Object>)locMap.get('address');
            if (addr != null) {
                diw.countryCode = (String)addr.get('countryCode');
                diw.siteAddress = (String)addr.get('streetAddress1');
                diw.siteCity = (String)addr.get('city');
                diw.siteState = (String)addr.get('state');
                diw.sitePostal = (String)addr.get('postalCode');
            }

            diw.dealerName = locMap.get('dealerName') != null
                ? (String)locMap.get('dealerName')
                : (String)locMap.get('territoryName');
            if (diw.dealerName != null) {
                diw.dealerName = diw.dealerName.replaceAll('\\s*\\([^)]*\\)\\s*$', '').trim();
            }
            diw.dealerCode = (String)locMap.get('locationDealerCode');
            if (diw.dealerCode == null) {
                diw.dealerCode = (String)locMap.get('dealerCode');
            }
            diw.parentDealerCode = (String)locMap.get('territoryDealerCode');
            if (diw.parentDealerCode == null) {
                diw.parentDealerCode = (String)locMap.get('parentDealerCode');
            }
            diw.locationPhone = (String)locMap.get('phone');

            Object dlId = locMap.get('dealerLocationId');
            if (dlId != null) {
                diw.dealerLocationId = String.valueOf(dlId);
            }

            Object distObj = locMap.get('distance');
            if (distObj != null) {
                diw.distance = String.valueOf(distObj);
            } else {
                diw.distance = String.valueOf(idx);
            }
            idx++;

            dealerList.add(diw);
        }
        return dealerList;
    }

    public class dealerInformationWrapper{
        public String distance;
        public String dealerName;
        public String dealerCode;
        public String parentDealerCode;
        public String countryCode;
        public String siteAddress;
        public String siteCity;
        public String siteState;
        public String sitePostal;
        public String locationPhone;
        public String dealerLocationId;
        public list<storeWrapper> stores;
    }
    public class storeWrapper{
        public list<phoneNumberWrapper> phoneNumbers;
    }
    public class phoneNumberWrapper{
        public string phoneNumber;
        public string phoneNumberType;
        public integer phoneNumberTypeId;
    }

}