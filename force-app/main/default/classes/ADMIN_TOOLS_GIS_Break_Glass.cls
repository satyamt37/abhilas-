global class ADMIN_TOOLS_GIS_Break_Glass implements Schedulable{
    
    global void execute(SchedulableContext SC){
        List<Profile_Access_Request__c> parList = [SELECT Actual_Access_Start_Date_Time__c,Admin_Activity__c,Approver_Reason__c,ConnectionReceivedId,ConnectionSentId,CreatedById,CreatedDate,CurrencyIsoCode,Date_Approved__c,Id,IsDeleted,LastActivityDate,LastModifiedById,LastModifiedDate,Name,Notes_on_Changes__c,OwnerId,RecordTypeId,Release_Item__c,Requested_Access_Expiration_Date_Time__c,Requested_Access_Start_Date_Time__c,Requested_By__c,Reviewed_By__c,Status__c,SystemModstamp FROM Profile_Access_Request__c WHERE RecordType.DeveloperName = 'GIS_Break_Glass_PAR' AND Status__c = 'Requested'];
        if(parList.size()!=0){
                    for (Profile_Access_Request__c par : parList){
                     	ADMIN_TOOLS_Adm_Act_Controller.parAction(par.Id,'Approve',null);   
                    }
                }
    }

}