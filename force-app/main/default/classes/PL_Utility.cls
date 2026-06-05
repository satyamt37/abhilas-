/**
 * PL_Utility
 * Utility class for ProductLink (PL) MMT operations including:
 * - Asset command issuance (tamper levels, start modes)
 * - Telematics data retrieval and updates
 */
public with sharing class PL_Utility {
    public static string EQUALS = 'equals';
    public static string CONTAINS = 'contains';
    
    public static string getAssetRecordTypeId(string recordType){
        Map<String,Schema.RecordTypeInfo> recordTypes = new Map<String,Schema.RecordTypeInfo>();
        recordTypes = Asset__c.sObjectType.getDescribe().getRecordTypeInfosByName();
        return recordTypes.get(recordType).getRecordTypeId();
    }
    
    public static string getManagedRecordTypeId(){
        return getAssetRecordTypeId('Managed');
    }
    
    public static string getNonVLRecordTypeId(){
        return getAssetRecordTypeId('Non-VisionLink');
    }
    
    public static string getUnManagedRecordTypeId(){
        return getAssetRecordTypeId('Unmanaged');
    }
    
    public static string getCountryCode(string sourceDatabase){
        //Grab the first 2 letters from source database 
        string countryCode = sourceDatabase;
        return countryCode.substring(0, 2).touppercase();
    }
    
    
    public static string[] getPLAdminEmails(string country,Map<Id,String> assertMap){  
        string[] emailList;    
        system.debug ('country'+country);
        
        list <PL_CountrySettings__c> vals = PL_CountrySettings__c.getall().values();
        vals.sort();
        
        for (PL_CountrySettings__c con: vals) {
            if (con.name.equalsIgnoreCase(country)){
                string emails = con.Country_Representative_Emails__c;
                emailList = emails.split(',');
                
                system.debug ('emailList '+emailList );
                
            }
        }
        
        list<String> assetList = new list<String>(); 
        system.debug ('assetList '+assetList );
        
        List<Messaging.SingleEmailMessage> mails= new List<Messaging.SingleEmailMessage>();
        system.debug('mails '+mails);
        String asstid='';
        String asstserial ='';
        for(id id:assertMap.keyset()){
            asstid = asstid+id + ', '; 
            
        }   
        
        for(String val: assertMap.values()) { 
            asstserial = asstserial  +val+ ', ';  
        }
        system.debug('asstserial  ='+asstserial);
        
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        
        List<String> UserEmail = emailList;   
        system.debug('UserEmail ' + UserEmail );     
        
        String[] toAddresses = UserEmail;
        mail.setToAddresses(toAddresses );
        
        mail.setSubject('ProductLink: Registered Assets');
        mail.setSaveAsActivity(false);
        string msg = 'The following FPD Machine Management Tool connected machines are registered in Salesforce. <br><br>';
        
        mail.setHTMLBody(msg + 'Asset Name = ' + asstserial + 'Asset ID= ' + asstid+ '<br><br>');
        system.debug('assertMap'+assertMap);
        system.debug('asstserial  '+asstserial);
        
        mails.add(mail);
        
        Messaging.sendEmail(mails);
        
        return emailList;
    }
    
    public static list<string> getChinaSUEmails(){
        List<String> userList = new List<String>();    
        List<String> UserEmail = new List<String>();
        Group g = [SELECT (select userOrGroupId from groupMembers) FROM group WHERE developername = 'CCFL_VisionLink_SU_Alerts' WITH SECURITY_ENFORCED]; 
        for (GroupMember gm : g.groupMembers) {        
            userList.add(gm.userOrGroupId);
        }    
        User[] usr = [SELECT email FROM user WHERE id IN :userList and isactive = true WITH SECURITY_ENFORCED];    
        for(User u : usr) {        
            UserEmail.add(u.email);
        }
        return UserEmail;
    }
    
    // issueStartCmd 
    // for when we want to issue to only one asset
    public static GC_Utility.DetailedResponse issueStartCmd(String access_token, Asset__c asst, String plStartMode){
        GC_Utility.DetailedResponse dResp;
        List<Asset__c> asstList = new List<Asset__c>();
        asstList.add(asst);
        dResp = issueCmd(access_token, asstList, null, plStartMode)[0];
        return dResp;
    }

    // issueTamperCmd 
    // for when we want to issue to only one asset
    public static GC_Utility.DetailedResponse issueTamperCmd(String access_token, Asset__c asst, String plTamperLevel){
        GC_Utility.DetailedResponse dResp;
        List<Asset__c> asstList = new List<Asset__c>();
        asstList.add(asst);
        dResp = issueCmd(access_token, asstList, plTamperLevel, null)[0];
        return dResp;
    }
    
        /*
     * issueCmd()
     *@param plTamperLevel - the value to set
	 *@param plTamperLevel - the value to set
	 *@return DetailedResponse - the response
	 *
	 * Handle a few things:
	 * 	1. Call out to issue the command
	 *  2. Save the location Id of the response
	 *  3. Let the calling method figure out how to update and write Managed Asset history
     */
    public static List<GC_Utility.DetailedResponse> issueCmd(String access_token, List<Asset__c> asstList, String plTamperLevel, String plStartMode){
        system.debug('plStartMode::' +plStartMode);
       List<PL_MMT_Setting__mdt> setList = [SELECT PL_OAAdapterID__c, PL_OAClientID__c, PL_OAloginUri__c, PL_OARedirectURI__c, 
                                             PL_OAResponseType__c, PL_OAuthURI__c,PL_ODSContentType__c,PL_ODSStatusURI__c,
                                             PL_CmdMsgURL__C, PL_CmdMsgContentType__C
                                             FROM PL_MMT_Setting__mdt 
                                             WHERE DeveloperName='Default_MMT_Setting' WITH USER_MODE
                                             LIMIT 1];
        PL_MMT_Setting__mdt cmdtSettings = setList[0];
        
        List<GC_Utility.DetailedResponse> responses =  new List<GC_Utility.DetailedResponse>();
        GC_Utility.DetailedResponse dResp;
        String namedCred   = 'callout:GISTelematic_FPDMMT_CCDSOAuth'; // still services.cat.com
        String commandsURI = cmdtSettings.PL_CmdMsgURL__C;
        String urlstr = namedCred + commandsURI;
        String contentType = cmdtSettings.PL_CmdMsgContentType__C;
		String reqBody; 
        
        Http http = new Http();
		HttpRequest req = new HttpRequest();
        HTTPResponse res;  
        req.setEndpoint(urlstr);        
        req.setMethod('POST');
        req.setHeader('Content-Type', contentType);
        req.setTimeout(120000);
        
		System.debug('URL=' + urlstr);
        
        for(Asset__c asst : asstList){
            if(String.isEmpty(asst.SerialNumber__c)){
                continue;
            }
            
            reqBody = null;
            if(plTamperLevel != null){
            	reqBody = writeCmdXML(asst.SerialNumber__c, plTamperLevel, null);    
            }else if(plStartMode != null){
                reqBody = writeCmdXML(asst.SerialNumber__c, null, plStartMode);
            }
            system.debug('XML Body: ' +reqBody);
            req.setBody(reqBody);
            system.debug('req::' +req);
            try {
               res = http.send(req);
                
               system.debug('res::' +res);

            } catch (System.CalloutException e) {
                System.debug('Callout error: ' + e);
                System.debug(res.toString());
            }
            
            dResp = new GC_Utility.DetailedResponse();
            if(res.getStatusCode() == 201){
				dResp.isSuccess = true;
                if(plTamperLevel != null){
                    // depend on new line to know where to break screen message.
                	dResp.message = Label.PL_TamperSuccess + '\n' + res.getHeader('Location'); 
                } else if(plStartMode != null){
                	dResp.message = Label.PL_StartSuccess + '\n' + res.getHeader('Location'); 
                }

            } else {
				dResp.isSuccess = false;
                if(plTamperLevel != null){
                	dResp.message = Label.PL_TamperFailed + res.getStatusCode() + ' ' + res.getStatus();
                } else if(plStartMode != null){
					dResp.message = Label.PL_StartFailed + res.getStatusCode() + ' ' + res.getStatus();
                }
              	System.debug('dResp error: '  + dResp.message);
                System.debug('dResp error: '  + res.getBody());
            }
            responses.add(dResp);
        }

        return responses;
    }

    /*
     * issueCmd()
     *@param plTamperLevel - the value to set
	 *@param plTamperLevel - the value to set
	 *@return DetailedResponse - the response
	 *
	 * Handle a few things:
	 * 	1. Call out to issue the command
	 *  2. Save the location Id of the response
	 *  3. Let the calling method figure out how to update and write Managed Asset history
     */
    public static Map<Id, GC_Utility.DetailedResponse> issueCmd(String access_token, List<Asset__c> asstList, String command){
       List<PL_MMT_Setting__mdt> setList = [SELECT PL_OAAdapterID__c, PL_OAClientID__c, PL_OAloginUri__c, PL_OARedirectURI__c, 
                                             PL_OAResponseType__c, PL_OAuthURI__c,PL_ODSContentType__c,PL_ODSStatusURI__c,
                                             PL_CmdMsgURL__C, PL_CmdMsgContentType__C
                                             FROM PL_MMT_Setting__mdt 
                                             WHERE DeveloperName='Default_MMT_Setting' WITH USER_MODE
                                             LIMIT 1];
        PL_MMT_Setting__mdt cmdtSettings = setList[0];
        
        Map<Id, GC_Utility.DetailedResponse> responses =  new Map<Id, GC_Utility.DetailedResponse>();
        GC_Utility.DetailedResponse dResp;
        String namedCred   = 'callout:GISTelematic_FPDMMT_CCDSOAuth'; // still services.cat.com
        String commandsURI = cmdtSettings.PL_CmdMsgURL__C;
        String urlstr = namedCred + commandsURI;
        String contentType = cmdtSettings.PL_CmdMsgContentType__C;
		String reqBody;
        String tamperStr;
        String startStr;
        
        switch on command {
            when 'Off'{ tamperStr = 'Off'; startStr = null;}
            when 'Level_1','TamperResistanceLevel1'{ tamperStr = 'TamperResistanceLevel1'; startStr = null;}
            when 'Level_2','TamperResistanceLevel2'{ tamperStr = 'TamperResistanceLevel2'; startStr = null;}
            when 'Level_3','TamperResistanceLevel3'{ tamperStr = 'TamperResistanceLevel3'; startStr = null;}
            
            when 'Normal','NormalOperation'{ startStr = 'NormalOperation'; tamperStr = null;}
            when 'Derate'{ startStr = 'Derate'; tamperStr = null;}
            when 'Disable'{ startStr = 'Disable'; tamperStr = null;}
            when else { startStr = null; tamperStr = null;}
        }
        
        Http http = new Http();
		HttpRequest req = new HttpRequest();
        HTTPResponse res;  
        req.setEndpoint(urlstr);        
        req.setMethod('POST');
        req.setHeader('Content-Type', contentType);
        req.setTimeout(120000);
        
		System.debug('URL=' + urlstr);
        
        for(Asset__c asst : asstList){
            if(String.isEmpty(asst.SerialNumber__c)){
                continue;
            }
            
            reqBody = null;
            if(tamperStr != null){
            	reqBody = writeCmdXML(asst.SerialNumber__c, tamperStr, null);    
            }else if(startStr != null){
                reqBody = writeCmdXML(asst.SerialNumber__c, null, startStr);
            }
            
            req.setBody(reqBody);
            try {
	              res = http.send(req);
            } catch (System.CalloutException e) {
                System.debug('Callout error: ' + e);
                System.debug(res.toString());
            }
            
            dResp = new GC_Utility.DetailedResponse();
            if(res.getStatusCode() == 201){
				dResp.isSuccess = true;
                if(tamperStr != null){
                    // depend on new line to know where to break screen message.
                	dResp.message = Label.PL_TamperSuccess + '\n' + res.getHeader('Location'); 
                } else if(startStr != null){
                	dResp.message = Label.PL_StartSuccess + '\n' + res.getHeader('Location'); 
                }

            } else {
				dResp.isSuccess = false;
                if(tamperStr != null){
                	dResp.message = Label.PL_TamperFailed + res.getStatusCode() + ' ' + res.getStatus();
                } else if(startStr != null){
					dResp.message = Label.PL_StartFailed + res.getStatusCode() + ' ' + res.getStatus();
                }
              	System.debug('dResp error: '  + dResp.message);
                System.debug('dResp error: '  + res.getBody());
            }
            responses.put(asst.Id, dResp);
        }
        return responses;
    }        

    /*
     *   writeCmdXML()
     * 		Take care of building the XML string to send. Note the asset uID string format is 
     * 		strictly-checked. Requires 0-F and is segmented like 00000000-0000-0000-0000-000000000000. 
     * 		The actual value is not checked. 
     * 		The date is a particular format as well.
     *@param serial - the asset serial number. Need right(8) because GIS only uses 8.
     *				Take care to have serialToBlob be 8 characters exactly so it converts to 
	 *				hex for the auId properly.
	 *@param tamperLevel - the tamper level to set if that's the call we're issuing.
	 *@param startMode - the start mode to set if that's the command we're issuing.
	 *@returns response -  the String representation of the XML payload for the command.
     */
    public static String writeCmdXML(String serial, String tamperLevel, String startMode){
        String response;
        String serialToBlob = serial;
        serialToBlob = serialToBlob.right(8);		 // in case we get a long serial
        Blob serialBlob = Blob.valueOf(serialToBlob.leftPad(8, '0'));  // in case we get a short serial
        String encodedSerial = System.EncodingUtil.convertToHex(serialBlob);
        
        String auidSerial = encodedSerial.substring(0, 4) + '-' + encodedSerial.substring(4, encodedSerial.length());
        Datetime now = Datetime.now();
        String timeStr = now.formatGmt('yyyy-MM-dd\'T\'HH:mm:ss.SSSSSS');
        String auidStr = now.formatGmt('yyyy') + now.formatGmt('MMdd') + '-' + now.formatGmt('SSSS') + '-0000-' + auidSerial;
        String tamperStr;
        String startStr;
        Xmlstreamwriter xw; 
        
        switch on tamperLevel{
            when 'Off'{ tamperStr = 'Off'; }
            when 'Level_1','TamperResistanceLevel1'{ tamperStr = 'TamperResistanceLevel1'; }
            when 'Level_2','TamperResistanceLevel2'{ tamperStr = 'TamperResistanceLevel2'; }
            when 'Level_3','TamperResistanceLevel3'{ tamperStr = 'TamperResistanceLevel3'; }
            when else { tamperStr = null; }
        }
        
        switch on startMode{
            when 'Normal'{ startStr = 'NormalOperation'; }
            when 'Derate'{ startStr = 'Derate'; }
            when 'Disable'{ startStr = 'Disable'; }
            when else { startStr = null; }
        }
        
        xw = new Xmlstreamwriter();
        xw.writeStartDocument('utf-8','1.0');
        xw.writeStartElement(null, 'Message', null);
        xw.writeDefaultNamespace('http://www.myvisionlink.com/TelematicsData/Outbound');
        xw.writeNamespace('xsd', 'http://www.w3.org/2001/XMLSchema');
        xw.writeNamespace('xsi', 'http://www.w3.org/2001/XMLSchema-instance');
        xw.writeStartElement(null, 'Header', null);
        xw.writeStartElement(null, 'Destination', null);
        
        xw.writeStartElement(null, 'Asset', null);
        xw.writeStartElement(null, 'AssetUid', null);
        xw.writeCharacters(auidStr);
        xw.writeEndElement(); // end AssetUid
        xw.writeStartElement(null, 'MakeCode', null);
        xw.writeCharacters('CAT'); // always CAT for now
        xw.writeEndElement(); // end MakeCode
        xw.writeStartElement(null, 'SerialNumber', null);
        xw.writeCharacters(serialToBlob);
        xw.writeEndElement(); // end SerialNumber
        xw.writeEndElement(); // end Asset
        xw.writeEndElement(); // end Destination
        
        xw.writeStartElement(null, 'TimestampUtc', null);
        xw.writeCharacters(timeStr); 
        xw.writeEndElement(); // end TimestampUTC
        xw.writeEndElement(); // end Header
        xw.writeStartElement(null, 'Blocks', null);
        
        if(tamperStr != null){
            xw.writeStartElement(null, 'TamperLevelConfiguration', null);
            xw.writeStartElement(null, 'TamperLevel', null);
            xw.writeCharacters(tamperStr);
            xw.writeEndElement(); // end TamperLevel
            xw.writeEndElement(); // end TamperLevelConfiguration
        } else if(startStr != null){
            xw.writeStartElement(null, 'StartModeConfiguration', null);
            xw.writeStartElement(null, 'StartMode', null);
            xw.writeCharacters(startStr);
            xw.writeEndElement(); // end StartMode
            xw.writeEndElement(); // end StartModeConfiguration
        }    
        xw.writeEndElement(); // end Blocks
        xw.writeEndElement(); // end Message
        xw.writeEndDocument();
        
        response = xw.getXmlString();
        xw.close();
        System.debug('XML is: ' + response);
        return response;
    }
    
    public static String getUserVLAccess(){
        User usr = [SELECT VisionLink_Access__c FROM User WHERE Id= :UserInfo.getUserId() WITH SECURITY_ENFORCED];
        return usr.VisionLink_Access__c;
    }
    
    public static void updateAssetStatus(String access_token, Asset__c asset) {
        asset = retrieveTelematicsData(access_token, asset);
        asset = retrieveAssetStartModeConfig(access_token, asset);
        if(Schema.sObjectType.Asset__c.isUpdateable())
            Database.update(asset, true, AccessLevel.SYSTEM_MODE);
    }
    
    public static Asset__c retrieveTelematicsData(String access_token, Asset__c asset) {
		system.debug('ASSET IS: ' + asset);
        List<PL_MMT_Setting__mdt> setList =[SELECT PL_TelematicAsstURL__c, PL_TelematicAsstContent__c, PL_TelematicAsstAccept__c, PL_CCDSConfigURL__c,
                                            PL_CCDSConfigContent__c, PL_CCDSConfigAccept__c, PL_CCDSAcceptType__c, PL_CCDSSubscriptionKey__c
                                            FROM PL_MMT_Setting__mdt 
                                            WHERE DeveloperName='Default_MMT_Setting' WITH USER_MODE
                                            LIMIT 1];
        PL_MMT_Setting__mdt cmdtSettings = setList[0];
     
        // call telematics data API
        String namedCred 		= 'callout:GISTelematic_FPDMMT_CCDSOAuth';
        String urlToCall    	= cmdtSettings.PL_TelematicAsstURL__c;
        String contentType 		= cmdtSettings.PL_TelematicAsstContent__c;
        String acceptType  		= cmdtSettings.PL_CCDSConfigAccept__c;
        String serial = asset.serialnumber__c.right(8); 
        String endpoint = namedCred + urlToCall + '?serialNumber=' + serial;
        
        HttpRequest req1 = new HttpRequest();
        req1.setEndpoint(endpoint);
        req1.setMethod('GET');
        req1.setTimeout(120000); 
        req1.setHeader('Content-Type', contentType);
        req1.setHeader('Accept', acceptType);
        
        Http http1 = new Http();
        HTTPResponse res1;
        
        try {
            System.debug('REQ=' + req1);
            res1 = http1.send(req1);
            System.debug('++HTTP res1:'  + res1 );
        }
        catch (System.CalloutException e) {
            System.debug('Callout error: ' + e);
            System.debug(res1.toString());
        }
        
        if (res1 != null) {
            if (res1.getStatusCode() == 200) {
                Double serviceMeterReading;
                DateTime lastReportedTime;
                DateTime hourMeterTimestamp;
                Datetime timestamp;	// generic for conversion
				String timeStr;		// generic for conversion
                String engineStatus;
                String jsonStr1 = res1.getBody();

                AssetTelematicsDataWrapper result = 
                    (AssetTelematicsDataWrapper) JSON.deserialize(jsonStr1, AssetTelematicsDataWrapper.class);

				System.debug('+res engineStatus: ' + result.assets[0].engineStatus);                
                System.debug('+res serviceMeterReading: ' + result.assets[0].serviceMeterReading);
                System.debug('+res serviceMeterReadingTime: ' + result.assets[0].serviceMeterReadingTime);
                System.debug('+res lastReportedTime: ' + result.assets[0].lastReportedTime);
                                
                engineStatus = result.assets[0].engineStatus;
                serviceMeterReading = Double.valueOf(result.assets[0].serviceMeterReading);
				                                
                timeStr = result.assets[0].serviceMeterReadingTime;
                timeStr = timeStr.substringBefore('.');
                timeStr = timeStr.replace('T', ' ');
                hourMeterTimestamp = Datetime.valueOfGMT(timeStr);	// reuse the generic variable
                
                timeStr = result.assets[0].lastReportedTime;
                timeStr = timeStr.substringBefore('.');
                timeStr = timeStr.replace('T', ' '); 
                lastReportedTime = Datetime.valueOfGMT(timeStr); // reuse the generic variable

                asset.Current_Hours__c = serviceMeterReading;					
                asset.PL_hourMeterTimestamp__c = hourMeterTimestamp;                    
                asset.PL_CurrentStatus__c = engineStatus + '';
                asset.PL_Machine_Status_TimeStamp__c = Datetime.valueOf(lastReportedTime);
                asset.Longitude__c = result.assets[0].longitude; // ALM2676
                asset.Latitude__c =  result.assets[0].latitude;
                asset.Location__c =  result.assets[0].address; //result.assets[0].extendedAddress.address; ALM                                
            }           
        }
        return asset;
    }

    public class AssetTelematicsDataWrapper { //You can name this whatever you want.
        public List<AssetTelematicsData> assets; //Requires this variable name comes EXACTLY from the JSON. 
        public String totalCount;
        public String next;
        public AssetTelematicsDataWrapper(){}
    }
    
    public class AssetTelematicsData { // You can name this whatever you want.
        // note some fields omitted
        public String assetKey;
        public String make;
        public String serialNumber;
        public String model;
        public String serviceMeterReading;
        public String serviceMeterReadingTime;
        public String latitude;
        public String longitude;
        public String locationsTime;
        public String address;
        public String engineStatus;
        public String lastReportedTime;
        public ExtendedAddressData extendedAddress;
        public String self;
        public AssetTelematicsData(){}
    }
    
    public class ExtendedAddressData {
        public String address;
        public String city;
        public ExtendedAddressData(){}
    }
    
    public static Asset__c retrieveAssetStartModeConfig(String access_token, Asset__c asset) {
        system.debug('ASSET IS: ' + asset);

        List<PL_MMT_Setting__mdt> setList =[SELECT PL_TelematicAsstURL__c, PL_TelematicAsstContent__c, PL_TelematicAsstAccept__c, PL_CCDSConfigURL__c,
                                            PL_CCDSConfigContent__c, PL_CCDSConfigAccept__c, PL_CCDSAcceptType__c, PL_CCDSSubscriptionKey__c
                                            FROM PL_MMT_Setting__mdt 
                                            WHERE DeveloperName='Default_MMT_Setting' WITH USER_MODE
                                            LIMIT 1];
        PL_MMT_Setting__mdt cmdtSettings = setList[0];
        
        // call start mode config API
        String namedCred = 'callout:GISTelematic_FPDMMT_CCDSOAuth';
        String urlToCall = cmdtSettings.PL_CCDSConfigURL__c;
        String contentType = cmdtSettings.PL_CCDSConfigContent__c;
        String acceptType = cmdtSettings.PL_CCDSConfigAccept__c;
        String serial = asset.serialnumber__c.right(8); 
        String endpoint = namedCred + urlToCall + '?serialNumber=' + serial;
        
        HttpRequest req2 = new HttpRequest();
        req2.setEndpoint(endpoint);
        req2.setMethod('GET');
        req2.setTimeout(120000); 
        req2.setHeader('Content-Type', contentType);
        req2.setHeader('Accept', acceptType);
        
        Http http2 = new Http();
        HTTPResponse res2;
        
        try {
            System.debug('REQ=' + req2);
            res2 = http2.send(req2);
            System.debug('++HTTP res2:'  + res2 );
        }
        catch (System.CalloutException e) {
            System.debug('Callout error: ' + e);
            System.debug(res2.toString());
        }
        
        if (res2 != null) {
            if (res2.getStatusCode() == 200) {
                Datetime timestamp; // generic for conversion
                String timeStr;	    // generic for conversion
                String tamperLevelDescription;
                String startModeDescripiton;
                String jsonStr2 = res2.getBody();
                jsonStr2 = jsonStr2.replace('"time":', '"timex":'); // time is a reserved word in Apex
                
                AssetStartModeConfigWrapper result = 
                    (AssetStartModeConfigWrapper) JSON.deserialize(jsonStr2, AssetStartModeConfigWrapper.class);
                
                System.debug('++res time: ' + result.assetStartModeConfigurations[0].timex);
                System.debug('++res startModeDescripiton: ' + result.assetStartModeConfigurations[0].startModeDescripiton);
                System.debug('++res tamperLevelDescription: ' + result.assetStartModeConfigurations[0].tamperLevelDescription);
                
                startModeDescripiton = result.assetStartModeConfigurations[0].startModeDescripiton;
                tamperLevelDescription = result.assetStartModeConfigurations[0].tamperLevelDescription;
                timeStr = result.assetStartModeConfigurations[0].timex;
                timeStr = timeStr.substringBefore('.');
                timeStr = timeStr.replace('T', ' ');
                timestamp = Datetime.valueOfGMT(timeStr);
                
                asset.PL_Start_Mode_TimeStamp__c = timestamp;
                asset.PL_Tamper_Level_Timestamp__c = timestamp;
                asset.PL_Current_Tamper_Level__c = tamperLevelDescription + '';
                asset.PL_Current_Start_Mode__c = startModeDescripiton + '';
            }            
        }
        return asset;
	}
    
    public class AssetStartModeConfigWrapper { //You can name this whatever you want.
        public List<AssetStartModeConfig> assetStartModeConfigurations; //Requires this variable name comes EXACTLY from the JSON. 
        public String totalCount;
        public String next;
        public AssetStartModeConfigWrapper(){}
    }
    
    public class AssetStartModeConfig { // You can name this whatever you want.
        // note some fields omitted
        public String id;
        public String make;
        public String serialNumber;
        public String assetKey;
        public String model;
        public String startModeId;
        public String startModeDescripiton;
        public String startModeSourceId;
        public String startModeSourceDescripiton;
        public String tamperLevelId;
        public String tamperLevelDescription;
        public String tamperLevelSourceId;
        public String tamperLevelSourceDescription;
        public String timex;    // time is a reserved word in apex
        public String self;
        public AssetStartModeConfig(){}
    }
    
    public static void retrievePasscode(String access_token, Asset__c asst) {
        system.debug('ASSET IS: ' + asst);
        
        List<PL_MMT_Setting__mdt> setList = [SELECT PL_ODSContentType__c,PL_ODSStatusURI__c,PL_ODSAcceptType__c
                                             FROM PL_MMT_Setting__mdt 
                                             WHERE DeveloperName='Default_MMT_Setting' WITH USER_MODE
                                             LIMIT 1];
        PL_MMT_Setting__mdt cmdtSettings = setList[0];
        // call financingStatus API
        String namedCred    = 'callout:GISTelematic_FPDMMT_ODSOAuth';
        String odsStatusURI = cmdtSettings.PL_ODSStatusURI__c;
        String contentType  = cmdtSettings.PL_ODSContentType__c;
        String acceptType   = cmdtSettings.PL_ODSAcceptType__c;        
        String vMake = 'CAT'; // for now it's always CAT
        String serial = asst.serialnumber__c.right(8); //Chetts1 ALM 2625 
        String endpoint = namedCred + odsStatusURI + '?make=' + vMake +'&serialNumber=' + serial;
                
        HttpRequest req = new HttpRequest();
        req.setEndpoint(endpoint);
        req.setMethod('GET');
        req.setTimeout(120000); //Chetts1 ALM 2625
        req.setHeader('Content-Type', contentType);
        req.setHeader('Accept', acceptType);
        System.debug('URL=' + req.getEndpoint());
        System.debug('REQ=' + req);
        
        Http http = new Http();
        HTTPResponse res = new HTTPResponse();
        
        try {
            res = http.send(req); 
        } catch (System.CalloutException e) {
            System.debug('Callout error: ' + e);
            System.debug(res.toString());
        }
        
        if (res != null) {         
            System.debug('status' + res.getStatusCode());
            if(res.getStatusCode() == 200){
                // got some valid response. May or may not have a passcode though
                CatFinancedAssetsListWrapper result = 
                    (CatFinancedAssetsListWrapper)JSON.deserialize(res.getBody(), CatFinancedAssetsListWrapper.class);
                
                asst.pl_keyless_passcode__c = result.catFinancedAssetsList[0].passCode;
                asst.PL_Passcode_Retrieved__c = System.Datetime.now();
                asst.PL_Passcode_Status__c = result.catFinancedAssetsList[0].status +  
                    (result.catFinancedAssetsList[0].reason == null ? '' : '; ' + result.catFinancedAssetsList[0].reason);
                // avoid showing the string "null". Instead, show empty string if this is the case.
            } else {
                // else give a hint we had an issue
                asst.PL_Passcode_Retrieved__c = System.Datetime.now();
                asst.PL_Passcode_Status__c = 'Failed: ' + res.getStatus();
                System.debug('Error in callout: ' + res.getStatus());
                System.debug(res.toString());
            }
            
            // save something either way
            if(Schema.sObjectType.Asset__c.isUpdateable()){
            	Database.SaveResult dsr = Database.update(asst, true, AccessLevel.SYSTEM_MODE);
            	System.debug('database result:' + dsr.id + ': ' + dsr.success + '; ' + dsr.errors);
            }
        }
    }
    
    public static CatFinancedAssetsListWrapper parseFinancingStatusResponse(String jsonStr){
        //https://salesforce.stackexchange.com/a/9329
        if(jsonStr == null){
            System.debug('jsonStr is null so cannot proceed');
            return null;
        } else {
            System.debug('jsonStr: ' + jsonStr);
            CatFinancedAssetsListWrapper result = 
                (CatFinancedAssetsListWrapper)JSON.deserialize(jsonStr, CatFinancedAssetsListWrapper.class);
            
            System.debug('the wrapper contains: ' + result);
            return result; 
        }
    }
    
    public class CatFinancedAssetsListWrapper { //You can name this whatever you want.
        public List<CatFinancedAsset> catFinancedAssetsList; //Requires this variable name comes EXACTLY from the JSON. 
        public CatFinancedAssetsListWrapper(){}
    }
    
    public class CatFinancedAsset { // You can name this whatever you want.
        public String make;
        public String serialNumber;
        public String catFinanced;
        public String passCode;
        public String status;
        public String reason;
        public CatFinancedAsset(){}
    }
    
    public static GC_Utility.DetailedResponse issueShoulderTap(String access_token, Asset__c asst) {
       
        System.debug('Asset incoming to ST: ' + asst);        
        GC_Utility.DetailedResponse resp = new GC_Utility.DetailedResponse();
        
        List<PL_MMT_Setting__mdt> setList = [SELECT PL_CGW_URL__c, PL_CGW_APIKEY__c, PL_CGW_EQWAKE_URI__c
                                             FROM PL_MMT_Setting__mdt 
                                             WHERE DeveloperName='Default_MMT_Setting' WITH USER_MODE
                                             LIMIT 1];
	    PL_MMT_Setting__mdt cmdtSettings = setList[0];
        Managed_Asset_Histories__c hist;
        
        String namedCred    = 'callout:GISTelematic_FPDMMT_CCDSOAuth';
        String wakeURI = cmdtSettings.PL_CGW_EQWAKE_URI__c;     
        String vMake = 'CAT/'; // for now it's always CAT
        String serial = asst.serialnumber__c.right(8);
        String endpoint = namedCred + wakeURI + vMake + serial + '/wakeup';
        
        HttpRequest req = new HttpRequest();
        req.setEndpoint(endpoint);
        req.setMethod('POST');
        req.setTimeout(120000);
        
        System.debug('Named Cred: ' + namedCred);
        System.debug('URL=' + req.getEndpoint());
        System.debug('REQ=' + req);
        
        Http http = new Http();
        HTTPResponse res = new HTTPResponse();
        
        try {
            res = http.send(req); 
        } catch (System.CalloutException e) {
            System.debug('Callout error: ' + e);
            System.debug(res.toString());
        }
        
        if (res != null) {
            // if we got this far then always grab the status message
            ShoulderTapRespWrapper result = 
                	(ShoulderTapRespWrapper)JSON.deserialize(res.getBody(), ShoulderTapRespWrapper.class);
            resp.message = result.equipment[0].status_message;
            
            System.debug('status' + res.getStatusCode());
            if(res.getStatusCode() == 200){
                resp.isSuccess = true;
            } else {
                // else give a hint we had an issue
                resp.isSuccess = false;
                System.debug('Error in callout: ' + res.getStatus());
                System.debug(res.toString());
            }
        } else {
            resp.isSuccess = false;
            resp.message = 'null webservice result';
        }
        // always save a history
        hist = new Managed_Asset_Histories__c();
        hist.AssetID__c = asst.Id;
        hist.PL_Command_Type__c = 'Machine Wake Up';
        hist.PL_Command_Value__c = 'Wake Up';
        hist.PL_Scheduled__c = false;
        hist.PL_Email_Content_Text__c = 'Call wakeup by machine with result: ' + resp.message;
        hist.PL_Result__c = resp.isSuccess ? 'Success' : 'Failed';
        hist.PL_Failure__c = !resp.isSuccess; // isSuccess implies not failure
        hist.PL_Date__c = System.now();
        hist.User__c = UserInfo.getName();
        if(Schema.sObjectType.Managed_Asset_Histories__c.isCreateable())
        	Database.insert(hist, true, AccessLevel.SYSTEM_MODE);
        //return to the screen so we can see the message
        return resp;
    }
    
    public class ShoulderTapRespWrapper { //You can name this whatever you want.
        public List<ShoulderTapResp> equipment; //Requires this variable name comes EXACTLY from the JSON. 
        public ShoulderTapRespWrapper(){}
    }
    
    public class ShoulderTapResp { //You can name this whatever you want.
        public String eq_make;
        public String eq_sn;
        public String characterization;
        public String status_code;
        public String status_message;
        public ShoulderTapResp(){}
    }
    
	public static Map<Id, GC_Utility.DetailedResponse> cancelSchedules(Map<Id, Managed_Asset_Command__c> macsToCancel) {
        Map<Id, GC_Utility.DetailedResponse> respMap = new Map<Id, GC_Utility.DetailedResponse>();
        GC_Utility.DetailedResponse cancelResp;
        Map<Id, Managed_Asset_Histories__c> hMap = new Map<Id, Managed_Asset_Histories__c>();
        Managed_Asset_Histories__c hist;
        Managed_Asset_Command__c mac;
        String usrAccess = getUserVLAccess();
        
        for(Id idx : macsToCancel.keySet()){
        	cancelResp = new GC_Utility.DetailedResponse();
            //Make sure the user is actually allowed to delete
            if(usrAccess == null || Integer.valueOf(usrAccess) < 0){
				cancelResp.isSuccess = false;
            	cancelResp.message = 'User lacks VL permission to delete';
                respMap.put(idx, cancelResp);
                continue;
            } else {                                    
                cancelResp = new GC_Utility.DetailedResponse();
                cancelResp.isSuccess = true;
                cancelResp.message = '';
                respMap.put(idx, cancelResp);
                
    			// write some histories here
                mac = macsToCancel.get(idx);
                if(mac.Status__c != 'Completed'){
                    hist = new Managed_Asset_Histories__c();
                    hist.AssetID__c = mac.FPD_Asset__c;
                    hist.PL_Command_Type__c = 'Recall Command Schedule';
                    hist.PL_Command_Value__c = mac.Command__c + ' at ' + mac.Date__c;
                    hist.PL_Email_Content_Text__c = 'Schedule "' + mac.Name + '" was deleted by "' + UserInfo.getUserName() + 
                                                    '". It was a "' + mac.Command__c + '" for this time: ' + mac.Date__c; 
                    // TODO: Decide what a success or a failure looks like for a delete that hasn't happened yet
                    //hist.PL_Result__c = macSR.isSuccess() ? 'Success' : 'Failed';
                    //hist.PL_Failure__c = !macSR.isSuccess(); // isSuccess implies not failure
                    hist.PL_Date__c = System.now();
                    hist.User__c = UserInfo.getName();
                    hMap.put(idx, hist);
                } else {
                    // not going to write histories when the delete is because we ran as planned -- already have a history that it was issued.
                    continue;
                }
            }
        }        
		/*
        // How to pair the history insert results to the managed command schedule Ids?
        // // get the response that goes with a certain history insert
        // they both have the same command schedule id**
        List<Database.SaveResult> dsrList = Database.insert(hMap.values());
        for (Database.SaveResult dsr : dsrList){
            if( !dsr.isSuccess() ){
                hist = hMap.get();
                cancelResp = respMap.get();
                cancelResp.isSuccess = false;
                List<Database.Error> errList = dsr.getErrors();
                cancelResp.message += errList[0].getMessage();
                
            }
        }
		*/
        List<Database.SaveResult> dsrList = Database.insert(hMap.values(), true, AccessLevel.SYSTEM_MODE);
        return respMap;
    }
    
    public static GC_Utility.DetailedResponse issueTamperCmd(String access_token, Asset__c asst, String plTamperLevel, Datetime scheduleDate){
        
        GC_Utility.DetailedResponse tamperResp = new GC_Utility.DetailedResponse();
        Managed_Asset_Histories__c hist = new Managed_Asset_Histories__c();
		System.debug('+++ Tamper -- here is the pl_schedule value: ' + scheduleDate);
        
        if(scheduleDate != null){
            // schedule
            Managed_Asset_Command__c mac = new Managed_Asset_Command__c();
            List<Managed_Asset_Command__c> macL = new List<Managed_Asset_Command__c>();
            mac.FPD_Asset__c = asst.Id;
            mac.Command__c = plTamperLevel;
            mac.Date__c = scheduleDate;
            mac.Status__c = 'Scheduled';
            Database.SaveResult macSR;
            macSR = Database.insert(mac, true, AccessLevel.SYSTEM_MODE);
                        
            macL = [SELECT Id, Name, CreatedBy.Name FROM Managed_Asset_Command__c WHERE Id =: macSR.Id WITH USER_MODE LIMIT 1];
            
            hist.AssetID__c = asst.Id;
            hist.PL_Command_Type__c = 'Submit Tamper Level Schedule';
            hist.PL_Command_Value__c = plTamperLevel;
            hist.PL_Email_Content_Text__c = 'Schedule ' + macL[0].Name + ' written by ' + macL[0].CreatedBy.Name; 
            hist.PL_Result__c = macSR.isSuccess() ? 'Success' : 'Failed';
            hist.PL_Failure__c = !macSR.isSuccess(); // isSuccess implies not failure
            hist.PL_Date__c = System.now();
            hist.User__c = UserInfo.getName();
            
            tamperResp.isSuccess = macSR.isSuccess();
            tamperResp.message = 'Schedule ' + macL[0].Name + ' written by ' + macL[0].CreatedBy.Name;
		} else {
            // assume immediate/today command
            tamperResp = issueTamperCmd(null, asst, plTamperLevel);            
            hist.AssetID__c = asst.Id;
            hist.PL_Command_Type__c = 'Attempt to set Tamper Level';
            hist.PL_Command_Value__c = plTamperLevel;
            hist.PL_Email_Content_Text__c = tamperResp.message; // this will tell us the log location at CGW
            hist.PL_Result__c = tamperResp.isSuccess ? 'Success' : 'Failed';
            hist.PL_Failure__c = !tamperResp.isSuccess; // isSuccess implies not failure
            hist.PL_Date__c = System.now();
            hist.User__c = UserInfo.getName();
              
            if(tamperResp.isSuccess){
                asst.PL_Tamper_Level__c = plTamperLevel; // change the pending tamper field.
                if(Schema.sObjectType.Asset__c.isUpdateable())
                	Database.update(asst, true, AccessLevel.SYSTEM_MODE);
            }    
        }
        if(Schema.sObjectType.Managed_Asset_Histories__c.isCreateable())
        	Database.insert(hist, true, AccessLevel.SYSTEM_MODE);
        return tamperResp;    
    }
    
    public static GC_Utility.DetailedResponse issueStartCmd(String access_token, Asset__c asst, String plStartMode, Datetime scheduleDate){
		GC_Utility.DetailedResponse startResp = new GC_Utility.DetailedResponse();
        Managed_Asset_Histories__c hist = new Managed_Asset_Histories__c();
        //System.debug('+++ SM -- Here is the pl_schedule value: ' + scheduleDate);
        
        if(scheduleDate != null){ 
            if(plStartMode.contains('Normal')){
                plStartMode = 'NormalOperation';
            }
            // schedule
            Managed_Asset_Command__c mac = new Managed_Asset_Command__c();
            List<Managed_Asset_Command__c> macL = new List<Managed_Asset_Command__c>();
            mac.FPD_Asset__c = asst.Id;
            mac.Command__c = plStartMode;
            mac.Date__c = scheduleDate;
            mac.Status__c = 'Scheduled';
            Database.SaveResult macSR;
            macSR = Database.insert(mac, true, AccessLevel.SYSTEM_MODE);
                        
            macL = [SELECT Id, Name, CreatedBy.Name FROM Managed_Asset_Command__c WHERE Id =: macSR.Id WITH USER_MODE LIMIT 1];
            
            hist.AssetID__c = asst.Id;
            hist.PL_Command_Type__c = 'Submit Start Mode Schedule';
            hist.PL_Command_Value__c = plStartMode;
            hist.PL_Email_Content_Text__c = 'Schedule ' + macL[0].Name + ' written by ' + macL[0].CreatedBy.Name; 
            hist.PL_Result__c = macSR.isSuccess() ? 'Success' : 'Failed';
            hist.PL_Failure__c = !macSR.isSuccess(); // isSuccess implies not failure
            hist.PL_Date__c = System.now();
            hist.User__c = UserInfo.getName();
            
            startResp.isSuccess = macSR.isSuccess();
            startResp.message = 'Schedule ' + macL[0].Name + ' written by ' + macL[0].CreatedBy.Name;

		} else {
            // if scheduleDate is null then do an immediate assume now.  
            startResp = issueStartCmd(null, asst, plStartMode);            
            hist.AssetID__c = asst.Id;
            hist.PL_Command_Type__c = 'Attempt to set Start Mode';
            hist.PL_Command_Value__c = plStartMode;
            hist.PL_Email_Content_Text__c = startResp.message; // this will tell us the log location at CGW
            hist.PL_Result__c = startResp.isSuccess ? 'Success' : 'Failed';
            hist.PL_Failure__c = !startResp.isSuccess; // isSuccess implies not failure
            hist.PL_Date__c = System.now();
            hist.User__c = UserInfo.getName();
            
            if(startResp.isSuccess){
                asst.PL_Start_Mode__c = plStartMode; // change the pending start field.
                if(Schema.sObjectType.Asset__c.isUpdateable())
                	Database.update(asst, true, AccessLevel.SYSTEM_MODE);
            }
        }
        if(Schema.sObjectType.Managed_Asset_Histories__c.isCreateable())
        	Database.insert(hist, true, AccessLevel.SYSTEM_MODE);
        return startResp;
    }
}