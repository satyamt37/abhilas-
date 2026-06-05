public with sharing class NA_PayoffController {
    private Contract_Letter__c contractLetter = new Contract_Letter__c();
    private List<Contract_Letter__c> letterList = new List<Contract_Letter__c>();
    private SB_Utility toolkit = new SB_Utility();
    public string contractId{get;set;}
    public contract_c__c parentContract {get; set;}
    public String selectedLetterType {get;set;}
    public String gotocontract{get;set;}
    public String userTimeZone{get;set;}
    public String payoffReason{get;set;}
    public decimal lateCharges{get;set;}
    public decimal processFee{get;set;}
    public decimal discount{get;set;} //BE Letter Pro Forma
    public decimal terminationpenalty{get;set;}//BE Letter Pro Forma
    public decimal medExpenseFee{get;set;}
    public decimal medLateFee{get;set;}
    public boolean isItalianPayOffLetter{get;set;}
    public boolean isMedLetter{get; set;}
    public boolean isBeLetter{get; set;}//BE Letter Pro Forma
    public boolean isBillableDateRequired{get;set;}
    public Date dateBuyoutRequested {get;set;}
    public decimal installmentFeeAmount {get;set;}
    public decimal insuranceFeeAmount {get;set;}
    public String operatingUnit{get;set;}
    public Date BillableDate {get;set;}
    //public Date payoffDate{get;set;}
    public DateTime createdDate{get;set;}
    public String attLink {get; set;}
    public SB_Ref_Table__c refClass {get; set;} 
    public contract_letter__c PayoffDate {get; set;}
    public string isPartial {get;set;}
    public boolean isValidSource {get; set;}
    public Payoff_Setting__mdt payoffSetting {get; set;}
    
    static final integer list_size=10; //sets the page size or number of rows   
    Integer total_asset_size = 1;
    public static String sortExpression {get; set;}
    public static String sortDirection {get; set;}
    public String sortExp {get; set;}
    public String sortDir {get; set;}  
    
    public list<assetwrapper> aList = new list<assetwrapper>();
    list<Asset__c> assetList = new list<Asset__c>();
    list<Asset__c> selectedAssetList = new list<Asset__c>();
    integer currentPageAsset = 1;
    public boolean selectAllAsset{get;set;}
    public Boolean recButton{get; set;}
    
    public NA_PayoffController()
    {  
        isPartial = 'false';
        recButton = false;
        contractId = ApexPages.currentPage().getParameters().get('contractId').escapeHtml4();
        system.debug ('contract id = ' + contractId);
        contractLetter.Contract__c = contractId;
        parentContract = [select Id, name, Product_Description__c,Oldest_Reportable_Open_Billable_Date__c, SOURCE__c, Net_Investment__c, Product_Name__c,Invoice_Lead_Days__c,
                          Good_Thru_Date__c, Next_Invoice_Date__c,Customer_Rate__c,Book_Classification__c,Account__r.Account_Ship_To_City__c,account__r.Federation_Id__c,Term__c,Account__r.Name,
                          Contract_AR_Address__c,Contract_AR_Zip_Postal_Code__c,Contract_AR_City__c,Contract_AR_County__c,Contract_Bill_To_Country__c,CCAN__c
                          from Contract_c__c where id =: contractId WITH USER_MODE]; // US - Add federation id - 63918
        system.debug('parentContract' +parentContract);
        payoffSetting = [select Available_Source__c from Payoff_Setting__mdt where DeveloperName = 'Payoff_Setting' WITH USER_MODE];
        
        system.debug('payoffSetting' +payoffSetting);
        
        if (payoffSetting != null && payoffSetting.Available_Source__c.contains(parentContract.SOURCE__c)){
            isValidSource = true;
        }
        attLink = Admin_Setting__c.getInstance('Att URL').text_value__c;
        PayoffDate = new contract_letter__c();
    }
    
    private void addMessage(ApexPages.Severity severity,String message)
    {
        ApexPages.Message myMsg = new ApexPages.Message(severity,message);
        ApexPages.addMessage(myMsg);
    }
    
    public PageReference GoToContract(){
        pagereference p1 = new PageReference('/' + contractId); 
        p1.setRedirect(true);
        return p1;
    }
    
    public class ContractLetterVO
    {
        public Contract_Letter__c letter {get; set;}
        public String attId {get; set;}
        public String link {get; set;}
    }
    
    public Boolean getContainsLetterList()
    {
        return ([select count() from Contract_Letter__c where Contract__c =: contractLetter.Contract__c and (Letter_Type__c like '%Payoff%' OR Letter_Type__c like '%Buyout%') WITH USER_MODE] > 0);
    }
    
    public List<ContractLetterVO> getLetterList()
    {
        List<ContractLetterVO> result = new List<ContractLetterVO>();
        letterList.clear();
        if(contractLetter.Contract__c != null){
            String contractId = contractLetter.Contract__c;
            letterList = [select Id, toLabel(Letter_Type__c), Letter_Date__c, createddate,(select Id from Attachments)
                          from Contract_Letter__c where Contract__c =:contractLetter.Contract__c and (Letter_Type__c like '%Payoff%'OR Letter_Type__c like '%Buyout%') WITH USER_MODE
                          order by createddate desc] ; 
            
            system.debug('letter list size = ' + letterList.size());
            if(letterList.size()!=0){
                String userName = UserInfo.getUserName();
                for(User useri : [Select Id, TimeZoneSidKey from User where Username = : userName WITH USER_MODE limit 1] ) {
                    userTimeZone = useri.TimeZoneSidKey ;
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
    
    public List<SelectOption> getLetterType()
    {
        List<SelectOption> result = new List<SelectOption>();
        result.add(new SelectOption('None','--None--'));
        Schema.DescribeFieldResult fieldResult = Contract_Letter__c.Letter_Type__c.getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
        
        for(Schema.PicklistEntry p : ple)
        {
                            system.debug('picklist from payoff '+result);

            // if(p.getValue().contains('Payoff') )//54273 replaced Payoff with Auto mudugkk
            if(p.getValue().contains('Auto') || p.getValue().contains('EBO') || (p.getValue().contains('MED') && p.getValue().contains('Buyout'))) //BE Letter Pro Forma added EBO
            {
                result.add(new SelectOption(p.getValue(), p.getValue()));
                system.debug('picklist from payoff '+result);
            }
        }
        //result.add(new SelectOption('Manual Payoff', 'Manual Payoff'));//ALM_2306
        system.debug('Final results from the picklist sections'+result);
        return result;
    }
    
    public List <SelectOption> getReasonList() {
        List < SelectOption > options = new List < SelectOption > ();
        options.add(new SelectOption('None', '--None--'));
        options.add(new SelectOption('Trading In', system.Label.Trading_In));
        options.add(new SelectOption('Alternate Financing', system.Label.Alternate_Financing));
        options.add(new SelectOption('Selling the Equipment', system.Label.Selling_the_Equipment));
        options.add(new SelectOption('Insurance Claim', system.Label.Insurance_Claim));
        options.add(new SelectOption('Other', system.Label.Other));
        
        return options;
    }
    
    public void selectLetter()
    {
        try{
            aList.clear();
            system.debug ('selected letter = ' + selectedLetterType);
            //if(selectedLetterType != 'Manual Payoff'){ //ALM_2306
            refClass = [select Name, Class__c, Buyout_Type__c, Letter_Code__c, Country_Code__c, Company_Code__c, Letter_Description__c, Manual_Fields__c
                        from SB_Ref_Table__c where Name =: selectedLetterType WITH USER_MODE limit 1];
            //ystem.debug ('Selected Ref Class Letter = ' + refClass.Name + ' and ref class buyout type = ' + refClass.Buyout_Type__c);
            
            if(refClass.Name.contains('Partial') || (refClass.Manual_Fields__c != NULL && (refClass.Manual_Fields__c.contains('MED') || refClass.Manual_Fields__c.contains('BE5')) )){         
                queryAsset();
            }
            if(refClass.Letter_Code__c == 'ITERBUYQUOTELTR' || refClass.Letter_Code__c == 'ITAPPTRMPARLTR'){
                isItalianPayOffLetter = true;
            }
            if(refClass.Manual_Fields__c.contains('MED'))
            {
                isMedLetter = true;
            }
            if(refClass.Letter_Code__c.contains('ESPARPAYQUOTELTR') || refClass.Letter_Code__c.contains('PTPARPAYQUOTELTR') ||refClass.Letter_Code__c.contains('ESERBUYQUOTELTR') ||refClass.Letter_Code__c.contains('PTERBUYQUOTELTR'))
            {
                isBillableDateRequired = true;
            }
            if(refClass.Letter_Code__c.contains('BEEBOPROFORMINV')) //BE Letter Pro Forma
            {
                isBeLetter = true;
            }
            
            
            
        }
        catch(exception e){
            this.addMessage(ApexPages.Severity.ERROR, e.getMessage());
        }
        
    }
    
    public PageReference generateLetter()
    {
        System.debug('### parentContract.Net_Investment__c '+parentContract.Net_Investment__c);
        PageReference result = ApexPages.currentPage();
        try {
            //if(selectedLetterType != 'Manual Payoff'){ //ALM_2306
            contractLetter.Letter_Type__c = selectedLetterType;
            system.debug('Letter Type in generateLetter()-Entered try: '+contractLetter.Letter_Type__c);
            system.debug('selected reason = ' + payoffReason);
            system.debug('selected date = ' + payoffDate.Date__c);
            system.debug('late charges = ' + latecharges);
            system.debug('processing fee = ' + processFee);
            if(contractLetter.Letter_Type__c == '')
            {
                this.addMessage(ApexPages.Severity.ERROR, Label.Invalid_Letter_Type);
                return result;
            }
            
            if(payoffReason == 'None')
            {
                this.addMessage(ApexPages.Severity.ERROR, 'Please select a payoff reason');
                return result;
            }
            if(payoffDate.Date__c == null)
            {
                this.addMessage(ApexPages.Severity.ERROR, 'Please select a payoff date');
                return result;
            }
            if(payoffDate.Date__c < system.today() || payoffDate.Date__c > system.today().addDays(30))
            {
                this.addMessage(ApexPages.Severity.ERROR, 'Payoff date cannot be in the past or more than 30 days in the future');
                return result;
            }
            if(selectedLetterType.contains('Partial') &&(payoffDate.Total_Past_Due__c == null) && selectedLetterType.contains('MED'))
            {
                this.addMessage(ApexPages.Severity.ERROR, 'Please enter a late charges fee'); // MED changes - Payoff - SM
                return result;
            }
            if(selectedLetterType.contains('Partial') &&(payoffDate.Total_Past_Due_Unpaid__c == null) && selectedLetterType.contains('MED'))
            {
                this.addMessage(ApexPages.Severity.ERROR, 'Please enter a processing fee'); // MED changes - Payoff - SM
                return result;
            }
            
            if (selectedLetterType.contains('Partial') || selectedLetterType.contains('MED')|| selectedLetterType.contains('EBO')){
                isPartial = 'true';
                getSelectedAsset();  
                if(selectedAssetList.size() == 0){
                    this.addMessage(ApexPages.Severity.ERROR, 'Please select at least one asset');
                    return result;
                }  
                
            }
            
            
            System.debug('### parentContract.Net_Investment__c '+parentContract.Net_Investment__c);
            system.debug('Letter Type in generateLetter()-Before saveResult: '+contractLetter.Letter_Type__c);
            system.debug('good through date logic' +(parentcontract.Good_Thru_Date__c > parentcontract.Next_Invoice_Date__c));
            // Added for ALM 2412 Starts
            // Added Product_Name__c to the condition below ALM2544
            //if(parentContract.Net_Investment__c < = 100.00 && getCountrySetting.Net_Investment_Check__c == TRUE) {
            if(String.valueOf(parentContract.SOURCE__c).startsWith('CA')&& parentContract.Net_Investment__c < = 100.00) {
                PageReference altpage = returnMaunalPayoff();
                altpage.setRedirect(true);
                system.debug('Net_Investment__c: '+parentContract.Net_Investment__c);
                return altpage;
                // ALM 2412 Ends
            } else {       
                //ALM 2544 changes begins. Shashi P modified date 11/26/2019.
                String countryCode = parentContract.SOURCE__c.subStringBefore('_');
                TA_Country__c userCountryDetails = GC_Utility.getCountrySettings(countryCode);             
                String codes = userCountryDetails.Product_Codes_not_allowed_for_AutoPayoff__c;
                
                
                if(codes != '' && codes != null && parentContract.Product_Name__c != null && parentContract.Next_Invoice_Date__c != null && parentContract.Invoice_Lead_Days__c != null){ //split(';').size() > 0                        
                    system.debug('Product codes allowed for auto payoff: '+userCountryDetails.Product_Codes_not_allowed_for_AutoPayoff__c);
                    set < String > productCodesNotAllowedForAutoPayOff = new Set < String >((userCountryDetails.Product_Codes_not_allowed_for_AutoPayoff__c).split(';'));
                    //ALM2755 Shashi P-- Good through date greater than or equal to next payment date March2020 release 03/17/2020..
                    if(productCodesNotAllowedForAutoPayOff.contains(parentContract.Product_Name__c)){
                        PageReference altpage = returnMaunalPayoff();
                        altpage.setRedirect(true);
                        system.debug('ALM2544logic:');
                        return altpage;
                    }
                }              
                
                
                
                
                //if(codes != '' && codes != null){                      
                //system.debug('Product codes allowed for auto payoff: '+userCountryDetails.Product_Codes_not_allowed_for_AutoPayoff__c);
                // set < String > productCodesNotAllowedForAutoPayOff = new Set < String >((userCountryDetails.Product_Codes_not_allowed_for_AutoPayoff__c).split(';'));
                
                /*   if((payoffDate.Date__c > parentContract.Next_Invoice_Date__c) && (System.today() <= parentContract.Next_Invoice_Date__c.addDays(-integer.valueof(parentContract.Invoice_Lead_Days__c)))){
PageReference altpage = returnMaunalPayoff();
altpage.setRedirect(true);
return altpage;
}*/    //restriction code
                
                
                
                
                //ALM 2544 changes ends. Shashi P.
                string saveResult = saveLetter();
                System.debug('### saveResult '+saveResult);
                if(saveResult == 'true') {
                    result.setRedirect(true);
                }else if (saveResult == 'redirect'){
                    /*string newURL = '/'+ 'setup/ui/recordtypeselect.jsp?ent=01IF0000002ZwkY&retURL=%2F' + contractId;
newURL = newURL + '%3FsrKp%3Da0A%26srPos%3D1%3FsrKp%3Da0A%26srPos%3D1&save_new_url=%2Fa1P%2Fe%3FCF00NF000000CRdyG%3D' + parentContract.Name;
newURL = newURL + '%26CF00NF000000CRdyG_lkid%3D' + contractId;
newURL = newURL + '%26retURL%3D%252F' + contractId;
newURL = newURL + '%253FsrKp%253Da0A%2526srPos%253D1';*/
                    PageReference altpage = returnMaunalPayoff();
                    altpage.setRedirect(true);
                    return altpage;
                }    
            }
            
            
            /**}else{
PageReference altpage = returnMaunalPayoff();
altpage.setRedirect(true);
return altpage;
}**///ALM_2306
            
        }
        catch(Exception e)
        {
            this.addMessage(ApexPages.Severity.ERROR, e.getMessage());
        }
        return result;
    }
    //**thanij**56269**//
    public pagereference toredirect(){
        PageReference altpage = returnMaunalPayoff();
        altpage.setRedirect(true);
        return altpage;
    }
    //**thanij**56269**//
    private string saveLetter()
    {
        string result = 'true';
        contractLetter.Letter_Type__c = selectedLetterType;
        operatingUnit = parentContract.SOURCE__c;
        lateCharges = payoffDate.Total_Past_Due__c;
        processFee = payoffDate.Total_Past_Due_Unpaid__c;
        if(refClass.Manual_Fields__c.contains('MED')){
            medExpenseFee = payoffDate.Total_Past_Due__c;
            medLateFee = payoffDate.Total_Past_Due_Unpaid__c;
        }
        if(refClass.Letter_Code__c.contains('ITAPPTRMPARLTR') || refClass.Letter_Code__c.contains('ITERBUYQUOTELTR')){
            dateBuyoutRequested = payOffDate.Date_Buyout_is_Requested__c;
            installmentFeeAmount = payOffDate.Installment_Fee_Amount__c;
            insuranceFeeAmount = payOffDate.Insurance_Fee_Amount__c;
        }
        if(refClass.Letter_Code__c.contains('ESPARPAYQUOTELTR') || refClass.Letter_Code__c.contains('PTPARPAYQUOTELTR') ||refClass.Letter_Code__c.contains('ESERBUYQUOTELTR') ||refClass.Letter_Code__c.contains('PTERBUYQUOTELTR'))
        {
            BillableDate = payoffDate.Billable_Date__c;
        }
        if(refClass.Letter_Code__c.contains('BEEBOPROFORMINV'))//BE Letter Pro Forma
        {
         terminationpenalty =  payOffDate.Termination_Penalty__c;
         discount =  payOffDate.Discount__c;   
             
        }
        GP_Customerlib_EBS_getBuyoutQuote.Letter newLetter = new GP_Customerlib_EBS_getBuyoutQuote.Letter();
        GP_Customerlib_EBS_getBuyoutQuote.AssetNumbers assetNumbers = new GP_Customerlib_EBS_getBuyoutQuote.AssetNumbers();        
        GP_Customerlib_EBS_getBuyoutQuote.Assets assetLists = new GP_Customerlib_EBS_getBuyoutQuote.Assets();
        List<GP_Customerlib_EBS_getBuyoutQuote.Asset> assets = new List<GP_Customerlib_EBS_getBuyoutQuote.Asset>();
        assetNumbers.assetNumber = new list<string>();
        newLetter.RequestId = '' + System.currentTimeMillis();
        newLetter.CountryCode = refClass.Country_Code__c;
        newLetter.CompanyCode = refClass.Company_Code__c;
        newLetter.LetterCode = refClass.Letter_Code__c;
        newLetter.LetterDescription = refClass.Letter_Description__c;
        //Contract_c__c contract = [select Name from contract_c__c where Id =: contractLetter.Contract__c];
        string assetQuery = 'select Name from Asset__c ';
        string whereClause = ''; 
        if (selectedAssetList.size() > 0){
            whereClause = 'WHERE Id IN: selectedAssetList WITH USER_MODE';
        }
        else{
            contractId = String.escapeSingleQuotes(contractId); // MED Security Check - SM
            whereClause = whereClause + 'WHERE Contract_Number__c =: contractId';            
            whereClause = whereClause + ' AND Source__c Like \'%OU\' WITH USER_MODE'; 
            
        }
        assetQuery = assetQuery + whereClause;
        list<Asset__c> assetList = database.query(assetQuery);
        for (Asset__c a: assetList)
        {
            assetNumbers.assetNumber.add(a.Name);
        }
        
        for (Asset__c a: selectedAssetList) {
            GP_Customerlib_EBS_getBuyoutQuote.Asset mAsset = new GP_Customerlib_EBS_getBuyoutQuote.Asset();
            mAsset.Make = a.Manufacturer__c;
            mAsset.Model = a.Model__c;
            mAsset.VIN = a.VIN__c != null && a.VIN__c != '' ? a.VIN__c : a.SerialNumber__c;
            mAsset.AssetNumber = a.name;
            mAsset.Description = a.Description__c;
            mAsset.Manufacturer = a.Manufacturer__c;
            mAsset.EquipmentCost = ConverterUtil.toString(a.Equipment_Cost__c);
            mAsset.SerialNumber = a.SerialNumber__c;
            assets.add(mAsset);
        }
        assetLists.Asset = assets;
        
        system.debug('new letter = ' + newLetter);
        system.debug('parent contract name = ' + parentContract.Name);
        system.debug('is Partial = ' + isPartial);
        system.debug('asset numbers = ' + assetNumbers);
        system.debug('oldest date = ' + parentContract.Oldest_Reportable_Open_Billable_Date__c);
        system.debug('payoff date = ' + payoffDate.Date__c);
        system.debug('payoff reason = ' + payoffReason);
        system.debug('User Info = ' + UserInfo.getName());
        system.debug('late chareges = ' + lateCharges);
        system.debug('process fee = ' + processFee);
        String response;
        if(selectedLetterType.contains('MED') || selectedLetterType.contains('EBO')) // US - Add federation id - 63918
        {
            GP_Customerlib_EBS_getBuyoutQuote.iib_APP_EBS_getBuyoutQuoteSOAP request = new GP_Customerlib_EBS_getBuyoutQuote.iib_APP_EBS_getBuyoutQuoteSOAP();    
            //String response = request.GetBuyoutQuote(newLetter,'OEBS',parentContract.Name,isPartial, assetNumbers,parentContract.Oldest_Reportable_Open_Billable_Date__c,payoffDate.Date__c,payoffReason,UserInfo.getName(), lateCharges,processFee);
            GP_Customerlib_EBS_getBuyoutQuote.BuyoutQuoteResponse quoteResponse = request.GetBuyoutQuoteforMED(newLetter,'OEBS',operatingUnit,isPartial, assetNumbers,
                                                                                                               payoffDate.Date__c,payoffReason,lateCharges,processFee,
                                                                                                               UserInfo.getName(), 'SPT1',assetLists,medExpenseFee,medLateFee,dateBuyOutRequested,
                                                                                                               installmentFeeAmount,insuranceFeeAmount,BillableDate,
                                                                                                               terminationpenalty,discount,parentContract
                                                                                                              );
            
            response = quoteResponse.DocumentResponse; 
        }
        else{
            
            GP_Customerlib_EBS_getBuyoutQuote.iib_APP_EBS_getBuyoutQuoteSOAP request = new GP_Customerlib_EBS_getBuyoutQuote.iib_APP_EBS_getBuyoutQuoteSOAP();    
            //String response = request.GetBuyoutQuote(newLetter,'OEBS',parentContract.Name,isPartial, assetNumbers,parentContract.Oldest_Reportable_Open_Billable_Date__c,payoffDate.Date__c,payoffReason,UserInfo.getName(), lateCharges,processFee);
            GP_Customerlib_EBS_getBuyoutQuote.BuyoutQuoteResponse quoteResponse = request.GetBuyoutQuote(newLetter,'OEBS',parentContract.Name,operatingUnit,isPartial, assetNumbers,
                                                                                                         payoffDate.Date__c,payoffReason,lateCharges,processFee,
                                                                                                         parentContract.Oldest_Reportable_Open_Billable_Date__c,UserInfo.getName(), 
                                                                                                         'SPT1',parentContract.Product_Description__c,parentContract.Next_Invoice_Date__c,null); // Added for BE letter Pro Forma added terminationpenalty and discount
            response = quoteResponse.DocumentResponse;
        }
        //String response = quoteResponse.DocumentResponse;
        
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
            
            
            system.debug('????error' +error);
            if (error.contains('no data found')||error.contains('Portal Quote is not allowed')
                ||error.contains('Early Termination is not allowed')||error.contains('Contract Expiration Date is less than 90 days')
                ||error.contains('not in Booked Status')){
                    result = 'redirect';
                }//**thanij**56269**//
            else{
                
                if(error.contains('MCF Quote is Not Allowed')){
                    recButton  = true;
                    this.addMessage(ApexPages.Severity.ERROR, 'Error Occured processing the request ['+error+']');
                    return null;
                }
                //**thanij**56269**//
                else{
                    this.addMessage(ApexPages.Severity.ERROR, 'Error Occured processing the request ['+error+']');
                    result = 'false';
                }
            }
            
        }
        return result;
    }
    
    public void saveAttachment(String att)
    {
        system.debug ('the respond string length is: ' + att.length());
        Blob data = EncodingUtil.base64Decode(att);
        system.debug ('the respond blob size is: ' + data.size());
        Contract_Letter__c letterObj = new Contract_Letter__c();
        //letterObj.Name = contractLetter.Letter_Type__c;
        letterObj.Contract__c = contractLetter.Contract__c;
        letterObj.Letter_Type__c =  contractLetter.Letter_Type__c;
        letterObj.Letter_Date__c = System.today();
        Database.insert(letterObj, AccessLevel.USER_MODE);//insert letterObj;     
        Attachment attachment = new Attachment();
        attachment.Body = data;
        attachment.Name = contractLetter.Letter_Type__c+'.pdf';
        attachment.ContentType = 'application/pdf';
        attachment.IsPrivate = false;
        attachment.ParentId = letterObj.Id;
        Database.insert(attachment, AccessLevel.USER_MODE);//insert attachment;
    }
    
    public pagereference returnMaunalPayoff(){
        string newURL = '/'+ 'setup/ui/recordtypeselect.jsp?ent=01IF0000002ZwkY&retURL=%2F' + contractId;
        newURL = newURL + '%3FsrKp%3Da0A%26srPos%3D1%3FsrKp%3Da0A%26srPos%3D1&save_new_url=%2Fa1P%2Fe%3FCF00NF000000CRdyG%3D' + parentContract.Name;
        newURL = newURL + '%26CF00NF000000CRdyG_lkid%3D' + contractId;
        newURL = newURL + '%26retURL%3D%252F' + contractId;
        newURL = newURL + '%253FsrKp%253Da0A%2526srPos%253D1';
        PageReference result = new PageReference(newURL);
        return result;
    }
    
    public list<assetwrapper> getAssetList(){
        return generateAssetList(currentPageAsset, aList);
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
                        //  return 0;
                        }
                else if(sortExpression == 'AssetType'){
                    String oldVal = (ph.asset.Equipment_Type__c== NULL)? '0':ph.asset.Equipment_Type__c;
                    String newVal = (asset.Equipment_Type__c == NULL)? '0':asset.Equipment_Type__c ;
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                        //  return 0;
                        }
                else if(sortExpression == 'SerialNumber'){
                    String oldVal = (ph.asset.SerialNumber__c == NULL)? '0':ph.asset.SerialNumber__c;
                    String newVal = (asset.SerialNumber__c == NULL)? '0':asset.SerialNumber__c ;
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                        //  return 0;
                        }
                else if(sortExpression == 'AssetModel'){
                    String oldVal = (ph.asset.Model__c == NULL)? '0':ph.asset.Model__c;
                    String newVal = (asset.Model__c == NULL)? '0':asset.Model__c ;
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                        //  return 0;
                        }
                else if(sortExpression == 'DispositionDate'){
                    Datetime oldVal = (ph.asset.Disposition_Date__c== NULL)? system.now():ph.asset.Disposition_Date__c;
                    Datetime newVal = (asset.Disposition_Date__c== NULL)? system.now():asset.Disposition_Date__c ;
                    return (oldVal < newVal && sortDirection.toLowerCase().equals('desc')) ? 1:((oldVal > newVal && sortDirection.toLowerCase().equals('asc'))? 1:-1);
                        //  return 0;   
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
        system.debug ('temp column = ' + tmpCol);
        system.debug ('temp Dir = ' + tmpDir);
        sortExpression = (tmpCol != NULL)? tmpCol:'AssetName';
        sortDirection = (tmpDir != NULL)? tmpDir:'ASC';
        sortExp = sortExpression;
        sortDir = sortDirection;
        system.debug ('sort Exp = ' + sortExp);
        system.debug ('sort Dir = ' + sortDir);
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
        system.debug('aList'+aList);
        for(assetwrapper awrapper: aList){
            if(awrapper.selected == true)
                selectedAssetList.add(awrapper.asset);
            system.debug('selectedAssetList'+selectedAssetList);
        }
    }
    
    private void queryAsset(){
        
        for(Asset__c a: [select Id, Name, Contract_Number__c, Contract_Number__r.Name, Equipment_Type__c, SerialNumber__c, VIN__c,Equipment_Cost__c,
                         Model__c, Disposition_Date__c, Description__c,Inventory_Date__c, Repossession_agent__c, Year__c, Residual_Amount__c,Manufacturer__c
                         
                         //from Asset__c where Contract_Number__c =: contractLetter.Contract__c order by Name]){
                         from Asset__c where Contract_Number__c =: contractLetter.Contract__c
                         and Disposition_Date__c =NULL
                         and Inventory_Date__c=NULL WITH USER_MODE
                         order by Name]){ // MED Changes - SM
                             
                             
                             assetwrapper aw = new assetwrapper(a);
                             aList.add(aw);
                         }
        
        total_asset_size = aList.size();
        
    }
    
    public Boolean getContainsAsset()
    {
        return (aList.size() > 0);
    }
    
    public Boolean getValidSoruce()
    {
        return isValidSource;
    }
    public Boolean getItalianPayoffLetter()
    {
        return isItalianPayOffLetter;
    }
    public Boolean getIsMedLetter()
    {
        return isMedLetter;
    }
    public Boolean getIsBeLetter() // Added for BE letter Pro Forma
    {
        return isBeLetter;
    }
    public Boolean getIsBillableDate()
    {
        return isBillableDateRequired;
    }
}