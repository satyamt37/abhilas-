/**
 * class containing various utilities used in the CVA portion of MCF
 * 
 * @author Perficient
 * @date 7/20/2022
 */

public with sharing class GC_CVA_Utilities {
	
	public static final String MCF_CVA_OPERATOR = 'MCF_CVA_Operator';
	public static final String TEMP_SHARE_FAIL_INVALID_SOBJECT = 'Please provide a valid sObject name';
	public static final String TEMP_SHARE_FAIL_INVALID_RECTYPE = 'Please provide a valid record type developer name.';
	public static final String TEMP_SHARE_FAIL_INVALID_COUNTRY_FIELD = 'Please double-check your custom metadata record and provide a valid Country Field for this sObject.';
	public static final String TEMP_SHARE_FAIL_INVALID_SOURCE_DB_FIELD = 'Please double-check your custom metadata record and provide a valid Source Database Field for this sObject';
	public static final String DEFAULT_COUNTRY = 'US';

	/**
	 * method used to get a list of related settings stored as GC_CVA_Setting__mdt custom metadata
	 * 
	 * @param type - string representing the value of Type2__c
	 * @param subType = string representing the value of SubType__c
	 * @param apexClass - string representing the value of ApexClass__c
	 * @param countryCode - string - defaults to user country
	 * 
	 * @return List<String> - a list of Value__c values matching the type/class
	 * 
	*/
    public static List<String> getSettingList(String type, String subType, String apexClass){
		String countryCode = GC_Utility.getCountry();
		return getSettingList(type, subType, apexClass, countryCode);
	}

	@AuraEnabled(cacheable=true)
    public static List<String> getSettingList(String type, String subType, String apexClass, String countryCode){
		List<String> settingList = new List<String>();
		if(Test.isRunningTest()){
			countryCode = GC_CVA_TestUtilities.testCountry;
		}
		if(type!=null){
			for(GC_CVA_Setting__mdt setting : [
				SELECT Id, Type2__c, SubType__c, ApexClass__c, CountryCode__c, Value__c
				FROM GC_CVA_Setting__mdt WITH USER_MODE
			]){
				if(setting.Type2__c==type){
					if(setting.SubType__c==subType || (String.isBlank(subType) && String.isBlank(setting.SubType__c))){
						if(setting.ApexClass__c==apexClass || (String.isBlank(apexClass) && String.isBlank(setting.ApexClass__c))){
							if(setting.Type2__c!='Source Database' || setting.CountryCode__c==countryCode){
								settingList.add(setting.Value__c);
							}
						}
					}
				}
			}
		}
		return settingList;
	}

	/**
	 * method used to get a single setting stored as GC_CVA_Setting__mdt custom metadata
	 * 
	 * @param type - string representing the value of Type2__c
	 * @param subType = string representing the value of SubType__c
	 * @param apexClass - string representing the value of ApexClass__c
	 * @param countryCode - string - defaults to user country
	 * 
	 * @return String - the first instance of Value__c matching the type/class
	 * 
	*/
	public static String getSetting(String type, String subType, String apexClass){
		String countryCode = GC_Utility.getCountry();
		return getSetting(type, subType, apexClass, countryCode);
	}
	@AuraEnabled(cacheable=true) 
    public static String getSetting(String type, String subType, String apexClass, String countryCode){
		if(countryCode==null){
			countryCode = GC_Utility.getCountry();
		}
		String setting;
		if(type!=null){
			List<String> settingList = getSettingList(type, subType, apexClass, countryCode);
			if(settingList!=null && !settingList.isEmpty()){
				setting = settingList[0];
			}
		}
		return setting;
	}

	/**
	 * method used to get multiple settings stored as GC_CA_Setting__mdt custom metadata
	 * 
	 * @param customSettings - map of labels to GC_CVA_Utilities.CustomSetting objects
	 * 
	 * @return Map<String, List<String>> - a map of passed in labels to a list of custom setting values that match the criteria
	 *  
	 */
	@AuraEnabled(cacheable=true)
	public static List<string> getUsStates(){
		list<string> result = new list<string>();
		Schema.DescribeFieldResult fieldResult = Opportunity.GC_CVA_US_States__c.getDescribe();
		List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
		for (Schema.PicklistEntry p: ple){
			result.add(p.value);
		}
		return result;
	}

	@AuraEnabled(cacheable=true)
	public static Map<String, List<String>> getSettings(Map<String, GC_CVA_Utilities.CustomSetting> customSettings){
		Map<String, List<String>> returnMap = new Map<String, List<String>>();
		String countryCode = GC_Utility.getCountry();
		for(GC_CVA_Setting__mdt setting : GC_CVA_Setting__mdt.getAll().values()){
			for(String label : customSettings.keySet()){
				GC_CVA_Utilities.CustomSetting cs = customSettings.get(label);
				if(cs!=null){
					List<String> values = returnMap.get(label);
					if(values==null){
						values = new List<String>();
					}
					if(setting.Type2__c==cs.type){
						if(setting.SubType__c==cs.subType || (String.isBlank(cs.subType) && String.isBlank(setting.SubType__c))){
							if(setting.ApexClass__c==cs.apexClass || (String.isBlank(cs.apexClass) && String.isBlank(setting.ApexClass__c))){
								if(setting.Type2__c!='Source Database' || setting.CountryCode__c==countryCode){
									values.add(setting.Value__c);
								}
							}
						}
					}
					returnMap.put(label, values);
				}
			}
		}
		return returnMap;
	}

	/**
	 * method used to get a map of record type developer names to source DB values
	 * values are returned only for the logged-in user's country/portal country
	 * GC_CVA_Setting__mdt > Type__c = 'Source Database', SubType__c = RecordType.DeveloperName
	 * values without a SubType__c are mapped to '__NONE__'
	 * 
	 * @param apexClass - string representing the value of ApexClass__c (required)
	 * 
	 * @return Map<String, List<String>> - a map of record type developer names to a corresponding list of source DB values
	 * 
	*/
	public static Map<String, List<String>> getSourceDBMap(String apexClass){
		Map<String, List<String>> sourceDbMap = new Map<String, List<String>>();
		String countryCode = GC_Utility.getCountry();
		if(Test.isRunningTest()){
			countryCode = GC_CVA_TestUtilities.testCountry;
		}
		if(String.isNotBlank(apexClass)){
			for(GC_CVA_Setting__mdt setting : GC_CVA_Setting__mdt.getAll().values()){
				if(setting.Type2__c=='Source Database' && setting.ApexClass__c==apexClass && setting.CountryCode__c==countryCode){
					String recType = setting.SubType__c;
					if(String.isBlank(recType)){
						recType = '__NONE__';
					}
					List<String> settingList = sourceDbMap.get(recType);
					if(settingList==null){
						settingList = new List<String>();
					}
					if(!settingList.contains(setting.Value__c)){
						settingList.add(setting.Value__c);
					}
					sourceDbMap.put(recType, settingList);
				}
			}
		}
		return sourceDbMap;
	}

	public static Boolean isCvaUser(){
		GC_CVA_UserInfo ui = new GC_CVA_UserInfo();
		if(ui.isDealer || ui.isInternal){
			try{
				List<PermissionSetAssignment> psa = [
					SELECT Id FROM PermissionSetAssignment 
					WHERE PermissionSet.Name = :MCF_CVA_OPERATOR 
					AND AssigneeId = :UserInfo.getUserId()
					AND IsActive = true
					WITH SYSTEM_MODE
				];
				return psa!=null && !psa.isEmpty();
			} catch(Exception e){
				System.debug(e.getMessage());
				// not in permission set
			}
		}
		return false;
	}

	public static String createNewCase(CVACaseRecord parameters){
		try {
			Case newCase = new Case();
			String queueId = findCaseQueue(parameters.owner.replace('-', '_'));
			User u = [
				SELECT 
				Id, AccountId, FPD_Division__c, Country, 
				Portal_Country__c, FPD_Office__c, CurrencyIsoCode, IsPortalEnabled, Account.IsPartner
				FROM User
				WHERE Id =: UserInfo.getUserId()
                WITH USER_MODE
			];
			Boolean isDealer = u.IsPortalEnabled && u.AccountId!=null && u.Account.IsPartner;
			String userCountry = (u.Portal_Country__c!=null) ? u.Portal_Country__c : u.Country;
			if(userCountry!=null){
				if(userCountry.length()==2){
					userCountry = getCountryName(userCountry);
				}
			}
            newCase = new Case(
				Origin = (parameters.origin!=null) ? parameters.origin : 'Portal', 
				Status = (parameters.status!=null) ? parameters.status : 'Open',
				Reason = (parameters.reason!=null) ? parameters.reason : 'New',
				Subject = parameters.subject, 
				Description = parameters.description, 
				Type = parameters.caseType, 
				OwnerId = queueId,
				Sub_Type__c = parameters.subType, 
				Office__c = 'NABC', 
				Business_Division__c = 'Customer Relations',
				AccountId = (parameters.accountId!=null) ? parameters.accountId : u.AccountId,
				Country__c = userCountry,
				CurrencyISOCode = u.CurrencyISOCode,
				FPD_Division__c = u.FPD_Division__c,
				FPD_Office__c = u.FPD_Office__c,
				Dealer_Name__c = (parameters.dealerId!=null) ? parameters.dealerId : (isDealer) ? u.AccountId : null,
				Priority = (parameters.priority!=null) ? parameters.priority : 'Medium',
				ParentId = parameters.parentId
			);
			if(parameters.recordTypeId!=null){
				newCase.RecordTypeId = parameters.recordTypeId;
			}
            /* running save in system mode so we don't have to give dealers more access than they need to fields that are needed for the case */
			saveCvaCase scc = new saveCvaCase();
			scc.saveCase(newCase);
            return 'Success';
        } catch (Exception e) {
			System.debug('case creation failed :::: ' + e.getMessage());
			System.debug('case creation failed :::: ' + e.getLineNumber());
            return 'Failed';
        }
	}

	private without sharing class saveCvaCase{
		private void saveCase(Case newCase){
			SecureSave ssv = new SecureSave(AccessLevel.SYSTEM_MODE);
			ssv.doInsert(newCase);

            // We are defaulting the FPD_Division__c to CFAS for CVA cases
            // Performing an update here and not in the insert method to avoid any overwrite that the insert trigger may do
            try {
                newCase.FPD_Division__c = 'CFAS';
                ssv.doUpdate(newCase);
            } catch(Exception e){
                System.debug('error on GC_CVA_Utilities' + e.getMessage());
            }
		}
	}

	public static String findCaseQueue(string Owner) {
        System.debug('Owner==> '+Owner);
        String queueId;
		try {
			Group groupRec = [
				SELECT g.Email, g.Type, g.OwnerId, g.Name, g.Id, g.DeveloperName 
				FROM Group g 
				WHERE type = 'Queue' AND g.DeveloperName = :Owner
				WITH SYSTEM_MODE
			];
            System.debug('groupRec '+groupRec);
			queueId = groupRec.Id;
		} catch(Exception e){
			queueId = null;
		}
		return queueId;
    }

	/**
	 * method used to return the value for a given field from the logged-in user's TA_Country__c record
	 * @param fieldName - string
	 * @return the value of the passed in field
	*/
/*
	@AuraEnabled( cacheable = true) 
	public static Object getCountrySetting(String fieldName){
		Object returnObj;
		String country = GC_Utility.currentUserCountry;
		Map<String, Schema.SObjectField> fldObjMap = Schema.SObjectType.TA_Country__c.fields.getMap();
		Schema.SObjectField field = fldObjMap.get(fieldName);
		if(field!=null && country!=null){
			country = String.escapeSingleQuotes(country);
			String query =  ' SELECT Id, ' + field.getDescribe().getName() + ' FROM TA_Country__c ' + 
							' WHERE Country_Code__c = :country OR Name = :country WITH USER_MODE LIMIT 1';
			try {
				TA_Country__c record = (TA_Country__c) Database.query(query);
				returnObj = record.get(field.getDescribe().getName());
			} catch(Exception e){
				System.debug(e.getMessage());
			}
		}
		return returnObj;
	}*/

	@AuraEnabled( cacheable = true) 
	public static String getCFASShippingNumber(){
		String returnObj;
		String country = GC_Utility.currentUserCountry;
		if(country!=null){
			country = String.escapeSingleQuotes(country);
			try {
				TA_Country__c record = [SELECT Id,CFAS_Shipping_Number__c  FROM TA_Country__c WHERE Country_Code__c = :country OR Name = :country WITH USER_MODE LIMIT 1];
				returnObj = record.CFAS_Shipping_Number__c;
			} catch(Exception e){
				System.debug(e.getMessage());
			}
		}
		return returnObj;
	}

    
    
	/**
	 * method and subclass used to get dealer-related user information for the CVA portion of MCF
	 * 
	 * @return custom object containing dealerId (Id), dealerName (String), and isDealer (boolean)
	 * 
	*/
	@AuraEnabled( cacheable = true )
    public static GC_CVA_UserInfo getUserInfo() {
        return new GC_CVA_UserInfo();
    }

	public inherited sharing class GC_CVA_UserInfo{
		@AuraEnabled 
		public Id dealerId;
		@AuraEnabled 
		public String dealerName;
		@AuraEnabled
		public String dealerCode;
		@AuraEnabled 
		public Boolean isDealer;
		@AuraEnabled 
		public Boolean isInternal;
		GC_CVA_UserInfo(){
            User curUser;
            Boolean fullSearch = false;
            this.isDealer = false;
            this.isInternal = false;
            try{
                curUser = [
                    SELECT Id, IsPortalEnabled, AccountId, Account.IsPartner, Account.Name, Account.Dealer_Code_del__c 
                    FROM User WHERE Id = :UserInfo.getUserId() WITH USER_MODE
                ];
                fullSearch = true;
            } catch(Exception e){
                try{
                    curUser = [
                        SELECT Id, IsPortalEnabled, AccountId, Account.IsPartner 
                        FROM User WHERE Id = :UserInfo.getUserId() WITH USER_MODE
                    ];
                } catch(Exception ex){
                    this.isDealer = false;
                	this.isInternal = false;
                }
            }
            if(curUser!=null){
                this.isDealer = curUser.IsPortalEnabled && curUser.AccountId!=null && curUser.Account.IsPartner;
                this.isInternal = ! this.isDealer && UserInfo.getUserType()=='Standard';
                if(this.isDealer && fullSearch){
                    this.dealerId = curUser.AccountId;
                    this.dealerName = curUser.Account.Name;
                    this.dealerCode = curUser.Account.Dealer_Code_del__c;
                }
            }
		}
	}

	public inherited sharing class CVACaseRecord {
    	public String subject; 
		public String status; 
		public String caseType; 
		public String subType; 
		public String description; 
		public String owner; 
		public String recordTypeId;
		public String parentId;
		public String reason;
		public String origin = 'Portal';
		public String priority = 'Medium';
		public String dealerId;
		public String accountId;
	}


	/** returns a properly formatted value based on the passed in SFDC field type
	 * 
	 * @param fieldType - string lowercase value of field.getType().name().toLowerCase()
	 * @param value - the string value that needs to be converted
	 * 
	 * @return generic object with the field value
	 */
	
	public static Object getSfdcValue(String fieldType, String value){
		Object nullValue = null;
		List<String> stringTypes = new List<String>{
			'email', 
			'phone',
			'textarea',
			'picklist',
			'string',
			'id',
			'reference',
			'url'
		};

		if(stringTypes.contains(fieldType)){
			return value;
		}

		/**
		 * double-based field types
		 */
		List<String> doubleTypes = new List<String>{
			'double',
			'currency',
			'percent',
			'decimal'
		};
		Double doubleValue;
		if(doubleTypes.contains(fieldType)){
			try{
				doubleValue = Double.valueOf(value);
			} catch(Exception e){
				doubleValue = null;
			}
			return doubleValue;
		}

		Integer integerValue;
		if(fieldType=='integer'){
			try{
				integerValue = Integer.valueOf(value);
			} catch(Exception e){
				integerValue = null;
			}
			return integerValue;
		}

		Boolean booleanValue;
		if(fieldType=='boolean'){
			if(value == 'true' || value == '1'){
				booleanValue = true;
			} else if(value == 'false' || value == '0'){
				booleanValue = false;
			}
			return booleanValue;
		}

		Pattern validTimeStamp = Pattern.compile('^2((019)|(0[2-9][0-9])|([1-9][0-9]{2}))-((0[1-9])|(1[0-2]))-((0[1-9])|([1-2][0-9])|(3[0-1]))(T| )(([0-1][0-9])|(2[0-3])):[0-5][0-9]:[0-5][0-9](.){0,}');
        Pattern validDateStamp = Pattern.compile('^2((019)|(0[2-9][0-9])|([1-9][0-9]{2}))-((0[1-9])|(1[0-2]))-((0[1-9])|([1-2][0-9])|(3[0-1]))$');
		Date dateValue;
		
		if(fieldType=='date'){
			if( validDateStamp.matcher(value).matches() || validTimeStamp.matcher(value).matches() ) {
				try{
					dateValue = Date.valueOf(value.replace('T', ' '));
				} catch(Exception e){
					dateValue = null;
				}
			} 
			if(dateValue==null) {
				try{
					dateValue = Date.parse(value);
				} catch(Exception e){
					dateValue = null;
				}
			}
			return dateValue;
		}
		
		Datetime dateTimeValue;
		if(fieldType=='datetime'){
			if( validTimeStamp.matcher(value).matches() ) {
				try{
					dateTimeValue = Datetime.valueOf(value.replace('T', ' '));
				} catch(Exception e){
					dateTimeValue = null;
				}
			} else if( validDateStamp.matcher(value).matches() ){
				try{
					dateTimeValue = Datetime.valueOf(value + ' 00:00:00');
				} catch(Exception e){
					dateTimeValue = null;
				}
			}
			if(dateTimeValue==null){
				try{
					dateTimeValue = Datetime.parse(value);
				} catch(Exception e){
					try {
						dateValue = Date.parse(value);
						if(dateValue!=null){
							dateTimeValue = Datetime.newInstance(dateValue, Time.newInstance(0,0,0,0));
						}
					} catch(Exception ex){
						dateTimeValue = null;
					}
				}
			}
			return dateTimeValue;
		}
		return nullValue;
	}


	/**
	 * generates a conditional formatted for SOQL
	 * 
	 * @param fieldName - the API name of the Salesforce field
	 * @param fieldType - lowercase string representing field.getType().name().toLowerCase()
	 * @param value - string representation of the value to be converted
	 * 
	 */
	public static String generateConditional(String fieldName, String fieldType, String value){
		String conditional;
		if(String.isNotBlank(value)){
			Object fieldValue = getSfdcValue(fieldType, value);
			if(fieldValue!=null){
				if(fieldValue instanceOf String){
					conditional = fieldName + '= \'' + String.escapeSingleQuotes((String) fieldValue) + '\'';
				}
				else {
					conditional = fieldName + ' = ' + JSON.serialize(fieldValue).replace('"', '');
				}
			}
		}
		return conditional;
	}


	/**
	 * method for determining if the current org is a sandbox
	 */

	public static Boolean isSandbox(){
		return [SELECT IsSandbox FROM Organization LIMIT 1].IsSandbox;
	}

	@AuraEnabled
	public static Boolean isFeatureActive(String featureName){
		Boolean returnValue = false;
		try {
			GC_CVA_Feature_Active__c setting = GC_CVA_Feature_Active__c.getInstance(featureName);
			returnValue = setting!=null && setting.Active__c==true && (setting.Effective_Date__c <= Date.today() || setting.Effective_Date__c == null);
		} catch (Exception e) {
			System.debug(e.getMessage());
			System.debug(e.getLineNumber());
		}
		return returnValue;
	}

    @AuraEnabled
    public static Map<String, Boolean> areFeaturesActive(List<String> featureNames){
        Map<String, Boolean> returnMap = new Map<String, Boolean>();
        try {
            for(String featureName : featureNames){
                returnMap.put(featureName, isFeatureActive(featureName));
            }
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
        return returnMap;
    }
    
	/**	generates the conditional part of a query string and bind map for querying an object where temporary sharing is required
		based on custom metadata records stored in GC_CVA_Temporary_Share__mdt 
		used to limit the scope of 'without sharing' queries 

		@param sObjectName - API name of the sObject to be queried (stored as sObject__c in the metadata)
		@param recordType - developer name of the record type in the custom metadata (stored as RecordType__c in the metadata - can be null)

		@return tempShare - a GC_CVA_Utilities.TemporaryShare object containing the subquery and bind map
	*/

	public static TemporaryShare getTemporaryShare(String sObjectName, String recordType){
		String countryCode = GC_Utility.getCountry();
		TemporaryShare returnValue = new TemporaryShare();
		try{
			Map<String, Schema.SObjectType> sObjectMap = Schema.getGlobalDescribe();
			Schema.SObjectType sObjType = sObjectMap.get(sObjectName);
			if(sObjType==null){
				throw new GC_CVA_Exception(TEMP_SHARE_FAIL_INVALID_SOBJECT);
			}
			if(recordType!=null){
				Schema.RecordTypeInfo recType = sObjType.getDescribe().getRecordTypeInfosByDeveloperName().get(recordType);
				if(recType==null){
					throw new GC_CVA_Exception(TEMP_SHARE_FAIL_INVALID_RECTYPE);
				}
			}
			Map<String, Schema.SObjectField> fields = sObjType.getDescribe().fields.getMap();
			for(GC_CVA_Temporary_Share__mdt record : [
				SELECT Id, sObject__c, RecordType__c, Country__c, Country_Field__c, Source_Database__c, Source_Database_Field__c
				FROM GC_CVA_Temporary_Share__mdt
				WHERE sObject__c = :sObjectName AND RecordType__c = :recordType WITH USER_MODE
			]){
				if(record.Country__c==countryCode || record.Country__c==null){
					if(record.Country__c!=null){
						if(record.Country_Field__c==null || ! fields.containsKey(record.Country_Field__c.toLowerCase())){
							throw new GC_CVA_Exception(TEMP_SHARE_FAIL_INVALID_COUNTRY_FIELD);
						}
						returnValue.bindMap.put(record.Country_Field__c, new Set<Object>{record.Country__c});
						returnValue.countries.add(record.Country__c);
					}
					if(record.Source_Database__c!=null){
						if(record.Source_Database_Field__c==null || ! fields.containsKey(record.Source_Database_Field__c.toLowerCase())){
							throw new GC_CVA_Exception(TEMP_SHARE_FAIL_INVALID_SOURCE_DB_FIELD);
						}
						Set<Object> values = (Set<Object>) returnValue.bindMap.get(record.Source_Database_Field__c);
						if(values==null){
							values = new Set<Object>();
						}
						values.add(record.Source_Database__c);
						returnValue.sourceDBs.add(record.Source_Database__c);
						returnValue.bindMap.put(record.Source_Database_Field__c, values);
					}
				}
			}
			String andPart = '';
			String orPart = '';
			Integer i = 0;
			for(String key : returnValue.bindMap.keySet()){
				Set<Object> values = (Set<Object>) returnValue.bindMap.get(key);
				List<Object> valList = new List<Object>();
				valList.addAll(values);
				if(valList.size()==1){
					returnValue.bindMap.put(key, valList[0]);
					returnValue.subquery += andPart + key + ' = :' + key;
				} else if(valList.size()>1){
					// need to split these into separate parameters since Database.queryWithBinds doesn't support 'IN'
					i = 0;
					orPart = '';
					returnValue.subquery += andPart + '(';
					for(Object value : valList){
						String newkey = key + String.valueOf(i);
						returnValue.bindMap.put(newkey, value);
						returnValue.subquery += orPart + key + ' = :' + newkey; 
						i+=1;
						orPart = ' OR ';
					}
					returnValue.subquery += ')';
					returnValue.bindMap.remove(key);
				}
				andPart = ' AND ';
			}
		} catch(Exception e){
			throw e;
		}
		return returnValue;
	}

	public static String getUserCountry(String userId){
		if(userId==null){
			userId = UserInfo.getUserId();
		}
		/* get country settings*/
		User curUser = [SELECT Id, Country, Country__c, Portal_Country__c FROM User WHERE Id = :userId WITH USER_MODE];
		String country = (curUser.Portal_Country__c!=null) ? curUser.Portal_Country__c : 
		((curUser.Country__c!=null) ? curUser.Country__c : curUser.Country);
		if(country==null){
			country = DEFAULT_COUNTRY;
		}
		return country;
	}
    
    public static String getCountryName(String countryCode) {
        return [SELECT Name FROM TA_Country__c WHERE Country_Code__c = :countryCode WITH USER_MODE LIMIT 1].Name;
    }

	public inherited sharing class TemporaryShare{
		public Map<String, Object> bindMap;
		public String subquery;
		public Set<String> countries;
		public Set<String> sourceDBs;
		public TemporaryShare(){
			this.bindMap = new Map<String, Object>();
			this.subquery = '';
			this.countries = new Set<String>();
			this.sourceDBs = new Set<String>();
		}
	}

	// class for handling insert, update, and upsert DML operations securely 
	// with enforcement of user field-level access and CRUD
	// but with the option to also save in system mode for instances where that's deemed necessary

	public inherited sharing class SecureSave{
		private System.AccessLevel level = System.AccessLevel.USER_MODE;
		private System.SObjectAccessDecision securityDecision;

		public SecureSave(){}

		public SecureSave(System.AccessLevel level){
			if(level==System.AccessLevel.SYSTEM_MODE){
				this.level = level;
			}
		}

		public List<Database.SaveResult> doInsert(Object obj){
			List<Database.SaveResult> results;
			List<sObject> records = this.getRecords(obj);
			if(records!=null && !records.isEmpty()){
                if(this.level==System.AccessLevel.USER_MODE){
                    System.debug('this.level'+ this.level);
					this.securityDecision = Security.stripInaccessible(System.AccessType.CREATABLE, records);
					records = this.securityDecision.getRecords();
					System.debug('stripped fields ::: ' + this.securityDecision.getRemovedFields());
				}
                System.debug('records'+ records);
                System.debug('this.level'+ this.level);
				results = Database.insert(records, this.level);
			}
			return results;
		}

		public List<Database.SaveResult> doUpdate(Object obj){
			List<Database.SaveResult> results;
			List<sObject> records = this.getRecords(obj);
			System.debug('records ::: ' + records);
			for(sObject obj1 : records) {
				System.debug(obj1);
			}

			if(records!=null && !records.isEmpty()){
				if(this.level==System.AccessLevel.USER_MODE){
					this.securityDecision = Security.stripInaccessible(System.AccessType.UPDATABLE, records);
					records = this.securityDecision.getRecords();
					System.debug('stripped fields ::: ' + this.securityDecision.getRemovedFields());
				}
				results = Database.update(records, this.level);
			}
			return results;
		}

		public List<Database.UpsertResult> doUpsert(Object obj){
			List<Database.UpsertResult> results;
			List<sObject> records = this.getRecords(obj);
			if(records!=null && !records.isEmpty()){
				if(this.level==System.AccessLevel.USER_MODE){
					this.securityDecision = Security.stripInaccessible(System.AccessType.UPSERTABLE, records);
					records = this.securityDecision.getRecords();
					System.debug('stripped fields ::: ' + this.securityDecision.getRemovedFields());
				}
				results = Database.upsert(records, this.level);
			}
			return results;
		}

		private List<sObject> getRecords(Object obj){
			List<sObject> records;
			try{
				records = (List<sObject>) obj;
			} catch(Exception e){
				try{
					records = new List<sObject>{(sObject) obj};
				} catch(Exception ex){
					// obj is not a valid sObject or sObject list
				}
			}
			return records;
		}
	}
	public inherited sharing class CustomSetting{
		@AuraEnabled public String type{get;set;}
		@AuraEnabled public String subType{get;set;}
		@AuraEnabled public String apexClass{get;set;}
		@AuraEnabled public String countryCode{get;set;}

		public CustomSetting(){}
		public CustomSetting(String type, String subType, String apexClass){
			this.type = type;
			this.subType = subType;
			this.apexClass = apexClass;
		}
	}
	public inherited sharing class GC_CVA_Exception extends Exception{}
}