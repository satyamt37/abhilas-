public with sharing class SB_CreditLetterController {
	private SB_Credit_Letter__c creditLetter = null;
	private List<SB_Credit_Letter__c> letterList = new List<SB_Credit_Letter__c>();
	private SB_CreditLetterUtil util = new SB_CreditLetterUtil();
	private SB_Utility toolkit = new SB_Utility();
	public String selectedLetterType {get;set;}
	public String gotoasset{get;set;}
	public String userTimeZone{get;set;}
	public DateTime createdDate{get;set;}
	public String attLink {get; set;}
	
	public SB_CreditLetterController(ApexPages.StandardController controller)
	{
		creditLetter = (SB_Credit_Letter__c) controller.getRecord();
		attLink = Admin_Setting__c.getInstance('Att URL').text_value__c;
	}
	
	public boolean getDisplayDetail()
	{
		return creditLetter.Letter_Type__c != null;   
	}
	
	public PageReference generateLetter()
	{
		PageReference result = ApexPages.currentPage();
		try {
			creditLetter.Letter_Type__c = selectedLetterType;
			system.debug('Letter Type in generateLetter()-Entered try: '+creditLetter.Letter_Type__c);
			if(creditLetter.Letter_Type__c == 'None')
			{
				system.debug('The selected letter is '+creditLetter.Letter_Type__c);
				this.addMessage(ApexPages.Severity.ERROR, Label.Invalid_Letter_Type);
				return result;
			}      
			system.debug('Letter Type in generateLetter()-Before saveResult: '+creditLetter.Letter_Type__c);
			Boolean saveResult = saveLetter();
			if(saveResult) {
				result.setRedirect(true);               
			}
		}
		catch(Exception e)
		{
			this.addMessage(ApexPages.Severity.ERROR, e.getMessage());
		}
		return result;
	}
	
	private Boolean saveLetter()
	{
		Boolean result = true;
		creditLetter.Letter_Type__c = selectedLetterType;
		salesforcerequestdocumentSfcreditreques.SFCreditRequest request = null;
		request = util.getXMLRequest(creditLetter);
		System.debug('request is ' + request);
		//JTM Changed 09/07/16: Removed WS Security
		//WS_Security__c ws = [SELECT User_Name__c,Password__c, EndPoint__c from WS_Security__c where Name ='WPS' LIMIT 1];
        //System.debug('WS Security is ' + ws.User_Name__c);
		salesforcewebserviceSalesforcerequest.SalesForceRequest_SalesForceRequestHttpPort documentWS = new salesforcewebserviceSalesforcerequest.SalesForceRequest_SalesForceRequestHttpPort();   
		//JTM Changed 09/07/16: Endpoint Modified for Named Credentials
		//documentWS.endpoint_x = Admin_Setting__c.getInstance('WPS URL').text_value__c + '/SalesForceWebServiceWeb/sca/SalesForceRequest';    
		//documentWS.endpoint_x = 'callout:GISDataPower_FPDMiddleware_SB/SalesForceWebServiceWeb/sca/SalesForceRequest';
		//JTM Change 05/01/17: IIB Project
        documentWS.endpoint_x = 'callout:GISDataPower_FPDMiddleware_SB_CreditLetter';
        documentWS.timeout_x = 60000;
		//system.debug('response should be: ' + documentWS.getCaseLetter(request));
		//JTM Changed 09/07/16: Removed WS Security Variables
		//String response = documentWS.getCreditLetter(request, ws.User_Name__c, ws.Password__c);
		String response = documentWS.getCreditLetter(request);
		
		String error = toolkit.getError(response);
		System.debug('Error ='+error);
		if(error == null) {
			
		String att = toolkit.getAttachment(response);
			System.debug('Start of Attachment...........');
			//System.debug(att);
			System.debug('End of Attachment...........');
			saveAttachment(att);
		}
		else
		{
			this.addMessage(ApexPages.Severity.ERROR, 'Error Occured processing the request ['+error+']');
			result = false; 
		}
		return result;
    }
    
    public void saveAttachment(String att)
	{
		system.debug ('the respond string length is: ' + att.length());
		Blob data = EncodingUtil.base64Decode(att);
		system.debug ('the respond blob size is: ' + data.size());
		SB_Credit_Letter__c letterObj = new SB_Credit_Letter__c();
		letterObj.Name = creditLetter.Letter_Type__c;
		letterObj.Credit__c = creditLetter.Credit__c;
		letterObj.Letter_Type__c =  creditLetter.Letter_Type__c;
		letterObj.Letter_Date__c = System.now();
        if(Schema.sObjectType.SB_Credit_Letter__c.isCreateable())
			insert letterObj;       
		Attachment attachment = new Attachment();
		attachment.Body = data;
		attachment.Name = creditLetter.Letter_Type__c+'.pdf';
		attachment.ContentType = 'application/pdf';
		attachment.IsPrivate = false;
		attachment.ParentId = letterObj.Id;
        if(Schema.sObjectType.Attachment.isCreateable())
			insert attachment;
	}
	
	private void addMessage(ApexPages.Severity severity,String message)
	{
		ApexPages.Message myMsg = new ApexPages.Message(severity,message);                     
		ApexPages.addMessage(myMsg);
	}
	
	public List<SelectOption> getLetterType()
	{
		List<SelectOption> result = new List<SelectOption>();
		result.add(new SelectOption('None','--None--'));
		Schema.DescribeFieldResult fieldResult = SB_Credit_Letter__c.Letter_Type__c.getDescribe();
		List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
		for(Schema.PicklistEntry p : ple)
		{
			result.add(new SelectOption(p.getValue(), p.getValue()));
			system.debug('picklist from else of the picklist sections'+result);
		}
		system.debug('Final results from the picklist sections'+result);
		return result;
	}
	
	public List<CreditLetterVO> getLetterList()
	{
		List<CreditLetterVO> result = new List<CreditLetterVO>();
		letterList.clear();
		if(creditLetter.Credit__c != null)
		{
			String assetId = creditLetter.Credit__c;
			letterList = [select Id, toLabel(Letter_Type__c), Letter_Date__c, createddate,(select Id from Attachments)
							from SB_Credit_Letter__c where SB_Credit_Letter__c.Credit__c =:assetId WITH SECURITY_ENFORCED
							order by createddate desc] ; 
							
			if(letterList.size()!=0){
				String userName = UserInfo.getUserName();
				for(User useri : [Select Id, TimeZoneSidKey from User where Username = : userName WITH SECURITY_ENFORCED limit 1] ) {
					userTimeZone = useri.TimeZoneSidKey ;
				}
			}   
		}
			        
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
	
	public Boolean getContainsLetterList()
	{
		return ([select count() from SB_Credit_Letter__c where Credit__c =: creditLetter.Credit__c] >0);
		/*List<SB_Credit_Letter__c> result = new List<SB_Credit_Letter__c>();
		if(SB_Credit_Letter__c.Credit__c != null)
		{
			String assetId = creditLetter.Credit__c;
			result = [select ID,toLabel(Letter_Type__c),Letter_Date__c from SB_Credit_Letter__c where SB_Credit_Letter__c.Credit__c =:assetId];
		}
		return result.size() > 0;*/
	}
	
	public PageReference GoToCredit(){
		gotoasset = creditLetter.Credit__c;
		pagereference p1 = new PageReference('/' + gotoasset); 
		p1.setRedirect(true);
		return p1;
	}
	
	public class CreditLetterVO
	{
		public SB_Credit_Letter__c letter {get; set;}
		public String attId {get; set;}
		public String link {get; set;}
	}
}