/* This is a controller class for  GC_EnrollDirectDebit Component that will allow Community users to enroll new contracts in Direct Debit, 
Update Contracts enrolled in direct debit with new bank information or Cancel Direct Debit setup on contracts.*/
public with sharing class GC_EnrollDirectDebitController {
	/* Method gets Contracts with Active assets so that users can be presented with selection of contracts for Direct Debit Enrollment,
	Update or cancellation. The Direct_Debit__c flag on the contract indicates if a contract is setup for direct Debit.*/
	@AuraEnabled
	public static InitilizationResponse getInitializationData(Id accId){
      
        InitilizationResponse response = new InitilizationResponse();
        try{
	        List<EnrollWrapper> enrollList = new List<EnrollWrapper>();
	        List<EnrollWrapper> denrollList = new List<EnrollWrapper>();
	        for(Contract_c__c c: [Select Id, Name, Program_Type__c, Mask_NetInvestment__c, Currencyisocode,
	        					Active_Assets__c, Direct_Debit__c, Next_Due_Date__c, Commencement_Date__c, Account__c,
	        					Contract_AR_State_Province__c, Days__c//JK
	        					from Contract_c__c 
	        					WHERE Active_Assets__c > 0 AND Account__c =: String.escapeSingleQuotes(accId)
                                WITH USER_MODE
	        					limit 10000])
	        {
	            if(c.Direct_Debit__c == false)
	            {
	                EnrollWrapper e = new EnrollWrapper(c);	                       
	                enrollList.add(e);
	            }
	            else if(c.Direct_Debit__c == true)
	            {    
	                EnrollWrapper e = new EnrollWrapper(c);
	                denrollList.add(e);	               
	            }
	        }
	        response.enrollList = enrollList;
	        response.denrollList = denrollList;
	    }
	    catch(Exception ex){
	    	response.isSuccess = false;
	    	response.message = Label.GP_Unable_to_process ;
	    }
	    return response;
	}

	/*Method creates a support case once a user selects a list of contracts already enrolled in direct debit for which it is required to
	cancel the Direct Debit setup.
	*
	* @param contractIds comma separated list of contract names for which direct debit is going to be cancelled.
	*/
	@Auraenabled
	public static GC_Utility.DetailedResponse createCancelCase(string contractIds)
    {
    	GC_Utility.DetailedResponse response = new GC_Utility.DetailedResponse();
    	try{
    		User u = GC_Utility.currentUser;

            String des = u.Name+'\r\n';
            if(!String.isBlank(u.phone))
            {
                des += u.Phone +'\r\n';
            }
            des += u.Email +'\r\n';
            
            des += 'Contract Number: '+ contractIds;
            //Change for US 29459 starts
            string contractId;
            if(contractIds!=null && contractIds.contains(',')){
                string[] contractIdArray = contractIds.split(',');
                contractId = contractIdArray[0];
            }
            else{
                contractId = contractIds;
            }
            contractId = String.escapeSingleQuotes(ContractId);
            Contract_c__c con = [
                SELECT Id, Name, Account__c
                FROM Contract_c__c
                WHERE Name = :contractId
                WITH USER_MODE
            ];
            //Change for US 29459 ends
            string countryCode = GC_Utility.getCountry();
            String srOwner = getSROwner('US');
            Id queueid = findCaseQueue(srOwner.replace('-', '_'));
            String Case_Portfolio_Management =  [SELECT Id 
                                                    FROM RecordType 
                                                        WHERE sObjectType ='Case' AND DeveloperName=:'Portfolio_Management'].ID;
            Case c = new Case();
            c.RecordTypeid = Case_Portfolio_Management;
            /*if(u.Accountid!= null){
	            c.AccountId = u.Accountid;
	        }*/
            //Change for US 29459 starts
            if(con.Account__c!=null){
                c.AccountId = con.Account__c;
            }
            //Change for US 29459 ends
            c.Subject = 'Direct Debit Cancellation Request';
            c.Ownerid = queueid;
            c.Type = 'Cash Apps Instructions';
            c.Sub_Type__c = 'Direct Debit/WU – US';
            c.Sub_Type_1__c = 'DD Cancellation Form';
            c.Date_Due__c = System.Today();
            c.Origin = 'Portal';
            c.Country__c = 'US'; 
            c.Office__c = 'NABC';
            c.Business_Division__c = 'Customer Relations';
            c.Description = des;
            c.Contactid = u.Contactid;
            insert as user c;

            response.isSuccess = true;      
        }
        catch(Exception ex){
        	response.isSuccess = false;
	    	response.message = Label.GP_Unable_to_process ;
        }
        return response; 
        
    }

    private static String getSROwner(String countryCode) {
    	TA_Country__c countrySetting = [select GP_Customer_Relations_Queue__c, GP_Enroll_Direct_Debit_Queue__c
    									from TA_Country__c 
    									where Country_Code__c = : countryCode WITH USER_MODE limit 1];        
        
        if(countrySetting.GP_Enroll_Direct_Debit_Queue__c != null){
        	return countrySetting.GP_Enroll_Direct_Debit_Queue__c;
        }         
        else{
        	return countrySetting.GP_Customer_Relations_Queue__c;
        }
        
    }
    //Start added to show Account list for user story 9728 by Amol on 11-Nov 2021
    @AuraEnabled
    public static List<Contract_c__c> getAccounts() {
		/* exclude aftermarket contracts - US 29331 */
		String AFTERMARKET_CONTRACT_RECORD_TYPE = GC_CVA_Utilities.getSetting('Record Type', 'Contract', null);
		Id aftermarketContractRecTypeId = Schema.SObjectType.Contract_c__c.getRecordTypeInfosByDeveloperName().get(AFTERMARKET_CONTRACT_RECORD_TYPE).getRecordTypeId();
		
        List<Contract_c__c> accNameFromContracts = [SELECT Id,Account__c,Account__r.Name 
                                                        FROM Contract_c__c 
                                                            WHERE RecordTypeId!=:aftermarketContractRecTypeId 
                                                                WITH USER_MODE 
                                                                    ORDER BY Account__r.Name 
                                                                        LIMIT 10000];
        Map<String, Contract_c__c> mapStrByAcctName = new Map<String, Contract_c__c>();
        // Map unique Account Names
        for (Contract_c__c acctName:accNameFromContracts) {
            mapStrByAcctName.put(acctName.Account__c, acctName);
            
        }
        return mapStrByAcctName.values();
    }
    //End added to show Account list for user story 9728 by Amol on 11-Nov 2021

	public class InitilizationResponse implements GC_Aattributeable{
		@Auraenabled
		public boolean isSuccess {get;set;}
		@Auraenabled
		public string message {get;set;}
		@Auraenabled
		public List<EnrollWrapper> enrollList {get;set;}
		@Auraenabled
		public List<EnrollWrapper> denrollList {get;set;}

		public InitilizationResponse(){
			enrollList = new List<EnrollWrapper>();
			denrollList = new List<EnrollWrapper>();
			isSuccess = true;
		}
	}



	public class EnrollWrapper implements GC_Aattributeable
    {
        @Auraenabled
        public Contract_c__c contract {get;set;}
        @Auraenabled
        public string contractBalance {get;set;}
        @Auraenabled
        public string Id {get;set;}
        @Auraenabled
        public string contractName {get;set;}
        @Auraenabled
        public Integer activeAssets {get;set;}
        @Auraenabled
        public Date paymentDueDate {get;set;}
        @Auraenabled
        public Date commencementDate {get;set;}
        @Auraenabled
        public string state {get;set;}
        @AuraEnabled
        public Decimal pastDue {get;set;}//JK
        
        

        public EnrollWrapper(Contract_c__c contract )
        {
        	this.contractName = contract.Name;
        	this.contract = contract;
        	if(contract.Program_Type__c == '02 True Lease-Fixed' || contract.Program_Type__c == '01 Operating-Fixed'){
            	this.contractBalance = null;
            }
            else if (contract.Mask_NetInvestment__c == -500.00){
            	this.contractBalance = 'N/A';
            }
            else if (contract.Mask_NetInvestment__c != null){
            	this.contractBalance = contract.currencyisocode + ' ' + contract.Mask_NetInvestment__c.format();
            }
            this.activeAssets = Integer.valueof(contract.Active_Assets__c);
            this.paymentDueDate = contract.Next_Due_Date__c;
            this.commencementDate = contract.Commencement_Date__c;
            this.state = contract.Contract_AR_State_Province__c;
            this.Id = contract.Id;
            this.pastDue = contract.Days__c;//JK
        }

    }

    static Id findCaseQueue(string Owner){
        if(!Test.isRunningTest())
        {
            Group groupRec = [Select g.Email, g.Type, g.OwnerId, g.Name, g.Id, g.DeveloperName 
            				 From Group g 
            				 Where type ='Queue' and g.DeveloperName = :Owner];
            return groupRec.Id;
            
        }else{
            return  [select id,developername from group where developername= 'CBC_CUSTREL'][0].Id;
        }
    }
    @AuraEnabled
    public static boolean getLocale() {
        List<User> usrlst = New List<User>();
        boolean localres= false;
        Id usrid=UserInfo.getUserId() ; 
        usrlst=[SELECT Id, Name,Portal_Locale__c, Portal_Country__c FROM User WHERE id =:usrid]; 
        String country=usrlst[0].Portal_Country__c;
         String systemc =usrlst[0].Name;
        if(country =='US')
        {
            localres=true;
        }
        else{
            localres=false;
        }
        return localres;
    }
    @AuraEnabled
    public static boolean getContracts() {
        List<Contract_c__c> linkedcontract = new List<Contract_c__c>();
        linkedcontract = GC_EnrollDirectDebitController.getAccounts();
        Integer LinkedContractsize = linkedcontract.size();
        boolean Contractresult = false;
        if(LinkedContractsize == 0)
        {
            Contractresult = false;
        }
        else
        {
            Contractresult = true;
        }
        return Contractresult;
    }
    //Code Change Starts for 45516
    @AuraEnabled
   public static boolean findExistingCaseForContract(String contractNames,String caseSubject,String caseDesc) {
        try {
            if(caseSubject!= null){
            caseSubject = String.escapeSingleQuotes(caseSubject);
            }
            if(caseDesc!= null){
                caseDesc = String.escapeSingleQuotes(caseDesc);
                }
            List<String> conNameList = new List<String>();
            if(contractNames!= null){
            conNameList = String.escapeSingleQuotes(contractNames).split(',');
            }
        Id AccountId = [SELECT Id,Name,Account__c FROM Contract_c__c WHERE Name IN :conNameList WITH USER_MODE LIMIT 1].Account__c;
        Boolean foundDuplicateCase = new CaseUtil().hasDuplicateCase(AccountId, conNameList,caseSubject,caseDesc);
      
        if (foundDuplicateCase) {
            return true;
        }
        return false;
        } catch(Exception e) {
                    System.debug(Logginglevel.ERROR, e.getMessage());
                    System.debug(Logginglevel.INFO, e.getStackTraceString());
                    throw new AuraHandledException(e.getMessage());
                }
    }
    //Code Change Ends for 45516
    @AuraEnabled
    public static boolean getCatcardAccountDetails() {
        List < Account > linkAccount = new List < Account > ();
        linkAccount = GC_CA_List_CatCardController.executeAccountQuery();
            Integer linkedAccountSize = 0;
            linkedAccountSize = linkAccount.size(); 
        boolean Catcardresult = false;
        if(linkedAccountSize == 0)
        {
            Catcardresult = false;

        }
        else
        {
            Catcardresult = true;
        }
        return Catcardresult;
    }
    //Code Change Starts for 45516
    private without sharing class CaseUtil {

        // Helper method to check duplicate case
        public Boolean hasDuplicateCase(Id accountId,List<String> contractIds,String caseSubject,String caseDesc) {
                List<Case> caseList = new List<Case>();
                try {
                    caseList = [
                        SELECT Id, Description 
                        FROM Case
                        WHERE AccountId = :accountId
                        AND Status = 'Open'
                        AND Type = 'Cash Apps Instructions'
                        AND Sub_Type__c LIKE 'Direct Debit%'
                        AND Subject = :caseSubject
                        WITH SECURITY_ENFORCED
                        LIMIT 100
                    ];
                    for (Case filteredCase : caseList) {
                        if (filteredCase.Description != null){
                            for(String contractId: contractIds){
                                if (filteredCase.Description.contains(contractId)) {
                                    if((caseDesc!=null && filteredCase.Description.contains(caseDesc)) || (caseDesc==null && caseSubject=='Direct Debit Cancellation Request')){
                                        System.debug('Description:'+filteredCase.Description+' Contains contract:' + contractId);
                                        return true;
                                    }
                                }
                            }
                        }
                    }
                    
                } catch(Exception e) {
                    System.debug(Logginglevel.ERROR, e.getMessage());
                    System.debug(Logginglevel.INFO, e.getStackTraceString());
                    throw new AuraHandledException(e.getMessage());
                }
            return false;
        }}
   //Code Change Ends for 45516
}