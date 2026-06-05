public with sharing class SB_CaseLetterController {

  private SB_Case_Letter__c caseLetter = null;
  private List<SB_Case_Letter__c> letterList = new List<SB_Case_Letter__c>();
  private SB_CaseLetterUtil util = new SB_CaseLetterUtil();
  private SB_Utility toolkit = new SB_Utility();
  public String selectedLetterType {get;set;}
  public String selectedGuarantorId {get;set;}
  public String gotocase{get;set;}
  public String userTimeZone{get;set;}
  public DateTime createdDate{get;set;}
  public String attLink {get; set;}
  //public SB_Ref_Table__c refClass {get; set;}
  public Letter_Reference_Table__mdt refClass {get; set;}
  public String contractsJson { get; set; }    
  public List<ContractWrapper> contracts { get; set; }
  public List<ContractWrapper> activeContracts = new List<ContractWrapper>();
  public List<ContractWrapper> inactiveContracts = new List<ContractWrapper>();

  public String error{get;set;}
  public static String sortExpression {get; set;}
  public static String sortDirection {get; set;}
  public String sortExp {get; set;}
  public String sortDir {get; set;}
  public list<assetwrapper> aList = new list<assetwrapper>();
    
  list<Asset__c> assetList = new list<Asset__c>();
  list<Asset__c> selectedAssetList = new list<Asset__c>();
  //list<CaseAssets__c> caseAssetList = new list<CaseAssets__c>(); 
  ID caseId;
  list <Id> contractIds = new list<Id>();
  static final integer list_size=10; //sets the page size or number of rows   
  integer total_size; //used to show user the total size of the list

   //Variables for Assets specific.
   //public list<assetwrapper> aListActive = new list<assetwrapper>();
   public boolean selectAllActive{get;set;}
   integer totalActive;  
   integer currPageActive=1;

   private Integer activePageNumber = 1;
   private Integer inactivePageNumber = 1;
   private static final Integer PAGE_SIZE = 10;

   public String currentTable { get; set; }

  list<ContractWrapper> selectedContractList = new list<ContractWrapper>();
  public boolean selectAllContract{get;set;}
  
  public SB_CaseLetterController(ApexPages.StandardController controller)
  {
    caseLetter = (SB_Case_Letter__c) controller.getRecord();
    attLink = Admin_Setting__c.getInstance('Att URL').text_value__c;
    //Komal Changed for ALM 1515
    caseLetter.Default_Option__c = '10 Days';
    
     aList = new list<assetwrapper>();
         List <CaseContract__c> CaseContractList = [select Contract__c from CaseContract__c where Case__c =:caseLetter.Case__c WITH USER_MODE];
                   for (CaseContract__c a: CaseContractList){
                        contractIds.add(a.Contract__c);
                    }
queryContracts(contractIds);
        
      assetList = [select SerialNumber__c,Repo_Case_Open__c, Legal_Case_Open__c, Contract_Number__c, Contract_Number__r.Name,Disposition_Date__c 
                   from Asset__c where Contract_Number__c IN :contractIds WITH USER_MODE order by Contract_Number__r.Name];
      if(!assetList.isEmpty()) {
          totalActive = assetList.size();
      }else {
          totalActive=1;
      }
         //queryAsset();
  }
  
        private void queryContracts(List<Id> contractIds) {        

            contracts = new List<ContractWrapper>();        
            activeContracts = new List<ContractWrapper>();  
            inactiveContracts = new List<ContractWrapper>();
        
           if (!contractIds.isEmpty()) {
                 List<Asset__c> assetList = [
                    SELECT Id, Name, Contract_Number__r.Name, Year__c, Description__c, Model__c, VIN__c, SerialNumber__c, Contract_Active_Flags__c, Net_Investment__c, Contract_Term_Date__c,Contract_Number__r.Id
                    FROM Asset__c
                    WHERE Contract_Number__r.Id IN :contractIds
                    WITH USER_MODE
                    ];
            
            for (Asset__c a : assetList) {
                // Build a readable asset description: e.g., "2022 VIN12345 Serial999"
                String assetDesc = '';
                String assetData = '';
                if (a.Year__c != null) {
                    assetDesc += String.valueOf(a.Year__c) + ' ';
                    assetData += String.valueOf(a.Year__c) + ' ';
                }
                if (a.Description__c != null) {
                    assetData += String.valueOf(a.Description__c) + ' ';
                }
                if (a.Model__c != null) {
                    assetData += a.Model__c + ' ';
                }
                if (a.VIN__c != null) {
                    assetDesc += a.VIN__c + ' ';
                    assetData += a.VIN__c + ' ';
                } 
                if (a.SerialNumber__c != null) {
                    assetDesc += a.SerialNumber__c;
                    assetData += a.SerialNumber__c;
                }
                // avoid null dereference
                String contractName = 'Unknown';
                if (a.Contract_Number__r != null && String.isNotBlank(a.Contract_Number__r.Name)) {
                    contractName = a.Contract_Number__r.Name;
                }

                if (!a.Contract_Active_Flags__c.contains('red') && (a.Net_Investment__c > 0 || a.Contract_Term_Date__c > Date.today())) {
                    activeContracts.add(new ContractWrapper(
                        contractName,
                        null,  
                        null,
                        null,  
                        assetDesc.trim(),
                        assetData.trim()
                    ));
                }
                else{
                    inactiveContracts.add(new ContractWrapper(
                        contractName,
                        null,
                        null,
                        null,  
                        assetDesc.trim(),
                        assetData.trim()
                ));
                }
               

                contracts.add(new ContractWrapper(
                    contractName,
                    null,  
                    null, 
                    null,  
                    assetDesc.trim(),
                    assetData.trim()
                ));
            }
        } 
        system.debug('contracts>>>'+contracts);
    }
     
  public boolean getDisplayDetail()
  {
    return caseLetter.Letter_Type__c != null;   
  }
  
  public PageReference generateLetter()
  {
    PageReference result = ApexPages.currentPage();
    try {
      caseLetter.Letter_Type__c = selectedLetterType;
      caseLetter.Letter_Date__c = System.now();

            if (
                caseLetter.Letter_Type__c == 'AU.PAYOFF.Multiple' || caseLetter.Letter_Type__c == 'NZ.PAYOFF.Multiple')
            {
                getSelectedContracts(activeContracts);
                getSelectedContracts(inactiveContracts);
                caseLetter.Contract_Data__c = JSON.serialize(selectedContractList );
            }
            
            if(caseLetter.Letter_Type__c == 'AU.PAYOFF1' || caseLetter.Letter_Type__c == 'NZ.PAYOFF1'){
              caseLetter.ExpiryDate__c = contracts[0].expirydate;
              caseLetter.Quote_Number__c = Decimal.valueOf(contracts[0].quotenumber);
              caseLetter.Payout_Figure__c = contracts[0].payoutamount;
            }

            if (caseLetter.Letter_Type__c.contains('ID.GuarantorLetter')){
                try {
                    caseLetter.Selected_Guarantor__c = selectedGuarantorId;
                }
                catch (Exception e){
                    this.addMessage(ApexPages.Severity.ERROR, 'Please select a guarantor');
        			return result; 
                }
            }
      getSelected();
      this.selectLetter();
      integer counter = CaseContractCount();
                        //Added by Shravya Channamadhavuni for US_77009 START
            if(caseLetter.Date_Range__c != null)   
            { 
        List<String> dateParts = caseLetter.Date_Range__c.split('/');
        Integer month = Integer.valueOf(dateParts[0]);
        Integer day = Integer.valueOf(dateParts[1]);
        Integer year = Integer.valueOf(dateParts[2]);
        if(string.valueof(year).length() != 4)
            {
                 this.addMessage(ApexPages.Severity.ERROR, Label.Invalid_Date );
                return result;
            }
        }  
                //Added by Shravya Channamadhavuni for US_77009 END

      if(caseLetter.Letter_Type__c == 'None')
      {
        //system.debug('The selected letter is '+caseLetter.Letter_Type__c);
        this.addMessage(ApexPages.Severity.ERROR, Label.Invalid_Letter_Type);
        return result;
      }
      if(counter <=0 && refClass.class__c != '3')
      {
        //system.debug('The counter is '+ counter);
        this.addMessage(ApexPages.Severity.ERROR, Label.Missing_Contracts);
        return result;
      } 
      if(refClass.Class__c == '4' && selectedAssetList != null && selectedAssetList.size() <= 0 )
      {
                this.addMessage(ApexPages.Severity.ERROR, Label.Asset_Error);
                return result;
      }  
         
      //debug('Letter Type in generateLetter()-Before saveResult: '+caseLetter.Letter_Type__c);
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
    caseLetter.Letter_Type__c = selectedLetterType;
    salesforcedocumentlibSfcaserequest.SFCaseRequest request = null;
    //getSelected();
    request = util.getXMLRequest(caseLetter,selectedAssetList);
    request.dwhInstance = [select DWH_Instance__c from EBS_Instance__mdt where developername = 'Case_Letters' WITH SECURITY_ENFORCED].DWH_Instance__c;
    //System.debug('request is ' + request);
    //JTM Changed 09/07/16: Removed WS Security
    //WS_Security__c ws = [SELECT User_Name__c,Password__c, EndPoint__c from WS_Security__c where Name ='WPS' LIMIT 1];
        //System.debug('WS Security is ' + ws.User_Name__c);
    salesforcewebserviceSalesforcerequest.SalesForceRequest_SalesForceRequestHttpPort documentWS = new salesforcewebserviceSalesforcerequest.SalesForceRequest_SalesForceRequestHttpPort();   
    //JTM Changed 09/07/16: Endpoint Modified for Named Credentials
    //documentWS.endpoint_x = Admin_Setting__c.getInstance('WPS URL').text_value__c + '/SalesForceWebServiceWeb/sca/SalesForceRequest';    
    //documentWS.endpoint_x = 'callout:GISDataPower_FPDMiddleware_SB/SalesForceWebServiceWeb/sca/SalesForceRequest';
    //JTM Change 05/01/17: IIB Project ALM 1815
        documentWS.endpoint_x = 'callout:GISDataPower_FPDMiddleware_SB_CaseLetter';
        documentWS.timeout_x = 60000;
   // system.debug('endpoint is: ' + documentWS.endpoint_x);
    //JTM Changed 09/07/16: Removed WS Security Variables
    //String response = documentWS.getCaseLetter(request, ws.User_Name__c, ws.Password__c);
    String response = documentWS.getCaseLetter(request);
    
    String error = toolkit.getError(response);
    //debug('Error ='+error);
    if(error == null) {
      
    String att = toolkit.getAttachment(response);
     // System.debug('Start of Attachment...........');
      //System.debug(att);
     // System.debug('End of Attachment...........');
      saveAttachment(att);
    }
    else
    {
      this.addMessage(ApexPages.Severity.ERROR, 'Error Occured processing the request ['+error+']');
      result = false; 
    }
    return result;
    }
    
    
    private void queryAsset(){
    
        
        for(Asset__c a: [select Id,  Name, Legal_Case_Open__c, Repo_Case_Open__c, Contract_Number__c, Contract_Number__r.Name, Equipment_Type__c, SerialNumber__c, Model__c, Disposition_Date__c, Inventory_Date__c from Asset__c 
                            where Contract_Number__c IN :contractIds AND Asset_Status__c IN ('TERMINATED','EXPIRED','BOOKED') WITH USER_MODE order by Contract_Number__r.Name, Name]){
            assetwrapper aw = new assetwrapper(a);
            aList.add(aw); 
        
                                }
        
        if(aList.isEmpty()){
            this.addMessage(ApexPages.Severity.ERROR, system.label.Missing_Assets);
            return;                 
        }
        total_size = aList.size();
        
     }


    public list<assetwrapper> getActiveList(){
       // system.debug('calling aList'+aList);
        return generateList(currPageActive, aList);
    }

    
    list<assetwrapper> generateList(integer cp, list<assetwrapper> al){
            list<assetwrapper> listDisplay = new list<assetwrapper>();
        try{
            integer startRec = ((cp - 1) * list_size);
            integer endRec = ((cp - 1) * list_size) + list_size; 

            if(endRec > al.size())
                endRec = al.size();

            for(integer i = startRec; i < endRec; i++){
                listDisplay.add(al.get(i));
            }
            return listDisplay;
        }catch(Exception e){
            return listDisplay;
        }       
    }
    
    public List<ContractWrapper> getActiveContractList(){
        return generateContractList(activePageNumber, activeContracts);
    }
     public List<ContractWrapper> getInactiveContractList(){
        return generateContractList(inactivePageNumber, inactiveContracts);
    }

    List<ContractWrapper> generateContractList(Integer cp, List<ContractWrapper> al){
            List<ContractWrapper> listDisplay = new List<ContractWrapper>();
        try{
            Integer startRec = ((cp - 1) * PAGE_SIZE);
            Integer endRec = ((cp - 1) * PAGE_SIZE) + PAGE_SIZE;

            if(endRec > al.size())
                endRec = al.size();

            for(Integer i = startRec; i < endRec; i++){
                listDisplay.add(al.get(i));
            }
            return listDisplay;
        }catch(Exception e){
            return listDisplay;
        }       
    }

    public void sortByField(){
     String tmpCol = ApexPages.currentPage().getParameters().get('srtColumn');
     String tmpDir = ApexPages.currentPage().getParameters().get('srtDir');
     sortExpression = (tmpCol != NULL)? tmpCol:'TotalPastDue';
     sortDirection = (tmpDir != NULL)? tmpDir:'ASC';
     sortExp = sortExpression;
     sortDir = sortDirection;
     aList.sort();
    } 
    
     public PageReference Beginning() { 
        selectAllActive=false;
        currPageActive=1;
        return null;   
    }    

    public PageReference Previous() { 
        selectAllActive=false;
        currPageActive--;
        return null;   
    }    
    public PageReference Next() { 
        selectAllActive=false;
        currPageActive++;
        return null;   
    }    

    public PageReference End() { 
        selectAllActive=false;
        currPageActive = (totalActive/list_size) + ((math.mod(totalActive, list_size) == 0)? 0:1);
        return null;   
    }       

    public Boolean getDisablePrevious() {       
        //this will disable the previous and beginning buttons      
        return (currPageActive == 1); 
    }    

    public Boolean getDisableNext() { //this will disable the next and end buttons      
        return ((currPageActive * list_size) >= totalActive); 
    }   

    public Integer getPageNumber() {      
        return currPageActive;   
    }    

    public Integer getTotalPages() {           
        return totalActive/list_size + ((math.mod(totalActive, list_size) == 0)? 0:1);
    }

    
    private void getSelected(){
        selectedAssetList.clear();
        for(assetwrapper awrapper: aList){
            if(awrapper.selected == true)
                selectedAssetList.add(awrapper.asset);
        }
    }

    public Integer getActivePageNumber() {
      return activePageNumber;
    }

    public Integer getInactivePageNumber() {
      return inactivePageNumber;
    }

    public Integer getTotalPagesActive() {
      return (Integer)Math.ceil((Decimal)activeContracts.size() / PAGE_SIZE);
    }

    public Integer getTotalPagesInactive() {
      return (Integer)Math.ceil((Decimal)inactiveContracts.size() / PAGE_SIZE);
    }

    public Boolean getDisablePreviousActive() {
      return activePageNumber <= 1;
    }

    public Boolean getDisablePreviousInactive() {
      return inactivePageNumber <= 1;
    }

    public Boolean getDisableNextActive() {
      return activePageNumber >= getTotalPagesActive();
    }

    public Boolean getDisableNextInactive() {
      return inactivePageNumber >= getTotalPagesInactive();
    }

    public PageReference BeginningContracts() {
        selectAllContract = false;
        
        if(currentTable == 'activeContracts') {
            activePageNumber = 1;
        } else if(currentTable == 'inactiveContracts') {
            inactivePageNumber = 1;
        }
        
        return null;
    }
    
    public PageReference PreviousContracts() {
        selectAllContract = false;
        
        if(currentTable == 'activeContracts') {
            if(activePageNumber > 1) {
                activePageNumber--;
            }
        } else if(currentTable == 'inactiveContracts') {
            if(inactivePageNumber > 1) {
                inactivePageNumber--;
            }
        }
        return null;
    }
    
    public PageReference NextContracts() {
        selectAllContract = false;
        
        if(currentTable == 'activeContracts') {
            if(activePageNumber < getTotalPagesActive()) {
                activePageNumber++;
            }
        } else if(currentTable == 'inactiveContracts') {
            if(inactivePageNumber < getTotalPagesInactive()) {
                inactivePageNumber++;
            }
        }
        return null;
    }

    public PageReference EndContracts() {
        selectAllContract = false;
        
        if(currentTable == 'activeContracts') {
            activePageNumber = getTotalPagesActive();
        } else if(currentTable == 'inactiveContracts') {
            inactivePageNumber = getTotalPagesInactive();
        }
        return null;
    }

  public void saveAttachment(String att)
  {
  //  system.debug ('the respond string length is: ' + att.length());
    Blob data = EncodingUtil.base64Decode(att);
  //  system.debug ('the respond blob size is: ' + data.size());
    SB_Case_Letter__c letterObj = new SB_Case_Letter__c();
    letterObj.Name = caseletter.Letter_Type__c;
    letterObj.Case__c = caseLetter.Case__c;
    letterObj.Letter_Type__c =  caseLetter.Letter_Type__c;
    letterObj.Selected_Guarantor__c = caseLetter.Selected_Guarantor__c;	
    letterObj.Letter_Date__c = caseLetter.Letter_Date__c;
    if(Schema.sObjectType.SB_Case_Letter__c.isCreateable())
      insert as user letterObj;      
    Attachment attachment = new Attachment();
    attachment.Body = data;
    attachment.Name = caseLetter.Letter_Type__c+'.pdf';
    attachment.ContentType = 'application/pdf';
    attachment.IsPrivate = false;
    attachment.ParentId = letterObj.Id;
    if(Schema.sObjectType.Attachment.isCreateable())
      insert as user attachment;
  }
  
  private void addMessage(ApexPages.Severity severity,String message)
  {
    ApexPages.Message myMsg = new ApexPages.Message(severity,message);                     
    ApexPages.addMessage(myMsg);
  }
  
   public void selectLetter()
    {
        try{
      alist.clear();
     // system.debug ('selected letter = ' + selectedLetterType);
      //refClass = [select Name, class__c, Letter_Code__c, Manual_Fields__c,Manual_Fields_Type__c  from SB_Ref_Table__c where Name =: selectedLetterType limit 1];
      refClass = [select Letter_Name__c, class__c, Letter_Code__c, Manual_Fields__c  from Letter_Reference_Table__mdt where Letter_Name__c=: selectedLetterType WITH USER_MODE limit 1];
    //  system.debug('manual field type ' + refClass.Manual_Fields__c);
      if (refClass!= null && refClass.class__c == '4')
            {
                
                queryAsset();
                
            }
       
        }
    catch(exception e){
      this.addMessage(ApexPages.Severity.ERROR, e.getMessage());
    }
    //system.debug ('Selected Ref Class Letter = ' + refClass.Name);
   // system.debug ('Selected Ref Class Letter = ' + refClass.Letter_Name__c);
    } 
  
  public List<SelectOption> getLetterType()
  {
    List<SelectOption> result = new List<SelectOption>();
    result.add(new SelectOption('None','--None--'));
    string source = this.CaseSource(caseLetter.Case__c);
    Schema.DescribeFieldResult fieldResult = SB_Case_Letter__c.Letter_Type__c.getDescribe();
    List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
    for(Schema.PicklistEntry p : ple)
    {
        //Modified by Shravya C for US_31997 start
         if(source == 'AUS')
        {
           if(p.getValue().startsWith('AUS') || p.getValue().startsWith('JP'))
            {
                result.add(new SelectOption(p.getValue(), p.getLabel()));
            }  
        }
         //Modified by Shravya C for US_31997 end
        /*Modified by Asha K as part of ALM 3552 - --START*/
        if(source == 'Anzi')
        {
            if(p.getValue().startsWith('ID.')|| p.getValue().contains('CM')|| p.getValue().startsWith('CP') || p.getValue().startsWith('JP'))
            {
                result.add(new SelectOption(p.getValue(), p.getLabel()));
               // system.debug('picklist from if(ANZI - Record):' + result);
            }   
        }
        else if(source == 'NZ')
        {
             if(p.getValue().startsWith('NZ.') || p.getValue().startsWith('JP'))
            {
                result.add(new SelectOption(p.getValue(), p.getLabel()));
               // system.debug('picklist from if(NZ - Record):' + result);
            } 
        }
        else if(source == 'AU')
        {
             if(p.getValue().startsWith('AU') || p.getValue().startsWith('JP'))
            {
                result.add(new SelectOption(p.getValue(), p.getLabel()));
               // system.debug('picklist from if(AU - Record):' + result);
            } 
        }
        /*Modified by Asha K as part of ALM 3552 - --END*/
        //1722
            else if(source == 'NA')
            {
              //if(p.getValue().startsWith('US') || p.getValue().startsWith('Ca') || p.getValue().startsWith('CF') || p.getValue().startsWith('CM')|| p.getValue().startsWith('CP'))
              //Modified by Shravya C for US_31997
                if(((p.getValue().startsWith('ZA') || p.getValue().startsWith('AUS') || p.getValue().startsWith('US') || p.getValue().startsWith('C') || p.getValue().Contains('Repo')||p.getValue().startsWith('MX')) && (!p.getValue().startsWith('CL'))) || p.getValue().startsWith('JP'))
                {
              result.add(new SelectOption(p.getValue(), p.getLabel()));
               // system.debug('picklist from if(NA - Record):' + result);
              }   
            }
            //1722
           //2702_03_04_05 start
           else if(source == 'PandC')
           {
                if(p.getValue().startsWith('PE') || p.getValue().startsWith('CL') ||  p.getValue().startsWith('AR') || p.getValue().startsWith('JP'))
                {
              result.add(new SelectOption(p.getValue(), p.getLabel()));
               // system.debug('picklist from if(PeruandChile - Record):' + result);
              }  
           }
           //2702_03_04_05 end
           
          //3685 ALM Starts
          else if(source == 'PMC')
           {
                if(p.getValue().startsWith('Panama')|| p.getValue().startsWith('Colombia')|| p.getValue().startsWith('Mexico') || p.getValue().startsWith('JP'))
                {
              result.add(new SelectOption(p.getValue(), p.getLabel()));
              //  system.debug('picklist from if(Panama/Colombia/mexico - Record):' + result);
              }  
           }
           //3685 ALM Ends
            // else if(source == 'JP')
            // {
            //         if(p.getValue().startsWith('JP'))
            //     {
            //         result.add(new SelectOption(p.getValue(), p.getLabel()));
            //         // system.debug('picklist from if(AU - Record):' + result);
            //     } 
            // }
            else if (source == 'other')
            {
                if(p.getValue().contains('CMF') || p.getValue().startsWith('CP') || p.getValue().startsWith('ZA'))
                {
        result.add(new SelectOption(p.getValue(), p.getValue()));
       // system.debug('picklist from else of the picklist sections'+result);
                }
            }
        }
    //system.debug('Final results from the picklist sections'+result);
    return result;
  }
  
   public List<SelectOption> getGuarantors(){
    List<SelectOption> result = new List<SelectOption>();
    Set<Guarantors__c> guarantors = new Set<Guarantors__c>([SELECT Id, Guarantor_Name__c FROM Guarantors__c WHERE Contract_Number__c IN :contractIds WITH USER_MODE]);
    Set<String> names = new Set<String>();
    result.add(new SelectOption('None','--None--'));
    for(Guarantors__c g : guarantors){
       if(!names.contains(g.Guarantor_Name__c)){
        names.add(g.Guarantor_Name__c);
        result.add(new SelectOption(g.Id,g.Guarantor_Name__c));
      }
    }
    return result;
  }
    
  public List<CaseLetterVO> getLetterList()
  {
    List<CaseLetterVO> result = new List<CaseLetterVO>();
    letterList.clear();
    if(caseLetter.Case__c != null)
    {
      String caseId = caseLetter.case__c;
      letterList = [select Id, toLabel(Letter_Type__c), Letter_Date__c, createddate,(select Id from Attachments)
              from SB_Case_Letter__c where SB_Case_Letter__c.Case__c =:caseId WITH SECURITY_ENFORCED
              order by createddate desc] ; 
              
      if(letterList.size()!=0){
        String userName = UserInfo.getUserName();
        for(User useri : [Select Id, TimeZoneSidKey from User where Username = : userName WITH SECURITY_ENFORCED limit 1] ) {
          userTimeZone = useri.TimeZoneSidKey ;
        }
      }   
    }
              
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
    return result;
  }
  
  public Boolean getContainsLetterList()
  {
    return ([SELECT count() FROM SB_Case_Letter__c WHERE Case__c =: caseLetter.Case__c WITH USER_MODE] > 0);
    /*List<SB_Case_Letter__c> result = new List<SB_Case_Letter__c>();
    if(SB_Case_Letter__c.Case__c != null)
    {
      String caseId = caseLetter.Case__c;
      result = [select ID,toLabel(Letter_Type__c),Letter_Date__c from SB_Case_Letter__c where SB_Case_Letter__c.Case__c =:caseId];
    }
    return result.size() > 0;*/
  }
  
  public PageReference GoToCase(){
    gotocase = caseLetter.Case__c;
    pagereference p1 = new PageReference('/' + gotocase); 
    p1.setRedirect(true);
    return p1;
  }
  
  public class CaseLetterVO
  {
    public SB_Case_Letter__c letter {get;set;}
    public String attId {get;set;}
    public String link {get; set;}
  }
  
  public integer CaseContractCount(){
    integer counter;
    counter = [select count() from CaseContract__c where Case__c =: Caseletter.Case__c WITH USER_MODE];
    return counter;
  }
        private String CaseSource (String CaseId)
        {   
       // system.debug('Inside CaseSource()');
        string result = null;
        try {
            String Casei = CaseId;
          //  system.debug('Caseid is ' + Casei);
            Case CaseObj = [select Source_Database__c from Case where id=:Casei WITH SECURITY_ENFORCED];
            String source = null;
            if(CaseObj != null && CaseObj.Source_Database__c != null)
            {
            source = CaseObj.Source_Database__c; 
            }
           // system.debug('source string = ' + source);
            /*Modified by Asha K as part of ALM 3552 - --START*/
            if (source.startsWith('ID_') )
            {
            result = 'Anzi';
            }
            else if (source.startsWith('AU_'))
            {
            result = 'AU';
            }
            else if (source.startsWith('NZ_'))
            {
            result = 'NZ';
            }
            /*Modified by Asha K as part of ALM 3552 - --END*/
            //1722
            else if (source.startsWith('CA') || source.startsWith('US') || source.startsWith('TSYS') || source.startsWith('FCC'))
            {
            result = 'NA';
            }
            //1722
            //2702_03_04_05 start
            else if (source.startsWith('CL_') || source.startsWith('PE_'))
            {
                result = 'PandC' ; //Peru and Chile
            } 
            //2702_03_04_05 end
            
            else if (source.startsWith('PA_')|| source.startsWith('CO_')|| source.startsWith('MX_') )
            {
                result = 'PMC' ; //Panama/Mexico/Columbia 
            } 
             //Modified by Shravya C for US_31997 start
            else if(source.startsWith('FISV_AU'))
            {
                result = 'AUS';
            }
            // else if(source.startsWith('JP'))
            // {
            //     result = 'JP';
            // }
            //Modified by Shravya C for US_31997 end
            else { result = 'other'; }
            }
        catch(Exception e)
            {
            System.debug(e);
            }
        //system.debug('Result of contractSource()'+result);
        return result;  
        }
        
        
        public class assetwrapper implements comparable{
        public Asset__c asset{get; set;}
        public Boolean selected {get; set;}
        public assetwrapper(Asset__c a){
            asset = a;
            selected = false;
        }
        
          public Integer compareTo(Object phw){    
            assetwrapper ph = (assetwrapper)phw;
            try{
                if(sortExpression == 'ContractName'){
                   String oldVal = (ph.asset.Contract_Number__c == NULL)? '0':ph.asset.Contract_Number__c;
                   String newVal = (asset.Contract_Number__c == NULL)? '0':asset.Contract_Number__c;
                   return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                //   return 0;
                }
                else if(sortExpression == 'AssetName'){
                   String oldVal = (ph.asset.Name == NULL)? '0':ph.asset.Name;
                   String newVal = (asset.Name == NULL)? '0':asset.Name ;
                   return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                 //  return 0;
                }
                else if(sortExpression == 'AssetType'){
                   String oldVal = (ph.asset.Equipment_Type__c== NULL)? '0':ph.asset.Equipment_Type__c;
                   String newVal = (asset.Equipment_Type__c == NULL)? '0':asset.Equipment_Type__c ;
                   return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                   //return 0;
                }
                else if(sortExpression == 'SerialNumber'){
                   String oldVal = (ph.asset.SerialNumber__c == NULL)? '0':ph.asset.SerialNumber__c;
                   String newVal = (asset.SerialNumber__c == NULL)? '0':asset.SerialNumber__c ;
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                    //return 0;
                }
                else if(sortExpression == 'AssetModel'){
                   String oldVal = (ph.asset.Model__c == NULL)? '0':ph.asset.Model__c;
                   String newVal = (asset.Model__c == NULL)? '0':asset.Model__c ;
                   return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                   //return 0;
                }              
             
            }catch(Exception e){
                return 0;
            }
              
           return 0;
         
      }
}
    public class ContractWrapper {
        public String ContractNumber { get; set; }
        public Date expirydate { get; set; }
        public String quotenumber { get; set; }
        public Decimal payoutamount { get; set; }
        public String assetvinserialdes { get; set; }
        public String assetdata {get; set;}
        public Boolean selected {get; set;}
        
        public ContractWrapper(String c, Date e, String q, Decimal p, String a, String d) {
            ContractNumber = c;
            expirydate = e;
            quotenumber = q;
            payoutamount = p;
            assetvinserialdes = a;
            assetdata = d;
            selected = false;
        }
    }
    @AuraEnabled(cacheable=true)
    public static List<Asset__c> getContractAssetNumbers(Id caseId)
    {
        List<Id> contractIds = new List<Id>();
        for(CaseContract__c caseCont:[select Contract__r.Id FROM CaseContract__c WHERE Case__c=:caseId WITH USER_MODE])
        {
            contractIds.add(caseCont.Contract__r.Id);
        }
        //return [select Contract__r.Id ,Contract__r.Name FROM CaseContract__c WHERE Case__c=:caseId WITH USER_MODE];
        return [SELECT Id,Name,Contract_Number__r.Name , Year__c ,VIN__c ,SerialNumber__c,Contract_Number__r.Id  FROM Asset__c WHERE Contract_Number__r.Id IN:contractIds WITH USER_MODE];
    }

    private void getSelectedContracts(List<ContractWrapper> contracts){
        for(ContractWrapper c: contracts){
            if(c.selected == true){
                selectedContractList.add(c);
                }
        }
    }
    
}