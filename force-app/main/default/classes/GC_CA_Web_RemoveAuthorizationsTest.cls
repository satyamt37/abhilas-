/*******************************************************************************
 *  Created By      :   Rajesh Meda
 *  Created Date    :   2024-04-01
 *  Description     :   This is a test class for the Apex class GC_CA_Web_RemoveAuthorizations.
                        It contains a set of test methods that validate the expected behavior of the class.
 *
 *  Created By      :   Rajesh Meda
 *  Created Date    :   2024-04-01
 *  Description     :   Initial Implementaion.
 *******************************************************************************/
@isTest
public with sharing class GC_CA_Web_RemoveAuthorizationsTest {
    
    @TestSetup
    static void makeData(){
        List<GP_Properties__c> gpProperties = new List<GP_Properties__c>();
        gpProperties.add(new GP_Properties__c(Name = 'GC_CA_Web_TSYS_DPENV', Long_Value__c = '/'));
        gpProperties.add(new GP_Properties__c(Name = 'GC_CA_Web_RemoveAuthsByCardURL', Long_Value__c = 'removeauthorizationbycardnumber'));
        insert gpProperties;
    }
    
    static GC_CA_Web_TSYS_GenerateJSON.WebRequest buildRequest() {
        GC_CA_Web_TSYS_GenerateJSON.WebRequest request = new GC_CA_Web_TSYS_GenerateJSON.WebRequest();
        request.virtualCardReversal = false;
        request.typev = API_POS_Constants.PURCHASE_REVERSAL;

        request.cardNumber = '1234567890123456';

        GC_CA_Web_TSYS_GenerateJSON.Amount amount = new GC_CA_Web_TSYS_GenerateJSON.Amount();
        amount.value = '100.00';
        amount.currencyv = 'MXN';
        request.amount = amount;
        request.authorizationId = '1234567890';
        return request;
    }
    @isTest 
    static void testRemoveAuthorizations_Success() {
        Test.startTest();
        String responseBody = '{"identifiers":{"cardLast4":"7890"}}';
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(responseBody, 200));
        
        GC_CA_Web_TSYS_GenerateJSON.WebRequest request = buildRequest();
        GC_CA_Web_TSYS_GenerateJSON.WebResponse response = GC_CA_Web_RemoveAuthorizations.RemoveAuthorizationsByCard(request);
        Test.stopTest();
        // Assert
        System.assertEquals('7890', response.identifiers.cardLast4);
    }

    @isTest
    static void testRemoveAuthorizations_Error() {
        Test.startTest();
        String responseBody = '{"detail":"Invalid cardNumber","title":"Validation Error","errors":[{"message":"Invalid cardNumber provided"}],"status":"422"}';
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(responseBody, 404));
        
        GC_CA_Web_TSYS_GenerateJSON.WebRequest request = buildRequest();
        GC_CA_Web_TSYS_GenerateJSON.WebResponse response = GC_CA_Web_RemoveAuthorizations.RemoveAuthorizationsByCard(request);
        Test.stopTest();
        // Assert
        System.assertEquals(422, response.status);
        System.assertEquals('Invalid cardNumber', response.detail);
        System.assertEquals('Validation Error', response.title);
        System.assertEquals('Invalid cardNumber provided', response.errors[0].message);
    }
}