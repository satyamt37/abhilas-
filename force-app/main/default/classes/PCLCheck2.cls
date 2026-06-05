/*Changes made on 9/3/2021 - Keith Baker
 * Changed Query to only pull from Data from 1 Day ago
 * Changed to where all email fields (Reply To, Subject, Sender Name, Send To) can be changed via Custom Metadata Type
 * Changed to where what Filters to look for can be changed via Custom Metadata Type 
 * Both can be found here (Setup -> Custom Metadata Type -> PCL_Audit_Configs)
 * When adding an entry to the Custom Metadata Type, seperate each entry by a ';' and do not use quotations.
 */
/*Changes Made on 10/4/201
 * Added the Ability to Change the Org Wide Email Address, so that the email is sent from 'fpdnoreply@cat.com'
 * Reference - https://help.salesforce.com/s/articleView?id=000340122&type=1
 * 
 * 
 */
/* Changes made on 4/7/22  - Keith Baker
* ALM3437 - Added Ignore Filter String Custom Metadata Type to ignore certain strings that may trigger PCL 
*/



global class PCLCheck2 implements Database.Batchable<sObject>{
    
    global Database.QueryLocator start(Database.BatchableContext BC){
      // Query the SetupAuditTrail object
       string query = 'Select Id, Display, CreatedById, CreatedBy.Name, CreatedDate, Section From SetupAuditTrail';
       System.debug('Query Started');
       if(Test.isRunningTest()){
           query = query + ' WHERE CreatedDate = LAST_N_DAYS:1 LIMIT 200 ';       
       }
      else{
         query = query + ' WHERE CreatedDate = LAST_N_DAYS:1';   
      }
       system.debug('Query :::' + query);
       return Database.getQueryLocator(query);
   }
    
     global void execute(Database.BatchableContext BC, List<SetupAuditTrail> auditFields){

         Map<String, PCL_Audit_Configs__mdt> pclMetadata = PCL_Audit_Configs__mdt.getAll();
         PCL_Audit_Configs__mdt[] PCLMetaSettings = [SELECT MasterLabel, text_field__c 
                                             FROM PCL_Audit_Configs__mdt];         
         
		
         //Pulling Data from Custom Metadata Type (Setup -> Custom Metadata Type -> PCL_Audit_Configs) 
		 String emailReplyTo;
         String emailSendFrom;
         String emailSendTo;
         String emailSubject;
         String filterString;
         //Updated with ALM3437 - This will become true if current Record contains an IgnoreFilterString. Script will skip the record if this is TRUE
         Boolean ignoreRecord; 
         String ignoreFilterString; //Updated with ALM3437
         String changeDate;
         String changeTime;
         
         for (PCL_Audit_Configs__mdt PCLMetaSetting : PCLMetaSettings){
         if (String.valueOf(PCLMetaSetting.MasterLabel) == 'Filter_Strings')  
        {
            filterString = PCLMetaSetting.text_field__c;
            System.debug('PCLFilter_Strings ----->'+filterString);
        }
        else if (String.valueOf(PCLMetaSetting.MasterLabel) == 'Email_SendTo_List')
        {
            emailSendTo = PCLMetaSetting.text_field__c;
            System.debug('PCLEmailSendTo ----->'+emailSendTo);
        }
        else if (String.valueOf(PCLMetaSetting.MasterLabel) == 'Email_Send_From')
        {
            emailSendFrom = PCLMetaSetting.text_field__c;
            System.debug('EmailSendFrom ----->'+emailSendFrom);
        }
        else if (String.valueOf(PCLMetaSetting.MasterLabel) == 'Email_ReplyTo')
        {
            emailReplyTo = PCLMetaSetting.text_field__c;
            System.debug('PCLEmailReplyTo ----->'+emailReplyTo);
        }
        else if (String.valueOf(PCLMetaSetting.MasterLabel) == 'Email_Subject')
        {
            emailSubject = PCLMetaSetting.text_field__c;
            System.debug('PCLEmailSubject ----->'+emailSubject);
        }
        else if (String.valueOf(PCLMetaSetting.MasterLabel) == 'Ignore_Filter_Strings'){ //Updated with ALM3437
            ignoreFilterString = PCLMetaSetting.text_field__c;
            System.debug('PCLignoreFilterString ----->'+ignoreFilterString);
        }
        
    }
         //Query the Organization Wide Email Address for the email listed in the Email_Send_From Custom Metadata Type Field'
         //Only one email should be listed,if this email needs to be change you must first add it to the Organization Wide Email Address in Salesforce (Setup->Email->Organization-Wide Addresses)
         //Then change it in the Custom Metadata Type (PCL_Audit_Configs) labeled Email_Send_From
         OrgWideEmailAddress[] owea = [select Id from OrgWideEmailAddress where Address = :emailSendFrom]; 
         System.Domain d;
         List<Organization> org = [select IsSandbox, InstanceName, name from Organization where Id =:UserInfo.getOrganizationId()];
          if(org[0].IsSandbox == true)    
          d = System.DomainParser.parse(URL.getOrgDomainUrl());

         System.debug('PCL Data Loaded');
         System.debug('Reply to:' + emailReplyTo);
         System.debug('Sender Name:' + emailSendFrom);
         System.debug('Send To: ' + emailSendTo);
         System.debug('Filter String: ' + filterString);
         System.debug('Ignore Filter String: '+ignoreFilterString); //Updated with ALM3437


         //Creating the new Mail Message and Body
		 Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
		 String emailBody = '';
         
         System.debug('New Message Created');
         
         //Converting the Send To String, Filter String, & Ignore Filter String to a usable List
		 List<String>sendToList = emailSendTo.split('\\;');
		 List<String>filterStringList = filterString.split('\\;');
         List<String>ignoreFilterStringList = ignoreFilterString.split('\\;'); //Updated with ALM3437 - 

		//Loop to iterate through Audit Trail Records
        for(Integer i = 0; i < auditFields.size(); i++){ //Record Loop
            //Loop to compare the Record and the current Filter to see if it is a match
            System.debug('Current Iteration (Record): ' + auditFields[i].Display);
            ignoreRecord = false; ////Updated with ALM3437 - At the Start of Every Record, set this to FALSE
            System.debug('START-------------------------------->');
            for(Integer k = 0; k < ignoreFilterStringList.size(); k++){ //Updated with ALM3437
                System.debug('Checking Ignore Filter String-------------------------------->');
                String ignoreFilter = ignoreFilterStringList[k]; //Any Strings that need to be ignored will set here
                if(auditFields[i].Display.contains(ignoreFilter)) {
                    ignoreRecord = true; ////Updated with ALM3437 - If it Contains IgnoreFilter, set this to TRUE. 
                    System.debug('SET TO TRUE------------------------>' + ignoreRecord);
                    break;
                }
                System.debug('Done Checking-------------------------------->');
            }
            if(!ignoreRecord){ //Check to see if current Record contained an IgnoreFilter
                System.debug('Ignore Record: ' + ignoreRecord);
                for(Integer j = 0; j < filterStringList.size(); j++){ //Filter Loop
                    String filter = filterStringList[j];
                    //System.debug('Current Iteration (Filter): ' + filterStringList[j]);
                    if(auditFields[i].Display.contains(filter)){
                        emailBody += '<strong>User Name:</strong> '+ auditFields[i].CreatedBy.Name + '<br><strong>Date & Time: </strong> ' + auditFields[i].CreatedDate.format('EEE, MMM d yyyy HH:mm:ss', 'America/Nashville') + '<br><strong>Change Made:</strong> ' + auditFields[i].Display + '<br/> <br>';
                        System.debug('Record Added to Email Body: ' + auditFields[i].Display);
                        System.debug('Current Iteration (Filter): ' + filterStringList[j]);
                        break;
                    }
                }
            }    
	    }
         if(!String.isBlank(emailbody)){
         
         			//Preparing the Email to Send
					mail.setReplyTo(emailReplyTo);
					String OrgId = UserInfo.getOrganizationName();
					mail.setSubject(org[0].IsSandbox == False?'Production : ':d.getSandboxName().toUpperCase()+' '+emailSubject + ' ' + OrgId);
					mail.setHtmlBody(emailBody);
					mail.setToAddresses(sendToList);
             		system.debug(mail);
             		if ( owea.size() > 0 ) { //If there was an email found then set it as the Org Wide Email Address for this particular Message
    					mail.setOrgWideEmailAddressId(owea.get(0).Id);
					}
         			
         			//Sending the Email
					Messaging.sendEmail(new Messaging.SingleEmailMessage[] {mail});
					System.debug('Email Sent!');
         }
    }
    
    //Must be included when using batch
    global void finish(Database.BatchableContext BC){
   }     
}