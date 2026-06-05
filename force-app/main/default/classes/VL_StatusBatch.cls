global class VL_StatusBatch implements Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts{


    public List<Asset__c> assets = new List<Asset__c>();  
    list<String> failedAssets = new list<String>();
    public boolean testClass;    //Flag for if this is called from a test class to skip API callout
    public integer testResCode;  //Dummy http response code set by testing class
    public string testResponse;  //Dummy http response set by testing class
    integer totalAssets = 0;

    global List<Asset__c> start(Database.BatchableContext info){ 
        return assets;
    }

    global void execute(Database.BatchableContext BC, List<Asset__c> scope){   
        
        VL_Api vlApi= new VL_Api();
        
        //Settings used for test classes to avoid API callout 
        if (testClass == true){
            vlApi.testClass = true;
            vlApi.testResCode = testResCode;
            vlApi.testResponse = testResponse; 
        }
        List<Asset__c> assetsToUpdate = new List<Asset__c>();
        for(Asset__c a : scope){
            system.debug('Updating Status for: ' + a.id);            
            //Refresh asset fields (some things could have changed since the batch originally kicked off)
            a = [Select id, name, serialNumber__c, Contract_Number__c, start_mode__c, 
            	tamper_level__c, Schedule_Command__c, source__c from Asset__c where id = :a.id];
            
            if (a.Schedule_Command__c == null){
            	
            	//Populate vlApi class with current Asset__c and call the getStatus function
            	vlApi.objAsset = a;
            	string result;
            	
            	datetime startTime;
            	dateTime finishTime;
            	decimal elapsedTime;
            	
            	//Try up to 10 times
            	integer i = 1;
            	boolean goodResponse = false;
            	while (i <= 10 && !goodResponse){
            		startTime = dateTime.now();
            		result = vlApi.getMachineStatus();
            		finishTime = dateTime.now();
            		elapsedTime = (finishTime.gettime() - startTime.gettime())/1000;
            		
            		//If good result, update "a" Asset__c with the fields in the vlApi asset
		            if (result == '0'){
		            	goodResponse = true;
		                a = vlApi.objAsset;
		                assetsToUpdate.add(a);
		            }
		            i++;
            	}
            	if (!goodResponse){
            		failedAssets.add(a.Id + ' | ' + a.serialNumber__c + ' | Message: ' + result + ' | Start: ' + startTime + ' | Finish: ' + finishTime + ' | Seconds: ' + elapsedTime + ' | Status: ' + vlApi.errorResponse + ' Attempt: ' + i);
            	}
	                            
	            totalAssets++;  //Keep track of total assets
            }
        }
        update assetsToUpdate;
    }

    global void finish(Database.BatchableContext BC){       
        //Send an e-mail of any failures
        
        //Figure out what environment we're sending from by using the custom setting
        string envName = AdminUtility.getEnvironmentByCustomSetting();
                
        if(!failedAssets.isEmpty()){            
            String emailBody= failedAssets.size().format() + ' out of ' + totalAssets.format() + ' machines failed.<br><br>';
            for(integer i=0;i<failedAssets.size();i++){
                    emailBody = emailBody + failedAssets[i] + '<br/>';
            }
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();              
            list<String> toAddresses = AdminUtility.getVLAdminEmails();
    
            mail.setToAddresses(toAddresses );
            mail.setSubject('Scheduled Asset__c Status Update Failure - ' + envName);
            //mail.setPlainTextBody(DupName);
            mail.setHtmlBody(emailBody);
            if (VisionLink_Properties__c.getInstance('Send Exception Emails').checkbox_value__c == true){
            	Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });	
            }

        }
    }
}