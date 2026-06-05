/**
 * @description System-mode helper for UCV Summary operations.
 *              Runs WITHOUT SHARING to perform system-level data retrieval
 *              across unified CCID accounts. The controller verifies Account
 *              access via a USER_MODE query before calling into this helper.
 *
 *              DO NOT expose any methods as @AuraEnabled — all external access
 *              must go through UCVSummaryController.
 */
public without sharing class UCVSummaryHelper {

    // ── Excluded picklist values ──

    @TestVisible
    private static final Set<String> EXCLUDED_STATUSES = new Set<String>{
        'Closed', 'Closed - First Call', 'Rejected', 'Cancelled', 'Expired'
    };

    /**
     * @description Retrieves the Account record by Id in system mode.
     * @param accountId Validated Account Id.
     * @return Account record with UCV-relevant fields.
     */
    public static Account getAccountById(Id accountId) {
        List<Account> accounts = [
            SELECT Id, Name, RR_CCID__c, UCV_Summary__c, UCV_Summary_Last_Generated__c
            FROM Account
            WHERE Id = :accountId
            WITH SYSTEM_MODE
            LIMIT 1
        ];
        if (accounts.isEmpty()) {
            return null;
        }
        return accounts[0];
    }

    /**
     * @description Counts unified accounts sharing the given CCID.
     * @param ccid The RR_CCID__c value.
     * @return Count of matching accounts.
     */
    public static Integer countUnifiedAccounts(String ccid) {
        return [SELECT COUNT() FROM Account WHERE RR_CCID__c = :ccid WITH SYSTEM_MODE];
    }

    /**
     * @description Retrieves all Account Ids sharing the given CCID.
     * @param ccid The RR_CCID__c value.
     * @return List of unified Account records (Id, Name).
     */
    public static List<Account> getUnifiedAccounts(String ccid) {
        return [
            SELECT Id, Name
            FROM Account
            WHERE RR_CCID__c = :ccid
            WITH SYSTEM_MODE
        ];
    }

    /**
     * @description Queries Cases across the given Account Ids
     *              within the lookback period.
     * @param accountIds Set of Account Ids to query.
     * @param cutoffDate Earliest CreatedDate to include.
     * @return List of matching Case records.
     */
    public static List<Case> getCases(Set<Id> accountIds, Date cutoffDate) {
        return [
            SELECT Id, Type, Sub_Type__c, CaseNumber, Status, Subject,
                   CreatedDate, ClosedDate, AccountId
            FROM Case
            WHERE AccountId IN :accountIds
              AND CreatedDate >= :cutoffDate
              AND Status NOT IN :EXCLUDED_STATUSES
            WITH SYSTEM_MODE
            ORDER BY CreatedDate DESC
        ];
    }

    /**
     * @description Queries Public Notes across the given Account Ids
     *              within the lookback period.
     * @param accountIds Set of Account Ids to query.
     * @param cutoffDate Earliest CreatedDate to include.
     * @return List of matching Public_Note__c records.
     */
    public static List<Public_Note__c> getPublicNotes(Set<Id> accountIds, Date cutoffDate) {
        return [
            SELECT Id, Name, Comments__c, Note_Type__c, CreatedDate, Case__c, Account__c
            FROM Public_Note__c
            WHERE Account__c IN :accountIds
              AND CreatedDate >= :cutoffDate
            WITH SYSTEM_MODE
            ORDER BY CreatedDate DESC
        ];
    }

    /**
     * @description Caps Public Notes to a maximum per Case.
     * @param notes All queried notes.
     * @param maxNotesPerCase Maximum notes to keep per Case.
     * @return CappedNotesResult with the capped list and truncation flag.
     */
    public static CappedNotesResult capNotesByCase(List<Public_Note__c> notes, Integer maxNotesPerCase) {
        CappedNotesResult result = new CappedNotesResult();
        Map<Id, Integer> noteCountByCase = new Map<Id, Integer>();
        List<Public_Note__c> cappedNotes = new List<Public_Note__c>();
        List<Public_Note__c> unlinkedNotes = new List<Public_Note__c>();

        for (Public_Note__c note : notes) {
            if (note.Case__c != null) {
                Integer count = noteCountByCase.containsKey(note.Case__c)
                    ? noteCountByCase.get(note.Case__c) : 0;
                if (count < maxNotesPerCase) {
                    cappedNotes.add(note);
                    noteCountByCase.put(note.Case__c, count + 1);
                }
            } else {
                unlinkedNotes.add(note);
            }
        }
        cappedNotes.addAll(unlinkedNotes);

        result.notes = cappedNotes;
        result.wasTruncated = cappedNotes.size() < notes.size();
        return result;
    }

    /**
     * @description Builds the formatted data string for the AI prompt.
     * @param cases List of Case records.
     * @param notes List of Public_Note__c records (already capped).
     * @param unifiedAccounts List of unified Account records.
     * @return Formatted string for prompt input.
     */
    public static String buildFormattedData(
        List<Case> cases,
        List<Public_Note__c> notes,
        List<Account> unifiedAccounts
    ) {
        Map<Id, String> accountNames = new Map<Id, String>();
        for (Account a : unifiedAccounts) {
            accountNames.put(a.Id, a.Name);
        }

        List<String> parts = new List<String>();

        // Header
        parts.add('=== Unified Customer Summary (CCID) ===\n');
        parts.add('Unified Accounts: ');
        for (Account a : unifiedAccounts) {
            parts.add(String.escapeSingleQuotes(a.Name) + ' (' + a.Id + '), ');
        }
        parts.add('\n\n');

        // Cases section
        if (!cases.isEmpty()) {
            parts.add('=== CASES ===\n');
            for (Case c : cases) {
                parts.add('Case Type: ' + safeString(c.Type));
                parts.add(' | Case Number: ' + safeString(c.CaseNumber));
                parts.add(' | Status: ' + safeString(c.Status));
                parts.add(' | Subject: ' + safeString(c.Subject));
                parts.add(' | Created Date: ' + String.valueOf(c.CreatedDate));
                parts.add(' | Closed Date: ' + (c.ClosedDate != null ? String.valueOf(c.ClosedDate) : ''));
                parts.add(' | Account: ' + safeString(accountNames.get(c.AccountId)));
                parts.add(' | CaseId: ' + c.Id);
                parts.add('.\n');
            }
            parts.add('\n');
        }

        // Notes section
        if (!notes.isEmpty()) {
            parts.add('=== PUBLIC NOTES ===\n');
            for (Public_Note__c n : notes) {
                parts.add('Public Note: ' + safeString(n.Comments__c));
                parts.add(' | Note Number: ' + safeString(n.Name));
                parts.add(' | Note Type: ' + safeString(n.Note_Type__c));
                parts.add(' | Created Date: ' + String.valueOf(n.CreatedDate));
                parts.add(' | CaseId: ' + (n.Case__c != null ? String.valueOf(n.Case__c) : 'N/A'));
                parts.add(' | Account: ' + safeString(accountNames.get(n.Account__c)));
                parts.add('.\n');
            }
        }

        return String.join(parts, '');
    }

    /**
     * @description Invokes the CCID/UCV summary autolaunched flow.
     * @param formattedData The formatted Case/Note data string.
     * @return The generated summary string from the prompt.
     */
    public static String invokePromptFlow(String formattedData) {
        Map<String, Object> flowInputs = new Map<String, Object>();
        flowInputs.put('CaseAndNoteData', formattedData);

        Flow.Interview flow = Flow.Interview.createInterview(
            'UCV_Account_Summary', flowInputs
        );
        flow.start();

        return (String) flow.getVariableValue('GeneratedSummary');
    }

    /**
     * @description Updates all unified Accounts with the new summary.
     * @param accountIds Set of Account Ids to update.
     * @param summary The generated summary text.
     * @return The timestamp of the update.
     */
    public static Datetime updateUnifiedAccounts(Set<Id> accountIds, String summary) {
        Datetime now = Datetime.now();
        List<Account> accountsToUpdate = new List<Account>();
        for (Id acctId : accountIds) {
            accountsToUpdate.add(new Account(
                Id = acctId,
                UCV_Summary__c = summary,
                UCV_Summary_Last_Generated__c = now
            ));
        }
        update as system accountsToUpdate;
        return now;
    }

    /**
     * @description Null-safe string helper to avoid null concatenation issues.
     */
    private static String safeString(String value) {
        return value != null ? value : '';
    }

    /**
     * @description Inner class for returning capped notes results.
     */
    public class CappedNotesResult {
        public List<Public_Note__c> notes;
        public Boolean wasTruncated;
    }
}