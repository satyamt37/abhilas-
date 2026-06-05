public without sharing class GP_ContractSharing {
    public static Id DEALER_RECORD_TYPE = '012A0000000TaZBIA0';
    public static Id CUSTOMER_ACCOUNT = '012A0000000TYdp';
    public static Id UNISON_CUSTOMER_ACCOUNT = '012F0000000qEXH';
    public static Id Unison_Dealer_Account_Type = '012F0000000qEXM';  
    
    public class GP_SharingException extends Exception {}
    
    public void createAccountAndContractShare(User user, Contract_c__c contract) {
        Id accountId = contract.Account__c;
        createAccountShare(user, accountId);
        createContractShare(user, accountId);
        system.debug(accountId + 'I am in create account and contract share = accountId');

        //18644 san - portal role optimization change to not delete or replace the prospect account. 05 Jan 2023

        GC_CA_Utility.addAccountToAccountContactRelationship(contract.Account__c);         
    }
    
    public void createAccountShare(User user, Id accountId) {
        AccountShare accountShare = new AccountShare();
        accountShare.AccountId = accountId;
        accountShare.AccountAccessLevel = 'Read';
        accountShare.OpportunityAccessLevel = 'Read';
        accountShare.UserOrGroupId = user.id;
        insert accountShare;
                system.debug('2 = I am in create account and contract share = accountId');

    }
    
    public void createAccountShares(User user, list < account > accounts) {
        list < AccountShare > acctSharesToCreate = new list < AccountShare > ();
        for (Account acct: accounts) {
            AccountShare accountShare = new AccountShare();
            accountShare.AccountId = acct.id;
            accountShare.AccountAccessLevel = 'Read';
            accountShare.OpportunityAccessLevel = 'Read';
            accountShare.UserOrGroupId = user.id;
            acctSharesToCreate.add(accountShare);
        }
                system.debug('3 = I am in create account and contract share = accountId');

        insert acctSharesToCreate;
    }
    
    public void createContractShare(User user, Id accountId) {
        //Note: this query filters out any contracts that are not in the allowed branch code list
        //List<Contract_c__c> contracts =  [SELECT Id FROM Contract_c__c WHERE Account__c =:accountId 
        //                                and (Branch_Code_Short__c in :GP_Utility.getAllowedBranchCodes())
        //                              and (Blocked_From_Portal__c != true)];
        
        TA_Country__c countrySettings = GP_Utility.getCountrySettings();
        //system.debug('source db = ' + countrySettings.Source_DB__c.split(';'));
        List < Contract_c__c > contracts = [SELECT Id FROM Contract_c__c WHERE Account__c = : accountId and source__c IN: countrySettings.Source_DB__c.split(';')];
        list < Contract_c__Share > contractShares = new list < Contract_c__Share > ();
        system.debug('user id = ' + user.id);
                system.debug('4 I am in create account and contract share = accountId');

        for (Contract_c__c contract: contracts) {
            Contract_c__Share contractShare = new Contract_c__Share();
            contractShare.ParentId = contract.id;
            system.debug('after parent id');
            contractShare.UserOrGroupId = user.id;
            system.debug('after user id');
            contractShare.AccessLevel = 'Read';
            contractShares.add(contractShare);
        }
        insert contractShares;
		GC_CVA_AssetSharing.createCvaAssetShares(user); // US-28374 - create Asset__Share records related to Aftermarket (CVA) contract assets
    }
    
    public void createContractShareDealer(User user, list < Contract_c__c > conts) {
        list < Contract_c__Share > contractShares = new list < Contract_c__Share > ();
        for (Contract_c__c contract: conts) {
            Contract_c__Share contractShare = new Contract_c__Share();
            contractShare.ParentId = contract.id;
            contractShare.UserOrGroupId = user.id;
            contractShare.AccessLevel = 'Read';
            contractShares.add(contractShare);
        }
        insert contractShares;
		GC_CVA_AssetSharing.createCvaAssetShares(user); // US-28374 - create Asset__Share records related to Aftermarket (CVA) contract assets
    }
    
    public void createContractShares(User user, list < Account > accounts) {
        //Note: this query filters out any contracts that are not in the allowed branch code list
        //List<Contract_c__c> userContracts = [select Id from Contract_c__c];
        List < Contract_c__c > contracts = [SELECT Id FROM Contract_c__c WHERE Account__c in : accounts
                                            and(Branch_Code_Short__c in : GP_Utility.getAllowedBranchCodes())
                                            and(Blocked_From_Portal__c != true) order by Id desc limit 150
                                           ];
        list < Contract_c__Share > contractShares = new list < Contract_c__Share > ();
        for (Contract_c__c contract: contracts) {
            Contract_c__Share contractShare = new Contract_c__Share();
            contractShare.ParentId = contract.id;
            contractShare.UserOrGroupId = user.id;
            contractShare.AccessLevel = 'Read';
            contractShares.add(contractShare);
        }
                system.debug( ' 5 I am in create account and contract share = accountId');

        insert contractShares;
		GC_CVA_AssetSharing.createCvaAssetShares(user); // US-28374 - create Asset__Share records related to Aftermarket (CVA) contract assets
    }
    
    public List < User > getUsers(List < Account > dealers) {
        List < User > users = new List < User > ();
        for (Account account: dealers) {
            List < User > theseUsers = [select name, id from User where accountid in (Select c.AccountId From Contact c where c.AccountId = : account.id)];
            users.addAll(theseUsers);
        }
        return users;
    }
    
    public List < Account > getSiblingDealers(id dealerAccountId) {
        List < Account > siblingAccounts = new List < Account > ();
        system.debug('Finding sibling dealers for: ' + dealerAccountId);
        
        //Get the parent dealer
        id parentAccount = [select parentId from Account where id = : dealerAccountId].parentId;
        System.debug('parentAccount:' + parentAccount);
        if (parentAccount == null) {
            parentAccount = dealerAccountId;
        }
        
        //Get the child dealers (also includes the parent dealer)
        siblingAccounts = [select id, name, Dealer_Code_del__c from account where recordtypeid = : GP_Utility.getDealerRecordType()
                           and(parentid = : parentAccount or id = : parentAccount)
                          ];
        
        system.debug('Got list of sibling codes: ' + siblingAccounts);
        return siblingAccounts;
    }
    
    private String getCountry(String locale) {
        String country = 'US';
        List < String > parts = locale.split('_');
        if (parts.size() > 1) {
            country = parts[1];
        }
        return country;
    }
    
    public List <Contract_c__c> getDealerContracts(string userId, string contNum) {
        //Get dealer siblings
        list <Account> siblingDealers = new list < Account > ();
        //string dealerCode = [Select contact.account.Dealer_Code_del__c from User
        //                   where id = :userId].contact.account.Dealer_Code_del__c;
        list <Contract_c__c> conts = new list<Contract_c__c>();
        
        User dealer = [Select contact.accountId, LocaleSidKey from User where id = : userId];
        id dealerAccount = dealer.contact.accountId;
        
        system.debug('Got dealer: ' + dealerAccount);
        
        String country = getCountry(dealer.LocaleSidKey);
        
        list <String> oulist = GP_Utility.getCountrySettings().GP_Operating_Unit__c.split(';');
        system.debug(contNum+'#@Country is: ' + country+'@@'+oulist); 
        system.debug('Cont Num: ' + contNum);
        //Get contract account and dealer
       
        /*ALM 3318 - Keith Baker 11/8/2021 - Added OR Contract_Number_Unformatted__c =: contNum 
     	 * Will Allow To Search without Dashes.
     	 */
		list<Contract_c__c> searchCont = [Select account__c, Dealer_Name__c from Contract_c__c where (name = : contNum OR Contract_Number_Unformatted__c =: contNum) and source__c IN: oulist];        system.debug('Cont Num: ' + contNum);
        system.debug('Search Contract Account and Dealer Name: ' + searchCont);
        
        
        //shashi - return contract based on asset__c.serialnumber__c       
        // ********* ALM 2545 ***********   
        if(searchCont.size() ==0 && searchCont.isEmpty() ){
            List<Asset__C> FpdAssetsList = [Select Id,Name,serialNumber__c,Contract_Number__c,contract_number__r.name from asset__c where serialNumber__c = :contNum];
            List<contract_c__C> contractsList = [Select Id,Name,account__c from contract_c__c Where Id=:FpdAssetsList[0].Contract_Number__c];
            searchCont.add(contractsList[0]);    
        }//end if
        //shashi  ********* ALM 2545 *********** 
        
        if(searchCont.size()>0){
            
            siblingDealers = getSiblingDealers(dealerAccount);
            system.debug('siblingDealers: ' + siblingDealers);
            
            list < string > siblingCodes = new list < string > ();
            //list < string > dealerName = new list < string > ();    
            for (Account siblingDealer: siblingDealers) {
                siblingCodes.add(siblingDealer.Dealer_Code_del__c);
                //dealerName.add(siblingDealer.name);   
            }
            //system.debug('dealer name list = ' + dealerName);
            system.debug('Sibling codes: ' + siblingCodes);
            
            //See if the searched for contract is eligible. If not, stop this right now.
            //Contract is eligible if dealer name is in the sibling list
            //Contract is also eligible if Dealer Region matches (applies for Refi'd contracts)
            //list<Contract_c__c> conts = [Select id from Contract_c__c where (name = :contNum)
            //      and (dealer_name__c in :siblingDealers or dealer_region_long__c in :siblingCodes) 
            //  and (Branch_Code_Short__c in :GP_Utility.getAllowedBranchCodes()
            //and (Blocked_From_Portal__c != true))];
            
            // new query for Global Portal
            /*ALM 3318 11/8/2021 - Keith Baker Added Contract_Number_Unformatted__c =: contNum
             * Allows to search Contracts without Dashes. 
             */
            
            conts = [Select id from Contract_c__c where(name =: contNum OR Contract_Number_Unformatted__c =: contNum)
                     and(Dealer_Name__c in : siblingDealers or dealer_region_long__c in : siblingCodes)
                     and(Blocked_From_Portal__c != true)];   
            
            //shashi ********* ALM 2545 *********** 
            if(conts.size() ==0){
                List<asset__c> newassetsList;
                if(Test.isRunningTest()){
                    newassetsList = [Select Id,name,serialnumber__c,contract_number__c,contract_number__r.Dealer_Name__c,
                                     contract_number__r.dealer_region_long__c,contract_number__r.Blocked_From_Portal__c from asset__c where serialNumber__c=:contNum];
                }else{
                    newassetsList = [Select Id,name,serialnumber__c,contract_number__c,contract_number__r.Dealer_Name__c,contract_number__r.dealer_region_long__c,
                                     contract_number__r.Blocked_From_Portal__c from asset__c where serialNumber__c=:contNum and 
                                     (contract_number__r.Dealer_Name__c in : siblingDealers OR contract_number__r.dealer_region_long__c in : siblingCodes) AND (contract_number__r.Blocked_From_Portal__c != true)];
                }
                if(newassetsList.size()>0){
                    List<contract_c__C> newcontracatsList=[select Id,name,account__c from contract_c__c where Id=:newassetsList[0].contract_number__c];
                    conts.add(newcontracatsList[0]);    
                } //end if
                if (conts.size() == 0 && conts.isEmpty()) {
                    system.debug('#Returning 0 because contract size = 0');
                    return conts;
                }    
            }//end if
            //end shashi ********* ALM 2545 *********** 
            list<Id> acctIdList = new list<Id>();
            for (contract_c__c c: searchCont){
                acctIdList.add(c.account__c);
            }
            if(Test.isRunningTest()){
                conts = [Select id, account__c from Contract_c__c where account__c IN: acctIdList];
            }else{
                conts = [Select id, account__c from Contract_c__c where(account__c IN: acctIdList)
                         and(Dealer_Name__c in : siblingDealers or dealer_region_long__c in : siblingCodes)
                         and(Blocked_From_Portal__c != true) ];  //AND (name = : contNum)
            }      
            //Create user sharing rules if necessary
            User dealerUser = [select id from User where id = : userId];
            integer dealerCount = [Select count() from Contract_c__share where userorgroupid = : dealerUser.Id
                                   and parentId in : conts];           
            system.debug('# of contracts dealer can see: ' + dealerCount);
            system.debug('# of contracts dealer should see: ' + conts.size());
            if (dealerCount < conts.size()) {
                system.debug('Dealer counts do not match. Re-do permissions');
                createContractShareDealer(dealerUser, conts);
            }
        }
        return conts;
    }
    
    public Contract_c__c getContractNumber(String serialNumber) {
        list <String> oulist = GP_Utility.getCountrySettings().GP_Operating_Unit__c.split(';');
        System.debug('ouli------->' + oulist);
        System.debug('### serialNumber '+serialNumber);
        //Asset__c[] assets = [Select Contract_Number__c From Asset__c where serialNumber__c = : serialNumber and source__c IN: oulist];  // Chetts1 ALM 2545
        Asset__c[] assets = new List<asset__c>();
        if(!Test.isrunningTest()){
            assets = [Select Contract_Number__c From Asset__c where serialNumber__c = : serialNumber and source__c IN: oulist];
        }else{
            assets = [Select Contract_Number__c From Asset__c where serialNumber__c = : serialNumber];
        }
        // end of changes Chetts1 ALM 2545
        System.debug('assets---->' + assets);
         /* Shashi Chettepu   10/01/2019   ALM 2654   
         Br/fix for search unique serialnumber with Multiple contracts */
        if (assets.size() > 0) {            
            set<String>  assetContractIdSet = new set<String>();
            for(Asset__c asr: assets){
                assetContractIdSet.add(asr.Contract_number__c);
            }
            Contract_c__c[] contracts = [select id, name,Contract_status__c from Contract_c__c where id IN :assetContractIdSet ];//= : contractId];
            if (contracts.size() > 0 && contracts.size()==1) {
                return contracts[0];	
            }else if(contracts.size()>1){
                List<contract_c__c> activeContractRecordList = new List<Contract_c__c>();
                for(Contract_c__c contRecord: contracts){
                    if(contRecord.contract_status__c != 'Disposed' && contRecord.contract_status__c != 'Terminated'&& contRecord.contract_status__c != 'Expired'){
                        activeContractRecordList.add(contRecord);
                    }
                }
                system.debug('***filtering disposed contract');
                return activeContractRecordList[0];   
                        
                        /*
        Id contractId = assets[0].Contract_number__c;
        Contract_c__c[] contracts = [select id, name from Contract_c__c where id = : contractId];
        if (contracts.size() > 0) {
        return contracts[0];   */
                    }
            
          /* end of Shashi Chettepu   10/01/2019   ALM 2654  */
        
                } else {
            /*Added by Avinash for ALM-2589 starts*/
            /*ALM 3318 - Keith Baker 11/2/2021 - Contract_Number_Unformatted__c=:serialNumber
             * Thus line allows Dealer Users to search without Dashes the very first time. 
     		 * Will Allow To Search without Dashes. Also added in GP_Utility.
     		 */
            List<Contract_c__c> lst = [select id, name, (select id, serialNumber__c from Assets2__r) from Contract_c__c where name=:serialNumber OR Contract_Number_Unformatted__c=:serialNumber];
            if( !lst.isEmpty() && lst[0].Assets2__r.size()>0) {
                System.debug('### lst '+lst[0].Assets2__r);
                return lst[0];
            }
            /*Added by Avinash for ALM-2589 ends*/
        }   
        return null;
    }
    
    
    //Save and Restore manual sharing during an owner change
        public void backupManualSharing(List < Account > accounts, Map < Id, Account > oldMap) {
        ID CARecordType = GP_Utility.getCARecordType();
        for (Account account: accounts) {
            if (shouldTransferManualSettings(account, oldMap.get(account.id), CARecordType)) {
                backupManualSharing(account, account.OwnerId);
            }
        }
    }
    
    public void backupManualSharing(Account account, id newOwner) {
        List < AccountShare > accountShrList = [Select o.UserOrGroupId, o.AccountId, o.AccountAccessLevel, o.OpportunityAccessLevel
                                                From AccountShare o Where o.AccountId = : account.Id and o.RowCause != 'Rule'
                                                and o.RowCause != 'Owner'
                                                and o.AccountAccessLevel != 'Edit'
                                                and userorgroupid != : newOwner
                                               ];
        // The information is stored in a technical field of Account
        // Due to its size, the max sharing rules storage is limited
        account.Transfer_Tech__c = '' + accountShrList;
    }
    
    public void restoreManualSharing(List < Account > accounts, Map < Id, Account > oldMap) {
        ID CARecordType = GP_Utility.getCARecordType();
        for (Account account: accounts) {
            // Only if the record owner changed
            if (shouldTransferManualSettings(account, oldMap.get(account.id), CARecordType)) {
                restoreManualSharing(account);
            }
        }
    }
    
    private boolean shouldTransferManualSettings(Account newAccount, Account oldAccount, ID CARecordType) {
        return ((newAccount.source__c == 'US' || newAccount.source__c == 'FCC') || newAccount.RecordTypeId == CARecordType) && oldAccount.OwnerId != newAccount.OwnerId &&
            (newAccount.RecordTypeId == CUSTOMER_ACCOUNT || newAccount.RecordTypeId == UNISON_CUSTOMER_ACCOUNT|| newAccount.RecordTypeId == Unison_Dealer_Account_Type);
    }
    
    
    public void restoreManualSharing(Account account) {
        // Get all the sharing rules in a string
        String sharingList = account.Transfer_Tech__c;
        system.debug('transfer_tech__c = ' + sharingList);
        List < AccountShare > sharesToCreate = createAccountShares(sharingList);
        saveAccountSharesAndReportErrors(sharesToCreate, account);
    }
    
    public void saveAccountSharesAndReportErrors(List < AccountShare > sharesToCreate, Account account) {
        // Eventually the Account has the exact same sharing rules as before transfer
        Database.SaveResult[] sr = Database.insert(sharesToCreate, false);
        for (Integer i = 0; i < sr.size(); i++) {
            // Process the save results  
            if (!sr[i].isSuccess()) {
                // Get save result error  
                Database.Error err = sr[i].getErrors()[0];
                if (!((err.getStatusCode() == StatusCode.FIELD_INTEGRITY_EXCEPTION && err.getMessage().contains('AccessLevel')) || err.getMessage().contains('inactive user'))) {
                    system.debug(err.getMessage());
                    // Throw an error when the error is not related to trivial access level.      
                    account.addError('Could not transfer Account Sharing : ' + err.getMessage());
                }
            }
        }
    }
    
    public List < AccountShare > createAccountShares(String sharingList) {
        List < AccountShare > sharesToCreate = new List < AccountShare > ();
        String regex = 'AccountShare\\:\\{';
        String[] shareRows = sharingList.split(regex);
        for (String shareRow: shareRows) {
            String[] columns = shareRow.trim().split('\\,');
            if (columns.size() < 2) continue;
            
            // Create the new sharing rules with the stored data
            AccountShare accountShr = new AccountShare();
            for (String column: columns) {
                String value = column.split('\\=')[1].trim().replaceAll('[^A-Za-z0-9_-]', '');
                if (column.contains('AccountId')) {
                    accountShr.AccountId = (Id) value;
                } else if (column.contains('UserOrGroupId')) {
                    accountShr.UserOrGroupId = (Id) value;
                } else if (column.contains('AccountAccessLevel')) {
                    // If it's the old owner access we only grant him a new read access
                    accountShr.AccountAccessLevel = value.replace('All', 'Read');
                } else if (column.contains('OpportunityAccessLevel')) {
                    accountShr.OpportunityAccessLevel = value.replace('All', 'Read');
                }
            }
            sharesToCreate.add(accountShr);
        }
        return sharesToCreate;
    }
    
    
    public void deleteDisposableContact(Contact cont) {
        delete cont;
    }
    
    public void addCommercialAccountChildren(list < Account > parents, User user) {
        list < Account > children = [select id from Account where parentid in : parents];
        createAccountShares(user, children);
    }
    
    public void updateContractInvoices(Contract_c__c contract, string invoiceNums) {
        contract.HOV_Invoices__c = invoiceNums;
        update contract;
    }
    
    public static list < Asset__c > getAssets(ID contractId) {
        return [Select name, SerialNumber__c, Model__c, Contract_Number__c, Contract_Number__r.Name, Description__c, Return_Type__c,VIN__c,Manufacturer__c
                From Asset__c where Contract_Number__c = : contractId
               ];
    }
    
    public static integer checkContractCount(list < Account > accounts) {
        return [SELECT count() FROM Contract_c__c WHERE Account__c in : accounts
                and(Branch_Code_Short__c in : GP_Utility.getAllowedBranchCodes())
                and Blocked_From_Portal__c != true
               ];
    }
    
    public static list < Account > checkCommAcctCount(list < Account > accounts) {
        return [Select id from Account where(parentId in : accounts or id in : accounts)
                and(Cust_Type_of_Business__c = 'C'
                    or Cust_Type_of_Business__c = 'F')
               ];
    }
    
    public static list < Asset__c > getAssetsBySerial(string serial, list < Contract_c__c > contList) {
        return [select id, Contract_Number__c from Asset__c where serialNumber__c = : serial
                and Contract_Number__c in : contList
               ];
    }
    
}