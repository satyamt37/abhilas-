/*
 * Test class to cover AMT_PDF_Controller
 * Last Updated by Raghavendra Nag, as part of improvisation of
 * test class assertion.
 */


@isTest
private class AMT_PDF_Test_1 {
    
    // setup data
    @testSetup static void setupData(){
        
        List<User> testUserList = new List<User>();
        Map<String, Id> testUserMap = new Map<String, Id>();
        List<Account> testAccList = new List<Account>();
        Map<String, Id> testAccMap = new Map<String, Id>();
        List<Account_Mgmt__c> testAccMgmtList = new List<Account_Mgmt__c>();
        List<Admin_Setting__c> linkList = new List<Admin_Setting__c>();
        
        Profile testProfileId = [SELECT Id FROM Profile WHERE Name = 'NABC IL User' LIMIT 1];
        Profile p = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
        Id accRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account Type').getRecordTypeId();
        Id accDealRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Dealer Account Type').getRecordTypeId();
        Id accCompRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Competitor Account Type').getRecordTypeId();
        Id accMgmtRecordTypeId = Schema.SObjectType.Account_Mgmt__c.getRecordTypeInfosByName().get('CFSC Customer Account Plan').getRecordTypeId();
        Id accMgmtRecordTypeId2 = Schema.SObjectType.Account_Mgmt__c.getRecordTypeInfosByName().get('CFCA Dealer Account Plan').getRecordTypeId();
        Id accMgmtRecordTypeId3 = Schema.SObjectType.Account_Mgmt__c.getRecordTypeInfosByName().get('Dealer TAPP/LTAP Document').getRecordTypeId();
        
        testUserList.add(new User(Username = 'test5@testt.com',
                                 LastName = 'test5last',
                                 Email = 'test5@testt.com',
                                 Alias = 'testa5',
                                 CommunityNickname = 'testnick5',
                                 TimeZoneSidKey = 'Europe/Amsterdam',
                                 EmailEncodingKey = 'UTF-8',
                                 ProfileId = testProfileId.Id,
                                 FederationIdentifier = 'testU4',
                                 LanguageLocaleKey = 'en_US',
                                 LocaleSidKey = 'nl_NL'));
        testUserList.add(new User(Alias = 'standt', 
                                  Email='standarduser@test.com', 
                                  EmailEncodingKey='UTF-8', 
                                  LastName='Testing', 
                                  LanguageLocaleKey='en_US', 
                                  LocaleSidKey='en_US', 
                                  ProfileId = p.Id, FederationIdentifier = 'testUAdmin8', 
                                  TimeZoneSidKey='America/Los_Angeles', UserName='testusername8@CAT.COM'));
        testUserList.add(new User(Alias = 'standt', 
                                  Email='standarduser@test.com', 
                                  EmailEncodingKey='UTF-8', 
                                  LastName='Testing', 
                                  LanguageLocaleKey='es', 
                                  LocaleSidKey='es', 
                                  ProfileId = p.Id, FederationIdentifier = 'testUAdmin2', 
                                  TimeZoneSidKey='America/Los_Angeles', UserName='testusername2@CAT.COM'));
        testUserList.add(new User(Alias = 'standt', 
                                  Email='standarduser@test.com', 
                                  EmailEncodingKey='UTF-8', 
                                  LastName='Testing', 
                                  LanguageLocaleKey='es_MX', 
                                  LocaleSidKey='es_MX', 
                                  ProfileId = p.Id, FederationIdentifier = 'testUAdmin3', 
                                  TimeZoneSidKey='America/Los_Angeles', UserName='testusername3@CAT.COM'));
        testUserList.add(new User(Alias = 'standt', 
                                  Email='standarduser@test.com', 
                                  EmailEncodingKey='UTF-8', 
                                  LastName='Testing', 
                                  LanguageLocaleKey='pt_BR', 
                                  LocaleSidKey='pt_BR', 
                                  ProfileId = p.Id, FederationIdentifier = 'testUAdmin4', 
                                  TimeZoneSidKey='America/Los_Angeles', UserName='testusername4@CAT.COM'));
        testUserList.add(new User(Alias = 'standt', 
                                  Email='standarduser@test.com', 
                                  EmailEncodingKey='UTF-8', 
                                  LastName='Testing', 
                                  LanguageLocaleKey='fr', 
                                  LocaleSidKey='fr', 
                                  ProfileId = p.Id, FederationIdentifier = 'testUAdmin5', 
                                  TimeZoneSidKey='America/Los_Angeles', UserName='testusername5@CAT.COM'));
        testUserList.add(new User(Alias = 'standt', 
                                  Email='standarduser@test.com', 
                                  EmailEncodingKey='UTF-8', 
                                  LastName='Testing', 
                                  LanguageLocaleKey='zh_CN', 
                                  LocaleSidKey='zh_CN', 
                                  ProfileId = p.Id, FederationIdentifier = 'testUAdmin6', 
                                  TimeZoneSidKey='America/Los_Angeles', UserName='testusername6@CAT.COM'));
        testUserList.add(new User(Alias = 'standt', 
                                  Email='standarduser@test.com', 
                                  EmailEncodingKey='UTF-8', 
                                  LastName='Testing', 
                                  LanguageLocaleKey='ja', 
                                  LocaleSidKey='ja', 
                                  ProfileId = p.Id, FederationIdentifier = 'testUAdmin7', 
                                  TimeZoneSidKey='America/Los_Angeles', UserName='testusername7@CAT.COM'));
        testUserList.add(new User(Alias = 'standt', 
                                  Email='standarduser@test.com', 
                                  EmailEncodingKey='UTF-8', 
                                  LastName='Testing', 
                                  LanguageLocaleKey='it', 
                                  LocaleSidKey='it', 
                                  ProfileId = p.Id, FederationIdentifier = 'testUAdmin9', 
                                  TimeZoneSidKey='America/Los_Angeles', UserName='testusername9@CAT.COM'));
        insert testUserList;
        
        for(User u : testUserList){
            testUserMap.put(u.FederationIdentifier, u.Id);
        }
        
        testAccList.add(new Account(Name = 'Test Account', 
                                    Account_Manager__c = testUserMap.get('testU4'), 
                                    Cust_Number_of_Contracts__c = 3,
                                    Cust_Type_of_Business__c = 'test', 
                                    Website = 'testweb',
                                    Total_Active_Assets__c = 3,
                                    Total_Net_Investment__c = 30000,
                                    phone = '88838271',
                                    Description = 'test',
                                    RecordTypeId = accRecordTypeId));
        testAccList.add(new Account(Name='test Competitor',
                                    RecordTypeId = accCompRecordTypeId));
        testAccList.add(new Account(Name='Test Dealer',
                                    RecordTypeId = accDealRecordTypeId));
        testAccList.add(new Account(Name='Test Dealer 2',
                                    RecordTypeId = accDealRecordTypeId));
        insert testAccList;
        
        for(Account acc : testAccList){
            testAccMap.put(acc.Name, acc.Id);
        }
        
        testAccMgmtList.add(new Account_Mgmt__c(Account__c = testAccMap.get('Test Account'),
                                                          Annual_Profits__c = 100,
                                                          Annual_Sales__c = 100,
                                                          Competitor1__c = testAccMap.get('test Competitor'),
                                                          Competitor_1_Caller__c = 'test',
                                                          Customer_Issues__c = 'test',
                                                          Customer_Satisfaction__c = 'test',
                                                          Forecasted_Growth__c = 12,
                                                          Last_Financial_Statement__c = date.today(),
                                                          Market_Share__c = 12,
                                                          New_Business_Volume__c = 1000,
                                                          Next_Update__c = date.today(),
                                                          Partner1__c = 'test',
                                                          Partner_Contact_1__c = 'test',
                                                          Past_Accomplishments__c = 'test',
                                                          Pay_History__c = 'test',
                                                          Projects__c = 'test',
                                                          ROE__c = 12,
                                                          Strength1__c = 'test',
                                                          Weakness1__c = 'test',
                                                          Time_in_Business__c = 12,
                                                          Type_of_Business__c = 'test',
                                                          Open_Contracts__c = 'test',
                                                          Outstanding_Amount__c = 12,
                                                          RecordTypeId = accMgmtRecordTypeId));
        testAccMgmtList.add(new Account_Mgmt__c(Account__c = testAccMap.get('Test Dealer'),
                                                          Annual_Profits__c = 100,
                                                          Annual_Sales__c = 100,
                                                          Competitor1__c = testAccMap.get('test Competitor'),
                                                          Competitor_1_Caller__c = 'test',
                                                          Customer_Issues__c = 'test',
                                                          Customer_Satisfaction__c = 'test',
                                                          Forecasted_Growth__c = 12,
                                                          Last_Financial_Statement__c = date.today(),
                                                          Market_Share__c = 12,
                                                          New_Business_Volume__c = 1000,
                                                          Next_Update__c = date.today(),
                                                          Partner1__c = 'test',
                                                          Partner_Contact_1__c = 'test',
                                                          Past_Accomplishments__c = 'test',
                                                          Pay_History__c = 'test',
                                                          Projects__c = 'test',
                                                          ROE__c = 12,
                                                          Strength1__c = 'test',
                                                          Weakness1__c = 'test',
                                                          Time_in_Business__c = 12,
                                                          Type_of_Business__c = 'test',
                                                          Open_Contracts__c = 'test',
                                                          Outstanding_Amount__c = 12,
                                                          RecordTypeId = accMgmtRecordTypeId2));
        testAccMgmtList.add(new Account_Mgmt__c(Account__c = testAccMap.get('Test Dealer 2'),
                                                          Annual_Profits__c = 100,
                                                          Annual_Sales__c = 100,
                                                          Competitor1__c = testAccMap.get('test Competitor'),
                                                          Competitor_1_Caller__c = 'test',
                                                          Customer_Issues__c = 'test',
                                                          Customer_Satisfaction__c = 'test',
                                                          Forecasted_Growth__c = 12,
                                                          Last_Financial_Statement__c = date.today(),
                                                          Market_Share__c = 12,
                                                          New_Business_Volume__c = 1000,
                                                          Next_Update__c = date.today(),
                                                          Partner1__c = 'test',
                                                          Partner_Contact_1__c = 'test',
                                                          Past_Accomplishments__c = 'test',
                                                          Pay_History__c = 'test',
                                                          Projects__c = 'test',
                                                          ROE__c = 12,
                                                          Strength1__c = 'test',
                                                          Weakness1__c = 'test',
                                                          Time_in_Business__c = 12,
                                                          Type_of_Business__c = 'test',
                                                          Open_Contracts__c = 'test',
                                                          Outstanding_Amount__c = 12,
                                                          RecordTypeId = accMgmtRecordTypeId3));
        insert testAccMgmtList;
        
        linkList.add(new Admin_Setting__c(Name = 'WPS URL', text_value__c = 'http://foo.bar/'));
        linkList.add(new Admin_Setting__c(Name = 'Att URL', text_value__c = 'http://foo.bar/'));
        insert linkList;
    }
    
