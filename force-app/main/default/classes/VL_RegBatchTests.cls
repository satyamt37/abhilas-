@isTest
public class VL_RegBatchTests {
              
    public static void generateSharedTestData(){
        
        //Master scheduler record
        VisionLink_Shutdown__c vlShutdown = new VisionLink_Shutdown__c();
        vlShutdown.RecordTypeId = VL_Utility.getShutdownRecordTypeId('Master_Schedule');
        vlShutdown.CountryId__c = 'China';
        insert vlShutdown;
        
        //VL Country Settings
        list<VL_CountrySettings__c> vlSettings = new list<VL_CountrySettings__c>();
        
        double chinaRate = [SELECT conversionrate FROM currencytype WHERE isocode = 'CNY'].conversionRate;
        VL_CountrySettings__c chinaSettings = new VL_CountrySettings__c();
        chinaSettings.Name = 'cn';
        chinaSettings.Past_Due_Threshold__c = 1;
        chinaSettings.API_URL__c = 'https://www.myvisionlink.cn/APIService/SecurityService';
        chinaSettings.API_Password__c = 'FpdVL_1$';
        chinaSettings.API_Username__c = 'CCFLAPIProd';
        chinaSettings.Program_Type__c = 'CCFL.WH';
        chinaSettings.ConversionRate__c = chinaRate;
        chinaSettings.Bulk_Schedule_Record__c = vlShutdown.id;
        vlSettings.add(chinaSettings);
                
        VL_CountrySettings__c usSettings = new VL_CountrySettings__c();
        usSettings.Name = 'us';
        usSettings.Allowance__c = 40.00;
        vlSettings.add(usSettings);
        
        insert vlSettings;
        
        list<VisionLink_Properties__c> customSettings = new list<VisionLink_Properties__c>();
        //VL General Settings
        VisionLink_Properties__c envProp = new VisionLink_Properties__c();
        envProp.Name = 'Environment';
        envProp.text_value__c = 'PROD';
        customSettings.add(envProp);
        
        VisionLink_Properties__c hourProp = new VisionLink_Properties__c();
        hourProp.Name = 'UpdateHour';
        hourProp.text_value__c = '1';
        customSettings.add(hourProp);
        
        VisionLink_Properties__c statusVerProp = new VisionLink_Properties__c();
        statusVerProp.Name = 'API Status Version';
        statusVerProp.text_value__c = 'v3';
        customSettings.add(statusVerProp);        
        
        VisionLink_Properties__c adminEmails = new VisionLink_Properties__c();
        adminEmails.Name = 'Admin Emails';
        adminEmails.text_value__c = 'vltest@cat.com';
        customSettings.add(adminEmails);        
        
        VisionLink_Properties__c exceptionEmail = new VisionLink_Properties__c();
        exceptionEmail.Name = 'Send Exception Emails';
        exceptionEmail.checkbox_value__c = true;
        customSettings.add(exceptionEmail);
        
        VisionLink_Properties__c loggingEmail = new VisionLink_Properties__c();
        loggingEmail.Name = 'Send Logging Emails';
        loggingEmail.checkbox_value__c = true;
        customSettings.add(loggingEmail);
        
        VisionLink_Properties__c simProp = new VisionLink_Properties__c();
        simProp.Name = 'SIMCode';
        simProp.text_value__c = '41,742';
        customSettings.add(simProp);
        
        insert customSettings;

    }
    
