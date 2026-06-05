@isTest
private class GC_DebugUtilitiesControllerTest {
    @isTest
    static void testUpdateConsoleLogStatus() {
        Test.startTest();
        GC_DebugUtilitiesController.updateConsoleLogStatus(true);
        Boolean status = GC_DebugUtilitiesController.getConsoleLogStatus();
        Test.stopTest();
        System.assertEquals(false, status, 'Status should be false');
    }
}