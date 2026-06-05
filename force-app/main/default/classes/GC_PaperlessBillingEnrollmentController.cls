/**
 *  Created By      :   Clay Phillips
 *  Created Date    :   2025-02-26
 *  @description    :   Controller to handle paperless billing enrollment and retrieve ennrollment status
 ******************************************************************************
 * Date             Developer                               Description       
 ******************************************************************************
 * 26 FEB 2025      CAT FI Perficient (Clay Phillips)       Initial Creation
**/

public with sharing class GC_PaperlessBillingEnrollmentController {
    @AuraEnabled
	public static Boolean enrollInPaperlessBilling(String contactId, String accountId) {
        //accountId is sanitized below in getEnrollmentStatus() which is called on line 27
        Boolean isSuccess = false;
        try{
            List<User> users = [Select Id,
                                       ContactId,
                                       Country__c,
                                       Portal_Country__c,
                                       AlertsEmail7__c,
                                       Contact.Email
                                       FROM User
                                       WHERE ContactId = :contactId
                                       WITH USER_MODE];
            if(users != null && users.size() > 0){
                if(getEnrollmentStatus(accountId) == null){
                    Boolean caseCreated = createEnrollment(users[0], accountId);
                    if(caseCreated){
                        isSuccess = true;
                        if(users[0].AlertsEmail7__c == false){
                            users[0].AlertsEmail7__c = true;

                            // Using SYSTEM MODE to update user details since profiles dont have update access on User object.
                            Database.SaveResult sr = Database.Update(users[0], System.AccessLevel.SYSTEM_MODE);
                        }
                    }
                }
            } 
        } catch(exception ex){
            System.debug('**Exception **' + ex.getMessage());
        }
        return isSuccess;
    }

    @AuraEnabled(cacheable=true)
	public static String getEnrollmentStatus(String accountId) {
        List<Account> accounts = [SELECT Id FROM Account WHERE Id = :accountId WITH USER_MODE];
        if(accounts != null && accounts.size() > 0){
            try{
                List<Case> cases = [SELECT Id,
                                           Type,
                                           Status,
                                           Subject
                                           FROM Case
                                           WHERE AccountId = :accountId
                                           AND Status = 'Open'
                                           AND Type = 'Billing Requests' //not a current picklist value
                                           AND Subject = :System.Label.GC_PaperlessBillingCaseSubject
                                           WITH USER_MODE]; 
                if(cases != null && cases.size() > 0){
                    return cases[0].Status;
                } else { 
                    return null;
                }
            } catch(exception ex){
                System.debug('**Exception **' + ex.getMessage());
                return 'Do not create';
            }
        } else{
            return 'Do not create';
        }
    }

    private static Boolean createEnrollment(User user, String accountId){
        Boolean isSuccess = false;
        try{
            Case enrollmentCase = new Case();
            enrollmentCase.Type = 'Billing Requests';
            enrollmentCase.Status = 'Open';
            enrollmentCase.Priority = 'Medium';
            enrollmentCase.Country__c = user.Country__c;
            enrollmentCase.Portal_Country__c = user.Portal_Country__c;
            enrollmentCase.Subject = System.Label.GC_PaperlessBillingCaseSubject;
            enrollmentCase.Description = System.Label.GC_PaperlessBillingCaseDescription;
            enrollmentCase.AccountId = accountId;
            enrollmentCase.ContactId = user.ContactId;
            enrollmentCase.SuppliedEmail = user.Contact.Email;
            
            List<TA_Country__c> countries = [SELECT Id, GC_CA_Paperless_Billing_Enrollment_Queue__c, Country_Code__c FROM TA_Country__c WHERE Country_Code__c = :user.Portal_Country__c WITH USER_MODE];
            if(countries != null && countries.size() > 0){
                List<Group> queues = [SELECT Id FROM Group WHERE Name = :countries[0].GC_CA_Paperless_Billing_Enrollment_Queue__c AND Type = 'Queue' WITH USER_MODE];
                if(queues != null && queues.size() > 0){
                    enrollmentCase.OwnerId = queues[0].Id;
                    insert AS USER enrollmentCase;
                    isSuccess = true;
                    // System.debug('enrollmentCase:  ' + enrollmentCase);
                }
            }
        } catch(exception ex){
            System.debug('**Exception **' + ex.getMessage());
        }

        return isSuccess;
    }
}