    static testMethod void TestConstructor() {
        
        Id accMgmtRecordTypeId = Schema.SObjectType.Account_Mgmt__c.getRecordTypeInfosByName().get('CFSC Customer Account Plan').getRecordTypeId();
        
        Account testAcc = [SELECT Id FROM Account WHERE Name =: 'Test Account'];
        Account_Mgmt__c testAMT = [SELECT Id FROM Account_Mgmt__c WHERE Account__r.Id =: testAcc.Id AND RecordTypeId =: accMgmtRecordTypeId];
        
        insert new SB_Ref_Table__c(Name = 'English', 
                                   Country_Code__c = 'test', 
                                   Object__c = 'AMT',
                                   Company_Code__c = 'testcode', 
                                   Letter_Code__c = 'testcode', 
                                   Letter_Description__c = 'test', 
                                   Class__c = 'test');
        ApexPages.StandardController ctrl = new ApexPages.Standardcontroller (testAMT);
        PageReference ref = new PageReference ('/apex/AMT_GeneratePDF?amtId='
                                                        +testAMT.Id);
        Test.setCurrentPageReference(ref);
        AMT_PDF_Controller controller = new AMT_PDF_Controller(ctrl);
        
        User u1 = [SELECT Id FROM User WHERE FederationIdentifier =: 'testUAdmin8'];
        
        Test.setMock(WebServiceMock.class, new AMT_PDFServiceCallMock());
        System.runAs(u1){
            
            Test.startTest();
            
            controller.selectedLanguage = 'English';
            
            // Included by Raghavendra Nag - Improvement of assertions
            PageReference nextPage = ApexPages.currentPage();
            PageReference curpageRef = controller.generatePDF();
            System.assertEquals(nextPage, curpageRef, 'Actual Page : '+curpageRef);
            
            List<SelectOption> langList = controller.getLanguageList();
            // Included by Raghavendra Nag - Improvement of assertions
            System.assertEquals(FALSE,langList.isEmpty());
            
            Boolean noData = controller.getContainsAttachments();
            // Included by Raghavendra Nag - Improvement of assertions
            System.assertEquals(FALSE,noData);
            
            Blob valueBlob = Blob.valueOf('Testing');
            String att = EncodingUtil.base64Encode(valueBlob);      
            controller.saveAttachment(att);
            
            // Included by Raghavendra Nag - Improvement of assertions
            Account_Mgmt__c assertAMT = [SELECT Id,Document_Language__c FROM Account_Mgmt__c WHERE Account__r.Id =: testAcc.Id];
            System.assertEquals(controller.selectedLanguage, assertAMT.Document_Language__c);
           	// Included by Raghavendra Nag - Improvement of assertions 
            Attachment assertAtt = [SELECT Id FROM Attachment WHERE ParentId =: testAMT.Id];
            System.assertEquals(TRUE,assertAtt != NULL);
            
            // Included by Raghavendra Nag - Improvement of assertions
            Boolean containsData = controller.getContainsAttachments();
            System.assertEquals(TRUE,containsData);
            
            List<AMT_PDF_Controller.AttachmentVO> attList = controller.getAttachmentList();
            PageReference r1 = controller.GoToAMT();
            
            // Included by Raghavendra Nag - Improvement of assertions
            System.assertEquals('/'+testAMT.Id, r1.getUrl(), 'Actual URL : '+r1.getUrl());
            
            Test.stopTest();
        }
    }
    
