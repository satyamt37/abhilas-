public with sharing class GC_RR_Web_CreateOrg_API implements Database.AllowsCallouts {
               
    public static WebResponse CreateOrgDetails(String dealerCode, String customerOrganizationBusinessName, string customerOrganizationAlternateName, Boolean topLevelIndicator, String internalCustomer,
    
    String status, string addressType, String address1, string address2, string address3, String cityName, string postalCode, string stateOrProvinceCode, string subdivisionCode, string countryCode, string emailType, string emailAddress, 
    
    string phoneType, string phoneNumber){

        Boolean isSandBox = [SELECT IsSandbox FROM Organization LIMIT 1].isSandbox;
        String cwsId;
        string createurl;
        String ContentType;
        string CatApiTrackingID;

        WebResponse response = new WebResponse();
        if(isSandBox){
            cwsId = GC_RR_Cat_Vantage_Webservices__mdt.getInstance('RR_Create_Org_CWS_ID').Non_Prod_Value__c; 
            createurl = GC_RR_Cat_Vantage_Webservices__mdt.getInstance('RR_Create_Organization_API_Endpoint').Non_Prod_Value__c +dealercode+'&cwsId='+cwsId;
            ContentType =  GC_RR_Cat_Vantage_Webservices__mdt.getInstance('RR_JSON_Content_Type').Non_Prod_Value__c;
            CatApiTrackingID =  GC_RR_Cat_Vantage_Webservices__mdt.getInstance('RR_CatApiTrackingID').Non_Prod_Value__c;
        }
        else{
            cwsId = GC_RR_Cat_Vantage_Webservices__mdt.getInstance('RR_Create_Org_CWS_ID').RR_Value__c; 
            createurl = GC_RR_Cat_Vantage_Webservices__mdt.getInstance('RR_Create_Organization_API_Endpoint').RR_Value__c +dealercode+'&cwsId='+cwsId;
            ContentType =  GC_RR_Cat_Vantage_Webservices__mdt.getInstance('RR_JSON_Content_Type').RR_Value__c;
            CatApiTrackingID =  GC_RR_Cat_Vantage_Webservices__mdt.getInstance('RR_CatApiTrackingID').RR_Value__c;
        }

        if(countryCode == 'US'){
            countryCode = 'USA';
        }else if(countryCode == 'CA'){
            countryCode = 'CAN';

        }


        //step 1: 
        HttpRequest req = new HttpRequest();
        system.debug('createurl =' + createurl);
        req.setHeader('Content-Type', ContentType);
        req.setHeader('X-Cat-API-Tracking-Id', CatApiTrackingID);        

        string heliosuthtoken = GC_RR_Web_HeliosAPIAuth.getHeliosToken();
        //System.debug('+++ Helios API token is: ' + heliosuthtoken);

        String authorizationHeader = 'Bearer ' + heliosuthtoken;

        //system.debug('cookie authorizationHeader ' + authorizationHeader);
        req.setHeader('Authorization', authorizationHeader);

        //Json Body wrapper Initializion
        GetOrgDetails wrap = new GetOrgDetails();
        customerOrganization wrapcustomerOrganization = new customerOrganization();//customerOrganization wrapper Initializion
        List<CustomerAddresses> wrapCustomerAddresses = new List<CustomerAddresses>();//CustomerAddresses wrapper List Initializion
        CustomerAddresses individualCustomerAddress = new CustomerAddresses();//CustomerAddresses wrapper Individual Initializion
        List<CustomerEmails> wrapCustomerEmails = new List<CustomerEmails>();//customerEmails wrapper Initializion
        CustomerEmails individualCustomerEmails = new CustomerEmails();//CustomerEmails wrapper Individual Initializion
        List<CustomerPhones> wrapCustomerPhones = new List<CustomerPhones>();//CustomerPhones wrapper Initializion
        CustomerPhones individualCustomerPhones = new CustomerPhones();//CustomerPhones wrapper Individual Initializion

        //Define customerOrganization
        wrapcustomerOrganization.setCustomerOrganizationBusinessName(customerOrganizationBusinessName);
        wrapcustomerOrganization.setCustomerOrganizationAlternateName(CustomerOrganizationAlternateName);
        wrapcustomerOrganization.setTopLevelIndicator(topLevelIndicator);
        wrapcustomerOrganization.setInternalCustomer(internalCustomer);//Confirm with Santhosh
        wrapcustomerOrganization.setStatus(status);

        //Define wrapCustomerAddresses
        individualCustomerAddress.setAddressType(addressType);
        individualCustomerAddress.setAddress1(address1);
        individualCustomerAddress.setAddress2(address2);
        individualCustomerAddress.setAddress3(address3);
        individualCustomerAddress.setCityName(cityName);
        individualCustomerAddress.setPostalCode(postalCode);
        individualCustomerAddress.setStateOrProvinceCode(stateOrProvinceCode);
        individualCustomerAddress.setCountryCode(countryCode);
        individualCustomerAddress.setSubdivisionCode(subdivisionCode);
        wrapCustomerAddresses.add(individualCustomerAddress);//Add record to list

        //Define wrapCustomerEmails
        individualCustomerEmails.setEmailAddress(emailAddress);
        individualCustomerEmails.setEmailType(emailType);
        wrapCustomerEmails.add(individualCustomerEmails);

        //Define wrapCustomerPhones
        individualCustomerPhones.setPhoneNumber(phoneNumber);
        individualCustomerPhones.setPhoneType(phoneType);
        wrapCustomerPhones.add(individualCustomerPhones);

        //Define overall wrap
        wrap.setcustomerOrganization(wrapcustomerOrganization);
        wrap.setCustomerAddresses(wrapCustomerAddresses);
        wrap.setCustomerEmails(wrapCustomerEmails);
        wrap.setCustomerPhones(wrapCustomerPhones);

        //Serialize the GetOrgDetails instance to JSON

        String jsonBody = json.serialize(wrap);
         
        //String jsonBody ='{"customerOrganization":{"customerOrganizationBusinessName":"DIY HOLE DIGGING TEST2","customerOrganizationAlternateName":"DIY DIGGING TEST2","topLevelIndicator":true,"internalCustomer":"N","status":"ACTIVE"},"customerAddresses":[{"addressType":"PRIMARY","address1":"1213 ATHENS BLVD","address2":"BLOCK 4","address3":"SOUTH WING","cityName":"IRVING","postalCode":"37203","subdivisionCode":"US-IL","countryCode":"USA"}],"customerEmails":[{"emailType":"PRIMARY","emailAddress":"AAAABC@CAT.COM"}],"customerPhones":[{"phoneType":"PRIMARY","phoneNumber":"+1 770-825-7141"}]}';

        System.debug('jsonBody : ' + jsonBody);

        req.setBody(jsonBody);
        req.setMethod('POST');
        req.setEndpoint(createurl);
        Http http = new Http();
        HTTPResponse res;


        res = http.send(req);
        //System.debug('CreateOrganizationDetails' + res.getBody());

        // 2. Process response
        if (res.getStatusCode() == 201) {
            String jsonStr = res.getBody();

                    response.isSuccess = true;
                    response.resp = (GetOrgresponseDetails)JSON.deserialize(jsonStr, GetOrgresponseDetails.class);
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
    public jsonWrapper() {}
    }
          
    public class inputs {
		public String propertyName;
		public Object value;		
	}
    
    /* RESPOSE PARSING STARTS HERE */

	public class WebResponse{
        @AuraEnabled public Boolean isSuccess;
        @AuraEnabled public Integer statusCode;
        @AuraEnabled public String message;
        @AuraEnabled public GetOrgresponseDetails resp;
        public WebResponse(){}
    } 

    public class GetOrgresponseDetails {
        public CustomerOrganizationDetails customerOrganizationDetails;
        public List<CustomerAddresses> customerAddresses;
        public List<CustomerPhones> customerPhones;
        public List<CustomerEmails> customerEmails;
        public GetOrgresponseDetails(){}

    }
    public class CustomerOrganizationDetails {
        public String customerOrganizationIdentifier;
		public String customerOrganizationBusinessName;
        public String customerOrganizationAlternateName;
		public Boolean topLevelIndicator;
		public String parentOrganizationIdentifier;
		public String owningDealerCode;
		public Boolean hasAssociatedDealerCustomers;
		public Boolean managedAccountIndicator;
		public String status;
		public Boolean locked;
		public String updateTime;        
    }

    /* RESPOSE PARSING ENDS HERE */


    public class GetOrgDetails {
        public customerOrganization customerOrganization;
        public List<CustomerAddresses> customerAddresses;
        public List<CustomerPhones> customerPhones;
        public List<CustomerEmails> customerEmails;

        void setcustomerOrganization(customerOrganization customerOrganization) {
            this.customerOrganization = customerOrganization;
        }
        void setCustomerAddresses(List<CustomerAddresses> customerAddresses) {
            this.customerAddresses = customerAddresses;
        }
        void setCustomerPhones(List<CustomerPhones> customerPhones) {
            this.customerPhones = customerPhones;
        }
        void setCustomerEmails(List<CustomerEmails> customerEmails) {
            this.customerEmails = customerEmails;
        }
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
        public String subdivisionCode;
        
        void setAddressType(String addressType) {
            this.addressType = addressType;
        }
        void setAddress1(String address1) {
            this.address1 = address1;
        }
        void setAddress2(String address2) {
            this.address2 = address2;
        }
        void setAddress3(String address3) {
            this.address3 = address3;
        }
        void setCityName(String cityName) {
            this.cityName = cityName;
        }
        void setPostalCode(String postalCode) {
            this.postalCode = postalCode;
        }
        void setStateOrProvinceCode(String stateOrProvinceCode) {
            this.stateOrProvinceCode = stateOrProvinceCode;
        }
        void setSubdivisionCode(String subdivisionCode) {
            this.subdivisionCode = subdivisionCode;
        }
        void setCountryCode(String countryCode) {
            this.countryCode = countryCode;
        }
	}

	public class customerOrganization{
		public String customerOrganizationBusinessName;
        public String customerOrganizationAlternateName;
		public Boolean topLevelIndicator;
        public String internalCustomer;
		public String status;
      

        void setCustomerOrganizationBusinessName(String customerOrganizationBusinessName) { 
            this.customerOrganizationBusinessName = customerOrganizationBusinessName; 
        }
        void setCustomerOrganizationAlternateName(String customerOrganizationAlternateName) { 
            this.customerOrganizationAlternateName = customerOrganizationAlternateName; 
        }
        void setTopLevelIndicator(Boolean topLevelIndicator) { 
            this.topLevelIndicator = topLevelIndicator; 
        }
        void setInternalCustomer(String internalCustomer) { 
            this.internalCustomer = internalCustomer; 
        }
        void setStatus(String status) { 
            this.status = status; 
        }
	}

	public class CustomerEmails {
		public String emailAddress;
		public String emailType;

        void setEmailAddress(String emailAddress) { 
            this.emailAddress = emailAddress; 
        }
        void setEmailType(String emailType) { 
            this.emailType = emailType; 
        }
	}

	public class CustomerPhones {
		public String phoneNumber;
		public String phoneType;

        void setPhoneNumber(String phoneNumber) { 
            this.phoneNumber = phoneNumber; 
        }
        void setPhoneType(String phoneType) { 
            this.phoneType = phoneType; 
        }
	}

}