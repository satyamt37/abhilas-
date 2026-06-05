public with sharing class DM_CollectionLetterController {
    private Contract_Letter__c contractLetter = null;
    private List<Contract_Letter__c> letterList = new List<Contract_Letter__c>();
    private DM_CollectionLetterUtil util = new DM_CollectionLetterUtil();
    private SB_Utility toolkit = new SB_Utility();
    public String selectedLetterType {get;set;}
    public String gotocontract{get;set;}
    public String userTimeZone{get;set;}
    public DateTime createdDate{get;set;}
    public String attLink {get; set;}
    //public SB_Ref_Table__c refClass {get; set;}
    public Letter_Reference_Table__mdt refClass {get; set;}
    public Static string ConStatus ='' ;
    Public string Termination{get;set;}
    
    public list<assetwrapper> aList = new list<assetwrapper>();
    list<Asset__c> assetList = new list<Asset__c>();
    list<Asset__c> selectedAssetList = new list<Asset__c>();
    
    public list<insurancewrapper> iList = new list<insurancewrapper>();
    
    list<Insurance_Coverage__c> insuranceList = new list<Insurance_Coverage__c>();
    list<Insurance_Coverage__c> selectedInsuranceList = new list<Insurance_Coverage__c>();
    integer currentPageInsurance = 1;
    public boolean selectAllInsurance{get;set;} 
    static final integer list_size=10; //sets the page size or number of rows   
    integer total_size = 1; //used to show user the total size of the list
    integer total_insurance_size = 1;
    public static String sortExpression {get; set;}
    public static String sortDirection {get; set;}
    public String sortExp {get; set;}
    public String sortDir {get; set;}
    integer currentPage = 1;
    public boolean selectAll {get;set;}
    
    integer total_buyout_size = 1;//naca
    integer currentPageBuyout = 1;//naca
    public boolean selectAllBuyout{get;set;}//naca
    public list<buyoutwrapper> bList = new list<buyoutwrapper>();//naca
    list<Buyout__c> selectedBuyoutList = new list<Buyout__c>();//naca
    
    public DM_CollectionLetterController(ApexPages.StandardController controller)
    {
        contractLetter = (Contract_Letter__c) controller.getRecord();
        system.debug('contract ID = ' + contractLetter);
        attLink = Admin_Setting__c.getInstance('Att URL').text_value__c;
    }
    
    public boolean getDisplayDetail()
    {
        return contractLetter.Letter_Type__c != null;   
    }
    
    
    
    public void selectLetter()
    {
        try{
            alist.clear();
            iList.clear();
            bList.clear();//naca
            system.debug ('selected letter = ' + selectedLetterType);
            //refClass = [select Name, class__c, Is_Repo__c, Letter_Code__c, Manual_Fields__c , Buyout_Type__c  from SB_Ref_Table__c where Name =: selectedLetterType limit 1];
            refClass = [select Letter_Name__c, class__c, Is_Repo__c, Letter_Code__c, Manual_Fields__c , Buyout_Type__c  from  Letter_Reference_Table__mdt where Letter_Name__c=: selectedLetterType limit 1];

            if (refClass!= null && refClass.Is_Repo__c == true)
            {
                queryAsset();
            }
            if (refClass!= null && (refClass.class__c == '1'))
            {
                queryInsurance();
            }
            //naca
            
            if (refClass!= null && (refClass.class__c == '2') )
            {
                queryBuyout();
            }
            if (refClass!= null &&  refClass.class__c == '3'  )
            {
                queryAsset();
            }  
            if (refClass!= null && refClass.class__c == '4')
            {
                //inactivequeryAsset();
                queryAsset();
                queryBuyout();
            }
            //naca
        }
        catch(exception e){
            this.addMessage(ApexPages.Severity.ERROR, e.getMessage());
        }
        //  system.debug ('Selected Ref Class Letter = ' + refClass.Name);
    } 
    
    public PageReference generateLetter()
    {
        PageReference result = ApexPages.currentPage();
        getSelected();
        getSelectedInsurance();
        getSelectedBuyout();//naca
        refClass = [select Letter_Name__c, class__c, Is_Repo__c, Letter_Code__c, Manual_Fields__c , Buyout_Type__c  from  Letter_Reference_Table__mdt where Letter_Name__c=: selectedLetterType limit 1];
    
        try{
            contractLetter.Letter_Type__c = selectedLetterType;
            system.debug('Letter Type in generateLetter()-Entered try: '+contractLetter.Letter_Type__c);
            if(contractLetter.Letter_Type__c == 'None')
            {
                system.debug('The selected letter is '+contractLetter.Letter_Type__c);
                this.addMessage(ApexPages.Severity.ERROR, Label.Invalid_Letter_Type);
                return result;
            }
            
            if(refClass.Letter_Code__c == 'CNDEMANDEGUAR' || refClass.Letter_Code__c == 'PTGUARTERMLTR')
            {
                DM_CollectionQueryUtil qryUtil = new DM_CollectionQueryUtil();
                List<Guarantors__c> gurList = qryUtil.getGuarantorList(contractLetter);
                if(gurList.isEmpty()){
                    this.addMessage(ApexPages.Severity.ERROR, Label.No_Guarantors);
                    return result;                    
                }
            }
            
            if(refClass.Is_Repo__c == true && selectedAssetList != null && selectedAssetList.size() <= 0)
            {
                this.addMessage(ApexPages.Severity.ERROR, Label.No_Assets);
                return result;
            }
            if((refClass.Class__c != null && refClass.Class__c == '1') && selectedInsuranceList.size() <= 0)
            {
                this.addMessage(ApexPages.Severity.ERROR, Label.Insurance_Error);
                return result;
            }
            //US Oracle
            if ((refClass.Letter_Code__c == 'USSALESSUPPLTROLM') && (( ConStatus  == 'EXPIRED') || ( ConStatus  == 'TERMINATED') ))
            {
                this.addMessage(ApexPages.Severity.ERROR, Label.ContractStatus);
                return result;
            }
            if   ((refClass.Letter_Code__c == 'USPRINREDLTROLM') && ((contractLetter.New_Payment_Amount__c== null) && (contractLetter.New_Termination_Date__c== null)) || ((contractLetter.New_Payment_Amount__c!= null ) && (contractLetter.New_Termination_Date__c!=null)))
            {
                this.addMessage(ApexPages.Severity.ERROR, Label.Onemustbenull);
                return result;
            }
            //US Oracle
            //2969
            
            if ((refClass.Letter_Code__c == 'USAFFLIENRELLTROLM')&& (( ConStatus  != 'EXPIRED') && ( ConStatus  != 'TERMINATED') ))
            {
                this.addMessage(ApexPages.Severity.ERROR, Label.Letterstatus);
                return result;
            }
            System.debug('@@@');
            //2969
            Boolean saveResult = saveLetter();
            if(saveResult) {
                result.setRedirect(true);               
            }
            
        }
        catch(Exception e){
            this.addMessage(ApexPages.Severity.ERROR, e.getMessage());
        }
        
        return result;
    }
    
    private Boolean saveLetter()
    {
        system.debug ('Termination **** = ' + Termination);
        
        Boolean result = true;
        contractLetter.Letter_Type__c = selectedLetterType;
        salesforcerequestdocumentSalesforcedmre.Contract request = null;
        request = util.getXMLRequest(contractLetter, selectedAssetList, selectedInsuranceList , selectedBuyoutList);//naca
        system.debug ('the request class you get is: ' + request);
        //JTM Changed 09/07/16: Removed WS Security
        //WS_Security__c ws = [SELECT User_Name__c,Password__c, EndPoint__c from WS_Security__c where Name ='WPS' LIMIT 1];
        //System.debug('WS Security is ' + ws.User_Name__c);
        salesforcewebserviceSalesforcerequest.SalesForceRequest_SalesForceRequestHttpPort documentWS = new salesforcewebserviceSalesforcerequest.SalesForceRequest_SalesForceRequestHttpPort();   
        System.debug('salesforcee document...........' + documentWS );
        //JTM Changed 09/07/16: Endpoint Modified for Named Credentials
        //documentWS.endpoint_x = Admin_Setting__c.getInstance('WPS URL').text_value__c + '/SalesForceWebServiceWeb/sca/SalesForceRequest';    
        //documentWS.endpoint_x = 'callout:GISDataPower_FPDMiddleware_DM/SalesForceWebServiceWeb/sca/SalesForceRequest';
        //JTM Change 05/01/17: IIB Project
        documentWS.endpoint_x = 'callout:GISDataPower_FPDMiddleware_DM_CollectionLetter';
        documentWS.timeout_x = 60000;
        //JTM Changed 09/07/16: Removed WS Security Variables
        //String response = documentWS.getCollectionLetter(request, ws.User_Name__c, ws.Password__c);
        String response = documentWS.getCollectionLetter(request);
        system.debug('Response ++ '+ response);//mudugkk
        
        system.debug('Request ++ '+ request);//mudugkk
        
        String error = toolkit.getError(response);
        System.debug('Error ='+error);
        if(error == null) {
            
            String att = toolkit.getAttachment(response);
            System.debug('Start of Attachment...........');
            System.debug(att);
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
        if(Schema.SobjectType.Contract_C__c.iscreateable()){
            System.debug('User has permission to create Contract__c Records');
        }
        
        //To check the object-level permission for the Account before updating the account
        if(Schema.SobjectType.Contract_C__c.isupdateable()){
            System.debug('User has permission to update Contract_C__c Records');
        }
        
        //To check the object-level permission for the Account before deleting the account
        if(Schema.SobjectType.Contract_C__c.isdeletable()){
            System.debug('User has permission to delete Contract_C__c Records');
        }
        
        //To check the object-level permission for the Account before querying the account
        if(Schema.SobjectType.Contract_C__c.isaccessible()){
            System.debug('User has permission to query Contract_C__c Records');
        }
        system.debug ('the respond string length is: ' + att.length());
        Blob data = EncodingUtil.base64Decode(att);
        system.debug ('the respond blob size is: ' + data.size());
        Contract_Letter__c letterObj = new Contract_Letter__c();
        letterObj.Contract__c = contractLetter.Contract__c;
        letterObj.Letter_Type__c =  contractLetter.Letter_Type__c;
        letterObj.Letter_Date__c = System.Today();
        insert letterObj;       
        Attachment attachment = new Attachment();
        attachment.Body = data;
        attachment.Name = contractLetter.Letter_Type__c+'.pdf';
        attachment.ContentType = 'application/pdf';
        attachment.IsPrivate = false;
        attachment.ParentId = letterObj.Id;
        insert attachment;
    }
    
    private void addMessage(ApexPages.Severity severity,String message)
    {
        ApexPages.Message myMsg = new ApexPages.Message(severity,message);                     
        ApexPages.addMessage(myMsg);
    }
    
    public List<SelectOption> getContractLetterType()
    {
        List<SelectOption> result = new List<SelectOption>();
        
        result.add(new SelectOption('None','--' + Label.None + '--'));
        
        string source = this.contractSource(contractLetter.Contract__c);
        Schema.DescribeFieldResult fieldResult = Contract_Letter__c.Letter_Type__c.getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
        for(Schema.PicklistEntry p : ple)
        {
            if(source == 'CN')
            {
                if(p.getValue().startsWith('CN') || p.getValue().startsWith('CPF'))
                {
                    result.add(new SelectOption(p.getValue(), p.getLabel()));
                    system.debug('picklist from if(chinaRecord):' + result);
                }   
            }
            if(source == 'JP')
            {
                if(p.getValue().startsWith('JN') || p.getValue().startsWith('CPF'))
                {
                    result.add(new SelectOption(p.getValue(), p.getLabel()));
                    system.debug('picklist from if(japanRecord): ' + result);
                } 
            }
            if(source == 'CL')
            {
                if(p.getValue().startsWith('CL') || p.getValue().startsWith('AR') 
                   || p.getValue().startsWith('PE') || p.getValue().startsWith('SC') || p.getValue().startsWith('CPF'))
                {
                    result.add(new SelectOption(p.getValue(), p.getLabel()));
                    system.debug('picklist from if(chileRecord): ' + result);
                }
            }
            if(source == 'MX')
            {
                if(p.getValue().startsWith('MX') || p.getValue().startsWith('CPF'))
                {
                    result.add(new SelectOption(p.getValue(), p.getLabel()));
                    system.debug('picklist from if(mexicoRecord): ' + result);
                } 
            }
            if(source == 'SEA')
            {
                if(p.getValue().startsWith('SEA') || p.getValue().startsWith('CPF'))
                {
                    result.add(new SelectOption(p.getValue(), p.getLabel()));
                    system.debug('picklist from if(SEARecord): ' + result);
                } 
            }
            if(source == 'FR')
            {
                if(p.getValue().startsWith('FR') || p.getValue().startsWith('CPF'))
                {
                    result.add(new SelectOption(p.getValue(), p.getLabel()));
                    system.debug('picklist from if(franceRecord): ' + result);
                } 
            }
            /*Modified by Avinash 91012 --START*/
            if(source == 'BE')
            {
                if(p.getValue().startsWith('BE'))
                {
                    result.add(new SelectOption(p.getValue(), p.getLabel()));
                    system.debug('picklist from if(belgiumRecord): ' + result);
                } 
            }
            /*Modified by Avinash US 91012 --END*/
            if(source == 'BR')
            {
                if(p.getValue().startsWith('BR') || p.getValue().startsWith('CPF'))
                {
                    result.add(new SelectOption(p.getValue(), p.getLabel()));
                    system.debug('picklist from if(brazilRecord): ' + result);
                } 
            }
            if(source == 'NEUR')
            {
                if(!p.getValue().startsWith('CN')&&!p.getValue().startsWith('JN')&&!p.getValue().startsWith('CL')&&!p.getValue().startsWith('MX')&&!p.getValue().startsWith('SEA')&&!p.getValue().startsWith('FR')&&!p.getValue().startsWith('BR'))
                {
                    result.add(new SelectOption(p.getValue(), p.getValue()));
                    system.debug('picklist from else of the picklist sections: ' + result);
                }
            }
            /*Modified by Asha K as part of ALM 3552 - --START*/
            if(source == 'AU')
            {
                if(p.getValue().startsWith('AU'))
                {
                    result.add(new SelectOption(p.getValue(), p.getLabel()));
                    system.debug('picklist from AU:' + result);
                } 
            } 
            
            if(source == 'ES')
            {
                if(p.getValue().startsWith('MED'))
                {
                    result.add(new SelectOption(p.getValue(), p.getLabel()));
                    system.debug('picklist from ES:' + result);
                } 
            } // MED changes
            
            if(source == 'NZ')
            {
                if(p.getValue().startsWith('NZ')){
                    result.add(new SelectOption(p.getValue(), p.getLabel()));
                    system.debug('picklist from NZ:' + result);
                }
            }
            if(source == 'ID')
            {
                if(p.getValue().startsWith('ID.'))
                {
                    result.add(new SelectOption(p.getValue(), p.getLabel()));
                    system.debug('picklist from AU:' + result);
                } 
            } 
            /*Modified by Asha K as part of ALM 3552 - --END*/
            //CEA
            if(source == 'CEA')
            {
                if(p.getValue().startsWith('CEA'))
                {
                    result.add(new SelectOption(p.getValue(), p.getLabel()));
                    system.debug('picklist from if(CEA - Record):' + result);
                }   
                
            }//CEA
            //NACA
            if(source == 'CA-OEBS')
            {
                if(p.getValue().startsWith('CA')|| p.getValue().startsWith('SA') || p.getValue().startsWith('US -') || p.getValue().startsWith('CPF –')|| p.getValue().startsWith('NL - End')|| p.getValue().startsWith('CL -'))  // USOracle 54273 added '-'
                {
                    
                    result.add(new SelectOption(p.getValue(), p.getLabel()));
                    system.debug('picklist from if(OEBS Canada - Record):' + result);
                }   
            }//NACA            
        }
        system.debug('Final results from the picklist sections: ' + result);
        return result;
    }
    
    private String contractSource (String contractId)
    {   
        system.debug('Inside contractSource()');
        string result = null;
        try {
            String contractPk = contractId;
            system.debug('conractpk ' + contractPk);
            Contract_c__c contractObj = [select Source__c,Contract_Status__c  from Contract_c__c where id=:contractPk];
            String source = null;
            
            if(contractObj != null && contractObj.source__c != null)
            {
                source = contractObj.source__c; 
                ConStatus = contractObj.Contract_Status__c;// US oracle 53300
            }
            
            system.debug('source string = ' + source);
            
            if(source.startsWith('CN_'))
            {
                result = 'CN';  
            }
            else if (source.startsWith('JP_'))
            {
                result = 'JP';
            }
            else if (source.startsWith('CL_') || source.startsWith('PE_') || source.startsWith('AR_'))
            {
                result = 'CL';
            }
            else if (source.startsWith('BR'))
            {
                result = 'BR';
            }
            else if (source.startsWith('MX') || source.startsWith('PA'))
            {
                result = 'MX';
            }
            else if (source.startsWith('TH_') || source.startsWith('SG_') || source.startsWith('PH_') || source.startsWith('MY_'))
            {
                result = 'SEA';
            }
            else if (source.startsWith('FR_'))
            {
                result = 'FR';
            }
            /*Modified by Avinash 91012 --START*/
            else if (source.startsWith('BE'))
            {
                result = 'BE';
            }
            /*Modified by Avinash 91012 --END*/
            /*Modified by Asha K as part of ALM 3552 - --START*/
            else if (source.startsWith('AU_'))
            {
                result = 'AU';
            }  
            else if(source.startsWith('ES_'))
            {
                result = 'ES';
            }//MED Changes
            else if (source.startsWith('NZ_'))
            {
                result = 'NZ';
            }
            else if (source.startsWith('ID_'))
            {
                result = 'ID';
            }
            /*Modified by Asha K as part of ALM 3552 - --END*/
            //CEA
            else if (source.startsWith('DE_'))
            {
                result = 'CEA';
            }
            //NACA
            else if (source.startsWith('CA_') || source.startsWith('US_') ) //USOracle
            {
                result = 'CA-OEBS';
            }   //NACA
            
            else
            {
                result = 'NEUR';
            }
        }
        catch(Exception e)
        {
            System.debug(e);
        }
        
        system.debug('Result of contractSource()'+result);
        return result;  
    }
    
    public class ContractLetterVO
    {
        public Contract_Letter__c letter {get;set;}
        public String attId {get;set;}
        public String link {get; set;}
    }
    
    public List<ContractLetterVO> getLetterList()
    {
        List<ContractLetterVO> result = new List<ContractLetterVO>();
        letterList.clear();
        if(contractLetter.Contract__c != null)
        {
            String contractId = contractLetter.Contract__c;
            letterList = [select Id, toLabel(Letter_Type__c), Letter_Date__c, createddate,(select Id from Attachments)
                          from Contract_Letter__c where Contract__c =:contractId 
                          order by createddate desc] ; 
            
            if(letterList.size()!=0){
                String userName = UserInfo.getUserName();
                for(User useri : [Select Id, TimeZoneSidKey from User where Username = : userName limit 1] ) {
                    userTimeZone = useri.TimeZoneSidKey;
                }
            }
        }
        
        for(Contract_Letter__c cl:letterList)
        {
            ContractLetterVO vo = new ContractLetterVO();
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
        List<Contract_Letter__c> result = new List<Contract_Letter__c>();
        if(Contract_Letter__c.Contract__c != null)
        {
            String contractId = contractLetter.Contract__c;
            result = [select ID,toLabel(Letter_Type__c),Letter_Date__c from Contract_Letter__c where Contract_Letter__c.Contract__c =:contractId];
        }
        return result.size() > 0;
    }
    
    public PageReference GoToContract(){
        gotocontract = contractLetter.Contract__c;
        pagereference p1 = new PageReference('/' + gotocontract); 
        p1.setRedirect(true);
        return p1;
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
                        // return 0;
                        }
                else if(sortExpression == 'AssetType'){
                    String oldVal = (ph.asset.Equipment_Type__c== NULL)? '0':ph.asset.Equipment_Type__c;
                    String newVal = (asset.Equipment_Type__c == NULL)? '0':asset.Equipment_Type__c ;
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
    
    private void queryAsset(){
        
        for(Asset__c a: [select Id, Name, Contract_Number__c, Contract_Number__r.Name, Equipment_Type__c, SerialNumber__c, 
                         Model__c, Disposition_Date__c, Description__c, Repossession_agent__c, Year__c, Residual_Amount__c, Manufacturer__c, Equipment_Cost_Percentage__c, Motor_Number__c, ASSETDETAILDESCR__c 
                         
                         from Asset__c where Contract_Number__c =: contractLetter.Contract__c order by Name]){
                             
                             assetwrapper aw = new assetwrapper(a);
                             aList.add(aw);
                         }
        if(aList.isEmpty()){
            this.addMessage(ApexPages.Severity.ERROR, system.label.Missing_Assets);
            return;                 
        }
        total_size = aList.size();
        system.debug('asset list is MKR' + aList);
    }
    
    public list<assetwrapper> getAssetList(){
        return generateList(currentPage, aList);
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
    
    public void sortByField(){
        String tmpCol = ApexPages.currentPage().getParameters().get('srtColumn');
        String tmpDir = ApexPages.currentPage().getParameters().get('srtDir');
        sortExpression = (tmpCol != NULL)? tmpCol:'AssetName';
        sortDirection = (tmpDir != NULL)? tmpDir:'ASC';
        sortExp = sortExpression;
        sortDir = sortDirection;
        aList.sort();
    }
    
    public PageReference Beginning() { 
        selectAll=false;
        currentPage=1;
        return null;   
    }
    
    public PageReference Previous() { 
        selectAll=false;
        currentPage--;
        return null;
    }
    
    public PageReference Next() {
        selectAll=false;
        currentPage++;
        return null;
    }    
    
    public PageReference End() { 
        selectAll=false;
        currentPage = (total_size/list_size) + ((math.mod(total_size, list_size) == 0)? 0:1);
        return null;   
    }
    
    public Boolean getDisablePrevious() {
        //this will disable the previous and beginning buttons      
        return (currentPage == 1); 
    }
    
    public Boolean getDisableNext() { //this will disable the next and end buttons      
        return ((currentPage * list_size) >= total_size); 
    }
    
    public Integer getPageNumber() {      
        return currentPage;   
    }
    
    public Integer getTotalPages() {
        return total_size/list_size + ((math.mod(total_size, list_size) == 0)? 0:1);
    }
    
    private void getSelected(){
        selectedAssetList.clear();
        for(assetwrapper awrapper: aList){
            if(awrapper.selected == true)
                selectedAssetList.add(awrapper.asset);
        }
    }
    
    //methods for Insurance Wrapper
    
    public class insurancewrapper implements Comparable{
        public Insurance_Coverage__c  insurance{get; set;}
        public Boolean selected {get; set;}
        public insurancewrapper(Insurance_Coverage__c i){
            insurance = i;
            selected = false;
        }
        public Integer compareTo(Object phw){    
            insurancewrapper ph = (insurancewrapper)phw;
            try{
                if(sortExpression == 'InsuranceName'){
                    String oldVal = (ph.insurance.Name == NULL)? '0':ph.insurance.Name;
                    String newVal = (insurance.Name == NULL)? '0':insurance.Name ;
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                        // return 0;
                        }
                if(sortExpression == 'CoverageType'){
                    String oldVal = (ph.insurance.Coverage_Type__c == NULL)? '0':ph.insurance.Coverage_Type__c;
                    String newVal = (insurance.Coverage_Type__c == NULL)? '0':insurance.Coverage_Type__c ;
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                        // return 0;
                        }
                else if(sortExpression == 'PolicyNo'){
                    String oldVal = (ph.insurance.Order_Number__c == NULL)? '0':ph.insurance.Order_Number__c;
                    String newVal = (insurance.Order_Number__c == NULL)? '0':insurance.Order_Number__c;
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                        // return 0;
                        }
                else if(sortExpression == 'Company'){
                    String oldVal = (ph.insurance.Insurance_Company__c == NULL)? '0':ph.insurance.Insurance_Company__c;
                    String newVal = (insurance.Insurance_Company__c == NULL)? '0':insurance.Insurance_Company__c;
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                        //return 0;
                        }
                else if(sortExpression == 'Expiration'){
                    Date oldVal = (ph.insurance.Expiration_Date__c == NULL)? system.today():ph.insurance.Expiration_Date__c;
                    Date newVal = (insurance.Expiration_Date__c == NULL)? system.today():insurance.Expiration_Date__c;
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                        // return 0;
                        }
            }catch(Exception e){
                return 0;
            }
            return 0;
        }
    }
    
    private void queryInsurance(){
        
        for(Insurance_Coverage__c i: [select Id, Name, Coverage_Type__c, Order_Number__c, Expiration_Date__c, Insurance_Company__c
                                      
                                      from Insurance_Coverage__c where Contract__c =: contractLetter.Contract__c and Coverage_Type__c !=  null and Expiration_Date__c != null order by Name]){
                                          
                                          insurancewrapper iw = new insurancewrapper(i);
                                          iList.add(iw);
                                      }
        if(iList.isEmpty()){
            this.addMessage(ApexPages.Severity.ERROR, system.label.Missing_Insurance);
            return;                 
        }
        total_insurance_size = iList.size();
    }
    
    public list<insurancewrapper> getInsuranceList(){
        return generateInsuranceList(currentPageInsurance, iList);
    }
    
    list<insurancewrapper> generateInsuranceList(integer cp, list<insurancewrapper> il){
        list<insurancewrapper> listDisplay = new list<insurancewrapper>();
        try{
            integer startRec = ((cp - 1) * list_size);
            integer endRec = ((cp - 1) * list_size) + list_size;
            
            if(endRec > il.size())
                endRec = il.size();
            
            for(integer i = startRec; i < endRec; i++){
                listDisplay.add(il.get(i));
            }
            return listDisplay;
        }catch(Exception e){
            return listDisplay;
        }       
    }
    
    public void sortInsuranceByField(){
        String tmpCol = ApexPages.currentPage().getParameters().get('srtColumn');
        String tmpDir = ApexPages.currentPage().getParameters().get('srtDir');
        system.debug ('temp column = ' + tmpCol);
        system.debug ('temp Dir = ' + tmpDir);
        sortExpression = (tmpCol != NULL)? tmpCol:'InsuranceName';
        sortDirection = (tmpDir != NULL)? tmpDir:'ASC';
        sortExp = sortExpression;
        sortDir = sortDirection;
        system.debug ('sort Exp = ' + sortExp);
        system.debug ('sort Dir = ' + sortDir);
        system.debug ('presort list: ' + iList);
        iList.sort();
    }
    
    public PageReference BeginningInsurance() { 
        selectAllInsurance = false;
        currentPageInsurance = 1;
        return null;   
    }
    
    public PageReference PreviousInsurance() { 
        selectAllInsurance = false;
        currentPageInsurance --;
        return null;
    }
    
    public PageReference NextInsurance() {
        selectAllInsurance = false;
        currentPageInsurance ++;
        return null;
    }    
    
    public PageReference EndInsurance() { 
        selectAllInsurance = false;
        currentPageInsurance = (total_insurance_size/list_size) + ((math.mod(total_insurance_size, list_size) == 0)? 0:1);
        return null;   
    }
    
    public Boolean getDisablePreviousInsurance() {
        //this will disable the previous and beginning buttons      
        return (currentPageInsurance == 1); 
    }
    
    public Boolean getDisableNextInsurance() { //this will disable the next and end buttons      
        return ((currentPageInsurance * list_size) >= total_insurance_size); 
    }
    
    public Integer getPageNumberInsurance() {      
        return currentPageInsurance;   
    }
    
    public Integer getTotalPagesInsurance() {
        return total_insurance_size/list_size + ((math.mod(total_insurance_size, list_size) == 0)? 0:1);
    }
    
    private void getSelectedInsurance(){
        selectedInsuranceList.clear();
        for(insurancewrapper iwrapper: iList){
            if(iwrapper.selected == true)
                selectedInsuranceList.add(iwrapper.insurance);
        }
    }
    
    public Boolean getContainsInsurance()
    {
        return (iList.size() > 0);
    }
    //naca
    private void queryBuyout(){
        
        String contractId = contractLetter.Contract__c;
        String TheQuery = 'select Id, Name, RecordType.Name, Contract__c, BO_Man_Total_Buyout__c, BO_Tax_Total_Buyout__c, SA_Man_Total_Buyout__c, SA_Tax_Total_Buyout__c, CreatedDate, CreatedBy.Name from Buyout__c';
        
        String whereClause = ' where Contract__c =: contractId and RecordType.DeveloperName =';
        if (refClass.Buyout_Type__c == 'M')
        {
            whereClause = whereClause + '\'Manual_Buyout\'';
        }else if (refClass.Buyout_Type__c == 'T')
        {
            whereClause = whereClause + '\'Tax_Lease_Buyout\'';
        }else if (refClass.Buyout_Type__c == 'S')
        {
            whereClause = whereClause + '\'SA_Manual_Buyout\'';
        }else if (refClass.Buyout_Type__c == 'ST')
        {
            whereClause = whereClause + '\'SA_Tax_Lease_Buyout\'';
        }
        
        TheQuery = TheQuery + whereClause + ' order by Name';
        
        system.debug('the query is ' + TheQuery);
        
        list<Buyout__c> buyoutList = Database.query(theQuery);
        
        for(Buyout__c b: buyoutList)
        {
            buyoutwrapper bw = new buyoutwrapper(b);
            bList.add(bw);
        }
        system.debug('buyout list is: ' + bList);
        if(bList.isEmpty()){
            this.addMessage(ApexPages.Severity.ERROR, system.label.Missing_Buyouts);
            return;                 
        }
        total_buyout_size = bList.size();
    }
    
    
    public list<buyoutwrapper> getBuyoutList(){
        return generateBuyoutList(currentPageBuyout, bList);
    }
    
    list<buyoutwrapper> generateBuyoutList(integer cp, list<buyoutwrapper> bl){
        list<buyoutwrapper> listDisplay = new list<buyoutwrapper>();
        try{
            integer startRec = ((cp - 1) * list_size);
            integer endRec = ((cp - 1) * list_size) + list_size;
            
            if(endRec > bl.size())
                endRec = bl.size();
            
            for(integer i = startRec; i < endRec; i++){
                listDisplay.add(bl.get(i));
            }
            return listDisplay;
        }catch(Exception e){
            return listDisplay;
        }       
    }
    
    public void sortBuyoutByField(){
        String tmpCol = ApexPages.currentPage().getParameters().get('srtColumn');
        String tmpDir = ApexPages.currentPage().getParameters().get('srtDir');
        sortExpression = (tmpCol != NULL)? tmpCol:'BuyoutName';
        sortDirection = (tmpDir != NULL)? tmpDir:'ASC';
        sortExp = sortExpression;
        sortDir = sortDirection;
        bList.sort();
    }
    
    public PageReference BeginningBuyout() { 
        selectAllBuyout = false;
        currentPageBuyout = 1;
        return null;   
    }
    
    public PageReference PreviousBuyout() { 
        selectAllBuyout = false;
        currentPageBuyout --;
        return null;
    }
    
    public PageReference NextBuyout() {
        selectAllBuyout = false;
        currentPageBuyout ++;
        return null;
    }    
    
    public PageReference EndBuyout() { 
        selectAllBuyout = false;
        currentPageBuyout = (total_buyout_size/list_size) + ((math.mod(total_buyout_size, list_size) == 0)? 0:1);
        return null;   
    }
    
    public Boolean getDisablePreviousBuyout() {
        //this will disable the previous and beginning buttons      
        return (currentPageBuyout == 1); 
    }
    
    public Boolean getDisableNextBuyout() { //this will disable the next and end buttons      
        return ((currentPageBuyout * list_size) >= total_buyout_size); 
    }
    
    public Integer getPageNumberBuyout() {      
        return currentPageBuyout;   
    }
    
    public Integer getTotalPagesBuyout() {
        return total_buyout_size/list_size + ((math.mod(total_buyout_size, list_size) == 0)? 0:1);
    }
    
    private void getSelectedBuyout(){
        selectedBuyoutList.clear();
        for(buyoutwrapper bwrapper: bList){
            if(bwrapper.selected == true)
                selectedBuyoutList.add(bwrapper.buyout);
        }
    }
    
    public Boolean getContainsBuyout()
    {
        return (bList.size() > 0);
    }
    //naca
    public class buyoutwrapper implements Comparable{
        public Buyout__c buyout{get; set;}
        public Boolean selected {get; set;}
        public buyoutwrapper(Buyout__c b){
            buyout = b;
            selected = false;
        }
        public Integer compareTo(Object phw){    
            buyoutwrapper ph = (buyoutwrapper)phw;
            try{
                if(sortExpression == 'BuyoutName'){
                    String oldVal = (ph.buyout.Name == NULL)? '0':ph.buyout.Name;
                    String newVal = (buyout.Name == NULL)? '0':buyout.Name;
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                        // return 0;
                        }
                else if(sortExpression == 'BuyoutType'){
                    String oldVal = (ph.buyout.RecordType.Name== NULL)? '0':ph.buyout.RecordType.Name;
                    String newVal = (buyout.RecordType.Name == NULL)? '0':buyout.RecordType.Name;
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                        // return 0;
                        }
                else if(sortExpression == 'TotalManual'){
                    decimal oldVal = (ph.buyout.BO_Man_Total_Buyout__c == NULL)? 0:ph.buyout.BO_Man_Total_Buyout__c;
                    decimal newVal = (buyout.BO_Man_Total_Buyout__c == NULL)? 0:buyout.BO_Man_Total_Buyout__c;
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                        // return 0;
                        }
                else if(sortExpression == 'TotalTaxLease'){
                    decimal oldVal = (ph.buyout.BO_Tax_Total_Buyout__c == NULL)? 0:ph.buyout.BO_Tax_Total_Buyout__c;
                    decimal newVal = (buyout.BO_Tax_Total_Buyout__c == NULL)? 0:buyout.BO_Tax_Total_Buyout__c;
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                        // return 0;
                        }
                else if(sortExpression == 'TotalSA'){
                    decimal oldVal = (ph.buyout.SA_Man_Total_Buyout__c == NULL)? 0:ph.buyout.SA_Man_Total_Buyout__c;
                    decimal newVal = (buyout.SA_Man_Total_Buyout__c == NULL)? 0:buyout.SA_Man_Total_Buyout__c;
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                        // return 0;
                        }
                else if(sortExpression == 'TotalSATax'){
                    decimal oldVal = (ph.buyout.SA_Tax_Total_Buyout__c == NULL)? 0:ph.buyout.SA_Tax_Total_Buyout__c;
                    decimal newVal = (buyout.SA_Tax_Total_Buyout__c == NULL)? 0:buyout.SA_Tax_Total_Buyout__c;
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                        // return 0;
                        }
                else if(sortExpression == 'CreatedDate'){
                    Datetime oldVal = (ph.buyout.CreatedDate == NULL)? system.now():ph.buyout.CreatedDate;
                    Datetime newVal = (buyout.CreatedDate == NULL)? system.now():buyout.CreatedDate;
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                        // return 0;
                        }else if(sortExpression == 'CreatedBy'){
                            String oldVal = (ph.buyout.CreatedBy.Name == NULL)? '':ph.buyout.CreatedBy.Name;
                            String newVal = (buyout.CreatedBy.Name == NULL)? '':buyout.CreatedBy.Name;
                            return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                                // return 0;
                                }
            }catch(Exception e){
                return 0;
            }
            return 0;
        }
    }
}