    public static void generateTestData(string assetType){         
        generateSharedTestData();
        
        //Account
        Account acct = new Account();
        acct.name = 'Acct Test';
        insert acct;
        
        //Standard contract
        Contract_c__c cont = new  Contract_c__c();
        cont.Account__c = acct.id;
        cont.Source__c = 'CN_CCFL_OU';
        cont.Name = 'Cont Test'; 
        cont.Contract_Type__c = 'test con type';   
        cont.Payments_Outstanding__c = 6;   //Used for auto-enable Asset__c #10
        cont.Max_Past_Due__c = 'Non-PD';
        insert cont;
        
        //RPO & CCFL.WH Contract (should cause change in ctl flag setting)
        Contract_c__c cont2 = new  Contract_c__c();
        cont2.Account__c = acct.id;
        cont2.Source__c = 'CN_CCFL_OU';
        cont2.Name = 'Cont RPO Test'; 
        cont2.Contract_Type__c = 'RPO';
        cont2.Program_Type__c = 'CCFL.WH';
        insert cont2;
        
        //Terminated contract for duplicate VL Asset
        Contract_c__c cont3 = new  Contract_c__c();
        cont3.Account__c = acct.id;
        cont3.Source__c = 'CN_CCFL_OU';
        cont3.Name = 'Cont Dupe Test'; 
        cont3.Contract_Status__c = 'Terminated';       
        insert cont3;
        
        //Terminated contract for duplicate VL Asset
        Contract_c__c cont4 = new  Contract_c__c();
        cont4.Account__c = acct.id;
        cont4.Source__c = 'CN_CCFL_OU';
        cont4.Name = 'Cont Dupe Test Expired'; 
        cont4.Contract_Status__c = 'Expired';       
        insert cont4;
        
        List<Asset__c> assets =  new List<Asset__c>();
        
        if (assetType == 'legacy'){
            //Legacy Asset__c with L SIM (PL-LRC) and exception marked
            Asset__c asst = new Asset__c();
            asst.name = 'L SIM';
            asst.serialNumber__c = 'test1';
            asst.SIM_Number__c = 'L123';
            asst.Contract_Number__c = cont.Id;
            asst.Account__c = acct.id;
            asst.Source__c = 'CN_CCFL_OU';
            asst.Exception_from_Disable__c = true;
            asst.Disable_Derate_Exception_Reason__c = 'I said so.';
            assets.add(asst);
            
            //Legacy Asset__c with C SIM (PL-China)
            Asset__c asst2 = new Asset__c();
            asst2.name = 'C SIM';
            asst2.serialNumber__c = 'test2';
            asst2.SIM_Number__c = 'C123';
            asst2.Contract_Number__c = cont.Id;
            asst2.Account__c = acct.id;
            asst2.Source__c = 'CN_CCFL_OU';
            assets.add(asst2);
            
            //Legacy Asset__c with "Other" (PL-TZ) SIM
            Asset__c asst3 = new Asset__c();
            asst3.name = 'Other SIM';
            asst3.serialNumber__c = 'test3';
            asst3.SIM_Number__c = 'N123';
            asst3.Contract_Number__c = cont.Id;
            asst3.Account__c = acct.id;
            asst3.Source__c = 'CN_CCFL_OU';
            assets.add(asst3);
            
            //Legacy Asset__c under RPO contract
            Asset__c asst4 = new Asset__c();
            asst4.name = 'Legacy RPO';
            asst4.serialNumber__c = 'test4';
            asst4.SIM_Number__c = 'L123';
            asst4.Contract_Number__c = cont2.Id;
            asst4.Account__c = acct.id;
            asst4.Source__c = 'CN_CCFL_OU';     
            assets.add(asst4);
        }
        
        if (assetType == 'vlWithTamper'){
            //VL Machine: Tamper level specified, CAT Non-RPO
            Asset__c asst5 = new Asset__c();
            asst5.name = 'VL Tamper';
            asst5.serialNumber__c = 'test5';
            asst5.SIM_Number__c = 'T29001';
            asst5.Contract_Number__c = cont.Id;
            asst5.Account__c = acct.id; 
            asst5.Manufacturer__c = 'CAT';
            asst5.Source__c = 'CN_CCFL_OU';
            assets.add(asst5);
            
            //VL Machine: duplicate from term'd contract (not actually run through batch)
            Asset__c asst501 = new Asset__c();
            asst501.name = 'TermDupe';
            asst501.serialNumber__c = 'test5';
            asst501.Module_Type__c = 'PL522';
            asst501.Contract_Number__c = cont3.Id;
            asst501.Account__c = acct.id; 
            asst501.Source__c = 'CN_CCFL_OU';
            asst501.control_flag__c = 'CCFL';
            assets.add(asst501);
            
            //VL Machine: duplicate from expired contract (not actually run through batch)
            Asset__c asst501a = new Asset__c();
            asst501a.name = 'ExpDupe';
            asst501a.serialNumber__c = 'test5';
            asst501a.Module_Type__c = 'PL522';
            asst501a.Contract_Number__c = cont4.Id;
            asst501a.Account__c = acct.id; 
            asst501a.Source__c = 'CN_CCFL_OU';
            asst501a.control_flag__c = 'CCFL';
            assets.add(asst501a);            
            
            //VL Machine: duplicate without term'd contract (not actually run through batch)
            Asset__c asst502 = new Asset__c();
            asst502.name = 'NoTermDupe';
            asst502.serialNumber__c = 'test5';
            asst502.Module_Type__c = 'PL522';
            asst502.Contract_Number__c = cont.Id;
            asst502.Account__c = acct.id; 
            asst502.Source__c = 'CN_CCFL_OU'; 
            asst502.control_flag__c = 'CCFL';
            assets.add(asst502);

            //VL Machine: PL241 without term'd contract (not actually run through batch)
            Asset__c asst503 = new Asset__c();
            asst503.name = 'PL241Asset';
            asst503.serialNumber__c = 'test241';
            asst503.Module_Type__c = 'PL241';
            asst503.Contract_Number__c = cont.Id;
            asst503.Account__c = acct.id; 
            asst503.Source__c = 'CN_CCFL_OU'; 
            asst503.control_flag__c = 'CCFL';
            assets.add(asst503);            
        }
        if (assetType == 'vlNoTamper'){
            
            //VL Machine: Tamper level missing, Non-CAT
            Asset__c asst6 = new Asset__c();
            asst6.name = 'VL No Tamper';
            asst6.serialNumber__c = 'test6';        
            asst6.Contract_Number__c = cont.Id;
            asst6.Account__c = acct.id;
            asst6.Source__c = 'CN_CCFL_OU';
            assets.add(asst6);
        }
        if (assetType == 'vlCatRpo'){
            
            //VL Machine: CAT RPO
            Asset__c asst7 = new Asset__c();
            asst7.name = 'RPO CAT';
            asst7.serialNumber__c = 'test7';        
            asst7.Contract_Number__c = cont2.Id;
            asst7.Account__c = acct.id; 
            asst7.Manufacturer__c = 'CAT';
            asst7.Source__c = 'CN_CCFL_OU';
            assets.add(asst7); 
        }   
     
        if (assetType == 'visionlink other'){
            //VL Machine: Already registered
            Asset__c asst9 = new Asset__c();
            asst9.name = 'Already Registered';
            asst9.serialNumber__c = 'test9';  
            asst9.recordTypeId = VL_Utility.getVisionLinkRecordTypeId();
            asst9.Module_Type__c = 'PL522';
            asst9.SIM_Number__c = 'T3123';      
            asst9.Contract_Number__c = cont.Id;
            asst9.Account__c = acct.id;
            asst9.Current_Tamper_Level__c = 'TamperLevel1';
            asst9.Source__c = 'CN_CCFL_OU';
            assets.add(asst9);
            
            //VL Machine: Needs to be re-enabled
            Asset__c asst10 = new Asset__c();
            asst10.name = 'AutoEnable';
            asst10.serialNumber__c = 'test10';
            asst10.Contract_Number__c = cont.Id;
            asst10.Account__c = acct.id; 
            asst10.recordTypeId = VL_Utility.getVisionLinkRecordTypeId();
            asst10.Module_Type__c = 'PL522';
            asst10.Current_Tamper_Level__c = 'TamperLevel1';
            asst10.Source__c = 'CN_CCFL_OU';
            asst10.Current_Start_Mode__c = 'Disabled';
            asst10.Control_Flag__c = 'CCFL';
            assets.add(asst10);
        }
        
        if (assetType == 'tianza'){
            //Tianza PL Import - Lock Success
            Asset__c asst11 = new Asset__c();
            asst11.name = 'PL Import Lock Success';
            asst11.serialNumber__c = 'test11';
            asst11.SIM_Number__c = 'L123';
            asst11.Contract_Number__c = cont.Id;
            asst11.Account__c = acct.id;
            asst11.Source__c = 'CN_CCFL_OU';
            asst11.Current_Start_Mode__c = 'Disabled';
            asst11.ProductLink_Import__c = true;
            asst11.ProductLink_User__c = 'ChinaUser';
            assets.add(asst11);
            
            //Tianza PL Import - Unlock Success
            Asset__c asst12 = new Asset__c();
            asst12.name = 'PL Import Unlock Success';
            asst12.serialNumber__c = 'test12';
            asst12.SIM_Number__c = 'L123';
            asst12.Contract_Number__c = cont.Id;
            asst12.Account__c = acct.id;
            asst12.Source__c = 'CN_CCFL_OU';
            asst12.Current_Start_Mode__c = 'NormalOperation';
            asst12.ProductLink_Import__c = true;
            assets.add(asst12);
            
            //Tianza PL Import - Lock Failure
            Asset__c asst13 = new Asset__c();
            asst13.name = 'PL Import Lock Failure';
            asst13.serialNumber__c = 'test13';
            asst13.SIM_Number__c = 'L123';
            asst13.Contract_Number__c = cont.Id;
            asst13.Account__c = acct.id;
            asst13.Source__c = 'CN_CCFL_OU';
            asst13.ProductLink_Import__c = true;
            asst13.ProductLink_Lock_Failure__c = true;        
            assets.add(asst13);
            
            //Tianza PL Import - Unlock Faiure
            Asset__c asst14 = new Asset__c();
            asst14.name = 'PL Import Unlock Failure';
            asst14.serialNumber__c = 'test14';
            asst14.SIM_Number__c = 'L123';
            asst14.Contract_Number__c = cont.Id;
            asst14.Account__c = acct.id;
            asst14.Source__c = 'CN_CCFL_OU';
            asst14.ProductLink_Import__c = true;
            asst14.ProductLink_Unlock_Failure__c = true;
            assets.add(asst14);
            
            //Legacy Asset__c with exception to clear
            Asset__c asst15 = new Asset__c();
            asst15.name = 'Legacy Exception';
            asst15.serialNumber__c = 'test15';
            asst15.Contract_Number__c = cont.Id;
            asst15.Account__c = acct.id;
            asst15.Source__c = 'CN_CCFL_OU';
            asst15.RecordTypeId = VL_Utility.getNonVisionLinkRecordTypeId();
            asst15.Exception_from_Disable__c = true;
            asst15.Disable_Derate_Exception_Reason__c = 'I said so.';
            assets.add(asst15);
        }
        insert assets;
        
    }
    
