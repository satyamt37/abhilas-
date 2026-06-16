@isTest
public class SandboxPostRefreshScript_UT{
    public static testMethod void runTest(){
        
        Profile profile  = [select id from Profile where name = 'System Administrator'];
        
        Data_Refresh__c dr = new Data_Refresh__c();
        dr.Name = 'test DR';
        dr.Environment__c = 'Production';
        insert dr;
        
        User userObj = new User(Alias = 'standt', Email='standarduser@testorg.com', 
        EmailEncodingKey='UTF-8', LastName='TestClassUser', LanguageLocaleKey='en_US', 
        LocaleSidKey='en_US', ProfileId = profile.id, isactive = true,
        FederationIdentifier = 'TestClassUser@TestClass.com.testenv',
        TimeZoneSidKey='America/Los_Angeles', UserName='TestClassUser@TestClass.com.testenv');
        insert userObj;   
        
        VisionLink_Properties__c visionLink = new VisionLink_Properties__c();
        visionLink.name = 'Environment';
        insert visionLink;
        
        Admin_Setting__c admSett = new Admin_Setting__c();
        admSett.name = 'WPS URL';
        admSett.text_value__c = 'https://fpdwsq.rd.cat.com';
        insert admSett;
        
        Admin_Setting__c admSett1 = new Admin_Setting__c();
        admSett1.name = 'Registeration_URL';
        insert admSett1;
        
        Admin_Setting__c admSett2 = new Admin_Setting__c();
        admSett2.name = 'CWS_Login_URL';
        insert admSett2;
        
        Admin_Setting__c admSett3 = new Admin_Setting__c();
        admSett3.name = 'Att URL';
        insert admSett3;
        
        CP_Properties__c CP_Prop = new CP_Properties__c();
        CP_Prop.name = 'CWS URL';
        CP_Prop.value__c = 'https://cws-ws-sf.rd.cat.com';
        insert CP_Prop;
        
        CRM_Endpoints__c eis = new CRM_Endpoints__c();
        eis.name = 'EIS';
        insert eis;
        
        CRM_Endpoints__c vmt = new CRM_Endpoints__c();
        vmt.name = 'VMT Endpoint';
        insert vmt;
        
        CP_Properties__c wps = new CP_Properties__c();
        wps.name = 'WPS Environment-QuickRemit';
        insert wps;
        
        //Customsettings
        insert new CP_CountrySettings__c(
           Name = 'US'
        );
        insert new GP_Properties__c(
           Name = 'GP_AmortEISIIBURL'
       	);
        insert new GP_Properties__c(
           Name = 'GP_OpenItemsEISIIBURL'
       	);
        insert new GP_Properties__c(
           Name = 'GP_PaymentHistoryEISIIBURL'
       	);
        insert new GP_Properties__c(
           Name = 'GP_PayoffEISIIBURL'
       	);
        insert new GP_Properties__c(
           Name = 'GP_CreateCWSAPI'
       	);
        insert new GP_Properties__c(
           Name = 'GP_GetCWSUserDataAPI'
       	);
        insert new GP_Properties__c(
            Name = 'GC_CA_Web_DPENV'
        );        
        insert new GP_Properties__c(
            Name = 'GC_MyCATFinancial_Base_Url' 
        );        
        insert new GP_Properties__c(
            Name = 'Global_CWS_LoginMCF_URL' 
        );        
        insert new GP_Properties__c(
            Name = 'OCA_Email_Link'
        );        
        insert new GP_Properties__c(
            Name = 'OCA_Sublink' 
        );        
        insert new GP_Properties__c(
            Name = 'OCA_Tab_Sublink' 
        );    
        insert new GP_Properties__c(
            Name = 'GC_CA_WebEidSecondCall'
        );        
        insert new GP_Properties__c(
            Name = 'GC_CA_Web_BLAZE_DPENV' 
        );        
        insert new GP_Properties__c(
            Name = 'GC_CA_Web_BLAZE_URL' 
        );    
        insert new GP_Properties__c(
            Name = 'GC_CA_Web_CLEARID_DPENV'
        );        
        insert new GP_Properties__c(
            Name = 'GC_CA_Web_CLEARID_URL' 
        );        
        insert new GP_Properties__c(
            Name = 'GC_CA_Web_CredEIDCallOut' 
        ); 
        insert new GP_Properties__c(
            Name = 'GC_CA_Web_EIDCallOut'
        );        
        insert new GP_Properties__c(
            Name = 'GC_CA_Web_EIDSecondCallOut' 
        );        
        insert new GP_Properties__c(
            Name = 'GC_CA_Web_ESC_DPENV' 
        );       
        insert new GP_Properties__c(
            Name = 'GC_CA_Web_ESC_URL' 
        );  
        insert new GP_Properties__c(
            Name = 'GC_CA_Web_IDCheck'
        );        
        insert new GP_Properties__c(
            Name = 'GC_CA_Web_SubmitCatCard_DPENV' 
        );        
        insert new GP_Properties__c(
            Name = 'GC_CA_Web_SubmitCatCard_URL' 
        );       
        insert new GP_Properties__c(
            Name = 'GC_logouturl' 
        );          
        
        IST__SuperTRUMP_Settings__c superT = new IST__SuperTRUMP_Settings__c();
        superT.IST__ExtUI_Resource__c = 'test';
        superT.IST__Client_Certificate_Name__c = 'test';
        superT.IST__SF_Rest_URL__c = 'test';
        superT.IST__ST_Help_URL__c = 'test';
        superT.IST__ST_Server_URL__c = 'test';
        superT.name = 'Setup';
        insert superT;
        
        Group group1 = new Group(Name='group name', type='Queue',email='test@test.com');
        insert group1;
        
    /*    List<CronJobDetail> jobList = new List<CronJobDetail>();
        jobList = [SELECT Id, Name, JobType FROM CronJobDetail WHERE Name  = 'Dealer Deactivation 90 Days'];

        if(jobList == null || jobList.size() == 0){
            CP_DealerDeactivation_Sch b = new CP_DealerDeactivation_Sch();
            String sch = '0 0 23 * * ?'; 
            system.schedule('Dealer Deactivation 90 Days', sch, b); 
        }*/ 
        
	SandboxPostRefreshScript ClassInstance = new SandboxPostRefreshScript();
	System.runAs(userObj){
		Test.startTest();
		Test.testSandboxPostCopyScript(ClassInstance, UserInfo.getOrganizationId(), UserInfo.getOrganizationId(), 'test');
		system.assertEquals('testenv', [select Id, Environment__c from Data_Refresh__c][0].Environment__c);
		system.assertEquals('https://fpdwsq.rd.cat.com', Admin_Setting__c.getInstance('WPS URL').text_value__c);
		System.assertEquals('https://cws-ws-sf.rd.cat.com', CP_Properties__c.getInstance('CWS URL').value__c);
		Test.stopTest(); 
	}
	    
    }

