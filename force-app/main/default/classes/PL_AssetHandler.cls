//PL_AssetHandler.apxc(3/10/2020)FPDMMT backup.
public with sharing class PL_AssetHandler implements Queueable, Database.AllowsCallouts{
    private List<Asset__c> asstList;
	private PL_MMT_Setting__mdt cmdtSettings;
    public String operationMode;
    
    
    public PL_AssetHandler(List<Asset__c> asstList){
        this.asstList = asstList;
        this.operationMode = operationMode;
        List<PL_MMT_Setting__mdt> setList = [SELECT PL_AuthContentType__c, PL_CATDailyGRPName__c, PL_CCDSAcceptType__c, PL_CCDSContentType__c,
                                                 PL_CCDSGroupId__c, PL_CCDSGroupURL__c, PL_GRPClientId__c, PL_GRPClientSecret__c, PL_GRPOAuthURL__c,
                                                 PL_ODSAddURI__c, PL_ODSContentType__c, PL_CCDSBatchLimit__c
                                             FROM PL_MMT_Setting__mdt 
                                             WHERE DeveloperName='Default_MMT_Setting' WITH SECURITY_ENFORCED
                                             LIMIT 1];
        cmdtSettings = setList[0];
        System.debug('setList from metadata' + setList);
        System.debug('Count of assets to process from trigger:' + this.asstList.size());
    }
    
    public PL_AssetHandler(){
        //this.asstList = asstList;  // don't have this yet
        this.operationMode = 'executeSchedule';  // only reason so far to call PL_AssetHandler() without an asstList
        List<PL_MMT_Setting__mdt> setList = [SELECT PL_AuthContentType__c, PL_CATDailyGRPName__c, PL_CCDSAcceptType__c, PL_CCDSContentType__c,
                                                 PL_CCDSGroupId__c, PL_CCDSGroupURL__c, PL_GRPClientId__c, PL_GRPClientSecret__c, PL_GRPOAuthURL__c,
                                                 PL_ODSAddURI__c, PL_ODSContentType__c, PL_CCDSBatchLimit__c
                                             FROM PL_MMT_Setting__mdt 
                                             WHERE DeveloperName='Default_MMT_Setting' 
                                             LIMIT 1];
        cmdtSettings = setList[0];
        System.debug('setList from metadata' + setList);
    }
 
    public void execute(QueueableContext qContext) {    	
        List<Asset__c> asstsToAttempt = new List<Asset__c>();
        List<Asset__c> asstsPending   = new List<Asset__c>();
        Integer ccdsBatchLimit = Integer.valueOf(cmdtSettings.PL_CCDSBatchLimit__c);
        
        if(ccdsBatchLimit == null || ccdsBatchLimit < 1){
            System.debug('Exit because ccdsBatchLimit is not set');
            return;
        }
                
        // consider the operationMode
        switch on operationMode {
            when 'startFinancing' {
            	for(Asset__c asst : this.asstList){
            		if(asst.SerialNumber__c == null){
                		continue; 
            		}
            		if(asstsToAttempt.size() < ccdsBatchLimit){
                		asstsToAttempt.add(asst);
            		} else {
                		asstsPending.add(asst);
            		}
        		}
        
        		convertToManaged(asstsToAttempt);
                if(!Test.isRunningTest() && asstsPending != null && asstsPending.size() > 0){
                	// not allowed to chain jobs in a test context
                    PL_AssetHandler pla1 = new PL_AssetHandler(asstsPending);
                    pla1.operationMode = 'startFinancing';
                    Id jobId = System.enqueueJob(pla1);
                    System.debug('Splitting into another job with jobId: ' + jobId);
                }
            }
            when 'expireAsset' {
                expireAsset(this.asstList);
            }
            when 'executeSchedule' {
                executeSchedule();
            }
            when else {
                System.debug('Invalid operation mode: ' + operationMode);
                return;
            }
        }
    }

    /*
    * convertToManaged()
    *@param List<Asset__c> asstList - the list of assets that have the flag checked and 
    *			are not already managed rec type. We don't need to do anything on already 
    * 			managed assets. Call to CCDS to see if we should convert.
    * 1. Get an auth token
    * 2. Call to CCDS
    * 3. Call to ODS
    * 4. Call to set tamper level 1
    * 5. Email notify for errors (we care more about CCDS succeeding than we do ODS)
    * 6. Write Managed History records
    * 7. Update these assets
    * 8. Queue the process for any overflow assets
    *@return void
    */
    public void convertToManaged(List<Asset__c> asstList){  
        Set<String> failedSerials = new Set<String>{};
        List<Asset__c> asstsToUpdate = new List<Asset__c>();
        List<Asset__c> asstsToNotify = new List<Asset__c>();
        List<Managed_Asset_Histories__c> hList = new List<Managed_Asset_Histories__c>();        
        String historyMsg; 
        String historyResult; 
        String currentTmpr;
        Id managedRecTypeId;
        Id unManagedRecTypeId;
        GC_Utility.DetailedResponse ccdsResp;
        GC_Utility.DetailedResponse odsResp;
        GC_Utility.DetailedResponse tamperResp;
        Managed_Asset_Histories__c hist;
        
        managedRecTypeId = PL_Utility.getManagedRecordTypeId();
        unManagedRecTypeId = PL_Utility.getUnManagedRecordTypeId();
        
        // call once for CCDS
        ccdsResp = registerWithCCDS(null, asstList);
        
        if(ccdsResp.isSuccess && ccdsResp.message.length() > 0){
            ccdsBulkResponseWrapper wrapper =
                (ccdsBulkResponseWrapper)JSON.deserialize(ccdsResp.message, ccdsBulkResponseWrapper.class);
            if(wrapper.failedAssets != null){
                
                for(failedCCDSAsst fx : wrapper.failedAssets){
                    failedSerials.add(fx.serialNumber);
                }
            }
        }
        
        for(Asset__c asst : asstList){
            odsResp = new GC_Utility.DetailedResponse();
            odsResp.isSuccess = false;
            if(ccdsResp.isSuccess){
                if(failedSerials.contains(asst.SerialNumber__c)){
                    // cant register this asset
                    asst.RecordTypeId = unManagedRecTypeId; // change the record type
                    asst.Convert_to_Managed__c = false;
                    asstsToNotify.add(asst);
                } else {
                    // if CCDS passed then do the rest
                    asst.RecordTypeId = managedRecTypeId; // change the record type					
                    
                    odsResp = registerWithODS(asst.SerialNumber__c, null); // call out ot ODS individually.
                    if(odsResp.isSuccess){
                        historyMsg = Label.PL_CCDS_and_ODS_Pass; // both calls succeeded
                        historyResult = 'Success';
                    }else{
                        historyMsg = Label.PL_CCDS_Pass_ODS_Fail + '\n' + odsResp.message; // We'll log it, but no need to roll back if ODS fails
                        historyResult = 'Failed'; 
                    }
                    
                    // also set tamper // bollit ALM 2784 (commented the code for setting tamper level to 1)
                  /*currentTmpr = asst.PL_Current_Tamper_Level__c;
                    if(currentTmpr == null || !currentTmpr.startsWith('Tamper')){
                        tamperResp = PL_Utility.issueTamperCmd(null, asst, 'Level_1');
                        //system.debug('++ Tamper command callout ');
                        if(tamperResp.isSuccess){
                            asst.PL_Tamper_Level__c = 'Level_1'; // change the pending tamper field
                        }
                        // always write an asset history for tamper attempts
                        hist = new Managed_Asset_Histories__c();
                        hist.AssetID__c = asst.Id;
                        hist.PL_Command_Type__c = 'Attempt to set Tamper Level';
                        hist.PL_Command_Value__c = 'TamperLevel1';
                        hist.PL_Email_Content_Text__c = tamperResp.message; // this will tell us the log location at CGW
                        hist.PL_Result__c = tamperResp.isSuccess ? 'Success' : 'Failed';
                        hist.PL_Failure__c = !tamperResp.isSuccess; // isSuccess implies not failure
                        hist.PL_Date__c = System.now();
                        hist.User__c = UserInfo.getName();
                        hList.add(hist); 
                    }*/
                }
                
            } else {
                // notify the whole attempt was an error. No need to change rec type
                historyResult = 'Failed';
                historyMsg = Label.PL_CCDS_and_ODS_Failed + '\n' + ccdsResp.message;
                asstsToNotify.add(asst);
                asst.Convert_to_Managed__c = false; // uncheck the box; we'll try again next time ETL marks this
            }
            
            // always write an asset history for registration attempts
            hist = new Managed_Asset_Histories__c();
            hist.AssetID__c = asst.Id;
            hist.PL_Command_Type__c = 'Attempt to register CCDS and ODS';
            hist.PL_Email_Content_Text__c = historyMsg;
            hist.PL_Result__c = historyResult;
            hist.PL_Failure__c = !odsResp.isSuccess; // isSuccess implies not failure
            hist.PL_Date__c = System.now();
            hist.User__c = UserInfo.getName();
            hList.add(hist); 
            
            asstsToUpdate.add(asst);
        }
        
        
        if(asstsToNotify != null && asstsToNotify.size() > 0){
            sendFailEmails(asstsToNotify); 
        }
        if(hList != null && hList.size() > 0){
            if(Schema.sObjectType.Managed_Asset_Histories__c.isCreateable()){
                SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.CREATABLE, hList);
                Database.insert(securityDecision.getRecords()); 
            }
        }
        if(asstsToUpdate != null && asstsToUpdate.size() > 0 ){
            if(Schema.sObjectType.Asset__c.isUpdateable()){
                SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.UPDATABLE, asstsToUpdate);
                Database.update(securityDecision.getRecords());
            }  
        }
    }
    
    /*
     * sendFailEmails()
     *@param List<Asset__c> - the assets that failed. We want to write emails about these.
	 *
     * 1. Loop through the assets we're given.
     * 2. Associate assets with a country. Later when we're writing emails,
     *    we can write them 'batched' by country.
     * 3. Get the appropriate recipients for the countries we have.
     * 4. Write one email per country (loop over that country's asset array for details).
     * 5. Send the emails. 
     */
    public void sendFailEmails(List<Asset__c> listToNotify){
        String src, msg;
        Asset__c[] asstArray;
        Map<String, Asset__c[]> asstCountryMap = new Map<String, Asset__c[]>();
        Map<String, String[]> recipientMap = new Map<String, String[]>();
        List<Messaging.SingleEmailMessage> mailList = new List<Messaging.SingleEmailMessage>();        
        List<PL_CountrySettings__c> cVals = PL_CountrySettings__c.getall().values(); 
        Messaging.SingleEmailMessage mail;
        
        try{
            for(Asset__c asst : listToNotify){
                src = asst.Source__c.substring(0, 2);
                if(asstCountryMap.containsKey(src)){
                    // just add to its array
                    asstArray = asstCountryMap.get(src);
                    asstArray.add(asst);
                    asstCountryMap.put(src, asstArray);
                }else{
                    // it's a new array
                    asstArray = new Asset__c[]{asst};
                    asstCountryMap.put(src, asstArray);
                }
            }
            
            cVals.sort();
            for(String country : asstCountryMap.keySet()){
                for (PL_CountrySettings__c con: cVals) {
                    if (con.name.equalsIgnoreCase(country)){
                        // associate the recipients with the countries
                        recipientMap.put(country, con.Country_Representative_Emails__c.split(','));
                    }
                }
            }
            
            for(String country : asstCountryMap.keySet()){
                mail = new Messaging.SingleEmailMessage();
                mail.setToAddresses(recipientMap.get(country));
                mail.setSaveAsActivity(false);

                switch on this.operationMode{
                    when 'startFinancing'{
                        mail.setSubject(Label.pl_failedToRegisterSubject);
                    	msg = Label.pl_failedToRegisterText  + country;
                    }
                    when 'expireAsset' {
                        mail.setSubject(Label.pl_failedToReleaseSubject);
                    	msg = Label.pl_failedToReleaseText  + country;
                    }
                    when else{
                        System.debug('invalid operation mode: ' + operationMode);
                        return;
                    }
                }

                msg += '<br><br>Name: Serial <br>';
                for(Asset__c asst : asstCountryMap.get(country)){
                    msg += asst.Name + ': ' + asst.SerialNumber__c + '<br>';   
                }
                mail.setHtmlBody(msg);
                mailList.add(mail);            
            }
                    
            // send emails
            Messaging.sendEmail(mailList);
        } catch(Exception e){
            System.debug('exception:'  + e.getMessage());
        }
    }
    
    /*
     * sendFailEmails()
     *@param List<Managed_Asset_Command__c> - the assets that failed. We want to write emails about these.
     */
    public void sendFailEmails(List<Managed_Asset_Command__c> listToNotify){
        String msg;
        List<Messaging.SingleEmailMessage> mailList = new List<Messaging.SingleEmailMessage>();
        String[] recipients;
        Messaging.SingleEmailMessage mail;
        
        try{
            switch on this.operationMode{
                when 'executeSchedule'{
                    for(Managed_Asset_Command__c mac : listToNotify){
                        mail = new Messaging.SingleEmailMessage();
                        mail.setSaveAsActivity(false);
                        recipients = new String[]{mac.CreatedBy.Email};
                            mail.setToAddresses(recipients); // get the owner user
                        mail.setSubject(Label.PL_failedToExecuteSchedSubject);
                        msg = Label.PL_failedToExecuteSchedText;
                        msg += '<br><br>Name: Serial <br>';
                        
                        msg += mac.FPD_Asset__r.Name + ': ' + mac.FPD_Asset__r.SerialNumber__c + 'Command was: ' + mac.Command__c + ' <br>';   
                        
                        mail.setHtmlBody(msg);
                        mailList.add(mail); 
                    }
                    // send emails
                    Messaging.sendEmail(mailList);
                }
                when else{
                    System.debug('invalid operation mode: ' + operationMode);
                    return;
                }
            }
        } catch(Exception e){
            System.debug('exception:'  + e.getMessage());
        }
    }
    
    
    public String getAuthToken(){
        String token;
        String GRPOAuth = cmdtSettings.PL_GRPOAuthURL__c;
        string ContentType = cmdtSettings.PL_AuthContentType__c;
        String GRPclientId = cmdtSettings.PL_GRPClientId__c;
        String GRPclientSecret = cmdtSettings.PL_GRPClientSecret__c;
        Blob headerValue = Blob.valueOf(GRPclientId + ':' + GRPclientSecret);        
        String GRPauthorizationHeaderclient = 'Basic ' + EncodingUtil.base64Encode(headerValue);
        
        HttpRequest req = new HttpRequest();
        req.setMethod('POST');
        req.setEndpoint(GRPOAuth);
        req.setHeader('Content-Type', ContentType);
        req.setHeader('Authorization', GRPauthorizationHeaderclient);
        req.setBody('grant_type=client_credentials');
        
        Http http1 = new Http();
        HttpResponse res = new HttpResponse();
        
        try {
            res = http1.send(req);
            //System.debug('OAuth response' + res.getBody());
            
        } catch (System.CalloutException e) {
            System.debug('Callout error: ' + e);
            System.debug(res.toString());
        }
        
        if (res.getStatusCode() == 200) {
            JSONParser parser = JSON.createParser(res.getBody());
            while (parser.nextToken() != null) {
                if ((parser.getCurrentToken() == JSONToken.FIELD_NAME) && 
                    (parser.getText() == 'access_token')) {
                        // Get the value.
                        parser.nextToken();
                        token = parser.getText();
                        break;
                }
            }
        }
        
        return token;
    }
    
    public class ccdsGroupReqJSON{
        String make = 'CAT';
        String operation = 'Add';
        String serialNumber;
        
        public ccdsGroupReqJSON(String serial){
            this.serialNumber = serial;
        }
    }
    
    public String buildCCDSGroupAddReq(List<Asset__c> asstList){ 
        
        JSONGenerator gen = JSON.createGenerator(true);
        gen.writeStartObject();
        gen.writeStringField('name', cmdtSettings.PL_CATDailyGRPName__c);
        gen.writeStringField('sharedWithOrganization', 'true');
        gen.writeFieldName('assets');
        gen.writeStartArray();
        for(Asset__c asst : asstList){
        	gen.writeObject(new ccdsGroupReqJSON(asst.SerialNumber__c.right(8))); 
        }
        gen.writeEndArray();
        gen.writeEndObject();
		//System.debug('json payload\n' + gen.getAsString());
        
        return gen.getAsString();
    }
    
    
    public GC_Utility.DetailedResponse registerWithCCDS(String token, List<Asset__c> asstList){
        GC_Utility.DetailedResponse result = new GC_Utility.DetailedResponse();
        String namedCred  = 'callout:GISTelematic_FPDMMT_CCDSOAuth';
        String ccdsAddUri = cmdtSettings.PL_CCDSGroupURL__c;
        String groupId = cmdtSettings.PL_CCDSGroupId__c;
        String endpoint = namedCred + ccdsAddUri + groupId;
        Httprequest req = new Httprequest();
        req.setMethod('POST');
        req.setEndpoint(endpoint);
        req.setTimeout(120000);  //Chetts1 ALM 2625
        req.setHeader('Content-Type', cmdtSettings.PL_CCDSContentType__c);
        req.setHeader('Accept', cmdtSettings.PL_CCDSAcceptType__c);
        req.setBody(buildCCDSGroupAddReq(asstList));
        
        //system.debug('++ CCDS callout for ' + serial);
        Http http1 = new Http();
        Httpresponse res = new Httpresponse();
        
        try {
            res = http1.send(req);
            System.debug('++ ccds call response ' + res.getBody());
            
        } catch (System.CalloutException e) {
            System.debug('Callout error: ' + e);
            System.debug(res.toString());
        }

        if (res.getStatusCode() == 200) {
            result.isSuccess = true;
			result.message = '' + res.getBody(); // ALM 2694
        } else {
            result.isSuccess = false;
            result.message = res.getStatus();
        }
        
        return result;
    }
    

    public GC_Utility.DetailedResponse registerWithODS(String serial, String token){ //bollit ALM 2783- Added Token Parameter
        GC_Utility.DetailedResponse result = new GC_Utility.DetailedResponse();
        JSONGenerator gen = JSON.createGenerator(true);
        gen.writeStartObject();
        gen.writeStringField('make', 'CAT');
        gen.writeStringField('serialNumber', serial.right(8));
        gen.writeEndObject();
        
        String namedCred = 'callout:GISTelematic_FPDMMT_ODSOAuth';
        String odsAddURI = cmdtSettings.PL_ODSAddURI__c;
        String endpoint  = namedCred + odsAddURI;
		
        Httprequest req  = new Httprequest();
        req.setMethod('POST');
        req.setEndpoint(endpoint);
        req.setTimeout(120000); //Chetts1 ALM 2625
        req.setHeader('Content-Type', cmdtSettings.PL_ODSContentType__c);
		
        req.setBody(gen.getAsString());
            
        //system.debug('++ ODS URL =' + req.getEndpoint());
        //system.debug('++ ODS payload ' + gen.getAsString());
        Http http1 = new Http();
        Httpresponse res = new Httpresponse();
        
        try {
            system.debug('++ ODS callout for ' + serial);
            res = http1.send(req);
            //System.debug('++ ods call response ' + res.getBody());
            
        } catch (System.CalloutException e) {
            System.debug('Callout error: ' + e);
            System.debug(res.toString());
        }
        
        if (res.getStatusCode() == 202) {
            //System.debug('ODS Callout Accepted.');
            result.isSuccess = true;
        }else{
            result.isSuccess = false;
            result.message = res.getStatus();
            System.debug('ODS Callout failed: ' + res.getStatusCode() + ' ' + res.getBody());
        }
        
        return result;
    }

    
    public void expireAsset(List<Asset__c> asstList){
    	Boolean hasFailure;
        GC_Utility.DetailedResponse cmdResp = new GC_Utility.DetailedResponse();
        Managed_Asset_Histories__c hist;
        List<Managed_Asset_Histories__c> hList = new List<Managed_Asset_Histories__c>();
        List<Asset__c> asstsToUpdate = new List<Asset__c>();
        List<Asset__c> asstsToNotify = new List<Asset__c>();
        
        for(Asset__c asst : asstList){
            if(asst.serialNumber__c == null){
                continue;
            }
            hasFailure = FALSE;
            cmdResp = PL_Utility.issueStartCmd(null, asst, 'Normal');
            //system.debug('++ Start Mode command callout ');
            if(cmdResp.isSuccess){
                asst.PL_Start_Mode__c = 'Normal'; // change the pending start mode field
            } else {
                hasFailure = TRUE;
            }
            // always write an asset history for tamper attempts
            hist = new Managed_Asset_Histories__c();
            hist.AssetID__c = asst.Id;
            hist.PL_Command_Type__c = 'Attempt to set Start Mode ';
            hist.PL_Command_Value__c = 'NormalOperation';
            hist.PL_Email_Content_Text__c = cmdResp.message; // this will tell us the log location at CGW
            hist.PL_Result__c = cmdResp.isSuccess ? 'Success' : 'Failed';
            hist.PL_Failure__c = !cmdResp.isSuccess; // isSuccess implies not failure
            hist.PL_Date__c = System.now();
            hist.User__c = UserInfo.getName();
            hList.add(hist);  
            
            cmdResp = PL_Utility.issueTamperCmd(null, asst, 'Off');
            //system.debug('++ Tamper command callout ');
            if(cmdResp.isSuccess){
                asst.PL_Tamper_Level__c = 'Off'; // change the pending tamper field
            } else {
                hasFailure = TRUE;
            }
            // always write an asset history for tamper attempts
            hist = new Managed_Asset_Histories__c();
            hist.AssetID__c = asst.Id;
            hist.PL_Command_Type__c = 'Attempt to set Tamper Level';
            hist.PL_Command_Value__c = 'Off';
            hist.PL_Email_Content_Text__c = cmdResp.message; // this will tell us the log location at CGW
            hist.PL_Result__c = cmdResp.isSuccess ? 'Success' : 'Failed';
            hist.PL_Failure__c = !cmdResp.isSuccess; // isSuccess implies not failure
            hist.PL_Date__c = System.now();
            hist.User__c = UserInfo.getName();
            hList.add(hist);
            
            asstsToUpdate.add(asst);
            if(hasFailure){
                asstsToNotify.add(asst);
            }
        }
        if(asstsToNotify != null && asstsToNotify.size() > 0){
            sendFailEmails(asstsToNotify);
        }
        if(hList != null && hList.size() > 0){
            if(Schema.sObjectType.Managed_Asset_Histories__c.isCreateable()){
                SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.CREATABLE, hList);
                Database.insert(securityDecision.getRecords());
            }
        }
        if(asstsToUpdate != null && asstsToUpdate.size() > 0){
            if(Schema.sObjectType.Asset__c.isUpdateable()){
                SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.UPDATABLE, asstsToUpdate);
                Database.update(securityDecision.getRecords());
            }
        }
	}
    
    /*
     * executeSchedule
     */
    public void executeSchedule(){        
        List<Managed_Asset_Command__c> macList;
        List<Managed_Asset_Command__c> macsToNotify = new List<Managed_Asset_Command__c>();
        List<Managed_Asset_Histories__c> hList = new List<Managed_Asset_Histories__c>();
        Managed_Asset_Histories__c hist;
        List<Asset__c> asstsToUpdate = new List<Asset__c>();
        Asset__c asst;        
        Map<String, CommandDetail> detailList = new Map<String, CommandDetail>{};
        CommandDetail cdx;        
        User catfiUsr = [SELECT Id, UserName, Name FROM User WHERE name='Caterpillar Financial' WITH SECURITY_ENFORCED];
        
        // gather the schedules to operate on
        macList = [SELECT Id, Name, Date__c, Command__c, CreatedBy.Email, FPD_Asset__r.Id, FPD_Asset__r.Name, FPD_Asset__r.SerialNumber__c, FPD_Asset__r.Source__c 
                   FROM Managed_Asset_Command__c WHERE Date__c <=: System.now() WITH SECURITY_ENFORCED ORDER BY Command__c];
		
        
        // sort the results into groups
        for(Managed_Asset_Command__c mac : macList){     
            if(detailList.containsKey(mac.Command__c)){
				cdx = detailList.get(mac.Command__c);
            } else {
                cdx = new CommandDetail();
                cdx.commandGroup = mac.Command__c;
            }			
            
            asst = new Asset__c();
            asst.Id = mac.FPD_Asset__r.Id;
            asst.Name = mac.FPD_Asset__r.Name;
            asst.SerialNumber__c = mac.FPD_Asset__r.SerialNumber__c;
            asst.Source__c = mac.FPD_Asset__r.Source__c;
            cdx.assts.put(asst.Id, asst);
            cdx.macs.put(asst.Id, mac);
            detailList.put(mac.Command__c, cdx);
        }
        
        if(detailList.size() > 0){
            for(String command : detailList.keySet()){
                cdx = detailList.get(command);
                // make one call per group
                Map<Id, GC_Utility.DetailedResponse> resps = PL_Utility.issueCmd(null, cdx.assts.values(), command);
                for(Id idx : resps.keySet()){
                    GC_Utility.DetailedResponse resp = resps.get(idx);
					Managed_Asset_Command__c mac = cdx.macs.get(idx);
                    // handle the response per each asset
                    if(resp.isSuccess && !asstsToUpdate.contains(asst)){
                        asst = cdx.assts.get(idx); 
                        //asst.PL_Tamper_Level__c = command; // do we ever set pending start mode?
                        switch on command {
                            when 'TamperResistanceLevel1','TamperResistanceLevel2','TamperResistanceLevel3','Off','Level_1','Level_2','	Level_3'{
                                asst.PL_Tamper_Level__c = command;
                            }
                            when 'NormalOperation','Derate','Disable'{
                                asst.PL_Start_Mode__c = command;
                            }
                            when else{
                                System.debug('Abnormal command value: ' + command);
                            }
                        }
                        //asst.LastModifiedById = catfiUsr.Id; // can't do this -- standard field
                        if(asstsToUpdate.contains(asst)){
                            asstsToUpdate.set(asstsToUpdate.indexOf(asst), asst);
                        } else {
                        	asstsToUpdate.add(asst);
                        }
                    } else{
                        macsToNotify.add(mac);
                    }
                    // write histories of the commands happening
                    hist = new Managed_Asset_Histories__c();
                    hist.AssetID__c = idx;
                    hist.PL_Command_Type__c = 'Execute Command Schedule';
                    hist.PL_Command_Value__c = command;
                    hist.PL_Scheduled__c = true;
                    hist.PL_Email_Content_Text__c = 'Schedule ' + mac.Name + ' executed by ' + catfiUsr.UserName + '. ' + resp.message; //location at CGW;
                    //hist.PL_Email_Content_Text__c = 'Schedule ' + mac.Name + ' executed by ' + UserInfo.getUsername(); 
                    hist.PL_Result__c = resp.isSuccess ? 'Success' : 'Failed';
                    hist.PL_Failure__c = !resp.isSuccess; // isSuccess implies not failure
                    hist.PL_Date__c = System.now();
                    hist.User__c = catfiUsr.Name;
                    hList.add(hist);
                }
            }
    	}
        if(Schema.sObjectType.Asset__c.isUpdateable()){
            SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.UPDATABLE, asstsToUpdate);
            Database.update(securityDecision.getRecords());
        }
        sendFailEmails(macsToNotify);
        if(Schema.sObjectType.Managed_Asset_Histories__c.isCreateable()){
            SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.CREATABLE, hList);
            Database.insert(securityDecision.getRecords()); 
        }
        if (Schema.sObjectType.Managed_Asset_Command__c.isDeletable()){
            SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.UPDATABLE, macList);
        	Database.delete(securityDecision.getRecords());
        }
    }
    
    public with sharing class ccdsBulkResponseWrapper { //You can name this whatever you want.
        public String id;
        public String name;
        public String organization;
        public String createTime;
        public List<failedCCDSAsst> failedAssets; //Requires this variable name comes EXACTLY from the JSON.
        public ccdsBulkResponseWrapper(){}
    }
    
    public with sharing class failedCCDSAsst { // You can name this whatever you want.
        public String make;
        public String serialNumber;
        public failedCCDSAsst(){}
    }
    
    /*
	 * A CommandDetail is a way to map Managed Asset Command records and 
	 * FPD Asset records together. We want to group these by distinct 
	 * command values, their "commandGroup". One CommandDetail can hold n 
	 * mac/asst records. 
	 */
    public class CommandDetail{
        String commandGroup;
        Map<Id, Managed_Asset_Command__c> macs = new Map<Id, Managed_Asset_Command__c>{};
        Map<Id, Asset__c> assts = new Map<Id, Asset__c>{};
        public CommandDetail(){}
    }
}