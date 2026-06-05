@isTest
private class GC_MCF_RegisterLinkControllerTest {
	
	@isTest 
	static void testConstructorWithNoCustomSetting() {
		GC_MCF_RegisterLinkController controller = new GC_MCF_RegisterLinkController();
		System.assert(controller.selefRegisterUrl != null);
	}
}