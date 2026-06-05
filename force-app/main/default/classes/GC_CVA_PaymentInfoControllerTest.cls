@IsTest
private class GC_CVA_PaymentInfoControllerTest {
    // Utility to create minimal data needed for SOQL in controller
    private static Asset__c createAssetGraph() {
        // Create Account (referenced by Asset__c.Account__c via Account__r.Name)
        Account acc = new Account(Name = 'Test Account');
        insert acc;

        // Create Contract (referenced by Asset__c.Contract_Number__c)
        // Adjust API names if your org differs.
        Contract_c__c con = new Contract_c__c(
            Name = 'C-000001',
            CVA_Status__c = 'Active',
            CVA_Dealer_Code__c = 'D001'
        );
        insert con;

        // Create Asset__c with fields used by the query
        Asset__c asset = new Asset__c(
            Name = 'Test Asset',
            Account__c = acc.Id,
            Contract_Number__c = con.Id,
            Equipment_Configuration__c = 'EC-01',
            Preventative_Maintenance__c = 'Monthly',
            Model__c = 'Model-X',
            SerialNumber__c = 'SN-12345'
        );
        insert asset;

        return asset;
    }

    @IsTest
    static void testGetPaymentHistory_success() {
        // Setup test data
        Asset__c asset = createAssetGraph();

        System.Test.startTest();
        GC_CVA_PaymentInfoController.AssetWrapper wrap = GC_CVA_PaymentInfoController.getPaymentHistory(asset.Id);
        System.Test.stopTest();

        System.assertEquals(10, wrap.paymentHistoryList.size(), 'Payment history size mismatch');
    }

    @IsTest
    static void testGetPayments_success() {
        Asset__c asset = createAssetGraph();

        System.Test.startTest();
        GC_CVA_PaymentInfoController.AssetWrapper wrap = GC_CVA_PaymentInfoController.getPayments(asset.Id);
        System.Test.stopTest();

        System.assertEquals(5, wrap.paymentList.size(), 'Payment list size mismatch');

        for (GC_CVA_PaymentInfoController.PaymentWrapper pw : wrap.paymentList) {
            System.assertEquals(2165.00, pw.paymentAmount, 'Payment amount mismatch');
            System.assertEquals(178.61, pw.taxAmount, 'Tax amount mismatch');
            System.assertEquals(2343.61, pw.totalDue, 'Total due mismatch');
            System.assertEquals(0.00, pw.appliedAmount, 'Applied amount mismatch');
            System.assertEquals(2343.61, pw.remainingAmount, 'Remaining amount mismatch');
            System.assertNotEquals(null, pw.dueDate, 'Due date should be set');
        }
    }
}