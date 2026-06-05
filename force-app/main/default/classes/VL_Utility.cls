public with sharing class VL_Utility {
	public static string EQUALS = 'equals';
    public static string CONTAINS = 'contains';
    	
	public static dateTime roundScheduleTimes(dateTime now, dateTime schedTime){
		// The scheduler always runs once an hour on the hour and runs any jobs that fall during that hour.
		//"Now" is a parameter so this can be tested
        	
    	//Truncate minutes and seconds
    	schedTime = schedTime.addMinutes(-schedTime.minute()).addSeconds(-schedTime.second());
    	
    	//Round up if scheduling in the current hour
        if (schedTime.date() == now.date() && schedTime.hour() == now.hour()){
            schedTime = schedTime.addHours(1);
        }
        return schedTime;
    }
    
    public static string getShutdownRecordTypeId(string recordType){
        Map<String,Schema.RecordTypeInfo> recordTypes = new Map<String,Schema.RecordTypeInfo>();
        recordTypes = VisionLink_Shutdown__c.sObjectType.getDescribe().getRecordTypeInfosByName();
        return recordTypes.get(recordType).getRecordTypeId();
    }
    
    public static string getAssetRecordTypeId(string recordType){
    	Map<String,Schema.RecordTypeInfo> recordTypes = new Map<String,Schema.RecordTypeInfo>();
    	recordTypes = Asset__c.sObjectType.getDescribe().getRecordTypeInfosByName();
    	return recordTypes.get(recordType).getRecordTypeId();
    }
    
    public static string getVisionLinkRecordTypeId(){
    	return getAssetRecordTypeId('VisionLink');
    }
    
    public static string getNonVisionLinkRecordTypeId(){
    	return getAssetRecordTypeId('Non-VisionLink');
    }
    
    public static string getCountryCode(string sourceDatabase){
    	//Grab the first 2 letters from source database 
        string countryCode = sourceDatabase;
        return countryCode.substring(0, 2).tolowercase();
    }
    
    
    private static VisionLink_Shutdown__c getShutdownRecord(string recordType){
    	//Because there are so many fields, build this query dynamically    	
    	Map<String, Schema.SObjectField> objectFields = 
    	Schema.getGlobalDescribe().get('VisionLink_Shutdown__c').getDescribe().fields.getMap();

		string filterFields = '';
		for(String s : objectFields.keySet())
		{	
      			filterFields += s + ', ';
		}
		filterFields = filterFields.substring(0, filterFields.length()-2);
    	string whereClause = ' where recordtypeid = \'' + VL_Utility.getShutdownRecordTypeId(recordType) + '\'';
    	string query = 'Select ' + filterFields + ' from VisionLink_Shutdown__c' + whereClause;
    	system.debug('Final Query: ' + query);
    	
    	return Database.query(query);
    }
    
    public static VisionLink_Shutdown__c getMasterShutdownRecord(){
    	return getShutdownRecord('Master_Schedule');
    }
    
    public static VisionLink_Shutdown__c getPendingShutdownRecord(){
    	return getShutdownRecord('Pending Schedule');
    }

    public static VisionLink_Shutdown__c getLatestRegistrationRecord(){
    	return [select id from VisionLink_Shutdown__c 
				where recordtypeid = :VL_Utility.getShutdownRecordTypeId('Registration') 
				order by date__c desc limit 1];
    }    	
	
	
	public class FilterList{
		public integer numFilters = 0;
		private list<string> dealerContainsFilters = new list<string>();
		private list<string> dealerEqualsFilters = new list<string>();
		private list<string> branchContainsFilters = new list<string>();
		private list<string> branchEqualsFilters = new list<string>();
		private boolean filterFlag = false;	 //Used to mark if at least filter was sent
        private boolean firstFilter = false;    //Used to mark when the first filter is applied
		
		//Method to add 'OR' if the filter is not the first in the list
		private string checkFirstQuery(){
			system.debug('Checking first query: ' + firstFilter);
			if (firstFilter == false){
                firstfilter = true;
                return '';
            }
			else {
				return ' OR ';
			} 
		}
		
		private void processDealerFilters(string option, string filter){
			if (option == EQUALS && filter != null){
				dealerEqualsFilters.add(filter);
				numFilters++;
			}
			if (option == CONTAINS && filter != null){
				dealerContainsFilters.add(filter);
				numFilters++;
			}
			//system.debug('dealerEqual is now: ' + dealerEqualsFilters);
			//system.debug('numFilters is now: ' + numFilters);
			
		}
		
		private void processBranchFilters(string option, string filter){
			if (option == EQUALS && filter != null){
				branchEqualsFilters.add(filter);
				numFilters++;
			}
			if (option == CONTAINS && filter != null){
				branchContainsFilters.add(filter);
				numFilters++;
			}
			//system.debug('branchEqual is now: ' + branchEqualsFilters);
			//system.debug('numFilters is now: ' + numFilters);
		}
		
		public list<Asset__c> getFilteredMachines(VisionLink_Shutdown__c vlShutdown){
			list<Asset__c> assets = new list<Asset__c>();
			
			//Populate dealer and branch filter lists
			processDealerFilters(vlShutdown.Dealer_Filter_Options__c, vlShutdown.Dealer_Filter__c);
			processDealerFilters(vlShutdown.Dealer_Filter_Options2__c, vlShutdown.Dealer_Filter2__c);
			processDealerFilters(vlShutdown.Dealer_Filter_Options3__c, vlShutdown.Dealer_Filter3__c);
			processDealerFilters(vlShutdown.Dealer_Filter_Options4__c, vlShutdown.Dealer_Filter4__c);
	        processBranchFilters(vlShutdown.Branch_Code_Options__c, vlShutdown.Branch_Code_Filter__c);
	        processBranchFilters(vlShutdown.Branch_Code_Options2__c, vlShutdown.Branch_Code_Filter2__c);
	        processBranchFilters(vlShutdown.Branch_Code_Options3__c, vlShutdown.Branch_Code_Filter3__c);
	        processBranchFilters(vlShutdown.Branch_Code_Options4__c, vlShutdown.Branch_Code_Filter4__c);
	        processBranchFilters(vlShutdown.Branch_Code_Options5__c, vlShutdown.Branch_Code_Filter5__c);
	        processBranchFilters(vlShutdown.Branch_Code_Options6__c, vlShutdown.Branch_Code_Filter6__c);
	        processBranchFilters(vlShutdown.Branch_Code_Options7__c, vlShutdown.Branch_Code_Filter7__c);
	        processBranchFilters(vlShutdown.Branch_Code_Options8__c, vlShutdown.Branch_Code_Filter8__c);
	        processBranchFilters(vlShutdown.Branch_Code_Options9__c, vlShutdown.Branch_Code_Filter9__c);
	        processBranchFilters(vlShutdown.Branch_Code_Options10__c, vlShutdown.Branch_Code_Filter10__c);
	        processBranchFilters(vlShutdown.Branch_Code_Options11__c, vlShutdown.Branch_Code_Filter11__c);
	        processBranchFilters(vlShutdown.Branch_Code_Options12__c, vlShutdown.Branch_Code_Filter12__c);
	        processBranchFilters(vlShutdown.Branch_Code_Options13__c, vlShutdown.Branch_Code_Filter13__c);
	        processBranchFilters(vlShutdown.Branch_Code_Options14__c, vlShutdown.Branch_Code_Filter14__c);
	        processBranchFilters(vlShutdown.Branch_Code_Options15__c, vlShutdown.Branch_Code_Filter15__c);
	        processBranchFilters(vlShutdown.Branch_Code_Options16__c, vlShutdown.Branch_Code_Filter16__c);
	        processBranchFilters(vlShutdown.Branch_Code_Options17__c, vlShutdown.Branch_Code_Filter17__c);
	        processBranchFilters(vlShutdown.Branch_Code_Options18__c, vlShutdown.Branch_Code_Filter18__c);
	        processBranchFilters(vlShutdown.Branch_Code_Options19__c, vlShutdown.Branch_Code_Filter19__c);
	        processBranchFilters(vlShutdown.Branch_Code_Options20__c, vlShutdown.Branch_Code_Filter20__c);
	        processBranchFilters(vlShutdown.Branch_Code_Options21__c, vlShutdown.Branch_Code_Filter21__c);
	        processBranchFilters(vlShutdown.Branch_Code_Options22__c, vlShutdown.Branch_Code_Filter22__c);
	        processBranchFilters(vlShutdown.Branch_Code_Options23__c, vlShutdown.Branch_Code_Filter23__c);
	        processBranchFilters(vlShutdown.Branch_Code_Options24__c, vlShutdown.Branch_Code_Filter24__c);
	        processBranchFilters(vlShutdown.Branch_Code_Options25__c, vlShutdown.Branch_Code_Filter25__c);
	        processBranchFilters(vlShutdown.Branch_Code_Options26__c, vlShutdown.Branch_Code_Filter26__c);
	        processBranchFilters(vlShutdown.Branch_Code_Options27__c, vlShutdown.Branch_Code_Filter27__c);
	        processBranchFilters(vlShutdown.Branch_Code_Options28__c, vlShutdown.Branch_Code_Filter28__c);
	        processBranchFilters(vlShutdown.Branch_Code_Options29__c, vlShutdown.Branch_Code_Filter29__c);
	        processBranchFilters(vlShutdown.Branch_Code_Options30__c, vlShutdown.Branch_Code_Filter30__c);
	        
			
			//Build the WHERE clause if filters exist
			if (dealerEqualsFilters.size() > 0 || dealerContainsFilters.size() > 0
				|| branchEqualsFilters.size() > 0 || branchContainsFilters.size() > 0){
			
				string queryDealerWhere = '';
	            string queryBranchWhere = '';
	            string dealerContainsWhere = '';
	            string branchContainsWhere = '';
				
				string baseQry = 'select id from Asset__c where recordtypeid = \'' + 
					String.escapeSingleQuotes(VL_Utility.getVisionLinkRecordTypeId()) + '\'' + ' AND (';
				
				//Add dealer 'equal to'
				if (dealerEqualsFilters.size() > 0){
	                firstFilter = true;
                    queryDealerWhere = 'Contract_Number__r.unison_dealer__c in (';
					
                    //Build the 'IN' clause
					for (string filter : dealerEqualsFilters){
						queryDealerWhere +=  + '\'' + String.escapeSingleQuotes(filter) + '\',';
					}
	                //Drop the trailing comma and close it out
					queryDealerWhere = queryDealerWhere.substring(0, queryDealerWhere.length()-1);	                
	                queryDealerWhere += ')';
				}
				
				//Add dealer 'contains'
				if (dealerContainsFilters.size() > 0){
					queryDealerWhere += checkFirstQuery();	//Add 'OR' if not the first filter in query
					
					//Build the 'like' clauses
					for (string filter : dealerContainsFilters){
						dealerContainsWhere +=  + ' Contract_Number__r.unison_dealer__c like \'%' + String.escapeSingleQuotes(filter) + '%\' or';
					}
					//Drop the trailing 'or'
					dealerContainsWhere = dealerContainsWhere.substring(0, dealerContainsWhere.length()-2);	
					queryDealerWhere += dealerContainsWhere;
				}
	                
	            //Add branch 'equal to'
				if (branchEqualsFilters.size() > 0){
	                queryBranchWhere += checkFirstQuery();	//Add 'OR' if not the first filter in query
	                queryBranchWhere += 'Contract_Number__r.branch_code__c in (';
					//Build the 'IN' clause
					for (string filter : branchEqualsFilters){//ALM 3876 - Added String.escapeSingleQuotes
						queryBranchWhere +=  + '\'' + String.escapeSingleQuotes(filter) + '\',';
					}
	                //Drop the trailing comma and close it out
					queryBranchWhere = queryBranchWhere.substring(0, queryBranchWhere.length()-1);	                
	                queryBranchWhere += ')';
				}
	                
	            //Add branch 'contains'
				if (branchContainsFilters.size() > 0){
					querybranchWhere += checkFirstQuery();	//Add 'OR' if not the first filter in query
					
					//Build the 'like' clauses
					for (string filter : branchContainsFilters){
						branchContainsWhere +=  + ' Contract_Number__r.branch_code__c like \'%' + String.escapeSingleQuotes(filter) + '%\' or';
					}
					//Drop the trailing 'or'
					branchContainsWhere = branchContainsWhere.substring(0, branchContainsWhere.length()-2);	
					querybranchWhere += branchContainsWhere;
				}   
				
				string finalqry = baseQry + queryDealerWhere + queryBranchWhere + ')';
				system.debug(finalqry);
				Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
				String[] toAddresses = AdminUtility.getVLAdminEmails();
		        mail.setToAddresses(toAddresses);
		        mail.setSenderDisplayName('VL Shutdown');
		        mail.setSubject('VL Bulk Shutdown Query');
		        string body = finalqry;
		        mail.setHtmlBody(body);
	        	if (VisionLink_Properties__c.getInstance('Send Logging Emails').checkbox_value__c == true){
	        		Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });	
	        	}
	        	
	            assets = Database.query(finalqry);
	            
			}
			
			else{system.debug('No filters detected');}
			return assets;
		}	
	}
	
	public static list<string> getChinaSUEmails(){
		List<String> userList = new List<String>();    
		List<String> UserEmail = new List<String>();
	    Group g = [SELECT (select userOrGroupId from groupMembers) FROM group WHERE developername = 'CCFL_VisionLink_SU_Alerts']; 
		for (GroupMember gm : g.groupMembers) {        
			userList.add(gm.userOrGroupId);
		}    
		User[] usr = [SELECT email FROM user WHERE id IN :userList and isactive = true];    
		for(User u : usr) {        
			UserEmail.add(u.email);
		}
		return UserEmail;
	}
	
	public static void resetExceptions(VisionLink_Shutdown__c vlShutdown){
		//Clear all exception flags for VisionLink machines
        List<Asset__c> assetsToClear = new List<Asset__c>();
        assetsToClear = [Select id, name, serialNumber__c from Asset__c where 
            			recordtypeid = :VL_Utility.getVisionLinkRecordTypeId() and source__c = 'CN_CCFL_OU' and Exception_from_Disable__c != null];
        
        //Apply filters if they exist
        VL_Utility.FilterList filter = new VL_Utility.FilterList();                
        list<Asset__c> filteredAssets = filter.getFilteredMachines(vlShutdown);
        
        if (filteredAssets.size() > 0){
        	//Pull Assets for reset that appear in either filter results
			assetsToClear= [SELECT id, Name, serialNumber__c, Current_Tamper_Level__c, start_mode__c,
                 Pending_Start_Mode_Status__c, source__c from Asset__c
                 where id in :assetsToClear and id in :filteredAssets];
        }
        
        system.debug('# of exemptions to clear: ' + assetsToClear);
        For (Asset__c a : assetsToClear){
            a.Exception_from_Disable__c = false;
            a.Disable_Derate_Exception_Reason__c = null;        
        }
        update assetsToClear; 
		
	} 
}