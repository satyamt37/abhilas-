@isTest
private class GC_OCABannerControllerTest {

    @TestSetup
    static void makeData(){
        GC_TestUtil.createTestAccount('Commercial_Account_Type');
    }

    @IsTest
    public static void initialLoadTest(){
        Test.startTest();
        Boolean result = GC_OCABannerController.initialLoad();
        Test.stopTest();
        System.assert(!result);
    }
}