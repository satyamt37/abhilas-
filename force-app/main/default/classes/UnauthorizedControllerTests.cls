@isTest
private class UnauthorizedControllerTests {

    static testMethod void testNonPortalRedirect() {
        Test.startTest();
    	UnauthorizedController controller = new UnauthorizedController();
    	PageReference pageRef = Page.Unauthorized;
    	Test.setCurrentPage(pageRef);
    	PageReference pageResult = controller.errorRedirect();
        Test.stopTest();
        system.assertEquals('/apex/exception', pageResult.getUrl(), 'Non-portal');
    }
    
    static testMethod void testCustomerPortalRedirect() {
        Test.startTest();
    	UnauthorizedController controller = new UnauthorizedController();
    	PageReference pageRef = Page.Unauthorized;
    	Test.setCurrentPage(pageRef);
    	controller.siteName = 'CustomerPortal';
    	PageReference pageResult = controller.errorRedirect();
        Test.stopTest();
        system.assertEquals('/CP_Login?unauthorized=true', pageResult.getUrl(), 'Customer portal redirect');
    }
    
    static testMethod void testDealerPortalRedirect() {
        Test.startTest();
    	UnauthorizedController controller = new UnauthorizedController();
    	PageReference pageRef = Page.Unauthorized;
    	Test.setCurrentPage(pageRef);
    	controller.siteName = 'DealerPortal';
    	PageReference pageResult = controller.errorRedirect();
        Test.stopTest();
        system.assertEquals('/CP_LoginDealer?unauthorized=true', pageResult.getUrl(), 'Dealer portal redirect');
    }
}