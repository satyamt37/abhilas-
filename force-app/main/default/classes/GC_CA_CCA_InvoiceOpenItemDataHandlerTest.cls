/**
 *  Created By      :   Clay Phillips
 *  Created Date    :   02-18-2026
 *  @description    :   This is the test class for GC_CA_CCA_InvoiceOpenItemDataHandler
 ******************************************************************************
 * Date             Developer                               Description       
 ******************************************************************************
 * FEB 18 2026      CAT FI Perficient (Clay Phillips)       Initial Creation
**/

@IsTest
public with sharing class GC_CA_CCA_InvoiceOpenItemDataHandlerTest {
    @TestSetup
    static void setup() {
        Account mexicoUserAccount = GC_TestUtil.createUserAccount('mxnUserAccount', '54545');
        Contact mxCustomerContact = GC_TestUtil.createUserContact('Customer', 'Mexico', mexicoUserAccount.Id, 'mexico_customer_test@cat.com.invalid');
        User mexicoCustomerUser = GC_TestUtil.createCustomerUser(mxCustomerContact, 'es_MX', 'MX');
        Account mxCardAccount = GC_TestUtil.createCardAccount('customerAccountMX', '12345', 'Commercial_Account_Type', 'MX', '12345', mexicoCustomerUser.Id);
        TA_Country__c countryMX = GC_TestUtil.createTestCountry('Mexico', 'MX', 'MXN');

        List<Invoice_Bill_Charges_Detail__c> invoices = new List<Invoice_Bill_Charges_Detail__c>();
        Invoice_Bill_Charges_Detail__c invoiceOne = new Invoice_Bill_Charges_Detail__c();
        invoiceOne.Account__c = mxCardAccount.Id;
        invoiceOne.Dealer_Inv_Number_TSYS__c = '11111';
        invoiceOne.Open_Amount_TSYS__c = 5.52;
        invoiceOne.Invoice_Date_TSYS__c = System.today();
        invoices.add(invoiceOne);

        Invoice_Bill_Charges_Detail__c invoiceTwo = new Invoice_Bill_Charges_Detail__c();
        invoiceTwo.Account__c = mxCardAccount.Id;
        invoiceTwo.CFCA_Invoice_Number_TSYS__c = '22222';
        invoiceTwo.Open_Amount_TSYS__c = 7.65;
        invoiceTwo.Invoice_Date_TSYS__c = System.today().addDays(1);
        invoices.add(invoiceTwo);
        insert invoices;
    }

    @IsTest
    static void testGetOpenInvoicesSuccess(){
        User usr = [SELECT Id FROM User WHERE Email = 'mexico_customer_test@cat.com.invalid' WITH USER_MODE LIMIT 1];
        
        Test.startTest();
            System.runAs(usr){
                Account accountOne = [SELECT Id FROM Account WHERE Name = 'customerAccountMX' WITH USER_MODE LIMIT 1];
                GC_MCF_API_Utility.UserContext userContext = new GC_MCF_API_Utility.UserContext();
                userContext.accountId = accountOne.Id;
                GC_MCF_API_Utility.ApiResponse apiResponse = GC_CA_CCA_InvoiceOpenItemDataHandler.handle(new RestRequest(), userContext);
                Assert.isTrue(apiResponse.body.contains('22222'), 'Missing invoice number in response');
            }
        Test.stopTest();
    }

    @IsTest
    static void testGetOpenInvoicesFailure(){
        //Deleting the open invoices so we get an error
        List<Invoice_Bill_Charges_Detail__c> invoices = [SELECT Id FROM Invoice_Bill_Charges_Detail__c WITH USER_MODE];
        delete invoices;

        User usr = [SELECT Id FROM User WHERE Email = 'mexico_customer_test@cat.com.invalid' WITH USER_MODE LIMIT 1];
        
        Test.startTest();
            System.runAs(usr){
                Account accountOne = [SELECT Id FROM Account WHERE Name = 'customerAccountMX' WITH USER_MODE LIMIT 1];
                GC_MCF_API_Utility.UserContext userContext = new GC_MCF_API_Utility.UserContext();
                userContext.accountId = accountOne.Id;
                GC_MCF_API_Utility.ApiResponse apiResponse = GC_CA_CCA_InvoiceOpenItemDataHandler.handle(new RestRequest(), userContext);
                Assert.isTrue(apiResponse.body.contains('400'), 'Missing error status code in response');
            }
        Test.stopTest();
    }
}