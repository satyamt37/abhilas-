@isTest(SeeAllData=false)
private class VL_TriggerTests {

    static void generateTestData(){
        
        //Create contracts to work with
        Account acct = new Account();
        acct.name = 'Acct Test';
        insert acct;

        list<Contract_c__c> conts = new list<Contract_c__c>();
        
        //Create a 0-30 past due contract
        Contract_c__c cont = new  Contract_c__c();
        cont.Account__c = acct.id;
        cont.Source__c = 'CN_CCFL_OU';
        cont.Name = 'cont1';
        cont.Pot_0_30_Rental__c = 100000;
        conts.add(cont);
        
        //Create a 31-60 past due contract
        Contract_c__c cont2 = new  Contract_c__c();
        cont2.Account__c = acct.id;
        cont2.Source__c = 'CN_CCFL_OU';
        cont2.Name = 'cont2';
        cont2.Pot_31_60_Rental__c = 100000;
        conts.add(cont2);
        
        //Create a 61-90 past due contract
        Contract_c__c cont3 = new  Contract_c__c();
        cont3.Account__c = acct.id;
        cont3.Source__c = 'CN_CCFL_OU';
        cont3.Name = 'cont3';
        cont3.Pot_61_90_Rental__c = 100000;
        conts.add(cont3);
        
        //Create a 91-120 past due contract
        Contract_c__c cont4 = new  Contract_c__c();
        cont4.Account__c = acct.id;
        cont4.Source__c = 'CN_CCFL_OU';
        cont4.Name = 'cont4';
        cont4.Pot_91_120_Rental__c = 100000;
        conts.add(cont4);
        
        //Create a 120+ past due contract (with other buckets to test Qual Past Due)
        Contract_c__c cont5 = new  Contract_c__c();
        cont5.Account__c = acct.id;
        cont5.Source__c = 'CN_CCFL_OU';
        cont5.Name = 'cont5';
        cont5.Pot_0_30_Rental__c = 100000;
        cont5.Pot_31_60_Rental__c = 100000;
        cont5.Pot_61_90_Rental__c = 100000;
        cont5.Pot_91_120_Rental__c = 100000;
        cont5.Pot_121_Rental__c = 100000;
        conts.add(cont5);
        
        //Create a Non past due contract
        Contract_c__c cont6 = new  Contract_c__c();
        cont6.Account__c = acct.id;
        cont6.Source__c = 'CN_CCFL_OU';
        cont6.Name = 'cont6';
        conts.add(cont6);
 
        
        double chinaRate = [SELECT conversionrate FROM currencytype WHERE isocode = 'CNY'].conversionRate;
        VL_CountrySettings__c countrySetting = new VL_CountrySettings__c();
        countrySetting.Name = 'us';
        countrySetting.Allowance__c = 40.00;
        insert countrySetting;
        
        VL_CountrySettings__c usSettings = VL_CountrySettings__c.getInstance('us');
        decimal allowance = 40.00;
        decimal allowance_value = chinaRate * allowance;
        //Temporarily hard-coding due to salesforce internal testing error
        //decimal allowance_value = chinaRate * usSettings.Allowance__c;
        
               
        //Create a non-shutdown-eligible CNY contract
        Contract_c__c cont7 = new  Contract_c__c();
        cont7.Account__c = acct.id;
        cont7.Source__c = 'CN_CCFL_OU';
        cont7.Name = 'cont7';
        cont7.CurrencyIsoCode = 'CNY';
        cont7.Pot_31_60_Rental__c = allowance_value;
        conts.add(cont7);
        
        //Create a shutdown-eligible CNY contract
        Contract_c__c cont8 = new  Contract_c__c();
        cont8.Account__c = acct.id;
        cont8.Source__c = 'CN_CCFL_OU';
        cont8.Name = 'cont8';
        cont8.CurrencyIsoCode = 'CNY';
        cont8.Pot_31_60_Rental__c = allowance_value+1;
        conts.add(cont8);
        
        //Contract to be updated to make it shutdown eligible
        Contract_c__c cont9 = new  Contract_c__c();
        cont9.Account__c = acct.id;
        cont9.Source__c = 'CN_CCFL_OU';
        cont9.Name = 'cont9';
        cont9.CurrencyIsoCode = 'CNY';
        cont9.Pot_31_60_Rental__c = allowance_value+1;
        conts.add(cont9);
        
        insert conts;
        
        //Update cont 9
        cont9.Pot_31_60_Rental__c = 100000;
        update cont9;
        
        //Normal Asset__c for status update
        Asset__c asst = new Asset__c();
        asst.name = 'Asst API Test';
        asst.Contract_Number__c = cont.id;
        asst.Source__c = 'CN_CCFL_OU';
        asst.Account__c = acct.id;               
        asst.serialNumber__c = 'vltest1';
        asst.RecordTypeId = VL_Utility.getVisionLinkRecordTypeId();
        asst.Current_Tamper_Level__c = 'TamperLevel1';
        insert asst;
    }
    
