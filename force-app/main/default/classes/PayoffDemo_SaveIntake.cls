public class PayoffDemo_SaveIntake {

    public class IntakeInput {
        @InvocableVariable(label='Case ID' description='The ID of the Case record to save intake data to' required=true)
        public String caseId;

        @InvocableVariable(label='Contract Number' description='The contract number provided by the customer, typically in format 001-XXXXXXXX')
        public String contractNumber;

        @InvocableVariable(label='Payoff Type' description='Whether this is a Full or Partial payoff')
        public String payoffType;

        @InvocableVariable(label='Payoff Reason' description='Reason for payoff request: Buyout, Trade-In, Insurance, or Other')
        public String payoffReason;

        @InvocableVariable(label='Good Through Date' description='The desired payoff good-through date in YYYY-MM-DD format')
        public String goodThroughDate;
    }

    public class IntakeOutput {
        @InvocableVariable(label='Success' description='Whether the intake information was saved successfully')
        public Boolean success;

        @InvocableVariable(label='Message' description='Confirmation or error message')
        public String message;
    }

    @InvocableMethod(label='Save Payoff Intake' description='Saves the payoff request intake information collected from the customer onto the Case record fields. Call this after gathering contract number, payoff type, reason, and good-through date.')
    public static List<IntakeOutput> saveIntake(List<IntakeInput> inputs) {
        List<IntakeOutput> outputs = new List<IntakeOutput>();
        for (IntakeInput input : inputs) {
            IntakeOutput output = new IntakeOutput();
            try {
                Case c = new Case(Id = input.caseId);
                c.Payoff_Contract_Number__c = input.contractNumber;
                c.Payoff_Type__c = input.payoffType;
                c.Payoff_Reason__c = input.payoffReason;
                if (String.isNotBlank(input.goodThroughDate)) {
                    c.Payoff_Good_Through_Date__c = Date.valueOf(input.goodThroughDate);
                }
                update c;
                output.success = true;
                output.message =

                    'Contract: ' + input.contractNumber + '\n' +
                    'Type: ' + input.payoffType + '\n' +
                    'Reason: ' + input.payoffReason + '\n' +
                    'Good Thru: ' + (String.isNotBlank(input.goodThroughDate) ? input.goodThroughDate : 'TBD') + '\n\n' +
                    '✅ Case updated. Proceeding to eligibility check.';
            } catch (Exception e) {
                output.success = false;
                output.message = 'Error saving intake: ' + e.getMessage();
            }
            outputs.add(output);
        }
        return outputs;
    }
}