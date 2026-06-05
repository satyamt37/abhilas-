/**
 * @description       : 
 * @author            : Caterpilar
 * @group             : 
 * @last modified on  : 10-10-2022
 * @last modified by  : johanny.ramirez@perficient.com
**/
public class THelper_Case_KcpTargetUpdater  implements TriggerAction.BeforeInsert, TriggerAction.BeforeUpdate{
 @TestVisible
    private static Q.Filter noTransactionId = Q.schemaField(Schema.Case.CS_Transaction_ID__c)
        .isNull();

    public static void setCaseDivisionAndOffice(List<Case> cases) {
        User user = getCurrentUser();

        //Filter Added to fix a dml in loop, Trigger modernization
        String gsRecordTypeID = Schema.getGlobalDescribe().get('Case').getDescribe().getRecordTypeInfosByDeveloperName().get('Chat_Support').getRecordTypeId();
        Q.Filter noTransactionIdNotChatType = QFilters.allOf(new List<Q.filter>{Q.schemaField(Schema.Case.RecordTypeId).isNotEqualTo(gsRecordTypeID),noTransactionId});


        // For cases without a CS_Transaction_ID__c,
        // set the case's division and office
        List<Case> casesWithoutTransactionId = Q.selectFrom(cases)
            .matching(noTransactionIdNotChatType);
        for (Case c : casesWithoutTransactionId) {
           // checking if Type == 'Credit Line Rehash', bypass the if condition, and 
           // mapping for FPD_Division__c/FPD_Office__c will be done as per country config // US 62860
            if (c.Type != 'Credit Line Rehash' && (c.Source_System__c != 'ADM' && c.Source_Database__c != 'AU_CFAL_OU' && c.Source_Database__c != 'NZ_CFNZL_OU' )){
                c.FPD_Division__c = getCaseDivision(c, user);
                c.FPD_Office__c = getCaseOffice(c, user);
                c.FPD_Department__c = user.Business_Division__c;
            }            
        }
    }

    
    public void beforeInsert(List<SObject> newList){
        setCaseDivisionAndOffice((List<Case>)newList);
        updateTargets((List<Case>)newList);
    }

    public void beforeUpdate( List<SObject> newList, List<SObject> oldList) {

        Map<Id,Case> oldCasesMap  =  new Map<Id,Case>();
    
          for (SObject variable : oldList) {
            oldCasesMap.put(variable.Id, (Case)variable);
          }
          updateTargets(
                (List<Case>)newList
            );
        }

    public static void updateTargets(List<Case> cases) {
        Set<String> caseTypeList = new Set<String>();
        Set<String> officeList = new Set<String>();

        //Filter Added to fix a dml in loop, Trigger modernization
        String gsRecordTypeID = Schema.getGlobalDescribe().get('Case').getDescribe().getRecordTypeInfosByDeveloperName().get('Chat_Support').getRecordTypeId();
        Q.Filter NoChatType = QFilters.allOf(new List<Q.filter>{Q.schemaField(Schema.Case.RecordTypeId).isNotEqualTo(gsRecordTypeID)});

        List<Case> casesNoChatSupport = Q.selectFrom(cases)
            .matching(NoChatType);
        
        for (Case c : casesNoChatSupport) {
            caseTypeList.add(c.Type);
            officeList.add(c.FPD_Office__c);
        }

        if (
            caseTypeList.isEmpty() ||
            officeList.isEmpty()
        ) {
            return;
        }

        Map<CaseTypeAndOffice, Decimal> targets =
            getTargetsByCaseTypeAndOffice(caseTypeList, officeList);

        for (Case c : cases) {
            Decimal target = targets.get(new CaseTypeAndOffice(
                c.Type,
                c.FPD_Office__c
            ));

            if (target == null) {
                continue;
            }
            
            c.KCP_Target__c = target;
        }
    }

    private static String getCaseDivision(Case c, User user) {
        List<String> northAmericaCountryCodes = new List<String> {
            'US',
            'CS',
            'CA'
        };

        if (
            user.Name == 'EIS ACCOUNT' &&
            northAmericaCountryCodes.Contains(c.Country__c)
        ) {
            return 'NA';
        }

        // By default, return the user's division
        return user.FPD_Division__c;
    }

    private static String getCaseOffice(Case c, User user) {
        if (user.Name == 'EIS ACCOUNT') {
            if (
                c.Country__c == 'US' ||
                c.Country__c == 'CS'
            ) {
                return 'NABC';
            }

            if (c.Country__c == 'CA') {
                return 'Canada';
            }
        }

        // By default, return the user's office
        return user.FPD_Office__c;
    }

    private static User getCurrentUser() {
        return [
            SELECT 
                ID,
                FPD_Office__c,
                FPD_Division__c,
            	Department,
            	Business_Division__c,
                Name
            FROM User
            WHERE ID = :UserInfo.getUserId()
            LIMIT 1
        ];
    }

    private static Map<CaseTypeAndOffice, Decimal> getTargetsByCaseTypeAndOffice(
        Set<String> caseTypes,
        Set<String> offices
    ) {
        List<KCP_Target__c> targets = [
            SELECT
                Cycle_Time__c,
                Office__c,
                KCP_Activity_Plan__r.Case_Type__c
            FROM KCP_Target__c
            WHERE KCP_Activity_Plan__r.Case_Type__c IN :caseTypes
            AND Office__c IN :offices
        ];

        Map<CaseTypeAndOffice, Decimal> targetsByCaseTypeAndOffice =
            new Map<CaseTypeAndOffice, Decimal>();
        for (KCP_Target__c target : targets) {
            targetsByCaseTypeAndOffice.put(
                new CaseTypeAndOffice(
                    target.KCP_Activity_Plan__r.Case_Type__c,
                    target.Office__c
                ),
                target.Cycle_Time__c
            );
        }

        return targetsByCaseTypeAndOffice;
    }

    class CaseTypeAndOffice {
        private final String caseType;
        private final String office;

        public CaseTypeAndOffice(String caseType, String office) {
            this.caseType = caseType;
            this.office = office;
        }

        public Boolean equals(Object obj) {
            if (!(obj instanceof CaseTypeAndOffice)) {
                return false;
            }

            if (obj == null) {
                return false;
            }

            CaseTypeAndOffice other = (CaseTypeAndOffice)obj;
            return (
                this.caseType == other.caseType &&
                this.office == other.office
            );
        }

        public Integer hashCode() {
            return (
                (this.caseType == null ? '' : this.caseType) +
                '|' +
                (this.office == null ? '' : this.office)
            ).hashCode();
        }
    }
}