    public static testMethod void testAttachmentVO(){
        AMT_PDF_Controller.AttachmentVO attVO = new AMT_PDF_Controller.AttachmentVO ();
    }
    
    static testMethod void testCPContructorSpanishEuropean(){
        
        
        Account testAcc = [SELECT Id FROM Account WHERE Name =: 'Test Account'];
        Account_Mgmt__c testAMT = [SELECT Id FROM Account_Mgmt__c WHERE Account__r.Id =: testAcc.Id];
        
        insert new SB_Ref_Table__c(Name = 'English', 
                                   Country_Code__c = 'test', 
                                   Object__c = 'AMT',
                                   Company_Code__c = 'testcode', 
                                   Letter_Code__c = 'testcode', 
                                   Letter_Description__c = 'test', 
                                   Class__c = 'test');
        
        User testAdminUser = [SELECT Id FROM User WHERE FederationIdentifier =: 'testUAdmin2'];
        
        Test.setMock(WebServiceMock.class, new AMT_PDFServiceCallMock());
        
        System.runAs(testAdminUser){
            
            ApexPages.StandardController ctrl = new ApexPages.Standardcontroller (testAMT);
            PageReference ref = new PageReference ('/apex/AMT_GeneratePDF?amtId='
                                                   +testAMT.Id);
            Test.setCurrentPageReference(ref);
            AMT_PDF_Controller controller = new AMT_PDF_Controller(ctrl);
            
            Test.startTest();
			controller.selectedLanguage = 'Spanish European';
			
            // Included by Raghavendra Nag - Improvement of assertions
            PageReference nextPage = ApexPages.currentPage();
			PageReference curpageRef = controller.generatePDF();
            
            System.assertEquals(nextPage, curpageRef, 'Actual Page : '+curpageRef);
            
            List<SelectOption> langList = controller.getLanguageList();
            // Included by Raghavendra Nag - Improvement of assertions
            System.assertEquals(FALSE,langList.isEmpty());
            
            Test.stopTest();
        }
    }
    
