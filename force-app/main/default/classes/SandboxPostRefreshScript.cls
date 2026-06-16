//US_32316 gibbos4 Feb
global with sharing class SandboxPostRefreshScript implements SandboxPostCopy {

   @TestVisible private static List<GC_Sandbox_Values_CustomMetadata__mdt> customMetadataSettingsForTest;
   @TestVisible private static List<GC_Sandbox_Values_CustomSettings__mdt> customSettingSettingsForTest;
   @TestVisible private static List<GC_Sandbox_Values_NamedCredentials__mdt> namedCredentialSettingsForTest;
   @TestVisible private static List<GC_Sandbox_Values_ScheduledApex__mdt> scheduledApexSettingsForTest;
    
   global void runApexClass(SandboxContext context){   
      System.debug('******Org Id: ' + context.organizationId());
      System.debug('******Sandbox Id: '+context.sandboxId());
      system.debug('Sandbox Name = ' + context.sandboxName());
      
      processData(context.sandboxName());
      //resetSandboxRefresh();
   }
   //US_32316
   global void processData(string envName){
       //for test class
       if(Test.isRunningTest()){
           envName = 'test';
       }
       //US_32316
       if(!Test.isRunningTest()){
           updateNamedCredentials();
       }
       updateSmePermission();
       //updateNamedCredentials();
       UpdateMetadataChanges(envName);
       UpdateCustomSettings(envName);
       updateGroupEmail();
       updateAdmin_IntegrationUsers_Email();
       //changeProfiles(envId);
      updateDataRefreshRecord(envName);
      resetSandboxRefresh();
      abortDealerDeactivationBatchJob(envName);
      updateConfiguredScheduledApex();
      executeRecordCleanupBatch();
   }
   	//US_32316
    global static void updateDataRefreshRecord(string envName){
        if(envName == 'test'){
            list<Data_Refresh__c> dr = [select Id, Environment__c from Data_Refresh__c WITH SYSTEM_MODE];
            if (dr != null && dr.size()>0){
                if (AdminUtility.getEnvironmentByUser() != 'Prod'){
                    dr[0].Environment__c = AdminUtility.getEnvironmentByUser();
                    database.update(dr, AccessLevel.SYSTEM_MODE);
                }
            }
        }
    }
   
    //US_32316
   //mothod to abort 'Dealer Deactivation 90 Days' Batch job
   global static void abortDealerDeactivationBatchJob(string envName){
       //Not PROD
       if(envName == 'test'){
           List<CronJobDetail> jobList = new List<CronJobDetail>();
           jobList = [SELECT Id, Name, JobType FROM CronJobDetail WHERE Name  = 'Dealer Deactivation 90 Days' WITH SYSTEM_MODE];
           System.debug('************jobList: '+jobList);
           if(jobList != null && jobList.size() > 0){
               List<CronTrigger> cronJobList = new List<CronTrigger>();
               cronJobList = [SELECT Id FROM CronTrigger where CronJobDetail.id = :jobList[0].id WITH SYSTEM_MODE];
               system.debug('********cronJobList: '+cronJobList);
               if(cronJobList != null && cronJobList.size() > 0){
                   System.abortJob(cronJobList[0].Id);
               } 
           }
       }
   }
   
   //US_32316
   //change custom settings, Queue email ids
   @future
   global static void resetSandboxRefresh(){
       	//Grab Salesforce URL and environment name
        String server = URL.getOrgDomainURL().getHost();
        String envName = server.substring(0 ,server.indexOf('.'));
        if(envName.contains('--')){
           envName = envName.split('--')[1];
        }  
        system.debug('*******envName: '+envName);
        
        //Correctly populate the environment custom setting
        system.debug('Populating custom setting environment.');
        VisionLink_Properties__c envProp = VisionLink_Properties__c.getInstance('Environment');  
        string env = envName;
        envProp.text_value__c = env.toUpperCase();
        database.update(envProp, AccessLevel.SYSTEM_MODE);
        
        //Change the WPS setting to Dev
        system.debug('Changing WPS URL to Dev.');
      
        //change here for updating custom setting url name 
        Admin_Setting__c wpsProp = Admin_Setting__c.getInstance('WPS URL');
        if (wpsProp != null){
            wpsProp.text_value__c = 'https://fpdwsq.rd.cat.com';
            database.update(wpsProp, AccessLevel.SYSTEM_MODE);
        }
        Admin_Setting__c regURL = Admin_Setting__c.getInstance('Registeration_URL');
        if (regURL != null){
            regURL.text_value__c = 'https://webtctdm1.ecorp.cat.com:8962/rs-webapp/rsInit.do?webAppName=CatFinancial&actionName=stdAccountVerificationFlow';
            database.update(regURL, AccessLevel.SYSTEM_MODE);
        }
        Admin_Setting__c cwsLoginUrl = Admin_Setting__c.getInstance('CWS_Login_URL');
        if (cwsLoginUrl != null){
            cwsLoginUrl.text_value__c = 'https://fedloginqa.cat.com/idp/startSSO.ping?PartnerSpId=https://train-catfinancialna.force.com';          
            database.update(cwsLoginUrl, AccessLevel.SYSTEM_MODE);
        }
        Admin_Setting__c attprop = Admin_Setting__c.getInstance('Att URL');
        if (attprop != null && server != null){
            attprop.text_value__c='https://' + server.tolowercase() +'/servlet/servlet.FileDownload?file=';
            database.update(attprop, AccessLevel.SYSTEM_MODE);
        }
        CP_Properties__c cwsProp = CP_Properties__c.getInstance('CWS URL');
            if (cwsProp != null){
            cwsProp.value__c = 'https://cws-ws-sf.rd.cat.com';
            database.update(cwsProp, AccessLevel.SYSTEM_MODE);
        }
        CRM_Endpoints__c eisprop =  CRM_Endpoints__c.getInstance('EIS');
            if (eisprop != null){
            eisprop.Endpoint_URL__c = 'https://fpdwsq.rd.cat.com';
            database.update(eisprop, AccessLevel.SYSTEM_MODE);
        }
        CRM_Endpoints__c vmtprop =  CRM_Endpoints__c.getInstance('VMT Endpoint');
            if (vmtprop != null){
            vmtprop.Endpoint_URL__c = 'https://fpdwsq.rd.cat.com';
            database.update(vmtprop, AccessLevel.SYSTEM_MODE);
        }
        CP_Properties__c cwsProp1 = CP_Properties__c.getInstance('WPS Environment-QuickRemit');
            if (cwsProp1 != null){
            cwsProp1.value__c = 'https://fpdwsq.rd.cat.com';
            database.update(cwsProp1, AccessLevel.SYSTEM_MODE);
        } 
        IST__SuperTRUMP_Settings__c superT = IST__SuperTRUMP_Settings__c.getInstance('Setup');
        if (superT != null){
            superT.IST__ST_Server_URL__c = 'https://fpdwsq.rd.cat.com/';          
            database.update(superT, AccessLevel.SYSTEM_MODE);
        }      
     
        //US_32316
       	// kjhb 11/01/2019 adding updating admin and integration user email address:
       	//updateAdmin_IntegrationUsers_Email();
       
       	//US_32316
        // //change here --- after refresh of sandbox this lines will change email id which are in queue 
        //updateGroupEmail();
        
    }
    
    //US_32316
    //kjhb 11/01/2019 adding updating admin and integration user email address:
	@future
    global static void updateAdmin_IntegrationUsers_Email(){
		List<User> uL = [Select Id, Email 
                         FROM User 
                         WHERE (Profile.Name = 'System Administrator' or Profile.Name = 'FPD-Integration User') AND isActive = true AND Email LIKE '%.invalid' WITH SYSTEM_MODE];
		for (User u : uL) {
        	u.Email = u.Email.replace('.invalid', '');
            System.debug(u.Email);
        }
		database.update(uL, AccessLevel.SYSTEM_MODE);
    }
    
    //US_32316
    //future method for long process of updating queue email address
    @future
    global static void updateGroupEmail(){
        List<group> queueGrpDet = [SELECT id,email FROM Group WHERE type=:'Queue' AND email != null WITH SYSTEM_MODE];
        List<group> queueGrpUpdate = new List<group>();
        for(group grp : queueGrpDet){
            grp.email = 'crm.junkbox@fpd.cat.com';
            queueGrpUpdate.add(grp);
        }
        database.update(queueGrpUpdate, AccessLevel.SYSTEM_MODE);
    }

    //US_32316
    @future
    Public static void updateSmePermission(){
       
        //Ignore running user for FIELD_INTEGRITY_EXCEPTION
        Id currentUserId = UserInfo.getUserId();

        //Find Admin Activity PermissionSetAssignmentIds and Remove
        List<PermissionSetAssignment> psaRemoveList = [Select Id FROM PermissionSetAssignment Where PermissionSet.Name = 'AdminActivity' AND AssigneeId != :currentUserId WITH SYSTEM_MODE];
        
        Database.delete(psaRemoveList, AccessLevel.SYSTEM_MODE);
        
        //Find list of users with 'SME Analyst' permission set
        List<User> userList = [Select Id, Name From User Where Id IN(Select AssigneeId From PermissionSetAssignment Where PermissionSet.Name = 'SME_Analyst' AND AssigneeId != :currentUserId)
                               AND IsActive = TRUE WITH SYSTEM_MODE];
        
        //Find the Admin Activity permission Set
        PermissionSet sysAdminPermissionSet = [Select Id From PermissionSet Where Name = 'AdminActivity' WITH SYSTEM_MODE LIMIT 1];
        
        List<PermissionSetAssignment> psaList = New List<PermissionSetAssignment>();
        
        //Add assignee to Admin Activity permissionsetAssignmentList
        for(User user : userList){
            PermissionSetAssignment psa = new PermissionSetAssignment (PermissionSetId = sysAdminPermissionSet.Id, AssigneeId = user.Id);
            psaList.add(psa);
            System.debug(psaList);
            }
        try{
            if(!psaList.isEmpty()){
            Database.insert(psaList, AccessLevel.SYSTEM_MODE);
        }
        } catch (DmlException e){
            System.debug('The following exception has occurred: ' + e.getMessage());
        }
    }

    //US_32316
    @future(callout=true)
    public static void updateNamedCredentials(){
        
        /******************************************************************** MetaData API ******************************************************/

        MetadataService_kjhb.MetadataPort metaApiService = new MetadataService_kjhb.MetadataPort ();
        metaApiService.SessionHeader = new MetadataService_kjhb.SessionHeader_element ();
        metaApiService.SessionHeader.sessionId = userInfo.getSessionId();
        metaApiService.timeout_x = 120000; 
        
        double apiVersion = 57.0;
        
        /**************************************************** NamedCredential *******************************************************************/
        
        String MetadataTypeName = 'NamedCredential'; 
        
        /*
			MetadataService_kjhb.DescribeMetadataResult desMetadataRes = metaApiService.describeMetadata(apiVersion);
			List<MetadataService_kjhb.DescribeMetadataObject> metadataObjects = desMetadataRes.metadataObjects;

			for(MetadataService_kjhb.DescribeMetadataObject metadataObject:metadataObjects){
			system.debug('metadata object:'+metadataObject);
				if(metadataObject.directoryName == 'namedCredentials'){
					MetadataTypeName = metadataObject.directoryName;
				}
			}
		*/
        System.debug('metadata type name:'+MetadataTypeName);
        
        /*************************************** This code returns the list of Named Credentials ************************************************/
        
        List<MetadataService_kjhb.ListMetadataQuery> queries = new List<MetadataService_kjhb.ListMetadataQuery> ();
        
        MetadataService_kjhb.ListMetadataQuery query = new MetadataService_kjhb.ListMetadataQuery ();
        query.type_x = 'NamedCredential';
        
        queries.add(query);
        
        List<MetadataService_kjhb.FileProperties> listMetadata = metaApiService.listMetadata(queries,apiVersion);
        System.debug('Named credential size is:'+listMetadata.size());
        
        /******************************* This code returns the list of Named Credentials changes ends *******************************************/
        
        List<String> NamedCredentialFullNamesBatch;
        
        List<MetadataService_kjhb.Metadata> updatedNamedCredentialsMetadata;
        
        /******************************* only 10 metadata records can be submitted at a time ****************************************************/
        integer NamedCredentialInteration = 0;//**************************************************************kjhb 08/12/2019
        for(Integer i = 0 ; i < (listMetadata.size() / 10)+1 ; i++){
			System.debug('kjhb kjhb Named credential size is:'+listMetadata.size());//kjhb
            system.debug('kjhb kjhb Named Credential URL Modification Interation:'+NamedCredentialInteration);//kjhb
			System.debug('kjhb kjhb FOOR LOOP LOGIC   Integer i = 0 ; i < (listMetadata.size() / 10)+1' );
			System.debug('kjhb kjhb i < (listMetadata.size() / 10)+1=  '+ ((listMetadata.size() / 10)+1) );
			System.debug('kjhb kjhb TOP FOR LOOP Counter: i  '+i);

            if(NamedCredentialInteration == listMetadata.size() ){//kjhb 08/12/2019
                System.debug('kjhb kjhb creating for_loop_exeption_break when the for_loop condition math does not work');
            	System.debug('kjhb kjhb {if (Named Credential URL Modification Interation = listMetadata.size() )then break out of loop} )}');
                break;
            }
                         
            System.debug('kjhb kjhb *******************************************');
            
            /************** after every chunk (10 records of metadata), metadata list variables are cleared by creating new instance ****************/
            
            NamedCredentialFullNamesBatch = new List<string>();
            updatedNamedCredentialsMetadata = new List<MetadataService_kjhb.Metadata>();
            
            /******************************* below for loop builds the chunk of metadata records with size as 10 ************************************/
                        
            for(Integer j=(i*10); (j < (i*10)+10) && j < listMetadata.size() ; j++){
                NamedCredentialFullNamesBatch.add(listMetadata.get(j).fullname);
            }
            
            /******************************* building the chunk of metadata records with size as 10 changes ends ************************************/
            
            /******************************* calling readMetadata service with 10 metadata records **************************************************/
            
            MetadataService_kjhb.IReadResult readResult = metaApiService.readMetadata(MetadataTypeName,NamedCredentialFullNamesBatch);
            
            /********************* Below namedCredentialMetadata list contains only 10 Named Credentials returned by readMetadata *******************/
            
            List<MetadataService_kjhb.NamedCredential> namedCredentialsMetadata = (List<MetadataService_kjhb.NamedCredential>)readResult.getRecords();
            
            /******************************* calling readMetadata service with 10 metadata records Changes ends *************************************/
            
            /********************* updating the endpoint URL of the Named Credential Metadata fetched using readMetadata service ********************/
            
            for(MetadataService_kjhb.NamedCredential NCMetadata:namedCredentialsMetadata){
                system.debug('Named Credential Name:'+NCMetadata.Fullname+ ' End point URL: ' +NCMetadata.endpoint);
                string endpoint = NCMetadata.endpoint;
				
                //Null check for Secured Endpoint Type Named Credentials
                if(NCMetadata.endpoint != null){
                
                	if(!(NCMetadata.endpoint.contains('q.rd.')))  //kjhb 01/02/2020 incase script is ran more than once it will not continue to append the non-prod syntax.  It will only add if 'q.rd' is not found in the current endpoint
					{
						string substringBefore = endpoint.substringBefore('.');
						substringBefore = substringBefore + 'q.';
					
						string substringAfter = endpoint.substringAfter('.');
						substringAfter = 'rd.' + substringAfter;
					
						NCMetadata.endpoint = substringBefore + substringAfter;
					
                        //Ignore specific Named Credential endpoints/names for appending '/PRE/' 
						if(!(NCMetadata.endpoint.endsWithIgnoreCase('com') || NCMetadata.endpoint.endsWithIgnoreCase('com/') || NCMetadata.endpoint.endsWithIgnoreCase('9443')
                            || NCMetadata.endpoint.endsWithIgnoreCase('CRED') || NCMetadata.endpoint.endsWithIgnoreCase('CLEARID') || NCMetadata.endpoint.endsWithIgnoreCase('EQF') || NCMetadata.Fullname.contains('TSYS_Generic'))){
                                
							NCMetadata.endpoint = NCMetadata.endpoint.substringBeforeLast('/') + '/PRE/' + NCMetadata.endpoint.substringAfterLast('/');
						}
                        // Adding this for US: 83881
                        if( NCMetadata.Fullname.contains('GISDataPower_FPDMiddleware_TSYS_Authorization')){
                            NCMetadata.endpoint = NCMetadata.endpoint.substringAfterLast('TSYS') + '/PRE';
                        }
						system.debug('Named Credential Name:'+NCMetadata.Fullname+ ' Updated End point URL: ' +NCMetadata.endpoint);
						NamedCredentialInteration = NamedCredentialInteration + 1;//kjhb
						////////////system.debug('kjhb kjhb Named Credential Interation:'+NamedCredentialInteration);//kjhb
					
					
					/******* Below UpdatedNamedCredentialMetadata list contains only 10 Named Credentials for loop variable size is only 10 records *********/
                
					updatedNamedCredentialsMetadata.add(NCMetadata);
					}
                }    
				else 
				{
					system.debug ('kjhb NO URL Change Needed for: '+NCMetadata.Fullname+ ' End point URL: ' +NCMetadata.endpoint);
				}
    
            } //kjb end of for_loop
            
            /************* updating the endpoint URL of the Named Credential Metadata fetched using readMetadata service changes ends ***************/

            /**************************************** calling updateMetadata service with 10 metadata records ***************************************/
            
            List<MetadataService_kjhb.SaveResult> metaDataUpdateResult = new List<MetadataService_kjhb.SaveResult>();
            
            if (!(updatedNamedCredentialsMetadata.isEmpty()))
                {
                	metaDataUpdateResult = metaApiService.updateMetadata(updatedNamedCredentialsMetadata);
                }
           
            
            /******************************* calling updateMetadata service with 10 metadata records changes ends ********************************/

        }
        
        /******************************* only 10 metadata records can be submitted at a time changes ends **************************************/
         
        /**************************************************** NamedCredential Changes ends ******************************************************/

        updateConfiguredNamedCredentials(metaApiService, apiVersion);

    }
    
    //US_32316
    //Below methods are added for the User story - 25915 - Sandbox refresh Tasks automation
    Public static void UpdateMetadataChanges(string envName)
    {
        //Create and deploy container which will be used for updating the custom metadata record
        Metadata.DeployContainer mdContainer = new Metadata.DeployContainer();
        
        List<B2C_Login__mdt> recDetail = [SELECT Id, MasterLabel, DeveloperName, value__c FROM B2C_Login__mdt WHERE MasterLabel = 'MyCatFinancialInternal_URL' WITH SYSTEM_MODE];
        if(!recDetail.isEmpty()){
            //Create instance of custom metadata
            Metadata.CustomMetadata metadataRec = new Metadata.CustomMetadata();
            metadataRec.fullName = 'B2C_Login__mdt.'+recDetail[0].DeveloperName;
            metadataRec.label = recDetail[0].MasterLabel;
            
            //Provide the value for the field and add it to the custom metadata instance
            Metadata.CustomMetadataValue mcfUrlUpdate = new  Metadata.CustomMetadataValue();
            if(envName == 'train'){
                mcfUrlUpdate.field = 'value__c';
                mcfUrlUpdate.value = 'https://fedloginqa.cat.com/idp/startSSO.ping?PartnerSpId=https://train-catfinancial.my.salesforce.com/mycatfinancialinternal';
            }else if(envName == 'mcfteam'){
                mcfUrlUpdate.field = 'value__c';
                mcfUrlUpdate.value = 'https://fedloginqa.cat.com/idp/startSSO.ping?PartnerSpId=https://mcfteam-catfinancial.my.salesforce.com/mycatfinancialinternal';
            }
            metadataRec.values.add(mcfUrlUpdate);
            
            //Add the custom metadatada instance in container
            mdContainer.addMetadata(metadataRec);            
        }
        
        List<CS_Setting__mdt> recDetail2 = [SELECT Id, MasterLabel, DeveloperName, value__c FROM CS_Setting__mdt WHERE MasterLabel = 'CS Instance' WITH SYSTEM_MODE];
        if(!recDetail2.isEmpty()){
            //Create instance of custom metadata
            Metadata.CustomMetadata metadataRec2 = new Metadata.CustomMetadata();
            metadataRec2.fullName = 'CS_Setting__mdt.'+recDetail2[0].DeveloperName;
            metadataRec2.label = recDetail2[0].MasterLabel;
            
            //Provide the value for the field and add it to the custom metadata instance
            Metadata.CustomMetadataValue csUrlUpdate = new  Metadata.CustomMetadataValue();            
            csUrlUpdate.field = 'value__c';
            csUrlUpdate.value = 'OPTEST';            
            metadataRec2.values.add(csUrlUpdate);
            
            //Add the custom metadatada instance in container
            mdContainer.addMetadata(metadataRec2);            
        }
        List<GC_CPC_Parameter__mdt> CPCrecDetail = [SELECT Id, MasterLabel, DeveloperName, Manager_Email__c,BridgerPendingEmail__c FROM GC_CPC_Parameter__mdt WHERE MasterLabel = 'Approval parameters' WITH SYSTEM_MODE];
        if(!CPCrecDetail.isEmpty()){
             //Create instance of custom metadata
            Metadata.CustomMetadata CpcmetadataRec = new Metadata.CustomMetadata();
            CpcmetadataRec.fullName = 'GC_CPC_Parameter__mdt.'+CPCrecDetail[0].DeveloperName;
            CpcmetadataRec.label = CPCrecDetail[0].MasterLabel;
            
            //Provide the value for the field and add it to the custom metadata instance
            
            Metadata.CustomMetadataValue cpcMgrEmailUpdate = new  Metadata.CustomMetadataValue();
            cpcMgrEmailUpdate.field = 'Manager_Email__c';
            cpcMgrEmailUpdate.value = CPCrecDetail[0].Manager_Email__c+'.invalid';
            CpcmetadataRec.values.add(cpcMgrEmailUpdate);
            
            //Provide the value for the field and add it to the custom metadata instance
            
            Metadata.CustomMetadataValue cpcBdgrEmailUpdate = new  Metadata.CustomMetadataValue();
            cpcBdgrEmailUpdate.field = 'BridgerPendingEmail__c';
            cpcBdgrEmailUpdate.value = CPCrecDetail[0].BridgerPendingEmail__c+'.invalid';
            CpcmetadataRec.values.add(cpcBdgrEmailUpdate);
            mdContainer.addMetadata(CpcmetadataRec);
        }
        
        List<Metadata.CustomMetadata> cvaMetadata = getCvaSandboxMetadata();
        if(!cvaMetadata.isEmpty()){
            for(Metadata.CustomMetadata record : cvaMetadata){
                mdContainer.addMetadata(record);
            }
        }

        List<Metadata.CustomMetadata> configuredMetadata = getConfiguredSandboxCustomMetadata();
        if(!configuredMetadata.isEmpty()){
            for(Metadata.CustomMetadata record : configuredMetadata){
                mdContainer.addMetadata(record);
            }
        }
        
        //Enqueue custom metadata deployment and get the deployment id
        if(mdContainer != null && !test.isRunningTest()){
            Metadata.Operations.enqueueDeployment(mdContainer, null);
        }        
        
    }
    //US_32316
    @future
    Public static void UpdateCustomSettings(string envName)
    {
        GP_Properties__c GC_CA_Web_DPENV = GP_Properties__c.getInstance('GC_CA_Web_DPENV');
        GP_Properties__c GC_MyCATFinancial_Base_Url = GP_Properties__c.getInstance('GC_MyCATFinancial_Base_Url');
        GP_Properties__c Global_CWS_LoginMCF_URL = GP_Properties__c.getInstance('Global_CWS_LoginMCF_URL');
        CP_CountrySettings__c CP_US = CP_CountrySettings__c.getInstance('US');
        
        //Check environment name
        if(envName == 'train'){
            GC_CA_Web_DPENV.Long_value__c = '/PRE/';
            GC_MyCATFinancial_Base_Url.Long_value__c = 'https://catfinancial--train.sandbox.my.site.com';
            Global_CWS_LoginMCF_URL.Long_value__c = 'https://catfinancial--train.sandbox.my.site.com/mycatfinancial';
            CP_US.WU_Speedpay_URL__c = 'https://batapi.speedpay.com/caterpillar/SpeedpayExtendedService.asmx';
        }else if(envName == 'sit'){
            GC_CA_Web_DPENV.Long_value__c = '/TST/';
            GC_MyCATFinancial_Base_Url.Long_value__c = 'https://catfinancial--sit.sandbox.my.site.com';
            Global_CWS_LoginMCF_URL.Long_value__c = 'https://catfinancial--sit.sandbox.my.site.com/mycatfinancial';
            CP_US.WU_Speedpay_URL__c = 'https://batapi.speedpay.com/caterpillar/SpeedpayExtendedService.asmx';
        }
        
        if(envName == 'train' || envName == 'sit'){
            database.update(GC_CA_Web_DPENV, AccessLevel.SYSTEM_MODE);
            database.update(GC_MyCATFinancial_Base_Url, AccessLevel.SYSTEM_MODE);
            database.update(Global_CWS_LoginMCF_URL, AccessLevel.SYSTEM_MODE);
            database.update(CP_US, AccessLevel.SYSTEM_MODE);
        }
        
        // System.debug('updated meta data changes');
        
        GP_Properties__c GP_AmortEISIIBURL = GP_Properties__c.getInstance('GP_AmortEISIIBURL');
		GP_AmortEISIIBURL.Long_value__c = '/DOC/PRE/getamortlettersfdc';
		database.update(GP_AmortEISIIBURL, AccessLevel.SYSTEM_MODE);

		GP_Properties__c GP_OpenItemsEISIIBURL = GP_Properties__c.getInstance('GP_OpenItemsEISIIBURL');
		GP_OpenItemsEISIIBURL.Long_value__c = 'DWH/PRE/getebsopenbillables';
		database.update(GP_OpenItemsEISIIBURL, AccessLevel.SYSTEM_MODE);

		GP_Properties__c GP_PaymentHistoryEISIIBURL = GP_Properties__c.getInstance('GP_PaymentHistoryEISIIBURL');
		GP_PaymentHistoryEISIIBURL.Long_value__c = 'DWH/PRE/getebsrelatedreceipts';
		database.update(GP_PaymentHistoryEISIIBURL, AccessLevel.SYSTEM_MODE);


		GP_Properties__c GP_PayoffEISIIBURL = GP_Properties__c.getInstance('GP_PayoffEISIIBURL');
		GP_PayoffEISIIBURL.Long_value__c = '/DOC/PRE/getbuyoutlettersfdc';
		database.update(GP_PayoffEISIIBURL, AccessLevel.SYSTEM_MODE);

		GP_Properties__c GP_CreateCWSAPI = GP_Properties__c.getInstance('GP_CreateCWSAPI');
		GP_CreateCWSAPI.Long_value__c = '/TUF/TST/createecustomerjson';
		database.update(GP_CreateCWSAPI, AccessLevel.SYSTEM_MODE);

		GP_Properties__c GP_GetCWSUserDataAPI = GP_Properties__c.getInstance('GP_GetCWSUserDataAPI');
		GP_GetCWSUserDataAPI.Long_value__c = '/TUF/TST/getpersondetailsbylogonidjson';
		database.update(GP_GetCWSUserDataAPI, AccessLevel.SYSTEM_MODE);
        
        GP_Properties__c OCA_Email_Link = GP_Properties__c.getInstance('OCA_Email_Link');
        if(OCA_Email_Link != null){
            OCA_Email_Link.Long_value__c = '/mycatfinancial/s/gc-oca-relatedpartyform';
            database.update(OCA_Email_Link, AccessLevel.SYSTEM_MODE);
        }
        GP_Properties__c OCA_Sublink = GP_Properties__c.getInstance('OCA_Sublink');
        if(OCA_Sublink != null){
            OCA_Sublink.Long_value__c = '/mycatfinancial/s/gc-online-credit-application';
            database.update(OCA_Sublink, AccessLevel.SYSTEM_MODE);
        }        
        GP_Properties__c OCA_Tab_Sublink = GP_Properties__c.getInstance('OCA_Tab_Sublink');
        if(OCA_Tab_Sublink != null){
            OCA_Tab_Sublink.Long_value__c = '/mycatfinancial/s/gc-oca-tab';
            database.update(OCA_Tab_Sublink, AccessLevel.SYSTEM_MODE);    
        }
        
        GP_Properties__c GC_CA_WebEidSecondCall = GP_Properties__c.getInstance('GC_CA_WebEidSecondCall');
        if(GC_CA_WebEidSecondCall != null){
            GC_CA_WebEidSecondCall.Long_value__c = '/PRE';
            database.update(GC_CA_WebEidSecondCall, AccessLevel.SYSTEM_MODE);
        }
        
        GP_Properties__c GC_CA_Web_BLAZE_DPENV = GP_Properties__c.getInstance('GC_CA_Web_BLAZE_DPENV');
        if(GC_CA_Web_BLAZE_DPENV != null){
            GC_CA_Web_BLAZE_DPENV.Long_value__c = '/PRE';
            database.update(GC_CA_Web_BLAZE_DPENV, AccessLevel.SYSTEM_MODE);
        }
        
        GP_Properties__c GC_CA_Web_BLAZE_URL = GP_Properties__c.getInstance('GC_CA_Web_BLAZE_URL');
        if(GC_CA_Web_BLAZE_URL != null){
            GC_CA_Web_BLAZE_URL.Long_value__c = '/runcreditchecksf';
            database.update(GC_CA_Web_BLAZE_URL, AccessLevel.SYSTEM_MODE); 
        }
        
        GP_Properties__c GC_CA_Web_CLEARID_DPENV = GP_Properties__c.getInstance('GC_CA_Web_CLEARID_DPENV');
        if(GC_CA_Web_CLEARID_DPENV != null){
            GC_CA_Web_CLEARID_DPENV.Long_value__c = '/PRE';
            database.update(GC_CA_Web_CLEARID_DPENV, AccessLevel.SYSTEM_MODE);      
        }
        
        GP_Properties__c GC_CA_Web_CLEARID_URL = GP_Properties__c.getInstance('GC_CA_Web_CLEARID_URL');
        if(GC_CA_Web_CLEARID_URL != null){
            GC_CA_Web_CLEARID_URL.Long_value__c = '/searchbusiness';
            database.update(GC_CA_Web_CLEARID_URL, AccessLevel.SYSTEM_MODE);
        }
        
        GP_Properties__c GC_CA_Web_CredEIDCallOut = GP_Properties__c.getInstance('GC_CA_Web_CredEIDCallOut');
        if(GC_CA_Web_CredEIDCallOut != null){
            GC_CA_Web_CredEIDCallOut.Long_value__c = '/PRE';
            database.update(GC_CA_Web_CredEIDCallOut, AccessLevel.SYSTEM_MODE);    
        }
        
        GP_Properties__c GC_CA_Web_EIDCallOut = GP_Properties__c.getInstance('GC_CA_Web_EIDCallOut');
        if(GC_CA_Web_EIDCallOut != null){
            GC_CA_Web_EIDCallOut.Long_value__c = '/kountgetquestions';
            database.update(GC_CA_Web_EIDCallOut, AccessLevel.SYSTEM_MODE); 
        }
        
        GP_Properties__c GC_CA_Web_EIDSecondCallOut = GP_Properties__c.getInstance('GC_CA_Web_EIDSecondCallOut');
        if(GC_CA_Web_EIDSecondCallOut != null){
            GC_CA_Web_EIDSecondCallOut.Long_value__c = '/kountverifyresponse';
            database.update(GC_CA_Web_EIDSecondCallOut, AccessLevel.SYSTEM_MODE);    
        }
        
        GP_Properties__c GC_CA_Web_ESC_DPENV = GP_Properties__c.getInstance('GC_CA_Web_ESC_DPENV');
        if(GC_CA_Web_ESC_DPENV != null){
            GC_CA_Web_ESC_DPENV.Long_value__c = '/CRED/PRE';
            database.update(GC_CA_Web_ESC_DPENV, AccessLevel.SYSTEM_MODE); 
        }
        
        GP_Properties__c GC_CA_Web_ESC_URL = GP_Properties__c.getInstance('GC_CA_Web_ESC_URL');
        if(GC_CA_Web_ESC_URL != null){
            GC_CA_Web_ESC_URL.Long_value__c = '/esclookupbusinessbyname';
            database.update(GC_CA_Web_ESC_URL, AccessLevel.SYSTEM_MODE);
        }
        
        GP_Properties__c GC_CA_Web_IDCheck = GP_Properties__c.getInstance('GC_CA_Web_IDCheck');
        if(GC_CA_Web_IDCheck != null){
            GC_CA_Web_IDCheck.Long_value__c = '/searchperson';
            database.update(GC_CA_Web_IDCheck, AccessLevel.SYSTEM_MODE);     
        }
        
        GP_Properties__c GC_CA_Web_SubmitCatCard_DPENV = GP_Properties__c.getInstance('GC_CA_Web_SubmitCatCard_DPENV');
        if(GC_CA_Web_SubmitCatCard_DPENV != null){
            GC_CA_Web_SubmitCatCard_DPENV.Long_value__c = '/PRE';
            database.update(GC_CA_Web_SubmitCatCard_DPENV, AccessLevel.SYSTEM_MODE);
        }
        
        GP_Properties__c GC_CA_Web_SubmitCatCard_URL = GP_Properties__c.getInstance('GC_CA_Web_SubmitCatCard_URL');
        if(GC_CA_Web_SubmitCatCard_URL != null){
            GC_CA_Web_SubmitCatCard_URL.Long_value__c = '/submitcreditcardapplication';
            database.update(GC_CA_Web_SubmitCatCard_URL, AccessLevel.SYSTEM_MODE);  
        }
        
        GP_Properties__c GC_logouturl = GP_Properties__c.getInstance('GC_logouturl');
        if(envName == 'train'){
            GC_logouturl.Long_value__c = 'https://signin.cat.com/cwslogin.onmicrosoft.com/b2c_1a_p2_v1_signin_sf_nonprod/oauth2/v2.0/logout?post_logout_redirect_uri=https://catfinancial--train.sandbox.my.site.com/mycatfinancial/secur/logout.jsp';
            database.update(GC_logouturl, AccessLevel.SYSTEM_MODE);
        }else if(envName == 'sit'){
            GC_logouturl.Long_value__c ='https://signin.cat.com/cwslogin.onmicrosoft.com/b2c_1a_p2_v1_signin_sf_nonprod/oauth2/v2.0/logout?post_logout_redirect_uri=https://catfinancial--Sit.sandbox.my.site.com/mycatfinancial/secur/logout.jsp';
            database.update(GC_logouturl, AccessLevel.SYSTEM_MODE);
        }

        updateConfiguredCustomSettings();
    
    }

    private static void updateConfiguredNamedCredentials(MetadataService_kjhb.MetadataPort metaApiService, Double apiVersion) {
        List<GC_Sandbox_Values_NamedCredentials__mdt> settings = getNamedCredentialSettings();
        if(settings.isEmpty()){
            return;
        }

        Set<String> namedCredentialNames = new Set<String>();
        for(GC_Sandbox_Values_NamedCredentials__mdt setting : settings){
            if(String.isNotBlank(setting.Named_Credential__c)){
                namedCredentialNames.add(setting.Named_Credential__c);
            }
        }
        if(namedCredentialNames.isEmpty()){
            return;
        }

        List<MetadataService_kjhb.NamedCredential> namedCredentialsMetadata = new List<MetadataService_kjhb.NamedCredential>();
        List<String> namedCredentialNameList = new List<String>(namedCredentialNames);
        for(Integer i = 0; i < namedCredentialNameList.size(); i += 10){
            List<String> nameBatch = new List<String>();
            for(Integer j = i; j < i + 10 && j < namedCredentialNameList.size(); j++){
                nameBatch.add(namedCredentialNameList[j]);
            }
            MetadataService_kjhb.IReadResult readResult = metaApiService.readMetadata('NamedCredential', nameBatch);
            if(readResult != null && readResult.getRecords() != null){
                namedCredentialsMetadata.addAll((List<MetadataService_kjhb.NamedCredential>) readResult.getRecords());
            }
        }
        List<MetadataService_kjhb.Metadata> updatedNamedCredentialsMetadata = getConfiguredNamedCredentialUpdates(settings, namedCredentialsMetadata);
        updateMetadataInBatches(metaApiService, updatedNamedCredentialsMetadata);
    }

    @TestVisible
    private static List<MetadataService_kjhb.Metadata> getConfiguredNamedCredentialUpdates(
        List<GC_Sandbox_Values_NamedCredentials__mdt> settings,
        List<MetadataService_kjhb.NamedCredential> namedCredentialsMetadata
    ) {
        List<MetadataService_kjhb.Metadata> updatedNamedCredentialsMetadata = new List<MetadataService_kjhb.Metadata>();
        Map<String, Map<String, GC_Sandbox_Values_NamedCredentials__mdt>> valuesByNamedCredential = new Map<String, Map<String, GC_Sandbox_Values_NamedCredentials__mdt>>();
        for(GC_Sandbox_Values_NamedCredentials__mdt setting : settings){
            Map<String, GC_Sandbox_Values_NamedCredentials__mdt> fieldValues = valuesByNamedCredential.get(setting.Named_Credential__c);
            if(fieldValues == null){
                fieldValues = new Map<String, GC_Sandbox_Values_NamedCredentials__mdt>();
            }
            fieldValues.put(setting.Field_Name__c, setting);
            valuesByNamedCredential.put(setting.Named_Credential__c, fieldValues);
        }

        for(MetadataService_kjhb.NamedCredential namedCredential : namedCredentialsMetadata){
            if(namedCredential == null || String.isBlank(namedCredential.fullName)){
                continue;
            }
            Map<String, GC_Sandbox_Values_NamedCredentials__mdt> fieldValues = valuesByNamedCredential.get(namedCredential.fullName);
            if(fieldValues == null){
                continue;
            }
            Boolean changed = false;
            for(String fieldName : fieldValues.keySet()){
                GC_Sandbox_Values_NamedCredentials__mdt setting = fieldValues.get(fieldName);
                if(fieldName == 'endpoint'){
                    namedCredential.endpoint = setting.Value__c;
                    changed = true;
                } else if(fieldName == 'username'){
                    namedCredential.username = setting.Value__c;
                    changed = true;
                } else if(fieldName == 'password'){
                    namedCredential.password = setting.Value__c;
                    changed = true;
                } else if(fieldName == 'label'){
                    namedCredential.label = setting.Value__c;
                    changed = true;
                } else if(fieldName == 'protocol'){
                    namedCredential.protocol = setting.Value__c;
                    changed = true;
                } else if(fieldName == 'principalType'){
                    namedCredential.principalType = setting.Value__c;
                    changed = true;
                }
            }
            if(changed){
                updatedNamedCredentialsMetadata.add(namedCredential);
            }
        }

        return updatedNamedCredentialsMetadata;
    }

    @TestVisible
    private static List<GC_Sandbox_Values_NamedCredentials__mdt> getNamedCredentialSettings() {
        Map<String, Map<String, GC_Sandbox_Values_NamedCredentials__mdt>> settingsByKey = new Map<String, Map<String, GC_Sandbox_Values_NamedCredentials__mdt>>();
        List<GC_Sandbox_Values_NamedCredentials__mdt> allSettings = Test.isRunningTest() && namedCredentialSettingsForTest != null
            ? namedCredentialSettingsForTest
            : GC_Sandbox_Values_NamedCredentials__mdt.getAll().values();
        for(GC_Sandbox_Values_NamedCredentials__mdt setting : allSettings){
            if(setting.Active__c != true || String.isBlank(setting.Named_Credential__c) || String.isBlank(setting.Field_Name__c)){
                continue;
            }
            String key = setting.Named_Credential__c + '::' + setting.Field_Name__c;
            Map<String, GC_Sandbox_Values_NamedCredentials__mdt> orgSettings = settingsByKey.get(key);
            if(orgSettings == null){
                orgSettings = new Map<String, GC_Sandbox_Values_NamedCredentials__mdt>();
            }
            orgSettings.put(normalizeOrg(setting.Org__c), setting);
            settingsByKey.put(key, orgSettings);
        }

        List<GC_Sandbox_Values_NamedCredentials__mdt> settings = new List<GC_Sandbox_Values_NamedCredentials__mdt>();
        for(String key : settingsByKey.keySet()){
            GC_Sandbox_Values_NamedCredentials__mdt setting = selectSettingForCurrentOrg(settingsByKey.get(key));
            if(setting != null){
                settings.add(setting);
            }
        }
        return settings;
    }

    @TestVisible
    private static void updateConfiguredCustomSettings() {
        List<GC_Sandbox_Values_CustomSettings__mdt> settings = getCustomSettingSettings();
        if(settings.isEmpty()){
            return;
        }

        Map<String, Map<String, SObject>> recordsByTypeAndName = new Map<String, Map<String, SObject>>();
        for(GC_Sandbox_Values_CustomSettings__mdt setting : settings){
            Type t = Type.forName(setting.Object__c);
            if(t == null){
                continue;
            }
            SObject settingRecord = (SObject) t.newInstance();
            Map<String, Schema.SObjectField> fields = settingRecord.getSObjectType().getDescribe().fields.getMap();
            if(!fields.containsKey(setting.Field_Name__c)){
                continue;
            }
            String recordName = setting.Record_Name__c;
            String query = 'SELECT Id, ' + String.escapeSingleQuotes(setting.Field_Name__c) +
                ' FROM ' + String.escapeSingleQuotes(setting.Object__c) +
                ' WHERE Name = :recordName LIMIT 1';
            List<SObject> records = Database.query(query, AccessLevel.SYSTEM_MODE);
            if(records.isEmpty()){
                continue;
            }
            Map<String, SObject> recordsByName = recordsByTypeAndName.get(setting.Object__c);
            if(recordsByName == null){
                recordsByName = new Map<String, SObject>();
            }
            SObject record = recordsByName.get(setting.Record_Name__c);
            if(record == null){
                record = records[0];
            }
            String fieldType = fields.get(setting.Field_Name__c).getDescribe().getType().name().toLowerCase();
            record.put(setting.Field_Name__c, GC_CVA_Utilities.getSfdcValue(fieldType, setting.Value__c));
            recordsByName.put(setting.Record_Name__c, record);
            recordsByTypeAndName.put(setting.Object__c, recordsByName);
        }

        for(String objectName : recordsByTypeAndName.keySet()){
            database.update(recordsByTypeAndName.get(objectName).values(), AccessLevel.SYSTEM_MODE);
        }
    }

    private static List<GC_Sandbox_Values_CustomSettings__mdt> getCustomSettingSettings() {
        Map<String, Map<String, GC_Sandbox_Values_CustomSettings__mdt>> settingsByKey = new Map<String, Map<String, GC_Sandbox_Values_CustomSettings__mdt>>();
        List<GC_Sandbox_Values_CustomSettings__mdt> allSettings = Test.isRunningTest() && customSettingSettingsForTest != null
            ? customSettingSettingsForTest
            : GC_Sandbox_Values_CustomSettings__mdt.getAll().values();
        for(GC_Sandbox_Values_CustomSettings__mdt setting : allSettings){
            if(setting.Active__c != true || String.isBlank(setting.Object__c) || String.isBlank(setting.Record_Name__c) || String.isBlank(setting.Field_Name__c)){
                continue;
            }
            String key = setting.Object__c + '::' + setting.Record_Name__c + '::' + setting.Field_Name__c;
            Map<String, GC_Sandbox_Values_CustomSettings__mdt> orgSettings = settingsByKey.get(key);
            if(orgSettings == null){
                orgSettings = new Map<String, GC_Sandbox_Values_CustomSettings__mdt>();
            }
            orgSettings.put(normalizeOrg(setting.Org__c), setting);
            settingsByKey.put(key, orgSettings);
        }

        List<GC_Sandbox_Values_CustomSettings__mdt> settings = new List<GC_Sandbox_Values_CustomSettings__mdt>();
        for(String key : settingsByKey.keySet()){
            GC_Sandbox_Values_CustomSettings__mdt setting = selectSettingForCurrentOrg(settingsByKey.get(key));
            if(setting != null){
                settings.add(setting);
            }
        }
        return settings;
    }

    @TestVisible
    private static List<Metadata.CustomMetadata> getConfiguredSandboxCustomMetadata() {
        List<Metadata.CustomMetadata> returnList = new List<Metadata.CustomMetadata>();
        List<GC_Sandbox_Values_CustomMetadata__mdt> settings = getCustomMetadataSettings();
        if(settings.isEmpty()){
            return returnList;
        }

        Map<String, Map<String, Map<String, Object>>> sandboxValueMap = new Map<String, Map<String, Map<String, Object>>>();
        Map<String, Map<String, Schema.SObjectField>> fieldMap = new Map<String, Map<String, Schema.SObjectField>>();
        for(GC_Sandbox_Values_CustomMetadata__mdt setting : settings){
            if(!fieldMap.containsKey(setting.Object__c)){
                Type t = Type.forName(setting.Object__c);
                if(t == null){
                    continue;
                }
                SObject obj = (SObject) t.newInstance();
                fieldMap.put(setting.Object__c, obj.getSObjectType().getDescribe().fields.getMap());
            }

            Map<String, Schema.SObjectField> fields = fieldMap.get(setting.Object__c);
            if(fields == null || !fields.containsKey(setting.Field_Name__c)){
                continue;
            }

            Map<String, Map<String, Object>> objFieldValues = sandboxValueMap.get(setting.Object__c);
            if(objFieldValues == null){
                objFieldValues = new Map<String, Map<String, Object>>();
            }
            Map<String, Object> fieldValues = objFieldValues.get(setting.Record_Name__c);
            if(fieldValues == null){
                fieldValues = new Map<String, Object>();
            }
            String fieldType = fields.get(setting.Field_Name__c).getDescribe().getType().name().toLowerCase();
            fieldValues.put(setting.Field_Name__c, GC_CVA_Utilities.getSfdcValue(fieldType, setting.Value__c));
            objFieldValues.put(setting.Record_Name__c, fieldValues);
            sandboxValueMap.put(setting.Object__c, objFieldValues);
        }

        for(String metaDataType : sandboxValueMap.keySet()){
            Map<String, Map<String, Object>> objFieldValues = sandboxValueMap.get(metaDataType);
            Set<String> developerNames = objFieldValues.keySet();
            String query = 'SELECT Id, MasterLabel, DeveloperName FROM ' + String.escapeSingleQuotes(metaDataType) +
                ' WHERE DeveloperName IN :developerNames';
            for(SObject obj : Database.query(query, AccessLevel.SYSTEM_MODE)){
                String developerName = (String) obj.get('DeveloperName');
                String masterLabel = (String) obj.get('MasterLabel');
                Map<String, Object> fieldValues = objFieldValues.get(developerName);
                if(fieldValues == null || fieldValues.isEmpty()){
                    continue;
                }
                Metadata.CustomMetadata metadataRec = new Metadata.CustomMetadata();
                metadataRec.fullName = metaDataType + '.' + developerName;
                metadataRec.label = masterLabel;
                for(String fieldName : fieldValues.keySet()){
                    Metadata.CustomMetadataValue updatedField = new Metadata.CustomMetadataValue();
                    updatedField.field = fieldName;
                    updatedField.value = fieldValues.get(fieldName);
                    metadataRec.values.add(updatedField);
                }
                returnList.add(metadataRec);
            }
        }

        return returnList;
    }

    private static List<GC_Sandbox_Values_CustomMetadata__mdt> getCustomMetadataSettings() {
        Map<String, Map<String, GC_Sandbox_Values_CustomMetadata__mdt>> settingsByKey = new Map<String, Map<String, GC_Sandbox_Values_CustomMetadata__mdt>>();
        List<GC_Sandbox_Values_CustomMetadata__mdt> allSettings = Test.isRunningTest() && customMetadataSettingsForTest != null
            ? customMetadataSettingsForTest
            : GC_Sandbox_Values_CustomMetadata__mdt.getAll().values();
        for(GC_Sandbox_Values_CustomMetadata__mdt setting : allSettings){
            if(setting.Active__c != true || String.isBlank(setting.Object__c) || String.isBlank(setting.Record_Name__c) || String.isBlank(setting.Field_Name__c)){
                continue;
            }
            String key = setting.Object__c + '::' + setting.Record_Name__c + '::' + setting.Field_Name__c;
            Map<String, GC_Sandbox_Values_CustomMetadata__mdt> orgSettings = settingsByKey.get(key);
            if(orgSettings == null){
                orgSettings = new Map<String, GC_Sandbox_Values_CustomMetadata__mdt>();
            }
            orgSettings.put(normalizeOrg(setting.Org__c), setting);
            settingsByKey.put(key, orgSettings);
        }

        List<GC_Sandbox_Values_CustomMetadata__mdt> settings = new List<GC_Sandbox_Values_CustomMetadata__mdt>();
        for(String key : settingsByKey.keySet()){
            GC_Sandbox_Values_CustomMetadata__mdt setting = selectSettingForCurrentOrg(settingsByKey.get(key));
            if(setting != null){
                settings.add(setting);
            }
        }
        return settings;
    }

    @TestVisible
    private static void updateConfiguredScheduledApex() {
        for(GC_Sandbox_Values_ScheduledApex__mdt setting : getScheduledApexSettings()){
            if(setting.Action__c == 'Abort' || setting.Action__c == 'Reschedule'){
                abortScheduledJob(setting.Job_Name__c);
            }
            if(setting.Action__c == 'Schedule' || setting.Action__c == 'Reschedule'){
                if(String.isBlank(setting.Apex_Class__c) || String.isBlank(setting.Cron_Expression__c) || Test.isRunningTest()){
                    continue;
                }
                Type schedulerType = Type.forName(setting.Apex_Class__c);
                if(schedulerType == null){
                    continue;
                }
                Object scheduler = schedulerType.newInstance();
                if(scheduler instanceof Schedulable){
                    System.schedule(setting.Job_Name__c, setting.Cron_Expression__c, (Schedulable) scheduler);
                }
            }
        }
    }

    private static void abortScheduledJob(String jobName) {
        if(String.isBlank(jobName)){
            return;
        }
        List<CronTrigger> cronJobs = [
            SELECT Id
            FROM CronTrigger
            WHERE CronJobDetail.Name = :jobName
            WITH SYSTEM_MODE
        ];
        for(CronTrigger cronJob : cronJobs){
            System.abortJob(cronJob.Id);
        }
    }

    private static List<GC_Sandbox_Values_ScheduledApex__mdt> getScheduledApexSettings() {
        Map<String, Map<String, GC_Sandbox_Values_ScheduledApex__mdt>> settingsByKey = new Map<String, Map<String, GC_Sandbox_Values_ScheduledApex__mdt>>();
        List<GC_Sandbox_Values_ScheduledApex__mdt> allSettings = Test.isRunningTest() && scheduledApexSettingsForTest != null
            ? scheduledApexSettingsForTest
            : GC_Sandbox_Values_ScheduledApex__mdt.getAll().values();
        for(GC_Sandbox_Values_ScheduledApex__mdt setting : allSettings){
            if(setting.Active__c != true || String.isBlank(setting.Job_Name__c) || String.isBlank(setting.Action__c)){
                continue;
            }
            Map<String, GC_Sandbox_Values_ScheduledApex__mdt> orgSettings = settingsByKey.get(setting.Job_Name__c);
            if(orgSettings == null){
                orgSettings = new Map<String, GC_Sandbox_Values_ScheduledApex__mdt>();
            }
            orgSettings.put(normalizeOrg(setting.Org__c), setting);
            settingsByKey.put(setting.Job_Name__c, orgSettings);
        }

        List<GC_Sandbox_Values_ScheduledApex__mdt> settings = new List<GC_Sandbox_Values_ScheduledApex__mdt>();
        for(String key : settingsByKey.keySet()){
            GC_Sandbox_Values_ScheduledApex__mdt setting = selectSettingForCurrentOrg(settingsByKey.get(key));
            if(setting != null){
                settings.add(setting);
            }
        }
        return settings;
    }

    private static String getCurrentSandboxOrgName() {
        String server = URL.getOrgDomainUrl().getHost();
        String envName = server.substring(0, server.indexOf('.')).toLowerCase();
        if(envName.contains('--')){
            envName = envName.split('--')[1];
        }
        if(Test.isRunningTest()){
            envName = 'test';
        }
        return envName;
    }

    private static Boolean isCurrentDevOrg() {
        return !new List<String>{'sit', 'train'}.contains(getCurrentSandboxOrgName());
    }

    @TestVisible
    private static String normalizeOrg(String orgName) {
        if(String.isBlank(orgName)){
            return 'all';
        }
        return orgName.toLowerCase();
    }

    @TestVisible
    private static GC_Sandbox_Values_CustomMetadata__mdt selectSettingForCurrentOrg(Map<String, GC_Sandbox_Values_CustomMetadata__mdt> orgSettings) {
        String envName = getCurrentSandboxOrgName();
        if(orgSettings.containsKey(envName)){
            return orgSettings.get(envName);
        }
        if(isCurrentDevOrg() && orgSettings.containsKey('dev')){
            return orgSettings.get('dev');
        }
        return orgSettings.get('all');
    }

    @TestVisible
    private static GC_Sandbox_Values_NamedCredentials__mdt selectSettingForCurrentOrg(Map<String, GC_Sandbox_Values_NamedCredentials__mdt> orgSettings) {
        String envName = getCurrentSandboxOrgName();
        if(orgSettings.containsKey(envName)){
            return orgSettings.get(envName);
        }
        if(isCurrentDevOrg() && orgSettings.containsKey('dev')){
            return orgSettings.get('dev');
        }
        return orgSettings.get('all');
    }

    @TestVisible
    private static GC_Sandbox_Values_CustomSettings__mdt selectSettingForCurrentOrg(Map<String, GC_Sandbox_Values_CustomSettings__mdt> orgSettings) {
        String envName = getCurrentSandboxOrgName();
        if(orgSettings.containsKey(envName)){
            return orgSettings.get(envName);
        }
        if(isCurrentDevOrg() && orgSettings.containsKey('dev')){
            return orgSettings.get('dev');
        }
        return orgSettings.get('all');
    }

    @TestVisible
    private static GC_Sandbox_Values_ScheduledApex__mdt selectSettingForCurrentOrg(Map<String, GC_Sandbox_Values_ScheduledApex__mdt> orgSettings) {
        String envName = getCurrentSandboxOrgName();
        if(orgSettings.containsKey(envName)){
            return orgSettings.get(envName);
        }
        if(isCurrentDevOrg() && orgSettings.containsKey('dev')){
            return orgSettings.get('dev');
        }
        return orgSettings.get('all');
    }

    private static void updateMetadataInBatches(MetadataService_kjhb.MetadataPort metaApiService, List<MetadataService_kjhb.Metadata> metadataRecords) {
        for(Integer i = 0; i < metadataRecords.size(); i += 10){
            List<MetadataService_kjhb.Metadata> batch = new List<MetadataService_kjhb.Metadata>();
            for(Integer j = i; j < i + 10 && j < metadataRecords.size(); j++){
                batch.add(metadataRecords[j]);
            }
            metaApiService.updateMetadata(batch);
        }
    }

    private static List<Metadata.CustomMetadata> getCvaSandboxMetadata() {
        List<Metadata.CustomMetadata> returnList = new List<Metadata.CustomMetadata>();
		Boolean canRun = Type.forName('GC_CVA_Sandbox_Setting__mdt') != null;
        if(canRun){
			String ALL = 'all';
			String DEV = 'dev';
			String server = URL.getOrgDomainUrl().getHost();
			String envName = server.substring(0 ,server.indexOf('.'));
			if(envName.contains('--')){
			   envName = envName.split('--')[1];
			}
			Boolean isDevOrg = ! new List<String>{'sit','train'}.contains(envName);
			List<String> orgs = new List<String>{ALL, envName};
			if(isDevOrg){
				orgs.add(DEV);
			}
			Map<String,Map<String,Map<String,Object>>> sandboxValueMap = new Map<String, Map<String,Map<String,Object>>>();
			Map<String, Map<String, Schema.SObjectField>> fieldMap = new Map<String, Map<String, Schema.SObjectField>>();
			List<GC_CVA_Sandbox_Setting__mdt> allSandboxSettings = GC_CVA_Sandbox_Setting__mdt.getAll().values();
			List<GC_CVA_Sandbox_Setting__mdt> sandboxSettings = new List<GC_CVA_Sandbox_Setting__mdt>();
			Map<String, Map<String, GC_CVA_Sandbox_Setting__mdt>> sandboxSettingMap = new Map<String, Map<String, GC_CVA_Sandbox_Setting__mdt>>();
			for(GC_CVA_Sandbox_Setting__mdt setting : allSandboxSettings){
				if(setting.Metadata_Type__c=='Custom Metadata'){
					String key = setting.Object__c + '::' +  setting.Record_Name__c + '::' + setting.Field_Name__c;
					Map<String, GC_CVA_Sandbox_Setting__mdt> settingMap = sandboxSettingMap.get(key);
					if(settingMap==null){
						settingMap = new Map<String, GC_CVA_Sandbox_Setting__mdt>();
					}
					String org = setting.Org__c;
					if(org==null){
						org = ALL;
					}
					settingMap.put(org, setting);
					sandboxSettingMap.put(key, settingMap);
				}
			}
			for(String key : sandboxSettingMap.keySet()){
				Boolean isValidRecord = false;
				Map<String, GC_CVA_Sandbox_Setting__mdt> settingMap = sandboxSettingMap.get(key);
				if(settingMap!=null){
					if(settingMap.containsKey(envName) && settingMap.get(envName)!=null){
						sandboxSettings.add(settingMap.get(envName));
						isValidRecord = true;
					} else if(isDevOrg && settingMap.containsKey(DEV) && settingMap.get(DEV)!=null){
						sandboxSettings.add(settingMap.get(DEV));
						isValidRecord = true;
					} else if(settingMap.containsKey(ALL) && settingMap.get(ALL)!=null){
						sandboxSettings.add(settingMap.get(ALL));
						isValidRecord = true;
					}
					if(isValidRecord){
						fieldMap.put(key.substringBefore('::'), null);
					}
				}
			}
			if(!fieldMap.isEmpty()){
				for(String typeName : fieldMap.keySet()){
					Type t = Type.forName(typeName);
					if(t!=null){
						SObject obj = (SObject) t.newInstance();
						Map<String, Schema.SObjectField> fields = obj.getSObjectType().getDescribe().fields.getMap();
						fieldMap.put(typeName, fields);
					}
				}
				for(GC_CVA_Sandbox_Setting__mdt setting : sandboxSettings){
					if(setting.Metadata_Type__c=='Custom Metadata' && orgs.contains(setting.Org__c)){
						Map<String, Schema.SObjectField> fields = fieldMap.get(setting.Object__c);
						if(fields!=null){
							Schema.SObjectField field = fields.get(setting.Field_Name__c);
							if(field!=null){
								Map<String,Map<String,Object>> objFieldValues = sandboxValueMap.get(setting.Object__c);
								if(objFieldValues==null){
									objFieldValues = new Map<String,Map<String,Object>>();
								}
								Map<String, Object> fieldValues = objFieldValues.get(setting.Record_Name__c);
								if(fieldValues==null){
									fieldValues = new Map<String,Object>();
								}
								String fieldType = field.getDescribe().getType().name().toLowerCase();
								fieldValues.put(setting.Field_Name__c, GC_CVA_Utilities.getSfdcValue(fieldType, setting.Value__c));
								objFieldValues.put(setting.Record_Name__c, fieldValues);
								sandboxValueMap.put(setting.Object__c, objFieldValues);
							}
						}
					}
				}
			}
			if(!sandboxValueMap.isEmpty()){
				for(String metaDataType : sandboxValueMap.keySet()){
					Map<String,Map<String,Object>> objFieldValues = sandboxValueMap.get(metaDataType);
					if(objFieldValues!=null){
						Set<String> developerNames = sandboxValueMap.get(metaDataType).keySet();
						/*
						List<String> fieldsToQuery = new List<String>();
						for(Schema.SObjectField field : fieldMap.get(metaDataType)){
							if(field.getDescribe().isAccessible()){
								fieldsToQuery.add(field.getDescribe().getName());
							}
						}
						String query = 'SELECT ' + String.join(fieldsToQuery, ',') + ' FROM ' + String.escapeSingleQuotes(metaDataType) + */
						String query = 'SELECT Id, MasterLabel, DeveloperName FROM ' + String.escapeSingleQuotes(metaDataType) +
										' WHERE DeveloperName IN :developerNames';
						for(SObject obj : Database.query(query, AccessLevel.SYSTEM_MODE)){
							String developerName = (String) obj.get('DeveloperName');
							String masterLabel = (String) obj.get('MasterLabel');
							Map<String, Object> fieldValues = objFieldValues.get(developerName);
							if(fieldValues!=null && !fieldValues.isEmpty()){
								Metadata.CustomMetadata metadataRec = new Metadata.CustomMetadata();
								metadataRec.fullName = metaDataType + '.' + developerName;
								metadataRec.label = masterLabel;
								for(String fieldName : fieldValues.keySet()){
									Metadata.CustomMetadataValue updatedField = new Metadata.CustomMetadataValue();
									updatedField.field = fieldName;
									updatedField.value = fieldValues.get(fieldName);
									metadataRec.values.add(updatedField);
								}/*
								for(String fieldName : fieldsToQuery){
									Metadata.CustomMetadataValue updatedField = new Metadata.CustomMetadataValue();
									updatedField.field = fieldName;
									updatedField.value = obj.get(fieldName);
									if(fieldValues.containsKey(fieldName)){
										Object value = fieldValues.get(fieldName);
										updatedField.value = value;
									}
									metadataRec.values.add(updatedField);
								}*/
								returnList.add(metadataRec);
							}
						}
					}
				}
			}
        }
        return returnList;
    }

    public static void executeRecordCleanupBatch() {
        Integer existingJobCount = [
            SELECT COUNT()
            FROM CronTrigger
            WHERE CronJobDetail.Name = 'Daily Batch Job'
            WITH SYSTEM_MODE
        ];
        if(existingJobCount > 0){
            return;
        }
        String cronExp = '0 0 2 * * ?'; // 2 AM every day
        System.schedule('Daily Batch Job', cronExp, new GC_RecordCleanupBatchScheduler());
    }
    
   /*
   Method to change profiles of users having 'Developer-PROD' profile
   00D8A000000Cs76 -> TRAIN org id
   00DA0000000ISQa -> PROD org id
   
   @future
   global static void changeProfiles(Id envId){
       if(envId != '00DA0000000ISQa'){
           system.debug('******Not PROD');
           List<User> UserListToUpdate = new List<User>();
           List<User> UserList = new List<User>();
           
           UserList = [select id, profileId,Elevated_Access_Reason__c from user where profile.name = 'Developer-PROD' and isactive = true];
           system.debug('******UserList size: '+UserList.size());
           
           if(UserList != null && UserList.size() > 0){
               String profileName = '';
               if(envId == '00D8A000000Cs76'){  //For TRAIN
                   profileName = 'Developer-Train';
               }
               else{  //Sandboxes except TRAIN
                   profileName = 'System Administrator';
               }
               
               system.debug('******profileName: '+profileName);
               List<Profile> profliList = new List<Profile>(); 
               profliList = [select id from Profile where name = :profileName];
               system.debug('******profliList: '+profliList);
               
               if(profliList != null && profliList.size() > 0){
                   for(User userObj : UserList){
                       userObj.profileId = profliList[0].Id;
                       if(userObj.Elevated_Access_Reason__c == null){
                           userObj.Elevated_Access_Reason__c = 'Deployment';
                       }
                       UserListToUpdate.add(userObj);
                   }
                   
                   system.debug('********UserListToUpdate: '+UserListToUpdate);
                   if(UserListToUpdate != null && UserListToUpdate.size() > 0){
                       if(Test.isRunningTest()){  //to avoid mixed DML exception
                           System.runAs(new User(Id = Userinfo.getUserId())){
                              update UserListToUpdate;
                           } 
                       }
                       else
                          update UserListToUpdate;
                   }
               }
           }
       }
   }*/
   
}
