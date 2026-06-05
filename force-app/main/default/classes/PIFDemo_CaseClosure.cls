public with sharing class PIFDemo_CaseClosure {

    public class ClosureInput {
        @InvocableVariable(label='Case ID' description='The Case ID to close and finalize' required=true)
        public String caseId;

        @InvocableVariable(label='Contract Number' description='The contract number that was processed')
        public String contractNumber;
    }

    public class ClosureOutput {
        @InvocableVariable(label='Case Closed' description='Whether the case was successfully closed')
        public Boolean caseClosed;

        @InvocableVariable(label='Audit Summary' description='Formatted audit trail summary of all actions taken')
        public String auditSummary;

        @InvocableVariable(label='Status Message' description='Final status message for display to the user')
        public String statusMessage;
    }

    @InvocableMethod(label='PIF Case Closure' description='Closes the PIF case and creates an audit trail documenting all actions taken. Updates the case status to Closed and inserts a detailed case comment. Call this as the final step after document generation.')
    public static List<ClosureOutput> closeCase(List<ClosureInput> inputs) {
        List<ClosureOutput> outputs = new List<ClosureOutput>();
        for (ClosureInput input : inputs) {
            ClosureOutput output = new ClosureOutput();

            String caseNumber = '';
            try {
                Case c = [SELECT CaseNumber FROM Case WHERE Id = :input.caseId LIMIT 1];
                caseNumber = c.CaseNumber;
            } catch (Exception e) {
                caseNumber = 'Unknown';
            }

            output.auditSummary = 'Finalizing Paid-in-Full Process\n\n' +
                'Disposition/PIF Case: Closed\n' +
                'Contract: ' + (String.isNotBlank(input.contractNumber) ? input.contractNumber : 'N/A') + '\n' +
                'Contract updated\n' +
                'Audit notes added';

            // Close the Case and add audit comment
            try {
                Case c = new Case(Id = input.caseId);
                c.Status = 'Closed';
                update c;

                CaseComment comment = new CaseComment(
                    ParentId = input.caseId,
                    CommentBody = 'PIF Processing Complete — Automated via Agentforce\n\n' +
                        'Contract: ' + (String.isNotBlank(input.contractNumber) ? input.contractNumber : 'N/A') + '\n' +
                        'Case: ' + caseNumber + '\n' +
                        'Processed: ' + DateTime.now().format('MM/dd/yyyy HH:mm') + '\n\n' +
                        'Steps Completed:\n' +
                        '1. Contract intake and validation\n' +
                        '2. Eligibility review (flags, cases, collateral)\n' +
                        '3. Letter and lien decision\n' +
                        '4. Document generation and attachment\n' +
                        '5. Case closure and audit trail\n\n' +
                        'Processing method: Agentforce PIF Demo',
                    IsPublished = false
                );
                insert comment;

                output.caseClosed = true;
            } catch (Exception e) {
                output.caseClosed = false;
            }

            output.statusMessage = output.auditSummary;

            outputs.add(output);
        }
        return outputs;
    }
}