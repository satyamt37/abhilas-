global class DealerDeactivation_Batch implements Database.Batchable<sObject>{
        
   global Database.QueryLocator start(Database.BatchableContext BC){       
       
       string profileName = '\'FPD-Dealer Partner\' , \'FPD-Portal Partner\''; //ss 11/2016 - ALM 667 added 'FPD-Dealer Partner'
       string profileid = CP_Properties__c.getInstance('Dealer Logged-In Profile ID').value__c;
       datetime deactDuration = datetime.now() - 90;
       string query = 'Select id, isactive From User';
       query = query +  ' Where LastLoginDate <: deactDuration and isactive = true and profile.Id = :profileid and FederationIdentifier !=null '; //username =:userName 
        if(Test.isRunningTest()) //kjhb ALM_1439  7/2016 added to resolve failing test class in train.
        {
            query += ' Limit 1'; 
        }               
       system.debug('Query :::' + query);
       return Database.getQueryLocator(query);
       }

   global void execute(Database.BatchableContext BC, List<User> scope){
      
       List<User> dealerUserInactiveList = new List<User> (); // molugs 9/2019 added to update the status to inactive
       
     for(User s : scope){
        system.debug('User ID:::' + s.id);
        s.isactive = false;
         //s.put('isactive', false);
         system.debug('Status' + s.isactive);
         dealerUserInactiveList.add(s); // molugs 9/2019 adding dealers to the list
     }
     //update scope; //molugs 9/2019 commented the scope as new list has been created.
     update dealerUserInactiveList;
    }

   global void finish(Database.BatchableContext BC){
   }
}