/**
 * @description       : 
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             : 
 * @last modified on  : 01-20-2026
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
**/
public with sharing class GC_RR_SendRewardsCertificateInvocation {
    @InvocableMethod(label='Send Certificate' description='Send Rewards Certificate Email On Redemption')
    
    // sendEmailCertificate spelling error
    public static void sendEmailCerificate(List<Id> vppIds){
        sendEmail(vppIds);
    }

    @future(callout=true)
    public static void sendEmail(List<Id> vppIds){
        
        String virtualAccountTypeId = AdminUtility.getAccountRecordTypeId('Virtual_Account_Type');
        String sendCertificate = 'Certificate Send';
        String resendCertificate = 'Certificate Resend';
        String sentCertificate = 'Certificate Sent';
        String resentCertificate = 'Certificate Resent';

        try{
            //Get virtual account data
            Account vppAccount = [
                SELECT Id, 
                Name, 
                VAN__c, 
                SOURCE__c,
                RR_Loyalty_Account_ID__c, 
                GC_CA_Email_Certificate_Status__c, 
                Effective_Start_Date__c, 
                Credit_Expiration_Date__c, 
                Program_Name__c, 
                Prepaid_Credit_Amount__c, 
                Email_to_send_Certificate__c,
                RR_Opt_In_Cat_Rewards__c,
                RR_Cat_Rewards_Consent_Date__c,
                CurrencyIsoCode,
                Cat_Credit_Account_ID__c,
                Cat_Credit_Account_ID__r.RR_Opt_In_Cat_Rewards__c,
                Cat_Credit_Account_ID__r.RR_Cat_Rewards_Consent_Date__c
                FROM Account 
                WHERE RecordTypeId =: virtualAccountTypeId 
                AND Id =: vppIds 
                AND GC_CA_Email_Certificate_Status__c <> null
                WITH USER_MODE LIMIT 1
                ];

            string loyaltyId = vppAccount.RR_Loyalty_Account_ID__c;

            List<sObject> loyaltyCheck = AccessControllUtil.AccessCheck(loyaltyId);

            if (loyaltyCheck.isEmpty()) {
                throw new AuraHandledException('Insufficient Permissions');
            }

            //Get associated contact
            rewardsContactUtil contactRecord = new rewardsContactUtil();
            Contact con = contactRecord.getRewardsContact(loyaltyId);
            if(con != null){
                Boolean isSandBox = [SELECT IsSandbox FROM Organization LIMIT 1].isSandbox;
                AccountContactDetails details = new AccountContactDetails();
                if(isSandBox){
                    details.eventDefKey = GP_Properties__c.getInstance('GC_EventDefinitionKey_Sandbox').Long_Value__c;
                    details.contactId = con.Id+'FPD_DEV';
                }
                else{
                    details.eventDefKey = GP_Properties__c.getInstance('GC_EventDefinitionKey_Prod').Long_Value__c;
                    details.contactId = con.Id;
                }

                details.contactEmail = con.Email;
                details.name = vppAccount.Name;
                details.vanNum = vppAccount.VAN__c;
                details.sourceDB = vppAccount.SOURCE__c;
                details.language = con.Preferred_Language__c;
                details.program = vppAccount.Program_Name__c;
                details.creditAmount = string.valueOf(vppAccount.Prepaid_Credit_Amount__c);
                details.startDate = string.valueOf(vppAccount.Effective_Start_Date__c);
                details.expirationDate = string.valueOf(vppAccount.Credit_Expiration_Date__c);
                details.Virtual_Account_Id = vppAccount.Id;
                details.Loyalty_Account_Id = vppAccount.RR_Loyalty_Account_ID__c;
                details.Cat_Credit_Account_Id = vppAccount.Cat_Credit_Account_ID__c;
                details.optInCatRewards = String.valueOf(vppAccount.RR_Opt_In_Cat_Rewards__c);
                details.rewardsConsentDate = String.valueOf(vppAccount.RR_Cat_Rewards_Consent_Date__c);
                details.catOptInCatRewards = String.valueOf(vppAccount.Cat_Credit_Account_ID__r.RR_Opt_In_Cat_Rewards__c);
                details.catRewardsConsentDate = String.valueOf(vppAccount.Cat_Credit_Account_ID__r.RR_Cat_Rewards_Consent_Date__c);
                details.currencyIsoCode = String.valueOf(vppAccount.CurrencyIsoCode);

                string reqDetails = (string)JSON.serialize(details);
                GC_RR_SendRewardsCertificateEmail.ResponseWarpper result = GC_RR_SendRewardsCertificateEmail.sendCertEmail(reqDetails);
                
                //Update Data
                if(result.eventInstanceId != null && result.errorcode == null){
                    if(vppAccount.GC_CA_Email_Certificate_Status__c == sendCertificate){
                        vppAccount.GC_CA_Email_Certificate_Status__c = sentCertificate;
                    }
                    else if(vppAccount.GC_CA_Email_Certificate_Status__c == resendCertificate){
                        vppAccount.GC_CA_Email_Certificate_Status__c = resentCertificate;
                    }
                }
                //if(Schema.sObjectType.Account.fields.GC_CA_Email_Certificate_Status__c.isUpdateable()) {
                    Account acc = new Account(ID = vppAccount.Id, GC_CA_Email_Certificate_Status__c = vppAccount.GC_CA_Email_Certificate_Status__c);
                    new rewardsContactUtil().setEmailCertificate(acc);
                //}
            }
        } 
        catch (Exception e) {
            //System.debug(Logginglevel.ERROR, e.getMessage());
            System.debug('Generic Catch error at line 91');
        } 
    }
    
    //Adding without sharing method to grab the rewards contact since is being no returned and ignore record level sharing. 
    private without sharing class rewardsContactUtil{
    // Note that access level is SYSTEM_MODE here since this is inside Inner class
    private final GC_CVA_Utilities.SecureSave secureSave = new GC_CVA_Utilities.SecureSave(System.AccessLevel.SYSTEM_MODE); 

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

        public void setEmailCertificate(Account vppAccount){
            try{
                secureSave.doUpdate(vppAccount);
            }catch (Exception e) {
                throw new AuraHandledException(e.getMessage());
            }
        }
    }

    public class AccountContactDetails{
        public string Virtual_Account_Id;
        public string eventDefKey;
        public string contactId;
        public string contactEmail;
        public string name;
        public string vanNum;
        public string sourceDB;
        public string language;
        public string program;
        public string creditAmount;
        public string startDate;
        public string expirationDate;
        public string Loyalty_Account_Id;
        public string optInCatRewards;
        public string catOptInCatRewards;
        public string Cat_Credit_Account_Id;
        public string rewardsConsentDate;
        public string catRewardsConsentDate;
        public string currencyIsoCode;
    }
}