public class PayoffDemo_CalculatePayoff {

    public class CalculateInput {
        @InvocableVariable(label='Case ID' description='The Case ID for this payoff request' required=true)
        public String caseId;

        @InvocableVariable(label='Termination Quote Number' description='The termination quote number from the Oracle orchestration step')
        public String terminationQuoteNumber;

        @InvocableVariable(label='Good Through Date' description='The payoff good-through date in YYYY-MM-DD format')
        public String goodThroughDate;

        @InvocableVariable(label='Payoff Type' description='Full or Partial payoff')
        public String payoffType;
    }

    public class CalculateOutput {
        @InvocableVariable(label='Principal Balance' description='The remaining principal balance amount')
        public Decimal principalBalance;

        @InvocableVariable(label='Fees and Penalties' description='Total fees and penalties amount')
        public Decimal feesAndPenalties;

        @InvocableVariable(label='Personal Property Tax' description='Personal Property Tax (PPT) amount')
        public Decimal personalPropertyTax;

        @InvocableVariable(label='Sales Tax' description='Applicable sales tax amount')
        public Decimal salesTax;

        @InvocableVariable(label='Total Payoff Amount' description='The total payoff amount due')
        public Decimal totalPayoffAmount;

        @InvocableVariable(label='Good Through Date' description='The date the payoff amount is valid through')
        public String goodThroughDate;

        @InvocableVariable(label='Payoff Summary' description='Formatted payoff summary for display to the user')
        public String payoffSummary;
    }

    @InvocableMethod(label='Calculate Payoff Amount' description='Calculates the payoff amount based on the termination quote. Returns a breakdown of principal balance, fees, taxes, and total amount with a formatted summary. Call this after the termination quote is generated.')
    public static List<CalculateOutput> calculate(List<CalculateInput> inputs) {
        List<CalculateOutput> outputs = new List<CalculateOutput>();
        for (CalculateInput input : inputs) {
            CalculateOutput output = new CalculateOutput();

            // Deterministic amounts based on Case ID — higher for full payoffs
            Boolean isPartial = (input.payoffType != null && input.payoffType.equalsIgnoreCase('Partial'));
            Integer baseMin = isPartial ? 50000 : 150000;
            Integer baseRange = isPartial ? 100000 : 200000;
            Integer seed = stableSeed(input.caseId);
            Decimal rawBase = baseMin + Math.mod(seed, baseRange);

            output.principalBalance = (rawBase / 100).setScale(2);
            output.feesAndPenalties = (output.principalBalance * 0.015).setScale(2);
            output.personalPropertyTax = (output.principalBalance * 0.038).setScale(2);
            output.salesTax = (output.principalBalance * 0.024).setScale(2);
            output.totalPayoffAmount = (output.principalBalance + output.feesAndPenalties + output.personalPropertyTax + output.salesTax).setScale(2);

            if (String.isNotBlank(input.goodThroughDate)) {
                output.goodThroughDate = input.goodThroughDate;
            } else {
                output.goodThroughDate = String.valueOf(Date.today().addDays(30));
            }

            output.payoffSummary =
                'Quote Reference: ' + input.terminationQuoteNumber + '\n\n' +
                'Principal Balance: $' + formatCurrency(output.principalBalance) + '\n' +
                'Fees & Penalties: $' + formatCurrency(output.feesAndPenalties) + '\n' +
                'Personal Property Tax (PPT): $' + formatCurrency(output.personalPropertyTax) + '\n' +
                'Sales Tax: $' + formatCurrency(output.salesTax) + '\n\n' +
                'Total Payoff Amount: $' + formatCurrency(output.totalPayoffAmount) + '\n\n' +
                'Good Through Date: ' + output.goodThroughDate + '\n\n' +
                '✅ Payoff amount calculated and saved to Case.';

            // Save total amount to Case
            try {
                Case c = new Case(Id = input.caseId);
                c.Payoff_Total_Amount__c = output.totalPayoffAmount;
                if (String.isNotBlank(output.goodThroughDate)) {
                    c.Payoff_Good_Through_Date__c = Date.valueOf(output.goodThroughDate);
                }
                update c;
            } catch (Exception e) {
                // Demo
            }

            outputs.add(output);
        }
        return outputs;
    }

    private static String formatCurrency(Decimal amount) {
        return String.valueOf(amount.setScale(2));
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