public with sharing class SB_ContractLetterController {
    
    private SB_Contract_Letter__c contractLetter = null;
    private List<SB_Contract_Letter__c> letterList = new List<SB_Contract_Letter__c>();
    private SB_ContractLetterUtil util = new SB_ContractLetterUtil();
    private SB_Utility toolkit = new SB_Utility();
    public String selectedLetterType {get;set;}
    public String gotocontract{get;set;}
    public String userTimeZone{get;set;}
    public DateTime createdDate{get;set;}
    public String attLink {get; set;}
    public boolean DL1Flag = false;
    public boolean DL2Flag = false;
    public boolean OL1Flag = false;
    public boolean OL2Flag = false;
    //public SB_Ref_Table__c refClass {get; set;}
    public Letter_Reference_Table__mdt refClass {get; set;}
    
    static final integer list_size=10; //sets the page size or number of rows   
    integer total_buyout_size = 1;
    integer total_asset_size = 1;
    integer total_insurance_size = 1;
    public static String sortExpression {get; set;}
    public static String sortDirection {get; set;}
    public String sortExp {get; set;}
    public String sortDir {get; set;}
    
    public list<buyoutwrapper> bList = new list<buyoutwrapper>();
    list<Buyout__c> buyoutList = new list<Buyout__c>();
    list<Buyout__c> selectedBuyoutList = new list<Buyout__c>();
    integer currentPageBuyout = 1;
    public boolean selectAllBuyout{get;set;}
    
    public list<assetwrapper> aList = new list<assetwrapper>();
    public list<assetwrapper1> inactiveList = new list<assetwrapper1>();
    list<Asset__c> assetList = new list<Asset__c>();
    list<Asset__c> selectedAssetList = new list<Asset__c>();
    integer currentPageAsset = 1;
    public boolean selectAllAsset{get;set;}
    
    public list<insurancewrapper> iList = new list<insurancewrapper>();
    list<Insurance_Coverage__c> insuranceList = new list<Insurance_Coverage__c>();
    list<Insurance_Coverage__c> selectedInsuranceList = new list<Insurance_Coverage__c>();
    integer currentPageInsurance = 1;
    public boolean selectAllInsurance{get;set;}
    
    public SB_ContractLetterController(ApexPages.StandardController controller)
    {
        contractLetter = (SB_Contract_Letter__c) controller.getRecord();
        attLink = Admin_Setting__c.getInstance('Att URL').text_value__c;
    }
    
    public boolean getDisplayDetail()
    {
        return contractLetter.Letter_Type__c != null;   
    }
    
    public PageReference generateLetter()
    {
        PageReference result = ApexPages.currentPage();
        try {
            contractLetter.Letter_Type__c = selectedLetterType;
            system.debug('Letter Type in generateLetter()-Entered try: '+contractLetter.Letter_Type__c);
            getSelectedBuyout();
            getInactiveSelectedAsset();
            getSelectedAsset();            
            getSelectedInsurance();
            system.debug('Generate'+selectedAssetList);
            if(contractLetter.Letter_Type__c == 'None')
            {
                system.debug('The selected letter is '+contractLetter.Letter_Type__c);
                this.addMessage(ApexPages.Severity.ERROR, Label.Invalid_Letter_Type);
                return result;
            }
            
            system.debug('ref class is: '+ refClass.Class__c);
            if((refClass.Class__c == '2' || refClass.Class__c == '4') && selectedBuyoutList.size() <= 0)
            {
                system.debug('The buyout count is: '+ selectedBuyoutList.size());
                this.addMessage(ApexPages.Severity.ERROR, Label.Buyout_Error);
                return result;
            }
            
            if (contractLetter.Letter_Type__c.contains('Guarantor') && this.DLGuarantorCount() < 1)
            {
                this.addMessage(ApexPages.Severity.ERROR, Label.DL_Error);
                return result;
            }
            if(refClass.Letter_Code__c == 'USOLOBLGPER' && this.DLValidate() == false)
            {
                this.addMessage(ApexPages.Severity.Warning, Label.DL_Warning);
                if (OL1Flag == false)
                {   
                    OL1Flag = true;
                    return result;
                }
            }
            if(refClass.Letter_Code__c == 'USOLOBLGOVRRET' && this.DLValidate() == false)
            {
                this.addMessage(ApexPages.Severity.Warning, Label.DL_Warning);
                if (OL2Flag == false)
                {   
                    OL2Flag = true;
                    return result;
                }
            }
            if(refClass.Letter_Code__c == 'USDLGUARDMD' && this.DLValidate() == false)
            {
                this.addMessage(ApexPages.Severity.Warning, Label.DL_Warning);
                if (DL1Flag == false)
                {   
                    DL1Flag = true;
                    return result;
                }
            }
            if(refClass.Letter_Code__c == 'USDLOBLGDMD' && this.DLValidate() == false)
            {
                this.addMessage(ApexPages.Severity.Warning, Label.DL_Warning);
                if (DL2Flag == false)
                {   
                    DL2Flag = true;
                    return result;
                }
            }
            if((refClass.Class__c == '3' || refClass.Class__c == '5') && selectedInsuranceList.size() <= 0)
            {
                this.addMessage(ApexPages.Severity.ERROR, Label.Insurance_Error);
                return result;
            }
            if(refClass.Class__c == '4' && selectedAssetList.size() <= 0 )
            {
                this.addMessage(ApexPages.Severity.ERROR, Label.Asset_Error);
                return result;
            }
             //1858
             if(refClass.Letter_Code__c == 'USSALESSUPPLTR' && this.Validation() == false)
            {
                this.addMessage(ApexPages.Severity.ERROR, Label.letter_validation1);
                return result;
            }
            //1858
            //2969
            if(refClass.Letter_Code__c == 'USAFFLIENRELLTR' && this.Validation1() == false)
            {
                this.addMessage(ApexPages.Severity.ERROR, Label.contract_status_validation);
                return result;
            }
            //2969

            system.debug('Letter Type in generateLetter()-Before saveResult: '+contractLetter.Letter_Type__c);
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
        contractLetter.Letter_Type__c = selectedLetterType;
        salesforcerequestdocumentSfcontractrequ.SFContractRequest request = null;
        request = util.getXMLRequest(contractLetter, refClass, SelectedBuyoutList,SelectedAssetList,SelectedInsuranceList);
        System.debug('request is ' + request);
        //JTM Changed 09/07/16: Removed WS Security
        //WS_Security__c ws = [SELECT User_Name__c,Password__c, EndPoint__c from WS_Security__c where Name ='WPS' LIMIT 1];
        //System.debug('WS Security is ' + ws.User_Name__c);
        salesforcewebserviceSalesforcerequest.SalesForceRequest_SalesForceRequestHttpPort documentWS = new salesforcewebserviceSalesforcerequest.SalesForceRequest_SalesForceRequestHttpPort();   
        //JTM Changed 09/07/16: Endpoint Modified for Named Credentials
        //documentWS.endpoint_x = Admin_Setting__c.getInstance('WPS URL').text_value__c + '/SalesForceWebServiceWeb/sca/SalesForceRequest';    
        //documentWS.endpoint_x = 'callout:GISDataPower_FPDMiddleware_SB/SalesForceWebServiceWeb/sca/SalesForceRequest';
        //JTM Change 05/01/17: IIB Project
        documentWS.endpoint_x = 'callout:GISDataPower_FPDMiddleware_SB_ContractLetter';
        documentWS.timeout_x = 60000;
        //system.debug('response should be: ' + documentWS.getCaseLetter(request));
        //JTM Changed 09/07/16: Removed WS Security Variables
        //String response = documentWS.getContractLetter(request, ws.User_Name__c, ws.Password__c);
        String response = documentWS.getContractLetter(request);
        System.debug('***response: '+ response);
        
        String error = toolkit.getError(response);
        System.debug('Erroresponser ='+error);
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
        SB_Contract_Letter__c letterObj = new SB_Contract_Letter__c();
        letterObj.Name = contractLetter.Letter_Type__c;
        letterObj.Contract__c = contractLetter.Contract__c;
        letterObj.Letter_Type__c =  contractLetter.Letter_Type__c;
        letterObj.Letter_Date__c = System.now();
        if(Schema.sObjectType.SB_Contract_Letter__c.isCreateable())
            insert letterObj;       
        Attachment attachment = new Attachment();
        attachment.Body = data;
        attachment.Name = contractLetter.Letter_Type__c+'.pdf';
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
        string source = this.Contractsource(contractLetter.Contract__c);//1722
        List<SelectOption> result = new List<SelectOption>();
        result.add(new SelectOption('None','--None--'));
        Schema.DescribeFieldResult fieldResult = SB_Contract_Letter__c.Letter_Type__c.getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();

        for(Schema.PicklistEntry p : ple)
        {
            If (source == 'NA' )
            {
            if(p.getValue().startsWith('US') || p.getValue().startsWith('Ca') || p.getValue().startsWith('Motor') || p.getValue().startsWith('SA')|| p.getValue().startsWith('CP') || p.getValue().startsWith('Direct') || p.getValue().startsWith('Finance'))
            {result.add(new SelectOption(p.getValue(), p.getValue()));
            system.debug('picklist from NA '+result);
            }
            }
            else if (source == 'other')
            {
            if(p.getValue().startsWith('CP') || p.getValue().startsWith('Finance'))
            {result.add(new SelectOption(p.getValue(), p.getValue()));
            system.debug('picklist from else '+result);  
            }}
        }
        system.debug('Final results from the picklist sections'+result);
        return result;
    }
    
    public List<ContractLetterVO> getLetterList()
    {
        List<ContractLetterVO> result = new List<ContractLetterVO>();
        letterList.clear();
        if(contractLetter.Contract__c != null)
        {
            String contractId = contractLetter.Contract__c;
            letterList = [select Id, toLabel(Letter_Type__c), Letter_Date__c, createddate,(select Id from Attachments)
                          from SB_Contract_Letter__c where SB_Contract_Letter__c.Contract__c =:contractId WITH SECURITY_ENFORCED
                          order by createddate desc] ; 
            
            if(letterList.size()!=0){
                String userName = UserInfo.getUserName();
                for(User useri : [Select Id, TimeZoneSidKey from User where Username = : userName WITH SECURITY_ENFORCED limit 1] ) {
                    userTimeZone = useri.TimeZoneSidKey ;
                }
            }   
        }
        
        for(SB_Contract_Letter__c cl:letterList)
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
        return ([select count() from SB_Contract_Letter__c where Contract__c =: contractLetter.Contract__c] > 0);
        /*List<SB_Contract_Letter__c> result = new List<SB_Contract_Letter__c>();
if(SB_Contract_Letter__c.Contract__c != null)
{
String contractId = contractLetter.Contract__c;
result = [select ID,toLabel(Letter_Type__c),Letter_Date__c from SB_Contract_Letter__c where SB_Contract_Letter__c.Contract__c =:contractId];
}
return result.size() > 0;*/
    }
    
    public PageReference GoToContract(){
        gotocontract = contractLetter.Contract__c;
        pagereference p1 = new PageReference('/' + gotocontract); 
        p1.setRedirect(true);
        return p1;
    }
    
    public class ContractLetterVO
    {
        public SB_Contract_Letter__c letter {get; set;}
        public String attId {get; set;}
        public String link {get; set;}
    }
    
    public integer DLGuarantorCount()
    {
        integer result = [select count() from Guarantors__c where Contract_Number__c =: contractLetter.Contract__c];
        system.debug('Guarantor count ' + result);
        return result;
    }
    
    public boolean DLValidate()
    {
        boolean result = true;
        Contract_c__c selectedContract = [select Deficiency_Balance__c, Deficiency_Buyout__c, Def_Net_Sale_Proceeds__c,
                                          Def_Total_Costs__c, Legal_Expenses__c, Repo_Expenses__c 
                                          from Contract_c__c 
                                          where Id =: contractLetter.Contract__c WITH SECURITY_ENFORCED];
        
        system.debug('selected contract = ' + selectedContract);
        if (selectedContract.Def_Net_Sale_Proceeds__c == null || selectedContract.Deficiency_Balance__c == null || selectedContract.Deficiency_Buyout__c  == null ||
            selectedContract.Def_Total_Costs__c == null || selectedContract.Legal_Expenses__c == null || selectedContract.Repo_Expenses__c == null)
        {
            result = false; 
        }
        return result;
    }
    
    //Methods for dynamic picklist
    
    public void selectLetter()
    {
        try{
            system.debug ('selected letter = ' + selectedLetterType);
            //refClass = [select Name, Class__c, Buyout_Type__c, Letter_Code__c, Country_Code__c, Company_Code__c, Letter_Description__c, Manual_Fields__c
            //            from SB_Ref_Table__c where Name =: selectedLetterType limit 1];
            refClass = [select  Letter_Name__c, Class__c, Buyout_Type__c, Letter_Code__c, Country_Code__c, Company_Code__c, Letter_Description__c, Manual_Fields__c
                        from Letter_Reference_Table__mdt where  Letter_Name__c=: selectedLetterType limit 1];
            bList.clear();
            aList.clear();
            inactiveList.clear();
            iList.clear();
            if (refClass!= null && refClass.class__c == '2')
            {
                queryBuyout();
            }
            if (refClass!= null && (refClass.class__c == '3' || refClass.class__c == '5'))
            {
                queryInsurance();
            }
            if (refClass!= null && refClass.class__c == '4')
            {
                inactivequeryAsset();
                queryAsset();
                queryBuyout();
            }
        }
        catch(exception e){
            this.addMessage(ApexPages.Severity.ERROR, e.getMessage());
        }
        //system.debug ('Selected Ref Class Letter = ' + refClass.Letter_Name__c+ ' and ref class buyout type = ' + refClass.Buyout_Type__c);
    }
    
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
                        //return 0;
                }
                else if(sortExpression == 'TotalManual'){
                    decimal oldVal = (ph.buyout.BO_Man_Total_Buyout__c == NULL)? 0:ph.buyout.BO_Man_Total_Buyout__c;
                    decimal newVal = (buyout.BO_Man_Total_Buyout__c == NULL)? 0:buyout.BO_Man_Total_Buyout__c;
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                        //return 0;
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
                        //return 0;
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
                else if(sortExpression == 'DispositionDate'){
                    Datetime oldVal = (ph.asset.Disposition_Date__c== NULL)? system.now():ph.asset.Disposition_Date__c;
                    Datetime newVal = (asset.Disposition_Date__c== NULL)? system.now():asset.Disposition_Date__c ;
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                       // return 0;   
                }
                else if(sortExpression == 'Inventorydate'){
                    Datetime oldVal = (ph.asset.Inventory_Date__c== NULL)? system.now():ph.asset.Inventory_Date__c;
                    Datetime newVal = (asset.Inventory_Date__c== NULL)? system.now():asset.Inventory_Date__c ;
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                        //return 0;   
                }
            }catch(Exception e){
                return 0;
            }
            return 0;
        }
    }
    
    public class assetwrapper1 implements Comparable{
        public Asset__c asset{get; set;}
        public Boolean selected {get; set;}
        public assetwrapper1(Asset__c a){
            asset = a;
            selected = false;
        }
        public Integer compareTo(Object phw){    
            assetwrapper1 ph = (assetwrapper1)phw;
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
                else if(sortExpression == 'DispositionDate'){
                    Datetime oldVal = (ph.asset.Disposition_Date__c== NULL)? system.now():ph.asset.Disposition_Date__c;
                    Datetime newVal = (asset.Disposition_Date__c== NULL)? system.now():asset.Disposition_Date__c ;
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                       // return 0;   
                }
                else if(sortExpression == 'Inventorydate'){
                    Datetime oldVal = (ph.asset.Inventory_Date__c== NULL)? system.now():ph.asset.Inventory_Date__c;
                    Datetime newVal = (asset.Inventory_Date__c== NULL)? system.now():asset.Inventory_Date__c ;
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                       // return 0;   
                }
            }catch(Exception e){
                return 0;
            }
            return 0;
        }
    }
    
    
    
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
                        //return 0;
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
                        //return 0;
                }
            }catch(Exception e){
                return 0;
            }
            return 0;
        }
    }
    
    //methods for Buyout Wrapper
    private void queryBuyout(){
        
        String contractId = contractLetter.Contract__c;
        String TheQuery = 'select Id, Name, RecordType.Name, Contract__c, BO_Man_Total_Buyout__c, BO_Tax_Total_Buyout__c, SA_Man_Total_Buyout__c, SA_Tax_Total_Buyout__c, CreatedDate, CreatedBy.Name,Per_Diem_Post_Sale_Total__c from Buyout__c'; //ALM 2638 Per_Diem_Post_Sale_Total__c Chetts1
        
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
    
    //methods for Asset Wrapper
    // ------1696 Starts----------- 
    private void queryAsset(){
        
        for(Asset__c a: [select Id, Name, Contract_Number__c, Contract_Number__r.Name, Equipment_Type__c, SerialNumber__c, 
                         Model__c, Disposition_Date__c, Description__c,Inventory_Date__c, Repossession_agent__c, Year__c, Residual_Amount__c
                         
                         //from Asset__c where Contract_Number__c =: contractLetter.Contract__c order by Name]){
                         from Asset__c where Contract_Number__c =: contractLetter.Contract__c
                         and Disposition_Date__c =NULL
                         and Inventory_Date__c=NULL WITH SECURITY_ENFORCED
                         order by Name]){
                             
                             
                             assetwrapper aw = new assetwrapper(a);
                             aList.add(aw);
                         }
        
        total_asset_size = aList.size();
        
    }
    
    //methods for InactiveAsset Wrapper
    private void inactivequeryAsset(){
        
        for(Asset__c a: [select Id, Name, Contract_Number__c, Contract_Number__r.Name, Equipment_Type__c, SerialNumber__c, 
                         Model__c, Disposition_Date__c, Description__c,Inventory_Date__c, Repossession_agent__c, Year__c, Residual_Amount__c
                         
                         //from Asset__c where Contract_Number__c =: contractLetter.Contract__c order by Name]){
                         from Asset__c where Contract_Number__c =: contractLetter.Contract__c
                         and (Disposition_Date__c !=NULL
                              OR Inventory_Date__c!=NULL) WITH SECURITY_ENFORCED
                         order by Name]){
                             
                             
                             assetwrapper1 aw1 = new assetwrapper1(a);
                             inactiveList.add(aw1);
                         }
        
        total_asset_size = inactiveList.size();
        
    }
    
    public list<assetwrapper> getAssetList(){
        return generateAssetList(currentPageAsset, aList);
    }
    
    public list<assetwrapper1> getInactiveAssetList(){
        return generateInactiveAssetList(currentPageAsset, inactiveList);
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
    
    list<assetwrapper1> generateInactiveAssetList(integer cp, list<assetwrapper1> al){
        list<assetwrapper1> listDisplay = new list<assetwrapper1>();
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
        system.debug ('temp column = ' + tmpCol);
        system.debug ('temp Dir = ' + tmpDir);
        sortExpression = (tmpCol != NULL)? tmpCol:'AssetName';
        sortDirection = (tmpDir != NULL)? tmpDir:'ASC';
        sortExp = sortExpression;
        sortDir = sortDirection;
        system.debug ('sort Exp = ' + sortExp);
        system.debug ('sort Dir = ' + sortDir);
        aList.sort();
        inactiveList.sort();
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
        //selectedAssetList.clear();
        system.debug('aList'+aList);
        for(assetwrapper awrapper: aList){
            if(awrapper.selected == true)
                selectedAssetList.add(awrapper.asset);
            system.debug('selectedAssetList'+selectedAssetList);
        }
    }
    
    private void getInactiveSelectedAsset(){
        // selectedAssetList.clear();
        system.debug('inactiveList'+inactiveList);
        for(assetwrapper1 awrapper: inactiveList){
            if(awrapper.selected == true)
                selectedAssetList.add(awrapper.asset);
            system.debug('selectedAssetList'+selectedAssetList);
        }
    }
    
    public Boolean getContainsAsset()
    {
        return (aList.size() > 0);
    }
    
    public Boolean getInactiveContainsAsset()
    {
        return (inactiveList.size() > 0);
    }
    //----------1696 Ends----------- 
    //methods for Insurance Wrapper
    private void queryInsurance(){
        
        for(Insurance_Coverage__c i: [select Id, Name, Coverage_Type__c, Order_Number__c, Expiration_Date__c, Insurance_Company__c
                                      
                                      from Insurance_Coverage__c where Contract__c =: contractLetter.Contract__c and Coverage_Type__c !=  null and Expiration_Date__c != null WITH SECURITY_ENFORCED order by Name]){
                                          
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
    //1722
    private string Contractsource(string conid)
    {
        string result = null;
        try{
            string ContrId = conid ;
          Contract_c__c Conobjsource  = [select id, SOURCE__c from Contract_c__c where id =:ContrId WITH SECURITY_ENFORCED];
            String source = null;
            if(Conobjsource !=null  && Conobjsource.SOURCE__c != null)
            {source = Conobjsource.SOURCE__c ; }
            system.debug('source string = ' + source);

            if (source.startsWith('CA') || source.startsWith('US') || source.startsWith('TSYS') || source.startsWith('FCC'))
            {
            result = 'NA';
            }
           
            else { result = 'other'; }
        }
        catch(Exception e)
        {
            system.debug(e);
        }
        return result;
    }
    //1858
    private Boolean Validation()
    {
        return ( [select count() from Contract_c__c where Id =: contractLetter.Contract__c and Program_Type__c in( '03 L/P-Fixed'  , '23 L/P-Float-Fxd Pmt' ) and Contract_Status__c != 'DISPOSED' and Termination_Date__c < LAST_N_DAYS:30 ]> 0);
    }
    //1858 end
    //2969
    private Boolean Validation1()
    {
     return ([select count() from Contract_c__c where Id =: contractLetter.Contract__c and Contract_Status__c = 'DISPOSED' ]>0);
    }
    //2969    
    
}