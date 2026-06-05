/**===================================================================================================================================
* @name: INS_InboundEmailRouter
* @author: Toluwani Aina-Badejo
* @date: 6th June 2025
* @description: Router class to delegate email handling based on a specific inbound email address from Custom Metadata configuration.
*
* Date  Modified   Modified By            Description of the update
  06 Jun 2025      Toluwani Aina-Badejo   Created
======================================================================================================================================*/

public with sharing class INS_InboundEmailRouter {
    
    // Initialize constants, static, and instance variables
    public static String testHandlerClassName;
    
    /**
* @description Routes an incoming email to the appropriate handler based on the inbound email address, as defined in custom metadata mapping.
* 
* @param email - The Messaging.InboundEmail object representing the email message to be processed.
* @param envelope - The Messaging.InboundEnvelope object containing additional envelope information about the email message.
*/
    public void routeEmail(Messaging.InboundEmail email, Messaging.InboundEnvelope envelope) {
        // Validate input parameters and return early if invalid
        if (INS_Utils.isEmpty(email?.toAddresses)) {
            return;
        }
        
        try {
            // Retrieve the custom metadata handler mapping based on the email's toAddresses list
            INS_Inbound_Email_Handler_Mapping__mdt mapping = getHandlerMapping(email.toAddresses);
            
            // Determine the Apex class name: use the test class name if the code is executing in a test context and it's provided;
            // otherwise, use the matched handler mapping's class name
            String apexClassName = Test.isRunningTest() && testHandlerClassName != null ? testHandlerClassName : mapping?.INS_Apex_Handler_Class_Name__c;
            
            // Check if a handler mapping record is found and it contains a valid Apex handler class name
            if (!INS_Utils.isEmpty(apexClassName)) {
                // Get the handler instance based on the class name from the mapping
                INS_InboundEmailHandler handler = getHandler(apexClassName);
                
                // Log an error message if the handler class is not found or does not implement the INS_InboundEmailHandler interface
                if (handler == null) {
                    System.debug(
                        LoggingLevel.ERROR,
                        'Invalid handler: Class not found or does not implement INS_InboundEmailHandler interface: ' +
                        apexClassName
                    );
                    return;
                }
                
                // Process the inbound email using the handler
                handler.processInboundEmail(email, envelope);
            } else {
                // Log at DEBUG level if no mapping was found or if the handler class name is not provided
                System.debug(LoggingLevel.DEBUG, 'No active handler mapping found for any of the recipient email addresses: ' + String.join(email.toAddresses, ', '));
            }
        } catch (Exception e) {
            // Catch and log any unexpected exceptions during the routing process
            System.debug(LoggingLevel.ERROR, 'Exception while routing inbound email: ' + e.getMessage());
            
            // Rethrow the exception to be handled by the calling class
            throw e;
        }
    } // End of routeEmail method
    
    /**
* @description Retrieves the handler mapping defined in custom metadata for the given inbound email address.
*              Returns null if the address is blank or no active mapping is found.
* 
* @param toAddresses - A list of recipient email addresses extracted from the inbound email,
*                      including the specific address used to retrieve the corresponding handler mapping.
* @return INS_Inbound_Email_Handler_Mapping__mdt - An instance of the handler mapping, or null if no mapping is found.
*/
    @TestVisible
    private INS_Inbound_Email_Handler_Mapping__mdt getHandlerMapping(List<String> toAddresses) {
        // Validate input parameters and return null if invalid
        if (INS_Utils.isEmpty(toAddresses)) {
            return null;
        }
        
        // Query the INS_Inbound_Email_Handler_Mapping__mdt object to retrieve the handler mapping for the given inbound email address
        List<INS_Inbound_Email_Handler_Mapping__mdt> mappings = [
            SELECT INS_Inbound_Email_Address__c, INS_Apex_Handler_Class_Name__c, INS_Active__c
            FROM INS_Inbound_Email_Handler_Mapping__mdt
            WHERE INS_Inbound_Email_Address__c IN :toAddresses
            AND INS_Inbound_Email_Address__c != null
            WITH USER_MODE
            LIMIT 1
        ];
        
        // Return the first mapping if found, otherwise return null
        return !INS_Utils.isEmpty(mappings) ? mappings[0] : null;
    } // End of getHandlerMapping method
    
    /**
* @description Dynamically instantiates a class that implements the InboundEmailHandler interface.
* 
* @param className - The name of the Apex class to instantiate.
* @return INS_InboundEmailHandler - An instance of the handler class, or null if instantiation fails or the class doesn't implement the interface.
*/
    @TestVisible
    private INS_InboundEmailHandler getHandler(String className) {
        // Validate input parameters and return null if invalid
        if (String.isBlank(className)) {
            return null;
        }
        
        // Attempt to retrieve the Type object using the provided class name
        Type handlerType = Type.forName(className);
        
        // Return null if the type is not found
        if (handlerType == null) {
            return null;
        }
        
        // Attempt to create a new instance of the class
        Object instance;
        try {
            instance = handlerType.newInstance();
        } catch (Exception e) {
            // Catch instantiation exceptions and return null
            return null;
        }
        
        // Ensure the created instance implements the InboundEmailHandler interface
        // If it does, cast it to INS_InboundEmailHandler and return it; otherwise, return null
        return (instance instanceof INS_InboundEmailHandler) ? (INS_InboundEmailHandler) instance : null;
    } // End of getHandler method
}