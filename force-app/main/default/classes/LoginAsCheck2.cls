/*Login-As Check Program. Program is designed to send an email with all of the Users who logged in as another user in the past week.
 * ALM3299 - Initial ALM
 * Uses a Custom Metadata Type - LoginAs_Configs (Setup -> Custom Metadata Type -> LoginAs_Configs)
 * When adding an entry to the Custom Metadata Type, seperate each entry by a ';' and do not use quotations.
 * Any changes to email fields (Reply To, Subject, Sender Name, Send To) must be changed via Custom Metadata Type
 * The custom metadata type field Action_Type holds the Action Type that holds the actions "suNetworkAdminLogin; suNetworkOrgLogin" 
 */


global class LoginAsCheck2 implements Database.Batchable<sObject>{
    
    global Database.QueryLocator start(Database.BatchableContext BC){
      // Query the SetupAuditTrail object
       string query = 'Select ID, Action, CreatedDate,  CreatedBy.Name, Display From SetupAuditTrail';
       System.debug('Query Started');
       if(Test.isRunningTest()){
           query = query + ' WHERE CreatedDate = LAST_N_DAYS:7 LIMIT 200 ';       
       }
      else{
         query = query + ' WHERE CreatedDate = LAST_N_DAYS:7';   
      }
       system.debug('Query :::' + query);
       return Database.getQueryLocator(query);
   }
    
     global void execute(Database.BatchableContext BC, List<SetupAuditTrail> auditFields){
         System.debug('Query After Program Start: ' + auditFields);

         Map<String, LoginAs_Config__mdt> LoginAsMetadata = LoginAs_Config__mdt.getAll();
         LoginAs_Config__mdt[] LoginAsSettings = [SELECT MasterLabel, text_field__c 
                                             FROM LoginAs_Config__mdt];         
         
		
         //Pulling Data from Custom Metadata Type (Setup -> Custom Metadata Type -> LoginAs_Configs) 
		 String emailReplyTo;
         String emailSendFrom;
         String emailSendTo;
         String emailSubject;
         String actionType;
         String changeDate;
         String changeTime;
         
         for (LoginAs_Config__mdt LoginAsMetaSetting : LoginAsSettings){
         if (String.valueOf(LoginAsMetaSetting.MasterLabel) == 'Action_Type')  
        {
            actionType = LoginAsMetaSetting.text_field__c;
            System.debug('Action_Type ----->'+actionType);
        }
        else if (String.valueOf(LoginAsMetaSetting.MasterLabel) == 'Email_SendTo_List')
        {
            emailSendTo = LoginAsMetaSetting.text_field__c;
            System.debug('Email_SendTo_List ----->'+emailSendTo);
        }
        else if (String.valueOf(LoginAsMetaSetting.MasterLabel) == 'Email_Send_From')
        {
            emailSendFrom = LoginAsMetaSetting.text_field__c;
            System.debug('Email_Send_From ----->'+emailSendFrom);
        }
        else if (String.valueOf(LoginAsMetaSetting.MasterLabel) == 'Email_ReplyTo')
        {
            emailReplyTo = LoginAsMetaSetting.text_field__c;
            System.debug('Email_ReplyTo ----->'+emailReplyTo);
        }
        else if (String.valueOf(LoginAsMetaSetting.MasterLabel) == 'Email_Subject')
        {
            emailSubject = LoginAsMetaSetting.text_field__c;
            System.debug('Email_Subject ----->'+emailSubject);
        }
        
    }
         //Query the Organization Wide Email Address for the email listed in the Email_Send_From Custom Metadata Type Field'
         //Only one email should be listed,if this email needs to be change you must first add it to the Organization Wide Email Address in Salesforce (Setup->Email->Organization-Wide Addresses)
         //Then change it in the Custom Metadata Type (LoginAs_Configs) labeled Email_Send_From
         OrgWideEmailAddress[] owea = [select Id from OrgWideEmailAddress where Address = :emailSendFrom]; 

         System.debug('LoginAs Data Loaded');
         System.debug('Reply to:' + emailReplyTo);
         System.debug('Sender Name:' + emailSendFrom);
         System.debug('Send To: ' + emailSendTo);
         System.debug('Filter String: ' + actionType);
         
         //Creating the new Mail Message and Body
		 Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
		 String emailBody = '';
         
         System.debug('New Message Created');
         
         //Converting the Send To String & Filter String to a usable List
		 List<String>sendToList = emailSendTo.split('\\;');
		 List<String>actionTypeList = actionType.split('\\;');

		//Loop to iterate through Audit Trail Records
        for(Integer i = 0; i < auditFields.size(); i++){ //Record Loop
            //Loop to compare the Record and the current Filter to see if it is a match
                for(Integer j = 0; j < actionTypeList.size(); j++){ //Filter Loop
                    String filter = actionTypeList[j];
                    System.debug('Action List Iteration: ' + actionTypeList[j]);
                    System.debug('Current Action Record: ' + auditFields[i].action );
                    if(auditFields[i].action.contains(filter)){
                        emailBody +='<br><strong>Date & Time: </strong> ' + auditFields[i].CreatedDate.format('EEE, MMM d yyyy HH:mm:ss', 'America/Nashville') + '<br><strong>User Name:</strong> '+ auditFields[i].CreatedBy.Name + '<br>' + auditFields[i].Display + '<br/> <br>';
                        break;
                    }
                }
            
		 }
         if(!String.isBlank(emailbody)){
         
         			//Preparing the Email to Send
					mail.setReplyTo(emailReplyTo);
					String OrgId = UserInfo.getOrganizationName();
					mail.setSubject(emailSubject + ' ' + OrgId);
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