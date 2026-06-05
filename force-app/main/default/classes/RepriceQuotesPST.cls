/**
 * Handles repricing of Quotes by invoking the Salesforce Industries
 * pricing engine via RevSalesTrxn.PlaceSalesTransactionExecutor.
 * Callable interface enables invocation from Integration Procedure.
 * InvocableMethod enables invocation from Flow.
 */
public with sharing class RepriceQuotesPST implements System.Callable {

    /**
     * Entry point for OmniScript/Integration Procedure via Callable interface.
     * @param action Action name to execute.
     * @param args Input and output maps.
     * @return Updated output map.
     */
    public Object call(String action, Map<String, Object> args) {
        Map<String, Object> input = (Map<String, Object>) args.get('input');

        if (input == null) {
            return errorResult('Input is null');
        }

        String quoteId = (String) input.get('Key');

        if (String.isBlank(quoteId)) {
            return errorResult('Quote Id is blank or null');
        }

        if (!hasQuoteAccess(quoteId, true)) {
            return errorResult('Insufficient access to Quote');
        }

        executeRepriceQuotes(new List<Id>{ quoteId });

        return new Map<String, Object>{ 'success' => true };
    }

    /**
     * Invocable method for Flow invocation.
     * Validates access before triggering pricing engine.
     * @param ids List of Quote Ids to reprice.
     */
    @InvocableMethod(label='Reprice Quotes PST' category='Quote')
    public static void executeRepriceQuotes(List<Id> ids) {
        if (ids == null || ids.isEmpty()) {
            return;
        }

        List<Quote> quotesToUpdate = new List<Quote>();

        for (Id quoteId : ids) {
            if (quoteId == null) {
                continue;
            }

            if (!hasQuoteAccess(quoteId, true)) {
                continue;
            }

            if (!Schema.sObjectType.Quote.isUpdateable()) {
                continue;
            }

            quotesToUpdate.add(new Quote(Id = quoteId, calculate_pricing__c = false));
        }

        if (!quotesToUpdate.isEmpty()) {
            update quotesToUpdate;
        }

        for (Quote q : quotesToUpdate) {
            ExecutePricing ex = new ExecutePricing();
            ex.executeRepricing(q.Id);
        }
    }

    /**
     * Executes the repricing logic for a single Quote.
     * @param quoteId Id of the Quote to reprice.
     */
    private class ExecutePricing {
        private void executeRepricing(Id quoteId) {
            try {
                RevSalesTrxn.PricingPreferenceEnum pricingPreference =
                    RevSalesTrxn.PricingPreferenceEnum.FORCE;

                RevSalesTrxn.ConfigurationExecutionEnum configEnum =
                    RevSalesTrxn.ConfigurationExecutionEnum.SYSTEM;

                RevSalesTrxn.ConfigurationOptionsInput config =
                    new RevSalesTrxn.ConfigurationOptionsInput();
                config.addDefaultConfiguration = true;
                config.executeConfigurationRules = true;
                config.validateAmendRenewCancel = true;
                config.validateProductCatalog = true;

                RevSalesTrxn.RecordResource quoteRecord =
                    new RevSalesTrxn.RecordResource(
                        Quote.getSObjectType(), 'PATCH', quoteId);

                RevSalesTrxn.RecordWithReferenceRequest quoteObject =
                    new RevSalesTrxn.RecordWithReferenceRequest(
                        'refQuote', quoteRecord);

                List<RevSalesTrxn.RecordWithReferenceRequest> records =
                    new List<RevSalesTrxn.RecordWithReferenceRequest>();
                records.add(quoteObject);

                RevSalesTrxn.GraphRequest graph =
                    new RevSalesTrxn.GraphRequest('myGraphId', records);

                RevSalesTrxn.PlaceSalesTransactionExecutor.execute(
                    graph, pricingPreference, configEnum, config, null);

            } catch (Exception ex) {
                throw new AuraHandledException(
                    'Unable to reprice Quote: ' + quoteId + '. ' + ex.getMessage()
                );
            }
        }
    }

    /**
     * Helper to return a consistent error map from the call() method.
     * @param message Error message to return.
     * @return Map with success=false and error message.
     */
    private static Map<String, Object> errorResult(String message) {
        return new Map<String, Object>{ 'success' => false, 'error' => message };
    }

    /**
     * Checks if the current user has access to the Quote record.
     * @param quoteId Id of the Quote.
     * @param requireEdit True if edit access is required.
     * @return True if user has required access.
     */
    private static Boolean hasQuoteAccess(Id quoteId, Boolean requireEdit) {
        if (quoteId == null) {
            return false;
        }

        List<UserRecordAccess> uraList = [
            SELECT RecordId, HasReadAccess, HasEditAccess
            FROM UserRecordAccess
            WHERE UserId = :UserInfo.getUserId()
            AND RecordId = :quoteId
            WITH USER_MODE
            LIMIT 1
        ];

        if (uraList.isEmpty()) {
            return false;
        }

        return requireEdit ? uraList[0].HasEditAccess : uraList[0].HasReadAccess;
    }
}