public class PayoffDemo_GeneratePayoffLetter {

    public class LetterInput {
        @InvocableVariable(label='Case ID' description='The Case ID to generate the payoff letter for' required=true)
        public String caseId;

        @InvocableVariable(label='Include Title Release' description='Whether to include the Title Release Form in the document package')
        public Boolean includeTitleRelease;
    }

    public class LetterOutput {
        @InvocableVariable(label='Letter Generated' description='Whether the payoff letter was successfully generated')
        public Boolean letterGenerated;

        @InvocableVariable(label='Document Name' description='The filename of the generated payoff letter PDF')
        public String documentName;

        @InvocableVariable(label='Documents Attached' description='List of all documents included in the payoff package')
        public String documentsAttached;

        @InvocableVariable(label='Delivery Options' description='Available options for delivering the payoff letter')
        public String deliveryOptions;

        @InvocableVariable(label='Status Message' description='Final status message summarizing the payoff letter generation and next steps')
        public String statusMessage;
    }

    @InvocableMethod(label='Generate Payoff Letter' description='Generates the payoff letter PDF and assembles the complete document package. Includes Title Release Form if the contract has titled assets. Returns delivery options for the customer. This is the final step in the payoff process.')
    public static List<LetterOutput> generateLetter(List<LetterInput> inputs) {
        List<LetterOutput> outputs = new List<LetterOutput>();
        for (LetterInput input : inputs) {
            LetterOutput output = new LetterOutput();

            // Get Case number for naming
            String caseNumber = '';
            try {
                Case c = [SELECT CaseNumber FROM Case WHERE Id = :input.caseId LIMIT 1];
                caseNumber = c.CaseNumber;
            } catch (Exception e) {
                caseNumber = 'Unknown';
            }

            output.letterGenerated = true;
            output.documentName = 'Payoff_Letter_' + caseNumber + '.pdf';

            String docs = '✅ Payoff Letter — ' + output.documentName;
            if (input.includeTitleRelease != null && input.includeTitleRelease) {
                docs += '\n✅ Title Release Form — Title_Release_' + caseNumber + '.pdf';
            }
            output.documentsAttached = docs;

            output.deliveryOptions = '• Download PDF\n• Email to customer\n• Save to Case Files';

            output.statusMessage =
                'Documents Generated:\n' + docs + '\n\n' +
                'Delivery Options:\n' + output.deliveryOptions + '\n\n' +
                '✅ Payoff letter is ready for delivery.';

            outputs.add(output);
        }
        return outputs;
    }
}