    //Initialize_Reg_Process trigger
    static testMethod void testLegacyRegister(){
        generateTestData('legacy');//legacy, vlWithTamper, vlNoTamper, vlCatRpo, visionlink other, tianza
                
        //This insert kicks off the registration trigger
        VisionLink_Shutdown__c vlShutdown = new VisionLink_Shutdown__c();
        vlShutdown.RecordTypeId = VL_Utility.getShutdownRecordTypeId('Registration');
        insert vlShutdown;
        
        //Assert module types were actually set correctly
        Asset__c a = new Asset__c();
        a = [select module_type__c from Asset__c where serialNumber__c = 'test1'];
        system.assertEquals('PL-LRC', a.module_type__c);
        
        a = [select module_type__c from Asset__c where serialNumber__c = 'test2'];
        system.assertEquals('PL-China', a.module_type__c);
        
        a = [select module_type__c from Asset__c where serialNumber__c = 'test3'];
        system.assertEquals('PL-TZ', a.module_type__c);
      }
      

    static testMethod void testTianzaImport(){
        generateTestData('tianza');//legacy, vlWithTamper, vlNoTamper, vlCatRpo, visionlink other, tianza
        
         //This insert kicks off the registration trigger
        VisionLink_Shutdown__c vlShutdown = new VisionLink_Shutdown__c();
        vlShutdown.RecordTypeId = VL_Utility.getShutdownRecordTypeId('Tianza Legacy Import');
        insert vlShutdown;
        
        //Assert import flag has been cleared
        system.assertEquals(0, [select count() from Asset__c where ProductLink_Import__c = true]);
       
        //Assert history records were properly created
        Asset__c a = new Asset__c();
         a = [select id, Exception_from_Disable__c from Asset__c where serialNumber__c = 'test15'];
        
        Visionlink_History__c vlHistory = new Visionlink_History__c();
        vlHistory.command_type__c= 'Exception';
        vlHistory.command_value__c= 'Cleared';
        vlHistory.user__c= 'System';
        vlHistory.asset_id__c= a.id;
        Insert vlHistory;
        
        //Verify Legacy exception was cleared and logged
        system.assertequals(false, a.Exception_from_Disable__c);
        vlHistory = [select user__c, command_value__c, Command_Type__c from Visionlink_History__c
                    where Asset_ID__c = :a.id limit 1];
        system.assertequals('Exception', vlHistory.Command_Type__c);
        system.assertequals('Cleared', vlHistory.Command_Value__c);
        system.assertequals('System', vlHistory.User__c);
        
        //Lock Success
        a = [select id from Asset__c where serialNumber__c = 'test11'];
        vlHistory = [select user__c, command_value__c, result__c, failure__c, visionLink_Shutdown__c from Visionlink_History__c
                    where Asset_ID__c = :a.id limit 1];
        system.assertequals('ChinaUser (PL Import)', vlHistory.user__c);
        system.assertequals('Disabled', vlHistory.command_value__c);
        system.assertequals('Success', vlHistory.result__c);
        system.assertequals(false, vlHistory.failure__c);
        system.assertNotequals(null, vlHistory.visionLink_Shutdown__c);
        
        //Unlock success
        a = [select id from Asset__c where serialNumber__c = 'test12'];
        vlHistory = [select command_value__c, failure__c from Visionlink_History__c
                    where Asset_ID__c = :a.id limit 1];
        system.assertequals('NormalOperation', vlHistory.command_value__c);
        system.assertequals(false, vlHistory.failure__c);
        
        //Lock Failure
        a = [select id from Asset__c where serialNumber__c = 'test13'];
        vlHistory = [select command_value__c, result__c, failure__c from Visionlink_History__c
                    where Asset_ID__c = :a.id limit 1];
        system.assertequals('Disabled', vlHistory.command_value__c);
        system.assertequals('Failed', vlHistory.result__c);
        system.assertequals(true, vlHistory.failure__c);
        
        //Unlock Failure
        a = [select id from Asset__c where serialNumber__c = 'test14'];
        vlHistory = [select command_value__c, result__c, failure__c from Visionlink_History__c
                    where Asset_ID__c = :a.id limit 1];
        system.assertequals('NormalOperation', vlHistory.command_value__c);
        system.assertequals('Failed', vlHistory.result__c);
        system.assertequals(true, vlHistory.failure__c);
        
        //Verify shutdown has total machines
        decimal totalMachines = [select total_machines__c from VisionLink_Shutdown__c 
                                where id = :vlShutdown.id].total_machines__c;
        system.assertequals(4, totalMachines);
    }
    
