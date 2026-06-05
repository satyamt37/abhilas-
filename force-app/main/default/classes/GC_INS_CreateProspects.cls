public with sharing class GC_INS_CreateProspects {

    /*******************************************************************************************************
    * @description Returns all Insurance Prospects related to a customer contact
    * @param contId the customer's contact Id
    * @return a list of related accounts
    */
    @AuraEnabled
    public static List<Account> retrieveRelatedAccounts(Id contId) {
        List<Account> accResults = new List<Account>();
        List<AccountContactRelation> accRelations = [SELECT Account.Id FROM AccountContactRelation WHERE ContactId = :contId WITH USER_MODE];
        List<Id> relatedAccIDs = new List<Id>();
        for(AccountContactRelation acr : accRelations) {
            relatedAccIDs.add(acr.Account.Id);
        }
        if(relatedAccIDs != null) {
            accResults= [
                SELECT Id, Name, RecordTypeId, Business_Type__c, Cust_DBA__c, Account_Ship_To_Address1__c, Account_Ship_To_City__c, Account_Ship_To_Country__c,
                Account_Ship_To_State_Province__c, Account_Ship_To_Zip_Postal_Code__c, Account_AR_Address__c, Account_AR_City__c, Account_AR_State__c, Account_AR_Zip__c, Account_AR_Country__c 
                FROM Account WHERE Id IN :relatedAccIDs AND RecordTypeID = :GC_INS_Utility.insProspectRecTypeId WITH USER_MODE
            ];
        }
        return accResults;
    }

    /*******************************************************************************************************
    * @description creates an Insurance Prospect Account and a related Contact for a customer user if they do not have one related to their user yet
    * @return the created prospect
    */
    @AuraEnabled
    public static Account initProspect() {
		GC_INS_CreateProspects.saveUtility ssvSystem = new GC_INS_CreateProspects.saveUtility();
        InsUserInfo user = getUserInfo();
        Account prospectAcc = new Account();
        Contact prospectCont = new Contact();

        prospectAcc.Name = user.currUserInfo.Contact.Account.Name;
        prospectAcc.RecordTypeId = GC_INS_Utility.insProspectRecTypeId;
        prospectAcc.Account_Ship_To_Address1__c = user.currUserInfo.Contact.Account.Account_Ship_To_Address1__c;
        prospectAcc.Account_Ship_To_City__c = user.currUserInfo.Contact.Account.Account_Ship_To_City__c;
        prospectAcc.Account_Ship_To_State_Province__c = user.currUserInfo.Contact.Account.Account_Ship_To_State_Province__c;
        prospectAcc.Account_Ship_To_Zip_Postal_Code__c = user.currUserInfo.Contact.Account.Account_Ship_To_Zip_Postal_Code__c;
        prospectAcc.Account_Ship_To_Country__c = user.currUserInfo.Contact.Account.Account_Ship_To_Country__c;
        prospectAcc.Account_AR_Address__c = user.currUserInfo.Contact.Account.Account_AR_Address__c;
        prospectAcc.Account_AR_City__c = user.currUserInfo.Contact.Account.Account_AR_City__c;
        prospectAcc.Account_AR_State__c = user.currUserInfo.Contact.Account.Account_AR_State__c;
        prospectAcc.Account_AR_Zip__c = user.currUserInfo.Contact.Account.Account_AR_Zip__c;
        prospectAcc.Account_AR_Country__c = user.currUserInfo.Contact.Account.Account_AR_Country__c;
        prospectAcc.Business_Type__c = user.currUserInfo.Contact.Account.Business_Type__c;
        
        List<Database.UpsertResult> results = ssvSystem.upsertRecords(prospectAcc); 
        prospectAcc.Id = results[0].getId();

        AccountContactRelation accRel = new AccountContactRelation();
        accRel.AccountId = prospectAcc.Id;
        accRel.ContactId = user.currUserInfo.ContactId;
        ssvSystem.upsertRecords(accRel);

        prospectCont.FirstName = user.currUserInfo.Contact.FirstName;
        prospectCont.LastName = user.currUserInfo.Contact.LastName;
        prospectCont.Email = user.currUserInfo.Contact.Email;
        prospectCont.Phone = user.currUserInfo.Contact.Phone;
        prospectCont.Contact_Type__c = 'Customer';
        prospectCont.Role__c = 'Other';
        prospectCont.AccountId = prospectAcc.Id;
        ssvSystem.upsertRecords(prospectCont);

        return prospectAcc;
    }

    /*******************************************************************************************************
    * @description creates a new insurance prospect and creates/updates the contact based on input
    * @param cont contact details
    * @param acc account details
    * @return the Id of the prospect and the contact
    */
    @AuraEnabled
    public static ResponseWrapper createInsuranceProspect(GC_INS_RequestModels.INSRequestContact cont, GC_INS_RequestModels.INSRequestAccount acc) {
		GC_INS_CreateProspects.saveUtility ssvSystem = new GC_INS_CreateProspects.saveUtility();
        GC_INS_Utility.SecureSave ssv = new GC_INS_Utility.SecureSave();
        InsUserInfo user = getUserInfo();
        Account prospectAcc = new Account();
        prospectAcc.Id = null;
        Contact prospectCont = new Contact();
        Boolean newAccount = acc.accountId == null ? true : false;
        GC_INS_CreateProspects.searchUtility su = new GC_INS_CreateProspects.searchUtility();
        Account selectedAcc = new Account();

        if(!newAccount) {
            if(user.isDealer) {
                selectedAcc = su.getCustomerById(String.escapeSingleQuotes(acc.accountId)); //if dealer run thesoql, system mode & if it is cust run the soql in user mode
            } else {
                try {
                    selectedAcc = [SELECT Id, Name, RecordTypeId FROM Account WHERE Id = :String.escapeSingleQuotes(acc.accountId) WITH USER_MODE];
                } catch(Exception e) {
                    System.debug(e.getMessage());
                    throw new AuraHandledException(e.getMessage());
                }
                
            }
            
            if(selectedAcc.RecordTypeId != GC_INS_Utility.insProspectRecTypeId) {
                //the selected account was not an insurance prospect, so we need to create one
                prospectAcc.RecordTypeId = GC_INS_Utility.insProspectRecTypeId;
                newAccount = true;
            } else {
                prospectAcc.Id = selectedAcc.Id;
            }
        } else {
            //no existing account was selected so we will create one
            prospectAcc.RecordTypeId = GC_INS_Utility.insProspectRecTypeId;
        }

        prospectAcc.Name = acc.accountName;
        prospectAcc.Account_Ship_To_Address1__c = acc.shipToAddress.street;
        prospectAcc.Account_Ship_To_City__c = acc.shipToAddress.city;
        prospectAcc.Account_Ship_To_State_Province__c = acc.shipToAddress.state;
        prospectAcc.Account_Ship_To_Zip_Postal_Code__c = acc.shipToAddress.postalCode;
        prospectAcc.Account_Ship_To_Country__c = acc.shipToAddress.country;
        prospectAcc.Account_AR_Address__c = acc.billingAddress.street;
        prospectAcc.Account_AR_City__c = acc.billingAddress.city;
        prospectAcc.Account_AR_State__c = acc.billingAddress.state;
        prospectAcc.Account_AR_Zip__c = acc.billingAddress.postalCode;
        prospectAcc.Account_AR_Country__c = acc.billingAddress.country;
        prospectAcc.Business_Type__c = acc.policyholderType;
        prospectAcc.Cust_DBA__c = acc.doingBusAs;
        
        List<Database.UpsertResult> results = new List<Database.UpsertResult>();
        if(user.isDealer) {
            results = ssvSystem.upsertRecords(prospectAcc);
        } else {
            results = ssv.doUpsert(prospectAcc);
        }
        
        prospectAcc.Id = results[0].getId();

        //if the user is a customer and this is a new prospect, relate the prospect account to the them
        if(user.isCustomer && newAccount) {
            AccountContactRelation accRel = new AccountContactRelation();
            accRel.AccountId = prospectAcc.Id;
            accRel.ContactId = user.currUserInfo.ContactId;
            ssvSystem.upsertRecords(accRel);
        }

        if(cont.contactId != null){
            cont.contactId = su.verifyContactId(cont.contactId, prospectAcc.Id);
        }

        if(cont.contactId != null && selectedAcc.RecordTypeId == GC_INS_Utility.insProspectRecTypeId) {
            prospectCont.Id = cont.contactId;
        } else {
            prospectCont.AccountId = prospectAcc.Id;
            prospectCont.Contact_Type__c = 'Customer';
            prospectCont.Role__c = 'Other';
        }
        prospectCont.FirstName = cont.FirstName;
        prospectCont.LastName = cont.LastName;
        prospectCont.Email = cont.Email;
        prospectCont.Phone = cont.Phone;
        List<Database.UpsertResult> conResults = new List<Database.UpsertResult>();
        if(prospectCont.FirstName != null && prospectCont.LastName !=null) {
            if(user.isDealer || (user.isCustomer && prospectCont.Id == null)) {
                conResults = ssvSystem.upsertRecords(prospectCont);
            } else {
                conResults = ssv.doUpsert(prospectCont);
            }
            if(conResults[0].isSuccess())
			 prospectCont.Id =conResults[0].getId();
        }

        ResponseWrapper response = new ResponseWrapper();
        response.accountId = prospectAcc.Id;
        response.contactId = prospectCont.Id;

        return response;
    }

    @AuraEnabled
    public static InsUserInfo getUserInfo() {
        InsUserInfo user = new InsUserInfo();
        return user;
    }

    public inherited sharing class InsUserInfo {
        @AuraEnabled
        public Boolean isDealer;
        @AuraEnabled
        public Boolean isCustomer;
        @AuraEnabled
        public Boolean isInternalUser;
        
        @AuraEnabled
        public User currUserInfo = new User();

        public InsUserInfo() {
            system.debug('internal ##########'+GC_Utility.isInternalPortalUser());
            this.isDealer = false;
            this.isCustomer = false;
			this.isInternalUser =false;
            
            GC_INS_CreateProspects.searchUtility su = new GC_INS_CreateProspects.searchUtility();
            this.currUserInfo = su.getCurrentUser();

            if(this.currUserInfo.Profile.Name != null){
                this.isDealer = (this.currUserInfo.Profile.Name == 'FPD-Dealer Partner' || this.currUserInfo.Profile.Name == 'FPD-Portal Partner');
                this.isCustomer = this.currUserInfo.Profile.Name == 'FPD-Global Portal Manager Overage';
           }
            
			//Enable isInternalUser flag for internal profile and CE direct permission set
            String ceDirectps= 'CE_Direct';
            List<String> permSetName = new List<String>();
            System.debug(GC_Utility.currentUser.Id);
            List< PermissionSetAssignment> ps = [SELECT Id, PermissionSet.Name, Assignee.Name FROM PermissionSetAssignment WHERE AssigneeId = : GC_Utility.currentUser.Id with system_mode];
            for (PermissionSetAssignment p : ps) {
                permSetName.add(p.PermissionSet.name);
            }
                System.debug(permSetName+'inernal user '+ceDirectps);
            System.debug(GC_Utility.isInternalPortalUser());
            if (GC_Utility.isInternalPortalUser() && permSetName.contains(ceDirectps)) {
                 this.isInternalUser = true;
            }
		}
    }

    public class ResponseWrapper{
        @AuraEnabled public Id accountId;
        @AuraEnabled public Id contactId;
    }

    private without sharing class searchUtility {
        private User getCurrentUser() {
            return [
                SELECT Id, Name, AccountId, Contact.FirstName, Contact.LastName, Contact.Phone, Contact.MobilePhone, Contact.Email, ContactId, Contact.Account.Name, Profile.Name,
                Contact.Account.Account_Ship_To_Address1__c, Contact.Account.Account_Ship_To_City__c, Contact.Account.Account_Ship_To_Country__c, Contact.Account.Account_Ship_To_State_Province__c,
                Contact.Account.Account_Ship_To_Zip_Postal_Code__c, Contact.Account.Account_AR_Address__c, Contact.Account.Account_AR_City__c, Contact.Account.Account_AR_State__c, 
                Contact.Account.Account_AR_Zip__c, Contact.Account.Account_AR_Country__c, Contact.Account.Business_Type__c
                FROM User WHERE Id = :UserInfo.getUserId() with system_mode
            ];
        }

        private Id verifyContactId(Id contId, Id accId){
            Id returnId;
            List<Contact> contacts = [
                SELECT Id FROM Contact WHERE AccountId = :accId AND Id = :contId WITH SYSTEM_MODE
            ];
            if(!contacts.isEmpty()){
                returnId = contacts[0].Id;
            }
            return returnId;
        }

        private Account getCustomerById(Id custId) {
            return [SELECT Id, Name, RecordTypeId FROM Account WHERE Id = :custId with system_mode];
        }
    }

	private without sharing class saveUtility {
		private List<Database.UpsertResult> upsertRecords(Object records){
			System.AccessLevel level = System.AccessLevel.SYSTEM_MODE; 
        	GC_INS_Utility.SecureSave ssvSystem = new GC_INS_Utility.SecureSave(level);
			return ssvSystem.doUpsert(records);
		}
	}
}