    static testMethod void testCPContructorSpanishEuropean2(){
        
        
        Account testAcc = [SELECT Id FROM Account WHERE Name =: 'Test Dealer'];
        Account_Mgmt__c testAMT = [SELECT Id FROM Account_Mgmt__c WHERE RecordType.Name =: 'CFCA Dealer Account Plan'];
        
        insert new SB_Ref_Table__c(Name = 'English', 
                                   Country_Code__c = 'test', 
                                   Object__c = 'AMT',
                                   Company_Code__c = 'testcode', 
                                   Letter_Code__c = 'testcode', 
                                   Letter_Description__c = 'test', 
                                   Class__c = 'test');
        
        User testAdminUser = [SELECT Id FROM User WHERE FederationIdentifier =: 'testUAdmin2'];
        
        Test.setMock(WebServiceMock.class, new AMT_PDFServiceCallMock());
        
        System.runAs(testAdminUser){
            
            ApexPages.StandardController ctrl = new ApexPages.Standardcontroller (testAMT);
            PageReference ref = new PageReference ('/apex/AMT_GeneratePDF?amtId='
                                                   +testAMT.Id);
            Test.setCurrentPageReference(ref);
            AMT_PDF_Controller controller = new AMT_PDF_Controller(ctrl);
            
            Test.startTest();
			controller.selectedLanguage = 'Spanish European';
			
            // Included by Raghavendra Nag - Improvement of assertions
            PageReference nextPage = ApexPages.currentPage();
			PageReference curpageRef = controller.generatePDF();
            
            System.assertEquals(nextPage, curpageRef, 'Actual Page : '+curpageRef);
            
            List<SelectOption> langList = controller.getLanguageList();
            // Included by Raghavendra Nag - Improvement of assertions
            System.assertEquals(FALSE,langList.isEmpty());
            
            Test.stopTest();
        }
    }
    
