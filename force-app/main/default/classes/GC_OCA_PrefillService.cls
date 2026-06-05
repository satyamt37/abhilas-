/**  
 ** @description
 * Summary:  GC_OCA_PrefillService provides cacheable prefill data for businesness info and applicant info page.
 *
 * @changes
 * ----------------------------------------------------------------------------
 * Date     Developer   Description
 * -----------------------------------------------------------------------------
 * 12/01/26   Aishwarya      provides cacheable prefill data 
 */

 public with sharing class GC_OCA_PrefillService {

    public enum OCA_STATUS {
        SUBMITTED
    }

    public class PrefillResponse {
        @AuraEnabled public Id sourceOcaId;
        
        @AuraEnabled public String dcn;                     // Account__r.DCN__c
        @AuraEnabled public String tradeName;               // Account__r.Cust_DBA__c
        @AuraEnabled public String industry;                // Account__r.OCA_Industry__c
        @AuraEnabled public String businessStartDate;       // Account__r.Cust_Business_Start_Date__c
        
        @AuraEnabled public String businessType;            // Business_Type__c
        @AuraEnabled public String subCicCode;              // Sub_CIC_Code__c
        @AuraEnabled public String fein;                    // Federal_Tax_ID_Number__c
        @AuraEnabled public String numberOfEmployees;       // Dual_Number_of_Employees__c
        @AuraEnabled public String  businessPhone;          // Business_Phone__c  

        // Dealer prefill
        @AuraEnabled public Id dealerId;                    // Dealer_Name__c (lookup/id)
        @AuraEnabled public String dealerName;             // Dealer_Name__r.Name (label) if resolvable
    }

    @AuraEnabled(cacheable=true)
    public static PrefillResponse getLatestPrimaryApplicantPrefill() {
        // Get current user's ContactId
        User currentUser = [SELECT ContactId FROM User WHERE Id = :UserInfo.getUserId() WITH SECURITY_ENFORCED LIMIT 1];
        if (currentUser.ContactId == null) return null;

        Id targetOcaId = getLatestSubmittedOcaId(currentUser.ContactId);
        if (targetOcaId == null) return null;

        List<Online_Credit_Application__c> ocaList = [
            SELECT Id,
                   Account__r.DCN__c,
                   Account__r.Cust_DBA__c,
                   Business_Type__c,
                   Business_Phone__c,
                   Federal_Tax_ID_Number__c,
                   Dual_Number_of_Employees__c,
                   Dealer_Name__c,
                   Dealer_Name__r.Name
            FROM Online_Credit_Application__c
            WHERE Id = :targetOcaId
             WITH SECURITY_ENFORCED
            LIMIT 1 
        ];
   
        if (ocaList.isEmpty()) return null;

        Online_Credit_Application__c oca = ocaList[0];

        PrefillResponse resp = new PrefillResponse();
        resp.sourceOcaId = oca.Id;
        resp.businessPhone = oca.Business_Phone__c;
        if (oca.Account__r != null) {
            resp.dcn = oca.Account__r.DCN__c;
            resp.tradeName = oca.Account__r.Cust_DBA__c;
        }
        resp.businessType = oca.Business_Type__c;
        resp.fein = oca.Federal_Tax_ID_Number__c;
        resp.numberOfEmployees = oca.Dual_Number_of_Employees__c;

        // Dealer prefill mapping
        resp.dealerId = oca.Dealer_Name__c;
       // system.debug('resp.dealerId = ' + resp.dealerId);

        if (resp.dealerId != null) {
           //The running user does not have sharing access to this Account(Dealer_Name__c).
            AccountDataHelper helper = new AccountDataHelper();
            resp.dealerName = helper.getAccountName(resp.dealerId);
        }

        //system.debug('final resp = ' + resp);
        return resp;
    }

   

    public class ApplicantPrefillResponse {
        @AuraEnabled public Id sourceOcaId;
        @AuraEnabled public String businessContactMiddleName;
        @AuraEnabled public String ownerOwnershipPercent; // Online_Credit_Application_Owner__r.of_Ownership__c
        @AuraEnabled public String ownerResided3Years; // Online_Credit_Application_Owner__r.Have_you_resided_at_this_address_for_3__c
        @AuraEnabled public Boolean areYouOCAOwner; // Are_you_oca_owner__c
        @AuraEnabled public String priorBankruptcy; // Prior_Bankruptcy__c
        @AuraEnabled public String isMobilePhone;   //Is_this_a_mobile_phone__c
    }

  @AuraEnabled(cacheable=true)
  public static ApplicantPrefillResponse getApplicantPrefillFromOldOCA() {
      User currentUser = [SELECT ContactId FROM User WHERE Id = :UserInfo.getUserId() WITH SECURITY_ENFORCED LIMIT 1];
      if (currentUser.ContactId == null) return null;

      Id targetOcaId = getLatestSubmittedOcaId(currentUser.ContactId);
      if (targetOcaId == null) return null;

      
    //  Fetch parent OCA fields first to check the "Are you owner" value
    List<Online_Credit_Application__c> targetOcaList = [
        SELECT Id,
               Are_you_oca_owner__c,
               Prior_Bankruptcy__c,
               Business_Contact__r.Middle_Name__c
        FROM Online_Credit_Application__c
        WHERE Id = :targetOcaId
        WITH SECURITY_ENFORCED
        LIMIT 1
    ];
    
    if (targetOcaList.isEmpty()) return null;
    Online_Credit_Application__c targetOca = targetOcaList[0];

    //  Bypass owner query if "Are you OCA owner" is false
    if (targetOca.Are_you_oca_owner__c == false) {
        ApplicantPrefillResponse ocaResp = new ApplicantPrefillResponse();
        ocaResp.sourceOcaId = targetOca.Id;
        ocaResp.areYouOCAOwner = false;
        ocaResp.priorBankruptcy = targetOca.Prior_Bankruptcy__c;
        ocaResp.businessContactMiddleName = (targetOca.Business_Contact__r != null) ? 
                                                 targetOca.Business_Contact__r.Middle_Name__c : null;
        
        return ocaResp; 
    }
    
    // Only run this if "Are you OCA owner" is true
      List<Online_Credit_Application_Owner__c> ownerList = [
          SELECT Id,
                 of_Ownership__c,
                 Have_you_resided_at_this_address_for_3__c,
                 Is_this_a_mobile_phone__c,
                 Online_Credit_Application__r.Id,
                 Are_you_an_Owner_of_this_Business__c,
                 Online_Credit_Application__r.Are_you_oca_owner__c,
                 Online_Credit_Application__r.Prior_Bankruptcy__c,
                 Online_Credit_Application__r.Business_Contact__r.Middle_Name__c
          FROM Online_Credit_Application_Owner__c
          WHERE Is_Primary__c = true
            AND Online_Credit_Application__c = :targetOcaId
          WITH SECURITY_ENFORCED
          LIMIT 1
      ];
      if (ownerList.isEmpty()) return null;

      Online_Credit_Application_Owner__c owner = ownerList[0];
      Online_Credit_Application__c parentOca = owner.Online_Credit_Application__r;
      Contact bizContact = parentOca.Business_Contact__r;

      ApplicantPrefillResponse resp = new ApplicantPrefillResponse();
      resp.sourceOcaId = parentOca.Id;

      if (bizContact != null) {
          resp.businessContactMiddleName = bizContact.Middle_Name__c;
      }

      resp.ownerOwnershipPercent = owner.of_Ownership__c;
      resp.ownerResided3Years = owner.Have_you_resided_at_this_address_for_3__c;
      resp.areYouOCAOwner = parentOca.Are_you_oca_owner__c;
      resp.priorBankruptcy = parentOca.Prior_Bankruptcy__c;
      resp.isMobilePhone = owner.Is_this_a_mobile_phone__c;
      return resp;
  }
    /**
     * Returns the latest submitted OCA Id for a given Business Contact.
     * Uses history of Status__c to find the most recent transition where OldValue was SUBMITTED.
     */
    private static Id getLatestSubmittedOcaId(Id businessContactId) {
        if (businessContactId == null) return null;

        List<Online_Credit_Application__History> historyList = [
            SELECT ParentId, OldValue, NewValue
            FROM Online_Credit_Application__History
            WHERE Field = 'Status__c'
              AND Parent.Business_Contact__c = :businessContactId
            WITH SECURITY_ENFORCED
            ORDER BY CreatedDate DESC
            LIMIT 20
        ];

        for (Online_Credit_Application__History h : historyList) {
            if (String.valueOf(h.OldValue) == String.valueOf(OCA_STATUS.SUBMITTED)) {
                return h.ParentId;
            }
        }
        return null;
    }
     private without sharing class AccountDataHelper {
        public String getAccountName(Id accId) {
            // This query runs in "System Mode" because of 'without sharing'
            List<Account> accs = [SELECT Name FROM Account WHERE Id = :accId WITH SYSTEM_MODE LIMIT 1] ;
           // system.debug('accs iffffff = '+accs );
            return accs.isEmpty() ? null : accs[0].Name;
        }
    }
}