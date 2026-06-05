public with sharing class GC_RR_MergeCVRAccountsInvocable {
	public class MyCustomException extends Exception {}
    /**
     *  Custom class to serve as input for the invocable method.
     */
    public with sharing class MergeRequest {
        @InvocableVariable(label='Retain CCID' description='CCID of the Account to retain')
        public String retainCCID;

        @InvocableVariable(label='Deactivate CCID' description='CCID of the Account to deactivate')
        public String deactivateCCID;

        @InvocableVariable(label='Recommended CCID' description='Recommended CCID from external system')
        public String recommendedCCID;
    }

    /**
     * @description Invocable method to merge CVR accounts. It can be called from Flow.
     * @param requests A list of a single MergeRequest object.
     */
    @InvocableMethod(label='Merge CVR Accounts (Single)' description='Merges two CVR accounts by deactivating one and reassigning related records to the other, for a single request.')
    public static void mergeCVR(List<MergeRequest> requests) {
        // Since bulkification is not required, process only the first (and only) request in the list.
        if (requests == null || requests.isEmpty()) {
            throw new MyCustomException('Request is empty.');
        }

        MergeRequest request = requests[0];
        
        Boolean hasRetain = !String.isBlank(request.retainCCID);
        Boolean hasDeactivate = !String.isBlank(request.deactivateCCID);
        Boolean hasRecommended = !String.isBlank(request.recommendedCCID);


        // Validate input: Either only recommendedCCID is provided, or both retainCCID and deactivateCCID are provided, but not both.
        if (!((hasRecommended && !hasRetain && !hasDeactivate) || (!hasRecommended && hasRetain && hasDeactivate))) {
            throw new MyCustomException('Provide either only recommendedCCID, or both retainCCID and deactivateCCID, but not both.');
        }

        List<String> ccidList = new List<String>();
		List<Account> loyaltyAccounts = null;
		
			
		
		String selectClause = 'SELECT Id, Name, RecordTypeId, RR_Loyalty_Account_Status__c, RR_CCID__c, RR_Recommended_CCID__c, DCN__c FROM Account WHERE RecordType.DeveloperName = \'Loyalty_Account_Type\' AND RR_Loyalty_Account_Status__c = \'Active\'';

		String whereClause = '';

		if (hasRecommended) {
			ccidList.add(request.recommendedCCID);
			whereClause += ' AND RR_Recommended_CCID__c IN :ccidList';
		} else if (hasRetain && hasDeactivate) {
			ccidList.add(request.retainCCID);
			ccidList.add(request.deactivateCCID);
			whereClause += ' AND RR_CCID__c IN :ccidList';
		}

		// Only execute the query if ccidList has elements.
		if (!ccidList.isEmpty()) {
			String finalQuery = selectClause + whereClause + ' WITH USER_MODE';
			loyaltyAccounts = Database.query(finalQuery);
		}

        if (loyaltyAccounts == null || loyaltyAccounts.size() != 2) {
            throw new MyCustomException('Cannot identify two loyalty Accounts for merge based on input.');
        }

        Account retainAccount = null;
        Account deactivateAccount = null;

		// Identify retain and deactivate accounts
        for (Account acc : loyaltyAccounts) {
            if ((acc.RR_CCID__c == request.retainCCID && hasRetain)||  (acc.RR_CCID__c != null && acc.RR_CCID__c ==  request.recommendedCCID)) 
                retainAccount = acc;
            else if ((acc.RR_CCID__c == request.deactivateCCID && hasDeactivate) || (acc.RR_CCID__c == null || acc.RR_CCID__c != request.recommendedCCID ))
                deactivateAccount = acc;
        }

        if (retainAccount == null || deactivateAccount == null) {
            throw new MyCustomException('Could not identify retainAccount and deactivateAccount.');
        }
       
        // Mark the deactivated account as Inactive
        deactivateAccount.RR_Loyalty_Account_Status__c = 'Inactive';
        deactivateAccount.RR_Loyalty_Account_Inactive_Reason__c = 'Duplicate CVR';
        // Reassign associated Commercial and Virtual accounts
        List<Account> associatedAccounts = [SELECT Id, Name, RecordTypeId, RR_Loyalty_Account_ID__c, RR_CCID__c, DCN__c 
                            FROM Account 
                            WHERE RR_Loyalty_Account_ID__c = :deactivateAccount.Id 
                            AND RecordType.DeveloperName in ('Commercial_Account_Type', 'Virtual_Account_Type')
                            WITH USER_MODE
                           ];

        for (Account acc : associatedAccounts) {
            acc.RR_Loyalty_Account_ID__c = retainAccount.Id;
            acc.RR_CCID__c = retainAccount.RR_CCID__c;
            acc.DCN__c = retainAccount.DCN__c;
        }

        // Check for LoyaltyProgramMember child records with balance > 0
        List<LoyaltyProgramMember > lpmList = [
		    Select ID, MembershipNumber from LoyaltyProgramMember where ID in 
            (select LoyaltyMemberId
            from LoyaltyMemberCurrency 
            where PointsBalance > 0
            and LoyaltyMember.AccountId = :deactivateAccount.Id)
            WITH USER_MODE
        ];

        if (!lpmList.isEmpty()) {
            throw new MyCustomException('Cannot merge: Deactivated account has Loyalty Program Member(s) with balance greater than zero. ');
        }

        // Remove AccountContactRelation records from deactivateAccount. If not present on retainAccount add it to retainAccount.
        Set<String> retainContactEmails = new Set<String>();
        List<AccountContactRelation> retainRelations = [
            SELECT ContactId, AccountId, Contact.Email, Contact.GC_MCF_Created_Contact__c
            FROM AccountContactRelation
            WHERE AccountId = :retainAccount.Id
            WITH USER_MODE
        ];
        for (AccountContactRelation acr : retainRelations) {
            if (acr.Contact != null && acr.Contact.Email != null) {
                retainContactEmails.add(acr.Contact.Email);
            }
        }

        List<AccountContactRelation> deactivateRelationsToDelete = new List<AccountContactRelation>();
        List<AccountContactRelation> deactivateRelations = [
            SELECT Id, ContactId, AccountId, IsDirect, Contact.Email, Contact.GC_MCF_Created_Contact__c
            FROM AccountContactRelation
            WHERE AccountId = :deactivateAccount.Id
            WITH USER_MODE
        ];
        List<Contact> contactsToUpdate = new List<Contact>();
        List<AccountContactRelation> newRelationsToInsert = new List<AccountContactRelation>();

        for (AccountContactRelation dacr : deactivateRelations) {
            String email = dacr.Contact != null ? dacr.Contact.Email : null;
            if ((email == null || retainContactEmails.contains(email)) && !dacr.isDirect) {
                deactivateRelationsToDelete.add(dacr);
            }else if (( !retainContactEmails.contains(email) && dacr.isDirect ) || (dacr.isDirect && dacr.Contact.GC_MCF_Created_Contact__c )) {
                //update the contacts AccountId to retainAccount
                dacr.Contact.AccountId = retainAccount.Id;
                contactsToUpdate.add(dacr.contact);
                deactivateRelationsToDelete.add(dacr);
            }else if (!retainContactEmails.contains(email) && !dacr.isDirect){
                //move relationshipts to retain account
                AccountContactRelation newRelation = new AccountContactRelation(
                    AccountId = retainAccount.Id,
                    ContactId = dacr.ContactId
                );
                
                newRelationsToInsert.add(newRelation); 
                deactivateRelationsToDelete.add(dacr);
            }
        }
        if (!contactsToUpdate.isEmpty() && Schema.sObjectType.Contact.isUpdateable()) {
            update as user contactsToUpdate;
        }

        if (!deactivateRelationsToDelete.isEmpty() && Schema.sObjectType.AccountContactRelation.isDeletable()) {
            delete as user deactivateRelationsToDelete;
        }

        if (!newRelationsToInsert.isEmpty() && Schema.SObjectType.AccountContactRelation.isCreateable()) {
            insert as user newRelationsToInsert;
        }

        // Update all records
        if(Schema.sObjectType.Account.isUpdateable()){
            update as user deactivateAccount;
            update as user associatedAccounts;
        }
    }
}