    static testMethod void testCPContructorSpanishMexican(){
        
        
        Account testAcc = [SELECT Id FROM Account WHERE Name =: 'Test Account'];
        Account_Mgmt__c testAMT = [SELECT Id FROM Account_Mgmt__c WHERE Account__r.Id=:testAcc.Id];
        
        insert new SB_Ref_Table__c(Name = 'English', 
                                   Country_Code__c = 'test', 
                                   Object__c = 'AMT',
                                   Company_Code__c = 'testcode', 
                                   Letter_Code__c = 'testcode', 
                                   Letter_Description__c = 'test', 
                                   Class__c = 'test');
        
        User testAdminUser = [SELECT Id FROM User WHERE FederationIdentifier =: 'testUAdmin3'];
        
        Test.setMock(WebServiceMock.class, new AMT_PDFServiceCallMock());
        
        System.runAs(testAdminUser){
            
            ApexPages.StandardController ctrl = new ApexPages.Standardcontroller (testAMT);
            PageReference ref = new PageReference ('/apex/AMT_GeneratePDF?amtId='
                                                   +testAMT.Id);
            Test.setCurrentPageReference(ref);
            AMT_PDF_Controller controller = new AMT_PDF_Controller(ctrl);
            
            Test.startTest();
			controller.selectedLanguage = 'Spanish Mexican';
			
            // Included by Raghavendra Nag - Improvement of assertions
            PageReference nextPage = ApexPages.currentPage();
			PageReference curpageRef = controller.generatePDF();
            
            System.assertEquals(nextPage, curpageRef, 'Actual Page : '+curpageRef);
            
            List<SelectOption> langList = controller.getLanguageList();
            // Included by Raghavendra Nag - Improvement of assertions
            System.assertEquals(FALSE,langList.isEmpty());
            
            Test.stopTest();
        }
    }
    
    static testMethod void testCPContructorSpanishMexican2(){
        
        
        Account testAcc = [SELECT Id FROM Account WHERE Name =: 'Test Dealer'];
        Account_Mgmt__c testAMT = [SELECT Id FROM Account_Mgmt__c WHERE RecordType.Name =: 'Dealer TAPP/LTAP Document'];
        
        insert new SB_Ref_Table__c(Name = 'English', 
                                   Country_Code__c = 'test', 
                                   Object__c = 'AMT',
                                   Company_Code__c = 'testcode', 
                                   Letter_Code__c = 'testcode', 
                                   Letter_Description__c = 'test', 
                                   Class__c = 'test');
        
        User testAdminUser = [SELECT Id FROM User WHERE FederationIdentifier =: 'testUAdmin3'];
        
        Test.setMock(WebServiceMock.class, new AMT_PDFServiceCallMock());
        
        System.runAs(testAdminUser){
            
            ApexPages.StandardController ctrl = new ApexPages.Standardcontroller (testAMT);
            PageReference ref = new PageReference ('/apex/AMT_GeneratePDF?amtId='
                                                   +testAMT.Id);
            Test.setCurrentPageReference(ref);
            AMT_PDF_Controller controller = new AMT_PDF_Controller(ctrl);
            
            Test.startTest();
			controller.selectedLanguage = 'Spanish Mexican';
			
            // Included by Raghavendra Nag - Improvement of assertions
            PageReference nextPage = ApexPages.currentPage();
			PageReference curpageRef = controller.generatePDF();
            
            System.assertEquals(nextPage, curpageRef, 'Actual Page : '+curpageRef);
            
            List<SelectOption> langList = controller.getLanguageList();
            // Included by Raghavendra Nag - Improvement of assertions
            System.assertEquals(FALSE,langList.isEmpty());
            
            Test.stopTest();
        }
    }
    
