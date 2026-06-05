/*Author: Brian Beaird
This is the main class for calling the VisionLink API.

Get status flow:
Get Machine Status => Build Get Request => Build Header => Invoke Service => Handle Response => Reset Pending => Update Asset

Set Start Mode/Tamper Level flow:
SetStartMode/SetTamperLevel => Translate => Set Machine => Build Set Request => Build Header => Invoke Service => Update Asset__c => Insert History
*/

global class VL_Api{
        
    public Asset__c objAsset;
    public string vlSettingText; //Stores text of command that's being passed (for history purposes)
    //public string historyUser;     //Text to display in the "user" field in command history entry
    string countryCode;
    string vlBaseUrl;            //base URL to use for VisionLink API calls
    string vlUser;               //API username
    string vlPass;                   
    dateTime GMTDate;            //Holds GMT version of the date timestamps
    public boolean testClass;    //Flag for if this is called from a test class to skip API callout
    public integer testResCode;  //Dummy http response code set by testing class
    public string testResponse;  //Dummy http response set by testing class
    public string errorResponse; //Holds error status response if received while getting status

    public string setStartMode(){ 
                system.Debug('VLAPI: Setting start mode: ' + objAsset.Start_Mode__c);

        system.debug('Checking permissions for setting command...');
        //Do not allow changing start mode if Tamper Level is Off
                     system.Debug('objAsset.Current_Tamper_Level__c: ' + objAsset.Current_Tamper_Level__c);   
        if (objAsset.Current_Tamper_Level__c == null){
      return 'Error: Cannot set start mode if Tamper Level is Off.';            
      }
        
        //Verify user has permission to set the start mode
        string userId = userinfo.getUserId();
        User usr = [Select id, VisionLink_Access__c from User where id = :userId];
        
        //If not level 1, 2, 4, or 5 access denied!
        if (!(AdminUtility.isAdminUser() || usr.VisionLink_Access__c == '1' || usr.VisionLink_Access__c == '2' || usr.VisionLink_Access__c == '4')
            || usr.VisionLink_Access__c == '5'){
            return 'Insufficient permissions to set Start Mode.';
        }
        
        system.debug('Serial number of asset is:  ' + objAsset.SerialNumber__c);
        system.Debug('VLAPI: Setting start mode: ' + objAsset.Start_Mode__c);
        if (objAsset.Start_Mode__c == 'Derated' && objAsset.Module_Type__c == 'PL241'){
            vlSettingText = 'Disabled'  ;}
            else vlSettingText = objAsset.Start_Mode__c;  
        system.Debug('vlSettingText is: ' +  vlSettingText);           
        objAsset.Pending_Start_Mode_Status__c = 'Pending';
        system.debug('Pending start mode is:' + objAsset.Pending_Start_Mode_Status__c);
        string vlSetting = translateStartMode(objAsset.Start_Mode__c);
        system.Debug('vlsetting is: ' +  vlSetting);
        if (vlSetting != null){        
            return setMachine('StartMode', vlSetting);
        }
        else{
           return 'Invalid Start Mode:' + objAsset.Start_Mode__c;

        }
    }

    private string translateStartMode(string s){
        system.debug('Asset Name is: ' + objAsset.Name);
        system.debug('string s is: ' + s);
        system.debug('SIM Number is: ' + objAsset.SIM_Number__c);
        system.debug('and ModuleType is: ' + objAsset.Module_Type__c);
        if (s == 'NormalOperation'){
                return '0';}
        else if (s == 'Derated' && (objAsset.Module_Type__c == 'PL241') ){
          return '2';} 
        else if (s == 'Derated'){
            return '1';}
        else if (s == 'Disabled'){
            return '2';}
        else{
            system.debug('Invalid Start Mode Setting: ' + s);            
            return null;}
    }
        
    public string setTamperLevel()
    {
        //Verify user has permission to set the tamper level
        string userId = userinfo.getUserId();
        User usr = [Select id, VisionLink_Access__c, ProfileId from User where id = :userId];
        
        //If not level 1 or 2 or 5, access denied!
        if (!(AdminUtility.isAdminUser() || usr.VisionLink_Access__c == '1' || usr.VisionLink_Access__c == '2' || usr.VisionLink_Access__c == '5')){
            return 'Insufficient permissions to set Tamper Level.';
        }
        
        //Only special accounts users or level 1 can set tamper level to OFF
        if (objAsset.Tamper_Level__c == null && !(AdminUtility.isAdminUser() || usr.VisionLink_Access__c == '5' || usr.VisionLink_Access__c == '1')){
            return 'Only VisionLink access level 5 or 1 can set tamper level to OFF';
        }
        
        vlSettingText = objAsset.Tamper_Level__c;
        string vlSetting = translateTamperLevel(objAsset.Tamper_Level__c);
        objAsset.Pending_Tamper_Level_Status__c = 'Pending';
        if (vlSetting != null){  
            return setMachine('TamperLevel', vlSetting);
        }
        else{
            return 'Invalid Tamper Level: ' + objAsset.Tamper_Level__c;
        }
    }
    
    private string translateTamperLevel(string s){
        //Translate the setting
        if (s == null){
                return '0';}
        else if (s == 'TamperLevel1'){
                return '1';}
        else if (s == 'TamperLevel2'){
            return '2';}
        else if (s == 'TamperLevel3'){
            return '3';}
        else{
            system.debug('Invalid Tamper Level Setting' + s);
            return null;}
    }

    public string setControlFlag(string command)
    {
        if (command == 'CCFL'){
            objAsset.Control_Flag__c = command;
            return setMachine('ControlFlag', '1');
        }
        else{
            objAsset.Control_Flag__c = '';
            return setMachine('ControlFlag', '0');
        }
    }

        
    public string getMachineStatus(){        
        Http h = new Http();
        HttpResponse res  = new HttpResponse();         
        HttpRequest req = buildVLGetRequest();
        system.debug('Getting update for asset: ' + objAsset.name);
        system.debug('Scheduled command: ' + objAsset.schedule_command__c);
        system.debug('Get Req is: ' + req);
        if (req != null){        
            try{                
                res = invokeVLService(h, req);
                
                if (res.getStatusCode() == 200){
                    handleVLResponse(res, objAsset);
                    resetPending(objAsset);                    
                    return '0';                 
                }
                else{
                    errorResponse = res.getStatus();
                    return res.getStatusCode().format();
                }                            
            }
            catch(exception e){
                system.debug('Cause of exception: '+e.getcause());
                return e.getMessage();         
            }
        }
        else{
            return 'Error building API request';
        }
    }
    
    private string setMachine(string vlAction, string vlSetting){        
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
        
                //If this is a sandbox which is not using a test URL, abort the request
                if (env != 'PROD' && !(vlBaseUrl.contains('rel-www'))){
                    return 'Error: Production machines cannot be set from sandboxes'; 
                }
                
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
    
    private void resetPending(Asset__c asst){
        //Do not do this if there is a command scheduled
        if (asst.Schedule_Command__c == null){      
            //If the "pending" commands have taken effect, then reset the pending fields to null
            system.debug('Checking for SM pending reset.  Active: ' + asst.Current_Start_Mode__c + ' Pending: ' + asst.Start_Mode__c);
            if (asst.Current_Start_Mode__c == asst.Start_Mode__c || asst.Start_Mode__c == null){
                system.debug('Resetting SM pending values.');
                asst.Start_Mode__c = null;
                asst.Pending_Start_Mode_Status__c = null;
            } 
            system.debug('Checking for Tamper level pending reset.  Active: ' + asst.Tamper_Level__c + ' Pending: ' + asst.Tamper_Level__c);
            if (asst.Current_Tamper_Level__c == asst.Tamper_Level__c || asst.Tamper_Level__c == null){
                system.debug('Resetting Tamper Level pending values.');
                asst.Tamper_Level__c = null;
                asst.Pending_Tamper_Level_Status__c = null;
            }
        }
    }
    
    public Visionlink_History__c prepareHistory(string vlAction){
        Visionlink_History__c vlHistory = new Visionlink_History__c();
        vlHistory.Command_Type__c = vlAction;
        vlHistory.Command_Value__c = vlSettingText;
        vlHistory.date__c = dateTime.now();    
        vlHistory.User__c = Userinfo.getFirstName() + ' ' + Userinfo.getLastName();
        vlHistory.Asset_ID__c = objAsset.Id; 
        return vlHistory;
    }

    private HttpRequest buildVLGetRequest(){
        system.debug('Getting Update for Asset: ' + objAsset.id);        
        Http h = new Http();
        HttpRequest req = new HttpRequest();        
        
        //Build the header with URL and login information
        string result = buildHeader();        
        if (result != '0'){
            system.debug('Problem building header.  Abort API request: ' + result);
            req = null;
            return req;
        }
        
        //Get version number
        VisionLink_Properties__c vProp = VisionLink_Properties__c.getInstance('API Status Version');
        string api_version = vProp.text_value__c;
        
        //https://rel-www.myvisionlink.com/APIService/SecurityService/v2/AssetSecurityStatus/CAT/28299006RN
        String url = vlBaseUrl + '/' + api_version + '/AssetSecurityStatus/CAT/' + objAsset.serialNumber__c;
        system.debug('Connecting with URL: ' + url);        
            
        req.setEndpoint(url);
        req.setMethod('GET');
        req.setTimeout(10000);
        Blob headerValue = Blob.valueOf(vlUser + ':' + vlPass);
        String authorizationHeader = 'Basic ' + EncodingUtil.base64Encode(headerValue);        
        req.setHeader('Authorization', authorizationHeader);                
        return req;        
    }
    
    private HttpRequest buildVLSetRequest(string vlAction, string vlSetting){
        
        system.debug('Setting command for: ' + objAsset.id);
        buildHeader(); 
        Http h = new Http();
        HttpRequest req = new HttpRequest();        
        
        string result = buildHeader();        
        if (result != '0'){
            system.debug('Problem building header.  Abort API request: ' + result);
            req = null;
            return req;
        } 
                
        //Build URL slightly different for Control Flag vs. Startmode/TamperLevel
        String url;
        if (vlAction == 'ControlFlag'){
            url = vlBaseUrl + '/v1/LeaseOwnership/CAT/' + objAsset.serialNumber__c + '/' + vlSetting;                              
        }
        else{
            url = vlBaseUrl + '/v1/AssetSecurityStatus/CAT/' + objAsset.serialNumber__c + '/' + vlAction + '/' + vlSetting;    
        }
        
        
        system.debug('Connecting with URL: ' + url); 
                                
        req.setEndpoint(url);
        req.setMethod('PUT'); 
        req.setTimeout(120000);        
        
        Blob headerValue = Blob.valueOf(vlUser + ':' + vlPass);
        String authorizationHeader = 'Basic ' + EncodingUtil.base64Encode(headerValue);       
        req.setHeader('Authorization', authorizationHeader);
        req.setBody('348');            
        
        return req;
    }
    
    
    private string buildHeader(){
                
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
    
    private HttpResponse invokeVLService(Http h, HttpRequest req){        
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
    
    private void handleVLResponse(HttpResponse res, Asset__c asst){
        string res1=res.getBody();
        system.debug('statuscode is: ' + res.getStatusCode());
        system.debug('status is: ' + res.getStatus());

        
        //system.debug('res is' + res1);        
        if (res1 != null){
            XMLDom xmlParser = new XMLDom(res1);
    
            handleEquipmentInfo(xmlParser, asst); 
            handleCurrentStatus(xmlParser, asst);             
            handleCurrentLocation(xmlParser, asst);             
            handleCurrentTamperLevel(xmlParser, asst); 
            handleConfiguredTamperLevel(xmlParser, asst);            
            handlePendingTamperLevel(xmlParser, asst);
            handleCurrentStartMode(xmlParser, asst);            
            handleConfiguredStartMode(xmlParser, asst);
            handlePendingStartMode(xmlParser, asst);
        }        
    }
 
    //Gets the data from VisionLink, updates the fields on the VisionLink assets
    //SKC - Updated on 2015-11-20 to return the actual device type from VL if the device does not start with the word "Series"
    private void handleEquipmentInfo(XMLDom xmlParser, Asset__c asst){
            XMLDom.Element element = xmlParser.getElementByTagName('equipmentInfo');
            if(element != null){
                asst.VisionLink_Status__c = element.getValue('currentStatus');
               asst.Current_Hours__c = decimal.valueof(element.getValue('currentHours'));
               system.debug('hours are: ' + asst.Current_Hours__c);
                String DeviceType = element.getValue('deviceType');
                if (DeviceType.startsWith('Series'))  {
                    DeviceType = DeviceType.substring(6);
                        asst.Module_Type__c = 'PL' + DeviceType;
                    } else if (DeviceType.startsWith('PL')) {
                        asst.Module_Type__c = DeviceType;
                        
                        system.debug('ModuleType is: ' + asst.Module_Type__c);
                }      
        }   
    }

    private void handleCurrentStatus(XMLDom xmlParser, Asset__c asst){
            XMLDom.Element curStatus = xmlParser.getElementByTagName('currentStatus');
            if(curStatus!=null){                    
                //Grab the timeStamp
                asst.VisionLink_Timestamp__c = convertVLTimeStamp(curStatus.getAttribute('timestamp'));                       
            }       
    }
    
    
    private void handleCurrentLocation(XMLDom xmlParser, Asset__c asst){
            XMLDom.Element curLocation = xmlParser.getElementByTagName('currentLocation');  
            if(curLocation!=null){
                    //asst.Latitude__c = curLocation.getValue('latitude');
                    //asst.Longitude__c = curLocation.getValue('longitude');
                    asst.Location__c = curLocation.getValue('address');
            }       
    }
    
    private void handleCurrentTamperLevel(XMLDom xmlParser, Asset__c asst){
            XMLDom.Element curTampLevel = xmlParser.getElementByTagName('currentTamperLevel');
            if(curTampLevel!=null){
                    String tamplevel = curTampLevel.getValue('level');                   
                    if (tamplevel == 'Off'){
                        asst.Current_Tamper_Level__c = tamplevel;
                    } else {
                        tamplevel = tamplevel.replaceAll('[^0-9]','');                        
                        asst.Current_Tamper_Level__c = 'TamperLevel' +  tamplevel;                          
                    }              
                                            
                    convertVLTimeStamp(curTampLevel.getAttribute('timestamp'));                 
                    asst.Tamper_Level_Timestamp__c = GMTDate;                           
            }       
    }
    
    
    private void handleConfiguredTamperLevel(XMLDom xmlParser, Asset__c asst){
            XMLDom.Element confTampLevel = xmlParser.getElementByTagName('configuredTamperLevel');
            if(confTampLevel!=null){
                    String tamplevel = confTampLevel.getValue('level');                    
                    if (tamplevel == 'Off'){
                        asst.Tamper_Level__c = tamplevel;
                    }
                    else{
                        tamplevel = tamplevel.replaceAll('[^0-9]','');                        
                        asst.Tamper_Level__c = 'TamperLevel' +  tamplevel;                          
                    }
                              
                    asst.Pending_Tamper_Level_Status__c = 'Configured';
                    convertVLTimeStamp(confTampLevel.getAttribute('timestamp'));                    
                    asst.Tamper_Level_TimeStamp__c = GMTDate;                        
            }       
    }
        
    private void handlePendingTamperLevel(XMLDom xmlParser, Asset__c asst){
            XMLDom.Element pendTampLevel = xmlParser.getElementByTagName('pendingTamperLevel');
            if(pendTampLevel!=null){
                    String tamplevel = pendTampLevel.getValue('level');
                    if (tamplevel == 'Off'){
                        asst.Tamper_Level__c = tamplevel;
                    }
                    else{
                        tamplevel = tamplevel.replaceAll('[^0-9]','');                        
                        asst.Tamper_Level__c = 'TamperLevel' +  tamplevel;                          
                    }                                  
                    asst.Pending_Tamper_Level_Status__c = 'Pending';
                    convertVLTimeStamp(pendTampLevel.getAttribute('timestamp'));                    
                    asst.Tamper_Level_TimeStamp__c = GMTDate;                        
            }       
    }
    
    private void handleCurrentStartMode(XMLDom xmlParser, Asset__c asst){
            XMLDom.Element curStartMode = xmlParser.getElementByTagName('currentStartMode');
            if(curStartMode!=null){
                    asst.Current_Start_Mode__c = curStartMode.getValue('startMode');                    
                    convertVLTimeStamp(curStartMode.getAttribute('timestamp'));                 
                    asst.Start_Mode_TimeStamp__c = GMTDate;
                    
                    //Clear pending start mode only if there is not a schedule in place
                    if (asst.Schedule_Command__c == null){
                        asst.Start_Mode__c = null;                
                    }
            }
            else{
                asst.Current_Start_Mode__c = null;
            }       
    }


    private void handleConfiguredStartMode(XMLDom xmlParser, Asset__c asst){
            XMLDom.Element confStartMode = xmlParser.getElementByTagName('configuredStartMode');
            if(confStartMode!=null){                    
                    system.debug('Configured!');                    
                    //Don't overwrite pending start mode if there is a schedule in place
                    if (asst.Schedule_Command__c == null){
                        asst.Start_Mode__c = confStartMode.getValue('startMode');
                        asst.Pending_Start_Mode_Status__c = 'Configured';
                        convertVLTimeStamp(confStartMode.getAttribute('timestamp'));                    
                        asst.Start_Mode_TimeStamp__c = GMTDate;                     
                    }
                                            
            }
    }
    
    private void handlePendingStartMode(XMLDom xmlParser, Asset__c asst){
            XMLDom.Element PendStartMode = xmlParser.getElementByTagName('pendingStartMode');
            if(PendStartMode!=null){                
                //Don't overwrite pending start mode if there is a schedule in place
                if (asst.Schedule_Command__c == null){
                    asst.Start_Mode__c = PendStartMode.getValue('startMode'); 
                    asst.Pending_Start_Mode_Status__c = 'Pending';
                    convertVLTimeStamp(PendStartMode.getAttribute('timestamp'));                    
                    asst.Start_Mode_TimeStamp__c = GMTDate;
                }    
            }
    }
    
    private DateTime convertVLTimeStamp(string vlTimeStamp){
        if (vltimeStamp == null){
            return null;
        }
        
        //Convert the VL timestamp to the SF format
        //VL Format: 2011-07-08T14:36:18 or 2011-07-12T16:31:26.5595517Z
        //SF Format: 7/5/2011 10:12 AM            
        
        string[] timeStampSplit = vlTimeStamp.split('T');    //Split the time and Date
        string[] dateSplit = timeStampSplit[0].split('-');   //Split the year/month/day                 
        string[] timeSplit = timeStampSplit[1].split(':');   //Split the hour/min/second
                    
        //Assemble Date           
        integer year = integer.valueOf(dateSplit[0]);
        integer month = integer.valueOf(dateSplit[1]);
        integer day = integer.valueOf(dateSplit[2]);
            
                        
        //Assemble Time (don't bother with seconds)
        integer hour = integer.valueOf(timeSplit[0]);
        integer minute = integer.valueOf(timeSplit[1]);            
     
        //Use global GMT date variable to store it (if you use a regular dateTime, it assumes local user time)               
        GMTDate = dateTime.newInstanceGMT(year, month, day, hour, minute, 0);
        return GMTDate;
    }    

}