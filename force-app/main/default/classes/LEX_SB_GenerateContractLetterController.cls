/* This is a controller class for LEX_SB_GenerateContractLetter lightning component that allows users to generate Contract letters
for contracts by providing information about associated Buyout, Insurance and asset records. The functionality is launched from the 
contract page layout using a quick action.*/
public with sharing class LEX_SB_GenerateContractLetterController {

    @Auraenabled
    public static List<GC_Utility.PicklistOption> getLetterTypes(string contractId)
    {
        string source = getContractsource(contractId);
        List<GC_Utility.PicklistOption> result = new List<GC_Utility.PicklistOption>();
        
        Schema.DescribeFieldResult fieldResult = SB_Contract_Letter__c.Letter_Type__c.getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();

        for(Schema.PicklistEntry p : ple)
        {
            if (source == 'NA' )
            {
                if(p.getValue().startsWith('US') || p.getValue().startsWith('Ca') || p.getValue().startsWith('Motor') || p.getValue().startsWith('SA')|| p.getValue().startsWith('CP') || p.getValue().startsWith('Direct') || p.getValue().startsWith('Finance'))
                {
                    result.add(new GC_Utility.PicklistOption(p.getValue(), p.getValue()));
            
                }
            }
            else if (source == 'other')
            {
                if(p.getValue().startsWith('CP') || p.getValue().startsWith('Finance'))
                {
                    result.add(new GC_Utility.PicklistOption(p.getValue(), p.getValue()));
            
                }
            }
        }
        return result;
    }
    //adding customerName method parameter to capture customer name from UI and place it in generated contact letter //chetts1
    @Auraenabled
    public static GC_Utility.DetailedResponse generateContractLetter(string selectedLetterType, string contractId, 
                                                            string selectedBuyoutListJSON,
                                                            string selectedInsuranceListJSON, string selectedAtiveAssetsListJSON,
                                                            string selectedInactiveAssetsListJSON, Letter_Reference_Table__mdt refClass,
                                                            string warningPresened,string customerName)
    {
        GC_Utility.DetailedResponse  response = new GC_Utility.DetailedResponse();
        try {  
            List<Buyoutwrapper> selectedBuyoutList =  (List<Buyoutwrapper>)JSON.deserialize(selectedBuyoutListJSON, List<Buyoutwrapper>.class);
            List<Insurancewrapper> selectedInsuranceList =  (List<Insurancewrapper>)JSON.deserialize(selectedInsuranceListJSON, List<Insurancewrapper>.class);
            List<Assetwrapper> selectedAtiveAssetsList =  (List<Assetwrapper>)JSON.deserialize(selectedAtiveAssetsListJSON, List<Assetwrapper>.class);
            List<Assetwrapper> selectedInactiveAssetsList =  (List<Assetwrapper>)JSON.deserialize(selectedInactiveAssetsListJSON, List<Assetwrapper>.class);

            //get a single list of selected assets
            List<Asset__c> selectedAssetList  = new  List<Asset__c>();
            if(selectedAtiveAssetsList != null){
                for(Assetwrapper aw: selectedAtiveAssetsList){
                    selectedAssetList.add(aw.asset);
                }
            }
            if(selectedInactiveAssetsList != null){
                for(Assetwrapper aw: selectedInactiveAssetsList){
                    selectedAssetList.add(aw.asset);
                }
            }

            //get list of selected buyouts
            List<Buyout__c> selectedBuyOuts  = new  List<Buyout__c>();
            if(selectedBuyoutList != null){
                for(Buyoutwrapper bw: selectedBuyoutList){
                    selectedBuyOuts.add(bw.buyout);
                }
            }

            //get list of selected insurance
            List<Insurance_Coverage__c> selectedInsurance = new List<Insurance_Coverage__c>();
            if(selectedInsuranceList != null){
                for(Insurancewrapper iw: selectedInsuranceList){
                    selectedInsurance.add(iw.insurance);
                }
            }


            if(selectedLetterType.contains('Guarantor') && dLGuarantorCount(contractId) < 1)
            {
                response.message = Label.DL_Error;
                response.isSUccess = false;
                return response;
            }
            if((refClass.Letter_Code__c  == 'USOLOBLGPER'  || refClass.Letter_Code__c == 'USOLOBLGOVRRET' || 
                refClass.Letter_Code__c == 'USDLGUARDMD' || refClass.Letter_Code__c == 'USDLOBLGDMD') 
            && dLValidate(contractId) == false)
            {
                if(Boolean.valueof(warningPresened) == false){
                    response.message = Label.DL_Warning;
                    response.isSUccess = true;
                    return response;
                }
                
            }

            if(refClass.Class__c == '4' && selectedAssetList.size() == 0 )
            {
                response.message = Label.Asset_Error;
                response.isSUccess = false;
                return response;
            }
            
            if(refClass.Letter_Code__c == 'USSALESSUPPLTR' && Validation(contractId) == false)
            {
                
                response.message = Label.letter_validation1;
                response.isSUccess = false;
                return response;
            }         
            
            return saveLetter(selectedLetterType, contractId, refClass, selectedAssetList, selectedBuyOuts, selectedInsurance, customerName); //chetts1
            
        }
        catch(Exception e)
        {
            response.message = e.getMessage();
            response.isSUccess = false;
        }
        return response;
    }
    //adding cname parameter to capture the customer name from the UI and place it in the document/generated contact letter //chetts1
    private static GC_Utility.DetailedResponse saveLetter(string selectedLetterType, string contractId, Letter_Reference_Table__mdt refClass,
                                                            List<Asset__c> selectedAssetList, List<Buyout__c> selectedBuyOuts , 
                                                            List<Insurance_Coverage__c> selectedInsurance, String cName)
    {
        GC_Utility.DetailedResponse saveResponse= new GC_Utility.DetailedResponse();
        saveResponse.isSUccess = true;
        
        SB_Contract_Letter__c contractLetter = new SB_Contract_Letter__c();
        contractLetter.Letter_Type__c = selectedLetterType;
        contractLetter.Contract__c = contractId;
        //passing customer name value from the LEX UI //chetts1
        contractLetter.cName__c = cName;
        salesforcerequestdocumentSfcontractrequ.SFContractRequest request = null;
        request = new SB_ContractLetterUtil().getXMLRequest(contractLetter, refClass, selectedBuyOuts,selectedAssetList,selectedInsurance);
        
        salesforcewebserviceSalesforcerequest.SalesForceRequest_SalesForceRequestHttpPort documentWS = new salesforcewebserviceSalesforcerequest.SalesForceRequest_SalesForceRequestHttpPort();   
        
        documentWS.endpoint_x = 'callout:GISDataPower_FPDMiddleware_SB_ContractLetter';
        documentWS.timeout_x = 60000;
        
        String response = documentWS.getContractLetter(request);
        
        SB_Utility toolkit = new SB_Utility();
        String error = toolkit.getError(response);
        
        if(error == null) {
            
            String att = toolkit.getAttachment(response);
            saveAttachment(att, contractLetter);
        }
        else
        {
            saveResponse.message = 'Error Occured processing the request ['+error+']';
            saveResponse.isSUccess = false;
            
        }
        return saveResponse;
    }
    
    public static void saveAttachment(String att, SB_Contract_Letter__c letterObj)
    {        
        Blob data = EncodingUtil.base64Decode(att);        
        letterObj.Name = letterObj.Letter_Type__c;        
        letterObj.Letter_Date__c = System.now();
        if(Schema.sObjectType.SB_Contract_Letter__c.isCreateable())
        	insert letterObj; 

        Attachment attachment = new Attachment();
        attachment.Body = data;
        attachment.Name = letterObj.Letter_Type__c+'.pdf';
        attachment.ContentType = 'application/pdf';
        attachment.IsPrivate = false;
        attachment.ParentId = letterObj.Id;
        if(Schema.sObjectType.Attachment.isCreateable())
        	insert attachment;
    }

    @Auraenabled
    public static List<ContractLetterVO> getLetterList(string contractId)
    {
        List<ContractLetterVO> result = new List<ContractLetterVO>();
        
        List<SB_Contract_Letter__c> letterList = [select Id, toLabel(Letter_Type__c), Letter_Date__c, createddate,
                                                (select Id from Attachments)
                                                from SB_Contract_Letter__c 
                                                where Contract__c =:contractId WITH SECURITY_ENFORCED 
                                                order by createddate desc] ;        
        if(!letterList.isEmpty()){
            string attLink = Admin_Setting__c.getInstance('Att URL').text_value__c;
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
        }
        return result;
    }

    @Auraenabled
    public static RefClassResponseWrapper getRefClass(string selectedLetterType, string contractId)
    {   RefClassResponseWrapper response = new RefClassResponseWrapper();
        response.isSUccess = true;
        try{

            Letter_Reference_Table__mdt refClass = [select Letter_Name__c, Class__c, Letter_Code__c, Country_Code__c, Company_Code__c, 
                                        Letter_Description__c, Manual_Fields__c, Buyout_Type__c
                                        from Letter_Reference_Table__mdt 
                                        where Letter_Name__c =: selectedLetterType WITH SECURITY_ENFORCED limit 1];
            response.refClass = refClass;

            if (refClass.class__c == '2' || refClass.class__c == '4')
            {
                response.buyouts = queryBuyout(contractId, refClass);
                if(response.buyouts.isEmpty()){
                    response.isSUccess = false;
                    response.message = label.Missing_Buyouts;
                    return response;
                }                
            }
            if(refClass.class__c == '3' || refClass.class__c == '5'){
                response.insuranceList = queryInsurance(contractId);
                if(response.insuranceList.isEmpty()){
                    response.isSUccess = false;
                    response.message = label.Missing_Insurance;
                    return response;
                } 
            }
            if (refClass.class__c == '4')
            {               
                response.inactiveAssetsList = queryInactiveAsset(contractId);
                response.activeAssetsList = queryAsset(contractId);
            }
            
        }
        catch(exception e){
            response.isSUccess = false;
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
        @Auraenabled
        public List<Buyoutwrapper> buyouts {get;set;}
        @Auraenabled
        public List<Insurancewrapper> insuranceList {get;set;}
        @Auraenabled
        public List<Assetwrapper> activeAssetsList {get;set;} 
        @Auraenabled
        public List<Assetwrapper> inactiveAssetsList {get;set;}         

        public RefClassResponseWrapper(){
            buyouts = new List<Buyoutwrapper>();
            insuranceList = new List<Insurancewrapper>();
            activeAssetsList = new List<Assetwrapper>();
            inactiveAssetsList = new List<Assetwrapper>();
        }
    }


    private static List<Buyoutwrapper> queryBuyout(string contractId, Letter_Reference_Table__mdt refClass){
        
        List<Buyoutwrapper> bList = new List<Buyoutwrapper>();
        String theQuery = 'select Id, Name, RecordType.Name, Contract__c, BO_Man_Total_Buyout__c, BO_Tax_Total_Buyout__c, SA_Man_Total_Buyout__c, SA_Tax_Total_Buyout__c, CreatedDate, CreatedBy.Name from Buyout__c';
        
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
        
        list<Buyout__c> buyoutList = Database.query(theQuery);
        
        for(Buyout__c b: buyoutList)
        {
            Buyoutwrapper bw = new Buyoutwrapper(b);
            bList.add(bw);
        }
        return bList;
    }    

    public class Buyoutwrapper implements GC_Aattributeable{
        @Auraenabled
        public Buyout__c buyout {get; set;}
        @Auraenabled
        public string buyoutName {get; set;}
        @Auraenabled
        public string buyoutURL {get; set;}
        @Auraenabled
        public string buyoutType {get; set;}
        @Auraenabled
        public Decimal buyoutTotalManual {get; set;}
        @Auraenabled
        public Decimal buyoutTotalTaxLease {get; set;}
        @Auraenabled
        public Decimal buyoutTotalSAManual {get; set;}
        @Auraenabled
        public Decimal buyoutTotalSATaxLease {get; set;}
        @Auraenabled
        public DateTime createdDate {get; set;}
        @Auraenabled
        public string createdByName {get; set;}

        public Buyoutwrapper(Buyout__c b){
            buyout = b;
            buyoutName = b.Name;
            buyoutURL = '/' + b.Id;
            buyoutType = b.RecordType.Name;
            buyoutTotalManual = b.BO_Man_Total_Buyout__c;
            buyoutTotalTaxLease = b.BO_Tax_Total_Buyout__c;
            buyoutTotalSAManual = b.SA_Man_Total_Buyout__c;
            buyoutTotalSATaxLease = b.SA_Tax_Total_Buyout__c;
            createdDate = b.CreatedDate;
            createdByName = b.createdby.Name;
        }
    }
    @TestVisible
    private static List<Assetwrapper> queryAsset(string contractId){
        List<Assetwrapper> assetList = new List<Assetwrapper>();
        for(Asset__c a: [select Id, Name, Contract_Number__c, Contract_Number__r.Name, Equipment_Type__c, SerialNumber__c, 
                         Model__c, Disposition_Date__c, Description__c,Inventory_Date__c, Repossession_agent__c, Year__c, Residual_Amount__c
                         from Asset__c where Contract_Number__c =: contractId
                         and Disposition_Date__c =NULL
                         and Inventory_Date__c=NULL
                         order by Name]){                            
                             
            Assetwrapper aw = new Assetwrapper(a);
            assetList.add(aw);
        }
        return assetList;        
    }
    @Testvisible
    private static List<Assetwrapper> queryInactiveAsset(string contractId){
        List<Assetwrapper> assetList = new List<Assetwrapper>();
        for(Asset__c a: [select Id, Name, Contract_Number__c, Contract_Number__r.Name, Equipment_Type__c, SerialNumber__c, 
                         Model__c, Disposition_Date__c, Description__c,Inventory_Date__c, Repossession_agent__c, Year__c, Residual_Amount__c
                         from Asset__c where Contract_Number__c =: contractId
                         and (Disposition_Date__c !=NULL
                              OR Inventory_Date__c!=NULL)
                         order by Name]){                             
            Assetwrapper aw = new Assetwrapper(a);
            assetList.add(aw);
        }
        return assetList;        
    }

    public class Assetwrapper implements GC_Aattributeable{
        @Auraenabled
        public Asset__c asset{get; set;}
        @Auraenabled
        public string assetNumber{get; set;}
        @Auraenabled
        public string assetUrl{get; set;}
        @Auraenabled
        public string assetType{get; set;}
        @Auraenabled
        public string serialNumber{get; set;}
        @Auraenabled
        public string assetModel{get; set;}
        @Auraenabled
        public Date dispositiondate{get; set;}
        @Auraenabled
        public Date inventorydate{get; set;}
        
        public Assetwrapper(Asset__c a){
            asset = a;
            assetNumber = a.Name;
            assetUrl = '/' + a.Id;
            assetType = a.Equipment_Type__c;
            serialNumber = a.SerialNumber__c;
            assetModel = a.Model__c;
            dispositiondate = a.Disposition_Date__c;
            inventorydate = a.Inventory_Date__c;
        }

    }
    @TestVisible
    private static List<Insurancewrapper> queryInsurance(string contractId){
        List<Insurancewrapper> insuranceList = new List<Insurancewrapper>();

        for(Insurance_Coverage__c i: [select Id, Name, Coverage_Type__c, Order_Number__c, Expiration_Date__c, 
                                      Insurance_Company__c                                      
                                      from Insurance_Coverage__c 
                                      where Contract__c =: contractId and Coverage_Type__c !=  null and Expiration_Date__c != null order by Name]){
                                          
            Insurancewrapper iw = new Insurancewrapper(i);
            insuranceList.add(iw);
        }
        
        return insuranceList;
    }

    public class Insurancewrapper implements GC_Aattributeable{
        @Auraenabled
        public Insurance_Coverage__c  insurance {get; set;}
        @Auraenabled
        public string  insuranceName {get; set;}
        @Auraenabled
        public string  insuranceUrl {get; set;}
        @Auraenabled
        public string  coverageType {get; set;}
        @Auraenabled
        public string  policyNumber {get; set;}
        @Auraenabled
        public string  insuranceCompany {get; set;}
        @Auraenabled
        public Date  expirationDate {get; set;}

        public Insurancewrapper(Insurance_Coverage__c i){
            insurance = i;
            insuranceName = i.Name;
            insuranceUrl = '/'+i.Id;
            coverageType = i.Coverage_Type__c;
            policyNumber = i.Order_Number__c;
            insuranceCompany = i.Insurance_Company__c;
            expirationDate = i.Expiration_Date__c;
        }
    }
    @testVisible
    private static string getContractsource(string conid)
    {
        string result = null;
        try{
            
            Contract_c__c Conobjsource  = [select id, SOURCE__c from Contract_c__c where id =:conid WITH SECURITY_ENFORCED];
            String source = null;
            if(Conobjsource !=null  && Conobjsource.SOURCE__c != null)
            {
                source = Conobjsource.SOURCE__c ; 
            }
            if (source.startsWith('CA') || source.startsWith('US') || source.startsWith('TSYS') || source.startsWith('FCC'))
            {
                result = 'NA';
            }
            else { 
                result = 'other'; 
            }
        }
        catch(Exception e)
        {
            system.debug(e);
        }
        return result;
    }

    public static integer dLGuarantorCount(string contractId)
    {
        integer result = [select count() from Guarantors__c where Contract_Number__c =: contractId];
        return result;
    }

    public static boolean dLValidate(string contractId)
    {
        boolean result = true;
        Contract_c__c selectedContract = [select Deficiency_Balance__c, Deficiency_Buyout__c, Def_Net_Sale_Proceeds__c,
                                          Def_Total_Costs__c, Legal_Expenses__c, Repo_Expenses__c 
                                          from Contract_c__c 
                                          where Id =: contractId WITH SECURITY_ENFORCED];
        if (selectedContract.Def_Net_Sale_Proceeds__c == null || selectedContract.Deficiency_Balance__c == null || selectedContract.Deficiency_Buyout__c  == null ||
            selectedContract.Def_Total_Costs__c == null || selectedContract.Legal_Expenses__c == null || selectedContract.Repo_Expenses__c == null)
        {
            result = false; 
        }
        return result;
    }

    public class ContractLetterVO implements GC_Aattributeable
    {   @Auraenabled
        public SB_Contract_Letter__c letter {get; set;}
        @Auraenabled
        public String attId {get; set;}
        @Auraenabled
        public String link {get; set;}
    }

    @testvisible
    private static Boolean Validation(string contractId)
    {
        return ( [select count() from Contract_c__c where Id =: contractId and Program_Type__c in( '03 L/P-Fixed'  , '23 L/P-Float-Fxd Pmt' ) and Contract_Status__c != 'DISPOSED' and Termination_Date__c < LAST_N_DAYS:30 ]> 0);
    }
    
}