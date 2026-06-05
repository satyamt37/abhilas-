//Author: Brian Beaird
//Description: Class for general reusable admin methods

public with sharing class AdminUtility {
	public static string locale;
	public static final string hourlyCron = '0 00 0-23 * * ?';
	public static final string hourlyMonitorCron = '0 30 0-23 * * ?';
	public static final string dailyCron = '0 0 07 ? * SUN-SAT';
	//Seconds Minutes Hours Day_of_month Month Day_of_week optional_year 
	 
	public static void wait(Integer millisec) {
    
        if(millisec == null || millisec < 0) {
          millisec = 0;
        }
          
        Long startTime = DateTime.now().getTime();
        Long finishTime = DateTime.now().getTime();
        while ((finishTime - startTime) < millisec) {
            finishTime = DateTime.now().getTime();
        }
    }									   
	
	
	/*Gets environment by looking up the username.  While somewhat of a hack, it is the most reliable method*/
	public static string getEnvironmentByUser(){
		string envName = '';
		string userName = userinfo.getUserName();			
		integer endIndex = userName.lastIndexOf('.');
		envName = userName.substring(endIndex+1, userName.length());
		if (envName == 'com'){
			return 'prod';
		}
		else{
			return envName;
		}			
	}
	
	/*Gets environment by looking up the value in the custom setting
	 Since this setting gets overwritten after refreshes, this method is potentially less
	 reliable than getEnvironmentByUser, although it should automatically be sync'd by the scheduler*/	
	public static string getEnvironmentByCustomSetting(){		
        
        //Figure out what environment we're sending from by using the custom setting
		VisionLink_Properties__c envProp = VisionLink_Properties__c.getInstance('Environment');
        string envName = envProp.text_value__c;
        return envName;
	}
	
	public static boolean isProd(){
		string env = getEnvironmentByUser();
		return (env == 'prod');
	}
	
	public static list<crontrigger> getHourlyScheduler(){
		return [select id from crontrigger where cronexpression = :hourlyCron ];
	}
	
	public static list<crontrigger> getMonitorScheduler(){
		return [select id from crontrigger where cronexpression = :hourlyMonitorCron];
	}
	
	public static list<crontrigger> getDailyScheduler(){
		return [select id from crontrigger where cronexpression = :dailyCron];
	}
	
	public static void resetRefresh(){
		//First, kill the visionlink scheduled job
		//Search by cron expression to get id
		system.debug('Killing scheduler.');
		for (crontrigger cron : getHourlyScheduler()){
			system.debug('Killing hourly job id: ' + cron.id);
			system.abortJob(cron.id);
		}
		
		for (crontrigger cron : getDailyScheduler()){
			system.debug('Killing daily job id: ' + cron.id);
			system.abortJob(cron.id);
		}
		
		//Correctly populate the environment custom setting
		system.debug('Populating custom setting environment.');
		VisionLink_Properties__c envProp = VisionLink_Properties__c.getInstance('Environment');  
		string env = getEnvironmentByUser();
		envProp.text_value__c = env.toUpperCase();
		update  envProp;
		
		//Change the WPS setting to Dev
		system.debug('Changing WPS URL to Dev.');
		Admin_Setting__c wpsProp = Admin_Setting__c.getInstance('WPS URL');
		if (wpsProp != null){
			wpsProp.text_value__c = 'https://fpdwsdev.cat.com/';
			update  wpsProp;
		}
	}
	
	
	/*Populate FederationId based on username. The Train sandbox uses this value for Single Sign-On*/
	public static void populateFederationIds(){
		
		list<user> userList = new list<user>();
		list<user> usersToUpdate = new list<user>();
		//Limit the list for testing so it doesn't take forever
		if (Test.isRunningTest()){
			userList = [select id, firstname, lastname, username from user where lastName = 'tester' WITH USER_MODE];
		}
		else{
			userList = [select id, firstname, lastname, username from user where isactive = true WITH USER_MODE];
		}
		
		
		for (user u : userList){

			//Split into first and last name
			List<string> names = u.username.split('\\.');
	
			//Strip off trailing environment name if applicable
			if (names[names.size()-1] != 'com'){
				names.remove(names.size()-1);
			}
			 
			//Only deal with names that fit the pattern <fname>.<lname>@cat.com
			if (names.size() == 3){
	
				//Get the first character of first name
				string fNameBegin = names[0].substring(0,1);
		
				//Strip off the first character of last name
				string lNameBegin = names[1].substring(0,1);
		
				//Assemble final FederationID
				string fedId = fNameBegin.toUpperCase() + names[0].substring(1) + '.' + lNameBegin.toUpperCase()  + names[1].substring(1) + '.' + names[2];
		
				u.FederationIdentifier = fedId;
				usersToUpdate.add(u);
			}
		}
		update  usersToUpdate;
	}
	
	
	public static List<SelectOption> getAllStates()
    {
        List<SelectOption> options = new List<SelectOption>();
        
           options.add(new SelectOption('None','Select One'));
           options.add(new SelectOption('ALABAMA','ALABAMA'));
           options.add(new SelectOption('ALASKA','ALASKA'));
           options.add(new SelectOption('ARIZONA','ARIZONA'));      
           options.add(new SelectOption('ARKANSAS','ARKANSAS'));
           options.add(new SelectOption('CALIFORNIA','CALIFORNIA'));
           options.add(new SelectOption('COLORADO','COLORADO'));
           options.add(new SelectOption('CONNECTICUT','CONNECTICUT'));
           options.add(new SelectOption('DELAWARE','DELAWARE'));
           options.add(new SelectOption('FLORIDA','FLORIDA'));
           options.add(new SelectOption('GEORGIA','GEORGIA'));
           options.add(new SelectOption('HAWAII','HAWAII'));
           options.add(new SelectOption('IDAHO','IDAHO'));
           options.add(new SelectOption('ILLINOIS','ILLINOIS'));
           options.add(new SelectOption('INDIANA','INDIANA'));
           options.add(new SelectOption('IOWA','IOWA'));
           options.add(new SelectOption('KANSAS','KANSAS'));
           options.add(new SelectOption('KENTUCKY','KENTUCKY'));
           options.add(new SelectOption('LOUISIANA','LOUISIANA'));
           options.add(new SelectOption('MAINE','MAINE'));
           options.add(new SelectOption('MARYLAND','MARYLAND'));          
           options.add(new SelectOption('MASSACHUSETTS','MASSACHUSETTS'));           
           options.add(new SelectOption('MICHIGAN','MICHIGAN'));
           options.add(new SelectOption('MINNESOTA','MINNESOTA'));
           options.add(new SelectOption('MISSISSIPPI','MISSISSIPPI'));
           options.add(new SelectOption('MISSOURI','MISSOURI'));
           options.add(new SelectOption('MONTANA','MONTANA'));          
           options.add(new SelectOption('NEBRASKA','NEBRASKA'));
           options.add(new SelectOption('NEVADA','NEVADA'));
           options.add(new SelectOption('NEW HAMPSHIRE','NEW HAMPSHIRE'));
           options.add(new SelectOption('NEW JERSEY','NEW JERSEY'));
           options.add(new SelectOption('NEW MEXICO','NEW MEXICO'));
           options.add(new SelectOption('NEW YORK','NEW YORK'));
           options.add(new SelectOption('NORTH CAROLINA','NORTH CAROLINA'));
           options.add(new SelectOption('NORTH DAKOTA','NORTH DAKOTA'));
           options.add(new SelectOption('OHIO','OHIO'));    
           options.add(new SelectOption('OKLAHOMA','OKLAHOMA'));
           options.add(new SelectOption('OREGON','OREGON'));
           options.add(new SelectOption('PENNSYLVANIA','PENNSYLVANIA'));
           options.add(new SelectOption('RHODE ISLAND','RHODE ISLAND'));
           options.add(new SelectOption('SOUTH CAROLINA','SOUTH CAROLINA'));
           options.add(new SelectOption('SOUTH DAKOTA','SOUTH DAKOTA'));
           options.add(new SelectOption('TENNESSEE','TENNESSEE'));
           options.add(new SelectOption('TEXAS','TEXAS'));
           options.add(new SelectOption('UTAH','UTAH'));
           options.add(new SelectOption('VERMONT','VERMONT'));
           options.add(new SelectOption('VIRGINIA','VIRGINIA'));
           options.add(new SelectOption('WASHINGTON','WASHINGTON'));
           options.add(new SelectOption('WASHINGTON DC','WASHINGTON DC'));
           options.add(new SelectOption('WEST VIRGINIA','WEST VIRGINIA'));
           options.add(new SelectOption('WISCONSIN','WISCONSIN'));
           options.add(new SelectOption('WYOMING','WYOMING'));
        
        return options;
    }
    
   public static List<SelectOption> getAllStatesAbbrev(String country){
        if (country.equals('CA')){
        	return getAllStatesAbbrevCA();
        } else {
        	return getAllStatesAbbrev();
        }
   }

   public static List<SelectOption> getAllStatesAbbrevCA(){
   		locale = GC_Utility.getLocale();
    		
        List<SelectOption> options = new List<SelectOption>();
        if(locale.contains('fr')){
        	options.add(new SelectOption('None','Sélectionnez un'));
        	options.add(new SelectOption('AB','Alberta'));
        	options.add(new SelectOption('BC','Colombie-Britannique'));
        	options.add(new SelectOption('MB','Manitoba'));
        	options.add(new SelectOption('NB','Nouveau-Brunswick'));
        	options.add(new SelectOption('NL','Terre-Neuve-et-Labrador'));
        	options.add(new SelectOption('NT','Territoires-du-Nord-Ouest'));
        	options.add(new SelectOption('NS','Nouvelle-Écosse'));
        	options.add(new SelectOption('NU','Nunavut'));
        	options.add(new SelectOption('ON','Ontario'));
        	options.add(new SelectOption('PE','Île-du-Prince-Édouard'));
        	options.add(new SelectOption('QC','Québec'));
        	options.add(new SelectOption('SK','Saskatchewan'));
        	options.add(new SelectOption('YT','Yukon'));
        }
        else{
        	options.add(new SelectOption('None','Select One'));
        	options.add(new SelectOption('AB','Alberta'));
        	options.add(new SelectOption('BC','British Columbia'));
        	options.add(new SelectOption('MB','Manitoba'));
        	options.add(new SelectOption('NB','New Brunswick'));
        	options.add(new SelectOption('NL','Newfoundland and Labrador'));
        	options.add(new SelectOption('NT','Northwest Territories'));
        	options.add(new SelectOption('NS','Nova Scotia'));
        	options.add(new SelectOption('NU','Nunavut'));
        	options.add(new SelectOption('ON','Ontario'));
        	options.add(new SelectOption('PE','Prince Edward Island'));
        	options.add(new SelectOption('QC','Quebec'));
        	options.add(new SelectOption('SK','Saskatchewan'));
        	options.add(new SelectOption('YT','Yukon'));
        }

   		return options;
   }
    
    public static List<SelectOption> getAllStatesAbbrev()
    {
        List<SelectOption> options = new List<SelectOption>();
        
           options.add(new SelectOption('None','Select One'));
           options.add(new SelectOption('AL','AL'));
           options.add(new SelectOption('AK','AK'));
           options.add(new SelectOption('AZ','AZ'));      
           options.add(new SelectOption('AR','AR'));
           options.add(new SelectOption('CA','CA'));
           options.add(new SelectOption('CO','CO'));
           options.add(new SelectOption('CT','CT'));
           options.add(new SelectOption('DE','DE'));
           options.add(new SelectOption('FL','FL'));
           options.add(new SelectOption('GA','GA'));
           options.add(new SelectOption('HI','HI'));
           options.add(new SelectOption('ID','ID'));
           options.add(new SelectOption('IL','IL'));
           options.add(new SelectOption('IN','IN'));
           options.add(new SelectOption('IA','IA'));
           options.add(new SelectOption('KS','KS'));
           options.add(new SelectOption('KY','KY'));
           options.add(new SelectOption('LA','LA'));
           options.add(new SelectOption('ME','ME'));
           options.add(new SelectOption('MD','MD'));          
           options.add(new SelectOption('MA','MA'));           
           options.add(new SelectOption('MI','MI'));
           options.add(new SelectOption('MN','MN'));
           options.add(new SelectOption('MS','MS'));
           options.add(new SelectOption('MO','MO'));
           options.add(new SelectOption('MT','MT'));          
           options.add(new SelectOption('NE','NE'));
           options.add(new SelectOption('NV','NV'));
           options.add(new SelectOption('NH','NH'));
           options.add(new SelectOption('NJ','NJ'));
           options.add(new SelectOption('NM','NM'));
           options.add(new SelectOption('NY','NY'));
           options.add(new SelectOption('NC','NC'));
           options.add(new SelectOption('ND','ND'));
           options.add(new SelectOption('OH','OH'));    
           options.add(new SelectOption('OK','OK'));
           options.add(new SelectOption('OR','OR'));
           options.add(new SelectOption('PA','PA'));
           options.add(new SelectOption('RI','RI'));
           options.add(new SelectOption('SC','SC'));
           options.add(new SelectOption('SD','SD'));
           options.add(new SelectOption('TN','TN'));
           options.add(new SelectOption('TX','TX'));
           options.add(new SelectOption('UT','UT'));
           options.add(new SelectOption('VT','VT'));
           options.add(new SelectOption('VA','VA'));
           options.add(new SelectOption('WA','WA'));
           options.add(new SelectOption('DC','DC'));
           options.add(new SelectOption('WV','WV'));
           options.add(new SelectOption('WI','WI'));
           options.add(new SelectOption('WY','WY'));
        
        return options;
    }
    
    public static string getCurrentDate(){
        return datetime.now().format('MMM d, yyyy');
    }
    
    public static string getAccountRecordTypeId(string recordType){
    	
    	/*
    	Map<String,Schema.RecordTypeInfo> recordTypes = new Map<String,Schema.RecordTypeInfo>();
    	recordTypes = Account.sObjectType.getDescribe().getRecordTypeInfosByName();
    	system.debug('#@Record Types are: ' + recordTypes);
    	system.debug('#@Record Types ID ais: ' + recordTypes.get(recordType).getRecordTypeId());
    	return recordTypes.get(recordType).getRecordTypeId();
    	*/
    	
    	RecordType RecId = [select Id from RecordType where DeveloperName =: recordType WITH USER_MODE limit 1];
    	return RecId.Id;
    }
    
    public static boolean isAdminUser(){
    	return ([select name from Profile where id = :userinfo.getProfileId() WITH USER_MODE].Name == 'System Administrator');
    }
    
    public static string[] getVLAdminEmails(){
		string[] emailList;		
		VisionLink_Properties__c vlProp = VisionLink_Properties__c.getInstance('Admin Emails');
		if (vlProp.text_value__c != null){
			string emails = vlProp.text_value__c;
			emailList = emails.split(',');
		}
		return emailList;
    }
}