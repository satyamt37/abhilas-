global class CVA_ServiceIntervalCaseExpirationBatch implements Database.Batchable<SObject>, Database.Stateful {
	public Integer maxBatchSize;
	public Boolean forceRedo = false;
	public Map<String, List<Object>> conditionals;
	public Map<String, Object> newValues;

	global CVA_ServiceIntervalCaseExpirationBatch() {
		this.conditionals = new Map<String, List<Object>>(); 
		this.newValues = new Map<String, Object>();
		Map<String, Schema.SObjectField> fieldMap = Schema.SObjectType.Case.fields.getMap();
		for(CVA_ServiceIntervalCaseExpirationSetting__mdt rec : CVA_ServiceIntervalCaseExpirationSetting__mdt.getAll().values()){
			if(rec.Type__c=='Conditional' && rec.Field__c!=null && rec.Value__c!=null){
				List<Object> values = this.conditionals.get(rec.Field__c);
				if(values==null){
					values = new List<Object>();
				}
				Schema.SObjectField field = fieldMap.get(rec.Field__c.toLowerCase());
				if(field!=null){
					String fieldType = field.getDescribe().getType().name().toLowerCase();
					Object fieldValue = GC_CVA_Utilities.getSfdcValue(fieldType, rec.Value__c);
					if(fieldValue!=null){
						if(fieldValue instanceOf String){
							values.add('\'' + String.escapeSingleQuotes((String) fieldValue) + '\'');
						} else {
							values.add(JSON.serialize(fieldValue).replace('"', ''));
						}
						this.conditionals.put(rec.Field__c, values);
					}
				}
			} else if(rec.Type__c=='NewValue' && rec.Field__c!=null && rec.Value__c!=null){
				Schema.SObjectField field = fieldMap.get(rec.Field__c.toLowerCase());
				if(field!=null){
					String fieldType = field.getDescribe().getType().name().toLowerCase();
					Object fieldValue = GC_CVA_Utilities.getSfdcValue(fieldType, rec.Value__c);
					if(fieldValue!=null){
						this.newValues.put(rec.Field__c, fieldValue);
					}
				}
			} else if(rec.Type__c=='Setting') {
				if(rec.DeveloperName=='MaxBatchSize'){
					this.maxBatchSize = Integer.valueOf(rec.Value__c);
				}
			}
		}
	}
    global Database.QueryLocator start(Database.BatchableContext BC){
		String query = 	' SELECT Id, Type, CVA_Interval_Expiration_Date__c, Source_Database__c, Status, CVA_Interval__c ' +
						' FROM Case WHERE CVA_Interval_Expiration_Date__c <= TODAY AND CVA_Reimbursement_Status__c = NULL';
		if(! this.conditionals.isEmpty()){
			for(String fieldName : this.conditionals.keySet()){
				List<Object> conditions = this.conditionals.get(fieldName);
				if(conditions!=null && !conditions.isEmpty()){
					query += ' AND ' + fieldName + ' IN (' + String.join(conditions, ',') + ')';
				}
			}
		}
        return Database.getQueryLocator(query);
    }
    
    global void execute(Database.BatchableContext BC, List<Case> scope){
        if(!scope.isEmpty() && scope.size()<=this.maxBatchSize && !this.forceRedo) {
			if(this.newValues!=null && !this.newValues.isEmpty()){
				for(Case obj : scope) {
					for(String fieldName : this.newValues.keySet()){
						Object fieldValue = this.newValues.get(fieldName);
						if(fieldValue!=null){
							obj.put(fieldName, fieldValue);
						}
					}
				}
				Database.update(scope, false);
			}
        } else if(scope.size()>this.maxBatchSize){
			this.forceRedo = true;
		}
    }
    
    global void finish(Database.BatchableContext BC){
		if(this.forceRedo){
			CVA_ServiceIntervalCaseExpirationBatch redoBatch = new CVA_ServiceIntervalCaseExpirationBatch();
			Database.executeBatch(redoBatch, this.maxBatchSize);
		}
	}
}