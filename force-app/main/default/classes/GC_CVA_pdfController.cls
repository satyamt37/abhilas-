public with sharing class GC_CVA_pdfController {
    
    public String pdfBase64 { get; private set; }

	// constructor
    public void generatePdf() {
		String id = System.currentPageReference().getParameters().get('id'); // set the id
		String type = System.currentPageReference().getParameters().get('type'); // set the type
		String result = '';
		if(id!=null ){
			String quoteLetterName = GC_CVA_Utilities.getSetting('Setting', type, null);
			/*if (type=='quoteLetter'){
				quoteLetterName = GC_CVA_Utilities.getSetting('Setting', 'CVA_Quote_Letter', null);
			}else if (type=='contractLetter'){
				quoteLetterName = GC_CVA_Utilities.getSetting('Setting', 'CVA_Contract_Letter', null);
			}*/
			Id oppId = [SELECT Id FROM Opportunity WHERE Id = :id].Id;
			/* SB_Ref_Table__c ref1 = [
				SELECT Id, Name, Class__c, Letter_Code__c, Country_Code__c, Company_Code__c,
						Letter_Description__c, Manual_Fields__c
				FROM SB_Ref_Table__c WHERE Name = :quoteLetterName LIMIT 1
			]; */
			Letter_Reference_Table__mdt ref1 = [
				SELECT Id, MasterLabel, DeveloperName, Class__c, Letter_Code__c, Country_Code__c, Company_Code__c,
						Letter_Description__c, Manual_Fields__c
				FROM Letter_Reference_Table__mdt WHERE MasterLabel = :quoteLetterName LIMIT 1
			];
			List<QuoteLineItem> QItemswraper = new List<QuoteLineItem>();
			try{
				GC_Utility.DetailedResponse response = GenerateOppController.generateOpportunityLetter( quoteLetterName, oppId, null, QItemswraper, ref1);result = response.message;
			} catch(Exception e){
				System.debug(e);
			}
			if(result !=''){
				ContentDocument cd = [SELECT Id, LatestPublishedVersion.VersionData FROM ContentDocument WHERE Id = :result];
				pdfBase64 = EncodingUtil.base64Encode(cd.LatestPublishedVersion.VersionData);
				EventBus.publish (new GC_CVA_CalloutResult__e(Status__c = 'Success', Type__c = type, Record_Id__c = id, Message__c = result));
			}
		}
	}
}