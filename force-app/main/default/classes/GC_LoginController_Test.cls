@isTest
public class GC_LoginController_Test {
 
    @IsTest
    static void testGetGatewayData() {
 
        Test.startTest();
        List<GC_LoginController.GatewayRecord> result = GC_LoginController.getGatewayData();
        Test.stopTest();

        System.assertNotEquals(null, result, 'Result should not be null');
        System.assert(result.size() > 0, 'There should be at least one GatewayRecord returned');

        GC_LoginController.GatewayRecord first = result[0];
        System.assertNotEquals(null, first.region, 'Region should not be null');
        System.assertNotEquals(null, first.country, 'Country should not be null');
    }
}