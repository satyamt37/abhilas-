public with sharing class SB_AccountLetterController {
  
    private SB_Account_Letter__c acctLetter = null;
    private List<SB_Account_Letter__c> letterList = new List<SB_Account_Letter__c>();
    private SB_AccountLetterUtil util = new SB_AccountLetterUtil();
    private SB_Utility toolkit = new SB_Utility();
    public String selectedLetterType {get;set;}
    public String gotoacct{get;set;}
    public String userTimeZone{get;set;}
    public DateTime createdDate{get;set;} 
    public String attLink {get; set;}
    public boolean isMonthlyAudit {get; set;}
    public Boolean flag;
    public Letter_Reference_Table__mdt refClass {get; set;}
    public Set<id> allcontractIds ;
    
    static final integer list_size=10; //sets the page size or number of rows   
    integer total_asset_size = 1;
    integer total_contract_size=1;
    
    public static String sortExpression {get; set;}
    public static String sortDirection {get; set;}
    public String sortExp {get; set;}
    public String sortDir {get; set;}
    
    public list<assetwrapper> aList = new list<assetwrapper>();
    list<Asset__c> assetList = new list<Asset__c>();
    list<Asset__c> selectedAssetList = new list<Asset__c>();
    integer currentPageAsset = 1;
    public boolean selectAllAsset{get;set;}
    
    public list<contractwrapper> cList = new list<contractwrapper>();
    //Newly added for MED
    public list<Guarantorswrapper> gList = new list<Guarantorswrapper>();
    list<Guarantors__c> selectedGuarantorsList = new list<Guarantors__c>();
    public boolean selectAllGuarantors{get;set;}
    integer currentPageGuarantor = 1;
    integer total_guarantor_size=1;
    public Set<id> allguarantorIds ;
    
    public list<contractwrapper1> inactiveList = new list<contractwrapper1>();
   // list<Contract_c__c> contractList = new list<Contract_c__c>();
    list<Contract_c__c> selectedcontractList = new list<Contract_c__c>();
    integer currentPageContract = 1;
    integer currPageInactive=1;
    public boolean selectAllInactive{get;set;}
    integer totalInactive=1;
    public boolean selectAllContract{get;set;}
    
    
    
    public SB_AccountLetterController(ApexPages.StandardController controller)
    {
        acctLetter = (SB_Account_Letter__c) controller.getRecord();
        attLink = Admin_Setting__c.getInstance('Att URL').text_value__c;
        allcontractIds  = new Set<Id>();
        //Added For MED
        allguarantorIds = new Set<Id>();
    }
    
    public boolean getDisplayDetail() 
    {
        return acctLetter.Letter_Type__c != null;   
    }
    
    public PageReference generateLetter()
    {
        PageReference result = ApexPages.currentPage();
        try {
            refClass = [select developername,masterlabel,Letter_Name__c, Class__c,Is_audit__c, Letter_Code__c, Country_Code__c, Company_Code__c, Letter_Description__c, Manual_Fields__c
                        from Letter_Reference_Table__mdt where Letter_Name__c =: selectedLetterType WITH USER_MODE limit 1 ];
            system.debug('force ref class selection: ' + refClass.Class__c);
            acctLetter.Letter_Type__c = selectedLetterType;
            system.debug('Letter Type in generateLetter()-Entered try: '+acctLetter.Letter_Type__c);
            system.debug ('you made it here');
            getSelectedAsset();
            getSelectedContract();
            getInactiveSelectedContract();
            getSelectedGuarantor(); // MED SV2 Changes
                
            system.debug ('and also here');
            
            if(acctLetter.Letter_Type__c == 'None')
            {
                system.debug('The selected letter is '+acctLetter.Letter_Type__c);
                this.addMessage(ApexPages.Severity.ERROR, Label.Invalid_Letter_Type);
                return result;
            }
            
            isMonthlyAudit = validateType();
            //system.debug('ref class = ' + refClass.Class__c);
                        
            if(isMonthlyAudit == true && (acctLetter.Audit_Date__c > system.today() || acctLetter.Audit_Date__c == null)){
                system.debug('The selected letter is '+acctLetter.Letter_Type__c);
                this.addMessage(ApexPages.Severity.ERROR, Label.Invalid_Audit_Date);
                return result;
            }
            system.debug('selected Asset list = ' + selectedAssetList);
            if(refClass.Class__c == '2' && (selectedAssetList.isEmpty() && !aList.isEmpty()))
            {
                this.addMessage(ApexPages.Severity.ERROR, Label.Asset_Error);
                return result;
            }
            //2942 starts
            system.debug('+++selectedAssetList'+selectedAssetList);
              system.debug('++++AssetList'+aList);
                system.debug('+++refClass.Letter_Code__c'+refClass.Letter_Code__c);
             //Modified by shravya Channamadhavuni for US 70999   
             if((refClass.class__c== '8' || (refClass.class__c== '3' && refClass.Manual_Fields__c == 'MED')) && (selectedAssetList.isEmpty() && (!aList.isEmpty() || !aList.isEmpty())))
             {
             this.addMessage(ApexPages.Severity.ERROR, Label.Asset_Error);
                return result;
             }
              //Modified by shravya Channamadhavuni for US 70999
             if((refClass.class__c== '8' || (refClass.class__c== '3' && refClass.Manual_Fields__c == 'MED')) && (selectedContractList == null || selectedContractList.size() <= 0))
             {
                this.addMessage(ApexPages.Severity.ERROR, Label.Please_select_at_least_one_contract);
                return result;
            }
            //2942 ends
            
           // if(refClass.Letter_Code__c =='USACCREPOSLTR'  && (selectedContractList == null || selectedContractList.size() <= 0))//commented for ALM_2272
           if(refClass.class__c== '7' && (selectedContractList == null || selectedContractList.size() <= 0)) // ALM_2272 change
            {
                this.addMessage(ApexPages.Severity.ERROR, Label.Please_select_at_least_one_contract);
                return result;
            }
            //Added for MED
                
            /* if(refClass.class__c== '9'  && (selectedGuarantorsList == null || selectedGuarantorsList.size() <= 0))
            {
               this.addMessage(ApexPages.Severity.ERROR, Label.Select_Guarantors);
                return result;
               
            }*/
            
             for(Guarantorswrapper g : gList){
                  system.debug('++++GuarentorsList'+g);
               }
            
            system.debug('Letter Type in generateLetter()-Before saveResult: '+acctLetter.Letter_Type__c);
            Boolean saveResult;
            if(refClass.class__c== '10'){
                saveResult = saveAccountLetter();
            }else{
                saveResult = saveLetter();
            }
            if(saveResult) {
                result.setRedirect(true);               
            }
        }
        catch(Exception e)
        {
            this.addMessage(ApexPages.Severity.ERROR, e.getMessage());
        }
        system.debug('**result**'+result);
        return result;
       
    }
    
     @TestVisible
    private Boolean saveAccountLetter()
    {
        Boolean result = true;
        List<Account> lstAccount = new List<Account>();
         if(acctLetter.Account__c !=null){
           lstAccount = [select Name, Id, BillingStreet, BillingCity, BillingState, BillingPostalCode, BillingCountry,AccountNumber, CurrencyIsoCode,CCAN__c, SOURCE__c, Direct_Debit__c from Account 
                         where Id =:acctLetter.Account__c WITH SECURITY_ENFORCED ];
        }
        GC_CA_AccountTaxInformation accountTaxInfo = new GC_CA_AccountTaxInformation();
        String docId = accountTaxInfo.getTaxInfoLetter(refClass.masterlabel,lstAccount[0]); 
        Document cd = [SELECT Id, Body FROM Document WHERE Id =: docId WITH USER_MODE];
        //String pdfString = cd.Body.toString();
        String pdfString = EncodingUtil.base64Encode(cd.Body);
        saveAttachment(pdfString);
        return result;
    }
    @TestVisible
    private Boolean saveLetter()
    {
        Boolean result = true;
        acctLetter.Letter_Type__c = selectedLetterType;
        salesforcerequestdocumentSfaccountreque.SFAccountRequest request = null;
        system.debug('contract list is'+selectedcontractList+' &  acctLetter'+acctLetter);
        system.debug('Asset list is'+selectedAssetList+'& refClass'+refClass);
        system.debug('contract list is'+selectedcontractList.size()+' &  acctLetter'+acctLetter);
        system.debug('Guarantor list is'+selectedGuarantorsList.size()+' &  acctLetter'+acctLetter);
        system.debug('Guarantor list is'+selectedGuarantorsList);
      
        
        request = util.getXMLRequest(acctLetter, refClass, selectedAssetList,selectedcontractList);
        request.dwhInstance = [select DWH_Instance__c from EBS_Instance__mdt where developername = 'Account_Letters' WITH SECURITY_ENFORCED].DWH_Instance__c;
        request.ebsInstance = [select EBS_Instance__c from EBS_Instance__mdt where developername = 'Account_Letters' WITH SECURITY_ENFORCED].EBS_Instance__c; // Added EBS instance for having it dynamically pointed - SM 03/13
        System.debug('request is ' + request);
        //JTM Changed 09/07/16: Resourceoved WS Security
        //WS_Security__c ws = [SELECT User_Name__c,Password__c, EndPoint__c from WS_Security__c where Name ='WPS' LIMIT 1];
        //System.debug('WS Security is ' + ws.User_Name__c);
        salesforcewebserviceSalesforcerequest.SalesForceRequest_SalesForceRequestHttpPort documentWS = new salesforcewebserviceSalesforcerequest.SalesForceRequest_SalesForceRequestHttpPort();   
        //JTM Changed 09/07/16: Endpoint Modified for Named Credentials
        //documentWS.endpoint_x = Admin_Setting__c.getInstance('WPS URL').text_value__c + '/SalesForceWebServiceWeb/sca/SalesForceRequest';    
        //documentWS.endpoint_x = 'callout:GISDataPower_FPDMiddleware_SB/SalesForceWebServiceWeb/sca/SalesForceRequest';
        //JTM Change 05/01/17: IIB Project ALM 1815
        documentWS.endpoint_x = 'callout:GISDataPower_FPDMiddleware_SB_AccountLetter';
        documentWS.timeout_x = 120000;
        //system.debug('response should be: ' + documentWS.getCaseLetter(request));
        //JTM Changed 09/07/16: Removed WS Security Variables
        //String response = documentWS.getAccountLetter(request, ws.User_Name__c, ws.Password__c);
        String response = documentWS.getAccountLetter(request);
        
        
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
        SB_Account_Letter__c letterObj = new SB_Account_Letter__c();
        if(Schema.SObjectType.SB_Account_Letter__c.fields.Name.isCreateable())
        {
            letterObj.Name = acctLetter.Letter_Type__c;
        }
        else
        {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.FATAL,System.Label.Insufficient_access_for_creating+' name')); // ALM 1899 07/2017
        }
        if(Schema.SObjectType.SB_Account_Letter__c.fields.Account__c.isCreateable())
        {
            letterObj.Account__c = acctLetter.Account__c;
        }
        else
        {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.FATAL,System.Label.Insufficient_access_for_creating+' account__c')); // ALM 1899 07/2017
        }
        if(Schema.SObjectType.SB_Account_Letter__c.fields.Letter_Type__c.isCreateable())
        {
            letterObj.Letter_Type__c =  acctLetter.Letter_Type__c;
        }
        else
        {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.FATAL,System.Label.Insufficient_access_for_creating+' letter_type__c')); // ALM 1899 07/2017
        }
        if(Schema.SObjectType.SB_Account_Letter__c.fields.Letter_Date__c.isCreateable())
        {
            letterObj.Letter_Date__c = System.now();
        }
        else
        {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.FATAL,System.Label.Insufficient_access_for_creating+' letter_date__c')); // ALM 1899 07/2017
        } 
        if(Schema.SObjectType.SB_Account_Letter__c.isCreateable())
        {
            Database.insert(letterObj, AccessLevel.USER_MODE);//insert letterObj; 
        }
        else
        {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.FATAL,System.Label.Insufficient_access_for_creating+' letterObj')); // ALM 1899 07/2017
        }    
        Attachment attachment = new Attachment();
        if(Schema.SObjectType.Attachment.fields.Body.isCreateable())
        {
            attachment.Body = data;
        }
        else
        {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.FATAL,System.Label.Insufficient_access_for_creating+' body')); // ALM 1899 07/2017
        }
        if(Schema.SObjectType.Attachment.fields.Name.isCreateable())
        {
            attachment.Name = acctLetter.Letter_Type__c+'.pdf';
        }
        else
        {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.FATAL,System.Label.Insufficient_access_for_creating+' name')); // ALM 1899 07/2017
        }
        if(Schema.SObjectType.Attachment.fields.ContentType.isCreateable())
        {
            attachment.ContentType = 'application/pdf';
        }
        else
        {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.FATAL,System.Label.Insufficient_access_for_creating+' contentType')); // ALM 1899 07/2017
        } 
        if(Schema.SObjectType.Attachment.fields.IsPrivate.isCreateable())
        {
            attachment.IsPrivate = false;
        }
        else
        {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.FATAL,System.Label.Insufficient_access_for_creating+' isPrivate')); // ALM 1899 07/2017
        }
        if(Schema.SObjectType.Attachment.fields.ParentId.isCreateable())
        {
            attachment.ParentId = letterObj.Id;
        }
        else
        {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.FATAL,System.Label.Insufficient_access_for_creating+' Parentid')); // ALM 1899 07/2017
        }
        if(Schema.SObjectType.Attachment.isCreateable())
        {
            Database.insert(attachment, AccessLevel.USER_MODE);//insert attachment;
        }
        else
        {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.FATAL,System.Label.Insufficient_access_for_creating+' attachment')); // ALM 1899 07/2017
        }    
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
        string source = this.Accountsource(acctLetter.Account__c);//alm_1722
        
        Schema.DescribeFieldResult fieldResult = SB_Account_Letter__c.Letter_Type__c.getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
        for(Schema.PicklistEntry p : ple)
        {
          //Modified by Shravya C for US_31997 start
           if(source == 'AUS')
              {
               if(p.getValue().startsWith('AUS') || p.getValue().startsWith('JP'))
                {
                result.add(new SelectOption(p.getValue(), p.getLabel()));
               // system.debug('picklist from if(ANZI - Record):' + result);
                 }  
             }
         //Modified by Shravya C for US_31997 end
            if(source == 'NA')
            {
                // Under US 35625, added condition to check MX //Modified by Shravya C for US_31997 added AUS
                if(p.getValue().startsWith('AUS') || p.getValue().startsWith('US') ||p.getValue().startsWith('FR')|| p.getValue().startsWith('CA')|| p.getValue().startsWith('Ca') || p.getValue().startsWith('CF') || p.getValue().startsWith('CM')||p.getValue().startsWith('CP') ||p.getValue().startsWith('Final')|| p.getValue().startsWith('Monthly')||p.getValue().startsWith('Lease') || p.getValue().startsWith('Tax') ||p.getValue().startsWith('End')||p.getValue().startsWith('MED')||p.getValue().startsWith('MX') || p.getValue().startsWith('JP'))
                {
                    result.add(new SelectOption(p.getValue(), p.getValue()));
                    //system.debug('picklist from else of the picklist sections Med Changes'+result);
                } 
                //Med Changes
            }
            If(source == 'Anzi')
            {
                if(p.getValue().startsWith('CM')|| p.getValue().startsWith('CP') || p.getValue().startsWith('AU') || p.getValue().startsWith('JP'))
                {
                    result.add(new SelectOption(p.getValue(), p.getValue()));
                    //system.debug('picklist from else of the picklist sections'+result);
                }  
            }
            if(source == 'BR')
            {
                if(p.getValue().startsWith('BR') || p.getValue().startsWith('JP'))
                {
                    result.add(new SelectOption(p.getValue(), p.getLabel()));
                    system.debug('picklist from if(brazilRecord): ' + result);
                } 
            }
            // if(source == 'JP')
            // {
            //     if(p.getValue().startsWith('JP'))
            //     {
            //         result.add(new SelectOption(p.getValue(), p.getLabel()));
            //         system.debug('picklist from if(JapanRecord): ' + result);
            //     } 
            // }            
            
            //US52270
            if(source == 'other')
            {
                if(p.getValue().startsWith('CM')|| p.getValue().startsWith('CP')||p.getValue().startsWith('AE') || p.getValue().startsWith('JP'))
                {
                    result.add(new SelectOption(p.getValue(), p.getValue()));
                    //system.debug('picklist from else of the picklist sections'+result);
                }
            }
        }
      //  system.debug('Final results from the picklist sections'+result);
        return result;
    }
    
    public List<AcctLetterVO> getLetterList()
    {
        List<AcctLetterVO> result = new List<AcctLetterVO>();
        letterList.clear();
        if(acctLetter.Account__c != null)
        {
            String acctId = acctLetter.Account__c;
            letterList = [select Id, toLabel(Letter_Type__c), Letter_Date__c, createddate,(select Id from Attachments)
                          from SB_Account_Letter__c where SB_Account_Letter__c.Account__c =:acctId WITH USER_MODE
                          order by createddate desc] ; 
            
            if(letterList.size()!=0){
                String userName = UserInfo.getUserName();
                for(User useri : [Select Id, TimeZoneSidKey from User where Username = : userName WITH USER_MODE limit 1] ) {
                    userTimeZone = useri.TimeZoneSidKey ;
                }
            }   
        }
        
        for(SB_Account_Letter__c cl:letterList)
        {
            AcctLetterVO vo = new AcctLetterVO();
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
        return ([select count() from SB_Account_Letter__c where Account__c =: acctLetter.Account__c WITH USER_MODE] > 0);
    }
    
    public PageReference GoToAcct(){
        gotoacct = acctLetter.Account__c;
        pagereference p1 = new PageReference('/' + gotoacct); 
        p1.setRedirect(true);
        return p1;
    }
    
    public boolean validateType()
    {
        boolean result = false;
        //SB_Ref_Table__c ref = [select Class__c from SB_Ref_Table__c where Name =: acctletter.Letter_Type__c WITH SECURITY_ENFORCED limit 1];
        system.debug('letter name is ' + acctletter.Letter_Type__c);
        Letter_Reference_Table__mdt ref = [select Class__c from  Letter_Reference_Table__mdt where Letter_Name__c =: acctletter.Letter_Type__c WITH USER_MODE limit 1];
        system.debug('ref class is ' + ref.Class__c);
        if (ref.Class__c != null && ref.Class__c == '1')
        {
            result = true;
        }
        return result;
    }
    
    public class AcctLetterVO
    {
        public SB_Account_Letter__c letter {get;set;}
        public String attId {get;set;}
        public String link {get; set;}
    }
    
    public void selectLetter()
    {
        try{
            system.debug ('selected letter = ' + selectedLetterType);
            refClass = [select Letter_Name__c, Class__c,Is_audit__c, Letter_Code__c, Country_Code__c, Company_Code__c, Letter_Description__c, Manual_Fields__c
                        from Letter_Reference_Table__mdt where Letter_Name__c =: selectedLetterType  WITH USER_MODE limit 1];
            alist.clear();
            inactiveList.clear();
            system.debug('Querycontract'+refClass.class__c);
            //Modified by shravya channamadhavuni for US 70999 start
             if (refClass!= null && refClass.class__c == '3' && refClass.Manual_Fields__c != 'MED')
            {
                 queryAsset();
            }
            //Modified by shravya channamadhavuni for US 70999 end
            //Added by shravya channamadhavuni for US 70999 start
            if (refClass!= null && refClass.class__c == '3' && refClass.Manual_Fields__c == 'MED')
            {
                queryMEDAsset();
                queryContract();
            }
            //Added by shravya channamadhavuni for US 70999 end
            if (refClass!= null && refClass.class__c == '2')
            {
                queryAsset();
            }
         //if (refClass!= null && refClass.Letter_Code__c =='USACCREPOSLTR' && refClass.class__c==NULL) Commented for ALN_2272
            if (refClass!= null && (refClass.class__c== '7'|| refclass.class__c=='8')) //added for ALM_2272
            {
                
                queryContract();
                queryInactiveContract();
            }
              if (refClass!= null && refClass.class__c == '9')
            {
                queryMEDAsset();
                queryContract();
                queryInactiveContract();
                queryMEDGuarantors();
                
            }
            }
        catch(exception e){
            this.addMessage(ApexPages.Severity.ERROR, e.getMessage());
        }
        // system.debug ('Selected Ref Class Letter = ' + refClass.Name);
    }
    
    public class assetwrapper implements Comparable{
        public Asset__c asset{get; set;}
        public Boolean selected {get; set;}
        public assetwrapper(Asset__c a){
            asset = a;
            selected = false;
        }
        public Integer compareTo(Object phw){    
            assetwrapper ph = (assetwrapper)phw;
            try{
                if(sortExpression == 'AssetName'){
                    String oldVal = (ph.asset.Name == NULL)? '0':ph.asset.Name;
                    String newVal = (asset.Name == NULL)? '0':asset.Name ;
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                        //return 0;
                }
                if(sortExpression == 'ContractNo'){
                    String oldVal = (ph.asset.Contract_Number__r.Name == NULL)? '0':ph.asset.Contract_Number__r.Name;
                    String newVal = (asset.Contract_Number__r.Name == NULL)? '0':asset.Contract_Number__r.Name ;
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                       // return 0;
                }
                else if(sortExpression == 'AssetType'){
                    String oldVal = (ph.asset.Equipment_Type__c== NULL)? '0':ph.asset.Equipment_Type__c;
                    String newVal = (asset.Equipment_Type__c == NULL)? '0':asset.Equipment_Type__c ;
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                       // return 0;
                }
                if(sortExpression == 'Description'){
                    String oldVal = (ph.asset.Description__c == NULL)? '0':ph.asset.Description__c;
                    String newVal = (asset.Description__c == NULL)? '0':asset.Description__c ;
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                       // return 0;
                }
                else if(sortExpression == 'SerialNumber'){
                    String oldVal = (ph.asset.SerialNumber__c == NULL)? '0':ph.asset.SerialNumber__c;
                    String newVal = (asset.SerialNumber__c == NULL)? '0':asset.SerialNumber__c ;
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                       // return 0;
                }
                else if(sortExpression == 'AssetModel'){
                    String oldVal = (ph.asset.Model__c == NULL)? '0':ph.asset.Model__c;
                    String newVal = (asset.Model__c == NULL)? '0':asset.Model__c ;
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                       // return 0;
                }
            }catch(Exception e){
                return 0;
            }
            return 0;
        }
    }
    public class contractwrapper implements comparable{
        public Contract_c__c contract{get; set;}
        public Boolean selected {get; set;}       
        
        public contractwrapper(Contract_c__c con){
            contract = con;
            selected = false;           
        }
        
        public Integer compareTo(Object phw){    
            contractwrapper ph = (contractwrapper)phw;
            try{
                if(sortExpression == 'ContractName'){
                    String oldVal = (ph.contract.Name== NULL)? '0':ph.contract.Name;
                    String newVal = (contract.Name == NULL)? '0':contract.Name;
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                       // return 0;
                }
                if(sortExpression == 'TotalPastDue'){
                    decimal oldVal = (ph.contract.Past_Due_Total__c== NULL)? 0:ph.contract.Past_Due_Total__c;
                    decimal newVal = (contract.Past_Due_Total__c == NULL)? 0:contract.Past_Due_Total__c;
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                        //return ((ph.contract.Total_Past_Due__c <> NULL && contract.Total_Past_Due__c <> NULL &&  ph.contract.Total_Past_Due__c < contract.Total_Past_Due__c)? 1:-1);
                       // return 0;
                }
                /*else if(sortExpression == 'RecordType'){
String oldVal = (ph.contract.RecordTypeId == NULL)? 0:ph.contract.RecordTypeId;
String newVal = (contract.RecordTypeId == NULL)? 0:contract.RecordTypeId ;
return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
//return ((ph.contract.Total_Past_Due__c <> NULL && contract.Total_Past_Due__c <> NULL &&  ph.contract.Total_Past_Due__c < contract.Total_Past_Due__c)? 1:-1);
return 0;
}*/
                else if(sortExpression == 'ContractType'){
                    String oldVal = (ph.contract.Contract_Type__c== NULL)? 'Lease Purchase':ph.contract.Contract_Type__c;
                    String newVal = (contract.Contract_Type__c == NULL)? 'Lease Purchase':contract.Contract_Type__c ;
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                        //return ((ph.contract.Contract_Type__c <> NULL && contract.Contract_Type__c <> NULL &&  ph.contract.Contract_Type__c < contract.Contract_Type__c)? 1:-1);
                        //return 0;
                }
                
                else if(sortExpression == 'NextDueDate'){
                    Date oldVal = (ph.contract.Next_Due_Date__c == NULL)? date.newInstance(1900, 1, 31):date.valueof(ph.contract.Next_Due_Date__c);
                    Date newVal = (contract.Next_Due_Date__c == NULL)? date.newInstance(1900, 1, 31):date.valueof(contract.Next_Due_Date__c) ;
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                        //return ((ph.contract.Next_Due_Date__c <> NULL && contract.Next_Due_Date__c <> NULL &&  ph.contract.Next_Due_Date__c < contract.Next_Due_Date__c)? 1:-1);
                       // return 0;
                }
                else if(sortExpression == 'BalanceRemaining'){
                    Decimal oldVal = (ph.contract.Balance_Remaining__c == NULL)? 0:ph.contract.Balance_Remaining__c;
                    Decimal newVal = (contract.Balance_Remaining__c == NULL)? 0:contract.Balance_Remaining__c ;
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                        //return ((ph.contract.Balance_Remaining__c <> NULL && contract.Balance_Remaining__c <> NULL &&  ph.contract.Balance_Remaining__c < contract.Balance_Remaining__c)? 1:-1);
                        //return 0;
                }
                else if(sortExpression == 'ActiveAssets'){
                    Decimal oldVal = (ph.contract.Active_Assets__c == NULL)? 0:ph.contract.Active_Assets__c;
                    Decimal newVal = (contract.Active_Assets__c == NULL)? 0:contract.Active_Assets__c ;
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                        //return ((ph.contract.Active_Assets__c <> NULL && contract.Active_Assets__c <> NULL &&  ph.contract.Active_Assets__c < contract.Active_Assets__c)? 1:-1);
                       // return 0;
                }
                /*else if(sortExpression == 'RepoFlag'){
Boolean oldVal = (ph.contract.Repo_Flag__c == NULL)? true:ph.contract.Repo_Flag__c;
Boolean newVal = (contract.Repo_Flag__c== NULL)? true:contract.Repo_Flag__c;
return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
//return ((ph.contract.Repo_Flag__c<> NULL && contract.Repo_Flag__c<> NULL &&  ph.contract.Repo_Flag__c< contract.Repo_Flag__c)? 1:-1);
return 0;
}*/
                else if(sortExpression == 'TotalPastDue'){
                    Date oldVal = (ph.contract.Past_Due_Total__c== NULL)? date.newInstance(1900, 1, 31):date.valueof(ph.contract.Past_Due_Total__c);
                    Date newVal = (contract.Past_Due_Total__c== NULL)? date.newInstance(1900, 1, 31):date.valueof(contract.Past_Due_Total__c);
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                        //return ((ph.contract.Total_Past_Due__c<> NULL && contract.Total_Past_Due__c<> NULL &&  ph.contract.Total_Past_Due__c< contract.Total_Past_Due__c)? 1:-1);
                       // return 0;
                }
                /* else if(sortExpression == 'ModificationFlag'){
Boolean oldVal = (ph.contract.Mod_Flag__c == NULL)? true:ph.contract.Mod_Flag__c;
Boolean newVal = (contract.Mod_Flag__c== NULL)? true:contract.Mod_Flag__c;
return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
//return ((ph.contract.Mod_Flag__c<> NULL && contract.Mod_Flag__c<> NULL &&  ph.contract.Mod_Flag__c< contract.Mod_Flag__c)? 1:-1);
return 0;
}*/
                
            }catch(Exception e){
                return 0;
            }
            return 0;
        }
    }
    // sortDirection = (sortDirection == NULL)? 'ASC':sortDirection;
    public class contractwrapper1 implements comparable{
        public Contract_c__c contract{get; set;}
        public Boolean selected {get; set;}       
        
        public contractwrapper1(Contract_c__c con){
            contract = con;
            selected = false;           
        }
        
        public Integer compareTo(Object phw){    
            contractwrapper1 ph = (contractwrapper1)phw;
            try{
                if(sortExpression == 'ContractName'){
                    String oldVal = (ph.contract.Name== NULL)? '0':ph.contract.Name;
                    String newVal = (contract.Name == NULL)? '0':contract.Name;
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                       // return 0;
                }
                if(sortExpression == 'TotalPastDue'){
                    decimal oldVal = (ph.contract.Past_Due_Total__c== NULL)? 0:ph.contract.Past_Due_Total__c;
                    decimal newVal = (contract.Past_Due_Total__c == NULL)? 0:contract.Past_Due_Total__c;
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                        //return ((ph.contract.Total_Past_Due__c <> NULL && contract.Total_Past_Due__c <> NULL &&  ph.contract.Total_Past_Due__c < contract.Total_Past_Due__c)? 1:-1);
                       // return 0;
                }
                
                else if(sortExpression == 'ContractType'){
                    String oldVal = (ph.contract.Contract_Type__c== NULL)? 'Lease Purchase':ph.contract.Contract_Type__c;
                    String newVal = (contract.Contract_Type__c == NULL)? 'Lease Purchase':contract.Contract_Type__c ;
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                        //return ((ph.contract.Contract_Type__c <> NULL && contract.Contract_Type__c <> NULL &&  ph.contract.Contract_Type__c < contract.Contract_Type__c)? 1:-1);
                       // return 0;
                }
                
                else if(sortExpression == 'NextDueDate'){
                    Date oldVal = (ph.contract.Next_Due_Date__c == NULL)? date.newInstance(1900, 1, 31):date.valueof(ph.contract.Next_Due_Date__c);
                    Date newVal = (contract.Next_Due_Date__c == NULL)? date.newInstance(1900, 1, 31):date.valueof(contract.Next_Due_Date__c) ;
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                        //return ((ph.contract.Next_Due_Date__c <> NULL && contract.Next_Due_Date__c <> NULL &&  ph.contract.Next_Due_Date__c < contract.Next_Due_Date__c)? 1:-1);
                       // return 0;
                }
                else if(sortExpression == 'BalanceRemaining'){
                    Decimal oldVal = (ph.contract.Balance_Remaining__c == NULL)? 0:ph.contract.Balance_Remaining__c;
                    Decimal newVal = (contract.Balance_Remaining__c == NULL)? 0:contract.Balance_Remaining__c ;
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                        //return ((ph.contract.Balance_Remaining__c <> NULL && contract.Balance_Remaining__c <> NULL &&  ph.contract.Balance_Remaining__c < contract.Balance_Remaining__c)? 1:-1);
                       // return 0;
                }
                else if(sortExpression == 'ActiveAssets'){
                    Decimal oldVal = (ph.contract.Active_Assets__c == NULL)? 0:ph.contract.Active_Assets__c;
                    Decimal newVal = (contract.Active_Assets__c == NULL)? 0:contract.Active_Assets__c ;
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                        //return ((ph.contract.Active_Assets__c <> NULL && contract.Active_Assets__c <> NULL &&  ph.contract.Active_Assets__c < contract.Active_Assets__c)? 1:-1);
                       // return 0;
                }
                
                else if(sortExpression == 'TotalPastDue'){
                    Date oldVal = (ph.contract.Past_Due_Total__c== NULL)? date.newInstance(1900, 1, 31):date.valueof(ph.contract.Past_Due_Total__c);
                    Date newVal = (contract.Past_Due_Total__c== NULL)? date.newInstance(1900, 1, 31):date.valueof(contract.Past_Due_Total__c);
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                        //return ((ph.contract.Total_Past_Due__c<> NULL && contract.Total_Past_Due__c<> NULL &&  ph.contract.Total_Past_Due__c< contract.Total_Past_Due__c)? 1:-1);
                       // return 0;
                }
                /* else if(sortExpression == 'ModificationFlag'){
Boolean oldVal = (ph.contract.Mod_Flag__c == NULL)? true:ph.contract.Mod_Flag__c;
Boolean newVal = (contract.Mod_Flag__c== NULL)? true:contract.Mod_Flag__c;
return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
//return ((ph.contract.Mod_Flag__c<> NULL && contract.Mod_Flag__c<> NULL &&  ph.contract.Mod_Flag__c< contract.Mod_Flag__c)? 1:-1);
return 0;
}*/
                
            }catch(Exception e){
                return 0;
            }
            return 0;
        }
    }
    //Added for MED
     public class Guarantorswrapper implements comparable{
        public Guarantors__c guarantorlist{get; set;}
        public Boolean selected {get; set;}       
        
        public Guarantorswrapper(Guarantors__c gn){
            guarantorlist = gn;
            selected = false;           
        }
        
        public Integer compareTo(Object phw){    
            Guarantorswrapper ph = (Guarantorswrapper)phw;
            try{
                if(sortExpression == 'Guarantor Name'){
                    String oldVal = (ph.guarantorlist.Guarantor_Name__c== NULL)? '0':ph.guarantorlist.Guarantor_Name__c;
                    String newVal = (guarantorlist.Guarantor_Name__c == NULL)? '0':guarantorlist.Guarantor_Name__c;
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                }
                if(sortExpression == 'Guarantor Bill To Address'){
                    String oldVal = (ph.guarantorlist.Guarantor_Bill_To_Address_1__c== NULL)? '0':ph.guarantorlist.Guarantor_Bill_To_Address_1__c;
                    String newVal = (guarantorlist.Guarantor_Bill_To_Address_1__c == NULL)? '0':guarantorlist.Guarantor_Bill_To_Address_1__c;
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                       
                }
                else if(sortExpression == 'Guarantor City'){
                    String oldVal = (ph.guarantorlist.Guarantor_City__c== NULL)? '0':ph.guarantorlist.Guarantor_City__c;
                    String newVal = (guarantorlist.Guarantor_City__c == NULL)? '0':guarantorlist.Guarantor_City__c ;
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                }
                
                else if(sortExpression == 'Guarantor Postal Code'){
                    Date oldVal = (ph.guarantorlist.Guarantor_Postal_Code__c == NULL)? date.newInstance(1900, 1, 31):date.valueof(ph.guarantorlist.Guarantor_Postal_Code__c);
                    Date newVal = (guarantorlist.Guarantor_Postal_Code__c == NULL)? date.newInstance(1900, 1, 31):date.valueof(guarantorlist.Guarantor_Postal_Code__c) ;
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                }
                
                if(sortExpression == 'Contract Number'){
                    String oldVal = (ph.guarantorlist.Contract_Number__r.name == NULL)? '0':ph.guarantorlist.Contract_Number__r.name;
                    String newVal = (guarantorlist.Contract_Number__r.name == NULL)? '0':guarantorlist.Contract_Number__r.name;
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                       // return 0;
                }
								
               }catch(Exception e){
                return 0;
            }
            return 0;
        }
    }

    @testvisible
    //methods for Asset Wrapper
    private void queryAsset(){
        
        list<Contract_c__c> contractIds = [select Id from Contract_c__c where Account__c =: acctLetter.Account__c WITH USER_MODE];
        
        for(Asset__c a: [select Id, Name, Contract_Number__c,Manufacturer__c, Contract_Number__r.Name, Contract_Number__r.Manual_Buyout_Count__c, Equipment_Type__c, SerialNumber__c, 
                         Model__c, Description__c,ASSETDETAILDESCR__c
                         
                         from Asset__c where Contract_Number__c IN: contractIds and Contract_Number__r.Manual_Buyout_Count__c > 0 WITH USER_MODE order by Contract_Number__r.Name]){
                             
                             assetwrapper aw = new assetwrapper(a);
                             
                             aList.add(aw);
                             
                         }
        if(aList.isEmpty()){
            this.addMessage(ApexPages.Severity.ERROR, system.label.Missing_Buyouts);
            return;                 
        }
        total_asset_size = aList.size();
    }
    
    @testvisible
    //methods for Asset Wrapper
    private void queryMEDAsset(){
        
        list<Contract_c__c> contractIds = [select Id from Contract_c__c where Account__c =: acctLetter.Account__c WITH SECURITY_ENFORCED];
        system.debug('Print queryMEDAsset-----'+contractIds);
        for(Asset__c a: [select Id, Name, Contract_Number__c,Manufacturer__c, Contract_Number__r.Name, Contract_Number__r.Manual_Buyout_Count__c, Equipment_Type__c, SerialNumber__c, 
                         Model__c, Description__c,ASSETDETAILDESCR__c
                         
                         from Asset__c where Contract_Number__c IN: contractIds WITH SECURITY_ENFORCED order by Contract_Number__r.Name]){
                             
                             assetwrapper aw = new assetwrapper(a);
                             
                             aList.add(aw);
                             
                         }
        if(aList.isEmpty()){
            this.addMessage(ApexPages.Severity.ERROR, system.label.Missing_Buyouts);
            return;                 
        }
        total_asset_size = aList.size();
    }
    
    public void queryMEDGuarantors(){
        
        list<Contract_c__c> contractIds = [select Id from Contract_c__c where Account__c =: acctLetter.Account__c WITH SECURITY_ENFORCED];
        system.debug('Print contractIds Guarantors__c-----'+contractIds);
        for(Guarantors__c g : [SELECT id,Guarantor_Name__c,Guarantor_Bill_To_Address_1__c,Guarantor_City__c,Guarantor_Postal_Code__c,Contract_Number__r.name,Account_Name__c from Guarantors__c
                              WHERE Contract_Number__c IN: contractIds WITH SECURITY_ENFORCED]){
                                  system.debug('Print g Guarantors__c ----->'+g);
            Guarantorswrapper gw=new Guarantorswrapper(g);
                                  gList.add(gw);
        }
      system.debug('Print gList Guarantors__c-----'+gList);
       total_guarantor_size = gList.size();
    }
    
    public pagereference searchAsset(){
    
     allcontractIds = new Set<id>();
       getSelectedContract();
       getInactiveSelectedContract();
       getSelectedGuarantor(); 
       System.debug('allcontractIds'+allcontractIds);       
       if(allcontractIds.isEmpty()){
       
           ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.FATAL,'Please choose an Contracts')); 
       
                return null;
       }
       
       
       queryAssetforcontracts();
       
           
       return null;
    }
     //Added for MED
    public pagereference searchGuarantors(){
    allcontractIds = new Set<id>();
    allguarantorIds = new Set<id>();
    getSelectedContract();
    getInactiveSelectedContract();
    getSelectedGuarantor();
        //System.debug('allcontractIds'+allcontractIds);
    if(allguarantorIds.isEmpty()){
       
           ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.FATAL,'Please choose an Guarantors')); 
       
                return null;
       }
        
       queryGuarantorsforcontracts();
           
       return null;
        
    }
     //methods for Asset Wrapper
     @TestVisible
    private void queryAssetforcontracts(){
        
       aList = new List<SB_AccountLetterController.assetwrapper>();
       
        for(Asset__c a: [select Id, Name, Contract_Number__c,Manufacturer__c, Contract_Number__r.Name, Contract_Number__r.Manual_Buyout_Count__c, Equipment_Type__c, SerialNumber__c, 
                         Model__c, Description__c,ASSETDETAILDESCR__c
                         
                         from Asset__c where Contract_Number__c IN: allcontractIds WITH USER_MODE order by Contract_Number__r.Name]){
                             
                             assetwrapper aw = new assetwrapper(a);
                             
                             aList.add(aw);
                             
                         }
        if(aList.isEmpty()){
            this.addMessage(ApexPages.Severity.ERROR, system.label.Missing_Assets);
            return;                 
        }
        total_asset_size = aList.size();
    }
    
    
    public list<assetwrapper> getAssetList(){
       return generateAssetList(currentPageAsset, aList);
    }

    
    list<assetwrapper> generateAssetList(integer cp, list<assetwrapper> al){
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
    
    public void sortAssetByField(){
        String tmpCol = ApexPages.currentPage().getParameters().get('srtColumn');
        String tmpDir = ApexPages.currentPage().getParameters().get('srtDir');
        sortExpression = (tmpCol != NULL)? tmpCol:'ContractNo';
        sortDirection = (tmpDir != NULL)? tmpDir:'ASC';
        sortExp = sortExpression;
        sortDir = sortDirection;
        aList.sort();
    }
    
    public PageReference BeginningAsset() { 
        selectAllAsset = false;
        currentPageAsset = 1;
        return null;   
    }
    
    public PageReference PreviousAsset() { 
        selectAllAsset = false;
        currentPageAsset --;
        return null;
    }
    
    public PageReference NextAsset() {
        selectAllAsset = false;
        currentPageAsset ++;
        return null;
    }    
    
    public PageReference EndAsset() { 
        selectAllAsset = false;
        currentPageAsset = (total_asset_size/list_size) + ((math.mod(total_asset_size, list_size) == 0)? 0:1);
        return null;   
    }
    
    public Boolean getDisablePreviousAsset() {
        //this will disable the previous and beginning buttons      
        return (currentPageAsset == 1); 
    }
    
    public Boolean getDisableNextAsset() { //this will disable the next and end buttons      
        return ((currentPageAsset * list_size) >= total_asset_size); 
    }
    
    public Integer getPageNumberAsset() {      
        return currentPageAsset;   
    }
    
    public Integer getTotalPagesAsset() {
        return total_asset_size/list_size + ((math.mod(total_asset_size, list_size) == 0)? 0:1);
    }
    
    private void getSelectedAsset(){
        selectedAssetList.clear();
        for(assetwrapper awrapper: aList){
            if(awrapper.selected == true)
                selectedAssetList.add(awrapper.asset);
        }
    }
    
    public Boolean getContainsAsset()
    {
        return (aList.size() > 0);
    }
    //methods for Contract wrapper
    public void queryContract(){
        system.debug('++++++++++++++Inside queryContract method +++++++++++++');
        for(contract_c__c c:  [select Id, name, Active_Assets__c,Past_Due_Total__c ,Contract_Type__c,Default_Flag__c,Next_Due_Date__c,Balance_Remaining__c,Repo_Flag__c,Total_Past_Due__c,Mod_Flag__c,Contract_Status__c,Termination_Date__c,Next_Payment_Amount__c 
                               from Contract_c__c where Account__c =: acctLetter.Account__c and (Active_Assets__c!=0 AND Active_Assets__c!=null) WITH USER_MODE order by Name]){
                                   // where Account__c =: acctLetter.Account__c]){
                                   
                                   contractwrapper cw=new contractwrapper(c);
                                   cList.add(cw);
                             system.debug('Print cList------->'+cList);      
                               }
        total_contract_size = cList.size();
    }
       @TestVisible
     public void queryGuarantors(){
        for(Guarantors__c g : [SELECT id,Guarantor_Name__c,Guarantor_Bill_To_Address_1__c,Guarantor_City__c,Guarantor_Postal_Code__c,Contract_Number__r.name,Account_Name__c from Guarantors__c
                              WHERE Contract_Number__c =: allcontractIds WITH USER_MODE order by Contract_Number__r.Name]){
                                  system.debug('Print g Guarantors__c ----->'+g);
            Guarantorswrapper gw=new Guarantorswrapper(g);
                                  gList.add(gw);
                                   system.debug('Print gList------->'+gList);
        }
        total_guarantor_size = gList.size();
    }
    @testVisible
    //Added for MED
    private void queryGuarantorsforcontracts(){
        
       gList = new List<SB_AccountLetterController.Guarantorswrapper>();
       
       for(Guarantors__c g: [SELECT id,Guarantor_Name__c,Guarantor_Bill_To_Address_1__c,Guarantor_City__c,Guarantor_Postal_Code__c,Contract_Number__r.name,Account_Name__c from Guarantors__c
                              WHERE Contract_Number__c =: allcontractIds WITH USER_MODE order by Contract_Number__r.Name]){
                                  system.debug('Print g Guarantors__c ----->'+g);
            Guarantorswrapper gw=new Guarantorswrapper(g);
                                  gList.add(gw);
        }
        total_guarantor_size = gList.size();
        }
    
    public void queryInactiveContract(){
        system.debug('++++++++++++++Inside queryInactiveContract method +++++++++++++');
        for(contract_c__c c:  [select Id, name, Active_Assets__c,Past_Due_Total__c ,Contract_Type__c,Default_Flag__c,Next_Due_Date__c,Balance_Remaining__c,Repo_Flag__c,Total_Past_Due__c,Mod_Flag__c,Contract_Status__c,Termination_Date__c,Next_Payment_Amount__c 
                               from Contract_c__c where Account__c =: acctLetter.Account__c and (Active_Assets__c=0 OR Active_Assets__c=null) WITH USER_MODE order by Name]){
                                   // where Account__c =: acctLetter.Account__c]){
                                   system.debug('queryInactiveContract'+inactiveList);
                                   contractwrapper1 cw1=new contractwrapper1(c);
                                   inactiveList.add(cw1);
                                   
                               }
        totalInactive = inactiveList.size();
    }
    
    public list<contractwrapper> getContractList(){
        return generateContractList(currentPageContract, cList);
    }
    
    public list<contractwrapper1> getInactiveContractList(){
        return generateInactiveContractList(currPageInactive, inactiveList);
    }
    
    //Added for MED
    public list<Guarantorswrapper> getGuarantorsList(){
        return generateGuarantorList(currentPageGuarantor, gList);
    }
    
    //Added for MED
    list<Guarantorswrapper> generateGuarantorList(integer cp, list<Guarantorswrapper> al){
        list<Guarantorswrapper> listDisplay = new list<Guarantorswrapper>();
        try{
            integer startRec = ((cp - 1) * list_size);
            integer endRec = ((cp - 1) * list_size) + list_size;
            
            if(endRec > al.size())
                endRec = al.size();
            
            for(integer i = startRec; i < endRec; i++){
                listDisplay.add(al.get(i));
            }
            system.debug('listDisplay size ++'+listDisplay.size());
            return listDisplay;
        }catch(Exception e){
            return listDisplay;
        }       
    }
    
    list<contractwrapper> generateContractList(integer cp, list<contractwrapper> al){
        list<contractwrapper> listDisplay = new list<contractwrapper>();
        try{
            integer startRec = ((cp - 1) * list_size);
            integer endRec = ((cp - 1) * list_size) + list_size;
            
            if(endRec > al.size())
                endRec = al.size();
            
            for(integer i = startRec; i < endRec; i++){
                listDisplay.add(al.get(i));
            }
            system.debug('listDisplay size ++'+listDisplay.size());
            return listDisplay;
        }catch(Exception e){
            return listDisplay;
        }       
    }
    list<contractwrapper1> generateInactiveContractList(integer cp, list<contractwrapper1> al){
        list<contractwrapper1> listDisplay = new list<contractwrapper1>();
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
    public void sortContractByField(){
        String tmpCol = ApexPages.currentPage().getParameters().get('srtColumn');
        String tmpDir = ApexPages.currentPage().getParameters().get('srtDir');
        system.debug ('temp column = ' + tmpCol);
        system.debug ('temp Dir = ' + tmpDir);
        sortExpression = (tmpCol != NULL)? tmpCol:'ContractName';
        sortDirection = (tmpDir != NULL)? tmpDir:'ASC';
        sortExp = sortExpression;
        sortDir = sortDirection;
        system.debug ('sort Exp = ' + sortExp);
        system.debug ('sort Dir = ' + sortDir);
        cList.sort();
        
    }
    //Added for MED
    public void sortGuarantorByField(){
        String tmpCol = ApexPages.currentPage().getParameters().get('srtColumn');
        String tmpDir = ApexPages.currentPage().getParameters().get('srtDir');
        system.debug ('temp column = ' + tmpCol);
        system.debug ('temp Dir = ' + tmpDir);
        sortExpression = (tmpCol != NULL)? tmpCol:'Guarantor Name';
        sortDirection = (tmpDir != NULL)? tmpDir:'ASC';
        sortExp = sortExpression;
        sortDir = sortDirection;
        system.debug ('sort Exp = ' + sortExp);
        system.debug ('sort Dir = ' + sortDir);
        gList.sort();
        
    }
    
    public void sortByField(){
        String tmpCol = ApexPages.currentPage().getParameters().get('srtColumn');
        String tmpDir = ApexPages.currentPage().getParameters().get('srtDir');
        system.debug ('temp column = ' + tmpCol);
        system.debug ('temp Dir = ' + tmpDir);
        sortExpression = (tmpCol != NULL)? tmpCol:'RecordType';
        sortDirection = (tmpDir != NULL)? tmpDir:'ASC';
        sortExp = sortExpression;
        sortDir = sortDirection;
        system.debug ('sort Exp = ' + sortExp);
        system.debug ('sort Dir = ' + sortDir);
        inactiveList.sort();
    }
    
    
    public PageReference BeginningContract() { 
        selectAllContract = false;
        currentPageContract = 1;
        return null;  
        
    }
    
    public PageReference PreviousContract() { 
        selectAllContract = false;
        currentPageContract --;
        return null;
    }
    public PageReference NextContract() {
        selectAllContract= false;
        currentPageContract ++;
        system.debug('Nextcontract'+currentPageContract);
        return null;
    }   
    public PageReference EndContract() { 
        selectAllContract = false;
        currentPageContract = (total_contract_size/list_size) + ((math.mod(total_contract_size, list_size) == 0)? 0:1);
        return null;   
    }
    public Boolean getDisablePreviousContract() {
        //this will disable the previous and beginning buttons      
        return (currentPageContract == 1); 
    }   
    public Boolean getDisableNextContract() { //this will disable the next and end buttons      
        return ((currentPageContract * list_size) >= total_contract_size); 
    }
    public Integer getPageNumberContract() {      
        return currentPageContract;   
    }
    public Integer getTotalPagesContract() {
        return total_contract_size/list_size + ((math.mod(total_contract_size, list_size) == 0)? 0:1);
    }
    private void getSelectedContract(){
        // selectedcontractList.clear();1697
        for(contractwrapper cwrapper: cList){
         if(cwrapper.selected == true){
                selectedcontractList.add(cwrapper.contract);
                allcontractIds.add(cwrapper.contract.id);
               
                }
        }
        
    }
    //Guarantors Added for MED
   
    public PageReference BeginningGuarantor() { 
        selectAllGuarantors = false;
        currentPageGuarantor = 1;
        return null;  
        
    }
    
    public PageReference PreviousGuarantor() { 
        selectAllGuarantors = false;
        currentPageGuarantor --;
        return null;
    }
    public PageReference NextGuarantor() {
        selectAllGuarantors= false;
        currentPageGuarantor ++;
        system.debug('Nextcontract'+currentPageGuarantor);
        return null;
    }   
    public PageReference EndGuarantor() { 
        selectAllGuarantors = false;
        currentPageGuarantor = (total_guarantor_size/list_size) + ((math.mod(total_guarantor_size, list_size) == 0)? 0:1);
        return null;   
    }
    public Boolean getDisablePreviousGuarantor() {
        //this will disable the previous and beginning buttons      
        return (currentPageGuarantor == 1); 
    }   
    public Boolean getDisableNextGuarantor() { //this will disable the next and end buttons      
        return ((currentPageGuarantor * list_size) >= total_guarantor_size); 
    }
    public Integer getPageNumberGuarantor() {      
        return currentPageGuarantor;   
    }
    public Integer getTotalPagesGuarantor() {
        return total_guarantor_size/list_size + ((math.mod(total_guarantor_size, list_size) == 0)? 0:1);
    }
    private void getSelectedGuarantor(){
       for(Guarantorswrapper gwrapper: gList){
         if(gwrapper.selected == true){
                selectedGuarantorsList.add(gwrapper.guarantorlist);
                allguarantorIds.add(gwrapper.guarantorlist.id);
             system.debug('allguarantorIds-------'+allguarantorIds);
                }
        }
    }
    //Inactive
    public PageReference BeginningIn() { 
        selectAllInactive=false;
        currPageInactive=1;
        return null;   
    }  
    public PageReference PreviousIn() { 
        selectAllInactive=false;
        currPageInactive--;
        return null;   
    }    
    public PageReference NextIn() { 
        selectAllInactive=false;
        currPageInactive++;
        return null;   
    }    
    
    public PageReference EndIn() { 
        selectAllInactive=false;
        currPageInactive = (totalInactive/list_size) + ((math.mod(totalInactive, list_size) == 0)? 0:1);
        return null;   
    }
    public Boolean getDisablePreviousIn() {       
        //this will disable the previous and beginning buttons      
        return (currPageInactive == 1); 
    }    
    
    public Boolean getDisableNextIn() { //this will disable the next and end buttons      
        return ((currPageInactive * list_size) >= totalInactive); 
    }   
    
    public Integer getPageNumberIn() {      
        return currPageInactive;   
    }    
    
    public Integer getTotalPagesIn() {           
        return totalInactive/list_size + ((math.mod(totalInactive, list_size) == 0)? 0:1);
    }
    
    private void getInactiveSelectedContract(){
        //selectedcontractList.clear();1697
        for(contractwrapper1 cwrapper: inactiveList){
            if(cwrapper.selected == true){
                selectedcontractList.add(cwrapper.contract);
                allcontractIds.add(cwrapper.contract.id);
                }
        }
    }
    
    public Boolean getContainsContract()
    {
        return (cList.size() > 0);
    }
    public Boolean getInactiveContainsContract()
    {
        return (inactiveList.size() > 0);
    }
    public Boolean getContainsGuarantors()
    {
        return (gList.size() > 0);
    }
    
    //ALM_1722
    Private string Accountsource (string accid)
    {
        
        string result = null;
        try {
            String ACCi = accid;
            system.debug('Accountid is ' + ACCi);
            Account AccObj = [select Source__c from Account where id=:ACCi WITH USER_MODE];
            String source = null;
            if(AccObj != null && AccObj.Source__c != null)
            {
                source = AccObj.Source__c; 
            }
            system.debug('source string = ' + source);
             // Under US 49829, added condition to check MX 
            
            if (source.startsWith('CA') || source.startsWith('US') || source.startsWith('FR') || source.startsWith('TSYS') || source.startsWith('FCC')|| source.startsWith('ES')|| source.startsWith('MX'))
            {
                result = 'NA';
            }
            //Med Changes
            else if (source.startsWith('AU') )
            {
                result = 'Anzi';
            }
            else if (source.startsWith('BR'))
            {
                result = 'BR';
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
            else{ result = 'other' ; }
        }
        catch(Exception e)
        {
            System.debug(e);
        }
        return result;
    }
    //ALM_1722
    
    
}