@IsTest 
public with sharing class GC_CVA_pdfControllerTest {
	private static final String testString = 'JVBERi0xLjcKCjEgMCBvYmogICUgZW50cnkgcG9pbnQKPDwKICAvVHlwZSAvQ2F0YWxvZwog' +
	'IC9QYWdlcyAyIDAgUgo+PgplbmRvYmoKCjIgMCBvYmoKPDwKICAvVHlwZSAvUGFnZXMKICAv' +
	'TWVkaWFCb3ggWyAwIDAgMjAwIDIwMCBdCiAgL0NvdW50IDEKICAvS2lkcyBbIDMgMCBSIF0K' +
	'Pj4KZW5kb2JqCgozIDAgb2JqCjw8CiAgL1R5cGUgL1BhZ2UKICAvUGFyZW50IDIgMCBSCiAg' +
	'L1Jlc291cmNlcyA8PAogICAgL0ZvbnQgPDwKICAgICAgL0YxIDQgMCBSIAogICAgPj4KICA+' +
	'PgogIC9Db250ZW50cyA1IDAgUgo+PgplbmRvYmoKCjQgMCBvYmoKPDwKICAvVHlwZSAvRm9u' +
	'dAogIC9TdWJ0eXBlIC9UeXBlMQogIC9CYXNlRm9udCAvVGltZXMtUm9tYW4KPj4KZW5kb2Jq' +
	'Cgo1IDAgb2JqICAlIHBhZ2UgY29udGVudAo8PAogIC9MZW5ndGggNDQKPj4Kc3RyZWFtCkJU' +
	'CjcwIDUwIFRECi9GMSAxMiBUZgooSGVsbG8sIHdvcmxkISkgVGoKRVQKZW5kc3RyZWFtCmVu' +
	'ZG9iagoKeHJlZgowIDYKMDAwMDAwMDAwMCA2NTUzNSBmIAowMDAwMDAwMDEwIDAwMDAwIG4g' +
	'CjAwMDAwMDAwNzkgMDAwMDAgbiAKMDAwMDAwMDE3MyAwMDAwMCBuIAowMDAwMDAwMzAxIDAw' +
	'MDAwIG4gCjAwMDAwMDAzODAgMDAwMDAgbiAKdHJhaWxlcgo8PAogIC9TaXplIDYKICAvUm9v' +
	'dCAxIDAgUgo+PgpzdGFydHhyZWYKNDkyCiUlRU9G';

    @TestSetup
	static void makeData(){
		User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
        GP_Properties__c adminSetting = new GP_Properties__c(Name = 'Admin Profile ID', Value__c = UserInfo.getProfileId()); // Replace with the correct Admin ProfileId
        GP_Properties__c nabcSetting = new GP_Properties__c(Name = 'NABC Profile ID', Value__c = UserInfo.getProfileId()); // Replace with the correct NABC ProfileId
		List<GP_Properties__c> adminProps = new List<GP_Properties__c>{adminSetting, nabcSetting};
        insert adminProps;
		GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser.Id);
		System.runAs(testUser){
			GC_CVA_QuoteUtilityTest.makeTestCvaQuoteData();
			GC_CVA_QuoteModels.CVAOpportunity cvaQuote = GC_CVA_QuoteUtilityTest.buildTestCvaQuote(true);
			GC_CVA_QuoteUtility.saveCvaQuote(cvaQuote);
		}
	}
	
	@IsTest
	static void testQuoteLetterPdf(){
		Opportunity opp = [SELECT Id, CreatedById FROM Opportunity LIMIT 1];
		User testUser = new User(Id = opp.CreatedById);
		Id oppId = opp.Id;
		System.runAs(testUser){
			GC_CVA_pdfController ctrl = new GC_CVA_pdfController();
			PageReference ref = Page.GC_CVA_GeneratePdf;
			Test.setMock(WebServiceMock.class, new GC_CVA_pdfControllerMock());
			Test.startTest();
			Test.setCurrentPage(ref);
			ref.getParameters().putAll(
				new Map<String, String> {
					'id' => oppId,
					'type' => 'CVA_Quote_Letter'
				}
			);
			ctrl.generatePdf();
			ref.getParameters().putAll(
				new Map<String, String>{
					'id' => oppId,
					'type' => 'CVA_Contract_Letter'
				}
			);
			ctrl.generatePdf();
			test.stopTest();
			System.assertEquals(testString, ctrl.pdfBase64);
		}
	}

	public class GC_CVA_pdfControllerMock implements WebServiceMock{
		public void doInvoke(Object stub, Object request, Map<String, Object> response, String endpoint, String soapAction,
			String requestName, String responseNS, String responseName, String responseType)
		{
			 SFWSSFrequestOppletter.OpportunityLetterResponse respElement =
	
			   new SFWSSFrequestOppletter.OpportunityLetterResponse();
			String mockResponse = '<xml><documentResponse><pdfRequest>' + GC_CVA_pdfControllerTest.testString + '</pdfRequest</documentResponse>';
		   respElement.DocumentResponse = mockResponse;
			
		response.put('response_x', respElement);}}
}