    static testMethod void testVLGoodTamper(){
        generateTestData('vlWithTamper');//legacy, vlWithTamper, vlNoTamper, vlCatRpo, visionlink other, tianza
        
        Test.startTest();
        //This insert kicks off the registration trigger
        VisionLink_Shutdown__c vlShutdown = new VisionLink_Shutdown__c();
        vlShutdown.RecordTypeId = VL_Utility.getShutdownRecordTypeId('Registration');
        vlShutdown.Email_Body__c = 'Testing Batch';
        vlShutdown.Branch_Code_Filter__c = '200';
        vlShutdown.Branch_Code_Options__c = VL_Utility.EQUALS;
        insert vlShutdown;
        
        Test.stopTest();
        
        Asset__c a = new Asset__c();
        Visionlink_History__c vlHistory = new Visionlink_History__c();
        
        //Validate Asset__c with tamper level set
        a = [select id, tamper_level__c, recordTypeId, control_flag__c
            from Asset__c where name = 'VL Tamper' ];
        system.assertEquals(VL_Utility.getVisionLinkRecordTypeId(), a.RecordTypeId);
        system.assertEquals('TamperLevel2', a.tamper_level__c);
        system.assertEquals('CCFL', a.control_flag__c);
        
        vlHistory = [select user__c, command_value__c, Command_Type__c from Visionlink_History__c
                    where Asset_ID__c = :a.id and command_type__c = 'TamperLevel'];
        system.assertequals('TamperLevel2', vlHistory.Command_Value__c);
        system.assertequals('System', vlHistory.User__c);
        
        vlHistory = [select user__c, command_value__c, Command_Type__c from Visionlink_History__c
                    where Asset_ID__c = :a.id and command_type__c = 'ControlFlag'];
        system.assertequals('CCFL', vlHistory.Command_Value__c);
        system.assertequals('System', vlHistory.User__c);
                    
        //Validate duplicate term'd Asset__c has been cleared
        a = [select id, control_flag__c from Asset__c where name = 'TermDupe' ];
        system.assertEquals(null, a.control_flag__c);
        
        //Validate duplicate non term'd Asset__c has NOT been cleared
        a = [select id, control_flag__c from Asset__c where name = 'NoTermDupe' ];
        system.assertEquals('CCFL', a.control_flag__c);
        
        //Validate tamper level history records were tied to vlshutdown record
        string shutDownId = [select id from visionlink_shutdown__c 
            where recordtypeid = :VL_Utility.getShutdownRecordTypeId('Registration')].id;
        integer histCount = [select count() from visionlink_history__c where visionlink_shutdown__c = :shutDownId];
        system.assertEquals(1, histCount);
    }
    
