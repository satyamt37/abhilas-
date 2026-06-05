public class SalesToolHandler {
	// This method is to set the values of  
	// Progress and Status for Customer Account, Dealer Account 
	// and TAPP document related fields on the old account
	// when the child record is moved to another account.
	public void reparentSalesTool(Map<Id,Account_Mgmt__c> oldAndNewAcctMap){
		List<Id> acctIdList = new List<Id>();
		List<Account> acctsToUpdate = new List<Account>();
		
		// Add the old accounts to a list, so that we can query using the same list.
		for(Id acctId: oldAndNewAcctMap.keySet()){
			acctIdList.add(acctId);
		}
		
		// Get all the relevant fields to update from Account 
		// for the list of account ids.
		Map<Id,Account> accountMap = new Map<Id,Account> ([select id,Account_Plan_Progress__c,
										Account_Plan_Status__c,Dealer_Plan_Progress__c,
										Dealer_Plan_Status__c,TAPP_Progress__c,TAPP_Status__c 
										from Account where id in :acctIdList ]);
										
		// Get all the record types for the Account_Mgmt__c i.e. the Sales Tool object.
		// This is required to compare the record type of the changed Sales Tool record 
		// with the 3 record types we want.
		Map<Id,RecordType> recTypeMap = new Map<Id,RecordType>([select id,SobjectType,DeveloperName from RecordType where SobjectType='Account_Mgmt__c']);
		
		for(Id acctId: oldAndNewAcctMap.keySet()){
			// Get the record type of the Sales Tool record which has been changed. 
			String recType = (oldAndNewAcctMap.get(acctId)).RecordTypeId;
			Account acctToUpdate = accountMap.get(acctId);
			
			// Update the relevant fields for the corresponding record type
			// and add the account to the account list, so that we can do
			// bulk update. 
			if(recType!=null){
				if(recTypeMap.get(recType).DeveloperName.equals('CFIS_Dealer_Account_Plan')){
					system.debug('SalesToolHandler: in Dealer Account Plan');
					acctToUpdate.Dealer_Plan_Progress__c='Not Started';
					acctToUpdate.Dealer_Plan_Status__c='Not Started';
					acctsToUpdate.add(acctToUpdate);
				}else if(recTypeMap.get(recType).DeveloperName.equals('CFSC_Customer_Account_Plan')){
					system.debug('SalesToolHandler: in Cust Account Plan');
					acctToUpdate.Account_Plan_Progress__c='Not Started';
					acctToUpdate.Account_Plan_Status__c='Not Started';
					acctsToUpdate.add(acctToUpdate);
				}else if(recTypeMap.get(recType).DeveloperName.equals('Dealer_TAPP_Document')){
					system.debug('SalesToolHandler: in TAPP Doc');
					acctToUpdate.TAPP_Progress__c='Not Started';
					acctToUpdate.TAPP_Status__c='Not Started';
					acctsToUpdate.add(acctToUpdate);
				}
			}
		}
		system.debug('SalesToolHandler: the size of the acctsToUpdate list is:'+acctsToUpdate.size());
		update acctsToUpdate;
	}
}