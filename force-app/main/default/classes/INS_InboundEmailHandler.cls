/**===============================================================================================
* @name: INS_InboundEmailHandler
* @author: Toluwani Aina-Badejo
* @date: 5th June 2025
* @description: InboundEmailHandler interface defines the contract for processing inbound emails. 
*               Implementing classes should provide the logic for handling inbound emails.
*
* Date  Modified   Modified By            Description of the update
  05 Jun 2025      Toluwani Aina-Badejo   Created
==================================================================================================*/

public interface INS_InboundEmailHandler {
    
    /**
* @description Processes an inbound email message.
*
* @param email - The Messaging.InboundEmail object representing the email message to be processed.
* @param envelope - The Messaging.InboundEnvelope object containing additional envelope information about the email message.
*/
    void processInboundEmail(Messaging.InboundEmail email, Messaging.InboundEnvelope envelope);
}