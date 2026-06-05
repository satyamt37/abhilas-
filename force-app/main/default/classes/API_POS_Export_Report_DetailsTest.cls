/*<!--
- @author  Clay Phillips
- @date    26 June 2025
- @group
-
- @description
- This is the test class used for API_POS_Export_Report_Details
- @log
- =======================================================================================
- Date            Developer                               Description
- =======================================================================================
- 26 June 2025     Clay Phillips                          Initial Creation
-->*/


@isTest
public with sharing class API_POS_Export_Report_DetailsTest {
    @testSetup
    static void setup() {
        GC_POS_Export_Report_DetailsTestFactory.createTestData();
    }

    @isTest
    static void testGetReportDetailsTSYS() {
        List<User> users = [SELECT Id, FirstName, LastName, ContactId, Portal_Country__c FROM User WHERE LastName = 'US_Dealer'];

        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Reports' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = users[0].Id;
        psa.PermissionSetId = ps.Id;
        insert psa;

        List<POS_Dealer_Locations__c> posAccessList = [SELECT Id,
                                                              Dealer_Association_Id__c, 
                                                              Merchant_ID__c
                                                            FROM POS_Dealer_Locations__c
                                                            WHERE Contact__c = :users[0].ContactId];
        String startDate = '2025-05-01';
        String endDate = '2025-06-15';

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
                // Call the method
                responseWrapperFromApexMethod = API_POS_Export_Report_Details.getReportDetails(users[0], posAccessList, startDate, endDate, true);
            }

            //Assertions
            Assert.isNotNull(responseWrapperFromApexMethod.responseBody, 'Response body should not be null');
            Assert.isNull(responseWrapperFromApexMethod.errorMessage, 'Error message should be null');
            Assert.areEqual('USD', responseWrapperFromApexMethod.currencyCode, 'Currency code is incorrect');
            Assert.areEqual(1.5, responseWrapperFromApexMethod.transactionFeePercentage, 'Transaction fee percantage is incorrect');
        Test.stopTest();
    }

    @isTest
    static void testGetReportDetailsFISV() {
        List<User> users = [SELECT Id, FirstName, LastName, ContactId, Portal_Country__c FROM User WHERE LastName = 'AU_Dealer'];

        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Reports' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = users[0].Id;
        psa.PermissionSetId = ps.Id;
        insert psa;

        List<POS_Dealer_Locations__c> posAccessList = [SELECT Id,
                                                              Dealer_Association_Id__c, 
                                                              Merchant_ID__c
                                                            FROM POS_Dealer_Locations__c
                                                            WHERE Contact__c = :users[0].ContactId];
        String startDate = '2025-05-01';
        String endDate = '2025-06-15';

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
                // Call the method
                responseWrapperFromApexMethod = API_POS_Export_Report_Details.getReportDetails(users[0], posAccessList, startDate, endDate, true);
            }

            //Assertions
            Assert.isNotNull(responseWrapperFromApexMethod.responseBody, 'Response body should not be null');
            Assert.isNull(responseWrapperFromApexMethod.errorMessage, 'Error message should be null');
            Assert.areEqual('AUD', responseWrapperFromApexMethod.currencyCode, 'Currency code is incorrect');
            Assert.areEqual(2.5, responseWrapperFromApexMethod.transactionFeePercentage, 'Transaction fee percantage is incorrect');
        Test.stopTest();
    }

    @isTest
    static void testCalloutFailure() {
        List<User> users = [SELECT Id, FirstName, LastName, ContactId, Portal_Country__c FROM User WHERE LastName = 'AU_Dealer'];

        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Reports' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = users[0].Id;
        psa.PermissionSetId = ps.Id;
        insert psa;

        List<POS_Dealer_Locations__c> posAccessList = [SELECT Id,
                                                              Dealer_Association_Id__c, 
                                                              Merchant_ID__c
                                                            FROM POS_Dealer_Locations__c
                                                            WHERE Contact__c = :users[0].ContactId];
        String startDate = '2025-05-01';
        String endDate = '2025-06-15';

        QueueHttpMock mockResponse = new QueueHttpMock();
        HttpResponse response = new HttpResponse();
        response.setBody('forceExceptionABC123');
        mockResponse.addResponse(response);
        Test.setMock(HttpCalloutMock.class, mockResponse);
        
        API_POS_Export_Report_Details.ReportDetailsWrapper responseWrapperFromApexMethod;
        Test.startTest();
            System.runAs(users[0]){
                // Call the method
                responseWrapperFromApexMethod = API_POS_Export_Report_Details.getReportDetails(users[0], posAccessList, startDate, endDate, true);
            }

            //Assertions
            Assert.isNull(responseWrapperFromApexMethod.responseBody, 'Response body should be null');
            Assert.areEqual('Generic error', responseWrapperFromApexMethod.errorMessage, 'Error message is incorrect');
        Test.stopTest();
    }

    @isTest
    static void testNoCountryConfigSetting() {
        List<User> users = [SELECT Id, FirstName, LastName, ContactId, Portal_Country__c FROM User WHERE LastName = 'error'];

        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Reports' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = users[0].Id;
        psa.PermissionSetId = ps.Id;
        insert psa;

        List<POS_Dealer_Locations__c> posAccessList = [SELECT Id,
                                                              Dealer_Association_Id__c, 
                                                              Merchant_ID__c
                                                            FROM POS_Dealer_Locations__c
                                                            WHERE Contact__c = :users[0].ContactId];
        String startDate = '2025-05-01';
        String endDate = '2025-06-15';
        
        API_POS_Export_Report_Details.ReportDetailsWrapper responseWrapperFromApexMethod;
        Test.startTest();
            System.runAs(users[0]){
                // Call the method
                responseWrapperFromApexMethod = API_POS_Export_Report_Details.getReportDetails(users[0], posAccessList, startDate, endDate, true);
            }

            //Assertions
            Assert.isNull(responseWrapperFromApexMethod.responseBody, 'Response body should be null');
            Assert.areEqual('Generic error', responseWrapperFromApexMethod.errorMessage, 'Error message is incorrect');
        Test.stopTest();
    }
}