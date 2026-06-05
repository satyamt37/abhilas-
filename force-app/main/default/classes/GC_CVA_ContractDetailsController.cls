public with sharing class GC_CVA_ContractDetailsController {
    @AuraEnabled
    public static Contract_c__c getContractDetails(Id id) {
		Contract_c__c result = new Contract_c__c();
		try {
			result = [
				SELECT Id, Dealer_Name__r.Name, Name, Account__r.Name, Account__r.Account_Site_Email__c, CVA_Status__c,
					Account__r.Phone, Account__r.Account_Ship_To_Address1__c, Account__r.Account_Ship_To_Address2__c, Account__r.Account_Ship_To_City__c, 
					Account__r.Account_Ship_To_State_Province__c, Account__r.Account_Ship_To_Zip_Postal_Code__c, CVA_Effective_Date__c, CVA_Expected_Termination_Date__c, Dealer_Labor__c,
				(SELECT Digital_Services__c, Preventative_Maintenance__c, Current_Hours__c, CVA_Hours__c, CVA_Starting_Hours__c, SerialNumber__c, Model__c, Agreement_Type__c, Location__c, Remaining_Intervals__c FROM Assets2__r)
				FROM Contract_c__c 
				WHERE Id = :String.escapeSingleQuotes(id) 
				WITH USER_MODE LIMIT 1
				];
		} catch(Exception e) {
			//System.debug(e.getMessage());
			throw new AuraHandledException(e.getMessage());
		}
		return result;
    }

    @AuraEnabled
    public static Attachment getTransferForm(string locale) {
        string usersPortalLocale = locale == null ? UserInfo.getLocale() : String.escapeSingleQuotes(locale);
        string fileName = 'Cat CVA Transfer & Assumption Form - en_US.pdf';
		try {
			Attachment TAform = [SELECT a.id, a.Name FROM Attachment a WHERE a.ParentId IN (SELECT id FROM TA_Country__c WHERE Country_Code__c = : GC_Utility.getUsersPortalCountry() AND TA_Locale__c=: String.escapeSingleQuotes(locale)) AND a.Name = :fileName WITH USER_MODE LIMIT 1];
        	return TAform;
		} catch(Exception e) {
			throw new AuraHandledException(e.getMessage());
		}
    }
    
    @AuraEnabled
    public static string getPathPrefix() {
        String sitePrefix = Site.getPathPrefix();
        return sitePrefix;
    }
    @AuraEnabled
    public static string getLocale() {
        return UserInfo.getLocale();
    }
    
    @AuraEnabled
    public static Boolean updateCheckBox(Id id, Boolean checked){
        try {
			Contract_c__c con = [SELECT Id, Dealer_Labor__c FROM Contract_c__c WHERE Id = :String.escapeSingleQuotes(id) WITH USER_MODE];
			con.Dealer_Labor__c = checked;
			GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave();
			ssv.doUpdate(con);
			return true;
        } catch(Exception e){
            return false;
        }
    }
    
    // get the CaseId of an existing cancellation request that hasn't been cancelled
    // or the ContractId if the contract has been terminated
    // returns null if the contract is active and no cancellation requests have already been made
    
    @AuraEnabled(cacheable=true)
    public static Id getCancellationRequest(Id id){
        Id caseId;
        try {
			Contract_c__c con = [
				SELECT Id, Contract_Status_Code__c 
				FROM Contract_c__c 
				WHERE Id = :String.escapeSingleQuotes(id)
				WITH USER_MODE
			];
			if(con!=null && con.Id!=null){
				if(con.Contract_Status_Code__c=='TERMINATED'){
					caseId = con.Id; // the contract is terminated, so just return its id
				} else {
					GC_CVA_ContractDetailsController.saveUtility su = new GC_CVA_ContractDetailsController.saveUtility();
					caseId = su.getCancellationCaseId(con.Id);
				}
			}
        } catch(Exception e){
            // either the contract id is invalid or the user doesn't have permission to access it, so return null
        }
        return caseId;
    }
    
    @AuraEnabled(cacheable = false)
    public static String createCaseForAddressChangeRequest(String caseRecord, Id id){
        String ADDRESS_CHANGE_CASETYPE = GC_CVA_Utilities.getSetting('Field', 'Case - Type - Address Change', null);
        String ADDRESS_CHANGE_SUBJECT = GC_CVA_Utilities.getSetting('Field', 'Case - Subject - Address Change', null);
        
        Id customerServicesRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.CUSTOMER_SERVICES).getRecordTypeId();
        
        String country = GC_CVA_Utilities.getUserCountry(UserInfo.getUserId());
        TA_Country__c settings = GC_CA_Utility.getCountrySettings(country);
        String ownerName = settings.GC_CVA_Fulfillment_Queue__c;
		String result;
		try {
			Contract_c__c con = [SELECT Id, Account__c, Dealer_Name__c FROM Contract_c__c WHERE Id = :String.escapeSingleQuotes(id) WITH USER_MODE];

			/* create a CVACaseRecord object */
			GC_CVA_Utilities.CVACaseRecord caseDetails = new GC_CVA_Utilities.CVACaseRecord();
			caseDetails.owner = ownerName;
			caseDetails.caseType = ADDRESS_CHANGE_CASETYPE;
			caseDetails.description = caseRecord;
			caseDetails.origin = 'Online';
			caseDetails.priority = 'Medium';
			caseDetails.recordTypeId = customerServicesRecordTypeId;
			caseDetails.subject = ADDRESS_CHANGE_SUBJECT;
			caseDetails.status ='Open';
			caseDetails.reason= 'New';
			caseDetails.accountId = con.Account__c;
			if(con.Dealer_Name__c != null){
				caseDetails.dealerId = con.Dealer_Name__c;
			}
			//system.debug('caseDetails:'+caseDetails);
			/* create our case */
			result = GC_CVA_Utilities.createNewCase(caseDetails);
			//system.debug('result:'+result);
		} catch(Exception e) {
			throw new AuraHandledException(e.getMessage());
		}
		return result;
    }

    /* Method for contact case creation */
    @AuraEnabled(cacheable = false)
    public static String createCaseForAddContact(String caseRecord, Id id){
        String CONTACT_CHANGE_CASETYPE = GC_CVA_Utilities.getSetting('Field', 'Case - Type - Contact Change', null);
        String CONTACT_CHANGE_SUBJECT = GC_CVA_Utilities.getSetting('Field', 'Case - Subject - Contact Change', null);
        
        Id customerServicesRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.CUSTOMER_SERVICES).getRecordTypeId();
        
        String country = GC_CVA_Utilities.getUserCountry(UserInfo.getUserId());
        TA_Country__c settings = GC_CA_Utility.getCountrySettings(country);
        String ownerName = settings.GC_CVA_Fulfillment_Queue__c;
        String result;
        try {
			Contract_c__c con = [SELECT Id, Account__c, Dealer_Name__c FROM Contract_c__c WHERE Id = :String.escapeSingleQuotes(id) WITH USER_MODE];
        
        
			/* create a CVACaseRecord object */
			GC_CVA_Utilities.CVACaseRecord caseDetails = new GC_CVA_Utilities.CVACaseRecord();
			caseDetails.owner = ownerName;
			caseDetails.caseType = CONTACT_CHANGE_CASETYPE;
			caseDetails.description = caseRecord;
			caseDetails.origin = 'Online';
			caseDetails.priority = 'Medium';
			caseDetails.recordTypeId = customerServicesRecordTypeId;
			caseDetails.subject = CONTACT_CHANGE_SUBJECT;
			caseDetails.status ='Open';
			caseDetails.reason= 'New';
			caseDetails.accountId = con.Account__c;
			caseDetails.dealerId = con.Dealer_Name__c;
			
			//system.debug('caseDetails:'+caseDetails);
			/* create our case */
			result = GC_CVA_Utilities.createNewCase(caseDetails);
			//system.debug('result:'+result);
		} catch(Exception e) {
			throw new AuraHandledException(e.getMessage());
		}
        return result;
    }
    
    @AuraEnabled
    public static string updatePreventativeMaintanance(Id id){
        GC_CVA_ContractDetailsController.saveUtility su = new GC_CVA_ContractDetailsController.saveUtility();
		String result = 'Success';
		try {
			List<SObject> caseAccCheck = AccessControllUtil.AccessCheck(id);
			if(caseAccCheck.size() == 0) {
				result = 'Access denied';
				return result;
			}
			Id contractId = su.getContractIdFromCaseId(caseAccCheck[0].Id);
			List<SObject> contractAccCheck = AccessControllUtil.AccessCheck(contractId);	// verify that we can view this contract
			if(contractAccCheck.size() == 0) {
				result = 'Access denied';
				return result;
			}
			Case pmCase = su.getCaseForPmUpdate(caseAccCheck[0].Id, contractAccCheck[0].Id);
			if(pmCase!=null){
				pmCase.Status = GC_CVA_Utilities.getSetting('Field', 'Case Status - Open', null);
				pmCase.CVA_Interval__c = null;
				pmCase.CVA_Interval_Expiration_Date__c = System.Today().AddDays(90);
				pmCase.CVA_Dealer_Code__c = pmCase.Dealer_Code__c;
				//US 22617 starts
				pmCase.Customer_Request_Close_Date__c = null;
				// US 22617 ends
				su.upsertServiceIntervalCases(new List<Case>{pmCase});
			}
		} catch(Exception e) {
			throw new AuraHandledException(e.getMessage());
		}
        return result;
    }
    
    @AuraEnabled (cacheable=true)
    public static List<PMData> getPreventativeMaintenances(Id id){
        List<PMData> returnData = new List<PMData>();
		String contractDealerCode;
		GC_CVA_ContractDetailsController.saveUtility su = new GC_CVA_ContractDetailsController.saveUtility();
        
        try {
			List<SObject> accCheck = AccessControllUtil.AccessCheck(id);
			if(accCheck.size() > 0) {
				contractDealerCode = su.getCvaDealerCode(accCheck[0].Id);
				Map<Id, Preventative_Maintenance__c> pmMap = new Map<Id, Preventative_Maintenance__c>([
					SELECT Id, Asset__c, Asset__r.Account__r.Name, Interval_Name__c, Reimbursement_Date__c, 
						AP_Invoice_Number__c, Interval_Sequence__c, Dealer_Invoice_Amount__c, Asset__r.CVA_Years__c, 
						Dealer_Invoice_Number__c, Completed__c, Asset__r.Agreement_Type__c , Asset__r.CVA_Hours__c, 
						Asset__r.Preventative_Maintenance__c, Asset__r.Contract_Number__c, Asset__r.SerialNumber__c, 
						Asset__r.Equipment_Configuration__c, Asset__r.Generation__c, Asset__r.Current_Hours__c
					FROM Preventative_Maintenance__c
					WHERE ((Asset__r.Contract_Number__c = :accCheck[0].Id) AND (NOT(Interval_Name__c LIKE '%Inspection%')))  
					WITH USER_MODE ORDER BY Interval_Sequence__c ASC
				]);
				Map<Id, Case> caseMap = new Map<Id, Case>();
				Map<String, List<Case>> transferredCases = new Map<String, List<Case>>();
				for(Case c : [
					SELECT Id, Status, CVA_Interval__c, CVA_Reimbursement_Status__c, Preventative_Maintenance__c, Sub_Type_1__c
					FROM Case
					WHERE Preventative_Maintenance__c IN :pmMap.keySet()
					WITH USER_MODE
				]){
					caseMap.put(c.Preventative_Maintenance__c, c);
				}
				for(Id pmId : pmMap.keySet()){
					if(caseMap.get(pmId)==null){
						transferredCases.put(pmId, null);
					}
				}
				if(!transferredCases.isEmpty()){
					transferredCases = su.getTransferredCases(accCheck[0].Id, transferredCases.keySet());
				}
				List<Id> caseIds = new List<Id>();
				for(Id pmId : pmMap.keySet()){
					Case pmCase = caseMap.get(pmId);
					Boolean isTransferredCase = false;
					if(pmCase==null){
						List<Case> pmCases = transferredCases.get(pmId);
						if(pmCases!=null && !pmCases.isEmpty()){
							pmCase = pmCases[0];
						} else {
							pmCase = getPmCaseFromUnassigned(pmMap.get(pmId), transferredCases.get('UNASSIGNED'));
						}
						isTransferredCase = pmCase!=null;
					}
					if(pmCase!=null){
						caseIds.add(pmCase.Id);
					}
					returnData.add(new PMData(pmMap.get(pmId), pmCase, isTransferredCase));
				}
				Map<Id, String> cvaDealerCodeMap = su.getCvaDealerCodes(caseIds);
				Map<String, Set<String>> dealerCodeMap = GC_CVA_DealerCodeGroupController.getDealerCodeMap();
				List<Case> casesToUpdate = new List<Case>();
				for(PMData data : returnData){
					if(data.caseRecord!=null && data.caseRecord.Id!=null){
						String pmCaseDealerCode = cvaDealerCodeMap.get(data.caseRecord.Id);
						if(pmCaseDealerCode==contractDealerCode){
							data.isTransferredCase = false; // same dealer code
						} else {
							Set<String> codes = dealerCodeMap.get(contractDealerCode);
							if(codes==null || !codes.contains(pmCaseDealerCode)){
								data.isTransferredCase = true;
							} else {
								data.isTransferredCase = false; // same dealer group
							}
						}
					}
				}
			}
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
        return returnData;
    }
    
    @AuraEnabled
    public static string createServiceCase (Id id,List<Id> pmIdSet){
        //System.debug('pmIdSet=' + pmIdSet);
        String result;
        Boolean isProductBuilderActive = GC_CVA_Utilities.isFeatureActive('ProductBuilderActive');
        if(pmIdSet!=null && pmIdSet.isEmpty()){
            Boolean isCheckboxActive = GC_CVA_Utilities.isFeatureActive('Upfront_Fulfillment_Checkboxes');
            if(!isCheckboxActive){
                pmIdSet = null;
            }
        }
        try {
            Contract_c__c contractDetails = [
				SELECT Id, Dealer_Name__c, Account__c FROM Contract_c__c WHERE Id = :String.escapeSingleQuotes(id) WITH USER_MODE
			];
            List<Case> casesToReopen = new List<Case>();
            List<Preventative_Maintenance__c> pmsToSchedule = new List<Preventative_Maintenance__c>();
            List<PMData> records = getPreventativeMaintenances(contractDetails.Id);
            for(PMData record : records){
                if(!record.isTransferredCase){
                    if(record.caseRecord!=null){
                        if(Test.isRunningTest() && GC_CVA_ContractDetailsControllerTest.testCaseMap.containsKey(record.caseRecord.Id)){
                            record.caseRecord = GC_CVA_ContractDetailsControllerTest.testCaseMap.get(record.caseRecord.Id);
                        }
                        if((pmIdSet==null || pmIdSet.contains(record.caseRecord.Id)) && record.caseRecord.Status=='Cancelled' && record.caseRecord.CVA_Interval__c == 'Unfulfilled'){
                            casesToReopen.add(record.caseRecord);
                        }
                    } else if(record.pmRecord!=null && (pmIdSet==null || pmIdSet.contains(record.pmRecord.Id)) && !record.pmRecord.Interval_Name__c.containsIgnoreCase('Inspection')) {
                        if(record.pmRecord.Completed__c!='YES' && record.pmRecord.Reimbursement_Date__c==null && record.pmRecord.AP_Invoice_Number__c==null){
                            pmsToSchedule.add(record.pmRecord);
                        }
                    }
                }
            }
            if(!casesToReopen.isEmpty() || !pmsToSchedule.isEmpty()){
                try{
                    List<Case> casesToUpsert = new List<Case>();
                    List<CaseAssets__c> caseAssetsToAdd = new List<CaseAssets__c>();
                    List<CaseContract__c> caseContractsToAdd = new List<CaseContract__c>();
                    Map<Id, Preventative_Maintenance__c> pmRecordsToUpdate = new Map<Id, Preventative_Maintenance__c>();
                    Map<Id, Id> pmToAssetMap = new Map<Id, Id>();
                    Date newExpirationDate = Date.today().addDays(90);
                    String STATUS = GC_CVA_Utilities.getSetting('Field', 'Status', 'GC_CVA_OpenIntervalsController');
                    GC_CVA_ContractDetailsController.saveUtility su = new GC_CVA_ContractDetailsController.saveUtility();
                    if(!casesToReopen.isEmpty()){
                        List<Id> caseIds = new List<Id>();
                        for(Case c : casesToReopen){
                            caseIds.add(c.Id);
                        }
                        Map<Id, String> cvaDealerCodeMap = su.getCvaDealerCodes(caseIds);
                        for(Case c: casesToReopen){
                            casesToUpsert.add(
                                new Case(
                                Id = c.Id,
                            Status = STATUS,
                            CVA_Interval__c = null,
                            CVA_Interval_Expiration_Date__c = newExpirationDate,
                            CVA_Dealer_Code__c = cvaDealerCodeMap.get(c.Id)
                                )
                                );
                        }
                    }
                    if(!pmsToSchedule.isEmpty()){
                        Id customerServicesRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.CUSTOMER_SERVICES).getRecordTypeId();
                        String TYPE = GC_CVA_Utilities.getSetting('Field', 'Type', 'GC_CVA_OpenIntervalsController');
                        String UPFRONT = GC_CVA_Utilities.getSetting('Field', 'Case - CVA Interval - Upfront', null);
                        String country = GC_CVA_Utilities.getUserCountry(UserInfo.getUserId());
                        TA_Country__c settings = GC_CA_Utility.getCountrySettings(country);
                        String ownerName = settings.GC_CVA_Fulfillment_Queue__c;
                        String queueId = GC_CVA_Utilities.findCaseQueue(ownerName.replace('-', '_'));
                        for(Preventative_Maintenance__c pm : pmsToSchedule){
                            Id pmId = pm.Id;
                            String PMIntervalName  = pm.Interval_Name__c;
                            Double intervalSequence  = pm.Interval_Sequence__c;
                            Integer intervalSequenceInteger= intervalSequence.intValue();
                            String assetSerialNumber = pm.Asset__r.SerialNumber__c;
                            String assetDataId = pm.Asset__c;
                            String equiConfig = pm.Asset__r.Equipment_Configuration__c;
                            String assetPM = pm.Asset__r.Preventative_Maintenance__c;
                            String generation = pm.Asset__r.Generation__c;
                            String agreementType = pm.Asset__r.Agreement_Type__c;
                            String subType;
                            String subType_1;
                            if(agreementType.contains('New')){
                                subType = 'New';
                                //subType_1 = String.valueOf(intervalSequence);
                                subType_1 = String.valueOf(intervalSequenceInteger);
                            } else if (agreementType.contains('Used')){
                                subType = 'Used';
                                if(isProductBuilderActive){
                                    subType_1 = String.valueOf(intervalSequenceInteger);
                                } else {
                                    subType_1 = PMIntervalName.substringAfter('Used').trim(); // 'Used PM 2' becomes 'PM 2'
                                    subType_1 = subType_1.replaceAll('[^a-zA-Z0-9]','').toUpperCase(); // 'PM 2' becomes 'PM2'
                                    if(subType_1=='PM2'){
                                        Integer pmHours = pm.Asset__r.CVA_Hours__c.intValue();
                                        Integer cvaMonths;
                                        try{
                                            cvaMonths = Integer.valueOf(pm.Asset__r.CVA_Years__c);
                                        } catch(Exception e){
                                            throw new AuraHandledException(e.getMessage()); // not numeric
                                        }
                                        if((pmHours==1000 && cvaMonths==24) || Math.mod(intervalSequenceInteger,1500)==0){
                                            subType_1 = 'PM2+PM1500';
                                        }
                                    }
                                }
                            }
                            Case caseData = new Case ();
                            caseData.recordTypeId = customerServicesRecordTypeId;
                            caseData.OwnerId = queueId;
                            caseData.AccountId = contractDetails.Account__c;
                            caseData.Dealer_Name__c = contractDetails.Dealer_Name__c;
                            caseData.Type = TYPE;
                            caseData.CVA_Interval__c = UPFRONT;
                            caseData.Origin = 'Online';
                            caseData.Sub_Type_1__c = subType_1;
                            caseData.Sub_Type__c = subType;
                            caseData.CVA_Fulfillment_Starting_Hours__c = 0;
                            caseData.Description = (caseData.Sub_Type_1__c +' / '+assetPM+' / '+equiConfig+' / '+generation);
                            caseData.Subject = assetSerialNumber;
                            caseData.CVA_Fulfillment_Target_Hours__c = intervalSequenceInteger;
                            caseData.Preventative_Maintenance__c = pmId;
                            caseData.Country__c = country;
                            caseData.Status = STATUS;
                            casesToUpsert.add(caseData);
                            pmToAssetMap.put(pMId, assetDataId);
                            pmRecordsToUpdate.put(pmId, pm);
                        }
                    }
                    if(!casesToUpsert.isEmpty()){
                        if(Test.isRunningTest()){
                            GC_CVA_ContractDetailsControllerTest.casesToUpdate = casesToUpsert;
                        }
                        Set<Id> caseIds = new Set<Id>();
                        List<Database.UpsertResult> srList = su.upsertServiceIntervalCases(casesToUpsert);
                        Integer caseCtr = 0;
                        for(Database.UpsertResult sr : srList){
                            if(sr.isSuccess() && sr.isCreated()){
                                Id caseId = sr.getId();
                                Case caseRecord = casesToUpsert[caseCtr];
                                Id pmId = caseRecord.Preventative_Maintenance__c;
                                Id assetId = pmToAssetMap.get(pmId);
                                Preventative_Maintenance__c pmRecord = pmRecordsToUpdate.get(pmId);
                                if(pmRecord!=null){
                                    pmRecord.Fulfillment_Starting_Hours__c = caseRecord.CVA_Fulfillment_Starting_Hours__c;
                                    pmRecord.CVA_Fulfillment_Target_Hours__c = caseRecord.CVA_Fulfillment_Target_Hours__c;
                                    pmRecordsToUpdate.put(pmRecord.Id, pmRecord);
                                    if(assetId!=null){
                                        CaseAssets__c caseAsset = new CaseAssets__c();
                                        caseAsset.Case__c = caseId;
                                        caseAsset.Asset__c = assetId;
                                        caseAssetsToAdd.add(caseAsset);
                                    }
                                    CaseContract__c caseContract = new CaseContract__c();
                                    caseContract.Case__c = caseId;
                                    caseContract.Contract__c = contractDetails.Id;
                                    caseContractsToAdd.add(caseContract);
                                }
                            }
                            caseCtr+=1;
                        }
                        if(!caseContractsToAdd.isEmpty()){
                            if(Test.isRunningTest()){
                                GC_CVA_ContractDetailsControllerTest.testCaseContractsToAdd = caseContractsToAdd;
                            } else {
                                GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave();
                                ssv.doInsert(caseContractsToAdd);
                            }
                        }
                        if(!caseAssetsToAdd.isEmpty()){
                            su.insertCaseAssets(caseAssetsToAdd);
                        }
                        su.updatePmRecords(pmRecordsToUpdate.values());
                    }
                    //BFX 26006 CHANGE STARTS
                    Map<Id, Case> recordsMap = new Map<Id, Case>();
                    recordsMap.putAll(casesToUpsert);
                    Set<Id> caseIds = recordsMap.keySet();
                    updateCaseFPD(caseIds);
                    //BFX 26006 CHANGE ENDS
                    result = 'Success';
                } catch (Exception e) {
                    //System.debug('Get Message '+e.getMessage());
                    //System.debug(e.getLineNumber());
					throw new AuraHandledException(e.getMessage());
                }
            } else {
                result = 'Success'; // no action taken
            }
        } catch(Exception e){
            //System.debug('Get Message ' +e.getMessage());
            //System.debug(e.getLineNumber());
			throw new AuraHandledException(e.getMessage());
        }
        return result;
    }

    //BFX 26006 CHANGE STARTS
    @future
    private static void updateCaseFPD(Set<Id> casesToUpsert) {
        list<case> lstCseUpdate = new list<case>();
        for(case cse: [SELECT Id, Preventative_Maintenance__c, Preventative_Maintenance__r.Asset__c, Preventative_Maintenance__r.Asset__r.Contract_Number__c FROM case WHERE Id IN :casesToUpsert WITH USER_MODE]){
            case cs = new case();
            cs.Id = cse.Id;
            cs.FPD_Department__c = 'Cash Applications';
            cs.FPD_Division__c = 'CFAS';
            cs.FPD_Office__c = 'CVA - Americas';
            lstCseUpdate.add(cs);
        }
        if(!lstCseUpdate.isEmpty()){
            // BFX 42732 - For FPD-Dealer-Partner Profile Fields were not being updated due to the AccessLevel.USER_MODE being used. Changed to AccessLevel.SYSTEM_MODE
            Database.SaveResult[] SR = Database.update(lstCseUpdate,false, AccessLevel.SYSTEM_MODE);
        }
    }
    //BFX 26006 CHANGE ENDS

    @AuraEnabled
    public static String createRequestToCancel(Id contractId, String reason, String notes){
        try {
			List<SObject> accCheck = AccessControllUtil.AccessCheck(contractId);
			if(accCheck.size() > 0) {
				Id existingRequestId = getCancellationRequest(contractId);
				if(Test.isRunningTest()){
					GC_CVA_ContractDetailsControllerTest.existingRequestId = existingRequestId;
				}
				if(existingRequestId==null){ // only create a cancellation request if one doesn't already exist
					GC_CVA_RequestCancellationHandler obj = new GC_CVA_RequestCancellationHandler(
					new List<GC_CVA_RequestCancellationHandler.CvaCancellationDetail>{
						new GC_CVA_RequestCancellationHandler.CvaCancellationDetail(accCheck[0].Id, reason, notes)
					}
					);
					return 'success';
				} else {
					return 'exists';
				}
			} else {
				throw new AuraHandledException('Access denied to Contract ' + String.escapeSingleQuotes(contractId));
			}
        } catch (Exception e){
            //System.debug('Error ===> '+e.getMessage());
            //System.debug('getLineNumber ===> '+e.getLineNumber());
            throw new AuraHandledException(e.getMessage());
        }
    }
    //Added By Dipeeka for US: 22359
    @AuraEnabled(cacheable=true)
    public static List<Contact> showAccountsForAccordion(Id contractId){
        Map<String, Contact> mapEmailToContact = new Map<String, Contact>();
        Integer max = 3;
        List<Contact> returnList = new List<Contact>();
        String cvaContactType = GC_CVA_Utilities.getSetting('Field', 'Contact_Type__c', null);
        try{
            Id acctId = [SELECT Id, Account__c FROM Contract_c__c WHERE Id = :String.escapeSingleQuotes(contractId) WITH USER_MODE LIMIT 1].Account__c;
            if(acctId!=null){
                for(Contact c : [
					SELECT Id, FirstName, LastName, Name, Email, MobilePhone, Phone
					FROM Contact 
					WHERE AccountId = :acctId AND Contact_Type__c = :cvaContactType AND Email!=null 
					WITH USER_MODE
					ORDER BY Email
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
            //System.debug(e.getMessage());
			throw new AuraHandledException(e.getMessage());
        }
        return returnList;
    }
    
    // allows dealers to add CaseAssets__c records and update
    // Preventative_Maintenance__c records without giving them Edit access to
    // their parent Asset__c records
    
    private static List<SObject> sanitizeRecords(List<SObject> records){
        List<SObject> validList = new List<SObject>();
        Map<Id, Boolean> assetIdMap = new Map<Id, Boolean>();
        Map<Id, Boolean> caseIdMap = new Map<Id, Boolean>();
        if(!records.isEmpty()){
            SObject record = records[0];
            Schema.SObjectType sType = record.getSObjectType();
            for(sObject rec : records){
                if(rec.getSObjectType()==sType){
                    if(sType==CaseAssets__c.getSObjectType()){
                        assetIdMap.put((Id) rec.get('Asset__c'), false);
                        caseIdMap.put((Id) rec.get('Case__c'), false);
                    } else if(sType==Preventative_Maintenance__c.getSObjectType()){
                        assetIdMap.put((Id) rec.get('Asset__c'), false);
                    }
                }
            }
            if(!assetIdMap.isEmpty()){
                for(Asset__c asset : [
					SELECT Id FROM Asset__c WHERE Id IN :assetIdMap.keySet() WITH USER_MODE
				]){
                    assetIdMap.put(asset.Id, true);
                }
            }
            if(!caseIdMap.isEmpty()){
                for(SObject obj : [
					SELECT Id FROM Case WHERE Id IN :caseIdMap.keySet() WITH USER_MODE
				]){
                    caseIdMap.put(obj.Id, true);
                }
            }
            for(sObject rec : records){
                if(rec.getSObjectType()==sType){
                    if(sType==CaseAssets__c.getSObjectType()){
                        if(assetIdMap.get((Id) rec.get('Asset__c'))==true && caseIdMap.get((Id) rec.get('Case__c'))==true){
                            validList.add(rec);
                        }
                    } else if(sType==Preventative_Maintenance__c.getSObjectType()){
                        if(assetIdMap.get((Id) rec.get('Asset__c'))==true){
                            validList.add(rec);
                        }
                    }
                }
            }
        }
        return validList;
    }
    
    private without sharing class saveUtility{
        private Boolean isCvaUser = (Test.isRunningTest()) ? true : GC_CVA_Utilities.isCvaUser();
        private List<Database.UpsertResult> upsertServiceIntervalCases(List<Case> casesToUpsert){
            List<Database.UpsertResult> results = new List<Database.UpsertResult>();
            if(isCvaUser && !casesToUpsert.isEmpty()){
                // running in system mode to allow write on fields we don't want to set via FLS in our permission set
                GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(System.AccessLevel.SYSTEM_MODE);
                results = ssv.doUpsert(casesToUpsert);
            }
            return results;
        }

        private void insertCaseAssets(List<CaseAssets__c> caseAssets){
            if(isCvaUser){
                try{
                    caseAssets = GC_CVA_ContractDetailsController.sanitizeRecords(caseAssets);
                    if(Test.isRunningTest()){
                        GC_CVA_ContractDetailsControllerTest.testCaseAssetsToAdd = caseAssets;
                    } else {
                        // running in system mode to allow write on fields we don't want to set via FLS in our permission set
                        GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(System.AccessLevel.SYSTEM_MODE);
                        ssv.doInsert(caseAssets);
                    }
                } catch(Exception e){
                    throw new AuraHandledException(e.getMessage());
                }
            }
        }

        private void updatePmRecords(List<Preventative_Maintenance__c> pmRecords){
            if(isCvaUser){
                try{
                    if(Test.isRunningTest()){
                        GC_CVA_ContractDetailsControllerTest.testPmRecordsToUpdate = pmRecords;
                    } else {
                        pmRecords = GC_CVA_ContractDetailsController.sanitizeRecords(pmRecords);
                        // running in system mode to allow write on fields we don't want to set via FLS in our permission set
                        GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(System.AccessLevel.SYSTEM_MODE);
                        ssv.doUpdate(pmRecords);
                    }
                } catch(Exception e){
                    throw new AuraHandledException(e.getMessage());
                }
            }
        }

        private Id getContractIdFromCaseId(Id id){
            Id contractId;
            try{
                contractId = [SELECT Id, Contract__c FROM CaseContract__c WHERE Case__c = :id WITH USER_MODE].Contract__c;
            } catch(Exception e){
                contractId = [SELECT Id, Preventative_Maintenance__r.Asset__r.Contract_Number__c FROM Case WHERE Id = :id WITH USER_MODE].Preventative_Maintenance__r.Asset__r.Contract_Number__c;
            }
            return contractId;
        }

        private Id getCancellationCaseId(Id id){
            Id caseId;
            if(isCvaUser || Test.isRunningTest()){
                String REFUND_CANCELLATION_TYPE = GC_CVA_Utilities.getSetting('Field', 'Case - Type - Customer Support Agreement Cancellation', null);
                Id portfolioManagementRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.PORTFOLIO_MANAGEMENT).getRecordTypeId();
                try{
                    CaseContract__c c = [
						SELECT Id, Case__c 
						FROM CaseContract__c
						WHERE Contract__c = :id
						AND Case__r.RecordTypeId = :portfolioManagementRecordTypeId
						AND Case__r.Type = :REFUND_CANCELLATION_TYPE
						AND Case__r.Status != 'Cancelled'
						WITH USER_MODE
						LIMIT 1
					];
                    caseId = c.Case__c;
                } catch(Exception e){
                    // no records found so return null
                }
            }
            return caseId;
        }

        private Map<String, List<Case>> getTransferredCases(Id contractId, Set<String> pmIds){
            Id customerServicesRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.CUSTOMER_SERVICES).getRecordTypeId();
            String TYPE = GC_CVA_Utilities.getSetting('Field', 'Type', 'GC_CVA_OpenIntervalsController');
            Map<String, List<Case>> transferredCases = new Map<String, List<Case>>();
			List<SObject> accCheck = AccessControllUtil.AccessCheck(contractId);
            if(!pmIds.isEmpty() && (isCvaUser || Test.isRunningTest()) && accCheck.size() > 0){
                for(Case c : [
					SELECT Id, Status, Subject, CVA_Interval__c, CVA_Reimbursement_Status__c, Preventative_Maintenance__c, 
					Sub_Type__c, Sub_Type_1__c
					FROM Case
					WHERE RecordTypeId = :customerServicesRecordTypeId AND Type = :TYPE 
					AND Id IN (SELECT Case__c FROM CaseContract__c WHERE Contract__c = :accCheck[0].Id)
					AND (Preventative_Maintenance__c IN :pmIds OR Preventative_Maintenance__c = null)
				]){
                    String pmId = c.Preventative_Maintenance__c;
                    if(c.Preventative_Maintenance__c==null){
                        pmId = 'UNASSIGNED';
                    }
                    List<Case> cases = transferredCases.get(pmId);
                    if(cases==null){
                        cases = new List<Case>();
                    }
                    cases.add(c);
                    transferredCases.put(pmId, cases);
                }
            }
            return transferredCases;
        }
        
        private String getCvaDealerCode(Id recId){
            return this.getCvaDealerCodes(new List<Id>{recId}).get(recId);
        }
        
        private Map<Id, String> getCvaDealerCodes(List<Id> recIds){
            Map<Id, String> dealerCodeMap = new Map<Id, String>();
            try{
                Map<String, Set<Id>> queryMap = new Map<String, Set<Id>>();
                for(Id recId : recIds){
                    Schema.SObjectType sobjectType = recId.getSObjectType();
                    String sobjectName = sobjectType.getDescribe().getName();
                    Set<Id> ids = queryMap.get(sobjectName);
                    if(ids==null){
                        ids = new Set<Id>();
                    }
                    ids.add(recId);
                    queryMap.put(sobjectName, ids);
                }
                for(String sobjectName : queryMap.keySet()){
                    Set<Id> recs = queryMap.get(sobjectName);
                    List<sObject> records;
                    if(sobjectName=='Case'){
                        records = [SELECT Id, Dealer_Code__c FROM Case WHERE Id IN :recs WITH USER_MODE];
                    } else if(sobjectName=='Contract_c__c'){
                        records = [SELECT Id, Dealer_Code__c FROM Contract_c__c WHERE Id IN :recs WITH USER_MODE];
                    }
                    if(records!=null && !records.isEmpty()){
                        for(sObject obj : records){
                            dealerCodeMap.put(obj.Id, (String) obj.get('Dealer_Code__c'));
                        }
                    }
                }
            } catch(Exception e){
                // fail if recId is bogus
            }
            //System.debug('dealerCodeMap=>' + dealerCodeMap);
            return dealerCodeMap;
        }

        private Case getCaseForPmUpdate(Id caseId, Id contractId){
            Case caseToReturn = [
				SELECT Id, Status, CVA_Interval__c, CVA_Case_Status__c, CVA_Interval_Expiration_Date__c, Dealer_Code__c 
				FROM Case WHERE Id = :caseId WITH USER_MODE
			];
            Contract_c__c parentContract = [
				SELECT Id, Dealer_Code__c
				FROM Contract_c__c WHERE Id = :contractId WITH USER_MODE
			];
            if(caseToReturn.Dealer_Code__c!=parentContract.Dealer_Code__c){
                Map<String, Set<String>> dealerCodeMap = GC_CVA_DealerCodeGroupController.getDealerCodeMap();
                Set<String> codes = dealerCodeMap.get(parentContract.Dealer_Code__c);
                if(codes==null || !codes.contains(caseToReturn.Dealer_Code__c)){
                    return null;
                }
            }
            return caseToReturn;
        }
    }
    
    @AuraEnabled (cacheable=true)
    public static List<String> getUSStateValues(){
        List<String> states = new List<String>();
		try {
			Schema.SObjectType s = Schema.getGlobalDescribe().get('Opportunity') ;
			Schema.DescribeSObjectResult r = s.getDescribe() ;
			Map<String,Schema.SObjectField> fields = r.fields.getMap() ;
			Schema.DescribeFieldResult fieldResult = fields.get('GC_CVA_US_States__c').getDescribe();
			List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
			for( Schema.PicklistEntry pickListVal : ple){
				states.add(pickListVal.getLabel());
			}
		} catch(Exception e) {
			throw new AuraHandledException(e.getMessage());
		}
        
        return states;
    }
    
    @TestVisible
    private static Case getPmCaseFromUnassigned(Preventative_Maintenance__c pm, List<Case> cases){
        Case returnValue;
        Boolean isProductBuilderActive = GC_CVA_Utilities.isFeatureActive('ProductBuilderActive');
        if(cases==null||cases.isEmpty()){
            return returnValue;
        }
        String serialNumber = pm.Asset__r.SerialNumber__c;
        String agreementType = pm.Asset__r.Agreement_Type__c;
        String PMIntervalName  = pm.Interval_Name__c;
        String intervalSequence  = String.valueOf(pm.Interval_Sequence__c);
        String subType;
        String subType_1;
        String oldSubType_1;
        if(agreementType.contains('New')){
            subType = 'New';
            subType_1 = intervalSequence;
        } else if (agreementType.contains('Used')){
            subType = 'Used';
            if(isProductBuilderActive){
                subType_1 = intervalSequence;
                oldSubType_1 = PMIntervalName.substringAfter('Used').trim();
            } else {
                subType_1 = PMIntervalName.substringAfter('Used').trim();
            }
        }
        for(Case c : cases){
            if(c.Subject==serialNumber && c.Sub_Type__c == subType && c.Sub_Type_1__c == subType_1){
                returnValue = c;
                break;
            }
        }
        if(returnValue == null && subType == 'Used' && isProductBuilderActive){
            for(Case c : cases){
                if(c.Subject==serialNumber && c.Sub_Type__c == subType && c.Sub_Type_1__c == oldSubType_1){
                    returnValue = c;
                    break;
                }
            }
        }
        return returnValue;
    }
    
    public inherited sharing class PMData {
        @AuraEnabled public Preventative_Maintenance__c pmRecord;
        @AuraEnabled public Case caseRecord;
        @AuraEnabled public Boolean isTransferredCase;
        
        public pmData(Preventative_Maintenance__c pmRecord, Case caseRecord, Boolean isTransferredCase){
            this.pmRecord = pmRecord;
            this.caseRecord = caseRecord;
            this.isTransferredCase = isTransferredCase;
        }
    }
}