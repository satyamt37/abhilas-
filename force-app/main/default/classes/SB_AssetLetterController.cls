public with sharing class SB_AssetLetterController {
  
  private SB_Asset_Letter__c assetLetter = null;
  private List<SB_Asset_Letter__c> letterList = new List<SB_Asset_Letter__c>();
  private SB_AssetLetterUtil util = new SB_AssetLetterUtil();
  private SB_Utility toolkit = new SB_Utility();
  public String selectedLetterType {get;set;}
  public String gotoasset{get;set;}
  public String userTimeZone{get;set;}
  public DateTime createdDate{get;set;}
  public String attLink {get; set;}
  public String source {get; set;}
  
  
  public SB_AssetLetterController(ApexPages.StandardController controller)
  {
    assetLetter = (SB_Asset_Letter__c) controller.getRecord();
    attLink = Admin_Setting__c.getInstance('Att URL').text_value__c;
  }
  
  public boolean getDisplayDetail()
  {
    return assetLetter.Letter_Type__c != null;   
  }
  
  public PageReference generateLetter()
  {
    PageReference result = ApexPages.currentPage();
    try {
      assetLetter.Letter_Type__c = selectedLetterType;
      system.debug('Letter Type in generateLetter()-Entered try: '+assetLetter.Letter_Type__c);
      if(assetLetter.Letter_Type__c == 'None')
      {
        //system.debug('The selected letter is '+assetLetter.Letter_Type__c);
        this.addMessage(ApexPages.Severity.ERROR, Label.Invalid_Letter_Type);
        return result;
      }
      if (assetLetter.Letter_Type__c.contains('NOS Letters') && this.NosValidation() == false)
      {
        this.addMessage(ApexPages.Severity.ERROR, Label.NOS_Mismatch);
        return result;
        /*boolean validate = NosValidation();
        if (validate == false)
        {
          this.addMessage(ApexPages.Severity.ERROR, Label.NOS_Mismatch);
          return result;
        }*/
      }
      
      if ((assetLetter.Letter_Type__c.contains('Invoice') || assetLetter.Letter_Type__c.contains('Canada')) && this.PayablesCounts() < 1)
      {
        this.addMessage(ApexPages.Severity.ERROR, Label.Payable_Error);
        return result;
      }
      if (assetLetter.Letter_Type__c.contains('Cat Used') && this.CATUCounts() < 1)
      {
        this.addMessage(ApexPages.Severity.ERROR, Label.Missing_Cat_Used);
          return result;
      }
    
      //if (assetLetter.Letter_Type__c.contains('AssetWriteDowns') && this.AssetWriteDownsCounts() < 1 )
      //{
        //this.addMessage(ApexPages.Severity.ERROR, Label.NOS_Mismatch);
          //return result;
      //}
      
      if(assetLetter.Letter_Type__c.contains('US-Affidavit') && this.Validation() == false )
            {
                this.addMessage(ApexPages.Severity.ERROR, Label.Asset_Status_Error);
                return result;
            }
      system.debug('Letter Type in generateLetter()-Before saveResult: '+assetLetter.Letter_Type__c);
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
    assetLetter.Letter_Type__c = selectedLetterType;
    salesforcerequestdocumentSfassetrequest.SFAssetRequest request = null;
    request = util.getXMLRequest(assetLetter);
    System.debug('request is ' + request);
    //JTM Changed 09/07/16: Removed WS Security
    //WS_Security__c ws = [SELECT User_Name__c,Password__c, EndPoint__c from WS_Security__c where Name ='WPS' LIMIT 1];
    //System.debug('WS Security is ' + ws.User_Name__c);
    salesforcewebserviceSalesforcerequest.SalesForceRequest_SalesForceRequestHttpPort documentWS = new salesforcewebserviceSalesforcerequest.SalesForceRequest_SalesForceRequestHttpPort();   
    //JTM Changed 09/07/16: Endpoint Modified for Named Credentials
    //documentWS.endpoint_x = Admin_Setting__c.getInstance('WPS URL').text_value__c + '/SalesForceWebServiceWeb/sca/SalesForceRequest';    
    //documentWS.endpoint_x = 'callout:GISDataPower_FPDMiddleware_SB/SalesForceWebServiceWeb/sca/SalesForceRequest';
    //JTM Change 05/01/17: IIB Project
    documentWS.endpoint_x = 'callout:GISDataPower_FPDMiddleware_SB_AssetLetter';
    documentWS.timeout_x = 120000;
    //system.debug('response should be: ' + documentWS.getCaseLetter(request));
    //JTM Changed 09/07/16: Removed WS Security Variables
    //String response = documentWS.getAssetLetter(request, ws.User_Name__c, ws.Password__c);
    String response = documentWS.getAssetLetter(request);
    
    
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
    SB_Asset_Letter__c letterObj = new SB_Asset_Letter__c();
    letterObj.Name = assetLetter.Letter_Type__c;
    letterObj.Asset__c = assetLetter.Asset__c;
    letterObj.Letter_Type__c =  assetLetter.Letter_Type__c;
    letterObj.Letter_Date__c = System.now();
    if(Schema.sObjectType.SB_Asset_Letter__c.isCreateable())
    	insert letterObj;       
    Attachment attachment = new Attachment();
    attachment.Body = data;
    attachment.Name = assetLetter.Letter_Type__c+'.pdf';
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
		getSourceOfAsset(assetLetter.Asset__c);
		List<SelectOption> result = new List<SelectOption>();
		result.add(new SelectOption('None','--None--'));
		Schema.DescribeFieldResult fieldResult = SB_Asset_Letter__c.Letter_Type__c.getDescribe();
		List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
		string amRecordType = Schema.SObjectType.Asset__c.getRecordTypeInfosByName().get('Aftermarket').getRecordTypeId();
		string currentRecordType = [select RecordTypeId from Asset__c where Id =:assetLetter.Asset__c WITH SECURITY_ENFORCED limit 1].RecordTypeId;
		for(Schema.PicklistEntry p : ple)
        {
			IF (currentRecordType != amRecordType && Source.startsWith('CA')||Source.startsWith('US')||Source.startsWith('FCC')|| Source.startsWith('IN_') || Source.startsWith('ES')) //ALM 2346, MED Changes
            {
                result.add(new SelectOption(p.getValue(), p.getValue()));
                system.debug('picklist from else of the picklist sections'+result);
			}
            if(currentRecordType == amRecordType && p.getValue().startswith('RMKT') == false){
				result.add(new SelectOption(p.getValue(), p.getValue()));
            }
        }
        system.debug('Final results from the picklist sections'+result);
        // getSourceOfAsset(assetLetter.Asset__c);//2077 NACA      
        return result;
  }
  
  
  public void getSourceOfAsset(String assetId){
      source = '';
      List<Asset__c> assetList = new List<Asset__c>();
      assetList = [select id, SOURCE__c from Asset__c where id = :assetId];
      if(assetList != null && assetList.size() > 0 && assetList[0].SOURCE__c != null){
          source = assetList[0].SOURCE__c.touppercase();         
           }
      If(source.startsWithIgnoreCase('CA_')){ Source = 'CA'; }//2077 NACA
      system.debug('********source: '+source);
  }
  
  
  public List<AssetLetterVO> getLetterList()
  {
    List<AssetLetterVO> result = new List<AssetLetterVO>();
    letterList.clear();
    if(assetLetter.Asset__c != null)
    {
      String assetId = assetLetter.Asset__c;
      letterList = [select Id, toLabel(Letter_Type__c), Letter_Date__c, createddate,(select Id from Attachments)
              from SB_Asset_Letter__c where SB_Asset_Letter__c.Asset__c =:assetId WITH SECURITY_ENFORCED
              order by createddate desc] ; 
              
      if(letterList.size()!=0){
        String userName = UserInfo.getUserName();
        for(User useri : [Select Id, TimeZoneSidKey from User where Username = : userName WITH SECURITY_ENFORCED limit 1] ) {
          userTimeZone = useri.TimeZoneSidKey ;
        }
      }  
      
      getSourceOfAsset(assetId); 
    }
              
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
    return result;
  }
  
  public Boolean getContainsLetterList()
  {
    return ([select count() from SB_Asset_Letter__c where Asset__c =: assetLetter.Asset__c] > 0);
    /*List<SB_Asset_Letter__c> result = new List<SB_Asset_Letter__c>();
    if(SB_Asset_Letter__c.Asset__c != null)
    {
      String assetId = assetLetter.Asset__c;
      result = [select ID,toLabel(Letter_Type__c),Letter_Date__c from SB_Asset_Letter__c where SB_Asset_Letter__c.Asset__c =:assetId];
    }
    return result.size() > 0;*/
  }
  
  public PageReference GoToAsset(){
    gotoasset = assetLetter.Asset__c;
    pagereference p1 = new PageReference('/' + gotoasset); 
    p1.setRedirect(true);
    return p1;
  }
  
  public class AssetLetterVO
  {
    public SB_Asset_Letter__c letter {get; set;}
    public String attId {get; set;}
    public String link {get; set;}
  }
  
  public integer PayablesCounts ()
  {
    integer result = 0;
    result = [select count() from Payables__c where Asset__c =: assetLetter.Asset__c and Include_In_Letter__c = true];
    return result;  
  }
  
  public integer CATUCounts ()
  {
    integer result = 0;
    result = [select count() from Remarketing_CAT_Used__c where Asset__c =: assetLetter.Asset__c];
    return result;  
  }
 
 //public integer AssetWriteDownsCounts ()
  ////{
    //integer result = 0;
    //result = [select count() from Asset_Write_down__c where Asset__c =: assetLetter.Asset__c];
    //return result;  
  //}
  public boolean NosValidation ()
  {
    list<Notice_of_Sale__c> nos = [select Id, Sale_Type__c from Notice_of_Sale__c where Asset__c =: assetLetter.Asset__c WITH SECURITY_ENFORCED order by CreatedDate desc limit 1];
    list<Notice_of_Sale_Letter__c> nosLetter = [select Attn_Name__c, Recipient_Type__c from Notice_of_Sale_Letter__c where Notice_of_Sale__c IN: nos and Do_Not_Print__c = false 
                              WITH SECURITY_ENFORCED order by CreatedDate desc];
   
    if (nosLetter.size() > 0)
    {
      /*for (Notice_of_Sale_Letter__c n: nosLetter){
        if (n.Recipient_Type__c != 'Obligor' && n.Attn_Name__c == null)
        {
          return false;
        }
      }*/
      return true;
    }else{
      return false;
    }
  }
   private Boolean Validation()
    {
      List<Asset__c> asslst = [SELECT id,Contract_Number__r.Contract_Status__c FROM Asset__c where Id =: assetLetter.Asset__c AND
                                (Contract_Number__r.Contract_Status__c= 'DISPOSED' OR Contract_Number__r.Contract_Status__c = 'EXPIRED' OR Contract_Number__r.Contract_Status__c = 'TERMINATED') WITH SECURITY_ENFORCED];
   if(asslst.size() >0){
       return true;
    }else{
       return false;
    }
  }
  // End of class
  
}