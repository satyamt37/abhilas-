@isTest
private class GP_AddCCANController_UT {

    static testMethod void testGeneralMethods() {
        GP_TestData.InsertCustomerSiteProfileId();
        GP_TestData.addPortalManagerOverageIDForTests();
        Account testAcct = GP_TestData.createTestAccount('Customer_Account_Type');
        User testUser = GP_TestData.createTestRegistrationUser();
        GP_AddCCANController.addCWSAttribs('1234', 'abcd');
        system.runAs(testUser){
            GP_AddCCANController ctrl = new GP_AddCCANController();
            ctrl.cardNumber = '13245';
            boolean bool = ctrl.isRegistration;
            system.assertEquals(bool, true);
            User ctrlUser = ctrl.getUser();
            system.assertEquals(ctrlUser.Country__c, 'China');
            string ctrlyear = ctrl.commYear;
            system.assertEquals(ctrlyear, ''+System.Today().year());
            string ctrlmonth = ctrl.commMonth;
            system.assertEquals(ctrlmonth, ''+System.Today().month());
            List<SelectOption> ctrlMList = ctrl.getCommMonthList();
            system.assertEquals(ctrlMList.size(), 12);
            List<SelectOption> ctrlYList = ctrl.getCommYearList();
            system.assertEquals(ctrlYList.size(), 52);
        }
    }
    
    static testMethod void testAddCCAN(){
        GP_TestData.InsertCustomerSiteProfileId();
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.addLVLSettingsForTests();
        User testUser = GP_TestData.createTestPortalUser();
        Account testAcct = GP_TestData.createTestAccount('Customer_Account_Type');
        Contract_c__c testContract = GP_TestData.createTestPortalContract_Brazil();
        testContract.Account__c = testAcct.Id;
        testContract.Commencement_Date__c = system.today();
        testContract.Active_Assets__c = 1;
        testContract.SOURCE__c = 'CN_CCFL_OU';
        Asset__c testAsset = GP_TestData.createTestPortalAsset();
        testAsset.Contract_Number__c = testContract.Id;
        update testAsset;
        update testContract;
        GP_TestData.createCountrySettingsForChina();
        system.runAs(testUser){
            GP_AddCCANController ctrl = new GP_AddCCANController();
            ctrl.Authorized = true;
            ctrl.contractSerial = '1234';
            string ctrlmonth = ctrl.commMonth;
            string ctrlyear = ctrl.commYear;
            ctrl.contractNumber = 'FPS36247';
            ctrl.contractZip = '37203'; 
            ctrl.cardName = 'XYZ';
            ctrl.legalStatus = true;
            ctrl.countrySelect = 'Yes';
            ctrl.userDefaultCurrency = 'BRL';
            ctrl.setCtryCookie();
            PageReference pageref = ctrl.AddCCAN();
          //  system.debug('page ref = ' + pageref);
            PageReference controlPage = Page.GP_Contracts;
          //  system.assertEquals(controlPage.getURL(), pageref.getURL());
        }
    }
    
}