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
}
