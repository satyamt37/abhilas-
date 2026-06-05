public with sharing class  GC_RR_Web_Enroll_CCID_API implements Database.AllowsCallouts {
    @AuraEnabled        
    public static WebResponse getEnrollOrgDetails(string ccid){
        WebResponse response = new WebResponse();
       //ccid = '2969483958';
        system.debug(ccid + 'ccid');
        Boolean isSandBox = [SELECT IsSandbox FROM Organization LIMIT 1].isSandbox;

        //step 1: 
        HttpRequest req = new HttpRequest();
        string enrollurl;
        if(isSandBox){
            enrollurl = GC_RR_Cat_Vantage_Webservices__mdt.getInstance('RR_Enroll_API_Endpoint').Non_Prod_Value__c+ ccid;
            system.debug('enrollurl =' + enrollurl);
        }
        else{
            enrollurl = GC_RR_Cat_Vantage_Webservices__mdt.getInstance('RR_Enroll_API_Endpoint').RR_Value__c+ ccid;
        }
           
        String CatApiTrackingID =  ccid;
        req.setHeader('X-Cat-API-Tracking-Id', CatApiTrackingID);       


        string heliosuthtoken = GC_RR_Web_HeliosAPIAuth.getHeliosToken();
        //System.debug('+++ Helios API token is: ' + heliosuthtoken);

        String authorizationHeader = 'Bearer ' + heliosuthtoken;

        //system.debug('cookie authorizationHeader ' + authorizationHeader);
        req.setHeader('Authorization', authorizationHeader);


        req.setMethod('GET');
        req.setEndpoint(enrollurl);
        Http http = new Http();
        HTTPResponse res;
        
        res = http.send(req);
        //System.debug('getcustomerOrganizationDetails' + res.getBody());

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
        @AuraEnabled public String address1;
        @AuraEnabled public String address2;
        @AuraEnabled public String address3;
        @AuraEnabled public String cityName;
        @AuraEnabled public String stateOrProvinceCode;
        @AuraEnabled public String postalCode;
        @AuraEnabled public String countryCode;
        @AuraEnabled public String addressType;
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