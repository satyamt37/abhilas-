/**
 * @author  ahabit, salesforce.com
 * @date    11/2/18
 * @group   
 *
 * @description
 * Summary:      Functions to handle Online Credit Application Owner Trigger
 * Test Class:   OCAOwnerTriggerHelperTest
 *
 * @changes
 * -----------------------------------------------------------------------------
 * Date         Developer           Description
 * -----------------------------------------------------------------------------
 * 11/2/18      ahabit              Update for switch to Lookup for Co-Owner
 */

public without sharing class OCAOwnerTriggerHelper {


	public static void CheckSignedUsersForSubmit(Map<Id, Online_Credit_Application_Owner__c> newOCAOwner, Map<Id, Online_Credit_Application_Owner__c> oldOCAOwner) {

		//Part 1: Build list of all OCAs where the Owners have signed
		List<ID> ocaIds = new List<ID>();
		//Scroll through new owner records
		for (Online_Credit_Application_Owner__c owner : newOCAOwner.values()) {
			//check for actual change in Owner Signed we don't need if the value hasn't changed
			if (owner.Signed__c && !oldOCAOwner.get(owner.Id).Signed__c)
				ocaIds.add(owner.Online_Credit_Application__c);  //add OCA ID to list of OCAs
		}

		/*
		 * Part 2: Grab list of all Co Owners associated to OCAs where
		 * an owner signed.  The goal here is to build a list of OCAs
		 * and associated Owners to check which owners have signed
		*/
		List<Online_Credit_Application_Owner__c> owners = [
				select Id, Online_Credit_Application__r.Status__c, Online_Credit_Application__c,
						Signed__c
				from Online_Credit_Application_Owner__c
				where Online_Credit_Application__c in :ocaIds
		];
		//Map to store the credit app IDs with associated owners
		Map<Id, List<Online_Credit_Application_Owner__c>> ownerMap = new Map<Id, List<Online_Credit_Application_Owner__c>>();
		//loop through list of owners to build map
		for (Online_Credit_Application_Owner__c o : owners) {
			//check if there is already a list of owners before starting
			List<Online_Credit_Application_Owner__c> ownerList = ownerMap.get(o.Online_Credit_Application__c);
			if (ownerList == null)  //if no list create a new empty list
				ownerList = new List<Online_Credit_Application_Owner__c>();
			ownerList.add(o);  //add the new owner to the list and then store in the map
			ownerMap.put(o.Online_Credit_Application__c, ownerList);
		}

		/*
		 * Part 3: Using the map built in Part 2 scroll through each OCA
		 * and check if all owners have signed.  If they have all signed we add
		 * the OCA to a list to get updated.
		*/
		Map<Id, Online_Credit_Application__c> allOCAsThatChanged =
				new Map<Id, Online_Credit_Application__c>([Select id, status__c,RecordTypeId from Online_Credit_Application__c where Id in :ocaIds FOR UPDATE]);
		List<Online_Credit_Application__c> ocasToUpdate = new List<Online_Credit_Application__c>();
		for (string ocaid : ownerMap.keySet()) {
			List<Online_Credit_Application_Owner__c> ownerList = ownerMap.get(ocaid);
			boolean allSigned = true;
			for (Online_Credit_Application_Owner__c o : ownerList) {
				if (!o.Signed__c)
					allSigned = false; //not all owners have signed
			}
			if (allSigned) {
				Online_Credit_Application__c oca = allOCAsThatChanged.get(ocaid);
				oca.status__c = 'Submitted';
                if(GC_OCA_Utils.isThisOCAOfRetailType(oca.RecordTypeId) || GC_OCA_Utils.isThisOCAOfDualType(oca.RecordTypeId))
                    oca.Retail_Status__c = oca.Status__c;
				ocasToUpdate.add(oca);
			}
		}

		if (ocasToUpdate.size() > 0)
			update ocasToUpdate;

	}

	public static void checkIDVerificationCount(List<Online_Credit_Application_Owner__c> newOnlineCreditApplicationsOwner, 
	Map<Id, Online_Credit_Application_Owner__c> oldOnlineCreditApplicationsOwner){
		system.debug('New Owner: ' + newOnlineCreditApplicationsOwner);
        system.debug('Old Owner: ' + oldOnlineCreditApplicationsOwner);

		if(newOnlineCreditApplicationsOwner.size()>1){
			return; 
		}
		for(Online_Credit_Application_Owner__c owner : newOnlineCreditApplicationsOwner){
            // get the old value from the map
            Online_Credit_Application_Owner__c oldOwner = oldOnlineCreditApplicationsOwner != null ?
			oldOnlineCreditApplicationsOwner.get(owner.Id) : new Online_Credit_Application_Owner__c();
            System.debug('owner.Social_Security_Number__c' +owner.Social_Security_Number__c);
            System.debug('oldOwner.Social_Security_Number__c' +oldOwner.Social_Security_Number__c);
			if(owner.Is_Primary__c == True){
                 if((String.IsNotBlank(owner.ID_Check_Complete__c)) &&
              ((owner.Social_Security_Number__c!= oldOwner.Social_Security_Number__c)
				 ||(owner.Date_of_Birth__c!= oldOwner.Date_of_Birth__c))){
				 	owner.Check_Id_Count__c = owner.Check_Id_Count__c == null ? 0 : owner.Check_Id_Count__c;
				 	owner.Check_Id_Count__c ++;
				 	system.debug('owner.Check_Id_Count__c'+ owner.Check_Id_Count__c);
				  }
			}

		}
	}
    
}