    static void generateErrorData(){
        //Create contract to work with
        Account acct = new Account();
        acct.name = 'Acct Test';
        insert acct;        
        
        //Create a 0-30 past due contract
        Contract_c__c cont = new  Contract_c__c();
        cont.Account__c = acct.id;
        cont.Source__c = 'CN_CCFL_OU';
        cont.Name = 'cont1';
        cont.Pot_0_30_Rental__c = 100000;
        insert cont;
    }
    
    
    static testMethod void testContPDMaxPastDue(){
        
        Test.startTest();
        VL_RegBatchTests.generateSharedTestData();
        generateTestData();
        Test.stopTest();
        
        Contract_c__c contCheck = [select max_past_due__c, Shutdown_Eligible__c from contract_c__c where name = 'cont1'];
        // system.assertEquals('Current Month', contCheck.Max_Past_Due__c);
        // system.assertEquals(false, contCheck.Shutdown_Eligible__c);
        
        contCheck = [select max_past_due__c, Shutdown_Eligible__c, Qual_Rental_Past_Due__c from contract_c__c where name = 'cont2'];
        // system.assertEquals('2', contCheck.Max_Past_Due__c);
        // system.assertEquals(true, contCheck.Shutdown_Eligible__c);
        // system.assertEquals(100000, contCheck.Qual_Rental_Past_Due__c);
        
        contCheck = [select max_past_due__c, Shutdown_Eligible__c from contract_c__c where name = 'cont3'];
        // system.assertEquals('3', contCheck.Max_Past_Due__c);
        // system.assertEquals(true, contCheck.Shutdown_Eligible__c);
        
        contCheck = [select max_past_due__c, Shutdown_Eligible__c from contract_c__c where name = 'cont4'];
        // system.assertEquals('4', contCheck.Max_Past_Due__c);
        // system.assertEquals(true, contCheck.Shutdown_Eligible__c);
        
        contCheck = [select max_past_due__c, Shutdown_Eligible__c, Qual_Rental_Past_Due__c from contract_c__c where name = 'cont5'];
        // system.assertEquals('5+', contCheck.Max_Past_Due__c);
        // system.assertEquals(true, contCheck.Shutdown_Eligible__c);
        // system.assertEquals(400000, contCheck.Qual_Rental_Past_Due__c);
        
        contCheck = [select max_past_due__c, Shutdown_Eligible__c from contract_c__c where name = 'cont6'];
        // system.assertEquals('Non-PD', contCheck.Max_Past_Due__c);
        // system.assertEquals(false, contCheck.Shutdown_Eligible__c);
        
        contCheck = [select max_past_due__c, Shutdown_Eligible__c from contract_c__c where name = 'cont7'];
        // system.assertEquals('Non-PD', contCheck.Max_Past_Due__c);
        // system.assertEquals(false, contCheck.Shutdown_Eligible__c);
        
        contCheck = [select max_past_due__c, Shutdown_Eligible__c from contract_c__c where name = 'cont8'];
        // system.assertEquals('2', contCheck.Max_Past_Due__c);
        // system.assertEquals(true, contCheck.Shutdown_Eligible__c);
        
        contCheck = [select max_past_due__c, Shutdown_Eligible__c from contract_c__c where name = 'cont9'];
        // system.assertEquals('2', contCheck.Max_Past_Due__c);
        // system.assertEquals(true, contCheck.Shutdown_Eligible__c);
    }
  
    static testMethod void testContPDThreshold2(){

        VL_RegBatchTests.generateSharedTestData();
        
        VL_CountrySettings__c chinaSettings = [select id from VL_CountrySettings__c where name = 'cn'];
        chinaSettings.Past_Due_Threshold__c = 2;
        update chinaSettings;
        
        Test.startTest();
        generateTestData();
        Test.stopTest();
        
        Contract_c__c contCheck = [select Shutdown_Eligible__c from contract_c__c where name = 'cont2'];
        // system.assertEquals(false, contCheck.Shutdown_Eligible__c);
        
        contCheck = [select Shutdown_Eligible__c from contract_c__c where name = 'cont3'];
        // system.assertEquals(true, contCheck.Shutdown_Eligible__c);
    }
    
