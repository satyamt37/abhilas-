public with sharing class GC_RR_SendRewardsCertificateInvocationMX {
    @InvocableMethod (label='Send Certificate For MX' description='Send Rewards Certificate Email On Redemption For MX')
    public static void sendEmailCerificateMX(List<Id> prepaidCreditIds){
        sendEmailMX(prepaidCreditIds);
    }

    public static Account getCatPrepaidAccountData(Id prepaidAccId){
        String prepaidRecordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type');
        Account catPrepaidAccountData = new Account();
        catPrepaidAccountData = [ SELECT 
            Id, 
            Name, 
            Source__c,
            VAN__c,
            AccountNumber,
            CPC_Prepaid_Credit_Account_Balance__c,
            GC_CA_Email_Certificate_Status__c,
            RR_Loyalty_Account_ID__c,
            RR_Opt_In_Cat_Rewards__c,
            RR_Cat_Rewards_Consent_Date__c
            FROM Account 
            WHERE RecordTypeId =: prepaidRecordTypeId 
            AND Id =: prepaidAccId 
            AND GC_CA_Email_Certificate_Status__c <> null 
            WITH USER_MODE 
            LIMIT 1
        ];
        return catPrepaidAccountData;
    }

    public static CPC_Prepaid_Credit__c getCatCreditData(Id prepaidCreditId){
        CPC_Prepaid_Credit__c catCreditData = new CPC_Prepaid_Credit__c();
        catCreditData = [SELECT Id, Name, CPC_Amount_Remaining__c, CPC_Expiration_Date__c, Account__c , CPC_Email_Certificate_Status__c, CPC_Effective_Start_Date__c,  CPC_Amount_Issued__c, CPC_Prepaid_Program__c,CurrencyIsoCode
            FROM CPC_Prepaid_Credit__c
            WHERE Id =: prepaidCreditId
            WITH USER_MODE 
            LIMIT 1
        ];
        return catCreditData;
    }

    @future(callout=true)
    public static void sendEmailMX(List<Id> prepaidCreditIds){
        String sendCertificate = 'Certificate Send';
        String resendCertificate = 'Certificate Resend';
        String sentCertificate = 'Certificate Sent';
        String resentCertificate = 'Certificate Resent';

        try{
            CPC_Prepaid_Credit__c catCreditData = getCatCreditData(prepaidCreditIds[0]);
            Account catPrepaidAccountData = getCatPrepaidAccountData(catCreditData.Account__c);
            String ltyAccId = catPrepaidAccountData.RR_Loyalty_Account_ID__c;
            rewardsContactUtil classDeclaration = new rewardsContactUtil();
            Contact rewardContact = classDeclaration.getRewardsContact(ltyAccId);

            if(rewardContact != null){
                Boolean isSandbox = [SELECT IsSandbox FROM Organization LIMIT 1].isSandbox;
                AccountContactDetails details = new AccountContactDetails();
                
                if(isSandbox){
                    details.eventDefKey = GP_Properties__c.getInstance('GC_EventDefinitionKey_SandboxMX').Long_Value__c;
                    details.contactKey = rewardContact.Id + 'FPD_DEV';
                }
                else{
                    details.eventDefKey = GP_Properties__c.getInstance('GC_EventDefinitionKey_ProdMX').Long_Value__c;
                    details.contactKey = rewardContact.Id;
                }
                
                details.contactId = rewardContact.Id;
                details.accountId = catPrepaidAccountData.Id; // Cat Credit Account
                details.accNumber = catPrepaidAccountData.AccountNumber; // Cat Credit Account
                details.accountName = catPrepaidAccountData.Name; // Cat Credit Account
                details.contactEmail = rewardContact.Email; // Rewards Contact
                details.contactPreferredLanguage = rewardContact.Preferred_Language__c; // Rewards Contact
                details.cpcAmountRemaining = string.valueOf(catCreditData.CPC_Amount_Remaining__c); // Cat Credit
                details.cpcExpirationDate = string.valueOf(catCreditData.CPC_Expiration_Date__c); // Cat Credit
                details.cpcPrepaidCreditAccBalance = string.valueOf(catPrepaidAccountData.CPC_Prepaid_Credit_Account_Balance__c); // Cat Credit Account
                details.cpcPrepaidCreditId = catCreditData.Id; // Cat Credit
                details.cpcPrepaidProgramName = catCreditData.Name; // Cat Credit
                //New 2fa
                details.cpcEffectiveStartDate = string.valueOf(catCreditData.CPC_Effective_Start_Date__c);// Cat Credit
                details.Account_SOURCE_c = string.valueOf(catPrepaidAccountData.Source__c);// Cat Credit
                details.CPC_Prepaid_Credit_c_CPC_Amount_Issued_c = string.valueOf(catCreditData.CPC_Amount_Issued__c);// Cat Credit
                details.CPC_Prepaid_Program_c_Id = string.valueOf(catCreditData.CPC_Prepaid_Program__c);// Cat Credit
                
                details.Loyalty_Account_Id =  string.valueOf(catPrepaidAccountData.RR_Loyalty_Account_ID__c);
                details.optInCatRewards =  string.valueOf(catPrepaidAccountData.RR_Opt_In_Cat_Rewards__c);
                details.catRewardsConsentDate =  string.valueOf(catPrepaidAccountData.RR_Cat_Rewards_Consent_Date__c);
                details.currencyIsoCode =  string.valueOf(catCreditData.CurrencyIsoCode);

                String detailsJSON = (String)JSON.serialize(details);
                GC_RR_SendRewardsCertificateEmailMX.ResponseWarpper result = GC_RR_SendRewardsCertificateEmailMX.sendCertEmailMX(detailsJSON);
                //Boolean sendStatus = (catCreditData.CPC_Email_Certificate_Status__c == sendCertificate);
                //Boolean resendStatus = (catCreditData.CPC_Email_Certificate_Status__c == resendCertificate); 
                
                if(result.eventInstanceId != null && result.errorcode == null){
                    if(catCreditData.CPC_Email_Certificate_Status__c == sendCertificate){
                        catCreditData.CPC_Email_Certificate_Status__c = sentCertificate;
                    }
                    else if(catCreditData.CPC_Email_Certificate_Status__c == resendCertificate){
                        catCreditData.CPC_Email_Certificate_Status__c = resentCertificate;
                    }
                }

                //if(Schema.sObjectType.CPC_Prepaid_Credit__c.fields.CPC_Email_Certificate_Status__c.isUpdateable()) {
                    CPC_Prepaid_Credit__c catCredit = new CPC_Prepaid_Credit__c(ID = catCreditData.Id, CPC_Email_Certificate_Status__c = catCreditData.CPC_Email_Certificate_Status__c);
                    new rewardsContactUtil().setCatCreditEmailCertificate(catCredit);
                    //Update catCredit;
                //}
            }
        }catch(Exception ex){
            System.debug('Exception Caught');
        }
    }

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
        
        public void setCatCreditEmailCertificate(CPC_Prepaid_Credit__c catCredit){
            try{
                secureSave.doUpdate(catCredit);
            }catch (Exception e) {
                throw new AuraHandledException(e.getMessage());
            }
        }
    }

    public class AccountContactDetails{
        public String contactKey;
        public String eventDefKey;
        public String contactId;
        public String contactEmail;
        public String contactPreferredLanguage;
        public String accountId;
        public String accountName;
        public String accNumber;
        public String cpcPrepaidCreditAccBalance;
        public String cpcPrepaidProgramName; 
        public String cpcPrepaidCreditId;
        public String cpcAmountRemaining;
        public String cpcExpirationDate;
        public String cpcEffectiveStartDate;
        public String  Account_SOURCE_c; //Source Account
        public String CPC_Prepaid_Credit_c_CPC_Amount_Issued_c;//CPC_Prepaid_Credit__c.CPC_Amount_Issued__c
        public String CPC_Prepaid_Program_c_Id;//CPC_Prepaid_Program__c Id
        public String Loyalty_Account_Id; 
        public String optInCatRewards;
        public String catRewardsConsentDate;
        public String currencyIsoCode;
        
    }
}