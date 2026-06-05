public with sharing class MCF_Rate_Limit_Utility {

@AuraEnabled
public static Boolean requestLogExceedsLimit(){
try  {  
Integer maxRequests = 5; // Maximum number of requests allowed
Integer timeWindow = 60; // Time window in seconds
String userId = UserInfo.getUserId();
Datetime currentTime = Datetime.now();
Id recTypeId = [select Id,DeveloperName from RecordType where DeveloperName = 'Rate_Limit' Limit 1].Id; 
// Query the custom object to get the request logs for the current user within the time window
List<Integration_Logs__c> requestLogs = [SELECT Id, CreatedDate, CreatedById FROM Integration_Logs__c WHERE CreatedById = :userId AND CreatedDate >= :currentTime.addSeconds(-timeWindow) AND RecordTypeId = :recTypeId];
if(requestLogs.size() >= maxRequests){
    return true;
}

// Log the current request
Integration_Logs__c newLog = new Integration_Logs__c();
newLog.recordTypeId = recTypeId;
insert newLog;
return false;
}catch(Exception e){
            String errorMsg = e.getMessage();
            throw new AuraHandledException(ErrorMsg);
        }
}}