    static testMethod void testVLGoodNoTamper(){
        generateTestData('vlNoTamper');//legacy, vlWithTamper, vlNoTamper, vlCatRpo, visionlink other, tianza
        
        Test.startTest();
        //This insert kicks off the registration trigger
        VisionLink_Shutdown__c vlShutdown = new VisionLink_Shutdown__c();
        vlShutdown.RecordTypeId = VL_Utility.getShutdownRecordTypeId('Registration');
        vlShutdown.Email_Body__c = 'Testing Batch';
        vlShutdown.Branch_Code_Filter__c = '200';
        vlShutdown.Branch_Code_Options__c = VL_Utility.EQUALS;
        insert vlShutdown;
        
        Test.stopTest();
        
        Asset__c a = new Asset__c();
        Visionlink_History__c vlHistory = new Visionlink_History__c();
        
        //Validate Asset__c without tamper level set got the default
        a = [select id, tamper_level__c, recordTypeId 
            from Asset__c where serialNumber__c = 'test6'];
        system.assertEquals(VL_Utility.getVisionLinkRecordTypeId(), a.RecordTypeId);
        system.assertEquals('TamperLevel1', a.tamper_level__c);
    }
    
    static testMethod void testVLGoodCatRpo(){
        generateTestData('vlCatRpo');//legacy, vlWithTamper, vlNoTamper, vlCatRpo, visionlink other, tianza
        
        Test.startTest();
        //This insert kicks off the registration trigger
        VisionLink_Shutdown__c vlShutdown = new VisionLink_Shutdown__c();
        vlShutdown.RecordTypeId = VL_Utility.getShutdownRecordTypeId('Registration');
        vlShutdown.Email_Body__c = 'Testing Batch';
        vlShutdown.Branch_Code_Filter__c = '200';
        vlShutdown.Branch_Code_Options__c = VL_Utility.EQUALS;
        insert vlShutdown;
        
        Test.stopTest();
        
        Asset__c a = new Asset__c();
        Visionlink_History__c vlHistory = new Visionlink_History__c();
        
        //Validate no tamper level was set for the RPO asset
        a = [select id, tamper_level__c, recordTypeId, control_flag__c 
            from Asset__c where serialNumber__c = 'test7'];
        system.assertEquals(VL_Utility.getVisionLinkRecordTypeId(), a.RecordTypeId);
        system.assertEquals(null, a.tamper_level__c);
        system.assertEquals('Dealer', a.control_flag__c);
        
        VL_RegBatch vl = new VL_RegBatch();
        system.assertEquals(true,vl.validateSIMCode('41'));
        system.assertEquals(true,vl.validateSIMCode('742'));        
        system.assertEquals(true,vl.validateSIMCode('541'));                
        system.assertEquals(false,vl.validateSIMCode('140'));                
        system.assertEquals(false,vl.validateSIMCode('500'));                                
        system.assertEquals(false,vl.validateSIMCode('42'));   
    }
    
