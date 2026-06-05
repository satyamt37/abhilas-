/**======================================================================================
* @name: INS_EmailService
* @author: Toluwani Aina-Badejo
* @date: 5th June 2025
* @description: Email Service class that implements Messaging.InboundEmailHandler.
*               Acts as the entry point for processing all inbound emails received
*               by the Salesforce Email Service. Delegates routing and processing logic
*               to the INS_InboundEmailRouter based on recipient addresses.
*
* Date  Modified   Modified By            Description of the update
  05 Jun 2025      Toluwani Aina-Badejo   Created
=========================================================================================*/

public with sharing class INS_EmailService implements Messaging.InboundEmailHandler {
    
    /**
* @description Handles inbound emails triggered by the Email Service.
*              Creates the routing logic context and delegates to the appropriate handler.
*
* @param email - The Messaging.InboundEmail object representing the email message to be processed.
* @param envelope - The Messaging.InboundEnvelope object containing additional envelope information about the email message.
* @return Messaging.InboundEmailResult - A Messaging.InboundEmailResult indicating the success/failure of processing.
*/
    public Messaging.InboundEmailResult handleInboundEmail(Messaging.inboundEmail email, Messaging.InboundEnvelope envelope) {
        
        // Create an instance of InboundEmailResult to return the result of the Apex Email Service
        Messaging.InboundEmailResult result = new Messaging.InboundEmailResult();
        
        // Create an instance of INS_InboundEmailRouter (router) that will determine the correct handler based on configured custom metadata handler mappings
        INS_InboundEmailRouter router = new INS_InboundEmailRouter();
        
        try {
            // Call the routeEmail method for routing and processing of the inbound email
            router.routeEmail(email, envelope);
        } catch (Exception e) {
            // Catch and log any unexpected exceptions during the handling process
            System.debug(LoggingLevel.ERROR, 'Exception while handling inbound email: ' + e.getMessage());
        }
        
        // Indicate successful handling of the inbound email (prevents sending an email back to the user with an error message)
        result.success = true;
        
        // Return the result for the Apex Email Service
        return result;
    } // End of handleInboundEmail method
}