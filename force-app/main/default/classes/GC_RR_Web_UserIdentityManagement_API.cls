public with sharing class GC_RR_Web_UserIdentityManagement_API implements Database.AllowsCallouts {
               
        public static WebResponse UserIdentityManagementAPI(String customerPartyNumber, String owningPartyNumber, String adminCatrecid, String loggedinUserCatrecid){
            WebResponse response = new WebResponse();
            Boolean isSandBox = [SELECT IsSandbox FROM Organization LIMIT 1].isSandbox;
          /*  owningPartyNumber = 'TD00'; //dealercode
            adminCatrecid = GC_RR_Cat_Vantage_Webservices__mdt.getInstance('RR_Admin_Catrec_ID').RR_Value__c;   //MCF login intergation user catrec id
            loggedinUserCatrecid = 'QPS-0000FD64'; //logged in User Catrecid
            customerPartyNumber = '2974356071'; //CCID of the loyalty account or Cat Card account
          */
          
          /*  AdminCatRecId should be the value for MCF Login Integration admin user.
              Prod CatRecId should be PSP-00035930 (CUpid 5908255337)
              Nonprod CatRecId should be QPS-00007849 (Cupid 5908255337)  */

            //step 1: 
            HttpRequest req = new HttpRequest();
            string createurl;
            string ContentType;
            if(isSandBox){
              createurl = GC_RR_Cat_Vantage_Webservices__mdt.getInstance('RR_User_Identity_Management_API_Endpoint').Non_Prod_Value__c + loggedinUserCatrecid ;
              system.debug('createurl =' + createurl);
              ContentType =  GC_RR_Cat_Vantage_Webservices__mdt.getInstance('RR_JSON_Content_Type').Non_Prod_Value__c;
            }
            else{
              createurl = GC_RR_Cat_Vantage_Webservices__mdt.getInstance('RR_User_Identity_Management_API_Endpoint').RR_Value__c + loggedinUserCatrecid ;
              ContentType =  GC_RR_Cat_Vantage_Webservices__mdt.getInstance('RR_JSON_Content_Type').RR_Value__c;
            }

            req.setHeader('Content-Type', ContentType);
            
            String CatApiTrackingID = customerPartyNumber;
            req.setHeader('X-Cat-API-Tracking-Id', CatApiTrackingID);        
    
    
            string UserIdentityManagementToken = GC_RR_Web_HeliosAPIAuth.getUserIdentityManagementToken();
            //System.debug('+++ Helios API token is: ' + UserIdentityManagementToken);
    
            String authorizationHeader = 'Bearer ' + UserIdentityManagementToken;
    
            //system.debug('cookie authorizationHeader ' + authorizationHeader);
            req.setHeader('Authorization', authorizationHeader);
    
            jsonWrapper wrap = new jsonWrapper();
    

           wrap.customerPartyNumber = customerPartyNumber;
           wrap.owningPartyNumber = owningPartyNumber;
           wrap.adminCatrecid = adminCatrecid;

           String jsonBody = json.serialize(wrap); //need to switch it to wrap and serialize it

            //String jsonBody ='{"customerPartyNumber": "2974356071","owningPartyNumber": "TD00","adminCatrecid": "QPS-14E99915"}';
    
            System.debug('jsonBody : ' + jsonBody);

            req.setBody(jsonBody);
            req.setMethod('PATCH');
            req.setEndpoint(createurl);
            Http http = new Http();
            HTTPResponse res;
    
    
            res = http.send(req);
            //System.debug('AssociateUserIdentityManagement' + res.getBody());
    
            // 2. Process response
            if (res.getStatusCode() == 200) {
                String jsonStr = res.getBody();
    
                        response.isSuccess = true;
                        response.resp = (GetUserIdentityDetails)JSON.deserialize(jsonStr, GetUserIdentityDetails.class);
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
           // @AuraEnabled public String catrecid;
            @AuraEnabled public String customerPartyNumber;
            @AuraEnabled public String owningPartyNumber; //DealerCode
            @AuraEnabled public String adminCatrecid;

            public jsonWrapper() {}
        }
          // start wrapper classes here
        public class WebResponse{
            @AuraEnabled public Boolean isSuccess;
            @AuraEnabled public Integer statusCode;
            @AuraEnabled public String message;
            @AuraEnabled public GetUserIdentityDetails resp;
            public WebResponse(){}
        } 
    
        public class GetUserIdentityDetails {
            @AuraEnabled public String catrecid;
            @AuraEnabled public String customerPartyNumber;
            @AuraEnabled public String topLevelPartyNumber;
            @AuraEnabled public String customerPartyName;
            public GetUserIdentityDetails(){}
        }
          
    }