    static testMethod void testCPContructorSpanishPortuguese(){
        
        Account testAcc = [SELECT Id FROM Account WHERE Name =: 'Test Account'];
        Account_Mgmt__c testAMT = [SELECT Id FROM Account_Mgmt__c WHERE Account__r.Id =: testAcc.Id];
        
        insert new SB_Ref_Table__c(Name = 'English', 
                                   Country_Code__c = 'test', 
                                   Object__c = 'AMT',
                                   Company_Code__c = 'testcode', 
                                   Letter_Code__c = 'testcode', 
                                   Letter_Description__c = 'test', 
                                   Class__c = 'test');
        
        User testAdminUser = [SELECT Id FROM User WHERE FederationIdentifier =: 'testUAdmin4'];
        
        Test.setMock(WebServiceMock.class, new AMT_PDFServiceCallMock());
        
        System.runAs(testAdminUser){
            
            ApexPages.StandardController ctrl = new ApexPages.Standardcontroller (testAMT);
            PageReference ref = new PageReference ('/apex/AMT_GeneratePDF?amtId='
                                                   +testAMT.Id);
            Test.setCurrentPageReference(ref);
            AMT_PDF_Controller controller = new AMT_PDF_Controller(ctrl);
            
            Test.startTest();
			controller.selectedLanguage = 'Portuguese';
			 
            // Included by Raghavendra Nag - Improvement of assertions
            PageReference nextPage = ApexPages.currentPage();
			PageReference curpageRef = controller.generatePDF();
            
            System.assertEquals(nextPage, curpageRef, 'Actual Page : '+curpageRef);
            Test.stopTest();
        }
    }
    
    static testMethod void testCPContructorSpanishFrench(){
        
        Account testAcc = [SELECT Id FROM Account WHERE Name =: 'Test Account'];
        Account_Mgmt__c testAMT = [SELECT Id FROM Account_Mgmt__c WHERE Account__r.Id =: testAcc.Id];
        
        insert new SB_Ref_Table__c(Name = 'English', 
                                   Country_Code__c = 'test', 
                                   Object__c = 'AMT',
                                   Company_Code__c = 'testcode', 
                                   Letter_Code__c = 'testcode', 
                                   Letter_Description__c = 'test', 
                                   Class__c = 'test');
        
        User testAdminUser = [SELECT Id FROM User WHERE FederationIdentifier =: 'testUAdmin5'];
        
        Test.setMock(WebServiceMock.class, new AMT_PDFServiceCallMock());
        
        System.runAs(testAdminUser){
            
            ApexPages.StandardController ctrl = new ApexPages.Standardcontroller (testAMT);
            PageReference ref = new PageReference ('/apex/AMT_GeneratePDF?amtId='
                                                   +testAMT.Id);
            Test.setCurrentPageReference(ref);
            AMT_PDF_Controller controller = new AMT_PDF_Controller(ctrl);
            
            Test.startTest();
			controller.selectedLanguage = 'French';
			
            // Included by Raghavendra Nag - Improvement of assertions
            PageReference nextPage = ApexPages.currentPage();
			PageReference curpageRef = controller.generatePDF();
            
            System.assertEquals(nextPage, curpageRef, 'Actual Page : '+curpageRef);
            Test.stopTest();
        }
    }
    
