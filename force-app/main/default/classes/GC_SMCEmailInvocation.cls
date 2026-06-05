/*<!--
- @author  CAT FI PERFICIENT
- @date    16 APR 2025
- @group 
-
- @description
- This class is used in Flow action to invoke a call to MC on General type SMC message
- @log
- =======================================================================================
- Date            Developer                         Description       
- =======================================================================================
- 16 APR 2025     CAT FI PERFICIENT         Initial Creation
-->*/
public with sharing class GC_SMCEmailInvocation {
 @InvocableMethod(label='Send Email' description='Send Email on SMC Record Creation of type General Notification')

    public static void sendSMCEmail(List<Id> recId){
        sendEmail(recId);
    }
   @future(callout=true)
    public static void sendEmail(List<Id> recIds) {
    List<MCF_Secure_Message_Center__c> secureMessages = [SELECT Id, Name, Contact__c, Contact__r.Name, Contact__r.Preferred_Language__c,Contact__r.Email, Account__r.SOURCE__c, Account__c, Account__r.Name,Secure_Message_Email_Status__c FROM MCF_Secure_Message_Center__c
        WHERE Id IN :recIds WITH USER_MODE
    ];

    Boolean isSandbox = [SELECT IsSandbox FROM Organization LIMIT 1].IsSandbox;
    List<MCF_Secure_Message_Center__c> toUpdate = new List<MCF_Secure_Message_Center__c>();

    for (MCF_Secure_Message_Center__c sm : secureMessages) {
        try {
            SecureMessageDetails details = new SecureMessageDetails();
            details.eventDefKey = isSandbox? GP_Properties__c.getInstance('GC_SMC_EventDefinitionKey_Sandbox').Long_Value__c: GP_Properties__c.getInstance('GC_SMC_EventDefinitionKey_Prod').Long_Value__c;
            details.contactKey = isSandbox ? sm.Contact__c + 'FPD_DEV' : sm.Contact__c;
            details.contactId = sm.Contact__c;
            if (sm.Contact__r != null) {
                details.contactEmail = sm.Contact__r.Email;
                details.contactName = sm.Contact__r.Name;
                details.contactlanguage = sm.Contact__r.Preferred_Language__c;
            }

            if (sm.Account__r != null) {
                details.sourceDB = sm.Account__r.SOURCE__c;
            }

            details.accountId = sm.Account__c;
            details.messageId = sm.Id;

            String reqDetails = JSON.serialize(details);
            GC_SMCSendEmail.ResponseWarpper result = GC_SMCSendEmail.sendEmail(reqDetails);

            if (result.eventInstanceId != null && result.errorcode == null) {
                MCF_Secure_Message_Center__c newsm = new MCF_Secure_Message_Center__c(ID = sm.Id, Secure_Message_Email_Status__c = 'Sent');
                toUpdate.add(newsm);
            }

        } catch (Exception e) {
            System.debug('Error sending email for record ' + sm.Id + ': ' + e.getMessage());
        }
    }

    if (!toUpdate.isEmpty()) {
        try {
            GC_CVA_Utilities.SecureSave secureSave = new GC_CVA_Utilities.SecureSave(System.AccessLevel.USER_MODE);
            secureSave.doUpdate(toUpdate);
        } catch (Exception e) {
            System.debug('Error during update: ' + e.getMessage());
        }
    }
}

public class SecureMessageDetails{
        public string eventDefKey;
        public string contactKey;
        public string contactId;
        public string contactEmail;
        public string contactName;
        public string contactlanguage; 
        public string accountId;
        public string sourceDB; 
        public string messageId; 
    }
}