public with sharing class GC_RR_Web_PrescriptiveSearch_API implements Database.AllowsCallouts {
               
    public static WebResponse SearchOrgDetails(String customerOrganizationBusinessName, String address1, String cityName, string stateOrProvinceCode, string postalCode, string countryCode){
        WebResponse response = new WebResponse();
        Boolean isSandBox = [SELECT IsSandbox FROM Organization LIMIT 1].isSandbox;
        string enrollurl;
        String ContentType;
        String CatApiTrackingID;

       /* customerOrganizationBusinessName = 'NIRAJ 123434DIGGING';  //comes from account - batch class
        address1 = '1011 FRANKLIN BLVD'; //comes from account - batch class
        cityName= 'NASHVILLE'; //static value
        stateOrProvinceCode= 'IL';  //static value
        postalCode='750769'; //static value
        countryCode = 'US';*/

        if(countryCode == 'US'){
            countryCode = 'USA';
        }else if(countryCode == 'CA'){
            countryCode = 'CAN';
        }

        //step 1: 
        HttpRequest req = new HttpRequest();
        if(isSandBox){
            enrollurl = GC_RR_Cat_Vantage_Webservices__mdt.getInstance('RR_Prescriptive_Search_API_Endpoint').Non_Prod_Value__c;
            ContentType =  GC_RR_Cat_Vantage_Webservices__mdt.getInstance('RR_JSON_Content_Type').Non_Prod_Value__c;
            CatApiTrackingID =  GC_RR_Cat_Vantage_Webservices__mdt.getInstance('RR_CatApiTrackingID').Non_Prod_Value__c;
        }
        else{
            enrollurl = GC_RR_Cat_Vantage_Webservices__mdt.getInstance('RR_Prescriptive_Search_API_Endpoint').RR_Value__c;
            ContentType =  GC_RR_Cat_Vantage_Webservices__mdt.getInstance('RR_JSON_Content_Type').RR_Value__c;
            CatApiTrackingID =  GC_RR_Cat_Vantage_Webservices__mdt.getInstance('RR_CatApiTrackingID').RR_Value__c;
        }

        req.setHeader('Content-Type', ContentType);
        req.setHeader('X-Cat-API-Tracking-Id', CatApiTrackingID);        

        string heliosuthtoken = GC_RR_Web_HeliosAPIAuth.getHeliosToken();
        //System.debug('+++ Helios API token is: ' + heliosuthtoken);

        String authorizationHeader = 'Bearer ' + heliosuthtoken;

        //system.debug('cookie authorizationHeader ' + authorizationHeader);
        req.setHeader('Authorization', authorizationHeader);
        
        // String jsonBody = json.serialize(wrap); //need to switch it to wrap and serialize it
        // String jsonBody ='{"inputs":[{"propertyName":"customerOrganizationBusinessName","value":"JOHN R JURGENSEN CO."},{"propertyName":"address1","value":"11641 MOSTELLER ROAD"},{"propertyName":"cityName","value":"CINCINNATI"},{"propertyName":"stateOrProvinceCode","value":"OHIO"},{"propertyName":"postalCode","value":"45241"},{"propertyName":"countryCode","value":"USA"}]}';
        //string jsonBody='{"inputs":[{"propertyName":"customerOrganizationBusinessName","value":"SAN INC"},{"propertyName":"address1","value":"1101 WESTEND AVE"},{"propertyName":"cityName","value":"NASHVILLE"},{"propertyName":"stateOrProvinceCode","value":"TENNESSEE"},{"propertyName":"postalCode","value":"37203"},{"propertyName":"countryCode","value":"USA"}]}';
         
        Map<String, String> paramMap = new Map<String, String>();
        paramMap.put('customerOrganizationBusinessName', customerOrganizationBusinessName);
        paramMap.put('address1', address1);
        paramMap.put('cityName', cityName);
        paramMap.put('stateOrProvinceCode', stateOrProvinceCode);
        paramMap.put('postalCode', postalCode);
        paramMap.put('countryCode', countryCode);

        //Json Body wrapper Initializion
        jsonWrapper wrap = new jsonWrapper();
        List<inputs> wrapInputs = new List<inputs>();//inputs wrapper List Initializion
        //Define individualInput
        for(String key : paramMap.keySet()){
            inputs individualInput = new inputs();//Individual input wrapper Initializion
            individualInput.setPropertyName(key);
            individualInput.setValue(paramMap.get(key));
            wrapInputs.add(individualInput);
        }
        //Define overall wrap
        wrap.setInputs(wrapInputs);
        //Serialize the GetOrgDetails instance to JSON
        String jsonBody = json.serialize(wrap);

       System.debug('jsonBody : ' + jsonBody);

        req.setBody(jsonBody);
        req.setMethod('POST');
        req.setEndpoint(enrollurl);
        Http http = new Http();
        HTTPResponse res;

        res = http.send(req);
        //System.debug('getPrescriptiveSearchOrganizationDetails' + res.getBody());

        // 2. Process response
        if (res.getStatusCode() == 200) {
            String jsonStr = res.getBody();

                    response.isSuccess = true;
                    response.resp = (GetOrgDetails)JSON.deserialize(jsonStr, GetOrgDetails.class);
                    response.statusCode = res.getStatusCode();
                    //system.debug(response.resp + 'response.resp');

        }else{
            response.isSuccess = false;
            response.statusCode = res.getStatusCode();  
            //need to do error handling     
         }
         //system.debug(response + 'response');

         return response; 

        
    }

    public class jsonWrapper {
         public List<inputs> inputs;
    
         void setInputs(List<inputs> inputs) {
            this.inputs = inputs;
        }
    }
          
    public class inputs {
        public String propertyName;
        public String value;

        void setPropertyName(String propertyName){
            this.propertyName = propertyName;
        }
        void setValue(String value){
            this.value = value;
        }
	}
    	// start wrapper classes here
	public class WebResponse{
        @AuraEnabled public Boolean isSuccess;
        @AuraEnabled public Integer statusCode;
        @AuraEnabled public String message;
        @AuraEnabled public GetOrgDetails resp;
        public WebResponse(){}
    } 

    public class GetOrgDetails {
        @AuraEnabled public CustomerOrganizationDetails customerOrganizationDetails;
        @AuraEnabled public List<CustomerAddresses> customerAddresses;
        @AuraEnabled public List<CustomerPhones> customerPhones;
        @AuraEnabled public List<CustomerEmails> customerEmails;
        public GetOrgDetails(){}
    }
      
    public class CustomerAddresses {
		public String address1;
		public String address2;
		public String address3;
		public String cityName;
		public String stateOrProvinceCode;
		public String postalCode;
		public String countryCode;
		public String addressType;
	}
	public class CustomerOrganizationDetails {
		public String customerOrganizationBusinessName;
        public String customerOrganizationAlternateName;
		public String customerOrganizationIdentifier;
		public Boolean topLevelIndicator;
		public String parentOrganizationIdentifier;
		public String owningDealerCode;
		public Boolean hasAssociatedDealerCustomers;
		public Boolean managedAccountIndicator;
		public String status;
		public Boolean locked;
		public String updateTime;
	}

	public class CustomerEmails {
		public String emailAddress;
		public String emailType;
	}

	public class CustomerPhones {
		public String phoneNumber;
		public String phoneType;
	}

}