    static testMethod void testCPContructorSpanishChinese(){
        
        Account testAcc = [SELECT Id FROM Account WHERE Name =: 'Test Account'];
        Account_Mgmt__c testAMT = [SELECT Id FROM Account_Mgmt__c WHERE Account__r.Id =: testAcc.Id];
        
        insert new SB_Ref_Table__c(Name = 'English', 
                                   Country_Code__c = 'test', 
                                   Object__c = 'AMT',
                                   Company_Code__c = 'testcode', 
                                   Letter_Code__c = 'testcode', 
                                   Letter_Description__c = 'test', 
                                   Class__c = 'test');
        
        User testAdminUser = [SELECT Id FROM User WHERE FederationIdentifier =: 'testUAdmin6'];
        
        Test.setMock(WebServiceMock.class, new AMT_PDFServiceCallMock());
        
        System.runAs(testAdminUser){
            
            ApexPages.StandardController ctrl = new ApexPages.Standardcontroller (testAMT);
            PageReference ref = new PageReference ('/apex/AMT_GeneratePDF?amtId='
                                                   +testAMT.Id);
            Test.setCurrentPageReference(ref);
            AMT_PDF_Controller controller = new AMT_PDF_Controller(ctrl);
            
            Test.startTest();
			controller.selectedLanguage = 'Chinese';
			
            // Included by Raghavendra Nag - Improvement of assertions
            PageReference nextPage = ApexPages.currentPage();
			PageReference curpageRef = controller.generatePDF();
            
            System.assertEquals(nextPage, curpageRef, 'Actual Page : '+curpageRef);
            Test.stopTest();
        }
    }
    
    static testMethod void testCPContructorSpanishJapanese(){
        
        Account testAcc = [SELECT Id FROM Account WHERE Name =: 'Test Account'];
        Account_Mgmt__c testAMT = [SELECT Id FROM Account_Mgmt__c WHERE Account__r.Id =: testAcc.Id];
        
        insert new SB_Ref_Table__c(Name = 'English', 
                                   Country_Code__c = 'test', 
                                   Object__c = 'AMT',
                                   Company_Code__c = 'testcode', 
                                   Letter_Code__c = 'testcode', 
                                   Letter_Description__c = 'test', 
                                   Class__c = 'test');
        
        User testAdminUser = [SELECT Id FROM User WHERE FederationIdentifier =: 'testUAdmin7'];
        
        Test.setMock(WebServiceMock.class, new AMT_PDFServiceCallMock());
        
        System.runAs(testAdminUser){
            
            ApexPages.StandardController ctrl = new ApexPages.Standardcontroller (testAMT);
            PageReference ref = new PageReference ('/apex/AMT_GeneratePDF?amtId='
                                                   +testAMT.Id);
            Test.setCurrentPageReference(ref);
            AMT_PDF_Controller controller = new AMT_PDF_Controller(ctrl);
            
            Test.startTest();
			controller.selectedLanguage = 'Japanese';
            
            // Included by Raghavendra Nag - Improvement of assertions
            PageReference nextPage = ApexPages.currentPage();
			PageReference curpageRef = controller.generatePDF();
            
            System.assertEquals(nextPage, curpageRef, 'Actual Page : '+curpageRef);
            Test.stopTest();
        }
    }
    
    static testMethod void testCPContructorSpanishItalian(){
        
        Account testAcc = [SELECT Id FROM Account WHERE Name =: 'Test Account'];
        Account_Mgmt__c testAMT = [SELECT Id FROM Account_Mgmt__c WHERE Account__r.Id =: testAcc.Id];
        
        insert new SB_Ref_Table__c(Name = 'English', 
                                   Country_Code__c = 'test', 
                                   Object__c = 'AMT',
                                   Company_Code__c = 'testcode', 
                                   Letter_Code__c = 'testcode', 
                                   Letter_Description__c = 'test', 
                                   Class__c = 'test');
        
        User testAdminUser = [SELECT Id FROM User WHERE FederationIdentifier =: 'testUAdmin9'];
                
        Test.setMock(WebServiceMock.class, new AMT_PDFServiceCallMock());
        
        System.runAs(testAdminUser){
            
            ApexPages.StandardController ctrl = new ApexPages.Standardcontroller (testAMT);
            PageReference ref = new PageReference ('/apex/AMT_GeneratePDF?amtId='
                                                   +testAMT.Id);
            Test.setCurrentPageReference(ref);
            AMT_PDF_Controller controller = new AMT_PDF_Controller(ctrl);
            
            Test.startTest();
			controller.selectedLanguage = 'Italian';
            
            // Included by Raghavendra Nag - Improvement of assertions
            PageReference nextPage = ApexPages.currentPage();
			PageReference curpageRef = controller.generatePDF();
            
            System.assertEquals(nextPage, curpageRef, 'Actual Page : '+curpageRef);
            Test.stopTest();
        }
    }
}