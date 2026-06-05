/*
    Class added during Contract trigger modernization.
    Replaces Old PastDueStatsUpdater class.
    Logic is unchanged, but is fit into the new framework
    -Thomas McCoy 
*/

// Track and update qualifying past due amounts
// and payment periods for contracts.
public with sharing class THelper_CNTR_PastDueStatsUpdater  implements TriggerAction.BeforeUpdate {

    static Map<Id, String> mapOfContractIdAndCountryCode = new Map<Id, String>();
    private static Map<String, VL_CountrySettings__c> countrySettingsByCode =
        new Map<String, VL_CountrySettings__c>();
    
    public void beforeUpdate(List<Contract_c__c> newList, List<Contract_c__c> oldList) {
        System.debug('Contract Trigger Modernization -- THelper_CNTR_PastDueStatsUpdater');

        // List for non recursion records to still run for trigger. 
        List<Contract_c__c> nonRecList = new List<Contract_c__c>();

        // Recursion prevention (a little inefficient, but consistent between classes)
        for (Contract_c__c c : newList) {
            if(TriggerBase.idToNumberOfTimesSeenBeforeUpdate.get(c.id) != 1) {
                System.debug('THelper_CNTR_PastDueStatsUpdater Recursion Record ' + c.id);
            } else {
                nonRecList.add(c);
            }
        }

        if(nonRecList.isEmpty()) return;

        if (!shouldRun()) {
            System.debug(
                '"' + THelper_CNTR_PastDueStatsUpdater.class.toString() + '" ' +
                'has determined that it should not execute. Exiting ...'
            );
            
            return;
        } 
        
        List<Contract_c__c> newContracts = THelper_CNTR_Utilities.ignoreNewCvaContracts(nonRecList);

        Map<ID, Contract_c__c> oldMap = new Map<ID, Contract_c__c>(oldList);
        Map<ID, Contract_c__c> oldContractsById = THelper_CNTR_Utilities.ignoreOldCvaContracts(oldMap);
        
        updateStats(
            getContractsWithChangingPotentials(
                newContracts,
                oldContractsById
            )
        );
    }
    
    @TestVisible
    private static List<Contract_c__c> getContractsWithChangingPotentials(
        List<Contract_c__c> newContracts,
        Map<ID, Contract_c__c> oldContractsById
    ) {
        List<Schema.SObjectField> potentialFields = new List<Schema.SObjectField> {
                Schema.Contract_c__c.Pot_0_30_Rental__c,
                Schema.Contract_c__c.Pot_31_60_Rental__c,
                Schema.Contract_c__c.Pot_61_90_Rental__c,
                Schema.Contract_c__c.Pot_91_120_Rental__c,
                Schema.Contract_c__c.Pot_121_Rental__c
                };
                    
                    List<Contract_c__c> results = new List<Contract_c__c>();
        for (Contract_c__c newContract : newContracts) {
            Contract_c__c oldContract = oldContractsById.get(newContract.ID);
            
            for (Schema.SObjectField field : potentialFields) {
                if (fieldIsChanging(field, oldContract, newContract)) {
                    results.add(newContract);
                    break;
                }
            }
        }
        
        return results;
    }
    
    private static Boolean fieldIsChanging(
        Schema.SObjectField field,
        Contract_c__c oldContract,
        Contract_c__c newContract
    ) {
        return oldContract.get(field) != newContract.get(field);
    }
    @TestVisible
    private static void updateStats(List<Contract_c__c> newContracts) {
        // For now, this logic only executes for US and Chinese-based contracts,
        // because they're the only countries with the required country settings
        List<Contract_c__c> onlyUsAndChineseContracts =
            getUsAndChineseContracts(newContracts);
        
        for (Contract_c__c contract : onlyUsAndChineseContracts) {
            VL_CountrySettings__c countrySettings = getCountrySettings(contract, mapOfContractIdAndCountryCode.get(contract.Id));
            Integer maxAllowablePastDuePeriods = getMaxAllowablePastDuePeriods(contract, countrySettings);
            Decimal maxAllowablePastDueDebt = getMaxAllowablePastDueDebt(contract, countrySettings);
            if (maxAllowablePastDuePeriods == null) {
                contract.addError(
                    'No threshold value found for country code: ' +
                    getCountryCode(contract)
                );
            }
            
            if (maxAllowablePastDueDebt == null) {
                contract.addError(
                    'No allowance value found for country code: ' +
                    getCountryCode(contract)
                );
            }
            
            contract.Qual_Rental_Past_Due__c = getTotalQualifyingPastDueDebt(
                contract,
                maxAllowablePastDuePeriods
            );
            
            Integer pastDuePeriods = getNumberOfPastDuePeriods(
                contract,
                maxAllowablePastDueDebt
            );
            
            contract.Shutdown_Eligible__c = pastDuePeriods > maxAllowablePastDuePeriods;
            switch on pastDuePeriods {
                when 0 {
                    contract.Max_Past_Due__c = 'Non-PD';
                }
                when 1 {
                    contract.Max_Past_Due__c = 'Current Month';
                }
                when 2, 3, 4 {
                    contract.Max_Past_Due__c = String.valueOf(pastDuePeriods);
                }
                when else {
                    contract.Max_Past_Due__c = '5+';
                }
            }
        }
    }
    
    private static Decimal getTotalQualifyingPastDueDebt(
        Contract_c__c contract,
        Integer maxAllowablePastDuePeriods
    ) {
        List<Decimal> pastDueByPeriod = new List<Decimal> {
            0,
                // We don't include Pot_0_30_Rental__c here
                zeroIfNull(contract.Pot_31_60_Rental__c),
                zeroIfNull(contract.Pot_61_90_Rental__c),
                zeroIfNull(contract.Pot_91_120_Rental__c),
                zeroIfNull(contract.Pot_121_Rental__c)
                };
                    
        Decimal total = 0;
        for (
            Integer i = pastDueByPeriod.size() - 1;
            i >= maxAllowablePastDuePeriods;
            i--
        ) {
            total += pastDueByPeriod[i];
        }
        
        return total;
    }
    
    private static Integer getNumberOfPastDuePeriods(
        Contract_c__c contract,
        Decimal maxAllowablePastDueDebt
    ) {
        List<Decimal> pastDueByPeriod = new List<Decimal> {
            0,
                zeroIfNull(contract.Pot_0_30_Rental__c),
                zeroIfNull(contract.Pot_31_60_Rental__c),
                zeroIfNull(contract.Pot_61_90_Rental__c),
                zeroIfNull(contract.Pot_91_120_Rental__c),
                zeroIfNull(contract.Pot_121_Rental__c)
                };
                    
        Integer pastDuePeriods = pastDueByPeriod.size() - 1;
        while (
            pastDuePeriods > 0 &&
            pastDueByPeriod[pastDuePeriods] <= maxAllowablePastDueDebt
        ) {
            pastDuePeriods--;
        }
        
        return pastDuePeriods;
    }
    // Added by AV starts changed the parameters
    // Refactored the code by removing getCountrySettings and calling it in the parent method
    @TestVisible
    private static Integer getMaxAllowablePastDuePeriods(Contract_c__c contract, VL_CountrySettings__c countrySettings) {
        //VL_CountrySettings__c countrySettings = getCountrySettings(contract);
        if (countrySettings == null) return null;
        
        Decimal rawValue = countrySettings.Past_Due_Threshold__c;
        
        return rawValue == null
            ? null
            : rawValue.intValue();
    }
    // Added by AV starts changed the parameters
    // Refactored the code by removing getCountrySettings and calling it in the parent method
    @TestVisible
    private static Decimal getMaxAllowablePastDueDebt(Contract_c__c contract, VL_CountrySettings__c countrySettings) {
        //VL_CountrySettings__c countrySettings = getCountrySettings(contract);
        if (countrySettings == null) return null;
        
        // !!!: Hard-coded value
        //
        // Taken from earlier code; previously written with an inline comment
        // stating "Temporary hard code due to internal SF error"
        Decimal usdValue = 40.00;
        
        Decimal conversionRate = contract.CurrencyIsoCode == 'USD'
            ? 1.00
            : countrySettings.ConversionRate__c;
        
        return usdValue * conversionRate;
    }
    
    private static List<Contract_c__c> getUsAndChineseContracts(List<Contract_c__c> contracts) {
        List<Contract_c__c> results = new List<Contract_c__c>();
        for (Contract_c__c contract : contracts) {
            String countryCode = getCountryCode(contract);
            if (
                //countryCode == 'US' || // Changes made to removing US contracts from trigger for ALM2861 on 08/26/20
                countryCode == 'CN'
            ) {
                results.add(contract);
            }
        }
        
        return results;
    }
    // Added by AV starts changed the parameters
    // Refactored and added countryCode to avoid call to the getCountryCode Method
    @TestVisible
    private static VL_CountrySettings__c getCountrySettings(Contract_c__c contract, String countryCode) {        
        countryCode = countryCode.toLowerCase();
        if (!countrySettingsByCode.containsKey(countryCode)) {
            VL_CountrySettings__c settings =
                VL_CountrySettings__c.getInstance(countryCode);
            countrySettingsByCode.put(countryCode, settings);
        }
        
        return countrySettingsByCode.get(countryCode);
    }
    
    private static String getCountryCode(Contract_c__c contract) {
        String code = contract.Source__c == null? null: contract.Source__c.substring(0, 2);
        mapOfContractIdAndCountryCode.put(contract.Id, code);
        return code;
    }
    
    private Boolean shouldRun() {
        Boolean disabledByConfiguration =
            UtilityCRMService.isTriggerEnabled('VL_ContractPastDue');
        
        System.debug(
            'Disabled by configuration? ' + (
                disabledByConfiguration
                ? 'YES'
                : 'NO'
            )
        );
        
        return !disabledByConfiguration;
    }
    
    private static Decimal zeroIfNull(Decimal i) {
        return i == null ? 0 : i;
    }
}