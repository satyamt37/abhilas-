/**
 * Created by dvieser on 8/17/18.
 */

@IsTest
private class GC_InvoiceDeliveryOptionsControllerTest {

    @IsTest
    static void testGetAccounts() {
        GP_TestData.createCountrySettingsForChina();
        User testCustomer = GP_TestData.createTestPortalUser();

        System.runAs(testCustomer) {
            List<GC_InvoiceDeliveryOptionsController.accountWrapper> accounts = GC_InvoiceDeliveryOptionsController.getAccounts();
            System.assert(accounts.size() > 0);

            GC_InvoiceDeliveryOptionsController.DataWrapper wrapperResult = GC_InvoiceDeliveryOptionsController.getInit();
        }
    }

    @IsTest
    static void testInvoiceDeliveryOptions() {
        GP_TestData.createCountrySettingsForChina();
        User testCustomer = GP_TestData.createTestPortalUser();
        List<String> accountNumbers = new List<String>{'13245'};


        GP_TestData.createTestAccount('Customer_Account_Type');

        GC_Utility.DetailedResponse response;

        System.runAs(testCustomer) {
            String choice = 'email';
            String email = 'foo@bar.com';

            response = GC_InvoiceDeliveryOptionsController.saveInvoiceDeliveryOptions(accountNumbers, choice, email);

        }
        System.assertEquals(true, response.isSuccess);
    }
}