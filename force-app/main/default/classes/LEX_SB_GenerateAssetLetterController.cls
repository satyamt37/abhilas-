/* This is a controller class for LEX_SB_GenerateAssetLetter lighting component that will allow users to generate Asset Letters. The
component is launched from a Quick action on the Asset page layout. */
public with sharing class LEX_SB_GenerateAssetLetterController {

	/* Method returns list of letter type options*/
	@Auraenabled
	public static List<GC_Utility.PicklistOption> getLetterTypes(string Id){
		List<GC_Utility.PicklistOption> letterTypes = new List<GC_Utility.PicklistOption>();
		string amRecordType = Schema.SObjectType.Asset__c.getRecordTypeInfosByName().get('Aftermarket').getRecordTypeId();
		string currentRecordType = [select RecordTypeId from Asset__c where Id =:Id WITH SECURITY_ENFORCED limit 1].RecordTypeId;

		Schema.DescribeFieldResult fieldResult = SB_Asset_Letter__c.Letter_Type__c.getDescribe();
		List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
		for(Schema.PicklistEntry p : ple)
		{
			if (currentRecordType==amRecordType && p.getValue().startswith('RMKT')){
				continue;
			}else{
				letterTypes.add(new GC_Utility.PicklistOption(p.getValue(), p.getLabel()));
			}
		}
		return letterTypes;
	}

	/* Method returns list of Notaries for a picklist field*/
	@Auraenabled
	public static List<GC_Utility.PicklistOption> getNotaris(){
		List<GC_Utility.PicklistOption> notaries = new List<GC_Utility.PicklistOption>();
		Schema.DescribeFieldResult fieldResult = SB_Asset_Letter__c.FPD_Notaries_Group_List__c.getDescribe();
		List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
		for(Schema.PicklistEntry p : ple)
		{
			notaries.add(new GC_Utility.PicklistOption(p.getValue(), p.getLabel()));
		}
		return notaries;
	}


	
	@Auraenabled
	public static String getSourceOfAsset(string assetId){
		String source = '';
      	List<Asset__c> assetList = [select id, SOURCE__c from Asset__c where id = :assetId WITH SECURITY_ENFORCED];
      	if(assetList != null && assetList.size() > 0 && assetList[0].SOURCE__c != null){
          source = assetList[0].SOURCE__c.touppercase();
      	}
    	return source;

	}

	@Auraenabled
	public static GC_Utility.DetailedResponse generateAssetLetter(string selectedLetterType, string assetId, SB_Asset_Letter__c assetLetter)
  	{
  		GC_Utility.DetailedResponse response = new GC_Utility.DetailedResponse();
	    
	    try{
	      	if (selectedLetterType.contains('NOS Letters') && NosValidation(assetId) == false)
	      	{	
	      		response.isSuccess = false;
	      		response.message = Label.NOS_Mismatch;	        
	        	return response;
	      	}
	      	if ((selectedLetterType.contains('Invoice') || selectedLetterType.contains('Canada')) && PayablesCounts(assetId) < 1)
	      	{
	      		response.isSuccess = false;
	      		response.message = Label.Payable_Error;	        
	        	return response;
	      	}
	      	if (selectedLetterType.contains('Cat Used') && CATUCounts(assetId) < 1)
	      	{
	      		response.isSuccess = false;
	      		response.message = Label.Missing_Cat_Used;	        
	        	return response;
	      	}
	      
	      	return saveLetter(selectedLetterType, assetId, assetLetter);
	      
	    }
	    catch(Exception e)
	    {
	      response.isSuccess = false;
	      response.message = e.getMessage() + e.getStackTraceString();
	    }
    	return response;
  	}

  	/* Method used to generate the Asset letter PDF using a web service call out. The method accepts user selection from the 
  	letter generation form and passes that information to the web service.*/
  	private static GC_Utility.DetailedResponse saveLetter(string selectedLetterType, string assetId, SB_Asset_Letter__c assetLetter)
  	{
  		GC_Utility.DetailedResponse saveResponse= new GC_Utility.DetailedResponse();
		saveResponse.isSUccess = true;	    
	    assetLetter.Letter_Type__c = selectedLetterType;
	    assetLetter.Asset__c = assetId;

	    salesforcerequestdocumentSfassetrequest.SFAssetRequest request = null;
	    request = new SB_AssetLetterUtil().getXMLRequest(assetLetter);
	    
	    
	    salesforcewebserviceSalesforcerequest.SalesForceRequest_SalesForceRequestHttpPort documentWS = new salesforcewebserviceSalesforcerequest.SalesForceRequest_SalesForceRequestHttpPort();   
	    
	    documentWS.endpoint_x = 'callout:GISDataPower_FPDMiddleware_SB_AssetLetter';
	    documentWS.timeout_x = 60000;
	    String response = documentWS.getAssetLetter(request);

	    SB_Utility toolkit = new SB_Utility();  
	    
	    String error = toolkit.getError(response);
	    
	    if(error == null) {
	    	
	    	String att = toolkit.getAttachment(response);	       
	      	saveAttachment(att, assetLetter);
	    }
	    else
	    {
	      saveResponse.message = 'Error Occured processing the request ['+error+']';
	      saveResponse.isSUccess = false;	 
	    }
	    return saveResponse;
    }
    
    /*Method creates the Asset letter record and the associated attachment to it.*/
	public static void saveAttachment(String att, SB_Asset_Letter__c letterObj)
  	{
	    
	    Blob data = EncodingUtil.base64Decode(att);
	    letterObj.Name =  letterObj.Letter_Type__c;
	    letterObj.Letter_Date__c = System.now();
        if(Schema.sObjectType.SB_Asset_Letter__c.isCreateable())
	    	insert letterObj;  

	    Attachment attachment = new Attachment();
	    attachment.Body = data;
	    attachment.Name = letterObj.Letter_Type__c +'.pdf';
	    attachment.ContentType = 'application/pdf';
	    attachment.IsPrivate = false;
	    attachment.ParentId = letterObj.Id;
        if(Schema.sObjectType.Attachment.isCreateable())
	    	insert attachment;
  	}

  	/*Method gets the list of Asset letters associated to the Asset in context. Each of those letters are assumed to be 
  	associated with one attachment. */
	@Auraenabled
	public static List<AssetLetterVO> getLetterList(string assetId)
  	{
	    List<AssetLetterVO> result = new List<AssetLetterVO>();
	  	
	    
	    List<SB_Asset_Letter__c> letterList = [select Id, toLabel(Letter_Type__c), Letter_Date__c, createddate,(select Id from Attachments)
	              								from SB_Asset_Letter__c 
	              								where SB_Asset_Letter__c.Asset__c =:assetId WITH SECURITY_ENFORCED 
	              								order by createddate desc] ; 
	              
	    if(!letterList.isEmpty()){
	    	string attLink = Admin_Setting__c.getInstance('Att URL').text_value__c;    
	              
	    	for(SB_Asset_Letter__c cl:letterList)
	    	{
	      		AssetLetterVO vo = new AssetLetterVO();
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

  	public static integer payablesCounts (string assetId)
  	{
    	integer result = [select count() from Payables__c where Asset__c =: assetId and Include_In_Letter__c = true];
    	return result;  
  	}
  
  	public static integer CATUCounts (string assetId)
  	{
    	integer result = [select count() from Remarketing_CAT_Used__c where Asset__c =: assetId];
    	return result;  
  	}

  	public static boolean NosValidation (string assetId)
  	{
    	list<Notice_of_Sale__c> nos = [select Id, Sale_Type__c 
    								   from Notice_of_Sale__c 
    								   where Asset__c =: assetId WITH SECURITY_ENFORCED 
    								   order by CreatedDate desc limit 1];
    	list<Notice_of_Sale_Letter__c> nosLetter = [select Attn_Name__c, Recipient_Type__c 
    												from Notice_of_Sale_Letter__c 
    												where Notice_of_Sale__c IN: nos and Do_Not_Print__c = false WITH SECURITY_ENFORCED  
                              						order by CreatedDate desc];
	    if (nosLetter.size() > 0)
	    {      
	      	return true;
	    }else{
	      	return false;
	    }
	}

	public class AssetLetterVO implements GC_Aattributeable
  	{	@Auraenabled
	    public SB_Asset_Letter__c letter {get; set;}
	    @Auraenabled
	    public String attId {get; set;}
	    @Auraenabled
	    public String link {get; set;}
  	}

  	/*a wrapper class to represent field labels used in the lighting component.*/
  	public class FieldLabels implements GC_Aattributeable
  	{	
  		@Auraenabled
	    public String letterType {get; set;}
	    @Auraenabled
	    public string countryOfOrigin {get; set;}
	    @Auraenabled
	    public String X9118 {get; set;}
	    @Auraenabled
	    public String X9915 {get; set;}
	    @Auraenabled
	    public String X9030 {get; set;}
	    @Auraenabled
	    public String X9984 {get; set;}
	    @Auraenabled
	    public String X9974 {get; set;}
	    @Auraenabled
	    public String X9210 {get; set;}
	    @Auraenabled
	    public String X9921 {get; set;}
	    @Auraenabled
	    public String otherDebits {get; set;}
	    @Auraenabled
	    public String unS031 {get; set;}
	    @Auraenabled
	    public String canadianTaxType {get; set;}
	    @Auraenabled
	    public String canadianTaxRate {get; set;}
	    @Auraenabled
	    public String salesPrice {get; set;}
	    @Auraenabled
	    public String fPDNotariesGroupList {get; set;} //picklist
	    @Auraenabled
	    public String X4504 {get; set;}
	    @Auraenabled
	    public String X4503 {get; set;}
	    @Auraenabled
	    public String X016 {get; set;}
	    @Auraenabled
	    public String X9052 {get; set;}
	    @Auraenabled
	    public String X9100 {get; set;}
	    @Auraenabled
	    public String uAS018 {get; set;}	    
  	}

  	/*method populates all labesl used in the lighting component by using a field describe call on each of them.*/
  	@Auraenabled
	public static FieldLabels getFieldLabels(){
		FieldLabels labels = new FieldLabels();
		labels.letterType = Schema.SB_Asset_Letter__c.fields.Letter_Type__c.getDescribe().getLabel();
		labels.countryOfOrigin = Schema.SB_Asset_Letter__c.fields.Country_of_Origin__c.getDescribe().getLabel();
		labels.X9118 = Schema.SB_Asset_Letter__c.fields.X9118__c.getDescribe().getLabel();
		labels.X9915 = Schema.SB_Asset_Letter__c.fields.X9915__c.getDescribe().getLabel();
		labels.X9030 = Schema.SB_Asset_Letter__c.fields.X9030__c.getDescribe().getLabel();
		labels.X9984 = Schema.SB_Asset_Letter__c.fields.X9984__c.getDescribe().getLabel();
		labels.X9974 = Schema.SB_Asset_Letter__c.fields.X9974__c.getDescribe().getLabel();
		labels.X9210 = Schema.SB_Asset_Letter__c.fields.X9210__c.getDescribe().getLabel();
		labels.X9921 = Schema.SB_Asset_Letter__c.fields.X9921__c.getDescribe().getLabel();
		labels.otherDebits = Schema.SB_Asset_Letter__c.fields.Other_Debits__c.getDescribe().getLabel();
		labels.unS031 = Schema.SB_Asset_Letter__c.fields.Un_S_031__c.getDescribe().getLabel();
		labels.canadianTaxType = Schema.SB_Asset_Letter__c.fields.Canadian_Tax_Type__c.getDescribe().getLabel();
		labels.canadianTaxRate = Schema.SB_Asset_Letter__c.fields.Canadian_Tax_Rate__c.getDescribe().getLabel();
		labels.salesPrice = Schema.SB_Asset_Letter__c.fields.Sales_Price__c.getDescribe().getLabel();
		labels.fPDNotariesGroupList = Schema.SB_Asset_Letter__c.fields.FPD_Notaries_Group_List__c.getDescribe().getLabel();
		labels.X4504 = Schema.SB_Asset_Letter__c.fields.X4504__c.getDescribe().getLabel();
		labels.X4503 = Schema.SB_Asset_Letter__c.fields.X4503__c.getDescribe().getLabel();
		labels.X016 = Schema.SB_Asset_Letter__c.fields.X016__c.getDescribe().getLabel();
		labels.X9052 = Schema.SB_Asset_Letter__c.fields.X9052__c.getDescribe().getLabel();
		labels.X9100 = Schema.SB_Asset_Letter__c.fields.X9100__c.getDescribe().getLabel();
		labels.uAS018 = Schema.SB_Asset_Letter__c.fields.UAS018__c.getDescribe().getLabel();                    
                             
		return labels;
	}
}