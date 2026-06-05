public with sharing class GC_SearchController {  
    @AuraEnabled
    public static string getsignedEncryption(string token){
        return MCF_EncryptionUtility.getsignedEncryption(token);
    }

    @AuraEnabled
    public static  SearchResponse searchContracts(string contNum) {	    
        SearchResponse response = new SearchResponse();
        response.isSuccess = true;
        
        try{	    	
            //system.debug('token = ' + token);

            //String decryptedString = MCF_EncryptionUtility.decryptAndValidateToken(token);
            //Map<String, Object> payloadMap = (Map<String, Object>) JSON.deserializeUntyped(decryptedString);
            //String contNum = (String) payloadMap.get('searchString');

            if(string.isnotBlank(contNum)){
                contNum = String.escapeSingleQuotes(contNum);
                contNum = contNum.trim();
                
                //Send dealer users to their own search
                if (GC_Utility.isDealerPortalUser()) {
                    SearchContractDealerResponse searchDealerResponse = searchContractsDealer(contNum);
                    response.conts = searchDealerResponse.conts;
                    response.searchContractId = searchDealerResponse.searchContractId;
                    
                    if (response.conts.size() > 0) {
                        response.ccan = response.conts[0].account__c;
                    }
                } else {
                    //Search by cont #
                    if (GP_Utility.isContract(contNum)) {
                          /*ALM 3318 - Keith Baker 11/2/2021 - Added OR Contract_Number_Unformatted__c =:contNum.replace(' ', '') 
     					   * Will Allow To Search without Dashes. Also added in GP_Utility.
     					   */
                        response.conts = [SELECT id, Name, SOURCE__c, Account__c 
                                            FROM Contract_c__c 
                                                WHERE name =: contNum.replace(' ', '') 
                                                    OR Contract_Number_Unformatted__c =:contNum.replace(' ', '') 
                                                        WITH USER_MODE];
                        
                        if (response.conts.size() > 0) {
                            if (response.conts.size() > 1) {			                 
                                return response;
                            }
                            response.ccan = response.conts[0].account__c;
                            response.searchContractId = response.conts[0].id;
                        }
                    } else {
                        //try by serial number instead
                        Asset__c[] assets = [SELECT account__c, contract_number__c 
                                                FROM Asset__c 
                                                    WHERE serialNumber__c =: contNum.replace(' ', '')
                                                        WITH USER_MODE];
                        
                        /* Shashi Chettepu   10/01/2019   ALM 2654   
Br/fix for search unique serialnumber with Multiple contracts */
                        
                        /*if (assets.size() > 0) {
response.ccan = assets[0].Account__c;
response.searchContractId = assets[0].contract_number__c;
}
*/
                        set<String>ContractIdSet = new set<String>();
                        for(Asset__c assetRecordfromSoql : assets){
                            contractIdSet.add(assetRecordfromSoql.Contract_number__c);
                        }
                        Contract_c__c[] contracts = [SELECT id, name,Contract_status__c,account__c 
                                                        FROM Contract_c__c 
                                                            WHERE id IN :contractIdSet
                                                                WITH USER_MODE];
                        if (contracts.size() > 0 && contracts.size()==1) {
                            response.ccan = contracts[0].Account__c;
                            response.searchContractId =contracts[0].Id;
                        }else if(contracts.size()>1){
                            List<contract_c__c> activeContractRecordList = new List<Contract_c__c>();
                            for(Contract_c__c contRecord: contracts){
                                if(contRecord.contract_status__c != 'Disposed' && contRecord.contract_status__c != 'Expired' && contRecord.contract_status__c != 'Terminated' ){
                                    activeContractRecordList.add(contRecord);
                                }
                            }
                            system.debug('***filtering disposed contract');
                            //return activeContractRecordList[0]; 
                            response.ccan = activeContractRecordList[0].Account__c;
                            response.searchContractId =activeContractRecordList[0].Id;  
                        }     
                    }
                    /* end of Shashi Chettepu   10/01/2019   ALM 2654 */
                }
            }
            
            if (response.ccan == null) {
                response.invalidCont = true;	        
            }
            else{
                response.sendToContractResults = true;
            }
            
        }
        catch(Exception ex){
            response.isSuccess = false;
            response.message = Label.GP_Unable_to_process;
        }
        return response;
    }
    
    @AuraEnabled
    public static  SearchResponse searchCatcard(string catcardNum) {	  
        
        SearchResponse response = new SearchResponse();
        response.isSuccess = true;
        try{	    	
            //system.debug('token = ' + token);
            
            //String decryptedString = MCF_EncryptionUtility.decryptAndValidateToken(token);
            //Map<String, Object> payloadMap = (Map<String, Object>) JSON.deserializeUntyped(decryptedString);
            //String catcardNum = (String) payloadMap.get('searchString');

            if(string.isnotBlank(catcardNum)){
                catcardNum = String.escapeSingleQuotes(catcardNum);
                catcardNum = catcardNum.trim();   
                
                //Search by cont #
                // if (GC_Utility.isContract(catcardNum)) {
                response.accountList = [SELECT id, Name, SOURCE__c 
                                            FROM Account 
                                                WHERE AccountNumber =: catcardNum
                                                    WITH USER_MODE];
                if (response.accountList.size() > 0) {
                    if (response.accountList.size() > 1) {			                 
                        return response;
                        
                        
                    }
                    //response.ccan = response.conts[0].account__c;
                    response.searchAccountId = response.accountList[0].id;
                }
                //  } 
            }
            
            if (response.searchAccountId == null) {
                response.invalidAccount = true;	        
            }
            else{
                response.sendToAccountResults = true;
            }
            
        }
        catch(Exception ex){
            response.isSuccess = false;
            response.message = Label.GP_Unable_to_process;
        }
        return response;
    }

    @AuraEnabled
    public static  SearchResponse searchCatcard2(string catcardNum) {	  
       
        SearchResponse response = new SearchResponse();
        response.isSuccess = true;
        try{
            //system.debug('token = ' + token);

            //String decryptedString = MCF_EncryptionUtility.decryptAndValidateToken(token);
            //Map<String, Object> payloadMap = (Map<String, Object>) JSON.deserializeUntyped(decryptedString);
            //String catcardNum = (String) payloadMap.get('searchString');

            if(string.isnotBlank(catcardNum)){
                catcardNum = String.escapeSingleQuotes(catcardNum);
                catcardNum = catcardNum.trim();   
                
              
                Integer resultlength = catcardNum.length();

                string extractloyaltynumber;
                string loyaltyaccountid;
                string loyaltyaccountstatus;


                if(resultlength == 9 ){
       
                    response.accountList = [SELECT id, Name, AccountNumber, RR_Loyalty_Account_Status__c,SOURCE__c 
                                                FROM Account 
                                                    WHERE AccountNumber =: catcardNum AND account.recordtype.developerName = 'Loyalty_Account_Type'
                                                        WITH USER_MODE];
                    
                    extractloyaltynumber = response.accountList[0].AccountNumber;
                    loyaltyaccountid = response.accountList[0].id;
                    loyaltyaccountstatus = response.accountList[0].RR_Loyalty_Account_Status__c;

                }else if(resultlength == 16 ){

                    response.accountList = [SELECT id, Name, RR_Loyalty_Account_ID__r.RR_Loyalty_Account_Status__c, RR_Loyalty_Account_ID__r.AccountNumber, AccountNumber, RR_Loyalty_Account_Status__c,SOURCE__c 
                                            FROM Account 
                                                WHERE AccountNumber =: catcardNum AND account.recordtype.developerName = 'Commercial_Account_Type' AND Account_Classification_TSYS__c = 'Corporate'
                                                    WITH USER_MODE];
                
                    extractloyaltynumber = response.accountList[0].RR_Loyalty_Account_ID__r.AccountNumber;
                    loyaltyaccountid = response.accountList[0].RR_Loyalty_Account_ID__r.id;
                    loyaltyaccountstatus = response.accountList[0].RR_Loyalty_Account_ID__r.RR_Loyalty_Account_Status__c;

                }

            //system.debug(extractloyaltynumber + 'extractloyaltynumber');
            //system.debug(loyaltyaccountstatus + 'loyaltyaccountstatus');


                if(loyaltyaccountstatus == 'Inactive') {
                    response.inactiveloyaltyaccount = true;
                }


                if (response.accountList.size() > 0) {
                    if (response.accountList.size() > 1) {			                 
                        return response;   
                    }

                    response.searchAccountId = loyaltyaccountid;
                    response.searchAccNo = extractloyaltynumber.substring(5,9);    

                    //system.debug('response.searchAccountId' + response.searchAccountId);
                }
            }


            if(response.inactiveloyaltyaccount == true) {
                response.inactiveloyaltyaccount = true;

            } else if (response.searchAccountId == null) {
                response.invalidAccount = true;	        
            }
            else {
                response.sendToAccountResults = true;
            }
            
        }
        catch(Exception ex){
            response.isSuccess = false;
            response.message = Label.GP_Unable_to_process;
            //System.debug(ex.getMessage() + ex.getStackTraceString());
        }
        return response;
    }
    
    @AuraEnabled
    public static  SearchResponse searchCatCredit(string catcreditNum) {
        SearchResponse response = new SearchResponse();
        response.isSuccess = false;
        try{	    	
            //system.debug('token = ' + token);
            
            //String decryptedString = MCF_EncryptionUtility.decryptAndValidateToken(token);
            //Map<String, Object> payloadMap = (Map<String, Object>) JSON.deserializeUntyped(decryptedString);
            //String catcreditNum = (String) payloadMap.get('searchString');
            
            if(string.isnotBlank(catcreditNum)){
                Integer resultlength = catcreditNum.length();
                if(resultlength == 16){
                    catcreditNum = catcreditNum.trim();                   
                    List<Account> accList = new List<Account>();
                    accList = [Select Id, Name, AccountNumber, RR_Loyalty_Account_ID__c, RR_Loyalty_Account_ID__r.Id, SOURCE__c,
                               RR_Loyalty_Account_ID__r.AccountNumber, Cat_Credit_Account_ID__c, Cat_Credit_Account_ID__r.AccountNumber, RecordtypeId
                               FROM Account WHERE AccountNumber =:String.escapeSingleQuotes(catcreditNum) with USER_MODE];
                    
                    if(!accList.isEmpty()){
                        Boolean isNACheck = GC_CP_Countries_Config__mdt.getInstance(accList[0].SOURCE__c.left(2)).Is_North_America_Enabled__c;
                        
                        if(accList[0].RecordtypeId == GC_Constants.CAT_CREDIT_ACCONT_RECORDTYPEID){
                            if(isNACheck){
                                //NA Cat credit account
                                response.isCatCreditAccount = true;
                                response.searchAccountId = accList[0].Id;
                                response.searchAccNo = accList[0].AccountNumber.right(4);
                                response.isSuccess = true;
                            }
                            else{
                                //INTL Cat credit account
                                if(accList[0].RR_Loyalty_Account_ID__c != null){
                                    response.isCatCreditAccount = false;
                                    response.searchAccountId = accList[0].RR_Loyalty_Account_ID__r.Id;
                                    response.searchAccNo = accList[0].RR_Loyalty_Account_ID__r.AccountNumber.right(4);
                                    response.isSuccess = true;
                                }
                                else{
                                    response.isCatCreditAccount = true;
                                    response.searchAccountId = accList[0].Id;
                                    response.searchAccNo = accList[0].AccountNumber.right(4);
                                    response.isSuccess = true;
                                }
                            }
                        }
                    }
                    else{
                        //Fetch virtual account
                        accList = [Select Id, Name, AccountNumber, RR_Loyalty_Account_ID__c, RR_Loyalty_Account_ID__r.Id, SOURCE__c, VAN__c, Cat_Credit_Account_ID__r.Id,
                                   RR_Loyalty_Account_ID__r.AccountNumber, Cat_Credit_Account_ID__c, Cat_Credit_Account_ID__r.AccountNumber, RecordtypeId
                                   FROM Account WHERE VAN__c =:String.escapeSingleQuotes(catcreditNum) with USER_MODE];
                        
                        if(!accList.isEmpty()){
                            if(accList[0].RecordtypeId == GC_Constants.VIRTUAL_ACCOUNT_RECORDTYPEID){
                                if(accList[0].RR_Loyalty_Account_ID__c == null && accList[0].Cat_Credit_Account_ID__c != null){
                                    response.isCatCreditAccount = true;
                                    response.searchAccountId = accList[0].Cat_Credit_Account_ID__r.Id;
                                    response.searchAccNo = (accList[0].Cat_Credit_Account_ID__r.AccountNumber != null) ? accList[0].Cat_Credit_Account_ID__r.AccountNumber.right(4) : null; // It will be null/undefined since we do not have accountNumber for CCC Account
                                    response.isSuccess = true;
                                }
                                else if(accList[0].RR_Loyalty_Account_ID__c != null){
                                    response.isCatCreditAccount = false;
                                    response.searchAccountId = accList[0].RR_Loyalty_Account_ID__r.Id;
                                    response.searchAccNo = accList[0].RR_Loyalty_Account_ID__r.AccountNumber.right(4);
                                    response.isSuccess = true;
                                }
                            }
                        }
                        else{
                            response.isSuccess = false;
                            response.message = Label.GC_CP_AccNotFound;
                        }
                    }
                }
                else{
                    response.isSuccess = false;
                    response.message = Label.GC_CP_AccNotFound;
                }           
            }        
        }catch(Exception ex){
            response.isSuccess = false;
            response.message = Label.GP_Unable_to_process;
        }
        return response;
    } 

  /*  @AuraEnabled
    public static  SearchResponse searchCatVanatage(string catVantageNum) {	  
        
        system.debug('catVantageNum' + catVantageNum);
        SearchResponse response = new SearchResponse();
        response.isSuccess = true;
        try{	    	
            if(string.isnotBlank(catVantageNum)){
                catVantageNum = catVantageNum.trim();   
                system.debug('catVantageNum' + catVantageNum);
                
                //Search by cont #
                // if (GC_Utility.isContract(catcardNum)) {
                response.accountList = [select id, Name, SOURCE__c from Account where AccountNumber =: catVantageNum];
                system.debug('***  response.accountList ' +   response.accountList);
                if (response.accountList.size() > 0) {
                    if (response.accountList.size() > 1) {			                 
                        return response;
                        system.debug('response' + response);
                        
                    }
                    //response.ccan = response.conts[0].account__c;
                    response.searchAccountId = response.accountList[0].id;
                    system.debug('response.searchAccountId' + response.searchAccountId);
                }
                //  } 
            }
            
            if (response.searchAccountId == null) {
                response.invalidAccount = true;	        
            }
            else{
                response.sendToAccountResults = true;
            }
            
        }
        catch(Exception ex){
            response.isSuccess = false;
            response.message = Label.GP_Unable_to_process;
            System.debug(ex.getMessage() + ex.getStackTraceString());
        }
        return response;
    }*/

     
    @AuraEnabled
    public static  SearchResponse searchCVAContracts(string cvaContNum) {
        String recordTypeDeveloperName = GC_CVA_Utilities.getSetting('Record Type', 'Contract', null);  
        String CVA_SOURCEDB =GC_CVA_Setting__mdt.getInstance('CVA_Source_Database').Value__c; 
        String activeStatus = 'ACTIVE' ;
        
        SearchResponse response = new SearchResponse();
        response.isSuccess = true;
        
        try{	    	
            //system.debug('token = ' + token);

            //String decryptedString = MCF_EncryptionUtility.decryptAndValidateToken(token);
            //Map<String, Object> payloadMap = (Map<String, Object>) JSON.deserializeUntyped(decryptedString);
            //String cvaContNum = (String) payloadMap.get('searchString');

            if(string.isnotBlank(cvaContNum)){
                cvaContNum = String.escapeSingleQuotes(cvaContNum);
                cvaContNum = cvaContNum.trim();
                //Search by contract Number or Serial number
                    List<Id> contractIds = new List<Id>();
                    Map<String,String> assetContractmap = new Map<String,String>();
                    for(Asset__c ast : [SELECT Id, Contract_Number__c 
                                            FROM Asset__c WHERE (Contract_Number__r.Name = : cvaContNum.replace(' ', '') 
                                                OR SerialNumber__c = : cvaContNum.replace(' ', '')) 
                                                    AND SOURCE__c LIKE :CVA_SOURCEDB 
                                                        WITH USER_MODE Limit 1]){
                        contractIds.add(ast.Contract_Number__c);
                        assetContractmap.put(ast.Contract_Number__c,ast.Id);
                        }
                        
                    List<Contract_c__c> contList = [SELECT Id, Name, SOURCE__c, Account__c, CVA_Status__c, RecordType.DeveloperName 
                                                        FROM Contract_c__c WHERE Id IN :contractIds 
                                                            AND RecordType.DeveloperName = :recordTypeDeveloperName 
                                                                AND SOURCE__c LIKE :CVA_SOURCEDB AND CVA_Status__c = :activeStatus 
                                                                    WITH USER_MODE Limit 1];
                    String astId;
                    if (contList.size() > 0) {
                        for(Contract_c__c temp :contList){
                            if(assetContractmap.containsKey(temp.Id)){
                                astId = assetContractmap.get(temp.Id);
                                response.isSuccess = true; 
                            }
                        }
                        response.searchAssetId = astId;
                        response.ccan = contList[0].Account__c;
                        response.searchContractId = contList[0].id;
                        response.conts =  contList;                    
                    }
               
            }        
            
            if (response.ccan == null) {
                response.invalidCont = true;	        
            }
            else{
                response.sendToAssetResults = true;
            }    
        }
        catch(Exception ex){
            response.isSuccess = false;
            response.message = Label.GP_Unable_to_process;
            //System.debug(ex.getMessage() + ex.getStackTraceString());
        }
        //System.debug('CVA Contract--->'+response);
        return response;
    }
     
    public static SearchContractDealerResponse searchContractsDealer(string contNum) {
        SearchContractDealerResponse response = new SearchContractDealerResponse();
        //Use sharing class to grant permission or dealer if user should be able to see the contract
        //Good to check sharing every time in case an account has new contracts added to it
        GP_ContractSharing contShare = new GP_ContractSharing();
        //Lookup by contract #
        if (GP_Utility.isContract(contNum)) {       
            response.conts = contShare.getDealerContracts(Userinfo.getUserId(), contNum);
            if (response.conts != null && response.conts.size() > 0) {
                //response.searchContractId = [select id from Contract_c__c where name =: contNum OR id in: response.conts limit 1].Id; // chetts1 OR condition
                /*ALM 3318 - Keith Baker 11/8/2021 - Added OR Contract_Number_Unformatted__c =: contNum 
     					   * Will Allow To Search without Dashes. 
     					   * Added in GP_Utility(Line 472)
     					   * Added in GP_ContractSharing (Line 161 & Line 201).
     					   */
                response.searchContractId = [SELECT id FROM Contract_c__c 
                                                WHERE name =: contNum OR Contract_Number_Unformatted__c =: contNum 
                                                    WITH USER_MODE LIMIT 1].Id; // Change made by Avinash ALM 2589
            }
        } else {
            //try by serial number instead
            Contract_c__c contractNumberForSerial = contShare.getContractNumber(contNum);
            if (contractNumberForSerial != null && !Test.isRunningTest()) {
                response.conts = contShare.getDealerContracts(Userinfo.getUserId(), contractNumberForSerial.Name);
                if (response.conts != null && response.conts.size() > 0) {
                    response.searchContractId = contractNumberForSerial.Id;
                }
            }else if(contractNumberForSerial != null && Test.isRunningTest()){
                response.searchContractId = contractNumberForSerial.Id;
            }//end if 
        }
        return response;
    }
    
    @AuraEnabled
    public static customMCF_Data getUserInfo() {
		Boolean isGuestUser = GC_Utility.isGuestUser();
        Boolean isDealerUser = GC_Utility.isDealerPortalUser();
        Boolean isInternalUser = GC_Utility.isInternalPortalUser();
        
        customMCF_Data userData = new customMCF_Data(isGuestUser, isDealerUser, isInternalUser);
		return userData;
	}

    //US 31777 Change Starts
    @AuraEnabled
	public static TA_Country__c getCountrySettings() {
        return GC_Utility.getCountrySettings();
    }
    //US 31777 Change Ends
 	public class customMCF_Data {
		
		@AuraEnabled public Boolean isGuestUser {get;set;}
        @AuraEnabled public Boolean isDealerUser {get;set;}
        @AuraEnabled public Boolean isInternalUser {get;set;}

 		public customMCF_Data(Boolean isGuestUser, Boolean isDealerUser, Boolean isInternalUser){
			this.isGuestUser = isGuestUser;
            this.isDealerUser = isDealerUser;
            this.isInternalUser = isInternalUser;
 		}
 	}
    
    @AuraEnabled
    public static void updateUserData() {
        
       
        try {
            GP_Session_Data__c userData = GP_Session_Data__c.getInstance();
            userData.isCommAcctUser__c = true;
            userData.isLeaseLoanUser__c = true;
            upsert as user userdata;
        } catch (Exception e) {
            string error = 'CP Search updateUser: ' + e.getMessage() + ' Trace: ' + e.getStackTraceString();
            //system.debug('Error: ' + error);
        }
    }
    
    public class SearchContractDealerResponse {
        public list <Contract_c__c> conts {get;set;}
        public string searchContractId {get;set;}
        
        public SearchContractDealerResponse(){
            conts = new list <Contract_c__c>();
        }
    }
    
    public class SearchCatCardResponse {
        public list <Account> accountList {get;set;}
        public string searchAccountId {get;set;}
        
        public SearchCatCardResponse(){
            accountList = new List<Account>();
        }
    } 
    
    
    public Class SearchResponse Implements GC_Aattributeable{
        @AuraEnabled
        public list <Contract_c__c> conts {get;set;}
        @AuraEnabled
        public list <Account> accountList {get;set;}
        @AuraEnabled
        public boolean isSuccess {get;set;}
        @AuraEnabled
        public string message {get;set;}
        @AuraEnabled
        public string ccan {get;set;}
        @AuraEnabled
        public string searchContractId {get;set;}
        @AuraEnabled
        public boolean sendToContractResults {get;set;}
        @AuraEnabled
        public boolean invalidCont {get;set;}
        
        @AuraEnabled
        public string searchAccountId {get;set;}
        @AuraEnabled
        public string searchAccNo {get;set;}
        @AuraEnabled
        public boolean sendToAccountResults {get;set;}
        @AuraEnabled
        public boolean invalidAccount {get;set;}
        
        @AuraEnabled
        public boolean inactiveloyaltyaccount {get;set;}
        
        @AuraEnabled
        public string searchAssetId {get;set;}
        @AuraEnabled
        public boolean sendToAssetResults {get;set;}
        
        @AuraEnabled
        public boolean isCatCreditAccount {get;set;}
        
        public SearchResponse(){
            conts= new list <Contract_c__c>();
        }
        
    }
}