public with sharing class GC_CVA_PartDetailsController{
    @AuraEnabled(cacheable=true)
    public static PartDetails getPartDetails(string id){
        List<sobject> caseRec = AccessControllUtil.AccessCheck(id);
        if (caseRec.size() == 0){
            throw new AuraHandledException('Access denied');
        }
		PartDetails detail = new PartDetails();
		if(verifyCase(id)){
			CaseAssets__c test = [
				SELECT Id, Case__c, Asset__c, Asset__r.Contract_Number__c, Asset__r.Contract_Number__r.Name, Asset__r.Product_Family__c
				FROM CaseAssets__c
				WHERE Case__c = :caseRec[0].Id WITH USER_MODE
			];
			detail.isTransferredCase = test.Asset__r.Contract_Number__c==null || test.Asset__r.Contract_Number__r.Name==null;
			GC_CVA_PartDetailsController.saveUtility su = new GC_CVA_PartDetailsController.saveUtility();
			detail.detail = su.getPartDetails(caseRec[0].Id);
		}
        return detail;
    }

	/* Updates the Dealer_Labor__c field whenever the checkbox is checked/unchecked on the Part Detail page */
	@AuraEnabled
    public static Boolean updateCheckBox(String id, Boolean checked){
        List<sobject> contractId = AccessControllUtil.AccessCheck(id);
        if (contractId.size() == 0){
            throw new AuraHandledException('Access denied');
        }
		try {
			Contract_c__c con = [
				SELECT Id, Dealer_Labor__c FROM Contract_c__c WHERE Id = :contractId[0].Id WITH USER_MODE ]
			;
			con.Dealer_Labor__c = checked;
			update as user con;
			return true;
		} catch(Exception e){
			return false;
		}
    }

	/* Updates the Fulfilled__c field whenever the checkbox is checked/unchecked on the Part Detail page */
	@AuraEnabled
    public static Boolean updateToggle(String id, Boolean checked){
        List<sobject> caseRec = AccessControllUtil.AccessCheck(id);
        if (caseRec.size() == 0){
            throw new AuraHandledException('Access denied');
        }
		try {
			Case caseToggle = [ SELECT Id, Fulfilled__c FROM Case WHERE Id = :caseRec[0].Id WITH USER_MODE ];
			caseToggle.Fulfilled__c = checked;
			update as user caseToggle;
			return true;
		} catch(Exception e){
			return false;
		}
    }


    @AuraEnabled(cacheable = true)
    public static List<PLEntry> getExtensionPickListValues(){
        List<PLEntry> pickListValuesList= new List<PLEntry>();
         Schema.DescribeFieldResult fieldResult = Case.Interval_Extension_Reason__c.getDescribe();
         List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
         for( Schema.PicklistEntry pickListVal : ple){
			PLEntry entry = new PLEntry();
			entry.label = pickListVal.getLabel();
			entry.value = pickListVal.getValue();
			pickListValuesList.add(entry);
         }     
         return pickListValuesList;
     }
 /* Creating case for Address Change request */
    
    @AuraEnabled(cacheable = false) 
    public static String createCaseForAddressChangeRequest(String caseRecord, String id, String dealerId){
        List<sobject> caseRec = AccessControllUtil.AccessCheck(id);
        if (caseRec.size() == 0){
            throw new AuraHandledException('Access denied');
        }
        List<sobject> dealerRec = AccessControllUtil.AccessCheck(dealerId);
        if (dealerRec.size() == 0){
            throw new AuraHandledException('Access denied');
        }
        
		String ADDRESS_CHANGE_CASETYPE = GC_CVA_Utilities.getSetting('Field', 'Case - Type - Address Change', null);
		String ADDRESS_CHANGE_SUBJECT = GC_CVA_Utilities.getSetting('Field', 'Case - Subject - Address Change', null);
        
        Id customerServicesRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.CUSTOMER_SERVICES).getRecordTypeId();
		Case parent = [SELECT Id, AccountId FROM Case WHERE Id =:caseRec[0].Id WITH USER_MODE];

		String country = GC_CVA_Utilities.getUserCountry(UserInfo.getUserId());
		TA_Country__c settings = GC_CA_Utility.getCountrySettings(country);
		String ownerName = settings.GC_CVA_Fulfillment_Queue__c;

		/* create a CVACaseRecord object */
		GC_CVA_Utilities.CVACaseRecord caseDetails = new GC_CVA_Utilities.CVACaseRecord();
		caseDetails.parentId = parent.Id;
		caseDetails.accountId = parent.AccountId;
		caseDetails.owner = ownerName;
		caseDetails.caseType = ADDRESS_CHANGE_CASETYPE;
		caseDetails.description = caseRecord;
		caseDetails.origin = 'Online';
		caseDetails.priority = 'Medium';
		caseDetails.recordTypeId = customerServicesRecordTypeId;
		caseDetails.subject = ADDRESS_CHANGE_SUBJECT;
        caseDetails.status ='Open'; 
        caseDetails.reason= 'New';
        if(dealerId != null){
			caseDetails.dealerId = dealerRec[0].Id;
		}
        
		/* create our case */
		String result = GC_CVA_Utilities.createNewCase(caseDetails);
		return result;
    }
	/* Creating case for Contact Change request */
	@AuraEnabled(cacheable = false) 
    public static String createCaseForAddContact(String caseRecord, String id){
		List<sobject> caseRec = AccessControllUtil.AccessCheck(id);
        if (caseRec.size() == 0){
            throw new AuraHandledException('Access denied');
        }
		String CONTACT_CHANGE_CASETYPE = GC_CVA_Utilities.getSetting('Field', 'Case - Type - Contact Change', null);
		String CONTACT_CHANGE_SUBJECT = GC_CVA_Utilities.getSetting('Field', 'Case - Subject - Contact Change', null);
        
        Id customerServicesRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.CUSTOMER_SERVICES).getRecordTypeId();
		Case parent = [SELECT Id, AccountId, Dealer_Name__c FROM Case WHERE Id =:caseRec[0].Id WITH USER_MODE];


		String country = GC_CVA_Utilities.getUserCountry(UserInfo.getUserId());
		TA_Country__c settings = GC_CA_Utility.getCountrySettings(country);
		String ownerName = settings.GC_CVA_Fulfillment_Queue__c;

		/* create a CVACaseRecord object */
		GC_CVA_Utilities.CVACaseRecord caseDetails = new GC_CVA_Utilities.CVACaseRecord();
		caseDetails.parentId = parent.Id;
		caseDetails.owner = ownerName;
		caseDetails.caseType = CONTACT_CHANGE_CASETYPE;
		caseDetails.description = caseRecord;
		caseDetails.origin = 'Online';
		caseDetails.priority = 'Medium';
		caseDetails.recordTypeId = customerServicesRecordTypeId;
		caseDetails.subject = CONTACT_CHANGE_SUBJECT;
        caseDetails.status ='Open'; 
        caseDetails.reason= 'New';
		caseDetails.accountId = parent.AccountId;
		caseDetails.dealerId = parent.Dealer_Name__c;
		
        system.debug('caseDetails:'+caseDetails);
		/* create our case */
		String result = GC_CVA_Utilities.createNewCase(caseDetails);
        system.debug('result:'+result);
		return result;
    }

    @AuraEnabled(cacheable = false) 
    public static String createCaseForRequestTransfer(String caseDetails, String Id){
        List<sobject> caseRec = AccessControllUtil.AccessCheck(id);
        if (caseRec.size() == 0){
            throw new AuraHandledException('Access denied');
        }
		
		Id customerServicesRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.CUSTOMER_SERVICES).getRecordTypeId();
		String parentId = [SELECT Id FROM Case WHERE Id =:caseRec[0].Id With USER_MODE].Id;

		String country = GC_CVA_Utilities.getUserCountry(UserInfo.getUserId());
		TA_Country__c settings = GC_CA_Utility.getCountrySettings(country);
		String ownerName = settings.GC_CVA_Fulfillment_Queue__c;

		String DEALER_CVA_REQUEST_CASETYPE = GC_CVA_Utilities.getSetting('Field', 'Case - Type - Dealer CVA Request', null);
		String INTERVAL_TRANSFER_REQUEST_SUBTYPE = GC_CVA_Utilities.getSetting('Field', 'Case - SubType - Interval Transfer Request', null);
		String INTERVAL_TRANSFER_REQUEST_SUBJECT = GC_CVA_Utilities.getSetting('Field', 'Case - Subject - CVA Service Interval Transfer Request', null);

		/* create a CVACaseRecord object */
		GC_CVA_Utilities.CVACaseRecord caseRecord = new GC_CVA_Utilities.CVACaseRecord();
		caseRecord.parentId = parentId;
		caseRecord.owner = ownerName;
		caseRecord.caseType = DEALER_CVA_REQUEST_CASETYPE;
		caseRecord.subType = INTERVAL_TRANSFER_REQUEST_SUBTYPE;
		caseRecord.description = caseDetails;
		caseRecord.origin = 'Email';
		caseRecord.priority = 'High';
		caseRecord.recordTypeId = customerServicesRecordTypeId;
		caseRecord.subject = INTERVAL_TRANSFER_REQUEST_SUBJECT;

		/* create our case */

		String result = GC_CVA_Utilities.createNewCase(caseRecord);
		return result;
    }

    @AuraEnabled(cacheable=true)
	public static List<Contact> showAccountsForAccordion(Id caseId){
        List<sobject> caseRec = AccessControllUtil.AccessCheck(caseId);
        if (caseRec.size() == 0){
            throw new AuraHandledException('Access denied');
        }
		Map<String, Contact> mapEmailToContact = new Map<String, Contact>();
		Integer max = 3;
		List<Contact> returnList = new List<Contact>();
		String cvaContactType = GC_CVA_Utilities.getSetting('Field', 'Contact_Type__c', null);
		String cvaContactTypeMAINT = GC_CVA_Utilities.getSetting('Field', 'Contact-Type-Maintenance', null);
		try{
			Id acctId = [SELECT Id, AccountId FROM Case WHERE Id = :caseRec[0].Id WITH USER_MODE LIMIT 1].AccountId;
			if(acctId!=null){
				for(Contact c : [
					SELECT Id, FirstName, LastName, Name, Email, MobilePhone, Phone 
					FROM Contact 
					WHERE AccountId = :acctId AND (Contact_Type__c = :cvaContactType OR Contact_Type__c =: cvaContactTypeMAINT) AND Email!=null 
				    WITH USER_MODE
					ORDER BY Contact_Type__c DESC
				]){
                    if(!mapEmailToContact.containsKey(c.Email)) {
                        mapEmailToContact.put(c.Email, c);
                    }

                    if((c.MobilePhone != null || c.Phone != null) && mapEmailToContact.containsKey(c.Email) 
                    && mapEmailToContact.get(c.Email).Phone == null
                    && mapEmailToContact.get(c.Email).MobilePhone == null) {
                        mapEmailToContact.remove(c.Email);
                        mapEmailToContact.put(c.Email, c);
                    }
				}
                for(String email : mapEmailToContact.keyset()) {
                    if(returnList.size() < max) {
                        returnList.add(mapEmailToContact.get(email));
                    }
                }
			}
		} catch(Exception e){
			System.debug(e.getMessage());
		}
		System.debug('ReturnContact-->'+returnList);
        return returnList;
    }

    @AuraEnabled(cacheable=true)
    public static List<Asset__c> showAssetForAccordion(Id caseId){
        List<sobject> caseRec = AccessControllUtil.AccessCheck(caseId);
        if (caseRec.size() == 0){
            throw new AuraHandledException('Access denied');
        }
		List<Asset__c> returnList = new List<Asset__c>();
		Set<Id> assetIds = new Set<Id>();
		for(CaseAssets__c ca : [
			SELECT Id, Asset__c
			FROM CaseAssets__c
			WHERE Case__c = :caseRec[0].Id
			WITH User_Mode
		]){
			assetIds.add(ca.Asset__c);
		}
		if(!assetIds.isEmpty()){
			returnList = [
				SELECT Id, Model__c, SerialNumber__c, Equipment_Configuration__c, Preventative_Maintenance__c, CVA_Years__c, 
				CVA_Hours__c, Digital_Services__c
				FROM Asset__c WHERE Id IN :assetIds
				WITH USER_MODE
			];
		}
        return returnList;
    }  
    @AuraEnabled
    public static Contract_c__c getContractDetails(String id) {
		try{
        Contract_c__c result = [SELECT Id FROM Contract_c__c WHERE Id = :id WITH USER_MODE LIMIT 1];
        return result;
    }
	 catch(Exception ex){
	throw new GC_CVA_Utilities.GC_CVA_Exception('Please provide a valid contract.');
	}
	}
    /**
	 * Verifies that interval is eligiable for extension, then if it is, updates the CVA_Interval_Expiration_Date__c and Interval_Extension_Reason__c fields
	 * 
	 * @param reason - string representing the value in the picklist Interval_Extension_Reason__c
	 * @param caseId - string representing the Id of the Case to be updated
	 * @param notes - string representing the value for Detailed_Reason_for_Internal_Extension__c
	 * 
	 * @return ExtensionRequestObj - returns the expiration date and  true if the Case was valid for extension and was updated, or false if not
	 * 
	*/
    @AuraEnabled
    public static ExtensionRequestObj requestExtension(String reason, String caseId, String notes){
        List<sobject> caseRec = AccessControllUtil.AccessCheck(caseId);
        if (caseRec.size() == 0){
            throw new AuraHandledException('Access denied');
        }
		ExtensionRequestObj returnObj = new ExtensionRequestObj();
		returnObj.Extended = false;
        try {
            if(caseId != null) {
                Case caseToUpdate = [
					SELECT Id, CVA_Interval_Expiration_Date__c, Detailed_Reason_for_Interval_Extension__c, Interval_Extension_Reason__c 
					FROM Case WHERE Id = :caseRec[0].Id WITH USER_MODE LIMIT 1
				];
                caseToUpdate.CVA_Interval_Expiration_Date__c += 30;
                caseToUpdate.Interval_Extension_Reason__c = reason;
                caseToUpdate.Detailed_Reason_for_Interval_Extension__c = notes;


                if(Date.today().daysBetween(caseToUpdate.CVA_Interval_Expiration_Date__c) < 59) {
                    update as user caseToUpdate;
					returnObj.ExpirationDate = caseToUpdate.CVA_Interval_Expiration_Date__c;
                    returnObj.Extended = true;
                }
                
            }
			return returnObj;
        } catch (Exception e) {
            System.debug(e.getMessage());
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    @AuraEnabled
    public static List<Public_Note__c> saveDealerComment(Id caseId, string comment){
        List<sobject> caseRec = AccessControllUtil.AccessCheck(caseId);
        if (caseRec.size() == 0){
            throw new AuraHandledException('Access denied');
        }
        if(caseId != null && comment!=null){
			try{
				Case c = [SELECT Id, AccountId FROM Case WHERE Id = :caseRec[0].Id WITH USER_MODE];
				String noteType = GC_CVA_Utilities.getSetting('Field', 'Note_Type__c', null);
				Public_Note__c publicNote = new Public_Note__c(
					Case__c = c.Id,
					Account__c = c.AccountId,
					Comments__c = comment,
					Note_Type__c = noteType
				);
				GC_CVA_PartDetailsController.saveUtility su = new GC_CVA_PartDetailsController.saveUtility();
				su.insertPublicNote(publicNote);
            }
            catch(Exception ex){
                system.debug('Exception > '+ex+'\n'+ex.getLineNumber()+' : '+ex.getMessage());
                throw new AuraHandledException(ex.getMessage());
            }
            
        }
        List<Public_Note__c> getAllNotes = getPublicNotes(caseId);
        return getAllNotes;
    }
    @AuraEnabled
    public static List<Public_Note__c> getPublicNotes(Id caseId){
        List<sobject> caseRec = AccessControllUtil.AccessCheck(caseId);
        if (caseRec.size() == 0){
            throw new AuraHandledException('Access denied');
        }
		String noteType = GC_CVA_Utilities.getSetting('Field', 'Note_Type__c', null);
        List<Public_Note__c> publicNotes = [
			SELECT Id, Account__c, Comments__c, Created_Date__c, Created_By_Name__c 
			FROM Public_Note__c WHERE Case__c = :caseRec[0].Id AND Note_Type__c = :noteType 
			WITH USER_MODE
			ORDER BY Created_Date__c DESC];
        return publicNotes;
    }

    @AuraEnabled
    public static string createReimbursementRequest(String reimbursementNo, String machineHours, Boolean hoursUnknown, Boolean isException, String reimbursementAmt, String caseId){
        List<sobject> caseRec = AccessControllUtil.AccessCheck(caseId);
        if (caseRec.size() == 0){
            throw new AuraHandledException('Access denied');
        }
		User curUser = [SELECT Id, CWS_ID__c FROM User WHERE Id = :UserInfo.getUserId() WITH USER_MODE];
		String approver = GC_CVA_Utilities.getSetting('Field', 'Approver CWS ID', 'GC_CVA_PartDetailsController');
        try {
            CaseAssets__c caseAsset = new CaseAssets__c();
			CVA_Reimbursement_Request__c reimbursementRequest = new CVA_Reimbursement_Request__c();
			caseAsset = [
				SELECT Id, Case__r.Id, Case__r.Preventative_Maintenance__r.Cost__c, 
						Asset__r.Contract_Number__r.Name, Asset__r.SerialNumber__c, 
						Case__r.Preventative_Maintenance__r.Interval_Sequence__c, 
						Case__r.Preventative_Maintenance__r.Interval_Name__c, 
						Case__r.CVA_Fulfillment_Target_Hours__c, Case__r.Account.Supplier_Number__c, 
						Case__r.CVA_Reimbursement_Status__c, Case__r.Fulfilled__c
				FROM CaseAssets__c 
				WHERE Case__c = :caseRec[0].Id 
				WITH USER_MODE
				LIMIT 1
			];
			Decimal pmCostFromRecord = caseAsset.Case__r.Preventative_Maintenance__r.Cost__c;
			if(pmCostFromRecord==null){
				pmCostFromRecord = 0;
			}
           
			Case caseRecord = new Case(Id = caseRec[0].Id);
			Decimal adjustmentAmount = decimal.valueof(reimbursementAmt) - pmCostFromRecord;
            if(adjustmentAmount > 5 && isException) {
                caseRecord.CVA_Reimbursement_Status__c = 'Approval Needed';
            } else {
                caseRecord.CVA_Reimbursement_Status__c = 'Submitted';
                reimbursementRequest.Approver_CWS_ID__c = approver;
            }
			String machineHour1 = machineHours != '' ? machineHours : string.valueOf(caseAsset.Case__r.CVA_Fulfillment_Target_Hours__c);
			caseRecord.CVA_Fulfillment_Ending_Hours__c = integer.valueOf(machineHour1);
            reimbursementRequest.Case_ID__c = caseId;
            reimbursementRequest.Contract_Number__c = caseAsset.Asset__r.Contract_Number__r.Name;
            reimbursementRequest.Serial_Number__c = caseAsset.Asset__r.SerialNumber__c;
            reimbursementRequest.Interval_Name__c = caseAsset.Case__r.Preventative_Maintenance__r.Interval_Name__c;
            reimbursementRequest.Interval_Sequence__c = caseAsset.Case__r.Preventative_Maintenance__r.Interval_Sequence__c;
            reimbursementRequest.Published_Cost__c = caseAsset.Case__r.Preventative_Maintenance__r.Cost__c;
            reimbursementRequest.Dealer_Invoice_Number__c = reimbursementNo;
            reimbursementRequest.Adjustment_Amount__c = adjustmentAmount;
            reimbursementRequest.Exception__c = isException;
            reimbursementRequest.Adjustment_Code__c = 'DA';
            reimbursementRequest.Reimbursement_Amount__c = decimal.valueOf(reimbursementAmt);
            String machineHour = machineHours != '' ? machineHours : string.valueOf(caseAsset.Case__r.CVA_Fulfillment_Target_Hours__c);
            reimbursementRequest.Fulfillment_Ending_Hours__c = integer.valueOf(machineHour);
            if(caseRecord != null) {
                UPDATE as user caseRecord;
            }
            INSERT as user reimbursementRequest;
            return 'Success';
        } catch (Exception e) {
            System.debug('Line Number '+e.getLineNumber());
            throw new AuraHandledException(e.getMessage());
        }
    }

	private without sharing class saveUtility{
		private void insertPublicNote(Public_Note__c publicNote){
			if(GC_CVA_Utilities.isCvaUser() || Test.isRunningTest()){
				Database.insert(publicNote, false, Accesslevel.SYSTEM_MODE);
			}
		}
		private CaseAssets__c getPartDetails(String caseId){
            List<sobject> caseRec = AccessControllUtil.AccessCheck(caseId);
            if (caseRec.size() == 0){
                throw new AuraHandledException('Access denied');
            }
			if(GC_CVA_Utilities.isCvaUser() || Test.isRunningTest()){
			return [
				SELECT Id,Case__r.Account.Name, Asset__r.Model__c, Asset__r.Generation__c,Asset__r.Agreement_Type__c,
						Asset__r.Preventative_Maintenance__c,Asset__r.Equipment_Configuration__c, Asset__r.Product_Family__c, 
						Asset__r.SerialNumber__c, Case__r.CVA_Interval_Expiration_Date__c,  Case__r.Fulfilled__c, Case__r.Sub_Type_1__c, 
						Case__r.Account.Account_Ship_To_Address1__c , Case__r.Account.Account_Ship_To_Address2__c, Case__r.Dealer_Code__c,
						Case__r.Account.Account_Ship_To_City__c, Case__r.Account.Account_Ship_To_State_Province__c, Asset__r.Filter_Discount_Code__c,
						Case__r.Account.Account_Ship_To_Zip_Postal_Code__c, Case__r.Dealer_Name__r.Name, Case__r.Account.Customer_Division__c, 
						Asset__r.CVA_Connectivity_Device_Formula__c, Case__r.Preventative_Maintenance__r.Interval_Sequence__c,
						Case__r.Preventative_Maintenance__r.Cost__c, Asset__r.Contract_Number__r.Dealer_Labor__c, Asset__r.Contract_Number__c, 
						Asset__r.PL_Machine_Status_TimeStamp__c, Asset__r.Current_Hours__c,Case__r.CVA_Interval__c, Asset__r.Contract_Number__r.CVA_Special_Pricing__c
				FROM CaseAssets__c WHERE Case__c = :caseRec[0].Id WITH SECURITY_ENFORCED // Using Security Enforced instead of User mode.
			];
			}
			return null;
		}
		private List<CVA_Reimbursement_Request__c> checkDuplicateReimbursementRequest(String caseId){
            List<sobject> caseRec = AccessControllUtil.AccessCheck(caseId);
            if (caseRec.size() == 0){
                throw new AuraHandledException('Access denied');
            }
			return [
				SELECT Id, Case_ID__c
				FROM CVA_Reimbursement_Request__c WHERE Case_ID__c = :caseRec[0].Id WITH USER_MODE
			];
		}
	}

    public inherited sharing class ExtensionRequestObj{
		@AuraEnabled public Date ExpirationDate;
		@AuraEnabled public Boolean Extended;
	}

	public inherited sharing class PLEntry{
		@AuraEnabled public String label;
		@AuraEnabled public String value;
	}

	public inherited sharing class PartDetails{
		@AuraEnabled public CaseAssets__c detail;
		@AuraEnabled public Boolean isTransferredCase;
	}

    @AuraEnabled
    public static Boolean checkduplicateReimburseRequest(string caseId){
        List<sobject> caseRec = AccessControllUtil.AccessCheck(caseId);
        if (caseRec.size() == 0){
            throw new AuraHandledException('Access denied');
        }
		Boolean rButton;
		if(verifyCase(caseRec[0].Id)){
			GC_CVA_PartDetailsController.saveUtility su = new GC_CVA_PartDetailsController.saveUtility();
			List<CVA_Reimbursement_Request__c> csList = su.checkDuplicateReimbursementRequest(caseRec[0].Id);
			rButton = ! csList.isEmpty();
		}
		return rButton;
	}

	private static Boolean verifyCase(String caseId){
        List<sobject> caseRec = AccessControllUtil.AccessCheck(caseId);
        if (caseRec.size() == 0){
            throw new AuraHandledException('Access denied');
        }
		String TYPE = GC_CVA_Utilities.getSetting('Field', 'Type', 'GC_CVA_OpenIntervalsController');
		List<String> SOURCES = GC_CVA_Utilities.getSettingList('Source Database', null, 'GC_CVA_OpenIntervalsController');
		try{
			Case validCase = [
				SELECT Id 
				FROM Case WHERE Id = :caseRec[0].Id
				AND Type = :TYPE
				AND Source_Database__c IN :SOURCES
				WITH USER_MODE 
			];
			return validCase!=null;
		} catch(Exception e){
			return false;
		}
	}
	@AuraEnabled
	public static String getPartsReimbursementLookupLink(String dealerId){
		List<sobject> delaerRec = AccessControllUtil.AccessCheck(dealerId);
        if (delaerRec.size() == 0){
            throw new AuraHandledException('Access denied');
        }
		try {
			List<Dealer_Preference_Profile__c> profiles = [
				SELECT Id, Dealer__c, GC_CVA_Parts_Reimbursement_Lookup_Link__c
				FROM Dealer_Preference_Profile__c
				WHERE Dealer__c = :delaerRec[0].Id WITH USER_MODE
				LIMIT 1 
			];
			if(!profiles.isEmpty() && profiles[0].GC_CVA_Parts_Reimbursement_Lookup_Link__c != null){
				return profiles[0].GC_CVA_Parts_Reimbursement_Lookup_Link__c;
			}
			return null;
		} catch(Exception e){
			return null;
		}
	}
	//autorabittrigger 12/15/22
}