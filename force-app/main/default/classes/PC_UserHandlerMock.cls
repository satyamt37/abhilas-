/**
 *@author	fusteeb, cat finacial
 *@date		8th Oct. 2019
 *@description		
 *@changes
 * -----------------------------------------------------------------------------
 * Date         Developer           Description
 * -----------------------------------------------------------------------------
 * 10/8/19      fusteeb             Initial
 */

@isTest 
public class PC_UserHandlerMock implements HTTPCalloutMock {
    public Map<String, Boolean> inputMap;
    public Integer callCount;
    
    public PC_UserHandlerMock(Map<String, Boolean> inputMap){
    	this.inputMap = inputMap;
        this.callCount = 0;
    }
    
    
    public HTTPResponse respond(HTTPRequest req ) {
		callCount++;
        HttpResponse res = new HttpResponse();
		
        //decide how to respond        
        if(req.getEndpoint().startsWith(GP_Properties__c.getInstance('PC_AuthV2URL').Long_Value__c)){
            // respond to an auth call
            if (this.inputMap.get('authTokenCall')){
                String response = 
                	'{' +
                    '    "access_token": "eyJhbGciIn0.ey05HGaP0HfCIKxK1v-IhGJQ0U1HVe9",' +
                    '    "token_type": "Bearer",' +
                    '    "expires_in": 1079,' +
                    '    "scope": "offline sms_read sms_send sms_write audiences_read audiences_write ",' +
                    '    "soap_instance_url": "https://mcgyfs6p8q4rt0bgyh1ylv8w01ym.soap.marketingcloudapis.com/",' +
                    '    "rest_instance_url": "https://mcgyfs6p8q4rt0bgyh1ylv8w01ym.rest.marketingcloudapis.com/"' +
                    '}' ;
                res.setHeader('Content-Type', 'application/json');
                res.setBody(response);
                res.setStatusCode(200);                
            } 
            else{
                res.setStatusCode(400);
            }
        }
        if(req.getEndpoint().startsWith(GP_Properties__c.getInstance('PC_SMSQMO_URL').Long_Value__c)){
            // respond to an auth call
            if (this.inputMap.get('optInQMO')){
                String response =
                            '{							' +
                            '    "results": [			' +
                            '        {' +
                            '            "identifier": "eHhzWXN1OW1pVVMxMmtPRjZjLTVFdzo3Njow",' +
                            '            "mobileNumber": "13185631586",' +
                            '            "result": "OK"' +
                            '        }					' +
                            '    ]						' +
                            '}' ;
                res.setHeader('Content-Type', 'application/json');
                res.setBody(response);
                res.setStatusCode(202);
            } 
            else{
                res.setStatusCode(400);
            }
        }
        
        return res;
    }
}