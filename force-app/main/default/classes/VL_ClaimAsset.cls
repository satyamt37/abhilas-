global with sharing class VL_ClaimAsset
{
    public static string vlBaseUrl; //To be commented
    public static string vlUser ; //To be commented
    public static string vlPass ; //To be commented
    public static Asset__c objAsset= new Asset__c ();
    public static string testResponse;  //Dummy http response set by testing class
    public static integer testResCode;     //Dummy http response code set by testing class
    public static boolean testClass;    //Flag for if this is called from a test class to skip API callout
    
    public static string countryCode;
    public static String namedCredential;   //  Added
    
    webservice static void createVisionHistory(Id id)
    { 
        
        Asset__c a =[select recordTypeId,Control_Flag__c,serialNumber__c ,SOURCE__c ,Name from Asset__c where id=:id WITH SECURITY_ENFORCED];
        objAsset = a;
        string result;     
        string ClaimResult = setControlFlag('CCFL');
        List<Asset__c> assetsToUpdate = new List<Asset__c>(); 
        List<VisionLink_History__c> vHistoryList = new List<VisionLink_History__c>();
        
        if(a.recordTypeId == VL_Utility.getVisionLinkRecordTypeId())
        {
            VisionLink_History__c vlHistory = new VisionLink_History__c();
            vlHistory.Asset_ID__c=a.id;
            vlHistory.Command_Type__c ='ControlFlag';
            vlHistory.Date__c = datetime.now().addSeconds(5);   //Make sure ctl flag entry shows up after tamper level
            vlHistory.Command_Value__c = 'CCFL';
            vlHistory.User__c = UserInfo.getName();
            
            if (ClaimResult == '0'){
                vlHistory.Result__c = 'Success';
                vHistoryList.add(vlHistory);                
            }
            else{
                vlHistory.Failure__c = true;                
                vlHistory.Result__c = 'Failed';
                vHistoryList.add(vlHistory);   
            } 
            
            if ( ClaimResult == '0'){
                result = '0';
                a.Control_Flag__c='CCFL';
                assetsToUpdate.add(a);
            }
            else{
                result = '<br/>&nbsp;&nbsp;&nbsp; -Claim Result : ' + ClaimResult;
            }
            
        } 
        if(!vHistoryList.isEmpty() && Schema.SObjectType.Visionlink_History__c.isCreateable())
        {
            SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.CREATABLE, vHistoryList);
            insert securityDecision.getRecords();
        }
        system.debug('assert'+assetsToUpdate);
        if(!assetsToUpdate.isEmpty() && Schema.SObjectType.Asset__c.isUpdateable())
        {
            SObjectAccessDecision securityDecisionUpdateCerts = Security.stripInaccessible(AccessType.UPDATABLE, assetsToUpdate);
            update securityDecisionUpdateCerts.getRecords();
        }
        sendEmail(a ,ClaimResult);
    }
    
   
   
   public static void sendEmail(Asset__c  a,String ClaimResult)
   {
   
        //Send an e-mail of any failures        
        //Figure out what environment we're sending from by using the custom setting
        string envName = AdminUtility.getEnvironmentByCustomSetting();
        
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();              
        list<String> toAddresses = AdminUtility.getVLAdminEmails();
        mail.setToAddresses(toAddresses );
        
        //For logging purposes, e-mail the full list, too
        string emailBody = 'Assets: ' +  a.Name+  ' <br/> Claim Result:' + ClaimResult+ '<br/>' ;
        emailBody += '<html><table>';
        
        emailBody += '</table></html>';
        mail.setSubject(' VisionLink Ind  Results-' + envName);
        
         mail.setHtmlBody(emailBody);
        if (VisionLink_Properties__c.getInstance('Send Logging Emails').checkbox_value__c == true){
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });   
        }
   
   }
   
   
   public  static string setControlFlag(string command)
    {
    
        if (command == 'CCFL'){
           // objAsset.Control_Flag__c = command;
            return setMachine('ControlFlag', '1');
        }
        else if (command == 'Released'){
         system.debug ('command*********' + command);
        // objAsset.Control_Flag__c = command;
        
         system.debug ('command1*********' + command);
          return setMachine('ControlFlag', '0');
      }
        
        
        
        else{
           // objAsset.Control_Flag__c = '';
            return setMachine('ControlFlag', '0');
        }
    }

  private static string setMachine(string vlAction, string vlSetting){ 
  system.debug ('command2*********');       
        Http h = new Http();        
        HttpRequest req;        
        system.debug('Build Set Request');
        req = buildVLSetRequest(vlAction, vlSetting);
        if (req != null){                       
            HttpResponse res  = new HttpResponse();         
            system.debug('Send request');
            try{
                //Take note of environment.  Do not allow setting prod machines from sandboxes
                string env = AdminUtility.getEnvironmentByCustomSetting();
        /*
                //If this is a sandbox which is not using a test URL, abort the request
                if (env != 'PROD' && !(vlBaseUrl.contains('rel-www'))){
                    return 'Error: Production machines cannot be set from sandboxes'; 
                } 
          */      
                res = invokeVLService(h, req);                
                if (res.getStatusCode() == 200)
                    {return '0';}                
                else
                    {return res.getStatusCode().format();}                
            }                
            catch(exception e){
                system.debug(e.getcause());
                return e.getMessage();             
            } 
        }
        else{
            return 'Error Building API request';
        }               
    }
    
    
    private static HttpRequest buildVLSetRequest(string vlAction, string vlSetting){
        Http h = new Http();
        HttpRequest req = new HttpRequest();
        String endpoint;
        
        string result = buildHeader();        
        if (result != '0'){
            system.debug('Problem building header.  Abort API request: ' + result);
            req = null;
            return req;
        } 
        
        //Build URL slightly different for Control Flag vs. Startmode/TamperLevel
        String url;
        if (vlAction == 'ControlFlag'){
            // url = vlBaseUrl + '/v1/LeaseOwnership/CAT/' + objAsset.serialNumber__c + '/' + vlSetting;                              
            endpoint = 'callout:' + namedCredential + '/v1/LeaseOwnership/CAT/' + objAsset.serialNumber__c + '/' + vlSetting;
        }
        else{
            // url = vlBaseUrl + '/v1/AssetSecurityStatus/CAT/' + objAsset.serialNumber__c + '/' + vlAction + '/' + vlSetting;
            endpoint = 'callout:' + namedCredential + '/v1/AssetSecurityStatus/CAT/' + objAsset.serialNumber__c + '/' + vlAction + '/' + vlSetting;
        }
                
        // system.debug('Connecting with URL: ' + url); 
        req.setEndpoint(endpoint);
        req.setMethod('PUT'); 
        req.setTimeout(120000);        
        req.setBody('348');   // Keep same structure as before (no auth header needed)
        
        return req;
        /*        
        req.setEndpoint(url);
        req.setMethod('PUT'); 
        req.setTimeout(120000);        
        
        Blob headerValue = Blob.valueOf(vlUser + ':' + vlPass);
        String authorizationHeader = 'Basic ' + EncodingUtil.base64Encode(headerValue);       
        req.setHeader('Authorization', authorizationHeader);
        req.setBody('348');            
        
        return req;
		*/
    }
    
      private static HttpResponse invokeVLService(Http h, HttpRequest req){        
        HttpResponse res;
        if (testClass != true){
            system.debug('Calling VL');
            res = h.send(req);
            return res;
        }           
        //Don't actually send the request while testing
        else{
            system.debug('returning mock service response:' + testResponse);
            HttpResponse testRes = new HttpResponse();          
            testRes.setStatusCode(testResCode);
            testRes.setBody(testResponse);                      
            return testRes;         
        }
            
    }
    
    /*
     private static string buildHeader(){
                
        if (objAsset.SOURCE__c == null){
            system.debug('Missing country code');
            return null;
        }       
        
        //Get country settings for API
        VL_CountrySettings__c vlSettings = VL_CountrySettings__c.getInstance(VL_Utility.getCountryCode(objAsset.SOURCE__c));
        vlBaseUrl = vlSettings.API_URL_Dev__c;
        vlUser = vlSettings.API_Username_Dev__c;
        vlPass = vlSettings.API_Password_Dev__c;
        
        //Overwrite with prod values if "use prod" is set to true
        if (vlSettings.use_prod__c == true || Test.isRunningTest()){
            vlBaseUrl = vlSettings.API_URL__c;
            vlUser = vlSettings.API_Username__c;
            vlPass = vlSettings.API_Password__c;
        }
        
        system.debug('Base URL: ' + vlBaseUrl + ' User: ' + vlUser);
        
        if (vlBaseUrl == null || vlUser == null || vlPass == null){
            system.debug('No URL or Bad user/password for this country code ' + countryCode);
            return null; 
        }    
        
           
       
        return '0';        
    }
    */
    
    //  Now only responsible for deciding which Named Credential to use
    private static string buildHeader()
    {        
        if (objAsset.SOURCE__c == null){
            return null;
        }       

        VL_CountrySettings__c vlSettings = VL_CountrySettings__c.getInstance(VL_Utility.getCountryCode(objAsset.SOURCE__c));
        countryCode = VL_Utility.getCountryCode(objAsset.SOURCE__c).toUpperCase();
        
        if (countryCode == 'CN') {
            namedCredential = vlSettings.use_prod__c ? 'VisionLink_Prod_CN' : 'VisionLink_Dev_CN';
        } else if (countryCode == 'US') {
            namedCredential = vlSettings.use_prod__c ? 'VisionLink_Prod_US' : 'VisionLink_Dev_US';
        } else {
            return 'Error: Unsupported country code ' + countryCode;
        }

        system.debug('Using Named Credential: ' + namedCredential);
        return '0';        
    }

}