    @isTest
    static void configuredCustomSettingsAreApplied() {
        insert new GP_Properties__c(Name = 'Codex_Config_Test');

        SandboxPostRefreshScript.customSettingSettingsForTest = new List<GC_Sandbox_Values_CustomSettings__mdt>{
            new GC_Sandbox_Values_CustomSettings__mdt(
                Active__c = false,
                Object__c = 'GP_Properties__c',
                Record_Name__c = 'Codex_Config_Test',
                Field_Name__c = 'Long_value__c',
                Org__c = 'test',
                Value__c = 'ignored'
            ),
            new GC_Sandbox_Values_CustomSettings__mdt(
                Active__c = true,
                Object__c = 'Not_A_Real_Setting__c',
                Record_Name__c = 'Codex_Config_Test',
                Field_Name__c = 'Long_value__c',
                Org__c = 'test',
                Value__c = 'ignored'
            ),
            new GC_Sandbox_Values_CustomSettings__mdt(
                Active__c = true,
                Object__c = 'GP_Properties__c',
                Record_Name__c = 'Codex_Config_Test',
                Field_Name__c = 'Long_value__c',
                Org__c = 'test',
                Value__c = 'configured value'
            )
        };

        Test.startTest();
        SandboxPostRefreshScript.updateConfiguredCustomSettings();
        Test.stopTest();

        System.assertEquals(
            'configured value',
            GP_Properties__c.getInstance('Codex_Config_Test').Long_value__c
        );
    }

