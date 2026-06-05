/* THis is a controller class for LEX_SB_GenerateCreditLetter lighting component that will allow users to generate various 
types of Credit for a Credit application. The component is launced from the Credit APP page using the action button "New Credit Letter"*/
public with sharing class LEX_SB_GenerateCreditLetterController {

	@Auraenabled
	public static List<GC_Utility.PicklistOption> getLetterTypes(){
		List<GC_Utility.PicklistOption> letterTypes = new List<GC_Utility.PicklistOption>();
		Schema.DescribeFieldResult fieldResult = SB_Credit_Letter__c.Letter_Type__c.getDescribe();
		List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
		for(Schema.PicklistEntry p : ple)
		{
			letterTypes.add(new GC_Utility.PicklistOption(p.getValue(), p.getLabel()));
		}
		return letterTypes;
	}


	@Auraenabled
	public static GC_Utility.DetailedResponse generateCreditLetter(string selectedLetterType, string creditAppId)
	{
		GC_Utility.DetailedResponse response= new GC_Utility.DetailedResponse();
		try {			
			return saveLetter(selectedLetterType, creditAppId);
		}
		catch(Exception e)
		{
			response.message =  e.getMessage();
			response.isSUccess = false;
		}
		return response;
		
	}
	
	private static GC_Utility.DetailedResponse saveLetter(String selectedLetterType, string creditAppId)
	{
		GC_Utility.DetailedResponse saveResponse= new GC_Utility.DetailedResponse();
		saveResponse.isSUccess = true;

		Boolean result = true;
		SB_Credit_Letter__c creditLetter = new SB_Credit_Letter__c();
		creditLetter.Letter_Type__c = selectedLetterType;
		creditLetter.credit__c = creditAppId;

		salesforcerequestdocumentSfcreditreques.SFCreditRequest request = null;
		request = new SB_CreditLetterUtil().getXMLRequest(creditLetter);

		salesforcewebserviceSalesforcerequest.SalesForceRequest_SalesForceRequestHttpPort documentWS = new salesforcewebserviceSalesforcerequest.SalesForceRequest_SalesForceRequestHttpPort();   

        documentWS.endpoint_x = 'callout:GISDataPower_FPDMiddleware_SB_CreditLetter';
        documentWS.timeout_x = 60000;

		String response = documentWS.getCreditLetter(request);
		
		SB_Utility toolkit = new SB_Utility();
		String error = toolkit.getError(response);
		System.debug('Error ='+error);
		if(error == null) {
			
			String att = toolkit.getAttachment(response);
			saveAttachment(att, creditAppId, selectedLetterType);
		}
		else
		{
			saveResponse.message = 'Error Occured processing the request ['+error+']';
			saveResponse.isSUccess = false; 
		}
		return saveResponse;
    }
    
    public static void saveAttachment(String att, string creditAppId, string selectedLetterType)
	{
		
		Blob data = EncodingUtil.base64Decode(att);		
		SB_Credit_Letter__c letterObj = new SB_Credit_Letter__c();
		letterObj.Name = selectedLetterType;
		letterObj.Credit__c = creditAppId;
		letterObj.Letter_Type__c =  selectedLetterType;
		letterObj.Letter_Date__c = System.now();
		if(Schema.sObjectType.SB_Credit_Letter__c.isCreateable())
			insert letterObj;  

		Attachment attachment = new Attachment();
		attachment.Body = data;
		attachment.Name = selectedLetterType+'.pdf';
		attachment.ContentType = 'application/pdf';
		attachment.IsPrivate = false;
		attachment.ParentId = letterObj.Id;
		if(Schema.sObjectType.Attachment.isCreateable())
			insert attachment;
	}


	@Auraenabled
	public static List<CreditLetterVO> getLetterList(string creditAppId)
	{
		string attLink = Admin_Setting__c.getInstance('Att URL').text_value__c;
		List<CreditLetterVO> result = new List<CreditLetterVO>();
		
		List<SB_Credit_Letter__c> letterList = [select Id, toLabel(Letter_Type__c), Letter_Date__c, createddate,(select Id from Attachments)
						from SB_Credit_Letter__c 
						where SB_Credit_Letter__c.Credit__c =:creditAppId WITH SECURITY_ENFORCED 
						order by createddate desc] ; 
			        
		for(SB_Credit_Letter__c cl:letterList)
		{
			CreditLetterVO vo = new CreditLetterVO();
			vo.letter = cl;
			List<Attachment> attachments = cl.attachments;
			if(attachments != null && attachments.size() > 0)
			{
				vo.attId = attachments[0].id;
				vo.link = attLink+vo.attId;
			}
			result.add(vo);
		}
		return result;
	}

	public class CreditLetterVO implements GC_Aattributeable
	{
		@Auraenabled
		public SB_Credit_Letter__c letter {get; set;}
		@Auraenabled
		public String attId {get; set;}
		@Auraenabled
		public String link {get; set;}
	}
}