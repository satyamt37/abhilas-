@isTest
private class GC_CA_TaxInformationControllerTest {
    @TestSetup
	static void makeData(){
        CP_TestData.createHeaderBanners();
    }

    @isTest
    static void testGeneratePDF() {
        GC_CA_TaxInformationController ctrl = new GC_CA_TaxInformationController();
        PageReference ref = Page.GC_CA_TaxInformation;
        Test.setCurrentPage(ref);
        String docId = [Select Id FROM Document LIMIT 1].Id;
        ref.getParameters().putAll(
				new Map<String, String> {
					'id' => docId
				}
			);
        Test.startTest();
        ctrl.generatePdf();
        Test.stopTest();
        System.assertNotEquals(null, ctrl.pdfBase64);
    }
}