    static testMethod void testVLFailTamperControl(){
        generateTestData('vlWithTamper');//legacy, vlWithTamper, vlNoTamper, vlCatRpo, visionlink other, tianza
            
        //Switch setting to train to cause tamper level setting to fail
        VisionLink_Properties__c envProp = [select id from VisionLink_Properties__c where name = 'Environment'];
        envProp.text_value__c = 'TRAIN';
        update envProp;
        
        Test.startTest();
        //This update kicks off the registration trigger
        VisionLink_Shutdown__c vlShutdown = new VisionLink_Shutdown__c();
        vlShutdown.RecordTypeId = VL_Utility.getShutdownRecordTypeId('Registration');
        vlShutdown.Email_Body__c = 'Testing Batch';
        vlShutdown.Branch_Code_Filter__c = '200';
        vlShutdown.Branch_Code_Options__c = VL_Utility.EQUALS;
        insert vlShutdown;

        Test.stopTest();
        
        Asset__c a = new Asset__c();
        Visionlink_History__c vlHistory = new Visionlink_History__c();
        
        //Validate Asset__c with tamper level set
        a = [select id, tamper_level__c, recordTypeId, control_flag__c
            from Asset__c where name = 'VL Tamper' ];
        system.assertEquals(VL_Utility.getVisionLinkRecordTypeId(), a.RecordTypeId);
        system.assertEquals('TamperLevel2', a.tamper_level__c);
        system.assertEquals(null, a.control_flag__c);
        
        vlHistory = [select user__c, command_value__c, Command_Type__c, failure__c, result__c from Visionlink_History__c
                    where Asset_ID__c = :a.id and command_type__c = 'TamperLevel'];
        system.assertequals('TamperLevel2', vlHistory.Command_Value__c);
        system.assertequals('System', vlHistory.User__c);
        system.assertequals(true, vlHistory.failure__c);
        system.assertNotequals(null, vlHistory.result__c);
        
        vlHistory = [select user__c, command_value__c, Command_Type__c, failure__c, result__c from Visionlink_History__c
                    where Asset_ID__c = :a.id and command_type__c = 'ControlFlag'];
        system.assertequals('CCFL', vlHistory.Command_Value__c);
        system.assertequals('System', vlHistory.User__c);
        system.assertequals(true, vlHistory.failure__c);
        system.assertNotequals(null, vlHistory.result__c);
        
    }
    
