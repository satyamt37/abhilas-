/*
 * @description
 * Test Class: GC_OCA_CA_ESC_CalloutWrapperTest Created for GC_OCA_CA_ESC_CalloutWrapper Class 
 * Created by: Harshdeep
 * Created Date: 2023/04/03
 */

@isTest
global class GC_OCA_CA_ESC_CalloutWrapperTest
{
     public static testmethod void testIDCheckCallout()
     {
         Account acc =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
         Contact con =  GC_OCA_TestDataGenerator.createContact(acc);
         Opportunity opp = GC_OCA_TestDataGenerator.createOpportunity('the Opportunity',acc.Id);
         Online_Credit_Application__c ocaData = GC_OCA_TestDataGenerator.getOCARecord(); 
         Online_Credit_Application_Owner__c owner = GC_OCA_TestDataGenerator.createOwner(ocaData.Id, con.id,true);
         Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
         
         GP_Properties__c gp =new GP_Properties__c();
         gp.Name='GC_CA_Web_ESC_DPENV';
         gp.Long_Value__c='/SBX';
         gp.value__c='/SBX';
         insert gp;
         
         GP_Properties__c gp1 =new GP_Properties__c();
         gp1.Name='GC_CA_Web_ESC_URL';
         gp1.Long_Value__c='/CAESC';
         gp1.value__c='/CAESC';
         insert gp1;
         
           Test.startTest();
         String addEnv = GP_Properties__c.getInstance('GC_CA_Web_ESC_DPENV').long_value__c;
         GC_OCA_CA_ESC_CalloutWrapper.GC_OCA_CA_ESCCalloutbody(ocaData);
         GC_OCA_CA_ESC_CalloutWrapper.caESCCallout(ocaData);
         GC_OCA_CA_ESC_CalloutWrapper.GC_OCA_CA_ESCResponseWrapper TestData = new GC_OCA_CA_ESC_CalloutWrapper.GC_OCA_CA_ESCResponseWrapper();
         TestData.transactionId = 'OCA-000033600';
         TestData.Status = 'Approved';
         GC_OCA_CA_ESC_CalloutWrapper.parseResponse(json.serialize(TestData));
           Test.stopTest();
     }
    
     global class MockHttpResponseGenerator implements HttpCalloutMock {
          // Implement this interface method
        global HTTPResponse respond(HTTPRequest req) {
            Online_Credit_Application__c ocaData = GC_OCA_TestDataGenerator.getOCARecord(); 
            String str = GC_OCA_CA_ESC_CalloutWrapper.GC_OCA_CA_ESCCalloutbody(ocaData); 
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type','application/json');
            res.setBody(str);
            res.setStatusCode(200);
            return res;
        }
    }
}