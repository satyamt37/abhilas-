/*
<!--
- @author  CAT FI Perficient
- @date    04 SEPTEMBER 2024
- @area    Customer Portal View
- @group
-
- @description
- This controller is used invoke resend process on cat credit international page
- @log
- =======================================================================================
- Date            Developer                            Description
- =======================================================================================
- 04 SEPT 2024   CAT FI Perficient (Sakshi Sayre)      Initial Creation
-->
*/
public with sharing class GC_CP_SendCatCreditsCertInvocation {
    public static Account getCatPrepaidAccountData(Id prepaidAccId){
        String prepaidRecordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type');
        Account catPrepaidAccountData = new Account();
        catPrepaidAccountData = [SELECT Id, Name, VAN__c, AccountNumber, 
                                    GC_CA_Email_Certificate_Status__c, RR_Loyalty_Account_ID__c,
                                    RR_Opt_In_Cat_Rewards__c, RR_Cat_Rewards_Consent_Date__c 
                                    FROM Account 
                                        WHERE RecordTypeId =: prepaidRecordTypeId AND Id =: prepaidAccId 
                                            AND GC_CA_Email_Certificate_Status__c <> null WITH USER_MODE LIMIT 1];
        return catPrepaidAccountData;
    }

    public static CPC_Prepaid_Credit__c getCatCreditData(Id prepaidCreditId){
        CPC_Prepaid_Credit__c catCreditData = new CPC_Prepaid_Credit__c();
        catCreditData = [SELECT Id, Name, Account__c, CPC_Email_Certificate_Status__c, CPC_Prepaid_Program__c, CPC_Prepaid_Program__r.Name,
                            CPC_Effective_Start_Date__c, Source__c, CPC_Amount_Issued__c,CurrencyIsoCode FROM CPC_Prepaid_Credit__c WHERE Id =: prepaidCreditId
                                WITH USER_MODE LIMIT 1];
        return catCreditData;
    }

    public static Account getCatCreditDataNA(Id virtualAccId){
        Account catCreditDataNA = new Account();
        catCreditDataNA = [SELECT Id, Name, Prepaid_Credit_Amount__c, Program_ID__c, Program_Name__c, Effective_Start_Date__c, 
                                  GC_CA_Email_Certificate_Status__c, SOURCE__c, Cat_Credit_Account_ID__c,RR_Loyalty_Account_ID__c,
                                  RR_Opt_In_Cat_Rewards__c, RR_Cat_Rewards_Consent_Date__c, CurrencyIsoCode,
                                  Cat_Credit_Account_ID__r.RR_Opt_In_Cat_Rewards__c, Cat_Credit_Account_ID__r.RR_Cat_Rewards_Consent_Date__c
                                FROM Account
                                WHERE Id =: virtualAccId WITH USER_MODE LIMIT 1];
        return catCreditDataNA;
    }

    @future(callout=true)
    public static void sendIntlCatCreditsEmail(List<Id> prepaidCreditIds, String contactId){
        Account catPrepaidAccountData;
        CPC_Prepaid_Credit__c catCreditData;
        Account catCreditDataNA;
        Contact contactDetail;

        String userId = UserInfo.getUserId();
        User u = [SELECT Id, Portal_Country__c, Country__c FROM User WHERE Id =: userId WITH USER_MODE LIMIT 1];
        GC_CP_Countries_Config__mdt countryRec = GC_CP_CatCreditsSummaryController.isInternationalCountry(u.Portal_Country__c);
        Boolean isNAUser = countryRec.Is_North_America_Enabled__c;

        ContactUtil classDeclaration = new ContactUtil();

        //contactId - Received from the selected contact by Internal User on MCF
        if(isNAUser){
            catCreditDataNA = getCatCreditDataNA(prepaidCreditIds[0]);
            catPrepaidAccountData = getCatPrepaidAccountData(catCreditDataNA.Cat_Credit_Account_ID__c);
            //NA - Rewards Contact
            contactDetail = classDeclaration.getContactInformationShare(prepaidCreditIds[0]);
        }
        else{
            catCreditData = getCatCreditData(prepaidCreditIds[0]);
            catPrepaidAccountData = getCatPrepaidAccountData(catCreditData.Account__c);
            //International - contact for selected contact Id
            contactDetail = classDeclaration.getContact(contactId);
            }
       
        try{
            if(contactDetail != null){
                Boolean isSandbox = [SELECT IsSandbox FROM Organization LIMIT 1].isSandbox;
                AccountContactDetails details = new AccountContactDetails();
                
                if(isSandbox){
                    details.eventDefKey = isNAUser ?  GP_Properties__c.getInstance('GC_CP_EventDefinitionKey_SandboxNA').Long_Value__c : GP_Properties__c.getInstance('GC_CP_EventDefinitionKey_SandboxIntl').Long_Value__c;
                    details.contactKey = contactDetail.Id + 'FPD_DEV';
                }
                else{
                    details.eventDefKey = isNAUser ? GP_Properties__c.getInstance('GC_CP_EventDefinitionKey_ProdNA').Long_Value__c : GP_Properties__c.getInstance('GC_CP_EventDefinitionKey_ProdIntl').Long_Value__c;
                    details.contactKey = contactDetail.Id;
                }
                
                // Preparing request details
                details.isNAResponse = isNAUser;
                details.contactId = contactDetail.Id;
                details.accountId = isNAUser ? catCreditDataNA.Id : catPrepaidAccountData.Id;
                details.accountName = isNAUser ? catCreditDataNA.Name : catPrepaidAccountData.Name;
                details.contactEmail = contactDetail.Email;
                details.contactPreferredLanguage = contactDetail.Preferred_Language__c;
                details.cpcPrepaidCreditId = isNAUser ? catCreditDataNA.Id : catCreditData.Id;
                details.programId = isNAUser ?  catCreditDataNA.Program_ID__c : catCreditData.CPC_Prepaid_Program__c;
                details.programName = isNAUser ?  catCreditDataNA.Program_Name__c : catCreditData.CPC_Prepaid_Program__r.Name;
                details.effectiveStartDate = isNAUser ?  string.valueOf(catCreditDataNA.Effective_Start_Date__c) : string.valueOf(catCreditData.CPC_Effective_Start_Date__c);
                details.source = isNAUser ?  string.valueOf(catCreditDataNA.SOURCE__c) : string.valueOf(catCreditData.Source__c);
                details.creditAmount = isNAUser ?  string.valueOf(catCreditDataNA.Prepaid_Credit_Amount__c) : string.valueOf(catCreditData.CPC_Amount_Issued__c);
                
                //
                details.Loyalty_Account_Id =   isNAUser ? string.valueOf(catCreditDataNA.RR_Loyalty_Account_ID__c) : string.valueOf(catPrepaidAccountData.RR_Loyalty_Account_ID__c) ;
                details.optInCatRewards =   isNAUser ? string.valueOf(catCreditDataNA.RR_Opt_In_Cat_Rewards__c) : string.valueOf(catPrepaidAccountData.RR_Opt_In_Cat_Rewards__c) ;
                details.rewardsConsentDate =   isNAUser ? string.valueOf(catCreditDataNA.RR_Cat_Rewards_Consent_Date__c) : string.valueOf(catPrepaidAccountData.RR_Cat_Rewards_Consent_Date__c) ;
                details.currencyIsoCode =   isNAUser ? string.valueOf(catCreditDataNA.currencyIsoCode) : string.valueOf(catCreditData.currencyIsoCode) ;
                
                if (isNAUser){
                    details.Cat_Credit_Account_Id =   string.valueOf(catCreditDataNA.Cat_Credit_Account_ID__c);
                    details.catRewardsConsentDate =   string.valueOf(catCreditDataNA.Cat_Credit_Account_ID__r.RR_Cat_Rewards_Consent_Date__c);
                    details.catOptInCatRewards =   string.valueOf(catCreditDataNA.Cat_Credit_Account_ID__r.RR_Opt_In_Cat_Rewards__c);
                
                }
                
                //

                // Searializing the details
                String detailsJSON = (String)JSON.serialize(details);
                // Invoke the class
                GC_CP_SendCatCreditsEmailCertificate.ResponseWarpper result = GC_CP_SendCatCreditsEmailCertificate.sendEmailCertificate(detailsJSON);

                if(isNAUser){
                    //GC_CP_SendCatCreditsEmailCertificate.ResponseWarpper result = GC_CP_SendCatCreditsEmailCertificate.sendEmailCertificate(detailsJSON);
                    Boolean resendStatus = (catCreditDataNA.GC_CA_Email_Certificate_Status__c == GC_Constants.CERTIFICATE_RESEND); 
                    
                    if(result.eventInstanceId != null && result.errorcode == null && resendStatus){
                        catCreditDataNA.GC_CA_Email_Certificate_Status__c = GC_Constants.CERTIFICATE_RESENT;
                    }
                    // Update Virtual Accounts Email Certificate Status
                    if(Schema.sObjectType.Account.fields.GC_CA_Email_Certificate_Status__c.isUpdateable()) {
                        Account catCredit = new Account(ID = catCreditDataNA.Id, GC_CA_Email_Certificate_Status__c = catCreditDataNA.GC_CA_Email_Certificate_Status__c);
                        Update catCredit;
                    }
                }
                else{
                    //GC_CP_SendCatCreditsEmailCertificate.ResponseWarpper result = GC_CP_SendCatCreditsEmailCertificate.sendEmailCertificate(detailsJSON);
                    Boolean resendStatus = (catCreditData.CPC_Email_Certificate_Status__c == GC_Constants.CERTIFICATE_RESEND); 
                        
                    if(result.eventInstanceId != null && result.errorcode == null && resendStatus){
                        catCreditData.CPC_Email_Certificate_Status__c = GC_Constants.CERTIFICATE_RESENT;
                    }
                    // Update Cat Credits Email Certificate Status
                    if(Schema.sObjectType.CPC_Prepaid_Credit__c.fields.CPC_Email_Certificate_Status__c.isUpdateable()) {
                        CPC_Prepaid_Credit__c catCredit = new CPC_Prepaid_Credit__c(ID = catCreditData.Id, CPC_Email_Certificate_Status__c = catCreditData.CPC_Email_Certificate_Status__c);
                        Update catCredit;
                    }
                }
            }
        }catch(Exception ex){
            System.debug('Exception Caught in sendIntlCatCreditsEmail');
        }
    }

    without sharing class ContactUtil{   
        //Fetch the contact details for the selected contact    
        public Contact getContact(String conId){
            Contact con = [
                SELECT Id, 
                Email, 
                Preferred_Language__c 
                FROM Contact 
                WHERE Id =: conId 
                WITH USER_MODE
                LIMIT 1
            ];
            return con;
        }

        // Fetch the Rewards Contact Details
        private Contact getContactInformationShare(Id catCreditRowId){
            contact queryResult = [SELECT Id, Email, Name, Account.RecordType.DeveloperName, Account.Name, Account.Id, Eligible_for_SMC__c, Preferred_Language__c 
                            FROM Contact WHERE 
                                AccountId =: catCreditRowId
                                AND Contact_Type__c = 'Other'
                                AND Role__c = 'Rewards'
                                AND Email <> null
                                AND Inactive__c = false
                                WITH SECURITY_ENFORCED
                                ORDER BY Account.RecordType.DeveloperName DESC
                                LIMIT 1];
            return queryResult;
        }    
    }

    public class AccountContactDetails{
        public Boolean isNAResponse;
        public String contactKey;
        public String eventDefKey;
        public String contactId;
        public String contactEmail;
        public String contactPreferredLanguage;
        public String accountId;
        public String accountName;
        public String source;
        public String programId;
        public String programName; 
        public String cpcPrepaidCreditId;
        public String creditAmount;
        public String effectiveStartDate;
        //New Fields 
        public String Loyalty_Account_Id; 
        public String optInCatRewards;
        public String catRewardsConsentDate;
        public String currencyIsoCode;
        public string catOptInCatRewards;
        public string Cat_Credit_Account_Id;
        public string rewardsConsentDate;
        
        
    }
}