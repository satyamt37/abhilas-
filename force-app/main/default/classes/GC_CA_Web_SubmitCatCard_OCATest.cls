@isTest
global class GC_CA_Web_SubmitCatCard_OCATest {
    @testSetup
    static void setupTestData(){
    }

    static testMethod void Test_populateStaticValues() {

        Test.startTest();

        // Arrange
		Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Contact con =  GC_OCA_TestDataGenerator.createContact(acc);
        List<Online_Credit_Application_Owner__c> owners = new List<Online_Credit_Application_Owner__c>();
        owners.add(GC_OCA_TestDataGenerator.createOwner(oca.Id, con.id, true));
        owners.add(GC_OCA_TestDataGenerator.createOwner(oca.Id, con.id));
        oca = GC_OnlineCreditAppController.getOCAById(oca.Id);  
        
        oca.OCA_Locale__c = 'fr_CA';
        oca.Are_you_oca_owner__c = false;
        oca.Account__r.Cust_Business_Start_Date__c = '2018-02-14';
        oca.recordtypeId = GC_CA_DomainLayer.getSobjectsRecordtypeId(GC_OnlineCreditAppController.OCA_OBJECT_NAME,GC_OnlineCreditAppController.OCA_OBJECT_RECORDTYPE_CATCARD);
        update oca;
        update oca.Account__r;
        
        String relationshipFields = 'Select Online_Credit_Application__r.Business_Type__c, Online_Credit_Application__r.Account__r.Billing_Country_OCA__c,'+//Online_Credit_Application__r.Account__r.Contact_Phone_3__c,'+
                                    ' Contact__r.FirstName, Contact__r.LastName, Contact__r.Name, contact__r.Second_Last_Name__c, contact__r.Middle_Name__c, Contact__r.MailingStreet,'+
                                    ' Contact__r.MailingCity, Contact__r.MailingState, Contact__r.MailingPostalCode, Contact__r.MailingCountry, Contact__r.email, Contact__r.Phone, Contact__r.MobilePhone, '+
                                    ' Contact__r.Years_As_Owner__c, Contact__r.fax,(select id, createddate from signed_agreements__r),';    
        GC_CA_DomainLayer.QueryEditor ownerQueryResult = new GC_CA_DomainLayer.QueryEditor('Online_Credit_Application_Owner__c', ' WHERE Online_Credit_Application__c = \''+oca.Id+'\' order by Is_Primary__c DESC',relationshipFields,true);
        owners = (List <Online_Credit_Application_Owner__c> ) ownerQueryResult.ResultSet;

        GC_CA_OCA_TYSERequestConstructor theGC_CA_OCA_TYSERequestConstructor = new GC_CA_OCA_TYSERequestConstructor(oca,owners);
        GC_CA_Web_SC_OCA_ReqWrapper req = theGC_CA_OCA_TYSERequestConstructor.constructRequestForCatCardOCASubmission();  

        GC_CA_Web_SC_OCA_ReqWrapper res =  GC_CA_Web_SubmitCatCard_OCA.populateStaticValues(req,'US');

        Test.stopTest();     
        System.assertNotEquals(res, null);
    }    

    static testMethod void Test_populateStaticValues_EmptyCustomer() {

        Test.startTest();

        // Arrange
		Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Contact con =  GC_OCA_TestDataGenerator.createContact(acc);
        List<Online_Credit_Application_Owner__c> owners = new List<Online_Credit_Application_Owner__c>();
        owners.add(GC_OCA_TestDataGenerator.createOwner(oca.Id, con.id, true));
        owners.add(GC_OCA_TestDataGenerator.createOwner(oca.Id, con.id));
        oca = GC_OnlineCreditAppController.getOCAById(oca.Id);  
        
        oca.OCA_Locale__c = 'fr_CA';
        oca.Are_you_oca_owner__c = false;
        oca.Account__r.Cust_Business_Start_Date__c = '2018-02-14';
        oca.recordtypeId = GC_CA_DomainLayer.getSobjectsRecordtypeId(GC_OnlineCreditAppController.OCA_OBJECT_NAME,GC_OnlineCreditAppController.OCA_OBJECT_RECORDTYPE_CATCARD);
        update oca;
        update oca.Account__r;
        
        String relationshipFields = 'Select Online_Credit_Application__r.Business_Type__c, Online_Credit_Application__r.Account__r.Billing_Country_OCA__c,'+//Online_Credit_Application__r.Account__r.Contact_Phone_3__c,'+
                                    ' Contact__r.FirstName, Contact__r.LastName, Contact__r.Name, contact__r.Second_Last_Name__c, contact__r.Middle_Name__c, Contact__r.MailingStreet,'+
                                    ' Contact__r.MailingCity, Contact__r.MailingState, Contact__r.MailingPostalCode, Contact__r.MailingCountry, Contact__r.email, Contact__r.Phone, Contact__r.MobilePhone, '+
                                    ' Contact__r.Years_As_Owner__c, Contact__r.fax,(select id, createddate from signed_agreements__r),';    
        GC_CA_DomainLayer.QueryEditor ownerQueryResult = new GC_CA_DomainLayer.QueryEditor('Online_Credit_Application_Owner__c', ' WHERE Online_Credit_Application__c = \''+oca.Id+'\' order by Is_Primary__c DESC',relationshipFields,true);
        owners = (List <Online_Credit_Application_Owner__c> ) ownerQueryResult.ResultSet;

        GC_CA_OCA_TYSERequestConstructor theGC_CA_OCA_TYSERequestConstructor = new GC_CA_OCA_TYSERequestConstructor(oca,owners);
        GC_CA_Web_SC_OCA_ReqWrapper req = theGC_CA_OCA_TYSERequestConstructor.constructRequestForCatCardOCASubmission();  

        req.customerInformation.clear();
        GC_CA_Web_SC_OCA_ReqWrapper res =  GC_CA_Web_SubmitCatCard_OCA.populateStaticValues(req,'US');

        Test.stopTest();     
        System.assertNotEquals(res, null);
    }    

    static testMethod void Test_submitCatCardOCA() {
        GP_Properties__c pro = new GP_Properties__c(Name='GC_CA_Web_SubmitCatCard_DPENV',long_value__c='123');
        GP_Properties__c pro2 = new GP_Properties__c(Name='GC_CA_Web_SubmitCatCard_URL',long_value__c='123');
        insert new GP_Properties__c[]{pro,pro2};

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        // Arrange
		Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        Contact con =  GC_OCA_TestDataGenerator.createContact(acc);
        List<Online_Credit_Application_Owner__c> owners = new List<Online_Credit_Application_Owner__c>();
        owners.add(GC_OCA_TestDataGenerator.createOwner(oca.Id, con.id, true));
        owners.add(GC_OCA_TestDataGenerator.createOwner(oca.Id, con.id));
        oca = GC_OnlineCreditAppController.getOCAById(oca.Id);  
        
        String relationshipFields = 'Select Online_Credit_Application__r.Business_Type__c, Online_Credit_Application__r.Account__r.Billing_Country_OCA__c,'+//Online_Credit_Application__r.Account__r.Contact_Phone_3__c,'+
                                    ' Contact__r.FirstName, Contact__r.LastName, Contact__r.Name, contact__r.Second_Last_Name__c, contact__r.Middle_Name__c, Contact__r.MailingStreet,'+
                                    ' Contact__r.MailingCity, Contact__r.MailingState, Contact__r.MailingPostalCode, Contact__r.MailingCountry, Contact__r.email, Contact__r.Phone, Contact__r.MobilePhone, '+
                                    ' Contact__r.Years_As_Owner__c, Contact__r.fax,(select id, createddate from signed_agreements__r),';    
        GC_CA_DomainLayer.QueryEditor ownerQueryResult = new GC_CA_DomainLayer.QueryEditor('Online_Credit_Application_Owner__c', ' WHERE Online_Credit_Application__c = \''+oca.Id+'\' order by Is_Primary__c DESC',relationshipFields,true);
        owners = (List <Online_Credit_Application_Owner__c> ) ownerQueryResult.ResultSet;
        
        oca.OCA_Locale__c = 'fr_CA';
        oca.Are_you_oca_owner__c = false;
        oca.Account__r.Cust_Business_Start_Date__c = '2018-02-14';
        oca.recordtypeId = GC_CA_DomainLayer.getSobjectsRecordtypeId(GC_OnlineCreditAppController.OCA_OBJECT_NAME,GC_OnlineCreditAppController.OCA_OBJECT_RECORDTYPE_CATCARD);
        update oca;
        update oca.Account__r;

        GC_CA_OCA_TYSERequestConstructor theGC_CA_OCA_TYSERequestConstructor = new GC_CA_OCA_TYSERequestConstructor(oca,owners);
        GC_CA_Web_SC_OCA_ReqWrapper req = theGC_CA_OCA_TYSERequestConstructor.constructRequestForCatCardOCASubmission();  

         GC_CA_Web_SubmitCatCard_OCA.WebResponse theWebResponse = GC_CA_Web_SubmitCatCard_OCA.submitCatCardOCA(req,'US');      

        Test.stopTest();     
        System.assertNotEquals(theWebResponse, null);
    }    

    global class MockHttpResponseGenerator implements HttpCalloutMock {
        // Implement this interface method
      global HTTPResponse respond(HTTPRequest req) {
          String sampleResponseBody = '' ; // generate the body here
          HttpResponse res = new HttpResponse();
          res.setHeader('Content-Type', 'application/json');
          res.setBody('{"example":' + '"' + sampleResponseBody + '"}');
          res.setStatusCode(200);
          return res;
      }
  }

 
}