//This is handler for credit decision trigger
// Modified by Santoshi (Perficient) on 8/04/2021 for code optimization

public without sharing class GC_OCA_CA_CreditDecisionTriggerHelper {
   public static final String APPROVED = 'Approved';
   public static final String DECLINE = 'Decline';
   public static final String DECLINED = 'Declined';
   public static final String CAT_CARD_RECORD_TYPE_DEVELOPER_NAME = 'Cat_Card_Record_Type';
   public static final String OCA_RETAIL_RECORD_TYPE_DEVELOPER_NAME = 'OCA_Retail_Record_Type';
   public static Final String EXECUTE_DECISION = 'ExcuteAlwaysCreditDecisionLogic';
   public static void getCreditdecisionList(List < Credit_Decision__c > creditDecisionList, Map < Id, Credit_Decision__c > triggerOldMap) {
      Boolean DO_NOTEXECUTE_LOGIC = UtilityCRMService.isTriggerEnabled(EXECUTE_DECISION);
      try {
         Set < Id > creditDeicsionIdSet = new Set < Id > ();
         Set < String > creditAppIdSet = new Set < String > ();
         for (Credit_Decision__c cd: creditDecisionList) {
            system.debug('creditDecisionList==' + creditDecisionList);

            if (trigger.isInsert) {
               if (!String.isblank(cd.Credit_Decision__c)) {
                  creditDeicsionIdSet.add(cd.Id);
                  creditAppIdSet.add(cd.Credit_App__c);
                  //   system.debug('Credit_App_Number__c=='+cd.Credit_App__r.Credit_App_Number__c);
               }
            } else if (trigger.isUpdate) {
               if (!String.isblank(cd.Credit_Decision__c) &&
                  ((cd.Credit_Decision__c != triggerOldMap.get(cd.Id).Credit_Decision__c) || !DO_NOTEXECUTE_LOGIC) &&
                  (cd.Credit_Decision__c.contains(APPROVED) || cd.Credit_Decision__c.contains(DECLINE))) {
                  creditDeicsionIdSet.add(cd.Id);
                  creditAppIdSet.add(cd.Credit_App__c);
                  //   system.debug('Credit_App_Number__c=='+cd.Credit_App__r.Credit_App_Number__c);
               }
            }
         }
         system.debug('creditDeicsionIdSet ==' + creditDeicsionIdSet);
         system.debug('creditAppIdSet ==' + creditAppIdSet);
         system.debug('above if ==' + creditDeicsionIdSet.size());
         if (!creditDeicsionIdSet.isEmpty()) {
            triggerOnCreditDecision(creditDeicsionIdSet);
         }

      } catch (exception e) {
         system.debug('I am catch ==');
         system.debug('creditDeicsionId==' + e);
      }

   }

   @Future
   public static void triggerOnCreditDecision(Set < Id > creditDeicsionIdSet) {
      system.debug('in future method==' + creditDeicsionIdSet);
      Map < String, Credit_Decision__c > appNumberVsCreditDecision = new Map < String, Credit_Decision__c > ();
      try {
         List < Credit_Decision__c > creditDecisionList = [Select Id,
            Credit_App__r.Credit_App_Number__c,CA_Account_Number__c,
            Credit_Decision__c, Account_Number_TSYS__c,Decision_Amount__c
            From Credit_Decision__c
            where Id IN: creditDeicsionIdSet
         ];
         for (Credit_Decision__c creditObj: creditDecisionList) {
            appNumberVsCreditDecision.put(creditObj.Credit_App__r.Credit_App_Number__c, creditObj);
         }
         List < Online_Credit_Application__c > ocaList = [Select Id, Application_ID__c,
            Account__r.ACCOUNT_EXT_ID__c,
            Status__c,Credit_Decision_Amount__c
            From Online_Credit_Application__c
            where RecordType.DeveloperName !=: OCA_RETAIL_RECORD_TYPE_DEVELOPER_NAME
            and Application_ID__c in: appNumberVsCreditDecision.keySet()
         ];
         List < Account > accList = new List < Account > ();
         system.debug(' ocaList==' + ocaList);
         for (Online_Credit_Application__c ocaObj: ocaList) {
            if (appNumberVsCreditDecision.containsKey(ocaObj.Application_ID__c)) {
               Credit_Decision__c creditObj = appNumberVsCreditDecision.get(ocaObj.Application_ID__c);
               if (creditObj.Credit_Decision__c.contains(DECLINE)) {
                  ocaObj.Status__c = DECLINED;
               } else {
                  ocaObj.Status__c = creditObj.Credit_Decision__c;
               }
               ocaObj.Credit_Decision__c = creditObj.id;
               ocaObj.Credit_Decision_Amount__c = creditObj.Decision_Amount__c;
               system.debug('account ext id ==' + ocaObj.Account__r.ACCOUNT_EXT_ID__c);
               system.debug('account number==' + creditObj.Account_Number_TSYS__c);
               system.debug('account  id ==' + ocaObj.Account__r.Id);
               Account accobj = ocaObj.Account__r;
               if(!String.isblank(creditObj.Account_Number_TSYS__c)){
                accobj.ACCOUNT_EXT_ID__c =creditObj.CA_Account_Number__c;
            //   accobj.ACCOUNT_EXT_ID__c = 'PORTAL_CA_' + creditObj.Account_Number_TSYS__c;
              }
               accList.add(accobj);
            }
         }
         update ocaList;
         update accList;
      } catch (exception e) {
         system.debug('creditDeicsionId==' + e);
      }
   }

}