public with sharing class GC_CVA_Web_ReimbursementCallout implements Database.AllowsCallouts {
    public static final String OPERATING_UNIT = GC_CVA_Utilities.getSetting('Setting', 'operatingUnit', null);
    public static final String EBS_INSTANCE = GC_CVA_Utilities.getSetting('Setting', 'ebsInstance', null);
	public static final String ALREADY_FULFILLED_ERROR_CODE = 'ERR-2B';
	private static final GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(System.AccessLevel.SYSTEM_MODE); // save data in system mode
    
    public static reimburseResponseWrapper reimbursementCallout(List<String> requestIds) {
        reimburseResponseWrapper result = new reimburseResponseWrapper();
        //result.reimbursements = new List<reimbursementResponse>();
        //build request body
        List<CVA_Reimbursement_Request__c> reqs = [
            SELECT Id, Contract_Number__c, Serial_Number__c, Interval_Name__c, Interval_Sequence__c, Completion_Date__c, 
            Dealer_Invoice_Number__c, Published_Cost__c, Exception__c, Case_ID__c, Approver_CWS_ID__c, Adjustment_Code__c, 
            Case_ID__r.Dealer_Code__c, Fulfillment_Ending_Hours__c, Reimbursement_Amount__c, Case_ID__r.Source_Database__c, 
			Reimbursement_Processed__c, Error_Message__c, Case_ID__r.Preventative_Maintenance__r.Cost__c, 
			Case_ID__r.Preventative_Maintenance__r.Completion_Date__c
            FROM CVA_Reimbursement_Request__c 
            WHERE Id IN :requestIds
            WITH USER_MODE
        ];
        reimburseRequestWrapper requestBody = new reimburseRequestWrapper();
        requestBody.serialRecords = new List<reimbursementWrapper>();
        requestBody.ebsInstance = EBS_INSTANCE;
        requestBody.operatingUnit = OPERATING_UNIT;
        string trxId = String.valueOf(System.currentTimeMillis());
        requestBody.TransactionId = decimal.valueof(trxId.substring(trxId.length()-10));
		Map<String, CVA_Reimbursement_Request__c> reimbursementMap = new Map<String, CVA_Reimbursement_Request__c>();
		List<CVA_Reimbursement_Request__c> requestsToUpdate = new List<CVA_Reimbursement_Request__c>();
		Set<Id> casesToFlag = new Set<Id>();
		String approver = GC_CVA_Utilities.getSetting('Field', 'Approver CWS ID', 'GC_CVA_PartDetailsController');
        for(CVA_Reimbursement_Request__c req : reqs) {
            reimbursementWrapper tempRW = new reimbursementWrapper();
            System.debug('remimbursementWrapper: ' + tempRW);
            tempRW.sourceId = req.Id; // use reimbursement request record Id
            tempRW.serviceContractNumber = req.Contract_Number__c;
            tempRW.serialNumber = req.Serial_Number__c;
            tempRW.preventativeMaintenanceDetails = new List<pmDetails>();
			Decimal pmCost = req.Published_Cost__c;
			if(req.Case_ID__r.Preventative_Maintenance__r.Cost__c!=null){
				pmCost = req.Case_ID__r.Preventative_Maintenance__r.Cost__c;
				req.Published_Cost__c = pmCost; // correct the published cost if it has changed
			}
			if(pmCost==null){
				pmCost = 0;
			}
			Decimal reimbursementAmount = req.Reimbursement_Amount__c;
			if(reimbursementAmount==null){
				reimbursementAmount = 0;
			}
			Decimal adjustedCost = reimbursementAmount - pmCost;
			req.Adjustment_Amount__c = adjustedCost; // correct the adjustment amount
			if(!req.Exception__c && adjustedCost > 0){ // if this wasn't an exception and our adjustment made it one, handle it here
				if(adjustedCost>5){
					req.Approver_CWS_ID__c = approver; // with variable pricing this is no longer valid // null; // this will need to be approved
				} else {
					req.Approver_CWS_ID__c = approver; // no approval necessary
				}
			}
			// with variable pricing this is no longer valid // req.Exception__c = (adjustedCost > 0) ? true : false; // correct the exception flag based on adjusted cost

			if(req.Case_ID__r.Preventative_Maintenance__r.Completion_Date__c!=null){ // already submitted to Oracle
				req.Reimbursement_Processed__c = true;
				req.Error_Message__c = null;
				req.Submitted_to_Oracle_Date__c = req.Case_ID__r.Preventative_Maintenance__r.Completion_Date__c;
				reimbursementMap.put(req.Id, req);
				requestsToUpdate.add(req);
				continue; // skip to the next one
			}

			if(req.Exception__c && adjustedCost > 5 && (req.Approver_CWS_ID__c==null /*|| req.Approver_CWS_ID__c==approver*/)) { // exception that hasn't been approved by CFAS
				req.Approver_CWS_ID__c = null;
				req.Error_Message__c = null;
				req.Submitted_to_Oracle_Date__c = null;
				requestsToUpdate.add(req);
				if(req.Case_ID__c!=null){
					casesToFlag.add(req.Case_ID__c); // flag the case
				}
				continue; // skip to next one
			}
			
            pmDetails tempPMD = new pmDetails();
            tempPMD.serviceContractNumber = req.Contract_Number__c;
            tempPMD.serialNumber = req.Serial_Number__c;
            tempPMD.pmIntervalName = req.Interval_Name__c;
            tempPMD.intervalSequence = String.valueOf(req.Interval_Sequence__c);
            tempPMD.completionDate = String.valueOf(req.Completion_Date__c);
            tempPMD.actualHours = String.valueOf(req.Fulfillment_Ending_Hours__c);
            tempPMD.dealerCode = req.Case_ID__r.Dealer_Code__c;
            tempPMD.dealerInvNum = req.Dealer_Invoice_Number__c;
			Decimal tempAmount = req.Reimbursement_Amount__c;
            tempPMD.dealerInvPreTaxAmt = tempAmount.setScale(2, RoundingMode.HALF_UP);
            tempPMD.cost = pmCost;
            tempPMD.exceptionAmtFlag = req.Adjustment_Amount__c <> 0 ? 'Y' : 'N';
            tempPMD.adjustmentCode = req.Adjustment_Code__c;
            tempPMD.adjustmentEnteredBy = req.Approver_CWS_ID__c;
			
            tempRW.preventativeMaintenanceDetails.add(tempPMD);
            requestBody.serialRecords.add(tempRW);
			
            req.Submitted_to_Oracle_Date__c = Date.today();
			reimbursementMap.put(req.Id, req);
        }
		if(!requestBody.serialRecords.isEmpty()){
			//send request
			Http http = new Http();
			HttpRequest request = new HttpRequest();
			String timeoutString = GC_CVA_Utilities.getSetting('Setting', 'Timeout', 'GC_CVA_Web_ReimbursementCallout');
			Integer timeoutValue = (timeoutString!=null) ? Integer.valueOf(timeoutString) : 30000; // default to 30 seconds
			String uri = GC_CVA_Utilities.getSetting('Setting', 'GC_CVA_Web_ReimbursementCalloutURL', null);
			String endpoint = 'callout:GISDataPower_FPDMiddleware_OEBS'+ uri;
			request.setMethod('POST');
			request.setBody(JSON.serialize(requestBody));
			request.setEndpoint(endpoint);
			request.setTimeout(timeoutValue);
			System.debug('Request body: ' + JSON.serializePretty(requestBody));
			System.debug('Request: ' + request);
			try{
				HttpResponse response = http.send(request);
				System.debug('got response? ' + JSON.serializePretty(JSON.deserializeUntyped(response.getBody())));
				
				String jsonStr = response.getbody();  
	
				Integer socStatusCode = response.getStatusCode();
				System.debug(jsonStr);
				if (socStatusCode != 200){
					result.isError = true;
					result.status = response.getStatus();
				}
				if (string.isnotblank(response.getbody())){
					result.reimbursements = (reimbursementResponse)JSON.deserialize(jsonStr,reimbursementResponse.class);
					result.isError = false;
					result.status = response.getStatus();
					System.debug('Results: ' + result);
	
					//update reimbursement error field on any cases that came back with errors
					for(responsePMs reimbCase : result.reimbursements.preventativeMaintenanceDetails) {
						CVA_Reimbursement_Request__c req = reimbursementMap.get(reimbCase.sourceId);
						if(reimbCase.Status.size() > 0){
							if(reimbCase.Status[0].status == 'S') {
								req.Reimbursement_Processed__c = true;
								req.Error_Message__c = null;
							} else {
								req.Reimbursement_Processed__c = reimbCase.Status[0].statusCode == ALREADY_FULFILLED_ERROR_CODE; // don't reprocess if already fulfilled
								req.Error_Message__c = reimbCase.Status[0].statusMessage;
							}
						}
						reimbursementMap.put(reimbCase.sourceId, req);
						//update Reimbursement requests with the submitted date and any error data.
						requestsToUpdate.add(req);
					}
				}
			}catch (Exception e){
				system.debug('Error:' + e.getMessage());
				result.status = e.getMessage();
			}
		}
		if(!requestsToUpdate.isEmpty()){
			ssv.doUpdate(requestsToUpdate);
		}
		if(!casesToFlag.isEmpty()){
			if(System.isBatch()){
				result.casesToFlag = casesToFlag;
			} else {
				FlagCases cases = new FlagCases(casesToFlag);
				System.enqueueJob(cases);
			}
		}
        return result;
    }

    public inherited sharing class reimburseResponseWrapper {
        public Boolean isError;
        public String status;
        public reimbursementResponse reimbursements;
		public Set<Id> casesToFlag;
    }

    public inherited sharing class reimbursementResponse {
        public String transactionId;
        public reimburseResponseStatus status;
        public List<responsePMs> preventativeMaintenanceDetails;
    }

    public inherited sharing class reimburseResponseStatus {
        public String statusCode;
        public String subStatusCode;
        public String message;
    }

    public inherited sharing class responsePMs {
        public String sourceId;
        public String serviceContractNumber;
        public String serialNumber;
        public List<pmItems> status;
    }

    public inherited sharing class pmItems {
        public String pmIntervalName;
        public String status;
        public String statusCode;
        public String statusMessage;
    }

    public inherited sharing class reimburseRequestWrapper {
        public Decimal transactionId;
        public String operatingUnit;
        public List<reimbursementWrapper> serialRecords;
        public String ebsInstance;
    }

    public inherited sharing class reimbursementWrapper {
        public String sourceId;
        public String serviceContractNumber;
        public String serialNumber;
        public List<pmDetails> preventativeMaintenanceDetails;
    }

    public inherited sharing class pmDetails {
        public String serviceContractNumber;
        public String serialNumber;
        public String pmIntervalName;
        public String intervalSequence;
        public String completionDate;
        public String actualHours;
        public String dealerCode;
        public String dealerInvNum;
        public Decimal dealerInvPreTaxAmt;
        public Decimal cost;
        public String exceptionAmtFlag;
        public Double adjustmentAmt;
        public String adjustmentCode;
        public String adjustmentEnteredBy;
    }

	public with sharing class FlagCases implements System.Queueable {
		public Set<Id> casesToFlag;
		public FlagCases(Set<Id> flaggedCases) {
			this.casesToFlag = new Set<Id>();
			String CASETYPE = GC_CVA_Utilities.getSetting('Field', 'Type', 'GC_CVA_OpenIntervalsController');
			List<String> SOURCE_DATABASE = GC_CVA_Utilities.getSettingList('Source Database', null, 'GC_CVA_OpenIntervalsController');
			Id recTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName()
							.get(FPD_RecordTypeConstants.CUSTOMER_SERVICES).getRecordTypeId();
			for(Case c : [
				SELECT Id FROM Case WHERE Type = :CASETYPE AND RecordTypeId = :recTypeId 
					AND Source_Database__c IN :SOURCE_DATABASE AND Id IN :flaggedCases
					WITH USER_MODE
			]){
				this.casesToFlag.add(c.Id);
			}
		}
		public void execute(QueueableContext context){
			if(! this.casesToFlag.isEmpty()){
				List<Case> casesToUpdate = new List<Case>();
				for(Id caseId : this.casesToFlag){
					casesToUpdate.add(new Case(Id=caseId, CVA_Reimbursement_Status__c = 'Approval Needed'));
				}
				ssv.doUpdate(casesToUpdate);
			}
		}
	}
}