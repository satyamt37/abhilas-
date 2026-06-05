/**
 * @description       : 
 * @author            : johanny.ramirez@perficient.com
 * @group             : 
 * @last modified on  : 10-10-2022
 * @last modified by  : johanny.ramirez@perficient.com
**/
public class THelper_Case_LookupAdder implements TriggerAction.beforeInsert{
    @TestVisible
    private static Q.Filter isCreditApp = Q.schemaField(Schema.Case.Credit_App__c).isNotNull();

    @TestVisible
    private static Q.Filter isDeal = Q.schemaField(Schema.Case.Deal__c).isNotNull();

    @TestVisible
    private static Q.Filter hasNoCountry = Q.schemaField(Schema.Case.Country__c).isNull();
    
    
    public static void addCreditAppLookups(List<Case> allCases) {
        String gsRecordTypeID = Schema.getGlobalDescribe().get('Case').getDescribe().getRecordTypeInfosByDeveloperName().get('Chat_Support').getRecordTypeId();
        Q.Filter isCreditAppNotChatType = QFilters.allOf(new List<Q.filter>{Q.schemaField(Schema.Case.RecordTypeId).isNotEqualTo(gsRecordTypeID),isCreditApp});

        List<Case> creditAppCases = Q.selectFrom(allCases)
            .matching(isCreditAppNotChatType);
        
        if (creditAppCases.isEmpty()) {
            return;
        }

        Set<ID> creditAppIds = new Set<ID>();
        for (Case c : creditAppCases) {
            creditAppIds.add(c.Credit_App__c);
        }

        Map<ID, Credit_App__c> creditAppsById = new Map<ID, Credit_App__c>([
            SELECT
                Customer_Name__c,
                Dealer_Name__c,
                Prospect__c
            FROM Credit_App__c
            WHERE ID IN :creditAppIds
        ]);

        for (Case c : creditAppCases) {
            Credit_App__c matchingCreditApp = creditAppsById.get(c.Credit_App__c);
            c.AccountId = matchingCreditApp.Customer_Name__c;
            c.Dealer_Name__c = matchingCreditApp.Dealer_Name__c;
            c.Prospect__c = matchingCreditApp.Prospect__c;
        }
    }

    public static void addDealLookups(List<Case> allCases) {
        String gsRecordTypeID = Schema.getGlobalDescribe().get('Case').getDescribe().getRecordTypeInfosByDeveloperName().get('Chat_Support').getRecordTypeId();
        Q.Filter isDealNotChatType = QFilters.allOf(new List<Q.filter>{Q.schemaField(Schema.Case.RecordTypeId).isNotEqualTo(gsRecordTypeID),isDeal});

        List<Case> dealCases = Q.selectFrom(allCases)
            .matching(isDealNotChatType);

        if (dealCases.isEmpty()) {
            return;
        }

        Set<ID> dealIds = new Set<ID>();
        for (Case c : dealCases) {
            dealIds.add(c.Deal__c);
        }

        Map<ID, Deal__c> dealsById = new Map<ID, Deal__c>([
            SELECT
                Customer_Name__c,
                App__r.Customer_Name__c,
                Dealer_Name__c,
                Prospect__c,
                App__c
            FROM Deal__c
            WHERE ID IN :dealIds
        ]);

        for (Case c : dealCases) {
            Deal__c matchingDeal = dealsById.get(c.Deal__c);
            c.AccountId = (matchingDeal.Customer_Name__c == null
                ? matchingDeal.App__r.Customer_Name__c
                : matchingDeal.Customer_Name__c
            );
            c.Dealer_Name__c = matchingDeal.Dealer_Name__c;
            c.Prospect__c = matchingDeal.Prospect__c;
            c.Credit_App__c = matchingDeal.App__c;
        }
    }

    public static void addCountry(List<Case> allCases) {
        String gsRecordTypeID = Schema.getGlobalDescribe().get('Case').getDescribe().getRecordTypeInfosByDeveloperName().get('Chat_Support').getRecordTypeId();
        Q.Filter hasNoCountryNotChatType = QFilters.allOf(new List<Q.filter>{Q.schemaField(Schema.Case.RecordTypeId).isNotEqualTo(gsRecordTypeID),hasNoCountry});

        List<Case> noCountryCases = Q.selectFrom(allCases)
            .matching(hasNoCountryNotChatType);

        if (noCountryCases.isEmpty()) {
            return;
        }

        User currentUser = [
            SELECT
                Country__c,
                FPD_Office__c,
                Business_Division__c
            FROM User
            WHERE ID = :UserInfo.getUserId()
            LIMIT 1
        ];

        Boolean userProfileNotComplete = (
            currentUser.Country__c == null ||
            currentUser.FPD_Office__c == null ||
            currentUser.Business_Division__c == null
        );
        String profileNotCompleteMessage =
            'You must specify the Country, Office, and Business Division on your User record before creating a Case.' +
            '<br />' +
            'Go to Your Name > My Settings > Advanced User Details to input this information.';

        for (Case c : noCountryCases) {
            if (userProfileNotComplete) {
                c.addError(profileNotCompleteMessage, false);
                continue;
            }

            c.Country__c = currentUser.Country__c;
        }
    }
    public void beforeInsert (List<SObject> newList){
        addCreditAppLookups((List<Case>) newList);
        addDealLookups((List<Case>) newList);
        addCountry((List<Case>) newList);
    }
}