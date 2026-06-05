/****************************************************************************************************
 *  Description: Utility class to have common functionalties used across CRM.
 *  Created By: Infosys Ltd
 *  Created Date: 03/17/2013 
 *  Revision History:
 *  Date        Modified by     Modification Details
 *  Mar-17-2014  Infosys Ltd    Created.
 *  08-May-2014  Infosys Ltd    Changed the class to global, added method getRecordTypeBySobjAndDevNameBtn to get recordTypeId through SOAP
 ****************************************************************************************************/
public with sharing class UtilityCRMService {
    
    public static boolean isCaseCreated = false;
    
    public static boolean getIsCaseCreated(){
        return isCaseCreated;
    }
    
    public static void setIsCaseCreated(){
        isCaseCreated = true;
    }
    
    //  Format date field in MM/DD/YYYY.
    public static string dateMMDDYYYY(object inDate){
        return date.valueOf(inDate).month() + '/' + date.valueOf(inDate).day() + '/' + date.valueOf(inDate).year();
    }
    
    //Returns the recordType object by Sobject Name and record Type Developer Name
    public static RecordType getRecordTypeBySobjAndDevName(String obj,String devName){
        return RecordTypeCache.get(obj, devName);
        
        /*
         return [Select r.SobjectType, r.NamespacePrefix, tolabel(r.Name),  r.IsActive, r.Id, r.DeveloperName, r.Description, r.BusinessProcessId 
                From RecordType r where sobjecttype=:obj and developername =:devName];
		*/
    }
    
    //Returns the recordType object by Sobject Name and record Type Developer Name
    public static String getRecordTypeBySobjAndDevNameBtn(String obj,String devName){
        return RecordTypeCache.getId(obj, devName);
        
        /*
         return [Select r.SobjectType, r.NamespacePrefix, tolabel(r.Name),  r.IsActive, r.Id, r.DeveloperName, r.Description, r.BusinessProcessId 
                From RecordType r where sobjecttype=:obj and developername =:devName].Id;
		*/
    }
    
    //Returns the Map of Queues present in org
    public static map<String, Id> getQueues(){
        map<String, Id> qMap = new map<String, Id>();
        for(group g: [Select Name, Id, DeveloperName From Group Where type ='Queue' WITH USER_MODE])   
            qMap.put(g.DeveloperName, g.Id);
            return qMap;    
    }
    
    //Added method to handle DateFormat Issue
    public static Date parseDate(String inDate){    
      //Format of Dates : MM/DD/YYYY received
      List<String> listTemp = inDate.split('/');        
      //Format of Dates  in date.newInstance(YYYY,MM,DD)method
      date dueDate =  date.newInstance(Integer.valueof(listTemp[2]),Integer.valueof(listTemp[0]),Integer.valueof(listTemp[1]));
    return dueDate;
   }
   
   
   public static Map<Id,Profile> getUserProfileMap(SET<id> userIds){
    Map<Id,Profile> profilesMap = new Map<Id,Profile>([SELECT id,Name,UserType from Profile]);
    Map<Id,User> usersMap = new Map<Id,User>([SELECT Id,ProfileId,Name,Username,
                                                UserType from User where Id = : userIds]);
    Map<Id,Profile> userProfileMap = new Map<Id,Profile>();
     for(id usrId : userIds){
        userProfileMap .put(usrId,profilesMap.get(usersMap.get(usrId).ProfileId)); 
    }
    return userProfileMap;
}

    //Checke if the trigger is to be disabled during data load.
    public static boolean isTriggerEnabled(String triggerName) {
        Enable_Triggers__c setting = Enable_Triggers__c.getValues(triggerName);
        Boolean isDisabled = (
            setting != null &&
            setting.Disable__c == true
        );

        System.debug('UtilityCRMService.isTriggerEnabled|Trigger Name: ' + triggerName);
        System.debug(
            'UtilityCRMService.isTriggerEnabled|Enabled? ' +
            (isDisabled ? 'NO' : 'YES')
        );

        return isDisabled;
    }
    
    /*public static id getRecordTypeIdByName(SObjectType ObjectName,string recordTypeName){
        Id devRecordTypeId = ObjectName.getDescribe().getRecordTypeInfosByName().get(recordTypeName).getRecordTypeId();
        return devRecordTypeId;
    }*/
    
    @InvocableMethod(label='Removed the special characters' description='Returns the removed special charater string')
    public static List<string> replaceSpecialCharacters(List<Request> req){
        string result = req[0].varReq.replaceAll('[^a-zA-Z0-9\\s+]', '_');
        List<string> lstRes = new List<string>();
        lstRes.add(result);
        return lstRes;
    }
    public class Request{
        @InvocableVariable
        public string varReq;
    }
    public class Response{
        @InvocableVariable
        public string varRes;
    }
}