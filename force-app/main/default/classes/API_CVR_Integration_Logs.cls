public with sharing class  API_CVR_Integration_Logs  {
   // Structured log class
   public class LogEntry {
       public String className;
       public String methodName;
       public String operation;
       public String status;
       public String message;
       public String statusCode;
       public Integer responseTime;
       public LogEntry(String className, String methodName, String operation, String status, String message, String statusCode, Integer responseTime) {
           this.className = className;
           this.methodName = methodName;
           this.operation = operation;
           this.status = status;
           this.message = message;
           this.statusCode = statusCode;
           this.responseTime = responseTime;
       }
   }
   // Method to log entries asynchronously
    @future
    public static void logAsync(List<String> logEntriesSerialized) {
        List<Integration_Logs__c> logs = new List<Integration_Logs__c>();
        for (String entry : logEntriesSerialized) {
            LogEntry logEntry = (LogEntry)JSON.deserialize(entry, LogEntry.class);
            logs.add(new Integration_Logs__c(
                ClassName__c = logEntry.className,
                MethodName__c = logEntry.methodName,
                Operation__c = logEntry.operation,
                Status__c = logEntry.status,
                Status_Message__c = logEntry.message,
                Status_Code__c = logEntry.statusCode,
                Response_Time__c = logEntry.responseTime,
                Timestamp__c = DateTime.now()
            ));
        }
        insert logs;
        system.debug('Logs' + logs);
    }

   // Buffer logs and initiate async logging
   private static List<String> bufferedLogs = new List<String>();
   public static void log(String className, String methodName, String operation, String status, String message, String statusCode, Integer responseTime) {
       LogEntry logEntry = new LogEntry(className, methodName, operation, status, message, statusCode, responseTime);
       system.debug('LogEntry' + logEntry);
       system.debug('LogEntryStatusCode' + logEntry.statusCode);
       bufferedLogs.add(JSON.serialize(logEntry));
       if (Limits.getFutureCalls() < Limits.getLimitFutureCalls()) {
           logAsync(bufferedLogs);
           bufferedLogs.clear();
       }
   }
}