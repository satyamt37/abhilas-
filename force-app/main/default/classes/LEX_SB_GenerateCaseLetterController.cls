/* This is a controller class for LEX_SB_GenerateCaseLetter lightning component that will alow users to generate 
Case Letters assoited to a case record. The Component is launched using a Quick action from a Case Page. The component
accepts user input based on selected letter type and generates a case letter record and an associated attachment with 
an assitance of a webservice.*/
public with sharing class LEX_SB_GenerateCaseLetterController {

	/*gets available letter types based on Case source*/
	@Auraenabled
	public static List<GC_Utility.PicklistOption> getLetterTypes(string caseId){
		string source = getCaseSource(caseId);
		List<GC_Utility.PicklistOption> letterTypes = new List<GC_Utility.PicklistOption>();
		Schema.DescribeFieldResult fieldResult = SB_Case_Letter__c.Letter_Type__c.getDescribe();
		List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
		for(Schema.PicklistEntry p : ple)
		{
            if(source == 'Anzi')
            {
            	if(p.getValue().startsWith('AU') || p.getValue().startsWith('NZ.') ||p.getValue().startsWith('ID.')|| p.getValue().contains('CM')|| p.getValue().startsWith('CP'))
            	{
            	letterTypes.add(new GC_Utility.PicklistOption(p.getValue(), p.getLabel()));
                
            	}   
            }
            else if(source == 'NA')
            {
            	if(p.getValue().startsWith('US') || p.getValue().startsWith('C') || p.getValue().Contains('Repo'))
                {
            		letterTypes.add(new GC_Utility.PicklistOption(p.getValue(), p.getLabel()));                
            	}   
            }            
            else if (source == 'other')
            {
                if(p.getValue().contains('CMF')|| p.getValue().startsWith('CP'))
                {
					letterTypes.add(new GC_Utility.PicklistOption(p.getValue(), p.getValue()));				
                }
            }
        }
		return letterTypes;
	}

	/*Method returns list of repo agents to be used in a picklist*/
	@Auraenabled
	public static List<GC_Utility.PicklistOption> getRepoAgents(){
		List<GC_Utility.PicklistOption> repoAgents = new List<GC_Utility.PicklistOption>();
		Schema.DescribeFieldResult fieldResult = SB_Case_Letter__c.Repo_Agent__c.getDescribe();
		List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
		for(Schema.PicklistEntry p : ple)
		{
			repoAgents.add(new GC_Utility.PicklistOption(p.getValue(), p.getLabel()));
		}
		return repoAgents;
	}

	/*Method returns list of default options to be used in a picklist*/
	@Auraenabled
	public static List<GC_Utility.PicklistOption> getDefaultOptions(){
		List<GC_Utility.PicklistOption> defaultOptions = new List<GC_Utility.PicklistOption>();
		Schema.DescribeFieldResult fieldResult = SB_Case_Letter__c.Default_Option__c.getDescribe();
		List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
		for(Schema.PicklistEntry p : ple)
		{
			defaultOptions.add(new GC_Utility.PicklistOption(p.getValue(), p.getLabel()));
		}
		return defaultOptions;
	}

	@Auraenabled
	public static GC_Utility.DetailedResponse generateCaseLetter(string selectedLetterType, string caseId, SB_Case_Letter__c caseLetter)
	{
		GC_Utility.DetailedResponse response = new GC_Utility.DetailedResponse();
		try {
			RefClassResponseWrapper refResponse = getRefClass(selectedLetterType);
			if(!refResponse.isSuccess){
				response.isSuccess = false;
	      		response.message = refResponse.message;	        
	        	return response;
			}
			integer counter = getCaseContractCount(caseId);
			if(counter <= 0 && refResponse.refClass.class__c != '3')
			{	response.isSuccess = false;
	      		response.message = Label.Missing_Contracts;	        
	        	return response;
			}    

			return saveLetter(selectedLetterType, caseId, caseLetter);
			
		}
		catch(Exception e)
		{
			response.isSuccess = false;
	      	response.message = e.getMessage();
		}
        return response;		
	}
	
	private static GC_Utility.DetailedResponse saveLetter(string selectedLetterType, string caseId, SB_Case_Letter__c caseLetter)
	{
		GC_Utility.DetailedResponse saveResponse= new GC_Utility.DetailedResponse();
		saveResponse.isSUccess = true;		    

		caseLetter.Letter_Type__c = selectedLetterType;
		caseLetter.Case__c = caseId;

		salesforcedocumentlibSfcaserequest.SFCaseRequest request = null;
		request = new SB_CaseLetterUtil().getXMLRequest(caseLetter);
		
		
		salesforcewebserviceSalesforcerequest.SalesForceRequest_SalesForceRequestHttpPort documentWS = new salesforcewebserviceSalesforcerequest.SalesForceRequest_SalesForceRequestHttpPort();   
		
        documentWS.endpoint_x = 'callout:GISDataPower_FPDMiddleware_SB_CaseLetter';
        documentWS.timeout_x = 60000;
		
		String response = documentWS.getCaseLetter(request);

		SB_Utility toolkit = new SB_Utility();

		String error = toolkit.getError(response);
		if(error == null) {			
			String att = toolkit.getAttachment(response);			
			saveAttachment(att, caseLetter);
		}
		else
		{
			saveResponse.message = 'Error Occured processing the request ['+error+']';
	      	saveResponse.isSUccess = false; 
		}
		return saveResponse;
    }


	public static void saveAttachment(String att, SB_Case_Letter__c letterObj)
	{
		//create case letter 	record
		Blob data = EncodingUtil.base64Decode(att);		
		letterObj.Name = letterObj.Letter_Type__c;		
		letterObj.Letter_Date__c = System.now();
        if(Schema.sObjectType.SB_Case_Letter__c.isCreateable())
			insert letterObj; 

		//create associated attachment
		Attachment attachment = new Attachment();
		attachment.Body = data;
		attachment.Name = letterObj.Letter_Type__c +'.pdf';
		attachment.ContentType = 'application/pdf';
		attachment.IsPrivate = false;
		attachment.ParentId = letterObj.Id;
        if(Schema.sObjectType.Attachment.isCreateable())
			insert attachment;
	}

	@Auraenabled
	public static RefClassResponseWrapper getRefClass(string selectedLetterType)
    {	RefClassResponseWrapper response = new RefClassResponseWrapper();
    	response.isSuccess = true;
        try{

			Letter_Reference_Table__mdt refClass = [select Letter_Name__c, class__c, Letter_Code__c, Manual_Fields__c 
									   from Letter_Reference_Table__mdt  
									   where Letter_Name__c =: selectedLetterType with User_Mode limit 1];
			response.refClass = refClass;
        }
		catch(exception e){
			response.isSuccess = false;
			response.message = e.getMessage();
			
		}
		return response;
    } 

    public class RefClassResponseWrapper implements GC_Aattributeable{
    	@Auraenabled
    	public string message {get;set;}
    	@Auraenabled
    	public boolean isSuccess {get;set;}
    	@Auraenabled
    	public Letter_Reference_Table__mdt refClass {get;set;}
    }

	@Auraenabled
	public static List<CaseLetterVO> getLetterList(string caseId)
  	{
	    List<CaseLetterVO> result = new List<CaseLetterVO>();
		
		List<SB_Case_Letter__c> letterList = [select Id, toLabel(Letter_Type__c), Letter_Date__c, createddate,(select Id from Attachments)
											  	from SB_Case_Letter__c 
												where Case__c =:caseId With User_Mode 
												order by createddate desc] ; 
  
		if(!letterList.isEmpty()){
			string attLink = Admin_Setting__c.getInstance('Att URL').text_value__c;  	        
			for(SB_Case_Letter__c cl:letterList)
			{
				CaseLetterVO vo = new CaseLetterVO();
				vo.letter = cl;
				List<Attachment> attachments = cl.attachments;
				if(attachments != null && attachments.size() > 0)
				{
					vo.attId = attachments[0].id;
					vo.link = attLink+vo.attId;
				}
				result.add(vo);
			}
		}
		return result;
  	}

  	private static String getCaseSource (String CaseId)
    {   
        
    	string result = null;
        try {
            Case CaseObj = [select Source_Database__c from Case where id=:CaseId WITH User_Mode];
            String source = null;
            if(CaseObj != null && CaseObj.Source_Database__c != null)
            {
            	source = CaseObj.Source_Database__c; 
            }
            if (source.startsWith('AU_') || source.startsWith('NZ_') || source.startsWith('ID_') )
            {
            	result = 'Anzi';
            }
            else if (source.startsWith('CA') || source.startsWith('US') || source.startsWith('TSYS') || source.startsWith('FCC'))
            {
            	result = 'NA';
            }
            else { 
            	result = 'other'; 
            }
        }
        catch(Exception e)
        {
            System.debug(e);
        }
        
        return result;  
    }

    public static integer getCaseContractCount(string caseId){
		integer counter = [select count() from CaseContract__c where Case__c =: caseId with User_Mode];
		return counter;
	}

  	public class CaseLetterVO implements GC_Aattributeable
	{
		@Auraenabled
		public SB_Case_Letter__c letter {get;set;}
		@Auraenabled
		public String attId {get;set;}
		@Auraenabled
		public String link {get; set;}
	}

	/*a wrapper class to represent field labels used in the lighting component.*/
  	public class FieldLabels implements GC_Aattributeable
  	{	
  		@Auraenabled
	    public String letterType {get; set;}
	    @Auraenabled
	    public string customerContact {get; set;}
	    @Auraenabled
	    public String securityDocument {get; set;}
	    @Auraenabled
	    public String governmentAuthority {get; set;}
	    @Auraenabled
	    public String createdBy {get; set;}
	    @Auraenabled
	    public String dateRange {get; set;}
	    @Auraenabled
	    public String creditAmount {get; set;}
	    @Auraenabled
	    public String defaultOption {get; set;}
	    @Auraenabled
	    public String expiryDate {get; set;}
	    @Auraenabled
	    public String quoteNumber {get; set;}
	    @Auraenabled
	    public String payoutFigure {get; set;}
	    @Auraenabled
	    public String totalDue {get; set;}
	    @Auraenabled
	    public String dueDate {get; set;}
	    @Auraenabled
	    public String attention {get; set;}
	    @Auraenabled
	    public String monthsDue {get; set;}
	    @Auraenabled
	    public String repoAgent {get; set;}
	       
  	}
  	/*method populates all labesl used in the lighting component by using a field describe call on each of them.*/
  	@Auraenabled
	public static FieldLabels getFieldLabels(){
		FieldLabels labels = new FieldLabels();

		labels.letterType = Schema.SB_Case_Letter__c.fields.Letter_Type__c.getDescribe().getLabel();
		labels.customerContact = Schema.SB_Case_Letter__c.fields.Customer_Contact__c.getDescribe().getLabel();
		labels.securityDocument = Schema.SB_Case_Letter__c.fields.Security_Document__c.getDescribe().getLabel();
		labels.governmentAuthority = Schema.SB_Case_Letter__c.fields.Government_Authority__c.getDescribe().getLabel();		
		labels.createdBy = Schema.SB_Case_Letter__c.fields.Created_By__c.getDescribe().getLabel();		
		labels.dateRange = Schema.SB_Case_Letter__c.fields.Date_Range__c.getDescribe().getLabel();
		labels.creditAmount = Schema.SB_Case_Letter__c.fields.Credit_Amount__c.getDescribe().getLabel();
		labels.defaultOption = Schema.SB_Case_Letter__c.fields.Default_Option__c.getDescribe().getLabel();
		labels.expiryDate = Schema.SB_Case_Letter__c.fields.ExpiryDate__c.getDescribe().getLabel();
		labels.quoteNumber = Schema.SB_Case_Letter__c.fields.Quote_Number__c.getDescribe().getLabel();
		labels.payoutFigure = Schema.SB_Case_Letter__c.fields.Payout_Figure__c.getDescribe().getLabel();
		labels.totalDue = Schema.SB_Case_Letter__c.fields.Total_Due__c.getDescribe().getLabel();
		labels.dueDate = Schema.SB_Case_Letter__c.fields.Due_Date__c.getDescribe().getLabel();
		labels.attention = Schema.SB_Case_Letter__c.fields.Attention__c.getDescribe().getLabel();
		labels.monthsDue = Schema.SB_Case_Letter__c.fields.Months_Due__c.getDescribe().getLabel();	
		labels.repoAgent = Schema.SB_Case_Letter__c.fields.Repo_Agent__c.getDescribe().getLabel();	

		return labels;
	}


}