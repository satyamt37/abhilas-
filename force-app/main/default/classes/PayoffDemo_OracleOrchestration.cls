public class PayoffDemo_OracleOrchestration {

    public class OrchestrationInput {
        @InvocableVariable(label='Case ID' description='The Case ID for this payoff request' required=true)
        public String caseId;

        @InvocableVariable(label='Contract Number' description='The contract number to generate a termination quote for')
        public String contractNumber;

        @InvocableVariable(label='Payoff Type' description='Full or Partial payoff')
        public String payoffType;
    }

    public class OrchestrationOutput {
        @InvocableVariable(label='Termination Quote Number' description='The generated termination quote reference number')
        public String terminationQuoteNumber;

        @InvocableVariable(label='Status Summary' description='Step-by-step summary of the orchestration process')
        public String statusSummary;

        @InvocableVariable(label='Success' description='Whether the orchestration completed successfully')
        public Boolean success;
    }

    @InvocableMethod(label='Generate Termination Quote' description='Generates a termination quote by orchestrating with Oracle. Validates contract status, selects termination type, identifies assets, and drafts the quote. Call this after eligibility check confirms manual payoff is required.')
    public static List<OrchestrationOutput> orchestrate(List<OrchestrationInput> inputs) {
        List<OrchestrationOutput> outputs = new List<OrchestrationOutput>();
        for (OrchestrationInput input : inputs) {
            OrchestrationOutput output = new OrchestrationOutput();

            // Deterministic TQ number based on contract number
            Integer tqSeed = stableSeed(input.contractNumber != null ? input.contractNumber : input.caseId);
            Integer tqNum = 800000 + Math.mod(tqSeed, 199999);
            output.terminationQuoteNumber = 'TQ-' + String.valueOf(tqNum);

            String termType = (input.payoffType != null && input.payoffType.equalsIgnoreCase('Partial'))
                ? 'Partial Termination' : 'Full Termination';

            output.statusSummary =
                '• Contract ' + input.contractNumber + ' validated — Status: BOOKED\n' +
                '• Termination type: ' + termType + '\n' +
                '• Asset schedule retrieved — equipment verified\n' +
                '• PPT obligations identified and included\n' +
                '• Termination quote generated: ' + output.terminationQuoteNumber + '\n\n' +
                'Termination quote ' + output.terminationQuoteNumber + ' is ready for payoff calculation.';

            output.success = true;

            // Save termination quote number to Case
            try {
                Case c = new Case(Id = input.caseId);
                c.Payoff_Quote_Number__c = output.terminationQuoteNumber;
                update c;
            } catch (Exception e) {
                // Demo
            }

            outputs.add(output);
        }
        return outputs;
    }

    private static Integer stableSeed(String s) {
        if (String.isBlank(s)) return 42;
        Integer result = 7;
        for (Integer i = 0; i < s.length(); i++) {
            result = Math.mod(result * 31 + s.charAt(i), 999983);
        }
        return result;
    }
}