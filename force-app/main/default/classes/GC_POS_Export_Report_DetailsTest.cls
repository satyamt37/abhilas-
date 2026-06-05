/*<!--
- @author  Clay Phillips
- @date    03 OCT 2024 
- @group
-
- @description
- This is the test class used for grabbing the POS report details
- @log
- =======================================================================================
- Date            Developer                               Description
- =======================================================================================
- 03 OCT 2024     Clay Phillips                          Initial Creation
- 26 JUNE 2025   CAT FI (Clay Phillips)                  Moved test data creation into a test factory class and removed callout failure methods since they're now handled in the API test class (API_POS_Export_Report_DetailsTest)
-->*/

@isTest
public with sharing class GC_POS_Export_Report_DetailsTest {  
    @testSetup
    static void setup() {
        GC_POS_Export_Report_DetailsTestFactory.createTestData();
    }

    @isTest
    static void testGetReportDetails() {
        List<User> users = [SELECT Id, FirstName, LastName, ContactId, Portal_Country__c FROM User WHERE LastName = 'US_Dealer'];

        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Reports' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = users[0].Id;
        psa.PermissionSetId = ps.Id;
        insert psa;

        API_POS_Export_Report_Details.ReportDetailsWrapper mockResponseWrapper = new API_POS_Export_Report_Details.ReportDetailsWrapper();
        //The other values on the response body don't need to be set because they don't come from the callout
        mockResponseWrapper.responseBody = 'some response body'; //We don't need to set a real response body here since we aren't performing any logic on it in the apex class

        String responseString = JSON.serialize(mockResponseWrapper);
        QueueHttpMock mockResponse = new QueueHttpMock();
        HttpResponse response = new HttpResponse();
        response.setStatus('200');
        response.setStatusCode(200);
        response.setBody(responseString);

        mockResponse.addResponse(response);
        Test.setMock(HttpCalloutMock.class, mockResponse);
        
        API_POS_Export_Report_Details.ReportDetailsWrapper responseWrapperFromApexMethod;
        Test.startTest();
            System.runAs(users[0]){
                responseWrapperFromApexMethod = GC_POS_Export_Report_Details.getReportDetails('2024-08-01', '2024-09-30', false);
            }
        
            //Assertions
           /* Assert.isNotNull(responseWrapperFromApexMethod.responseBody, 'Response body should not be null');
            Assert.isNull(responseWrapperFromApexMethod.errorMessage, 'Error message should be null');
            Assert.areEqual('USD', responseWrapperFromApexMethod.currencyCode, 'Currency code is incorrect');
            Assert.areEqual(1.5, responseWrapperFromApexMethod.transactionFeePercentage, 'Transaction fee percantage is incorrect');*/
        Test.stopTest();
    }

    @isTest
    static void testNoPOSAccessRecords() {
        List<User> users = [SELECT Id, FirstName, LastName, ContactId, Portal_Country__c FROM User WHERE LastName = 'US_Dealer'];

        List<POS_Dealer_Locations__c> dealerLocations = [SELECT Id, Dealer_Association_Id__c, Merchant_ID__c FROM POS_Dealer_Locations__c];
        delete dealerLocations;

        API_POS_Export_Report_Details.ReportDetailsWrapper responseWrapperFromApexMethod;
        Test.startTest();
            System.runAs(users[0]){
                responseWrapperFromApexMethod = GC_POS_Export_Report_Details.getReportDetails('2024-08-01', '2024-09-30', false);
            }

            //Assertions
            Assert.isNull(responseWrapperFromApexMethod.responseBody, 'Response body should be null');
            Assert.areEqual('Generic error', responseWrapperFromApexMethod.errorMessage, 'Error message is incorrect');
        Test.stopTest();
    }

    @isTest
    static void testAuraException() {
        List<User> users = [SELECT Id, FirstName, LastName, ContactId, Portal_Country__c FROM User WHERE LastName = 'US_Dealer'];

        API_POS_Export_Report_Details.ReportDetailsWrapper responseWrapperFromApexMethod;
        Test.startTest();
            System.runAs(users[0]){
                responseWrapperFromApexMethod = GC_POS_Export_Report_Details.getReportDetails(null, '2024-09-30', false);
            }

            //Assertions
            Assert.isNull(responseWrapperFromApexMethod.responseBody, 'Response body should be null');
            Assert.areEqual('Generic error', responseWrapperFromApexMethod.errorMessage, 'Error message is incorrect');
        Test.stopTest();
    }
}