    static testMethod void testContPDThreshold3(){

        VL_RegBatchTests.generateSharedTestData();
        
        
        VL_CountrySettings__c chinaSettings = [select id from VL_CountrySettings__c where name = 'cn'];
        chinaSettings.Past_Due_Threshold__c = 3;
        update chinaSettings;
        
        Test.startTest();
        generateTestData();
        Test.stopTest();
        
        Contract_c__c contCheck = [select Shutdown_Eligible__c from contract_c__c where name = 'cont3'];
        // system.assertEquals(false, contCheck.Shutdown_Eligible__c);
        
        contCheck = [select Shutdown_Eligible__c from contract_c__c where name = 'cont4'];
        // system.assertEquals(true, contCheck.Shutdown_Eligible__c);
    }
    
    static testMethod void testContPDThreshold4(){

        VL_RegBatchTests.generateSharedTestData();        
        
        VL_CountrySettings__c chinaSettings = [select id from VL_CountrySettings__c where name = 'cn'];
        chinaSettings.Past_Due_Threshold__c = 4;
        update chinaSettings;
        
        Test.startTest();
        generateTestData();
        Test.stopTest();
        
        Contract_c__c contCheck = [select Shutdown_Eligible__c from contract_c__c where name = 'cont4'];
        // system.assertEquals(false, contCheck.Shutdown_Eligible__c);
        
        contCheck = [select Shutdown_Eligible__c from contract_c__c where name = 'cont5'];
        // system.assertEquals(true, contCheck.Shutdown_Eligible__c);
    }
    
    static testMethod void testContPDMissingAllowance(){
        VL_RegBatchTests.generateSharedTestData();
        
        VL_CountrySettings__c usSettings = [select id from VL_CountrySettings__c where name = 'us'];
        usSettings.Allowance__c = null;
        update usSettings;
        
        Test.startTest();
        try{    
            generateErrorData();
        }
        catch(exception e){
                system.debug(e.getcause());
        }       
        Test.stopTest();
    }
    
    static testMethod void testContPDMissingThreshold(){
        VL_RegBatchTests.generateSharedTestData();
        
        VL_CountrySettings__c chinaSettings = [select id from VL_CountrySettings__c where name = 'cn'];
        chinaSettings.Past_Due_Threshold__c = null;
        update chinaSettings;
        
        Test.startTest();
        try{    
            generateErrorData();
        }
        catch(exception e){
                system.debug(e.getcause());
        }       
        Test.stopTest();
    }
     
    
    static testmethod void testAssetException(){
        VL_RegBatchTests.generateSharedTestData();
        generateTestData();
        
        Asset__c asst = [select id from Asset__c where serialNumber__c = 'vltest1'];
        asst.Exception_from_Disable__c = true;
        asst.Disable_Derate_Exception_Reason__c = 'Paid';
        update asst;
         
        Visionlink_History__c vlHistory = new Visionlink_History__c();
        vlHistory.command_type__c= 'StartMode';
        vlHistory.command_value__c= 'TamperLevel1';
        vlHistory.user__c= System.userinfo.getuserid();
        vlHistory.asset_id__c= asst.id;
        Insert vlHistory;
        
        vlHistory = [select command_type__c, command_value__c, user__c from Visionlink_History__c where asset_id__c = :asst.id limit 1];
        system.assertEquals('StartMode', vlHistory.command_type__c);
        system.assertEquals('TamperLevel1', vlHistory.command_value__c);
        system.assertNotEquals(null, vlHistory.user__c);
        
    }
    
    
    static testMethod void testAssetMaintenanceWorkflow(){
        VL_RegBatchTests.generateSharedTestData();
        generateTestData();
        
        Asset__c asst = [select id from Asset__c where serialNumber__c = 'vltest1'];
        
        //Changing the serial should trigger the maintence VL_Clear_Module workflow to fire
        asst.serialNumber__c = '12345';
        update asst;
        
        Asset__c asstCheck = [select id, name, serialNumber__c, start_mode__c, module_type__c, 
            pending_start_mode_status__c, tamper_level__c from Asset__c where id = :asst.id];
        
        system.debug('start_mode__c: ' + asstCheck.start_mode__c);
        system.debug('module_type__c: ' + asstCheck.module_type__c);
        system.debug('pending_start_mode_status__c: ' + asstCheck.Pending_Start_Mode_Status__c);
        system.debug('Modutamper_level__cle: ' + asstCheck.tamper_level__c);
        
        //Verify that the fields were cleared
        system.assert(asstCheck.Start_Mode__c == null && asstCheck.Module_Type__c == null && 
            asstCheck.Pending_Start_Mode_Status__c == null && asstCheck.Tamper_Level__c == null);
    }
}