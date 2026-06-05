trigger UserValidateFederationId on User (before insert, before update, after insert, after update) {
    
    if(UtilityCRMService.isTriggerEnabled('UserValidateFederationId')) {
        return;
    }
    


    if(Trigger.isBefore) {
        for (User user : Trigger.new){
            
            if (user.FederationIdentifier == null && !AdminUtility.isAdminUser()){  //Let admins blank it out
                user.addError('**Federation ID is required.**');
            }
     if (!Test.isRunningTest()){  
         
          // Get the old value of the user record
       if (Trigger.isUpdate) {


            // Check if the email is being changed and the custom checkbox is checked

         
            Boolean isSandbox = [SELECT IsSandbox FROM Organization LIMIT 1].IsSandbox;

           if (isSandbox) {
                String profileid = GP_Properties__c.getInstance('Portal Manager Overage ID').value__c;
                User oldUser = Trigger.oldMap.get(user.Id);
              if (user.Email != oldUser.Email && user.profileid == profileid) {

                    // Add an error to the email field to prevent the update

                    user.addError('User email update is not authorized because the Email Update Lock is checked.');

               }
             }
           
         } 
     }
       }
    }
    
    if(Trigger.isAfter) {   
        PC_UserHandler.pushUserValuesToContact(Trigger.newMap, Trigger.oldMap); // ALM 20 for Preference Center project    
        
        Map<Id, Id> newusr = new Map<Id, Id>();
        set<Id> newusrMap =Trigger.newMap.keySet();
        for (User user : Trigger.new){
            
            if(user.isactive != false && user.ContactId != null) {
                newusr.put(user.ContactId,user.id);
            } 
            
        }
      if (!Test.isRunningTest()){
       if(UtilityCRMService.isTriggerEnabled('UserValidateFederationId')) {
        if(newusr.size() > 0) {
            TA_Cls_GenericUtility.UpdateContact(newusr,newusrMap);
        }
      }
    }
    }    
    
    if(Trigger.isAfter && Trigger.isInsert) {
        
        Welcome_Email_TemplateId__mdt EmailTemplateID = [Select Id, Developer_Name__c FROM Welcome_Email_TemplateId__mdt];
        String TemplateDevName = EmailTemplateID.Developer_Name__c;
        system.debug('TemplateDevName ' + TemplateDevName );
        
        if (!Test.isRunningTest()){
            string ProfileID = GP_Properties__c.getInstance('Portal Manager Overage ID').value__c;         
            system.debug('ProfileID ' + ProfileID );
            for (User user : Trigger.new){
                if(user.isactive != false && user.ContactId != null && user.ProfileId == ProfileID ) {
                    
                    
                    GC_SelfRegisterController.insertPermissionSet(user.email,user.firstName, user.username, user.Portal_Country__c, user.Id, user.Portal_Country__c);  // - Calling the permission set assignment method to assign the users their respective permission set depending on their country - SM 12/17   
                    GC_SelfRegisterController.sendEmail(user.email, TemplateDevName, user.firstName, user.username, user.Portal_Country__c, user.Id);
                }   
            }
        }
        
    }
}