    @isTest
    static void configuredCustomMetadataBuildsDeploymentRecords() {
        SandboxPostRefreshScript.customMetadataSettingsForTest = new List<GC_Sandbox_Values_CustomMetadata__mdt>{
            new GC_Sandbox_Values_CustomMetadata__mdt(
                Active__c = true,
                Object__c = 'Not_A_Real_Metadata__mdt',
                Record_Name__c = 'vt_URL',
                Field_Name__c = 'Value__c',
                Org__c = 'test',
                Value__c = 'ignored'
            ),
            new GC_Sandbox_Values_CustomMetadata__mdt(
                Active__c = true,
                Object__c = 'GC_CVA_Sandbox_Setting__mdt',
                Record_Name__c = 'vt_URL',
                Field_Name__c = 'Value__c',
                Org__c = 'test',
                Value__c = 'TESTVALUE'
            )
        };

        Test.startTest();
        List<Metadata.CustomMetadata> metadataRecords = SandboxPostRefreshScript.getConfiguredSandboxCustomMetadata();
        Test.stopTest();

        System.assert(!metadataRecords.isEmpty(), 'Expected a custom metadata deployment record.');
        System.assertEquals('GC_CVA_Sandbox_Setting__mdt.vt_URL', metadataRecords[0].fullName);
        System.assertEquals('Value__c', metadataRecords[0].values[0].field);
        System.assertEquals('TESTVALUE', metadataRecords[0].values[0].value);
    }

    @isTest
    static void configuredScheduledApexHandlesMetadataRows() {
        SandboxPostRefreshScript.scheduledApexSettingsForTest = new List<GC_Sandbox_Values_ScheduledApex__mdt>{
            new GC_Sandbox_Values_ScheduledApex__mdt(
                Active__c = false,
                Job_Name__c = 'Inactive Job',
                Action__c = 'Abort',
                Org__c = 'test'
            ),
            new GC_Sandbox_Values_ScheduledApex__mdt(
                Active__c = true,
                Job_Name__c = 'Missing Job',
                Action__c = 'Abort',
                Org__c = 'test'
            ),
            new GC_Sandbox_Values_ScheduledApex__mdt(
                Active__c = true,
                Job_Name__c = 'Daily Batch Job',
                Action__c = 'Schedule',
                Apex_Class__c = 'GC_RecordCleanupBatchScheduler',
                Cron_Expression__c = '0 0 2 * * ?',
                Org__c = 'test'
            )
        };

        Test.startTest();
        SandboxPostRefreshScript.updateConfiguredScheduledApex();
        Test.stopTest();

        System.assertEquals('all', SandboxPostRefreshScript.normalizeOrg(null));
        System.assertEquals('train', SandboxPostRefreshScript.normalizeOrg('TRAIN'));
    }

    @isTest
    static void configuredNamedCredentialValuesAreMapped() {
        MetadataService_kjhb.NamedCredential namedCredential = new MetadataService_kjhb.NamedCredential();
        namedCredential.fullName = 'Codex_Named_Credential';
        namedCredential.endpoint = 'https://old.example.com';

        List<GC_Sandbox_Values_NamedCredentials__mdt> settings = new List<GC_Sandbox_Values_NamedCredentials__mdt>{
            new GC_Sandbox_Values_NamedCredentials__mdt(
                Active__c = true,
                Named_Credential__c = 'Codex_Named_Credential',
                Field_Name__c = 'endpoint',
                Org__c = 'test',
                Value__c = 'https://new.example.com'
            ),
            new GC_Sandbox_Values_NamedCredentials__mdt(
                Active__c = true,
                Named_Credential__c = 'Codex_Named_Credential',
                Field_Name__c = 'username',
                Org__c = 'test',
                Value__c = 'sandbox-user'
            ),
            new GC_Sandbox_Values_NamedCredentials__mdt(
                Active__c = true,
                Named_Credential__c = 'Codex_Named_Credential',
                Field_Name__c = 'protocol',
                Org__c = 'test',
                Value__c = 'Password'
            ),
            new GC_Sandbox_Values_NamedCredentials__mdt(
                Active__c = true,
                Named_Credential__c = 'Codex_Named_Credential',
                Field_Name__c = 'password',
                Org__c = 'test',
                Value__c = 'sandbox-password'
            ),
            new GC_Sandbox_Values_NamedCredentials__mdt(
                Active__c = true,
                Named_Credential__c = 'Codex_Named_Credential',
                Field_Name__c = 'label',
                Org__c = 'test',
                Value__c = 'Sandbox Label'
            ),
            new GC_Sandbox_Values_NamedCredentials__mdt(
                Active__c = true,
                Named_Credential__c = 'Codex_Named_Credential',
                Field_Name__c = 'principalType',
                Org__c = 'test',
                Value__c = 'NamedUser'
            )
        };

        Test.startTest();
        List<MetadataService_kjhb.Metadata> updates = SandboxPostRefreshScript.getConfiguredNamedCredentialUpdates(
            settings,
            new List<MetadataService_kjhb.NamedCredential>{
                null,
                new MetadataService_kjhb.NamedCredential(),
                new MetadataService_kjhb.NamedCredential(),
                namedCredential
            }
        );
        Test.stopTest();

        System.assertEquals(1, updates.size());
        MetadataService_kjhb.NamedCredential updatedNamedCredential =
            (MetadataService_kjhb.NamedCredential) updates[0];
        System.assertEquals('https://new.example.com', updatedNamedCredential.endpoint);
        System.assertEquals('sandbox-user', updatedNamedCredential.username);
        System.assertEquals('Password', updatedNamedCredential.protocol);
        System.assertEquals('sandbox-password', updatedNamedCredential.password);
        System.assertEquals('Sandbox Label', updatedNamedCredential.label);
        System.assertEquals('NamedUser', updatedNamedCredential.principalType);
    }