    static testMethod void testVL404Tamper(){
        generateTestData('vlWithTamper');//legacy, vlWithTamper, vlNoTamper, vlCatRpo, visionlink other, tianza
        
        Test.startTest();
        
        VisionLink_Shutdown__c vlShutdown = new VisionLink_Shutdown__c();
        vlShutdown.RecordTypeId = VL_Utility.getShutdownRecordTypeId('Registration');
        vlShutdown.Email_Body__c = 'Testing Batch';
        vlShutdown.Branch_Code_Filter__c = '404';
        vlShutdown.Branch_Code_Options__c = VL_Utility.EQUALS;
        insert vlShutdown;
        
        Test.stopTest();
        
        Asset__c a = new Asset__c();
        
        //Validate CAT machine (PL) Non-RPO
        a = [select module_type__c, recordTypeId, control_flag__c from Asset__c where name = 'VL Tamper'];
        system.assertEquals(VL_Utility.getNonVisionLinkRecordTypeId(), a.RecordTypeId);
        system.assertEquals('PL', a.module_type__c);
        system.assertEquals('CCFL', a.control_flag__c);
    }
    
    static testMethod void testVL404NoTamper(){
        generateTestData('vlNoTamper');//legacy, vlWithTamper, vlNoTamper, vlCatRpo, visionlink other, tianza
        
        Test.startTest();
        
        VisionLink_Shutdown__c vlShutdown = new VisionLink_Shutdown__c();
        vlShutdown.RecordTypeId = VL_Utility.getShutdownRecordTypeId('Registration');
        vlShutdown.Email_Body__c = 'Testing Batch';
        vlShutdown.Branch_Code_Filter__c = '404';
        vlShutdown.Branch_Code_Options__c = VL_Utility.EQUALS;
        insert vlShutdown;
        
        Test.stopTest();
        
        Asset__c a = new Asset__c();
        
        //Validate non-CAT machine ('None')
        a = [select module_type__c, recordTypeId from Asset__c where serialNumber__c = 'test6'];
        system.assertEquals(VL_Utility.getNonVisionLinkRecordTypeId(), a.RecordTypeId);
        system.assertEquals('None', a.module_type__c);
    }
    
    static testMethod void testVL404CatRpo(){
        generateTestData('vlCatRpo');//legacy, vlWithTamper, vlNoTamper, vlCatRpo, visionlink other, tianza
        
        Test.startTest();
        
        VisionLink_Shutdown__c vlShutdown = new VisionLink_Shutdown__c();
        vlShutdown.RecordTypeId = VL_Utility.getShutdownRecordTypeId('Registration');
        vlShutdown.Email_Body__c = 'Testing Batch';
        vlShutdown.Branch_Code_Filter__c = '404';
        vlShutdown.Branch_Code_Options__c = VL_Utility.EQUALS;
        insert vlShutdown;
        
        Test.stopTest();
        
        Asset__c a = new Asset__c();
        
        //Validate CAT machine (PL) RPO
        a = [select module_type__c, recordTypeId, control_flag__c from Asset__c where serialNumber__c = 'test7'];
        system.assertEquals(VL_Utility.getNonVisionLinkRecordTypeId(), a.RecordTypeId);
        system.assertEquals('PL', a.module_type__c);
        system.assertEquals('Dealer', a.control_flag__c);
    }
    
