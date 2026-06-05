/*This is a controller class for LEX_SB_GenerateAcctLetterC Lighting component that allows users to generate Account letters. The 
functionality is launced from an account layout with the Quick Action "New Account Letter". Component captures information needed
for the letter based on the letter type and uses a webservice to generate the letter as a pfd which inturn is saved as an attachment
to the Account Letter object created.LRT object converted into LRT Metadata */
public with sharing class LEX_SB_GenerateAcctLetterController {
    @Auraenabled
    public static List<GC_Utility.PicklistOption> getLetterTypes(string accountId)
    {
        List<GC_Utility.PicklistOption> result = new List<GC_Utility.PicklistOption>();
        
        string source = getAccountsource(accountId);
        Schema.DescribeFieldResult fieldResult = SB_Account_Letter__c.Letter_Type__c.getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
        for(Schema.PicklistEntry p : ple)
        {
            //Modified by shravya channamadhavuni for SCTASK3824325 START
            if(source == 'NA')
            {
                if(p.getValue().startsWith('AUS') || p.getValue().startsWith('US') ||p.getValue().startsWith('FR')|| p.getValue().startsWith('CA')|| p.getValue().startsWith('Ca') || p.getValue().startsWith('CF') || p.getValue().startsWith('CM')||p.getValue().startsWith('CP') ||p.getValue().startsWith('Final')|| p.getValue().startsWith('Monthly')||p.getValue().startsWith('Lease') || p.getValue().startsWith('Tax') ||p.getValue().startsWith('End')||p.getValue().startsWith('MED')||p.getValue().startsWith('MX'))
                {
                    result.add(new GC_Utility.PicklistOption(p.getValue(), p.getValue()));                    
                } 
            }
            //Modified by shravya channamadhavuni for SCTASK3824325 END

            If(source == 'Anzi')
            {
                if(p.getValue().startsWith('CM')|| p.getValue().startsWith('CP') || p.getValue().startsWith('AU'))
                {
                    result.add(new GC_Utility.PicklistOption(p.getValue(), p.getValue()));                    
                }  
            }
            if(source == 'other')
            {
                if(p.getValue().startsWith('CM')|| p.getValue().startsWith('CP'))
                {
                    result.add(new GC_Utility.PicklistOption(p.getValue(), p.getValue()));         
                }
            }
        }
        return result;
    }
    
    @Auraenabled
    public static List<GC_Utility.PicklistOption> getRepoTypes()
    {
        List<GC_Utility.PicklistOption> result = new List<GC_Utility.PicklistOption>();
        Schema.DescribeFieldResult fieldResult = SB_Account_Letter__c.Repossession_Type__c.getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
        for(Schema.PicklistEntry p : ple)
        {
            result.add(new GC_Utility.PicklistOption(p.getValue(), p.getValue()));    
        }
        return result;
    }
    
    @Auraenabled
    public static List<GC_Utility.PicklistOption> getActionTakenTypes()
    {
        List<GC_Utility.PicklistOption> result = new List<GC_Utility.PicklistOption>();
        Schema.DescribeFieldResult fieldResult = SB_Account_Letter__c.Action_Taken__c.getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
        for(Schema.PicklistEntry p : ple)
        {
            result.add(new GC_Utility.PicklistOption(p.getValue(), p.getValue()));    
        }
        return result;
    }
    
    @Auraenabled
    public static GC_Utility.DetailedResponse generateAccountLetter(string selectedLetterType, string accountId, SB_Account_Letter__c accountLetter, 
                                                                    string selectedAssetsJSON, string selectedActiveContractListJSON, 
                                                                    string selectedInactiveContractListJSON,Letter_Reference_Table__mdt refClass)
    {
        
        GC_Utility.DetailedResponse  response = new GC_Utility.DetailedResponse();
        try {
            List<AssetWrapper> selectedAssets = (List<AssetWrapper>)JSON.deserialize(selectedAssetsJSON, List<AssetWrapper>.class);
            List<ContractWrapper> selectedActiveContractList = (List<ContractWrapper>)JSON.deserialize(selectedActiveContractListJSON, List<ContractWrapper>.class);
            List<ContractWrapper> selectedInactiveContractList = (List<ContractWrapper>)JSON.deserialize(selectedInactiveContractListJSON, List<ContractWrapper>.class);
            
            boolean isMonthlyAudit = validateType(selectedLetterType);       
            
            if(isMonthlyAudit == true && (accountLetter.Audit_Date__c > system.today() || accountLetter.Audit_Date__c == null)){
                response.message = Label.Invalid_Audit_Date;
                response.isSUccess = false;                
                return response;
            }
            
            
            return saveLetter(selectedLetterType, accountId, accountLetter, selectedAssets, selectedActiveContractList, 
                              selectedInactiveContractList, refClass);
        }
        catch(Exception e)
        {
            response.message = e.getMessage();
            response.isSUccess = false;
        }
        return response;
    }
    
    private static GC_Utility.DetailedResponse saveLetter(string selectedLetterType, string accountId, SB_Account_Letter__c accountLetter, 
                                                          List<AssetWrapper> selectedAssets, List<ContractWrapper> selectedActiveContractList, 
                                                          List<ContractWrapper> selectedInactiveContractList,Letter_Reference_Table__mdt refClass){
                                                              GC_Utility.DetailedResponse saveResponse= new GC_Utility.DetailedResponse();
                                                              saveResponse.isSUccess = true;
                                                              
                                                              //get a single list of selected contracts
                                                              List<Contract_c__c> selectedcontractList  = new  List<Contract_c__c>();
                                                              if(selectedActiveContractList != null){
                                                                  for(ContractWrapper cw: selectedActiveContractList){
                                                                      selectedcontractList.add(cw.contract);
                                                                  }
                                                              }
                                                              if(selectedInactiveContractList != null){
                                                                  for(ContractWrapper cw: selectedInactiveContractList){
                                                                      selectedcontractList.add(cw.contract);
                                                                  }
                                                              }
                                                              
                                                              //get list of Asset__c
                                                              List<Asset__c> selectedAssetList  = new  List<Asset__c>();
                                                              if(selectedAssets != null){
                                                                  for(AssetWrapper aw: selectedAssets){
                                                                      selectedAssetList.add(aw.asset);
                                                                  }
                                                              }
                                                              
                                                              accountLetter.Letter_Type__c = selectedLetterType;
                                                              accountLetter.Account__c = accountId;
                                                              
                                                              salesforcerequestdocumentSfaccountreque.SFAccountRequest request = null;
                                                              request = new SB_AccountLetterUtil().getXMLRequest(accountLetter, refClass, selectedAssetList,selectedcontractList);
                                                              
                                                              salesforcewebserviceSalesforcerequest.SalesForceRequest_SalesForceRequestHttpPort documentWS = new salesforcewebserviceSalesforcerequest.SalesForceRequest_SalesForceRequestHttpPort();         
                                                              documentWS.endpoint_x = 'callout:GISDataPower_FPDMiddleware_SB_AccountLetter';
                                                              documentWS.timeout_x = 60000;
                                                              String response = documentWS.getAccountLetter(request);
                                                              
                                                              SB_Utility toolkit = new SB_Utility();
                                                              String error = toolkit.getError(response);
                                                              if(error == null) {
                                                                  
                                                                  String att = toolkit.getAttachment(response);
                                                                  saveAttachment(att, accountLetter);
                                                              }
                                                              else
                                                              {
                                                                  saveResponse.message = 'Error Occured processing the request ['+error+']';
                                                                  saveResponse.isSUccess = false; 
                                                              }
                                                              return saveResponse;
                                                          }
    
    public static void saveAttachment(String att, SB_Account_Letter__c letterObj)
    {
        
        Blob data = EncodingUtil.base64Decode(att);
        letterObj.Name = letterObj.Letter_Type__c;        
        letterObj.Letter_Date__c = System.now();
        if(Schema.sObjectType.SB_Account_Letter__c.isCreateable())
            insert letterObj;   
        
        //create attachment  
        Attachment attachment = new Attachment();
        attachment.Body = data;        
        attachment.Name = letterObj.Letter_Type__c+'.pdf';        
        attachment.ContentType = 'application/pdf';        
        attachment.IsPrivate = false;        
        attachment.ParentId = letterObj.Id;
        if(Schema.sObjectType.Attachment.isCreateable())        
            insert attachment;    
    }
    
    public static boolean validateType(string selectedLetterType)
    {
        boolean result = false;
        
        Letter_Reference_Table__mdt ref = [select Class__c from Letter_Reference_Table__mdt where Letter_Name__c =: selectedLetterType WITH SECURITY_ENFORCED limit 1];
        if (ref.Class__c != null && ref.Class__c == '1')
        {
            result = true;
        }
        return result;
    }
    
    @Auraenabled
    public static List<AcctLetterVO> getLetterList(string accountId)
    {
        List<AcctLetterVO> result = new List<AcctLetterVO>();        
        
        List<SB_Account_Letter__c> letterList = [select Id, toLabel(Letter_Type__c), Letter_Date__c, 
                                                 createddate,(select Id from Attachments)
                                                 from SB_Account_Letter__c 
                                                 where SB_Account_Letter__c.Account__c =:accountId WITH SECURITY_ENFORCED 
                                                 order by createddate desc] ;              
        
        if(!letterList.isEmpty()){
            string attLink = Admin_Setting__c.getInstance('Att URL').text_value__c;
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
        }
        return result;
    }
    
    @Auraenabled
    public static RefClassResponseWrapper getRefClass(string selectedLetterType, string accountId)
    {   RefClassResponseWrapper response = new RefClassResponseWrapper();
     response.isSUccess = true;
     
     try{
         
         Letter_Reference_Table__mdt refClass = [select Letter_Name__c, Class__c, Letter_Code__c, Country_Code__c, Company_Code__c, 
                                                 Letter_Description__c, Manual_Fields__c
                                                 from Letter_Reference_Table__mdt
                                                 where Letter_Name__c =: selectedLetterType WITH SECURITY_ENFORCED limit 1];
         response.refClass = refClass;
         
         if (refClass.class__c == '2')
         {
             response.assets = queryAsset(accountId);
             if(response.assets.isEmpty()){
                 response.isSUccess = false;
                 response.message = label.Missing_Buyouts;
                 return response;
             }                
         }
         // if (refClass.Letter_Code__c =='USACCREPOSLTR' && refClass.class__c == NULL)//commented for 2964 ALM
         if (refClass!= null && refClass.class__c== '7') //2964 ALM
         {                
             response.activeContractList = queryContract(accountId);
             response.inactiveContractList = queryInactiveContract(accountId);
         }
         
     }
     catch(exception e){
         response.isSUccess = false;
         response.message = e.getMessage();          
     }
     return response;
    } 
    
    @TestVisible
    private static List<AssetWrapper>  queryAsset(string accountId){
        List<AssetWrapper> aList = new List<AssetWrapper>();
        list<Contract_c__c> contractIds = [select Id 
                                           from Contract_c__c 
                                           where Account__c =: accountId];
        
        for(Asset__c a: [select Id, Name, Contract_Number__c, Contract_Number__r.Name, Contract_Number__r.Manual_Buyout_Count__c, 
                         Equipment_Type__c, SerialNumber__c, Model__c, Description__c
                         from Asset__c 
                         where Contract_Number__c IN: contractIds and Contract_Number__r.Manual_Buyout_Count__c > 0 
                         order by Contract_Number__r.Name]){                             
                             AssetWrapper aw = new AssetWrapper(a);
                             aList.add(aw);
                             
                         }
        return aList;
        
    }
    
    public static List<ContractWrapper> queryContract(string accountId){
        List<ContractWrapper> contractList = new List<ContractWrapper> ();
        
        for(contract_c__c c:  [select Id, name, Active_Assets__c,Past_Due_Total__c ,Contract_Type__c,Default_Flag__c,
                               Next_Due_Date__c,Balance_Remaining__c,Repo_Flag__c,Total_Past_Due__c,Mod_Flag__c,Contract_Status__c,
                               RecordTypeId, RecordType.Name  
                               from Contract_c__c 
                               where Account__c =: accountId 
                               and (Active_Assets__c!=0 AND Active_Assets__c!=null)  
                               order by Name]){                                   
                                   ContractWrapper cw = new ContractWrapper(c);
                                   contractList.add(cw);
                                   
                               }
        return contractList;
        
    }
    public static List<ContractWrapper> queryInactiveContract(string accountId){
        List<ContractWrapper> contractList = new List<ContractWrapper> ();
        for(contract_c__c c:  [select Id, name, Active_Assets__c,Past_Due_Total__c ,Contract_Type__c,Default_Flag__c,
                               Next_Due_Date__c,Balance_Remaining__c,Repo_Flag__c,Total_Past_Due__c,Mod_Flag__c,Contract_Status__c,
                               RecordTypeId, RecordType.Name 
                               from Contract_c__c 
                               where Account__c =:accountId
                               and (Active_Assets__c=0 OR Active_Assets__c=null)  
                               order by Name]){
                                   
                                   
                                   ContractWrapper cw = new ContractWrapper(c);
                                   contractList.add(cw);
                                   
                               }
        return contractList;
        
    }
    
    public class RefClassResponseWrapper implements GC_Aattributeable{
        @Auraenabled
        public string message {get;set;}
        @Auraenabled
        public boolean isSuccess {get;set;}
        @Auraenabled
        public Letter_Reference_Table__mdt refClass {get;set;}
        @Auraenabled
        public List<AssetWrapper> assets {get;set;}
        @Auraenabled
        public List<ContractWrapper> activeContractList {get;set;}
        @Auraenabled
        public List<ContractWrapper> inactiveContractList {get;set;}
        
        
        
        public RefClassResponseWrapper(){
            assets = new List<AssetWrapper>();
            activeContractList = new List<ContractWrapper>();
            inactiveContractList = new List<ContractWrapper>();
        }
    }
    
    private static string getAccountsource (string accid)
    {
        
        string result = null;
        try {
            Account AccObj = [select Source__c from Account where id=:accid WITH SECURITY_ENFORCED];
            String source = null;
            if(AccObj != null && AccObj.Source__c != null)
            {
                source = AccObj.Source__c; 
            }
            if (source.startsWith('CA') || source.startsWith('US') || source.startsWith('FR') || source.startsWith('TSYS') || source.startsWith('FCC'))
            {
                result = 'NA';
            }
            else if (source.startsWith('AU') )
            {
                result = 'Anzi';
            }
            else{ result = 'other' ; }
        }
        catch(Exception e)
        {
            System.debug(e);
        }
        return result;
    }
    
    public class AcctLetterVO implements GC_Aattributeable
    {
        @Auraenabled
        public SB_Account_Letter__c letter {get;set;}
        @Auraenabled
        public String attId {get;set;}
        @Auraenabled
        public String link {get; set;}
    }
    
    /* a wrapper class that is used to represent an asset in the UI*/
    public class AssetWrapper implements GC_Aattributeable{
        @Auraenabled 
        public string id {get;set;}
        @Auraenabled 
        public string assetNumber {get;set;}
        @Auraenabled 
        public string assetUrl {get;set;}
        @Auraenabled 
        public string contractNumber {get;set;}
        @Auraenabled 
        public string contractUrl {get;set;}
        @Auraenabled 
        public string assetType {get;set;}
        @Auraenabled 
        public string serialNumber {get;set;}
        @Auraenabled 
        public string assetModel {get;set;}
        @Auraenabled 
        public Asset__c asset {get;set;}
        
        public AssetWrapper (Asset__c asset){
            id = asset.Id;
            assetUrl = '/' + asset.Id;
            assetNumber = asset.Name;
            contractNumber = asset.Contract_Number__r.Name;
            contractUrl = '/' + asset.Contract_Number__r.Id;
            assetType = asset.Equipment_Type__c;
            serialNumber = asset.SerialNumber__c;
            assetModel = asset.Model__c;
            this.asset = asset;
        }
    }
    
    /* a wrapper class that is used to represent a Contract in the UI*/
    public class ContractWrapper implements GC_Aattributeable{
        @Auraenabled 
        public string id {get;set;}
        @Auraenabled 
        public string contractName {get;set;}
        @Auraenabled 
        public string recordTypeName {get;set;}
        @Auraenabled 
        public string contractType {get;set;}
        @Auraenabled 
        public boolean defaultFlag {get;set;}
        @Auraenabled 
        public Date nextDueDate {get;set;}
        @Auraenabled 
        public Decimal balanceRemaining {get;set;}
        @Auraenabled 
        public Integer activeAssets {get;set;}
        @Auraenabled 
        public boolean repoFlag {get;set;}
        @Auraenabled 
        public Decimal totalPastDue {get;set;}
        @Auraenabled 
        public boolean modificationFlag {get;set;}
        @Auraenabled 
        public String contractStatus {get;set;}   
        @Auraenabled 
        public contract_c__c contract {get;set;}    
        
        public ContractWrapper (contract_c__c contract){
            id = contract.Id;
            contractName = contract.Name;
            recordTypeName = contract.RecordType.Name;
            contractType = contract.Contract_Type__c;
            defaultFlag = contract.Default_Flag__c;
            nextDueDate = contract.Next_Due_Date__c;
            balanceRemaining = contract.Balance_Remaining__c;
            activeAssets = Integer.valueof(contract.Active_Assets__c);
            repoFlag = contract.Repo_Flag__c;
            totalPastDue = contract.Past_Due_Total__c;
            modificationFlag = contract.Mod_Flag__c;
            contractStatus = contract.Contract_Status__c;
            this.contract = contract;
        }
    }
    
    /*a wrapper class to represent field labels used in the lighting component.*/
    public class FieldLabels implements GC_Aattributeable
    {   
        @Auraenabled
        public String letterType {get; set;}
        @Auraenabled
        public string auditDate {get; set;}
        @Auraenabled
        public String agencyName {get; set;}
        @Auraenabled
        public String repossessionType {get; set;}
        @Auraenabled
        public String actionTaken {get; set;}
        @Auraenabled
        public String repossessionCoordinator {get; set;}
        @Auraenabled
        public String additionalComments {get; set;}
        @Auraenabled
        public String contactName {get; set;}
        @Auraenabled
        public String companyName {get; set;}
        @Auraenabled
        public String address1 {get; set;}
        @Auraenabled
        public String address2 {get; set;}
        @Auraenabled
        public String DealerThirdParty {get; set;}
        @Auraenabled
        public String LeaseExtensionReturntoLessor {get; set;}
        
    }
    
    /*method populates all labesl used in the lighting component by using a field describe call on each of them.*/
    @Auraenabled
    public static FieldLabels getFieldLabels(){
        FieldLabels labels = new FieldLabels();
        labels.letterType = Schema.SB_Account_Letter__c.fields.Letter_Type__c.getDescribe().getLabel();
        labels.auditDate = Schema.SB_Account_Letter__c.fields.Audit_Date__c.getDescribe().getLabel();
        labels.agencyName = Schema.SB_Account_Letter__c.fields.Agency_Name__c.getDescribe().getLabel();
        labels.repossessionType = Schema.SB_Account_Letter__c.fields.Repossession_Type__c.getDescribe().getLabel();     
        labels.actionTaken = Schema.SB_Account_Letter__c.fields.Action_Taken__c.getDescribe().getLabel();       
        labels.repossessionCoordinator = Schema.SB_Account_Letter__c.fields.Repossession_Coordinator__c.getDescribe().getLabel();
        labels.additionalComments = Schema.SB_Account_Letter__c.fields.Additional_Comments__c.getDescribe().getLabel();
        labels.contactName = Schema.SB_Account_Letter__c.fields.Contact_Name__c.getDescribe().getLabel();
        labels.companyName = Schema.SB_Account_Letter__c.fields.Company_Name__c.getDescribe().getLabel();
        labels.address1 = Schema.SB_Account_Letter__c.fields.Address1__c.getDescribe().getLabel();
        labels.address2 = Schema.SB_Account_Letter__c.fields.Address2__c.getDescribe().getLabel();  
        labels.DealerThirdParty = Schema.SB_Account_Letter__c.fields.Dealer_ThirdParty__c.getDescribe().getLabel();
        labels.LeaseExtensionReturntoLessor  = Schema.SB_Account_Letter__c.fields.Lease_Extension_Return_to_Lessor__c.getDescribe().getLabel();
        return labels;
    }
}