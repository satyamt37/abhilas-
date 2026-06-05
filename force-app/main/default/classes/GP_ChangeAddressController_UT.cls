@isTest
private class GP_ChangeAddressController_UT {
    
    static testMethod void testChangeAddressAsCustomer() {
        
        GP_TestData.addWPSUrlForTests();
        GP_TestData.createCountrySettingsForChina();
        GP_TestData.addPageGroupsForTests();
        GP_TestData.addPortalManagerOverageIDForTests();
        User u = GP_TestData.createTestPortalUser();
        
        //Contract_c__c cont = CP_TestData.createTestPortalContract();
        //Account acct = CP_TestData.createTestAccount('Customer_Account_Type');//
        //cont.Account__c = acct.Id;
        //update cont;
        PageReference pageRef = Page.GP_ChangeAddress;
        Test.setCurrentPage(pageRef);
        Test.setMock(WebServiceMock.class, new CP_SiebelMock());
        System.RunAs(u){
        
            Test.startTest();
           
        apexPages.currentPage().getHeaders().put('USER-AGENT','Mobile');
        GP_ChangeAddressController controller = new GP_ChangeAddressController();
            
        //No first name
        controller.changeAddress();
        list<ApexPages.Message> errMessages = ApexPages.getMessages();
        system.assertEquals(ApexPages.Severity.ERROR, errMessages[0].getSeverity());
        
        //No last name
        controller.firstName = 'Brian';
        controller.changeAddress();
        errMessages = ApexPages.getMessages();
        system.assertEquals(ApexPages.Severity.ERROR, errMessages[1].getSeverity());
        
        //No state
        controller.lastName = 'Beaird';
        controller.state = 'None';
        controller.street1='';
        controller.changeAddress();
        errMessages = ApexPages.getMessages();
        system.assertEquals(ApexPages.Severity.ERROR, errMessages[2].getSeverity());
        
        //Bad e-mail
        controller.state = 'TN';
        controller.emailAddress = 'bob';
        controller.emailAddressVerification = 'bob';
        controller.changeAddress();
        errMessages = ApexPages.getMessages();
        system.assertEquals(ApexPages.Severity.ERROR, errMessages[3].getSeverity());
        
        
        //No address choice
        controller.emailAddress = 'bob@example.com';
        controller.emailAddressVerification = 'bob@example.com';controller.changeAddress();
        errMessages = ApexPages.getMessages();
        system.assertEquals(ApexPages.Severity.ERROR, errMessages[4].getSeverity());
        
        controller.next();
        system.assertEquals(false, controller.showContracts);
                
            controller.business = true;
            controller.billing = true;
            controller.equipmentLocation = true;
            
            controller.street1 = '123 Suite';
            controller.street2 = '345 Street';
            controller.phone = '5555555555';
            controller.zip = '37203';
            controller.allContracts = true;
            controller.contractsString = '';
            PageReference retVal = controller.changeAddress();
            errMessages = ApexPages.getMessages();
            System.debug('errMessages:'+errMessages);
            system.assertEquals(9, errMessages.size());
            system.assertEquals(retVal, null);
            
            //system.assertEquals(ApexPages.Severity.CONFIRM, errMessages[8].getSeverity());
            controller.next();
            system.assertEquals(false, controller.showContracts);
        
            //Test getAllStates
            AdminUtility.getAllStatesAbbrev();
        
        List<SelectOption> states = controller.getStateOptions();
        List<SelectOption> contOptions = controller.getAllContractsOptions();
        controller.back();
        system.assertEquals(false, controller.showContracts);
        
        GP_ChangeAddressController ctl = new GP_ChangeAddressController();
        ctl.firstName = 'test';
        ctl.lastName='test';
        ctl.city='nashville';
        ctl.phone='8414';
        ctl.emailAddress='test@cat.com';
        ctl.emailAddressVerification='test@cat.com';
        ctl.business = true;
        ctl.billing = true;
        ctl.equipmentLocation = true;
        ctl.state ='TN';
        ctl.street1 ='West End';
        ctl.allContracts = false;
        ctl.contractsString = '111-1111111-111';
        ctl.changeAddress();
        system.assertEquals(false, ctl.showContracts);
        ctl.next();
        system.assertEquals(true, ctl.showContracts);
            Test.stopTest();
        }
    }
     
}