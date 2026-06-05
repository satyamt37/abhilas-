/*
* Author: Anupam Shrivastava (Perficient)
* Year: 2023
* Description : Used in Enroll/Manage Direct Debit case creation
*/
public with sharing class GC_CA_DirectDebitEnrollmentCaseCreation {
    @AuraEnabled
    public static Boolean handleCaseCreation(String caseType, String caseDetails) {
        try {
            
            CaseDetailsWrapper wrapper = new CaseDetailsWrapper();
            wrapper = (CaseDetailsWrapper) JSON.deserialize(caseDetails, CaseDetailsWrapper.class);
            // System.debug('wrapper '+wrapper);
            List<AccountDetails> accList = GC_CA_DirectDebitEnrollmentCaseCreation.deserializeWrapperList(wrapper.accountId);
            
            List<Id> accountIds = new List<Id>();
            for(AccountDetails account : accList) {
                accountIds.add(account.accountId);
            }

            // Added Account check with user_mode
            list<account> lstAcc = [select Id from Account where Id IN:accountIds with USER_MODE ];
            if(lstAcc.isEmpty()){
                return false;
            }
            // System.debug('accountIds '+accountIds);
            Boolean hasDuplicateCase = new CaseUtil().hasDuplicateCase(accountIds);
            // System.debug('hasDuplicateCase '+hasDuplicateCase);
            return hasDuplicateCase ? false : createCase(caseType, wrapper);
        } catch(Exception e) {
            // System.debug('getMessage '+e.getMessage());
            // System.debug('getLineNumber '+e.getLineNumber());
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    private static Boolean createCase(String caseType, CaseDetailsWrapper wrapper) {
        try {
            List<GC_AutoPay__mdt> autopayDetails = new List<GC_AutoPay__mdt>();
            autopayDetails = [SELECT Id, GC_AutoPay_Status__c, GC_AutoPay_Type__c, GC_AutoPay_SubType1__c,GC_AutoPay_CBA_SubType1__c,
                              GC_AutoPay_ACTName__c, GC_AutoPay_BankName__c, GC_AutoPay_RoutingNumber__c, GC_AutoPay_ACTNumber__c, GC_AutoPay_Case_Origin__c, GC_AutoPay_Source_AU__c,
                              GC_AutoPay_Subject_Enrolment_AU__c,GC_AutoPay_Subject_Manage_AU__c
                              FROM GC_AutoPay__mdt 
                              WITH USER_MODE];
            List<Case> cases = new List<Case>();
            List<AccountDetails> accList = GC_CA_DirectDebitEnrollmentCaseCreation.deserializeWrapperList(wrapper.accountId);
            // System.debug('accList '+accList);
            String queueId = GC_CA_DirectDebitEnrollmentCaseCreation.getQueue();
            // System.debug('queueId '+queueId);
            String accountIdValue = '';
            Case caseObj = new Case();
            caseObj.Type = autopayDetails[0].GC_AutoPay_Type__c;
            caseObj.Subject = wrapper.subject;
            caseObj.Source__c = autopayDetails[0].GC_AutoPay_Source_AU__c;
            caseObj.Status = autopayDetails[0].GC_AutoPay_Status__c;
            caseObj.Sub_Type__c = 'Direct Debit - AU';
            caseObj.Sub_Type_1__c = caseType == 'Enrol' || caseType == 'Manage' ?autopayDetails[0].GC_AutoPay_CBA_SubType1__c: autopayDetails[0].GC_AutoPay_SubType1__c;
            caseObj.Description = createDescription(caseType, wrapper, accList, autopayDetails[0]);
            caseObj.Origin = autopayDetails[0].GC_AutoPay_Case_Origin__c;
            caseObj.ACH_Details__c = autopayDetails[0].GC_AutoPay_ACTName__c+' '+wrapper.accountName+'\r\n'+
                autopayDetails[0].GC_AutoPay_BankName__c+' '+wrapper.bankName+'\r\n'+
                autopayDetails[0].GC_AutoPay_RoutingNumber__c+' '+wrapper.bsbNumber+'\r\n'+
                'Bank Account Number'+' '+wrapper.accountNumber; 
            for (Integer i = 0; i < accList.size(); i++){
                accountIdValue = String.valueOf(accList[i].accountId);
            }
            caseObj.AccountId =accountIdValue;
            caseObj.OwnerId = String.isNotEmpty(queueId) ? queueId : null;
            caseObj.Bank_Account_Number__c = wrapper.accountNumber; //Bug 73491
            
            cases.add(caseObj);
            SObjectAccessDecision createdCases = Security.stripInaccessible(
                AccessType.CREATABLE,
                cases
            );
            insert as user createdCases.getRecords();
            return true;
        } catch (Exception e) {
            System.debug('Error Message '+e.getMessage());
            System.debug('Error Line '+e.getLineNumber());
            return false;
        }
    }
    
    private static String createDescription(String caseType, CaseDetailsWrapper wrapper, List<AccountDetails> lstAccData, GC_AutoPay__mdt autopayDetails) {
        String description = UserInfo.getFirstName()+'\n';
        description += UserInfo.getLastName() + '\n';
        description += UserInfo.getUserEmail() + '\n';
        for(AccountDetails acc : lstAccData) {
            description += acc.accNumber+ ' '+ acc.accName + '\n';
        }
        description += caseType == 'Enrol' ? autopayDetails.GC_AutoPay_Subject_Enrolment_AU__c + '\n': autopayDetails.GC_AutoPay_Subject_Manage_AU__c+'\n';
        description += wrapper.paymentOption + '\n';
        return description;
    }
    
    
    private static List<AccountDetails> deserializeWrapperList(String returnacctlist) {
        List<AccountDetails> acList = new List<AccountDetails>();
        acList = (List<AccountDetails>)System.JSON.deserialize(returnacctlist, List<AccountDetails>.class);
        return acList;
    }
    
    private static String getQueue() {
        String queueName = '';
        String queueId = '';
        String locale = [SELECT Id, Portal_Country__c FROM User WHERE Id =: UserInfo.getUserId() WITH USER_MODE].Portal_Country__c;
        //  System.debug('locale '+locale);
        
        List<TA_Country__c> countrySettings=[SELECT Id,Name,GC_CatCard_AutoPay_Enroll_Queue__c,Country_Code__c FROM TA_Country__c WHERE Country_Code__c =: locale WITH USER_MODE] ;
        //  System.debug('countrySettings '+countrySettings);
        
        if (countrySettings.size()>0)
        {
            queueName= countrySettings[0].GC_CatCard_AutoPay_Enroll_Queue__c;
            // System.debug('queueName '+queueName);
            //not using USER_MODE as customer may not have access to the Queue records.
            queueId = [SELECT Id FROM Group WHERE Type = 'Queue' AND DeveloperName=:queueName LIMIT 1].Id;
            // System.debug('queueId '+queueId);
            
        }
        return String.isNotEmpty(queueId) ? queueId : null;
    }
    
    public class CaseDetailsWrapper {
        public String type;
        public String subject;
        public String description;
        public String accountId;
        public String accountName;
        public String accountNumber;
        public String bankName;
        public String paymentOption;
        public String status;
        public String subType;
        public String bsbNumber;   
    }
    
    public class AccountDetails {
        public String accName;
        public String accNumber;
        public String accNumber1;
        public String accountId;
        public Boolean directdebit;
    }
    
    //Created this without sharing class as customer user will not have access to Case records.
    private without sharing class CaseUtil {
        private Boolean hasDuplicateCase(List<Id> accountIds) {
            System.debug('accountIds: ' + accountIds);
            if (accountIds.size() > 0) {
                // [SeanBegna] Get the last ID here since we seem to use the last account to create the case below
                Id accID = accountIds[accountIds.size() - 1];
                System.debug('accID: ' + accID);
                List<Case> caseList = new List<Case>();
                try {
                    caseList = [
                        SELECT Id
                        FROM Case
                        WHERE AccountId =: accID
                        AND Status = 'Open'
                        AND Type = 'Cash Apps Instructions'
                        AND Sub_Type__c LIKE 'Direct Debit%'
                        AND Subject IN ('Direct Debit Set Up', 'Manage Direct Debit', 'Enrol Direct Debit', 'Direct Debit Cancellation')
                        WITH SECURITY_ENFORCED
                        LIMIT 1
                    ];
                    System.debug('Query caseList: ' + caseList);
                } catch(Exception e) {
                    System.debug(Logginglevel.ERROR, e.getMessage());
                    System.debug(Logginglevel.INFO, e.getStackTraceString());
                    throw new AuraHandledException(e.getMessage());
                }
                if (caseList != null && caseList.size() > 0) {
                    return true;
                }
            }
            return false;
        }
        
    } 
}