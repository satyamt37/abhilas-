public with sharing class GC_AccountSummaryCardController {

    public static List<GC_Utility.contractWrapper> cw_list {get;set;}
    public static List<GC_Utility.contractWrapper_CA> cw_CA_list {get;set;}
    public static TA_Country__c settings {get;set;}
    @AuraEnabled
    public static String getUserCountryCode(){
        User loggedInUser = GC_Utility.currentUser;
        string country = loggedInUser.Portal_Country__c;
        return country;
    }
    
    @AuraEnabled
    public static InitDataWrapper getInitializationData() {
        InitDataWrapper wrapper = new InitDataWrapper();
        wrapper.countrySetting = getSettings();

        return wrapper;
    }
    
    
    @AuraEnabled
    public static TA_Country__c getSettings() {
        return GC_Utility.getCountrySettings();
    }
    

    @AuraEnabled
    public static List<GC_Utility.contractWrapper_CA> getContracts(boolean isActive, String accountId) {
        accountId = String.escapeSingleQuotes(accountId);      
        List<GC_Utility.contractWrapper_CA> cw_CA_list = new List<GC_Utility.contractWrapper_CA>();
        list<sObject> accCheck = AccessControllUtil.AccessCheck(accountId);
        if (accCheck.size() == 0){
            return cw_CA_list;
        }else{
            accountId = accCheck[0].Id;
        }
        settings = GC_Utility.getCountrySettings();
        boolean isDealer = GC_Utility.isDealerPortalUser();
        boolean isInternal = GC_Utility.isInternalPortalUser();
        String queryLimit = (isDealer || isInternal) ? 'LIMIT 1000' : '';
		        
        User loggedInUser = GC_Utility.currentUser;
        string country = loggedInUser.Portal_Country__c;
        
        Boolean noModelNumber = false;

        if(settings.GC_ContractBalance_label_Settings__c == 'GC_ModelNumber'){
            noModelNumber = true;
        }
        
        //query for either active or inactive contracts
        List<Contract_c__c> contracts;
        if(isActive) {
            contracts = Database.query('select Id, Name,GC_Payment_Icon__c, Account__c, Account__r.RecordType.Name, Payment_due_date_Account_Summary__c,Oldest_Reportable_Open_Billable_Date__c,Net_Investment__c,Active_Assets__c,Next_Invoice_Date__c,Balance_Remaining__c, Commencement_Date__c, Next_Due_Date__c,Term__c, contract_status_code__c,'+
                    ' Country_Code__c, source__c, currencyisocode,Residual__c, MCF_Custom_Contract_Title__c, Legal_Status_Code__c, SHARING_CMF__c, SHARING_CPF__c, Product_Name__c, CCAN__c, branch__c, Branch_Code__c, HOV_Invoices__c, Days__c, Contract_Status__c,'+
                    ' (select id,SerialNumber__c, Model__c from Assets2__r) from Contract_c__c where Active_Assets__c > 0 AND Account__c =: accountId WITH USER_MODE order By Payment_due_date_Account_Summary__c ASC nulls last, Name ASC nulls last ' + queryLimit);
        }
        else {
            contracts = Database.query('select Id, Name, GC_Payment_Icon__c,Account__c, Account__r.RecordType.Name, Payment_due_date_Account_Summary__c,Active_Assets__c,Next_Invoice_Date__c, Oldest_Reportable_Open_Billable_Date__c,Balance_Remaining__c, Commencement_Date__c, Next_Due_Date__c,Term__c, contract_status_code__c,'+
                    'Net_Investment__c, Country_Code__c, source__c, currencyisocode,Residual__c, MCF_Custom_Contract_Title__c, Legal_Status_Code__c, SHARING_CMF__c, SHARING_CPF__c, Product_Name__c, CCAN__c, branch__c, Branch_Code__c, HOV_Invoices__c, Days__c,Contract_Status__c,'+
                    ' (select id,SerialNumber__c, Model__c from Assets2__r) from Contract_c__c where Active_Assets__c = 0 AND Account__c =: accountId WITH USER_MODE order By Payment_due_date_Account_Summary__c ASC nulls last, Name ASC nulls last ' + queryLimit);
        } 
        // Added by DP 
        // add values to our wrapper class and compare the sourceDB 
        GC_AccountSummaryCardController.shareAssets(contracts);
        for(Contract_c__c c : contracts) {
            
            String myString = settings.Source_DB__c ;
            Boolean compareSetting = myString.contains(c.source__c);
            
            if(compareSetting){
                Boolean noContractBalance = false;
                Boolean isLegalContract = false;
                set <String> opset = new Set <String>();
                
                if(settings.Operating_Lease_Product_Codes__c != null){
                    opset = new Set <String>((settings.Operating_Lease_Product_Codes__c).split(';'));
                }
            	//set <String> legalset = new Set <String>((settings.GP_Restricted_Legal_Status_Codes__c).split(';'));

                // princmr - if contract is operating lease, do not display contract balance
                if (opset.contains(c.Product_Name__c) && c.Product_Name__c != null)  {
                	 noContractBalance = true;                     
                }
                else{
                    noContractBalance = false;
                }
                
                // if contract is legal, do not display payment due date & contract balance
                if((c.Legal_Status_Code__c != null && settings.GP_Restricted_Legal_Status_Codes__c != null
                    && GP_Utility.isListContains(settings.GP_Restricted_Legal_Status_Codes__c, c.Legal_Status_Code__c.trim(), ';')) || 
                   (c.Branch__c != null && settings.GP_Restricted_Branch_Code__c != null
                    && GP_Utility.isListContains(settings.GP_Restricted_Branch_Code__c, c.Branch__c.trim(), ';'))) {
                        isLegalContract = true;
                    }                    
                // if operating lease but not legal contract, set to false
                else {
                    isLegalContract = false;
                }                 
                    
                string serNum = '';
                string modelNum = '';
                 
                String payoffLabel;
                String payoffLink;
                String invoiceLabel;
                String invoiceLink;

                String paymentHistoryLabel;
                String paymentHistoryLink;
                String openItemLabel;
                String openItemLink;
                
                String paymentLabel='';
                String paymentLink='';
                
                String paidInFullDocLabel='';
                String paidInFullDocLink='';

                String clearanceLetterDocLabel='';
                String clearanceLetterDocLink='';
                
                String amortisationLabel ='';
                String amortisationLink ='';
                String contractDocumentsLabel =''; 
                String contractDocumentsLink ='';
                
                if (c.Id != null) {
                    
                    //Show Make a payment button 5916
                    if (settings.GC_Make_a_Payment_Enabled__c && settings.Enable_Make_a_Payment_button__c ) {
                        paymentLabel =system.Label.GP_Make_a_Payment;
                        paymentLink = '/gc-makeapayment?contractId=' + c.Id;
                    }
                    // MCF Account Summary: princmr - Set buttons to display on contract card
                    //ALM 2663 - Adding condition to trigger payoff for dealers - SM - 10/2019
                    if((c.SHARING_CMF__c == true || c.SHARING_CPF__c == true) && settings.GC_Enable_Structured_Finance_Payoff__c == true){
                set<String> sfBranchCodesPayoff = new Set<String>();
                if (String.isNotBlank(settings.GC_Structured_Finance_Branch_Code_Payoff__c)) {
                    sfBranchCodesPayoff.addAll(new List<String>(settings.GC_Structured_Finance_Branch_Code_Payoff__c.split(';')));
              }
              Boolean isBranchCodeMatch = 
                (String.isNotBlank(c.Branch_Code__c) && sfBranchCodesPayoff.contains(c.Branch_Code__c) && !isDealer) ||
                (String.isNotBlank(c.Branch__c) && sfBranchCodesPayoff.contains(c.Branch__c) && !isDealer);
            if (isBranchCodeMatch) {
            				payoffLabel = system.Label.GP_Buyout;
                            payoffLink = '/gc-buyout?contractId=' + c.Id;
            }
            else {
                   //returns the menu without the  option disables it
               }
            } 
           //End Changes for Structure Finance Customer Payoff
            else if (settings.GP_Financial_Product_Codes__c != null && ((settings.GP_Buyout__c && !GC_Utility.isDealerPortalUser()) || (settings.GP_Dealer_Buyout__c && GC_Utility.isDealerPortalUser()))) {
                set < String > ouset = new Set < String >((settings.GP_Financial_Product_Codes__c).split(';'));
                    if (ouset.contains(c.Product_Name__c) && c.Active_Assets__c > 0 && settings.GP_Enable_Payoff_button__c && settings.GP_Buyout__c) {
                            //subMenu.put(system.Label.GP_Buyout, '/gc-buyout?contractId=' + c.Id);
                        payoffLabel = system.Label.GP_Buyout;
                        payoffLink = '/gc-buyout?contractId=' + c.Id;
                        }
                        else {
                            //returns the menu without the buyout option disables it
                        }
                }      
                    /*Added by Amit Amol 08 AUG 2021 START*/
                    if((c.SHARING_CMF__c == true || c.SHARING_CPF__c) == true && settings.GC_Enable_StructuredFinance_Amortization__c == true){
                     set<String> sfBranchCodes = new Set<String>();
                        if (String.isNotBlank(settings.GC_Structured_FinanceBranchCodes_Amort__c)) {
                        sfBranchCodes.addAll(new List<String>(settings.GC_Structured_FinanceBranchCodes_Amort__c.split(';')));
                        }
                    Boolean isBranchCodeMatch = 
                    (String.isNotBlank(c.Branch_Code__c) && sfBranchCodes.contains(c.Branch_Code__c)) ||
                    (String.isNotBlank(c.Branch__c) && sfBranchCodes.contains(c.Branch__c));
                    if (isBranchCodeMatch) {
                        amortisationLabel = system.Label.GC_Enable_AmortizationScheduleButton; 
                        amortisationLink = '/gc-amortization?contractId=' + c.Id;
            }
            else {
                   //returns the menu without the  option disables it
               }
            } 
            //End Changes for Structure Finance Customer
            /*Added by Amit Amol 08 AUG 2021  END */
            
            else if (settings.GP_Financial_Product_Codes_Amortization__c != null && ((settings.GP_Amortization__c && !GC_Utility.isDealerPortalUser()) || (settings.GP_Dealer_Buyout__c && GC_Utility.isDealerPortalUser())))  {
                set < String > ouset = new Set < String >((settings.GP_Financial_Product_Codes_Amortization__c).split(';'));
                if (ouset.contains(c.Product_Name__c) && c.Active_Assets__c > 0 && settings.GC_Enable_Amortization_Button__c && settings.GP_Amortization__c) {
                    //subMenu.put(system.Label.GP_Buyout, '/gc-buyout?contractId=' + c.Id);
                    amortisationLabel = system.Label.GC_Enable_AmortizationScheduleButton; 
                    amortisationLink = '/gc-amortization?contractId=' + c.Id;
                    
                    }
                else {
                    //returns the menu without the buyout option disables it
                }
            }
            else if (c.source__c == 'BR' && ((settings.GP_Amortization__c && !GC_Utility.isDealerPortalUser()) || (settings.GP_Dealer_Buyout__c && GC_Utility.isDealerPortalUser())))  {
                    amortisationLabel = system.Label.GC_Enable_AmortizationScheduleButton; 
                    amortisationLink = '/gc-amortization?contractId=' + c.Id;
            }
            /*Added by Amit Amol 07 SEP 2021 START*/
            if ((settings.Enable_Documents__c && !GC_Utility.isDealerPortalUser()) || (settings.GP_Dealer_Buyout__c && GC_Utility.isDealerPortalUser())) {
                //here removed Product_Name__c comparision with Country code as per request on bug  9444  by Amit on 15 SEP 2021
                if (c.Active_Assets__c > 0 && settings.GC_Enable_Contract_Documents_Button__c && settings.Enable_Documents__c) {
                    
                    contractDocumentsLabel = system.Label.GC_Documents;
                    
                    contractDocumentsLink = '/gc-documents?contractId=' + c.Id;
                    
                    }
                else {
                    //returns the menu without the buyout option disables it
                }
            }
            /*Added by Amit Amol 07 SEP 2021  END */
                    
                    //Added new conditon for Off_Systems_Invoice_Page__c for other countries like BR // 13 SEP 2021 by Amit Amol Dinesh P
                    if ((settings.GP_Invoice__c || settings.Off_Systems_Invoice_Page__c) &&  settings.GP_Enable_invoices_button__c && !GC_Utility.isDealerPortalUser()) {
                        //set < String > ouset = new Set < String > ((userCountryDetails.GP_Financial_Product_Codes_Amort__c).split(';'));
                        //Added by DP
                        if (settings.GP_ContractView5__c) {
                            invoiceLabel = system.Label.GP_Invoice;
                            invoiceLink = '/gc-invoice?contractId=' + c.Id;
                        }
                        else {
                            if (settings.GP_Invoice__c || settings.Off_Systems_Invoice_Page__c) { // Updated settings.GP_Invoice__c with settings.GP_Invoice__c || settings.Off_Systems_Invoice_Page__c to make the invoice button visible on account summary page by Amol 22 sep 2021 User Story 9326
                                invoiceLabel = system.Label.GP_Invoice;
                                invoiceLink = '/gc-invoice?contractId=' + c.Id;
                            }
                            else {
                                //returns the menu without the invoice option disables it
                            }
                        }
                    }

                    /*Added by Niraj Prajakta 15 FEB 2022 START */

                    //Show Payment History button 10166
                    if (settings.GC_Enable_Payment_History_Button__c) {
                        paymentHistoryLabel =system.Label.GC_CA_PaymentHistory;
                        paymentHistoryLink = '/gc-payment-history?contractId=' + c.Id;
                    }
                    //Show Open Item Button 10166
                    if (settings.GC_Enable_Open_Item_Button__c && settings.GP_OpenItemDetails__c) {
                        openItemLabel =system.Label.GP_Open_Item_Details;
                        openItemLink = '/gc-openitemdetails?type=default&contractId=' + c.Id;
                    }
                    /*Added by Niraj Prajakta 15 FEB 2022 END */
                    
                    if (settings.GC_Enable_Payment_in_Full_Button__c && settings.GC_Enable_Payment_in_Full__c) {
                        paidInFullDocLabel = system.Label.GC_PaidInFullDocuments;
                        paidInFullDocLink = '/gc-paidinfulldocuments?contractId=' + c.Id;
                    }
                    if (settings.GC_Enable_Clearance_Letter_Button__c && settings.GC_Enable_Clearance_Letter__c) {
                        clearanceLetterDocLabel = system.Label.GC_ClearanceLetterDocuments;
                        clearanceLetterDocLink = '/gc-clearanceletter?contractId=' + c.Id;
                    }
                }
                if (c.Assets2__r.size() == 1){
                    serNum = c.Assets2__r[0].SerialNumber__c;
                }else if (c.Assets2__r.size() > 1){
                    serNum = System.Label.GC_Multiple_Assets;
                }else{
                    serNum = System.Label.None;
                }  
                
                if (c.Assets2__r.size() == 1){
                    modelNum = c.Assets2__r[0].Model__c;
                }else if (c.Assets2__r.size() > 1){
                    modelNum = System.Label.GC_Multiple_Model;
                }else{
                    modelNum = System.Label.None;
                }
 
                GC_Utility.contractWrapper_CA cw = new GC_Utility.contractWrapper_CA(c,serNum, GC_Utility.isBadLegalStatus(c.Contract_Status_Code__c, settings), settings.Off_Systems_Next_Invoice_Date__c, payoffLabel, payoffLink, invoiceLabel, invoiceLink, noContractBalance, isLegalContract,paymentLabel,paymentLink,settings.GC_Make_a_Payment_Enabled__c,amortisationLabel,amortisationLink, contractDocumentsLabel, contractDocumentsLink, settings, paymentHistoryLabel, paymentHistoryLink, openItemLabel, openItemLink, paidInFullDocLabel, paidInFullDocLink, clearanceLetterDocLabel, clearanceLetterDocLink, noModelNumber, modelNum);
                cw_CA_list.add(cw);
          }
        }
		 system.debug('cw_CA_list###'+ cw_CA_list);
        return cw_CA_list;
    }
    
    /*Method called when user releases focus of the input on the form. It saves the updated user information and responds with
	appropriate status.*/
	@AuraEnabled
	public static GC_Utility.DetailedResponse updateContractInfo(string contractTitle, string contractId) {
		
        GC_Utility.DetailedResponse responseCall = new GC_Utility.DetailedResponse();
		try {
            list<sObject> accCheck = AccessControllUtil.AccessCheck(contractId);
            if (accCheck.size() > 0){
                responseCall = GC_AccountSummaryContractUpdate.updateContractInfo(contractTitle, accCheck[0].Id);            
                responseCall.isSuccess = true;
                responseCall.message = Label.GP_Information_successfully_changed;
            }
            
		}
		catch (Exception e) {
			throw new AuraHandledException(Label.GP_Unable_to_process);
		}

		return responseCall;
	}

    @AuraEnabled
    public static GC_Utility.DetailedResponse checkNavigate(String contractId) {
        GC_Utility.DetailedResponse response = new GC_Utility.DetailedResponse();
        if (String.isNotBlank(contractId)) {
            Contract_c__c con = GC_Utility.getContract(contractId);
            if (!GC_Utility.isElgibleContractToView(con)) {

                String country = GC_Utility.currentUser.Portal_country__c;
                String phone = GC_Utility.getSupportPhone(country);

                response.isSuccess = false;
                response.message = System.Label.GP_Issue_looking_up_your_contracts + ' ' + phone + '.';
            }
            else {
                response.isSuccess = true;
            }
        }

        return response;
    }
    
    public class InitDataWrapper implements GC_Aattributeable{
        @AuraEnabled
        public TA_Country__c countrySetting {get;set;}
    }
    
     @AuraEnabled
    public static List<contractWrapper> getContractDetails(String contractId) {
        
        return null;
    }
    
    Public class contractTitleWrapper{
        @Auraenabled
        public string Id { get; set; }
        @Auraenabled
        public string Name { get; set; }  
    }
    
    Public class dueDateWrapper{
        @Auraenabled
        public string Id { get; set; }
        @Auraenabled
        public string Name { get; set; }  
    }
    
    public class contractWrapper {
        @Auraenabled
        public contractTitleWrapper ctw { get; set; }        
        @Auraenabled
        public Decimal remaining_Balance { get; set; }
        @Auraenabled
        public dueDateWrapper duedate { get; set; }
      
        public contractWrapper() {
        }
        public contractWrapper(contractTitleWrapper ctw, Decimal remaining_Balance, dueDateWrapper duedate) {
        
        }

     }

	public class ResponseWrapper implements GC_Aattributeable {
		@AuraEnabled public Boolean isSuccess { get; set; }
		@AuraEnabled public string contractId { get; set; }
		@AuraEnabled public string contractTitle { get; set; }

	}
    
    @Auraenabled
    public static String getTooltip(){
        TA_Country__c settings = GC_Utility.getCountrySettings();
        String tooltipText = (settings.GC_Enable_Contract_Balance_Remaining__c)? System.Label.GC_ContractBalanceBalanceRemainingTooltip : System.Label.GC_ContractBalanceNetInvestmentTooltip;
        List<GC_Tooltip__mdt> tooltipList = new List<GC_Tooltip__mdt>();
        tooltipList = GC_ContractBalanceInfoController.getTooltipText();
        if(!tooltipList.isEmpty()){
            tooltipText = tooltipList[0].Tooltip_Text__c;
        }
        return tooltipText;
    }
    private static void shareAssets(list<contract_c__c> contractList) {
        User currentUser = [select Id from user where id=: userInfo.getUserId() WITH USER_MODE];
        //list<contract_c__c> contractList = [select Id from contract_c__c where Id =: contractId WITH USER_MODE];
        //creating the instance for without sharing 
        if(contractList.size()>0){                
            CreateAssetSharing assetWrapper = new CreateAssetSharing();
            assetWrapper.createAssetShare(currentUser.Id, contractList);
        }
    } 
    private without sharing class CreateAssetSharing{
        private void createAssetShare(Id userId, list<Contract_c__c> contractList) {
            list<Asset__c> assetList = [select Id from Asset__c where Contract_Number__c IN: contractList WITH USER_MODE];
            map<Id, Asset__Share> existingShareMap = new map<Id, Asset__Share>();
            list<Asset__Share> existingShareList = [select parentId, UserorGroupId from Asset__Share where parentId IN: assetList and UserorGroupId =: userId WITH USER_MODE];
            for (Asset__Share a: existingShareList){
                existingShareMap.put(a.parentId, a);
            }
            list<Asset__Share> AssetShares = new list<Asset__Share> ();
            for (Asset__c a: assetList) {
                if(existingShareMap.get(a.Id) == null){
                    Asset__Share AssetShare = new Asset__Share();
                    AssetShare.ParentId = a.Id;
                    AssetShare.UserOrGroupId = userId;
                    AssetShare.AccessLevel = 'Read';
                    AssetShare.RowCause = 'Manual';
                    AssetShares.add(AssetShare);    
                }                            
            }
            // if(AssetShares.size()>0){
            //     insert AssetShares;
            // }
            if (AssetShares.size() > 0) {
                if (Schema.sObjectType.Asset__Share.isCreateable()) {
                insert AssetShares;
                } else {
                System.debug('User does not have create access to Asset__Share.');
                }
            }

        }
    }
}