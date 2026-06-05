public with sharing class PIFDemo_ExceptionRouter {

    public class RouterInput {
        @InvocableVariable(label='Case ID' description='The Case ID to route for manual review' required=true)
        public String caseId;

        @InvocableVariable(label='Exception Type' description='The type of exception detected (e.g. Retention Clearing, Cross-Collateral, Legal/Repo Hold)')
        public String exceptionType;

        @InvocableVariable(label='Exception Details' description='Detailed description of the exception')
        public String exceptionDetails;

        @InvocableVariable(label='Contract Summary' description='Contract summary from Phase 1 intake (contract number, status, balances)')
        public String contractSummary;

        @InvocableVariable(label='Eligibility Results' description='Flags checklist from Phase 2 eligibility review')
        public String eligibilityResults;
    }

    public class RouterOutput {
        @InvocableVariable(label='Routed' description='Whether the case was successfully routed for manual review')
        public Boolean routed;

        @InvocableVariable(label='Reviewer Queue' description='The queue or team the case was routed to')
        public String reviewerQueue;

        @InvocableVariable(label='Routing Message' description='Formatted message describing the routing action taken')
        public String routingMessage;
    }

    @InvocableMethod(label='PIF Exception Router' description='Routes PIF cases with exceptions to the appropriate manual review queue. Creates a Case Comment documenting the exception. Call this when the eligibility check detects exceptions that require human review.')
    public static List<RouterOutput> routeException(List<RouterInput> inputs) {
        List<RouterOutput> outputs = new List<RouterOutput>();
        for (RouterInput input : inputs) {
            RouterOutput output = new RouterOutput();
            output.routed = true;

            // Map exception type to review queue
            if (input.exceptionType != null && input.exceptionType.containsIgnoreCase('Retention')) {
                output.reviewerQueue = 'End of Term — Retention Review';
            } else if (input.exceptionType != null && input.exceptionType.containsIgnoreCase('Legal')) {
                output.reviewerQueue = 'Special Accounts — Legal Review';
            } else if (input.exceptionType != null && input.exceptionType.containsIgnoreCase('Cross-Collateral')) {
                output.reviewerQueue = 'Contract Services — Collateral Review';
            } else {
                output.reviewerQueue = 'End of Term — General Review';
            }

            // Build comprehensive message with full context from prior phases
            String fullMessage = '';

            // Include contract summary from Phase 1 if provided
            if (String.isNotBlank(input.contractSummary)) {
                fullMessage += '✅ Contract found.\n\n' + input.contractSummary + '\n\n';
            }

            // Include eligibility results from Phase 2 if provided
            if (String.isNotBlank(input.eligibilityResults)) {
                fullMessage += input.eligibilityResults + '\n\n';
            }

            // Include exception details
            if (String.isNotBlank(input.exceptionDetails)) {
                fullMessage += input.exceptionDetails + '\n\n';
            }

            // Add routing outcome
            fullMessage += '📋 This contract requires additional review.\n\n' +
                '• Reason: ' + (input.exceptionType != null ? input.exceptionType : 'Unspecified') + '\n' +
                '• Assigned To: ' + output.reviewerQueue + '\n' +
                '• Status: Pending Review\n\n' +
                'I\'ve documented the details and notified the review team.\n' +
                'They will follow up directly on this contract.\n\n' +
                'Is there anything else I can help with?';

            output.routingMessage = fullMessage;

            // Add Case Comment and update status
            try {
                CaseComment comment = new CaseComment(
                    ParentId = input.caseId,
                    CommentBody = 'PIF Review — Requires Additional Review\n\n' +
                        'Reason: ' + (input.exceptionType != null ? input.exceptionType : 'Unspecified') + '\n' +
                        'Assigned To: ' + output.reviewerQueue + '\n' +
                        (String.isNotBlank(input.exceptionDetails) ? '\nDetails:\n' + input.exceptionDetails : ''),
                    IsPublished = false
                );
                insert comment;

                Case c = new Case(Id = input.caseId);
                c.Payoff_Eligibility_Status__c = 'Routed for Review';
                update c;
            } catch (Exception e) {
                System.debug(LoggingLevel.WARN, 'PIFDemo_ExceptionRouter: Case update failed — ' + e.getMessage());
            }

            outputs.add(output);
        }
        return outputs;
    }
}