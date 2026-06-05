@isTest
private class GC_B2C_Resister_RedirectControllerTest {
    @isTest
    static void testRedirectAction() {
        PageReference pageRef = Page.GC_B2C_Register_Redirect;
        Test.setCurrentPage(pageRef);
        GC_B2C_Register_RedirectController controller = new GC_B2C_Register_RedirectController();

        Test.startTest();
        PageReference redirect = controller.redirectAction();
        System.debug(redirect);
        System.assertNotEquals(null, redirect, 'Redirect should not be null');

        Cookie cookie = new Cookie('buttonType', 'createaccount', null, null, false);
        ApexPages.currentPage().setCookies(new Cookie[]{cookie});
        redirect = controller.redirectAction();
        System.assertNotEquals(null, redirect, 'Redirect should not be null');
        Test.stopTest();
    }
}