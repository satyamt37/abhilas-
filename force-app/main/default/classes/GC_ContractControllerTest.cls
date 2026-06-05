/**
 * Created by dvieser on 10/2/18.
 */

@IsTest
private class GC_ContractControllerTest {
    @IsTest
    static void testContractController() {
        GC_ContractController contractController = new GC_ContractController();
        System.assertNotEquals(null, contractController);
    }
}