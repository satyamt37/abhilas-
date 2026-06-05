@isTest
private class AMT_PDF_Test{
static testMethod void TestConstructor() {
        Account_Mgmt__c testAMT = new Account_Mgmt__c();
        User testTM = new User(Username = 'test5@testt.com',
                            LastName = 'test5last',
                            Email = 'test5@testt.com',
                            Alias = 'testa5',
                            CommunityNickname = 'testnick5',
                            TimeZoneSidKey = 'Europe/Amsterdam',
                            EmailEncodingKey = 'UTF-8',
                            ProfileId ='00eF0000000GeTr',
                            FederationIdentifier = 'test4',
                            LanguageLocaleKey = 'en_US',
                            LocaleSidKey = 'nl_NL');
        insert testTM;
        RecordType customerType = [select Id from RecordType where Name = 'Customer Account Type'];
        Account testAcct = new Account(Name = 'Test Account', Account_Manager__c = testTM.Id, 
                                        Cust_Number_of_Contracts__c = 3,
                                        Cust_Type_of_Business__c = 'test', 
                                        Website = 'testweb',
                                        SF2SF_Primary_Work__c = 'test',
                                        SF2SF_Current_Projects__c = 'test',
                                        Total_Active_Assets__c = 3,
                                        Total_Net_Investment__c = 30000,
                                        phone = '88838271',
                                        Description = 'test',
                                        RecordTypeId = customerType.Id
                                        );
        insert testAcct;
        RecordType comp = [select Id from RecordType where Name = 'Competitor Account Type'];
        Account testComp = new Account(Name = 'test Competitor',
                                        RecordTypeId = comp.Id);
        insert testComp;
        insert new WS_Security__c (name = 'WPS', User_Name__c = 'testuser', Endpoint__c = 'endpoint');
        RecordType CAP = [select Id from RecordType where Name = 'CFSC Customer Account Plan'];
        testAMT.Account__c = testAcct.Id;
        testAMT.Annual_Profits__c = 100;
        testAMT.Annual_Sales__c = 100;
        testAMT.Competitor1__c = testComp.Id;
        testAMT.Competitor_1_Caller__c = 'test';
        testAMT.Customer_Issues__c = 'test';
        testAMT.Customer_Satisfaction__c = 'test';
        testAMT.Forecasted_Growth__c = 12;
        testAMT.Last_Financial_Statement__c = date.today();
        testAMT.Market_Share__c = 12;
        testAMT.New_Business_Volume__c = 1000;
        testAMT.Next_Update__c = date.today();
        testAMT.Partner1__c = 'test';
        testAMT.Partner_Contact_1__c = 'test';
        testAMT.Past_Accomplishments__c = 'test';
        testAMT.Pay_History__c = 'test';
        testAMT.Projects__c = 'test';
        testAMT.ROE__c = 12;
        testAMT.Strength1__c = 'test';
        testAMT.Weakness1__c = 'test';
        testAMT.Time_in_Business__c = 12;
        testAMT.Type_of_Business__c = 'test';
        testAMT.Open_Contracts__c = 'test';
        testAMT.Outstanding_Amount__c = 12;
        testAMT.RecordTypeId = CAP.Id;
        
        insert testAMT;
        Admin_Setting__c cs1 = new Admin_Setting__c();
        cs1.name = 'WPS URL';
        cs1.text_value__c ='http://foo.bar/';
        insert cs1;
        Admin_Setting__c cs2 = new Admin_Setting__c();
        cs2.name = 'Att URL';
        cs2.text_value__c ='http://foo.bar/';
        insert cs2;
        insert new SB_Ref_Table__c(Name = 'English', Country_Code__c = 'test', Object__c = 'AMT',
                                    Company_Code__c = 'testcode', Letter_Code__c = 'testcode', Letter_Description__c = 'test', Class__c = 'test');
        ApexPages.StandardController ctrl = new ApexPages.Standardcontroller (testAMT);
        PageReference ref = new PageReference ('/apex/AMT_GeneratePDF?amtId='
                                                        +testAMT.Id);
        Test.setCurrentPageReference(ref);
        AMT_PDF_Controller controller = new AMT_PDF_Controller(ctrl);
        Profile p = [SELECT Id FROM Profile WHERE Name='System Administrator']; 
        User u1 = new User(Alias = 'standt', Email='standarduser@testorg.com', 
                        EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US', 
                        LocaleSidKey='en_US', ProfileId = p.Id, FederationIdentifier = 'lalala', 
                        TimeZoneSidKey='America/Los_Angeles', UserName='tester@testorg.com');
        Test.setMock(WebServiceMock.class, new AMT_PDFServiceCallMock());
        System.runAs(u1){
            test.startTest();
            controller.selectedLanguage = 'English';
            PageReference result = controller.generatePDF();
            List<SelectOption> langList = controller.getLanguageList();
            Boolean containsData = controller.getContainsAttachments();
            Blob valueBlob = Blob.valueOf('Testing');
            String att = EncodingUtil.base64Encode(valueBlob);      
            controller.saveAttachment(att);
            List<AMT_PDF_Controller.AttachmentVO> attList = controller.getAttachmentList();
            PageReference r1 = controller.GoToAMT();
            Test.stopTest();
        }
    }
    
    public static testMethod void testAttachmentVO(){
        AMT_PDF_Controller.AttachmentVO attVO = new AMT_PDF_Controller.AttachmentVO ();
    }
    }