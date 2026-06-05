/*<!--
- @author  CAT FI
- @date    16 APRIL 2024
- @group 
-
- @description
- This class is for getting all the data that we need to call Marketing Cloud API for the onboarding email
- @log
- =======================================================================================
- Date            Developer                         Description       
- =======================================================================================
- 16 APRIL 2024     CAT FI  (Daniel Berrio)         Initial Creation
-->*/
public with sharing class GC_RR_SendOnboardingEmailInvocation {

    /*
        Method for getting all the Loyalty Account Data that we need before calling the Marketing Cloud API

        Required Data:
        * Loyalty Account ID
        * Loyalty Account Source
    */
    public static Account getLoyaltyAccountData(Id ltyAccId){
        Account ltyAccToReturn = new Account();
        ltyAccToReturn = [SELECT Id, SOURCE__c  FROM Account WHERE Id =: ltyAccId WITH USER_MODE LIMIT 1];

        return ltyAccToReturn;
    }

    /*
        Future method for gathering all the Data that we need and Calling the API

        Required Data:
        * Loyalty Account Data
        * Reward Contact linked to the Loyalty Account
    */
    @future(callout=true)
    public static void sendEmail(Id LtyAccId){

        try{
            // Get the Loyalty Account Data and the Rewards Contact related to it from the LTY Account ID
            Account ltyAccData = getLoyaltyAccountData(LtyAccId);
            rewardsContactUtil ctcClassDeclaration = new rewardsContactUtil();
            Contact rewardsCtcData = ctcClassDeclaration.getRewardsContact(LtyAccId);

            // Check if we are (or not) in a sandbox environment to grab the correct event definition key that we're sending to the API
            if(rewardsCtcData != null){
                Boolean isSandbox = [SELECT IsSandbox FROM Organization LIMIT 1].IsSandbox;
                AccountContactDetails details = new AccountContactDetails();
                
                if(isSandbox){
                    details.eventDefKey = GP_Properties__c.getInstance('GC_EventDefinitionKeyEmail_Sandbox').Long_Value__c;
                    details.contactKey = rewardsCtcData.Id + 'FPD_DEV';
                    details.contactId = rewardsCtcData.Id + 'FPD_DEV';
                }
                else{
                    details.eventDefKey = GP_Properties__c.getInstance('GC_EventDefinitionKeyEmail_Prod').Long_Value__c;
                    details.contactKey = rewardsCtcData.Id;
                }

                // Filling all the rest parameters that the API needs
                details.contactId = rewardsCtcData.Id;
                details.contactEmail = rewardsCtcData.Email;
                details.contactPreferredLanguage = rewardsCtcData.Preferred_Language__c;
                details.accountId = ltyAccData.Id;
                details.accountSource = ltyAccData.SOURCE__c;

                // Converting the API parameters in JSON format
                String serializedJSON = (String)JSON.serialize(details);

                // Calling the Marketing Cloud API to send the Onboarding email
                GC_RR_SendOnboardingEmail.ResponseWarpper response = GC_RR_SendOnboardingEmail.sendOnboardingEmail(serializedJSON);
            }
        }
        catch(Exception exc){
            System.debug('Error: on Catch Line # 41');
        }
    }



    /*
        Without sharing class to get the Rewards Contact related to the Loyalty Account
    */
    without sharing class rewardsContactUtil{
        String commercialRecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type');
        string contactRole = 'Rewards';
        string contactType = 'Other';
        
        public Contact getRewardsContact(String loyaltyId){
            Contact con = [
                SELECT Id, 
                Email, 
                Preferred_Language__c 
                FROM Contact
                WHERE (
                        (AccountId = :loyaltyId) 
                        OR 
                        (
                            Account.RR_Loyalty_Account_ID__c = :loyaltyId 
                            AND 
                            Account.RecordTypeId = :commercialRecordTypeId
                        )
                    ) 
                    AND Contact_Type__c = :contactType 
                    AND Role__c = :contactRole 
                    AND Email <> null 
                    AND Inactive__c = false  
                	WITH SECURITY_ENFORCED
                    ORDER BY Account.RecordType.DeveloperName DESC 
                    LIMIT 1
            ];
            return con;
        }
    }

    /*
        Wrapper class that stores all the data that we'll send to the API
    */
    public class AccountContactDetails{
        public String contactKey;
        public String eventDefKey;
        public String contactId;
        public String contactEmail;
        public String contactPreferredLanguage;
        public String accountId;
        public String accountSource;
    }

}