    static testMethod void regTestsWithCalloutsOther(){
        generateTestData('vlWithTamper');//legacy, vlWithTamper, vlNoTamper, vlCatRpo, visionlink other, tianza
        
        Test.startTest();
        
        //This insert kicks off the registration trigger
        VisionLink_Shutdown__c vlShutdown = new VisionLink_Shutdown__c();
        vlShutdown.RecordTypeId = VL_Utility.getShutdownRecordTypeId('Registration');
        vlShutdown.Email_Body__c = 'Testing Batch';
        vlShutdown.Branch_Code_Filter__c = '500';
        vlShutdown.Branch_Code_Options__c = VL_Utility.EQUALS;
        insert vlShutdown;
        
        Test.stopTest();
        
        Asset__c a = new Asset__c();
        
        
        //Validate CAT machine (PL) Non-RPO
        a = [select module_type__c, recordTypeId from Asset__c where name = 'VL Tamper'];
        system.assertEquals(VL_Utility.getNonVisionLinkRecordTypeId(), a.RecordTypeId);
        system.assertEquals(null, a.module_type__c);
    }
    
    static testMethod void regTestsAlreadyRegisteredAndRenable(){
        generateTestData('visionlink other');//legacy, vlWithTamper, vlNoTamper, vlCatRpo, visionlink other, tianza
        
        Test.startTest();
        
        //This insert kicks off the registration trigger
        VisionLink_Shutdown__c vlShutdown = new VisionLink_Shutdown__c();
        vlShutdown.RecordTypeId = VL_Utility.getShutdownRecordTypeId('Registration');
        vlShutdown.Email_Body__c = 'Testing Batch';
        vlShutdown.Branch_Code_Filter__c = '200';
        vlShutdown.Branch_Code_Options__c = VL_Utility.EQUALS;
        insert vlShutdown;
        
        Test.stopTest();
        
        Asset__c a = new Asset__c();
        Visionlink_History__c vlHistory = new Visionlink_History__c();
        
        //Validate that module was set and tamper level was not changed
        a = [select module_type__c, current_tamper_level__c from Asset__c where serialNumber__c = 'test9'];
        system.assertEquals('TamperLevel1', a.current_tamper_level__c);
        system.assertEquals('PL522', a.module_type__c);
        system.assertEquals(0, [select count() from visionlink_history__c where asset_id__c = :a.id]);
        
        //Validate that machine was re-enabled with history
        a = [select id, start_mode__c, pending_start_mode_status__c from Asset__c where serialNumber__c = 'test10'];
        system.assertEquals('NormalOperation', a.start_mode__c);
        system.assertEquals('Pending', a.pending_start_mode_status__c);
        
        vlHistory = [select user__c, command_value__c, Command_Type__c from Visionlink_History__c
                    where Asset_ID__c = :a.id];
        system.assertequals('StartMode', vlHistory.Command_Type__c);
        system.assertequals('NormalOperation', vlHistory.Command_Value__c);
        system.assertequals('System', vlHistory.User__c);
    }
    
    static testMethod void testEnableFailure(){
        generateTestData('visionlink other');//legacy, vlWithTamper, vlNoTamper, vlCatRpo, visionlink other, tianza
        
        Test.startTest();
        
        //This insert kicks off the registration trigger
        VisionLink_Shutdown__c vlShutdown = new VisionLink_Shutdown__c();
        vlShutdown.RecordTypeId = VL_Utility.getShutdownRecordTypeId('Registration');
        insert vlShutdown;

        Test.stopTest();
        
        Asset__c a = new Asset__c();
        Visionlink_History__c vlHistory = new Visionlink_History__c();
        
        //Validate that machine was NOT re-enabled with history
        a = [select id, current_start_mode__c, start_mode__c, pending_start_mode_status__c, ProductLink_Unlock_Failure__c
                 from Asset__c where serialNumber__c = 'test10'];
        system.assertEquals(null, a.start_mode__c);
        system.assertEquals('Disabled', a.current_start_mode__c);
        system.assertEquals(null, a.pending_start_mode_status__c);
        system.assertEquals(true, a.ProductLink_Unlock_Failure__c );
        
        vlHistory = [select user__c, command_value__c, Command_Type__c, failure__c, result__c from Visionlink_History__c
                    where Asset_ID__c = :a.id];
        system.assertequals('StartMode', vlHistory.Command_Type__c);
        system.assertequals('NormalOperation', vlHistory.Command_Value__c);
        system.assertequals('System', vlHistory.User__c);
        system.assertequals(true, vlHistory.failure__c);
        system.assertNotequals(null, vlHistory.result__c);
    }
}