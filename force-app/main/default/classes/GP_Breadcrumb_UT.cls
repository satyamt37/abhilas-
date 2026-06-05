@isTest
private class GP_Breadcrumb_UT {

    static testMethod void testBreadcrumbs() {
        
        GP_TestData.addPortalManagerOverageIDForTests();
        User testCustomer = GP_TestData.createTestPortalUser();
        Test.startTest();
        
        PageReference pageRef = Page.GP_Home;
        
        Test.setCurrentPage(pageRef);
        GP_Breadcrumb bc = new GP_Breadcrumb();
        
        List<GP_Breadcrumb.breadcrumbFields> breadcrumbs = bc.breadcrumbs;
        
        //Test Home
        system.assertEquals('Home', breadcrumbs[0].label, 'Home test');
        
        //Test no page name
        pageRef = Page.VL_BulkDisable;
        Test.setCurrentPage(pageRef);
        breadcrumbs = bc.breadcrumbs;
        
        //system.assertEquals('Home', breadcrumbs[0].label, 'No label');
        //system.assertEquals('vl_bulkdisable', breadcrumbs[1].label, 'No label');
        
        
        //Test unauthenticated customer
        //User user = GP_TestData.createTestPortalUser('en_US');
       // User user = [select id from user where name = 'catfinancialglobal Site Guest User' and isActive = true Limit 1];
       // user.ProfileId = '00eF0000001CBmTIAW';
        //update user;
        
        User user = new User(
            //ContactId = contact.Id,
            Username = 'fpdportaltest3@portal.catfinancial.com',
            Email = 'testemail@cat.com',
            FederationIdentifier = 'fpdportaltest3',
            FirstName = 'Portal',
            LastName = 'Test',
            Alias = 'porttest',
            CommunityNickname = 'fpdporttest3',
            ProfileID = '00eF0000001CBmTIAW',            
            Portal_Challenge_Question__c = 'Question',
            PortalRole = 'Manager',
            FPD_Division__c = 'FPD',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey='UTF-8',
            Business_Division__c = 'Test DV', 
            FPD_Office__c = 'China', 
            Country__c = 'CHINA',
            Portal_Country__c ='CN',
            Portal_Locale__c ='zh_CN');
         insert user;
        system.runAs(user){
            pageRef = Page.GP_Login;
            Test.setCurrentPage(pageRef);
            breadcrumbs = bc.breadcrumbs;
            system.assertEquals('Home', breadcrumbs[0].label, 'Unauth Cust');
            system.assertEquals('Login', breadcrumbs[1].label, 'Unauth Cust');
        }
        
        //Test authenticated customer @ contract summary
        system.runAs(testCustomer){
            pageRef = Page.GP_ContractSummary;
            pageRef.getParameters().clear();
            pageRef.getParameters().put('contractId', 'a0A54000000DlGUEA0');
            bc.contractId = 'a0A54000000DlGUEA0';
            Test.setCurrentPage(pageRef);
            breadcrumbs = bc.breadcrumbs;
            system.debug('breadcrumb0: ' + breadcrumbs[0].label);
            system.debug('breadcrumb1: ' + breadcrumbs[1].label);
            system.debug('breadcrumb2: ' + breadcrumbs[2].label);
            system.assertEquals('Home', breadcrumbs[0].label, 'Auth customer LL');
            //system.assertEquals('Lease/Loan Contracts', breadcrumbs[1].label, 'Auth customer LL');
            system.assertEquals('Contract Summary', breadcrumbs[2].label, 'Auth customer LL');
        }
        
               
        //Test authenticated customer @ Add Account
        system.runAs(testCustomer){
            pageRef = Page.GP_AddCCAN;
            Test.setCurrentPage(pageRef);
            breadcrumbs = bc.breadcrumbs;
            System.debug('breadcrumbs:'+breadcrumbs);
            system.assertEquals('Home', breadcrumbs[0].label, 'Auth customer Add account');
           // system.assertEquals('Lease/Loan Contracts', breadcrumbs[1].label, 'Auth customer Add account');
            system.assertEquals('Lease/Loan Contract Verification', breadcrumbs[2].label, 'Auth customer Add account');
        }
        
        system.runAs(testCustomer){
            pageRef = Page.GP_contactus;
            Test.setCurrentPage(pageRef);
            breadcrumbs = bc.breadcrumbs;
        }
        
        system.runAs(testCustomer){
            pageRef = Page.GP_Search;
            Test.setCurrentPage(pageRef);
            breadcrumbs = bc.breadcrumbs;
        }
        
        system.runAs(testCustomer){
            pageRef = Page.GP_LoginException;
            Test.setCurrentPage(pageRef);
            breadcrumbs = bc.breadcrumbs;
        }
        
        
         system.runAs(testCustomer){
            pageRef = Page.GP_InvoiceDeliveryOptions;
            Test.setCurrentPage(pageRef);
            breadcrumbs = bc.breadcrumbs;
        }
        
        
        
        system.runAs(testCustomer){
            pageRef = Page.GP_contracts;
            Test.setCurrentPage(pageRef);
            breadcrumbs = bc.breadcrumbs;
        }
         
        system.runAs(testCustomer){
            pageRef = Page.GP_forms;
            Test.setCurrentPage(pageRef);
            breadcrumbs = bc.breadcrumbs;
        }
        
        system.runAs(testCustomer){
            pageRef = Page.GP_preferences;
            Test.setCurrentPage(pageRef);
            breadcrumbs = bc.breadcrumbs;
        }
        
        system.runAs(testCustomer){
            pageRef = Page.GP_changeaddress;
            Test.setCurrentPage(pageRef);
            breadcrumbs = bc.breadcrumbs;
        }
        
        system.runAs(testCustomer){
            pageRef = Page.GP_openitemdetails;
            Test.setCurrentPage(pageRef);
            breadcrumbs = bc.breadcrumbs;
        }
        
        system.runAs(testCustomer){
            pageRef = Page.GP_Relatedreceipts;
            Test.setCurrentPage(pageRef);
            breadcrumbs = bc.breadcrumbs;
        }
        
        system.runAs(testCustomer){
            pageRef = Page.gp_relatedreceiptsnorr;
            Test.setCurrentPage(pageRef);
            breadcrumbs = bc.breadcrumbs;
        }
        
        
        system.runAs(testCustomer){
            pageRef = Page.gp_openitemdetails;
            Test.setCurrentPage(pageRef);
            breadcrumbs = bc.breadcrumbs;
        }
        
        system.runAs(testCustomer){
            pageRef = Page.gp_openitemdetailslc;
            Test.setCurrentPage(pageRef);
            breadcrumbs = bc.breadcrumbs;
        }
        
        system.runAs(testCustomer){
            pageRef = Page.GP_privacy;
            Test.setCurrentPage(pageRef);
            breadcrumbs = bc.breadcrumbs;
        }
        
        system.runAs(testCustomer){
            pageRef = Page.GP_usermaintenance;
            Test.setCurrentPage(pageRef);
            breadcrumbs = bc.breadcrumbs;
        }
        
        system.runAs(testCustomer){
            pageRef = Page.GP_useraccountlookup;
            Test.setCurrentPage(pageRef);
            breadcrumbs = bc.breadcrumbs;
        }
        
        system.runAs(testCustomer){
            pageRef = Page.GP_accountverification;
            Test.setCurrentPage(pageRef);
            breadcrumbs = bc.breadcrumbs;
        }
        
        Test.stopTest();
        
    }
}