    @isTest
    static void configuredSettingSelectionUsesOrgPrecedence() {
        SandboxPostRefreshScript.namedCredentialSettingsForTest = new List<GC_Sandbox_Values_NamedCredentials__mdt>{
            new GC_Sandbox_Values_NamedCredentials__mdt(
                Active__c = false,
                Named_Credential__c = 'Ignored',
                Field_Name__c = 'endpoint',
                Org__c = 'test',
                Value__c = 'ignored'
            ),
            new GC_Sandbox_Values_NamedCredentials__mdt(
                Active__c = true,
                Named_Credential__c = 'Codex_Named_Credential',
                Field_Name__c = 'endpoint',
                Org__c = 'all',
                Value__c = 'all-value'
            ),
            new GC_Sandbox_Values_NamedCredentials__mdt(
                Active__c = true,
                Named_Credential__c = 'Codex_Named_Credential',
                Field_Name__c = 'endpoint',
                Org__c = 'dev',
                Value__c = 'dev-value'
            ),
            new GC_Sandbox_Values_NamedCredentials__mdt(
                Active__c = true,
                Named_Credential__c = 'Codex_Named_Credential',
                Field_Name__c = 'endpoint',
                Org__c = 'test',
                Value__c = 'test-value'
            )
        };

        List<GC_Sandbox_Values_NamedCredentials__mdt> namedCredentialSettings =
            SandboxPostRefreshScript.getNamedCredentialSettings();
        System.assertEquals(1, namedCredentialSettings.size());
        System.assertEquals('test-value', namedCredentialSettings[0].Value__c);

        GC_Sandbox_Values_CustomMetadata__mdt customMetadataSetting =
            new GC_Sandbox_Values_CustomMetadata__mdt(Value__c = 'metadata-test');
        System.assertEquals(
            customMetadataSetting,
            SandboxPostRefreshScript.selectSettingForCurrentOrg(
                new Map<String, GC_Sandbox_Values_CustomMetadata__mdt>{ 'test' => customMetadataSetting }
            )
        );

        GC_Sandbox_Values_CustomSettings__mdt customSetting =
            new GC_Sandbox_Values_CustomSettings__mdt(Value__c = 'settings-dev');
        System.assertEquals(
            customSetting,
            SandboxPostRefreshScript.selectSettingForCurrentOrg(
                new Map<String, GC_Sandbox_Values_CustomSettings__mdt>{ 'dev' => customSetting }
            )
        );

        GC_Sandbox_Values_ScheduledApex__mdt scheduledApexSetting =
            new GC_Sandbox_Values_ScheduledApex__mdt(Job_Name__c = 'All Job');
        System.assertEquals(
            scheduledApexSetting,
            SandboxPostRefreshScript.selectSettingForCurrentOrg(
                new Map<String, GC_Sandbox_Values_ScheduledApex__mdt>{ 'all' => scheduledApexSetting }
            )
        );
    }
}
