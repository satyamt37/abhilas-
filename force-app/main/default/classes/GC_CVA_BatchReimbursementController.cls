public with sharing class GC_CVA_BatchReimbursementController {
	public static final String PENDING_CFAS = System.Label.GC_CVA_Pending_CFAS.toUpperCase();
	public static final String PAID_STATUS = System.Label.GC_CVA_Paid.toUpperCase();
	public static final String DUPLICATE_STATUS = System.Label.GC_CVA_Duplicate.toUpperCase();
	public static final String INVALID_DEALER_EXCEPTION = System.Label.GC_CVA_Invalid_Dealer_Exception;
    public static final String CONTRACT_INCLUDES_LABOR = System.Label.GC_CVA_Includes_Labor.toUpperCase();

    @AuraEnabled(cacheable=true)
	public static List<GC_CVA_BatchReimbursement_MimeType__mdt> getValidMimeTypes(){
		List<GC_CVA_BatchReimbursement_MimeType__mdt> mimeTypes = new List<GC_CVA_BatchReimbursement_MimeType__mdt>();
		for(GC_CVA_BatchReimbursement_MimeType__mdt type : GC_CVA_BatchReimbursement_MimeType__mdt.getAll().values()){
			if(type.Active__c){
				mimeTypes.add(type);
			}
		}
		return mimeTypes;
	}
	
	@AuraEnabled(cacheable=true)
	public static List<GC_CVA_BatchReimbursement__mdt> getColumns(){
		List<GC_CVA_BatchReimbursement__mdt> columns = new List<GC_CVA_BatchReimbursement__mdt>();
		try {
			columns = [
				SELECT Id, MasterLabel, DeveloperName, Field_Type__c, Maximum__c, Minimum__c, Pattern__c, Required__c, For_Upload__c, For_Download__c, Sort__c
				FROM GC_CVA_BatchReimbursement__mdt 
				WHERE Field_Type__c != 'Sample' WITH USER_MODE
				ORDER BY Sort__c
			];
		} catch(Exception e) {
			System.debug(e.getMessage());
			throw new AuraHandledException(e.getMessage());
		}
		return columns;
	}
	
	@AuraEnabled(cacheable=true)
	public static List<String> getSampleValues(){
		List<String> sampleValues = new List<String>();
		try {
			for(GC_CVA_BatchReimbursement__mdt record : [
				SELECT Id, Sample_Value__c
				FROM GC_CVA_BatchReimbursement__mdt 
				WHERE Field_Type__c = 'Sample' WITH USER_MODE
			]){
				sampleValues.add(record.Sample_Value__c);
			}
		} catch(Exception e) {
			System.debug(e.getMessage());
			throw new AuraHandledException(e.getMessage());
		}
		
		return sampleValues;
	}

	@AuraEnabled
	public static List<ReimbursementRow> processRequests(String jsonString, String dealerId) {
        GC_CVA_Utilities.GC_CVA_UserInfo info = GC_CVA_Utilities.getUserInfo();
        String dealerCode;
        if(! info.isDealer && ! info.isInternal){
            throw new AuraHandledException('access denied');
        } else if(info.isDealer){
            if(info.dealerId!=null && info.dealerCode!=null){
                dealerId = info.dealerId;
                dealerCode = info.dealerCode;
            } else {
                throw new AuraHandledException('access denied');
            }
        } else if(info.isInternal){
            if(dealerId!=null){
                try {
                    List<sObject> accCheck = AccessControllUtil.AccessCheck(dealerId);
                    if(! accCheck.isEmpty()){
                        dealerCode = [SELECT Id, Dealer_Code_del__c FROM Account WHERE Id = :accCheck[0].Id AND RecordType.Name LIKE '%Dealer%' WITH USER_MODE].Dealer_Code_del__c;
                    } else {
                        dealerId = null;
                        dealerCode = null;
                    }
                } catch(Exception e){
                    dealerId = null;
                    dealerCode = null;
                }
            }
        }
        List<ReimbursementRow> rows = (List<ReimbursementRow>) JSON.deserialize(jsonString, List<GC_CVA_BatchReimbursementController.ReimbursementRow>.class);
		List<CVA_Reimbursement_Request__c> requests = new List<CVA_Reimbursement_Request__c>();
		List<ReimbursementRow> missingCases = new List<ReimbursementRow>();
		List<ReimbursementRow> errorRows = new List<ReimbursementRow>();
		Set<String> serviceIntervals = new Set<String>();
		Set<String> processedCases = new Set<String>();
		List<String> statusList = new List<String>{'Open','Closed'};
		List<String> sampleValues = getSampleValues();
		GC_CVA_BatchReimbursementController.saveUtility su = new GC_CVA_BatchReimbursementController.saveUtility();
		GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave();
        Boolean isProductBuilderActive = GC_CVA_Utilities.isFeatureActive('ProductBuilderActive');
        Map<String, List<Preventative_Maintenance__c>> serialNumberToPmRecords = new Map<String, List<Preventative_Maintenance__c>>();
		
		Set<String> DEALERS;
		Map<String, Set<String>> dealerCodeMap = GC_CVA_DealerCodeGroupController.getDealerCodeMap();
		if(dealerCode!=null){
			if(dealerCodeMap.containsKey(dealerCode)){
				DEALERS = dealerCodeMap.get(dealerCode);
			} else {
				DEALERS = new Set<String>{dealerCode};
			}
		} else if(info.isInternal) {          
			DEALERS = new Set<String>();
			for (Set<String> dealerCodes : dealerCodeMap.values()) {
				DEALERS.addAll(dealerCodes);
			}
		}
        if(DEALERS.isEmpty()){
            throw new AuraHandledException('access denied');
        }
		for(ReimbursementRow row : rows){
			if(!sampleValues.contains(row.ServiceInterval)){
				row.ServiceIntervalValue = normalizedIntervalValue(row.ServiceInterval);
				if(row.ServiceIntervalValue.startsWith('PM')){
					serviceIntervals.add('PM ' + row.ServiceIntervalValue.substring(2).trim());
				}
				serviceIntervals.add(row.ServiceIntervalValue); // store our normalized value in our lookup set
                serialNumberToPmRecords.put(row.SerialNumber, new List<Preventative_Maintenance__c>());
			}
		}

		List<Case> cases = su.getCases(DEALERS, serialNumberToPmRecords.keySet(), serviceIntervals);
		List<Preventative_Maintenance__c> pmData = su.getPmData(serialNumberToPmRecords.keySet());
        Map<Id, List<Case>> pmToCases = new Map<Id, List<Case>>();
		if(cases!=null && !cases.isEmpty()){
			for(Case c : cases){
                if(c.Preventative_Maintenance__c != null){
                    List<Case> siblings = pmToCases.get(c.Preventative_Maintenance__c);
                    if(siblings==null){
                        siblings = new List<Case>();
                    }
                    siblings.add(c);
                    pmToCases.put(c.Preventative_Maintenance__c, siblings);
                }
            }
		}
		if(!pmData.isEmpty()){
			Map<String, List<Preventative_Maintenance__c>> keyMap = new Map<String, List<Preventative_Maintenance__c>>();
			for(Preventative_Maintenance__c pm : pmData){
				String serialNumber = pm.Asset__r.SerialNumber__c;
                List<Preventative_Maintenance__c> siblings = serialNumberToPmRecords.get(serialNumber);
                siblings.add(pm);
                serialNumberToPmRecords.put(serialNumber, siblings);
            }
		}

		for(ReimbursementRow row : rows){
			if(!sampleValues.contains(row.ServiceInterval)){
				// Validate Reimbursement Amount is entered and greater than $0.00
				if(row.ReimbursementAmount == null || row.ReimbursementAmount <= 0) {
					row.Status = 'REIMBURSEMENT AMOUNT MUST BE ENTERED';
					errorRows.add(row);
					continue;
				}
                ReimbursementData interval;
                List<Case> intervalCases = new List<Case>();
                List<Preventative_Maintenance__c> pmRecords = serialNumberToPmRecords.get(row.SerialNumber);
                Boolean hasPm = false;
                Boolean hasCase = false;
                for(Preventative_Maintenance__c pm : pmRecords){
                    String subType_1;
                    String agreementType = pm.Asset__r.Agreement_Type__c;
                    String PMIntervalName  = pm.Interval_Name__c;
                    String intervalSequence  = String.valueOf(pm.Interval_Sequence__c);
                    String subType = (agreementType.contains('New')) ? 'New' : 'Used';
                    if(subType=='New'){
						subType_1 = intervalSequence;
					} else if(subType=='Used'){
                        if(isProductBuilderActive){
                            subType_1 = intervalSequence;
                            if(row.ServiceIntervalValue != subType_1){
                                subType_1 = normalizedIntervalValue(PMIntervalName.substringAfter('Used').trim());
                            }
                        } else {
                            subType_1 = normalizedIntervalValue(PMIntervalName.substringAfter('Used').trim());
                        }
					}
                    if(row.ServiceIntervalValue == subType_1){
                        interval = new ReimbursementData();
                        interval.pmRecord = pm;
                        intervalCases = pmToCases.get(pm.Id);
                        hasPm = true;
                        break;
                    }
                }
                if(hasPm){
                    if(intervalCases!=null && ! intervalCases.isEmpty()){
                        if(intervalCases.size()==1){
                            interval.caseRecord = intervalCases[0];
                            hasCase = true;
                        } else {
                            List<Case> openCases = new List<Case>();
                            for(Case c : intervalCases){
                                if(c.Status == 'Open'){
                                    openCases.add(c);
                                }
                            }
                            if(openCases.size()==1){
                                interval.caseRecord = openCases[0];
                                hasCase = true;
                            }
                        }
                    }
                    interval.includesLabor = false;
                    if(hasCase && interval.caseRecord.Preventative_Maintenance__r.Asset__c != null && interval.caseRecord.Preventative_Maintenance__r.Asset__r.Preventative_Maintenance__c != null && interval.caseRecord.Preventative_Maintenance__r.Asset__r.Preventative_Maintenance__c.contains('Labor')){
                        interval.includesLabor = true;
                    }
                }
				String STATUS = PENDING_CFAS;
                if(interval !=null && interval.includesLabor != null && interval.includesLabor) { //US 55039 when asset PM asociated to case has labor reject record
                    if (Test.isRunningTest()) { //Avoid using env label for tests
                        STATUS = GC_CVA_BatchReimbursementControllerTest.TEST_CONTRACT_INCLUDES_LABOR_LABEL;
                    } else {
                        STATUS = CONTRACT_INCLUDES_LABOR;
                    }
                } else if(interval!=null && interval.pmRecord!=null){
                    if(interval.pmRecord.AP_Invoice_Number__c=='CONVERTED'){
                        STATUS = PAID_STATUS;
                    } else if(interval.pmRecord.Reimbursement_Date__c!=null){
                        STATUS = PAID_STATUS + ' ' + formatDate(interval.pmRecord.Reimbursement_Date__c);
                    } else if(interval.caseRecord!=null && statusList.contains(interval.caseRecord.Status)){
                        if(interval.caseRecord.CVA_Reimbursement_Status__c!=null){
                            STATUS = interval.caseRecord.CVA_Reimbursement_Status__c.toUpperCase();
                            if(STATUS=='APPROVAL NEEDED'){
                                STATUS = 'SUBMITTED';
                            }
                        } else {
                            if(processedCases.contains(interval.caseRecord.Id)){
                                STATUS = DUPLICATE_STATUS;
                            } else {
                                processedCases.add(interval.caseRecord.Id);
                                // create a reimbursement request
                                requests.add(
                                    new CVA_Reimbursement_Request__c(
                                        Case_ID__c = interval.caseRecord.Id,
                                        Contract_Number__c = (interval.contractRecord!=null) ? interval.contractRecord.Name : null,
                                        Serial_Number__c = row.SerialNumber,
                                        Interval_Name__c = interval.pmRecord.Interval_Name__c,
                                        Interval_Sequence__c = interval.pmRecord.Interval_Sequence__c,
                                        Fulfillment_Ending_Hours__c = row.Hours,
                                        Dealer_Invoice_Number__c = row.InvoiceNumber,
                                        Reimbursement_Amount__c = row.ReimbursementAmount,
                                        Published_Cost__c = interval.pmRecord.Cost__c,
                                        Exception__c = false,
                                        Adjustment_Amount__c = 0,
                                        Adjustment_Code__c = 'DA',
                                        Approver_CWS_ID__c = 'ASADMIN'
                                    )
                                );
                                continue;
                            }
                        }
                    }
                }
				row.Status = STATUS;
				if(STATUS==PENDING_CFAS){
					missingCases.add(row);
				} else {
					errorRows.add(row);
				}
			}
		}

		if(!requests.isEmpty()){
			List<Case> casesToUpdate = new List<Case>();
			System.SObjectAccessDecision securityDecision = Security.stripInaccessible(System.AccessType.CREATABLE, requests);
			requests = securityDecision.getRecords();
			System.debug('stripped fields ::: ' + securityDecision.getRemovedFields());
			List<Database.SaveResult> results = Database.insert(requests, false, System.AccessLevel.USER_MODE);
			Integer i=0;
			for(Database.SaveResult sr : results){
				CVA_Reimbursement_Request__c request = requests[i];
				if(sr.isSuccess() && (!Test.isRunningTest() || ! GC_CVA_BatchReimbursementControllerTest.forceError)){// if our reimbursement request was saved, update the case
					casesToUpdate.add(new Case(
						Id = request.Case_ID__c,
						CVA_Reimbursement_Status__c = 'Submitted',
						CVA_Fulfillment_Ending_Hours__c = request.Fulfillment_Ending_Hours__c,
						CVA_Dealer_Invoice_Number__c = request.Dealer_Invoice_Number__c
					));
				} else {// if our reimbursement request wasn't saved, add to the list for CFAS to investigate
					ReimbursementRow row = new ReimbursementRow();
					row.SerialNumber = request.Serial_Number__c;
					row.ServiceInterval = request.Interval_Name__c;
					row.InvoiceNumber = request.Dealer_Invoice_Number__c;
					row.Hours = request.Fulfillment_Ending_Hours__c;
					row.Status = PENDING_CFAS;
					missingCases.add(row);
				}
				i+=1;
			}
			if(!casesToUpdate.isEmpty()){
				if(Test.isRunningTest()){ // too many SOQL queries if we update this in the test
					GC_CVA_BatchReimbursementControllerTest.testCasesToUpdate = casesToUpdate;
				}
				GC_CVA_BatchReimbursementCaseUpdateBatch myBatch = new GC_CVA_BatchReimbursementCaseUpdateBatch(casesToUpdate);
				Database.executeBatch(myBatch, myBatch.getMaxBatchIterationSize());
			}
		}

		if(! missingCases.isEmpty()){
			// create a case for the CFAS team to investigate
			System.enqueueJob(new ReimbursementCaseQueueable(missingCases, dealerId));
			errorRows.addAll(missingCases);
		}

		return errorRows;
	}
	
	@TestVisible
	private static String formatDate(Date dateValue){
		return String.valueOf(dateValue.month()).leftPad(2, '0') + '-' + String.valueOf(dateValue.day()).leftPad(2, '0') + '-' + String.valueOf(dateValue.year());
	}

	@TestVisible
	private static String normalizedIntervalValue(String intervalValue){
		if(intervalValue.startsWithIgnoreCase('PM')){
			String pmString = intervalValue.toUpperCase().replaceAll(' ', '').trim();
			String pmValue;
			// normalize our PM values so 'PM 2', 'PM2', and 'PM2+PM1500' are all stored as 'PM2'
			for(String pm : pmString.split('PM')){
				pm = pm.replaceAll('[^0-9]', '');
				if(String.isNotBlank(pm)){
					pmValue = pm;
					break;
				}
			}
			if(String.isNotBlank(pmValue)){
				intervalValue = 'PM' + pmValue;
			}
		}
		return intervalValue;
	}

	public inherited sharing class ReimbursementCaseQueueable implements Queueable {
		private List<GC_CVA_BatchReimbursementController.ReimbursementRow> missingCases;
		private String dealerId;
		private Id customerServicesRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.CUSTOMER_SERVICES).getRecordTypeId();
		private String caseType = GC_CVA_Utilities.getSetting('Field', 'Case - Type - Dealer CVA Request', null);
		private String caseSubType = GC_CVA_Utilities.getSetting('Field', 'Case - SubType - No Case Found', null); // create this
		private String caseSubject = GC_CVA_Utilities.getSetting('Field', 'Case - Subject - Reimbursement Assistance Needed', null); // create this
		
		public ReimbursementCaseQueueable(List<GC_CVA_BatchReimbursementController.ReimbursementRow> missingCases, String dealerId){
			this.missingCases = missingCases;
			this.dealerId = dealerId;
		}
		public void execute(QueueableContext context){
			List<String> caseDescription = new List<String>();

			for(GC_CVA_BatchReimbursementController.ReimbursementRow row: this.missingCases){
				List<String> values = new List<String>();
				values.add('Serial Number: ' + row.SerialNumber);
				values.add('Service Interval: ' + row.ServiceInterval);
				values.add('Hours: ' + row.Hours);
				values.add('Invoice Number: ' + row.InvoiceNumber);
				values.add('Status: ' + row.Status);
				caseDescription.add(String.join(values, ', '));
			}

			String country = GC_CVA_Utilities.getUserCountry(UserInfo.getUserId());
			TA_Country__c settings = GC_CA_Utility.getCountrySettings(country);
			String ownerName = settings.GC_CVA_Fulfillment_Queue__c;

			GC_CVA_Utilities.CVACaseRecord caseRecord = new GC_CVA_Utilities.CVACaseRecord();
			caseRecord.caseType = this.caseType;
			caseRecord.subType = this.caseSubType; // 'No Case Found', // new value dependent on Type = 'Dealer CVA Request'
			caseRecord.subject = this.caseSubject; //'Reimbursement Assistance Needed'
			caseRecord.description = String.join(caseDescription, '; \n');
			caseRecord.priority = 'High';
			caseRecord.origin = 'Portal';
			caseRecord.owner = ownerName;
			caseRecord.recordTypeId = this.customerServicesRecordTypeId;
			caseRecord.dealerId = this.dealerId;
			caseRecord.accountId = this.dealerId;

			GC_CVA_Utilities.createNewCase(caseRecord);
		}
	}

	private without sharing class saveUtility{
		private Boolean isCvaUser = (Test.isRunningTest()) ? true : GC_CVA_Utilities.isCvaUser();

		private List<Case> getCases(Set<String> DEALERS, Set<String> serialNumbers, Set<String> serviceIntervals){
            List<String> ACTIVE_STATUS = GC_CVA_Utilities.getSettingList('Field', 'CVA_Status__c', 'GC_CVA_ManageContractsController');
			List<Case> cases;
			if(isCvaUser){
				Id RECORDTYPE = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.CUSTOMER_SERVICES).getRecordTypeId();
				String TYPE = GC_CVA_Utilities.getSetting('Field', 'Type', 'GC_CVA_OpenIntervalsController');
				String SOURCE_DATABASE = GC_CVA_Utilities.getSetting('Source Database', null, 'GC_CVA_OpenIntervalsController');
		
				cases = [
					SELECT Id, Subject, Sub_Type__c, Sub_Type_1__c, Status, CVA_Reimbursement_Status__c, Preventative_Maintenance__c, 
                            Preventative_Maintenance__r.Interval_Sequence__c, Preventative_Maintenance__r.AP_Invoice_Number__c, 
                            Preventative_Maintenance__r.Reimbursement_Date__c, Preventative_Maintenance__r.Interval_Name__c, 
							Preventative_Maintenance__r.Cost__c, Preventative_Maintenance__r.Asset__c, 
                            Preventative_Maintenance__r.Asset__r.Preventative_Maintenance__c,
                            (SELECT Id, Contract__c, Contract__r.Name FROM CaseContracts__r)
					FROM Case 
					WHERE RecordTypeId = :RECORDTYPE AND Type = :TYPE 
					AND Source_Database__c = :SOURCE_DATABASE AND Dealer_Code__c IN :DEALERS
                    AND Preventative_Maintenance__r.Asset__r.Contract_Number__r.CVA_Status__c IN :ACTIVE_STATUS
					AND Subject IN :serialNumbers
					// return all values starting with PM, so dealers can enter 'PM2' and also get results for 'PM2+PM1500' 
					// or enter 'PM2+PM1500' and also get results for 'PM2'
					// AND ( Sub_Type_1__c IN :serviceIntervals OR Sub_Type_1__c LIKE 'PM%+%PM%' ) 
                    WITH SECURITY_ENFORCED
				];
			}
			return cases;
		}
		
		private List<Preventative_Maintenance__c> getPmData(Set<String> serialNumbers){
			List<Preventative_Maintenance__c> pmData = new List<Preventative_Maintenance__c>();
			String aftermarketContractRecordType = GC_CVA_Utilities.getSetting('Record Type', 'Contract', null);
			List<String> sourceDB = GC_CVA_Utilities.getSettingList('Source Database', 'Aftermarket_Contract_Record_Type', null);
            List<String> ACTIVE_STATUS = GC_CVA_Utilities.getSettingList('Field', 'CVA_Status__c', 'GC_CVA_ManageContractsController');
			Id aftermarketContractRecordTypeId = Schema.SObjectType.Contract_c__c.getRecordTypeInfosByDeveloperName().get(aftermarketContractRecordType).getRecordTypeId();
			if(!serialNumbers.isEmpty() && isCvaUser){
				try {
					pmData = [
						SELECT Id, Interval_Sequence__c, AP_Invoice_Number__c, Reimbursement_Date__c, Interval_Name__c, Cost__c, Asset__r.Id, Asset__r.SerialNumber__c, 
								Asset__r.Contract_Number__c, Asset__r.Contract_Number__r.Name, Asset__r.Agreement_Type__c
						FROM Preventative_Maintenance__c 
						WHERE Asset__r.SerialNumber__c IN :serialNumbers 
						AND Asset__r.Contract_Number__r.RecordTypeId = :aftermarketContractRecordTypeId
                        AND Asset__r.Contract_Number__r.CVA_Status__c IN :ACTIVE_STATUS
						AND Asset__r.Contract_Number__r.SOURCE__c IN :sourceDB WITH SECURITY_ENFORCED
					];
				} catch(Exception e){
					// fail gracefully
				}
			}
			return pmData;
		}
	}


	// data parsed from spreadsheets uploaded by dealers in MCF
	// same model is used to return error rows with the addition of Status to show the error
	// each parameter matches the DeveloperName of a record in GC_CVA_BatchReimbursement__mdt
	public inherited sharing class ReimbursementRow {
		@AuraEnabled public String SerialNumber { get;set; }
		@AuraEnabled public String ServiceInterval { get;set; }
		@AuraEnabled public String InvoiceNumber { get;set; }
		@AuraEnabled public Decimal Hours { get;set; }
		@AuraEnabled public Decimal ReimbursementAmount { get;set; }
		@AuraEnabled public String Status { get;set; } // used to return errors
		public String ServiceIntervalValue { get; set; } // normalize PM values, so PM2, PM 2, PM2+PM1500, or PM 2 + PM 1500 all come out as PM2
		public ReimbursementRow(){}
	}

	public inherited sharing class ReimbursementData {
		public Case caseRecord;
		public Contract_c__c contractRecord;
		public Preventative_Maintenance__c pmRecord;
        public boolean includesLabor;
	}
}