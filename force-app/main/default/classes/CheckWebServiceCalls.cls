public class CheckWebServiceCalls {
    @future(callout=true)
    public static void checkWebservice() {
        // creating a list of webservices which we have to check
        List<String> lstOfWebServices = String.valueOf(Label.WebServicesToCheck).split(',');
        Map<String,List<String>> mapOfWebServices = new Map<String,List<String>>();
        // creating the instance of request and response
        HttpRequest req; 
        HttpResponse res;
        Http h = new Http();
        
        mapOfWebServices.put('success',new List<String>());
        mapOfWebServices.put('error',new List<String>());
        
        for(string endPoint : lstOfWebServices) {
            req = new HttpRequest();
            res = new HttpResponse();
            try {
                System.debug('### endPoint starts '+endPoint);
                req.setMethod('GET');
                req.setTimeout(120000);
                req.setEndpoint('callout:'+endPoint);  
                res = h.send(req);
                if(res.getStatusCode() == 200) {
                    if(mapOfWebServices.get('success').isEmpty()) {
                        mapOfWebServices.put('success',new List<String>{endPoint});
                    } else {
                        mapOfWebServices.get('success').add(endPoint);
                    }
                } else {
                    if(mapOfWebServices.get('error').isEmpty()) {
                        mapOfWebServices.put('error',new List<String>{endPoint});
                    } else {
                        mapOfWebServices.get('error').add(endPoint);
                    }
                }
            } catch(Exception e) {
                System.debug('### error starts '+e.getMessage());
                System.debug('### error starts '+e.getLineNumber());
                if(mapOfWebServices.get('error').isEmpty()) {
                    mapOfWebServices.put('error',new List<String>{endPoint +'<br>Error : '+e.getMessage()});
                } else {
                    mapOfWebServices.get('error').add(endPoint);
                }
            }
            System.debug('### 1 iteration ');
        }
        System.debug('### mapOfWebServices '+mapOfWebServices);
        sendMail(mapOfWebServices);
    }
    
    public static void sendMail(Map<String,List<String>> mapOfWebServicesParam) {
        string body = Label.webserviceHtmlBody;
        string bodyEmail2 = Label.webserviceHtmlBody;
        string bodySuccess = Label.webserviceHtmlBodySuccess;
        string bodyError = Label.webserviceHtmlBodyErrors;
        Integer err = 1;
        Integer succ = 1;
        for( String web : mapOfWebServicesParam.keySet()) {
            if(web.toLowerCase() == 'success') {
                //bodySuccess = bodySuccess+String.valueOf(succ)+'. '+mapOfWebServicesParam.get(web)+'<br/>';
                for(String str : mapOfWebServicesParam.get(web)) {
                    bodySuccess = bodySuccess+String.valueOf(succ)+'. '+str+'<br/>';
                    succ++;    
                }
                
            } else if(web.toLowerCase() == 'error') {
                //bodyError = bodyError+String.valueOf(err)+'. '+mapOfWebServicesParam.get(web)+'<br/>';
                for(String str : mapOfWebServicesParam.get(web)) {
                    bodyError = bodyError+String.valueOf(err)+'. '+str+'<br/>';
                    err++;   
                }
            }
        }
        System.debug('### bodyError '+bodyError);
        System.debug('### bodySuccess '+bodySuccess);
        Messaging.SingleEmailMessage em = new Messaging.SingleEmailMessage();
        List<Organization> org = [select IsSandbox, InstanceName, name from Organization where Id =:UserInfo.getOrganizationId()];
        em.setSubject((org[0].IsSandbox == False?'Production : ':'') + 'Webservice Success/Error Status');
        
        body+=bodySuccess;
        em.setHtmlBody(body+bodyError);
        
        List<String> toAddresses = new List<String>();
        for(String add : String.valueOf(Label.webserviceEmailAddress).split(',')  ) {
            toAddresses.add(add);
        }
        em.setToAddresses(toAddresses);
        // Setting email address
        OrgWideEmailAddress[] owea = [select Id from OrgWideEmailAddress where Address = 'no-reply@catfinancial.com'];
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        if ( owea.size() > 0 ) {
            em.setOrgWideEmailAddressId(owea.get(0).Id); 
        }
        
        System.debug('### em '+em);
        Messaging.SendEmailResult[] results = Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{em/*, em2*/});
    }
}