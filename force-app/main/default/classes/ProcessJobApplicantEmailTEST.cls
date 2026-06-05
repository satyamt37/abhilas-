global class ProcessJobApplicantEmailTEST implements Messaging.InboundEmailHandler {
 
  global Messaging.InboundEmailResult handleInboundEmail(Messaging.InboundEmail email,
    Messaging.InboundEnvelope envelope) {
 
    Messaging.InboundEmailResult result = new Messaging.InboundEmailresult();
 
    Lead lead = new Lead();
    Lead.FirstName = email.fromname.substring(0,email.fromname.indexOf(' '));
    Lead.LastName = email.fromname.substring(email.fromname.indexOf(' '));
    Lead.Email = envelope.fromAddress;
    insert lead;
 
    System.debug('====> Created contact '+lead.Id);
 
    if (email.binaryAttachments != null && email.binaryAttachments.size() > 0) {
      for (integer i = 0 ; i < email.binaryAttachments.size() ; i++) {
        Attachment attachment = new Attachment();
        // attach to the newly created contact record
        attachment.ParentId = lead.Id;
        attachment.Name = email.binaryAttachments[i].filename;
        attachment.Body = email.binaryAttachments[i].body;
        insert attachment;
      }
    }
 
    return result;
 
  }
 
}