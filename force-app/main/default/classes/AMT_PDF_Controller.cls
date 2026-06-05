public with sharing class AMT_PDF_Controller {
    
    public Account_Mgmt__c acctMgmt = null;
    private AMTUtil util = new AMTUtil();
    public List<Attachment> AttachmentList = new List<Attachment>();
    public ID acctMgmtId {get; set;}
    public String selectedLanguage {get; set;}
    public String userLanguage {get; set;}
    public DateTime createdDate{get;set;}
    public static final String NONE = 'None';
    public Map<String, Schema.SObjectField> fldObjMap = schema.SObjectType.Account_Mgmt__c.fields.getMap();
    public List<Schema.SObjectField> fldObjMapValues = fldObjMap.values();
    public String attLink {get; set;}
    public RecordType docType {get; set;}
    
    public AMT_PDF_Controller(ApexPages.StandardController controller)
    {
        attLink = Admin_Setting__c.getInstance('Att URL').text_value__c;
        acctMgmtId = ApexPages.currentPage().getParameters().get('amtId');
        String theQuery = 'SELECT ';
        for(Schema.SObjectField s : fldObjMapValues)
        {
            String theName = s.getDescribe().getName();
            theQuery = theQuery + theName + ',';
        }
        theQuery = theQuery.subString(0, theQuery.length() - 1);
        theQuery = theQuery + ' FROM Account_Mgmt__c WHERE Id =:acctMgmtId';
        acctMgmt = Database.query(theQuery);
        
        docType = [select Name from RecordType where Id =: acctMgmt.RecordTypeId];
        
        userLanguage = UserInfo.getLanguage();
        system.debug('the language of the user is ' + userLanguage);
        
        if (docType.Name.contains('Dealer') == false)
        {
	        if (userLanguage.contains('en')){
	            selectedLanguage = 'English';
	        }
	        if (userLanguage == 'es'){
	            selectedLanguage = 'Spanish European';
	        }
	        if (userLanguage == 'es_MX'){
	            selectedLanguage = 'Spanish Mexican';
	        }
	        if (userLanguage.contains('pt')){
	            selectedLanguage = 'Portuguese';
	        }
	        if (userLanguage.contains('fr')){
	            selectedLanguage = 'French';
	        }
	        if (userLanguage.contains('zh')){
	            selectedLanguage = 'Chinese';
	        }
	        if (userLanguage.contains('ja')){
	            selectedLanguage = 'Japanese';
	        }
	        if (userLanguage.contains('it')){
	            selectedLanguage = 'Italian';
	        }
        }
    }
    
    public List<SelectOption> getLanguageList(){
        List<SelectOption> options = new List<SelectOption>();            
        options.add(new SelectOption(NONE,'--' + system.Label.None + '--'));
        Schema.DescribeFieldResult fieldResult = Account_Mgmt__c.Document_Language__c.getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
        system.debug('newpicklist values: ' + ple);
        for(Schema.PicklistEntry p : ple){
            //system.debug('newpicklist: ' + p);
			if(docType.Name.contains('Dealer') == false)
			{
				if(p.getValue().startsWith('Dealer') ==  false)
					options.add(new SelectOption(p.getValue(), p.getLabel()));
			}else if (docType.Name.contains('Dealer Account Plan')){
				if(p.getValue().startsWith('Dealer Account Plan'))
					options.add(new SelectOption(p.getValue(), p.getLabel()));
			}else{
				if(p.getValue().startsWith('Dealer TAPP'))
					options.add(new SelectOption(p.getValue(), p.getLabel()));
			}
			
        }   
        return options;
    }
    
    private void addMessage(ApexPages.Severity severity,String message)
    {
        ApexPages.Message myMsg = new ApexPages.Message(severity,message);                     
        ApexPages.addMessage(myMsg);
    }
    
    public PageReference generatePDF()
    {
        PageReference result = ApexPages.currentPage();
        try {
            acctMgmt.Document_Language__c = selectedLanguage;
            system.debug('language in generatePDF()-Entered try: '+acctMgmt.Document_Language__c);
            if(acctMgmt.Document_Language__c == NONE)
            {
				system.debug('The selected language is ' + acctMgmt.Document_Language__c);
				this.addMessage(ApexPages.Severity.ERROR, 'Please select a valid language');
				return result;
            }
            Boolean saveResult = savePDF();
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
    
    private Boolean savePDF()
    {
        Boolean result = true;
        acctMgmt.Document_Language__c = selectedLanguage;
        salesforcerequestdocumentAmt.AMT request = null;
        request = util.getAMTRequest(acctMgmt);        
        System.debug(request);
        //JTM Changed 09/07/16: Removed WS Security
        //WS_Security__c ws = [SELECT User_Name__c,Password__c, EndPoint__c from WS_Security__c where Name ='WPS' LIMIT 1];
        //System.debug('WS Security is ' + ws.User_Name__c);
        salesforcewebserviceSalesforcerequest.SalesForceRequest_SalesForceRequestHttpPort documentWS = new salesforcewebserviceSalesforcerequest.SalesForceRequest_SalesForceRequestHttpPort();   
        //JTM Changed 09/07/16: Endpoint Modified for Named Credentials
        //documentWS.endpoint_x = Admin_Setting__c.getInstance('WPS URL').text_value__c + '/SalesForceWebServiceWeb/sca/SalesForceRequest';
        //documentWS.endpoint_x = 'callout:GISDataPower_FPDMiddleware_AMT/SalesForceWebServiceWeb/sca/SalesForceRequest';
        //JTM Change 05/01/17: IIB Project ALM 1815
    	documentWS.endpoint_x = 'callout:GISDataPower_FPDMiddleware_AMT_AMTLetter';
        documentWS.timeout_x = 60000;
        system.debug('the endpoint: '+ documentWS.endpoint_x);
        //JTM Changed 09/07/16: Removed WS Security Variables ( ws.User_Name__c, ws.Password__c)
        //String response = documentWS.getAMTLetter(Request, ws.User_Name__c, ws.Password__c);
        String response = documentWS.getAMTLetter(Request);
        String error = util.getError(response);
        System.debug('Error ='+error);
        if(error == null) {
            String att = util.getAttachment(response);
            System.debug('Start of Attachment...........');
            //System.debug('the response is ' + att);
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
        Blob data = EncodingUtil.base64Decode(att);
        acctMgmt.Document_Language__c = selectedLanguage;
        update acctMgmt;
        Attachment attachment = new Attachment();
        attachment.Body = data;
        attachment.Name = 'Account Plan - ' + acctMgmt.Document_Language__c;
        attachment.ContentType = 'application/pdf';
        attachment.IsPrivate = false;
        system.debug ('The parent Id is: '+acctMgmt.Id);
        attachment.ParentId = acctMgmt.Id;
        insert attachment;
    }
    
    public PageReference GoToAMT(){
        PageReference pageref  = null;
        pageref = new PageReference('/'+ AcctMgmt.Id);
        return pageref;
    }
    
    public List<AttachmentVO> getAttachmentList()
    {
        List<AttachmentVO> result = new List<AttachmentVO>();
        AttachmentList.clear();
        if(acctMgmtId != null)
        {   
            AttachmentList = [select Id, CreatedDate, Name  from Attachment where ParentId =: acctMgmtId order by CreatedDate desc] ; 
            system.debug ('acctMgmt Id is ' + acctMgmtId);
            system.debug ('attachmet list = ' + AttachmentList);
        }
        
        for(Attachment att:AttachmentList)
        {
            AttachmentVO vo = new AttachmentVO();
            vo.att = att;
            vo.attId = att.Id;
            vo.link = attLink + att.Id;
            vo.createdDate = att.CreatedDate.format('M/dd/yyyy h:mm a');
            result.add(vo);
        }
        return result;
    }
    
    public class AttachmentVO
    {
        public Attachment att {get; set;}
        public String attId {get;set;}
        public String createdDate {get; set;}
        public String link {get; set;}
    }

    public Boolean getContainsAttachments()
    {
        List<Attachment> result = new List<Attachment>();
        if(acctMgmtId != null)
        {
            system.debug('AMT Doc Id = ' + acctMgmtId);
            result = [select Id, Name, ParentId from Attachment where ParentId =: acctMgmtId];
        }
        return result.size() > 0;
    }
}