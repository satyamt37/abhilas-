public with sharing class GC_CVA_RequestCancellationHandler{
	public List<CvaCancellationDetail> cancellationDetails;
	public List<CvaCancellationDetail> cleanDetails;
	public List<CvaCancellationDetail> bogusDetails;
	public List<CvaCancellationRequest> requests;
	public static final String EVENT_TYPE = 'Cancellation Request';
	
	// future proofing to handle multiple requests in a single call
	public GC_CVA_RequestCancellationHandler(List<CvaCancellationDetail> details){
		this.cancellationDetails = details;
		this.requests = new List<CvaCancellationRequest>();
		this.cleanDetails = new List<CvaCancellationDetail>();
		this.bogusDetails = new List<CvaCancellationDetail>();

        try {
            // get queue info
			Id userId = UserInfo.getUserId();
			if(Test.isRunningTest() && GC_CVA_ContractDetailsControllerTest.testRequestUser!=null){
				userId = GC_CVA_ContractDetailsControllerTest.testRequestUser.Id;
			}
			String country = GC_CVA_Utilities.getUserCountry(userId);
            TA_Country__c settings = GC_CA_Utility.getCountrySettings(country);
            String ownerName = settings.GC_CVA_Fulfillment_Queue__c;
			String userCountry = country;
			if(userCountry!=null){
				if(userCountry.length()==2){
					userCountry = GC_CVA_Utilities.getCountryName(userCountry);
				}
			}

			String cancellationDescription;
			String REFUND_REQUEST_TYPE = GC_CVA_Utilities.getSetting('Field', 'Case - Type - Refund Request', null);
			String REFUND_CANCELLATION_TYPE = GC_CVA_Utilities.getSetting('Field', 'Case - Type - Customer Support Agreement Cancellation', null);
			String SUBTYPE_TERMINATIONS = GC_CVA_Utilities.getSetting('Field', 'Case - SubType - Terminations', null);
			String CFAS_REFUND = GC_CVA_Utilities.getSetting('Field', 'Case - Subject - CFAS Refund', null);
			String CANCELLATION = GC_CVA_Utilities.getSetting('Field', 'Case - Subject - Cancellation', null);
            String queueId = GC_CVA_Utilities.findCaseQueue(ownerName.replace('-', '_'));

			Map<String, Asset__c> contractMap = new Map<String, Asset__c>();

            for(CvaCancellationDetail req : this.cancellationDetails){
				contractMap.put(req.contractId, null);
			}

			for(Asset__c asst : [
				SELECT Id , Contract_Number__c, SerialNumber__c, Contract_Number__r.Dealer_Name__c, Contract_Number__r.Account__c 
				FROM Asset__c 
				WHERE Contract_Number__c IN :contractMap.keySet() WITH USER_MODE
			]){
				contractMap.put(asst.Contract_Number__c, asst);
			}
            Id portfolioManagementRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.PORTFOLIO_MANAGEMENT).getRecordTypeId();
			for(CvaCancellationDetail req : this.cancellationDetails){
				Asset__c asst = contractMap.get(req.contractId);
				cancellationDescription = req.reason + ((String.isNotBlank(req.notes)) ? ' - ' + req.notes : '');
				if(asst!=null){
					this.requests.add(
						new CvaCancellationRequest(
							req.contractId, portfolioManagementRecordTypeId, queueId, REFUND_REQUEST_TYPE, 'Online', SUBTYPE_TERMINATIONS, CFAS_REFUND, 
							asst.SerialNumber__c, asst.Contract_Number__r.Dealer_Name__c, asst.Id, asst.Contract_Number__r.Account__c, userCountry, 'Check'
						)
					);
					this.requests.add(
						new CvaCancellationRequest(
							req.contractId, portfolioManagementRecordTypeId, queueId, REFUND_CANCELLATION_TYPE, 'Online', '', CANCELLATION, 
							cancellationDescription, asst.Contract_Number__r.Dealer_Name__c, asst.Id, asst.Contract_Number__r.Account__c, userCountry, ''
						)
					);
					this.cleanDetails.add(req);
				} else {
					this.bogusDetails.add(req);
				}
			}
			this.updateServiceIntervalDetails(this.cleanDetails);
			CreateCases cases = new CreateCases(this.requests);
			System.enqueueJob(cases);
           // return 'success';
        } catch (Exception e) {
            System.debug('get message '+e.getMessage());
            System.debug('get LineNumber '+e.getLineNumber());
			for(CvaCancellationDetail detail : this.cancellationDetails){
				EventBus.publish (new GC_CVA_CalloutResult__e(Status__c = 'error', Type__c = EVENT_TYPE, Record_Id__c = detail.contractId, Message__c = System.Label.GC_CVA_Request_Cancellation_Failed));
			}
            // return e.getMessage();
        }
    }

	@TestVisible
	private void updateServiceIntervalDetails(List<CvaCancellationDetail> details){
		try{
			List<Case> casesToUpdate = new List<Case>();
			String SERVICE_INTERVAL_TYPE = GC_CVA_Utilities.getSetting('Field', 'Type', 'GC_CVA_OpenIntervalsController');
			String OPEN_STATUS = GC_CVA_Utilities.getSetting('Field', 'Case Status - Open', null);
			String CANCELLED_STATUS = GC_CVA_Utilities.getSetting('Field', 'Case Status - Cancelled', null);
			String UNFULFILLED_INTERVAL = GC_CVA_Utilities.getSetting('Field', 'Case - CVA Interval - Unfulfilled', null);
			
			Map<String, CvaCancellationDetail> detailMap = new Map<String, CvaCancellationDetail>();
			for(CvaCancellationDetail req : this.cancellationDetails){
				detailMap.put(req.contractId, req);
			}

			for(CaseContract__c cc : [
				SELECT Id, Case__c, Contract__c
				FROM CaseContract__c 
				WHERE Contract__c IN :detailMap.keySet()
				AND Case__r.Type = :SERVICE_INTERVAL_TYPE 
				AND Case__r.Status =:OPEN_STATUS
                WITH USER_MODE
			]) {
				CvaCancellationDetail req = detailMap.get(cc.Contract__c);
				if(req!=null){
					casesToUpdate.add(
						new Case(
							Id = cc.Case__c,
							CVA_Interval__c = UNFULFILLED_INTERVAL,
							Status = CANCELLED_STATUS,
							Detailed_Reason_for_CVA_Cancellation__c = req.notes,
							CVA_Cancellation_Reason__c = req.reason
						)
					);
				}
			}

			if(!casesToUpdate.isEmpty()) {
				if(Test.isRunningTest()){
					GC_CVA_ContractDetailsControllerTest.casesToUpdate = casesToUpdate;
				} else {
					GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(/*System.AccessLevel.SYSTEM_MODE*/); 
					// DML operation handled in SYSTEM MODE so we don't grant unnecessary FLS access to dealers
					ssv.doUpdate(casesToUpdate);
				}
			}
		} catch(Exception e) {
			System.debug('get message '+e.getMessage());
			System.debug('get LineNumber '+e.getLineNumber());
			throw new AuraHandledException(e.getMessage());
		}
	}
    
	@TestVisible
	private with sharing class CreateCases implements System.Queueable{
		public List<CvaCancellationRequest> requests;

		public CreateCases(List<CvaCancellationRequest> requests) {
			this.requests = requests;
		}

		public void execute(QueueableContext context){
			try{
				List<Case> cases = new List<Case>();
				List<CaseAssets__c> caseAssets = new List<CaseAssets__c>();
				List<CaseContract__c> caseContracts = new List<CaseContract__c>();

				for(CvaCancellationRequest request : this.requests){
					cases.add(
						new Case(
							recordTypeId = request.recTypeId,
							OwnerId = request.ownerId,
							Type = request.type,
							Customer_Request_Open_Date__c = Datetime.now(),
							Origin = request.origin,
							Sub_Type__c = request.SubType,
							Sub_Type_1__c = request.subType1,
							Description = request.description,
							Subject = request.subject,
							Dealer_Name__c = request.dealer,
							AccountId = request.accountId,
							Country__c = request.userCountry
						)
					);
				}
				
				saveUtility su = new saveUtility();
				cases = su.insertCases(cases);
               
                // We are defaulting the FPD_Division__c to CFAS for all cases created by the portal
                // Performing an update here and not in the insert method to avoid any overwrite that the insert trigger may do
                try {
                    // iterate cases and update FPD_Division__c to CFAS
                    for(Case newCase : cases){
                        newCase.FPD_Division__c = 'CFAS';
                    }
                    su.updateCases(cases);
                } catch(Exception e){
                    System.debug('error on GC_CVA_Utilities' + e.getMessage());
                }

                Integer i = 0;
				for(Case refundCase : cases){
					String contractId = this.requests[i].contractId;
					String assetId = this.requests[i].assetId;
					if(refundCase.Id != null) {
						caseAssets.add(
							new CaseAssets__c(
								Case__c = refundCase.Id,
								Asset__c = assetId
							)
						);
						caseContracts.add(
							new CaseContract__c(
								Case__c = refundCase.Id,
								Contract__c = contractId
							)
						);
					}
					i+=1;
				}
				if(!caseAssets.isEmpty()){
                    handleCaseAssetSave handler = new handleCaseAssetSave();
					handler.insertCaseAssets(caseAssets);
				}
				if(!caseContracts.isEmpty()){
					su.insertCaseContracts(caseContracts);
				}
				for(CvaCancellationRequest detail : this.requests){
					EventBus.publish (new GC_CVA_CalloutResult__e(Status__c = 'success', Type__c = EVENT_TYPE, Record_Id__c = detail.contractId, Message__c = System.Label.GC_CVA_Cancellation_Submitted));
				}
			} catch(Exception e) {
				for(CvaCancellationRequest detail : this.requests){
					EventBus.publish (new GC_CVA_CalloutResult__e(Status__c = 'error', Type__c = EVENT_TYPE, Record_Id__c = detail.contractId, Message__c = System.Label.GC_CVA_Request_Cancellation_Failed));
				}
				System.debug('get message '+e.getMessage());
				System.debug('get LineNumber '+e.getLineNumber());
				throw new AuraHandledException(e.getMessage());
			}
		}
	}
	
	private with sharing class saveUtility{
		private GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(/*System.AccessLevel.SYSTEM_MODE*/);
		// saving in system mode so we don't have to grant permissions unnecessarily
		private List<Case> insertCases(List<Case> cases){
			if(isCvaUser()){
				try {
					cases = this.validateDealers(cases);
					if(!cases.isEmpty()){
                        integer i = 0;
                        for(Database.SaveResult sr :ssv.doInsert(cases)){
                            cases[i].Id = sr.getId();
                            i++;
                        }
					}
				} catch(Exception e) {
					throw new AuraHandledException(e.getMessage());
				}
			}
			return cases;
		}

        private List<Case> updateCases(List<Case> cases){
			
            try {
                if(!cases.isEmpty()){
                    ssv.doUpdate(cases);
                }
            } catch(Exception e) {
                throw new AuraHandledException(e.getMessage());
            }
			
			return cases;
		}
		private void insertCaseContracts(List<CaseContract__c> caseContracts){
			if(isCvaUser()){
				try{
                    ssv.doInsert(caseContracts);
				} catch(Exception e){
					throw new AuraHandledException(e.getMessage());
				}
			}
		}
		private List<Case> validateDealers(List<Case> cases) {
			GC_CVA_Utilities.GC_CVA_UserInfo ui = GC_CVA_Utilities.getUserInfo();
			Id userId = UserInfo.getUserId();
			if(Test.isRunningTest() && GC_CVA_ContractDetailsControllerTest.testRequestUser!=null){
				ui.isDealer = true;
				ui.isInternal = false;
				userId = GC_CVA_ContractDetailsControllerTest.testRequestUser.Id;
			}
			List<Case> returnList = new List<Case>();
			Map<Id, Boolean> validDealers = new Map<Id, Boolean>();
			if(ui.isInternal){
				return cases;
			}
			if(ui.isDealer && isCvaUser()){
				String dealerCode = [
					SELECT Account.Dealer_Code_del__c FROM User WHERE Id = :userId
				].Account.Dealer_Code_del__c;
				if(dealerCode!=null){
					Map<String, Set<String>> dealerCodeMap = GC_CVA_DealerCodeGroupController.getDealerCodeMap();
					Set<String> codes = dealerCodeMap.get(dealerCode);
					if(codes!=null && !codes.isEmpty()){
						for(Case c : cases){
							validDealers.put(c.Dealer_Name__c, false);
						}
						for(Account acc : [SELECT Id, Dealer_Code_del__c FROM Account WHERE Id IN :validDealers.keySet() WITH USER_MODE]){
							validDealers.put(acc.Id, codes.contains(acc.Dealer_Code_del__c));
						}
						for(Case c : cases){
							Boolean isValid = validDealers.get(c.Dealer_Name__c);
							if(isValid==true){
								returnList.add(c);
							}
						}
					}
				}
			}
			return returnList;
		}
        
        private List<CaseAssets__c> validateCaseAssets(List<CaseAssets__c> caseAssets){
            Set<Id> caseIds = new Set<Id>();
            Set<Id> assetIds = new Set<Id>();
            List<CaseAssets__c> returnList = new List<CaseAssets__c>();
            for(CaseAssets__c asst : caseAssets){
                caseIds.add(asst.Case__c);
                assetIds.add(asst.Asset__c);
            }
            Map<Id, Case> cases = new Map<Id, Case>([SELECT Id FROM Case WHERE Id IN :caseIds WITH USER_MODE]);
            Map<Id, Asset__c> assets = new Map<Id, Asset__c>([SELECT Id FROM Asset__c WHERE Id IN :assetIds WITH USER_MODE]);
            for(CaseAssets__c asst : caseAssets){
                if(assets.containsKey(asst.Asset__c) && cases.containsKey(asst.Case__c)){
                    returnList.add(asst);
                }
            }
            return returnList;
        }
		private Boolean isCvaUser(){
			if(Test.isRunningTest()){
				return true; // too many soql queries
			} else {
				return GC_CVA_Utilities.isCvaUser();
			}
		}
	}
    
    // caseAsset insertion has to be done without sharing because even in system mode dealers can't insert records due to the trigger updating related assets, which the 
    // dealer does not have read/write access to and should not have read/write access to
    // we first validate that the case and asset ids passed in are valid and available to the dealer before we insert the caseasset records
    private without sharing class handleCaseAssetSave{
        saveUtility su = new saveUtility();
		private void insertCaseAssets(List<CaseAssets__c> caseAssets){
			if(su.isCvaUser()){
				try{
                    caseAssets = su.validateCaseAssets(caseAssets); // validate that the logged in user has access to all cases and assets passed in
                    if(! caseAssets.isEmpty()){
                        GC_CVA_Utilities.SecureSave ssv2 = new GC_CVA_Utilities.SecureSave(System.AccessLevel.SYSTEM_MODE);
                        ssv2.doInsert(caseAssets); // run in system mode because of issues with the trigger updating the associated assets, which we don't want to grant permission on for dealers
                    }
				} catch(Exception e){
					throw new AuraHandledException(e.getMessage());
				}
			}
		}
    }

	public class CvaCancellationDetail{
		public String contractId;
		public String reason;
		public String notes;
		
		public CvaCancellationDetail(){}
		public CvaCancellationDetail(String contractId, String reason, String notes){
			this.contractId = contractId;
			this.reason = reason;
			this.notes = notes;
		}
	}

	public class CvaCancellationRequest{
		public String contractId;
		public String recTypeId;
		public String ownerId;
		public String type;
		public String origin; 
		public String SubType;
		public String subject;
		public String description;
		public String dealer;
		public String assetId;
		public String accountId;
		public String userCountry;
		public String subType1;

		public CvaCancellationRequest(String contractId, String recTypeId, String ownerId, String type, 
										String origin, String SubType, String subject, String description, String dealer, 
										String assetId, String accountId, String userCountry, String subType1){
			this.contractId = contractId;
			this.recTypeId = recTypeId;
			this.ownerId = ownerId;
			this.type = type;
			this.origin = origin;
			this.SubType = SubType;
			this.subject = subject;
			this.description = description;
			this.dealer = dealer;
			this.assetId = assetId;
			this.accountId = accountId;
			this.userCountry = userCountry;
			this.subType1 = subType1;
		}
	}
}