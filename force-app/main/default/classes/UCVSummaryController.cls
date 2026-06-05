/**
 * @description Controller for the UCV (Unified Customer View) Summary LWC.
 *              Uses WITH SHARING + USER_MODE Account query as the access gate.
 *              Once the user can see the source Account, all related CCID-unified
 *              data is retrieved in system mode via UCVSummaryHelper — matching
 *              the pattern used by other UCV controllers.
 */
public with sharing class UCVSummaryController {

    private static final Integer MAX_LOOKBACK_MONTHS = 24;
    private static final Integer MIN_LOOKBACK_MONTHS = 1;
    private static final Integer MAX_NOTES_PER_CASE = 20;
    private static final Integer MIN_NOTES_PER_CASE = 1;
    private static final Integer MAX_DATA_LENGTH = 100000;

    // ── Inner class for returning summary data to LWC ──

    public class SummaryResult {
        @AuraEnabled public String summary;
        @AuraEnabled public Datetime lastGenerated;
        @AuraEnabled public String ccid;
        @AuraEnabled public Integer unifiedAccountCount;
        @AuraEnabled public Integer totalCases;
        @AuraEnabled public Integer totalNotes;
        @AuraEnabled public Boolean wasTruncated;
        @AuraEnabled public String errorMessage;
    }

    /**
     * @description Retrieves the current UCV summary data for display.
     *              Validates user has access to the Account via USER_MODE query.
     * @param recordId The Account Id being viewed.
     * @return SummaryResult with existing summary info.
     */
    @AuraEnabled
    public static SummaryResult getSummaryData(String recordId) {
        SummaryResult result = new SummaryResult();

        try {
            // ── Input validation ──
            Id accountId = validateAccountId(recordId);

            // ── Verify user has access to this Account ──
            List<Account> accessCheck = [
                SELECT Id FROM Account WHERE Id = :accountId WITH USER_MODE LIMIT 1
            ];
            if (accessCheck.isEmpty()) {
                result.errorMessage = 'Account not found or you do not have access to this account.';
                return result;
            }

            // ── Delegate to helper (system mode) for full field data ──
            Account acct = UCVSummaryHelper.getAccountById(accountId);
            if (acct == null) {
                result.errorMessage = 'Account not found.';
                return result;
            }

            result.summary = acct.UCV_Summary__c;
            result.lastGenerated = acct.UCV_Summary_Last_Generated__c;
            result.ccid = acct.RR_CCID__c;

            if (String.isNotBlank(result.ccid)) {
                result.unifiedAccountCount = UCVSummaryHelper.countUnifiedAccounts(result.ccid);
            } else {
                result.unifiedAccountCount = 1;
            }

        } catch (Exception e) {
            result.errorMessage = 'Error loading summary: ' + e.getMessage();
        }

        return result;
    }

    /**
     * @description Gathers CCID-unified data, calls the prompt flow, and updates all accounts.
     *              Validates user has access to the Account via USER_MODE query,
     *              then delegates all data operations to UCVSummaryHelper (system mode).
     * @param recordId         The Account Id being viewed.
     * @param lookbackMonths   Number of months to look back (1-24).
     * @param maxNotesPerCase  Maximum notes per case to include (1-20).
     * @return SummaryResult with the newly generated summary.
     */
    @AuraEnabled
    public static SummaryResult generateSummary(String recordId, Integer lookbackMonths, Integer maxNotesPerCase) {
        SummaryResult result = new SummaryResult();

        try {
            // ── Input validation ──
            Id accountId = validateAccountId(recordId);
            lookbackMonths = clampInteger(lookbackMonths, MIN_LOOKBACK_MONTHS, MAX_LOOKBACK_MONTHS);
            maxNotesPerCase = clampInteger(maxNotesPerCase, MIN_NOTES_PER_CASE, MAX_NOTES_PER_CASE);

            // ── Verify user has access to this Account ──
            List<Account> accessCheck = [
                SELECT Id FROM Account WHERE Id = :accountId WITH USER_MODE LIMIT 1
            ];
            if (accessCheck.isEmpty()) {
                result.errorMessage = 'Account not found or you do not have access to this account.';
                return result;
            }

            // ── 1. Get current Account's CCID (system mode) ──
            Account currentAcct = UCVSummaryHelper.getAccountById(accountId);
            if (currentAcct == null) {
                result.errorMessage = 'Account not found.';
                return result;
            }

            if (String.isBlank(currentAcct.RR_CCID__c)) {
                result.errorMessage = 'This Account does not have an RR_CCID__c value. Cannot generate a unified summary.';
                return result;
            }

            result.ccid = currentAcct.RR_CCID__c;

            // ── 2. Find all unified Accounts (system mode) ──
            List<Account> unifiedAccounts = UCVSummaryHelper.getUnifiedAccounts(currentAcct.RR_CCID__c);
            result.unifiedAccountCount = unifiedAccounts.size();

            Set<Id> accountIds = new Set<Id>();
            for (Account a : unifiedAccounts) {
                accountIds.add(a.Id);
            }

            // ── 3. Query Cases (system mode) ──
            Date cutoffDate = Date.today().addMonths(-lookbackMonths);
            List<Case> cases = UCVSummaryHelper.getCases(accountIds, cutoffDate);
            result.totalCases = cases.size();

            // ── 4. Query & cap Public Notes (system mode) ──
            List<Public_Note__c> allNotes = UCVSummaryHelper.getPublicNotes(accountIds, cutoffDate);
            UCVSummaryHelper.CappedNotesResult cappedResult =
                UCVSummaryHelper.capNotesByCase(allNotes, maxNotesPerCase);
            result.totalNotes = cappedResult.notes.size();
            result.wasTruncated = cappedResult.wasTruncated;

            // ── 5. Check if we have any data ──
            if (cases.isEmpty() && cappedResult.notes.isEmpty()) {
                result.errorMessage = 'No significant interactions found within the last '
                    + lookbackMonths + ' months across ' + unifiedAccounts.size() + ' unified account(s).';
                return result;
            }

            // ── 6. Build formatted data string ──
            String formattedData = UCVSummaryHelper.buildFormattedData(
                cases, cappedResult.notes, unifiedAccounts
            );

            // Safeguard: truncate if too long
            if (formattedData.length() > MAX_DATA_LENGTH) {
                formattedData = formattedData.substring(0, MAX_DATA_LENGTH);
                result.wasTruncated = true;
            }

            // ── 7. Invoke the autolaunched flow (prompt call, system mode) ──
            String generatedSummary = UCVSummaryHelper.invokePromptFlow(formattedData);

            if (String.isBlank(generatedSummary)) {
                result.errorMessage = 'The AI prompt did not return a summary. Please try again.';
                return result;
            }

            result.summary = generatedSummary;

            // ── 8. Update ALL unified Accounts (system mode) ──
            result.lastGenerated = UCVSummaryHelper.updateUnifiedAccounts(accountIds, generatedSummary);

        } catch (Exception e) {
            result.errorMessage = 'Error generating summary: ' + e.getMessage();
        }

        return result;
    }

    // ═══════════════════════════════════════════════════════════════
    //  Private security & validation helpers
    // ═══════════════════════════════════════════════════════════════

    /**
     * @description Validates and casts the recordId string to a proper Account Id.
     * @throws AuraHandledException if the Id is invalid or not an Account.
     */
    @TestVisible
    private static Id validateAccountId(String recordId) {
        if (String.isBlank(recordId)) {
            throw new AuraHandledException('Account Id is required.');
        }

        Id accountId;
        try {
            accountId = Id.valueOf(recordId);
        } catch (Exception e) {
            throw new AuraHandledException('Invalid Account Id format.');
        }

        if (accountId.getSObjectType() != Account.SObjectType) {
            AuraHandledException ex = new AuraHandledException('The provided Id is not an Account.');
            ex.setMessage('The provided Id is not an Account.');
            throw ex;
        }

        return accountId;
    }

    /**
     * @description Clamps an integer value to a min/max range.
     */
    @TestVisible
    private static Integer clampInteger(Integer value, Integer minVal, Integer maxVal) {
        if (value == null || value < minVal) {
            return minVal;
        }
        if (value > maxVal) {
            return maxVal;
        }
        return value;
    }
}