public with sharing class GC_CVA_ReportController {
    
	@AuraEnabled
	public static List<ReportSetting> getReportList(){
		List<ReportSetting> returnList = new List<ReportSetting>();
		try {
			for(GC_CVA_Report_Setting__mdt setting : [
				SELECT Id, MasterLabel, DeveloperName, Report_Name_Label__c, Report_Info_Label__c, Type__c, Filters__c, Export_File_Name__c, Sort__c
				FROM GC_CVA_Report_Setting__mdt WHERE Active__c = true WITH USER_MODE
				ORDER BY Sort__c
			]){
				returnList.add(new ReportSetting(setting));
			}
		} catch(Exception e){
			throw new AuraHandledException(e.getMessage());
		}
		return returnList;
	}

	@AuraEnabled 
	public static List<SObject> getReimbursementReport(SearchParams params){
		try {
			if(params.isPending){
				return getPendingReimbursements();
			} else {
				return getPaidReimbursements(params);
			}
		} catch(Exception e){
			throw new AuraHandledException(e.getMessage());
		}
	}

	private static List<CVA_Reimbursement_Request__c> getPendingReimbursements(){
		List<CVA_Reimbursement_Request__c> returnList = [
			SELECT Id, CreatedDate, CreatedBy.Name, Interval_Name__c, Dealer_Invoice_Number__c, Fulfillment_Ending_Hours__c, Reimbursement_Amount__c, 
			Reimbursement_Processed__c, Serial_Number__c, Case_Id__r.Account.Name, Case_Id__r.CaseNumber, Case_Id__r.Dealer_Code__c, 
			Case_Id__r.Dealer_Name__r.Name, Case_Id__r.CVA_Reimbursement_Status__c, Case_Id__r.Sub_Type__c, Case_Id__r.Sub_Type_1__c
			FROM CVA_Reimbursement_Request__c
			WHERE Case_Id__r.CVA_Reimbursement_Date__c = null 
			WITH USER_MODE
			ORDER BY Case_ID__r.CaseNumber
		];
		return returnList;
	}

	private static List<Preventative_Maintenance__c> getPaidReimbursements(SearchParams params){
		List<Preventative_Maintenance__c> returnList = new List<Preventative_Maintenance__c>();
		try {
			Set<Id> pmsToCheck = new Set<Id>();
			String serviceInterval = GC_CVA_Utilities.getSetting('Field', 'Type', 'GC_CVA_OpenIntervalsController');
			Date convertedStartDate, convertedEndDate;
			Map<String, Object> bindMap = new Map<String, Object>{
				'serviceInterval' => serviceInterval
			};
			List<String> conditions = new List<String>{
				'Type = :serviceInterval'
			};
			if(params.startDate==null && params.endDate==null){
				conditions.add('CVA_Reimbursement_Date__c != null');
			} else {
				if(params.startDate!=null){
					convertedStartDate = Date.valueOf(params.startDate);
					bindMap.put('convertedStartDate', convertedStartDate);
					conditions.add('CVA_Reimbursement_Date__c >= :convertedStartDate');
				}
				if(params.endDate!=null){
					convertedEndDate = Date.valueOf(params.endDate);
					bindMap.put('convertedEndDate', convertedEndDate);
					conditions.add('CVA_Reimbursement_Date__c <= :convertedEndDate');
				}
			}
			String queryString = 'SELECT Id, Preventative_Maintenance__c FROM Case WHERE ' + String.join(conditions, ' AND '); // user mode set in queryWithBinds + ' WITH USER_MODE ';
			for(Case c : (List<Case>) Database.queryWithBinds(queryString, bindMap, System.AccessLevel.USER_MODE)){
				if(c.Preventative_Maintenance__c!=null){
					pmsToCheck.add(c.Preventative_Maintenance__c);
				}
			}
			if(!pmsToCheck.isEmpty()){
				GC_CVA_ReportController.QueryHandler qh = new GC_CVA_ReportController.QueryHandler();
				returnList = qh.getPaidReimbursements(pmsToCheck);
			}
		} catch(Exception e){
			throw new AuraHandledException(e.getMessage());
		}
		return returnList;
	}

	private without sharing class QueryHandler{
		private Boolean isCvaUser = (Test.isRunningTest()) ? true : GC_CVA_Utilities.isCvaUser();
		private List<Preventative_Maintenance__c> getPaidReimbursements(Set<Id> pmsToCheck){
			List<Preventative_Maintenance__c> returnList = new List<Preventative_Maintenance__c>();
			String serviceInterval = GC_CVA_Utilities.getSetting('Field', 'Type', 'GC_CVA_OpenIntervalsController');
			if(isCvaUser && !pmsToCheck.isEmpty()){
				List<String> fieldsToQuery = new List<String>{
					'Asset__r.SerialNumber__c',
					'Asset__r.Contract_Number__r.Dealer_Code__c',
					'Dealer_Invoice_Number__c',
					'Completion_Date__c',
					'Reimbursement_Date__c',
					'Asset__r.Contract_Number__r.Name',
					'Asset__r.Contract_Number__r.Account__r.Name',
					'Supplier_Name__c',
					'Asset__r.Preventative_Maintenance__c',
					'Interval_Sequence__c',
					'Dealer_Invoice_Amount__c',
					'Asset__r.Agreement_Type__c',
					'Name',
					'Asset__r.Contract_Number_Formula__c',
					'Asset__r.Contract_Number__r.Dealer_Name__r.Name',
					'(SELECT Id, Dealer_Name__r.Name, Dealer_Code__c, Account.Name FROM Cases__r WHERE Type = :serviceInterval LIMIT 1)'
				};
				List<String> conditions = new List<String>{
					'Id IN :pmsToCheck'
				};
				Map<String, Object> bindMap = new Map<String, Object>{
					'serviceInterval' => serviceInterval,
					'pmsToCheck' => pmsToCheck
				};
				String queryString = 'SELECT ' + String.join(fieldsToQuery, ',') + ' FROM Preventative_Maintenance__c ' +
				' WHERE ' + String.join(conditions, ' AND ') + ' WITH SECURITY_ENFORCED ';
				returnList = (List<Preventative_Maintenance__c>) Database.queryWithBinds(queryString, bindMap, System.AccessLevel.SYSTEM_MODE);
			}
			return returnList;
		}
	}
	@AuraEnabled 
	public static List<Asset__c> getMachineConnectivityReport(SearchParams params){
		List<Asset__c> returnList = new List<Asset__c>();
		try{

			String active = 'ACTIVE';
			Datetime today = Datetime.now();
			Date convertedStartDate = today.addDays(-90).date(); // 90 days ago
			Date convertedEndDate = today.addDays(-60).date(); // 60 days ago
			List<String> fieldsToQuery = new List<String>{
				'SerialNumber__c',
				'Contract_Number__r.Dealer_Code__c',
				'Contract_Number__r.Dealer_Name__r.Name',
				'Contract_Number__r.Name',
				'Contract_Number__r.Account__r.Name',
				'Agreement_Type__c',
				'CVA_Connectivity_Device_Formula__c',
				'PL_Machine_Status_TimeStamp__c',
				'Location__c'
			};
			Map<String, Object> bindMap = new Map<String, Object>{
				'active' => active
			};
			List<String> conditions = new List<String>{
				'Contract_Number__r.CVA_Status__c = :active'
			};
			if(params.notReporting==true){
				conditions.add('PL_Machine_Status_TimeStamp__c > :convertedStartDate'); // more recent than 90 days
				conditions.add('PL_Machine_Status_TimeStamp__c <= :convertedEndDate'); // at least 60 days
				bindMap.put('convertedStartDate', convertedStartDate);
				bindMap.put('convertedEndDate', convertedEndDate);
			}
			String queryString = 'SELECT ' + String.join(fieldsToQuery, ',') + ' FROM Asset__c ' +
					' WHERE ' + String.join(conditions, ' AND '); // user mode set in queryWithBinds + ' WITH USER_MODE ';
			returnList = (List<Asset__c>) Database.queryWithBinds(queryString, bindMap, System.AccessLevel.USER_MODE);
		} catch(Exception e){
			throw new AuraHandledException(e.getMessage());
		}
		return returnList;
	}

	public inherited sharing class ReportSetting{
		@AuraEnabled public String id {get;set;}
		@AuraEnabled public String reportName {get;set;}
		@AuraEnabled public String helpText {get;set;}
		@AuraEnabled public String type {get;set;}
		@AuraEnabled public String exportFileName {get;set;}
		@AuraEnabled public Map<String, Object> filters {get;set;}
		@AuraEnabled public String sfReport {get;set;}

		public ReportSetting(GC_CVA_Report_Setting__mdt setting){
			this.id = setting.Id;
			this.reportName = System.Label.get('', setting.Report_Name_Label__c, '');
			String helpText;
			if(setting.Report_Info_Label__c!=null){
				helpText = System.Label.get('', setting.Report_Info_Label__c, '');
			}
			this.helpText = helpText;
			this.type = setting.Type__c;
			Map<String, Object> filters = new Map<String, Object>();
			if(setting.Filters__c!=null){
				filters = (Map<String, Object>) JSON.deserializeUntyped(setting.Filters__c);
			}
			this.filters = filters;
			this.exportFileName = setting.Export_File_Name__c;
		}
	}

	/* generic search parameters object -- add parameters here as needed for new reports */
	public inherited sharing class SearchParams{
		@AuraEnabled public String dealerId{get;set;}
		@AuraEnabled public String startDate{get;set;}
		@AuraEnabled public String endDate{get;set;}
		@AuraEnabled public Boolean isPending{get;set;}
		@AuraEnabled public Boolean notReporting{get;set;}
	}
}