global class GC_AuditTrailMonitor_Bch implements Database.Batchable<sObject>{
        
  global Database.QueryLocator start(Database.BatchableContext BC){
      // Query the SetupAuditTrail object
       string query = 'Select Id, Display, CreatedById, Section From SetupAuditTrail';
       if(Test.isRunningTest()){
           query = query + ' WHERE CreatedDate = TODAY Limit 200';
       }
      else{
         query = query + ' WHERE CreatedDate = TODAY';   
      }
       
       system.debug('Query :::' + query);
       return Database.getQueryLocator(query);
   }
    
   global void execute(Database.BatchableContext BC, List<SetupAuditTrail> scope){
       //Create lists containing the Custom Settings that are authorized to make changes without
       //being added to the email notification
     List<AuditTrailAuth__c> atIdList =  [Select CreatedById__c From AuditTrailAuth__c]; 
     List<AuditTrailAuth__c> atSecList = [Select Section__c From AuditTrailAuth__c];
 	// Create sets of these custom settings (no duplicates)
     Set<Id> aId = new Set<Id>();
     Set<String> aSec = new Set<String>();
       //populate the sets
       for(AuditTrailAuth__c ax : atIdList) {
           aId.add(ax.CreatedById__c);
       }
       for(AuditTrailAuth__c axx : atSecList) {
           aSec.add(axx.Section__c);
       }
     //Create the email body  
     String emailBody = '';
       //loop through the SetupAuditTrail object record from TODAY
       for(SetupAuditTrail s : scope) {
           //if the object records are equal to the authorized IDs or Sections
           //than continue without peforming any actions
           if(aId.contains(s.CreatedbyId) || aSec.contains(s.Section)) {
               continue;
           }
           //if the change made is unauthorized, than add the record to the email notification 
           else {
            emailBody += 'Created by: ' + s.CreatedById + '  ID: ' + s.Id + '     Display: ' + 
                     s.Display + '     Section: ' + s.Section + '<br/>';   
           }
       }
       System.debug(emailbody);
       //send the email
     if (emailBody != '') {
		Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        mail.setSenderDisplayName('Salesforce Support');
       // sObject s = Database.query('Select Id From SetupAuditTrail');
        String OrgId = UserInfo.getOrganizationName();
        mail.setSubject('New Change(s) in AuditTrail ' + OrgId);
		mail.setHtmlBody(emailBody);
		mail.setToAddresses(new String[] {'catfinancialportal@cat.com'});
		Messaging.sendEmail(new Messaging.SingleEmailMessage[] {mail});
	 }
    }

   global void finish(Database.BatchableContext BC){
   }      
  
}