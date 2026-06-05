public with sharing class TA_MQA_AccountCreateEditController {
	//get Account info
    @AuraEnabled
    public static AccountInfoWrapper getAccountInfo(Id accId) {
        AccountInfoWrapper accountInfo = new AccountInfoWrapper(accId);
        TA_Country__c country = GC_Utility.getCountrySettings();
        CountryWrapper cw = new CountryWrapper();
        cw.label = country.Name;
        cw.value = country.Country_Code__c;
        TA_Country__c getStates = [
                SELECT Name, (SELECT Name, Abbreviation__c FROM State_or_Territory__r ORDER BY Name)
                FROM TA_Country__c
                WHERE country_Code__c = :String.escapeSingleQuotes(country.Name) OR Name = :String.escapeSingleQuotes(country.Name)
                WITH SECURITY_ENFORCED LIMIT 1
        ];
        for (State_or_Territory__c state : getStates.State_or_Territory__r) {
            cw.states.add(new GC_Utility.PicklistOption(state.Name, state.Name));
        }
        accountInfo.countries.add(cw);
        return accountInfo;
    }

    public class AccountInfoWrapper {
        @AuraEnabled public Account acc { get; set; }
        @AuraEnabled public List<CountryWrapper> countries { get; set; }

        public AccountInfoWrapper(Id accId) {
            if (accId == null) {
                acc = new Account();
                acc.Business_Type__c = 'Business';
            }
            else {
                acc = [SELECT Id
                                ,Name
                                ,BillingAddress
                                ,BillingStreet
                                ,BillingCity
                                ,BillingState
                                ,BillingPostalCode
                                ,Business_Type__c
                        FROM Account
                        WHERE Id =: accId WITH SECURITY_ENFORCED];
            }

            this.countries = new List<CountryWrapper>();
        }
    }

    public class CountryWrapper {
        @AuraEnabled public String label { get; set; }
        @AuraEnabled public String value { get; set; }
        @AuraEnabled public List<GC_Utility.PicklistOption> states { get; set; }
        public CountryWrapper() {
            this.states = new List<GC_Utility.PicklistOption>();
        }
    }
}