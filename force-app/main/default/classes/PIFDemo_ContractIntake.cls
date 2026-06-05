public with sharing class PIFDemo_ContractIntake {

    public class IntakeInput {
        @InvocableVariable(label='Case ID' description='The Case ID for this PIF request' required=true)
        public String caseId;

        @InvocableVariable(label='Contract Number' description='The contract number to look up (e.g. 001-00123456). If blank, will attempt to find from Case context.')
        public String contractNumber;

        @InvocableVariable(label='Contract ID' description='The contract record ID if triggered from a contract record page')
        public String contractId;
    }

    public class IntakeOutput {
        @InvocableVariable(label='Contract Found' description='Whether the contract was successfully located')
        public Boolean contractFound;

        @InvocableVariable(label='Contract Number' description='The contract number that was found')
        public String contractNumber;

        @InvocableVariable(label='Contract Status' description='Current status of the contract (e.g. TERMINATED)')
        public String contractStatus;

        @InvocableVariable(label='Net Investment' description='Net investment amount on the contract')
        public Decimal netInvestment;

        @InvocableVariable(label='Residual Amount' description='Residual amount on the contract')
        public Decimal residualAmount;

        @InvocableVariable(label='Past Due Balance' description='Total past due balance on the contract')
        public Decimal pastDueBalance;

        @InvocableVariable(label='Termination Date' description='Contract termination date formatted as MM/DD/YYYY')
        public String terminationDate;

        @InvocableVariable(label='Contract Account ID' description='The Account ID associated with the contract, used for asset lookups')
        public String contractAccountId;

        @InvocableVariable(label='Status Message' description='Formatted contract summary for display to the user')
        public String statusMessage;
    }

    @InvocableMethod(label='PIF Contract Intake' description='Looks up a contract by number or ID for Paid-in-Full processing. Returns contract status, balances, and termination date. Call this as the first step when a user requests PIF processing.')
    public static List<IntakeOutput> lookupContract(List<IntakeInput> inputs) {
        List<IntakeOutput> outputs = new List<IntakeOutput>();
        for (IntakeInput input : inputs) {
            IntakeOutput output = new IntakeOutput();

            contract_c__c contract = findContract(input);

            if (contract == null) {
                output.contractFound = false;
                output.statusMessage = '❌ Contract not found. Please verify the contract number and try again.';
                outputs.add(output);
                continue;
            }

            output.contractFound = true;
            output.contractNumber = contract.Name;
            output.contractStatus = contract.Contract_Status__c;
            output.netInvestment = contract.Net_Investment__c != null ? contract.Net_Investment__c : 0;
            output.residualAmount = contract.Residual__c != null ? contract.Residual__c : 0;
            output.pastDueBalance = contract.Past_Due_Total__c != null ? contract.Past_Due_Total__c : 0;
            output.contractAccountId = contract.Account__c;

            if (contract.Termination_Date__c != null) {
                DateTime dt = DateTime.newInstance(
                    contract.Termination_Date__c.year(),
                    contract.Termination_Date__c.month(),
                    contract.Termination_Date__c.day()
                );
                output.terminationDate = dt.format('MM/dd/yyyy');
            } else {
                output.terminationDate = 'N/A';
            }

            output.statusMessage = '✅ Contract found.\n\n' +
                'Here\'s what I see:\n' +
                '• Contract Number: ' + output.contractNumber + '\n' +
                '• Contract Status: ' + output.contractStatus + '\n' +
                '• Net Investment: $' + output.netInvestment.setScale(2) + '\n' +
                '• Residual Amount: $' + output.residualAmount.setScale(2) + '\n' +
                '• Past Due Balance: $' + output.pastDueBalance.setScale(2) + '\n' +
                '• Termination Date: ' + output.terminationDate + '\n\n' +
                'Beginning Paid-in-Full eligibility review.';

            // Save contract number to Case
            try {
                Case c = new Case(Id = input.caseId);
                c.Payoff_Contract_Number__c = output.contractNumber;
                update c;
            } catch (Exception e) {
                System.debug(LoggingLevel.WARN, 'PIFDemo_ContractIntake: Case update failed — ' + e.getMessage());
            }

            outputs.add(output);
        }
        return outputs;
    }

    private static contract_c__c findContract(IntakeInput input) {
        // Path 1: Direct contract ID (from record page context)
        if (String.isNotBlank(input.contractId)) {
            List<contract_c__c> contracts = [
                SELECT Id, Name, Contract_Status__c, Net_Investment__c, Residual__c,
                       Past_Due_Total__c, Termination_Date__c, Account__c
                FROM contract_c__c
                WHERE Id = :input.contractId
                LIMIT 1
            ];
            if (!contracts.isEmpty()) {
                return contracts[0];
            }
        }

        // Path 2: Contract number (from chat input)
        if (String.isNotBlank(input.contractNumber)) {
            List<contract_c__c> contracts = [
                SELECT Id, Name, Contract_Status__c, Net_Investment__c, Residual__c,
                       Past_Due_Total__c, Termination_Date__c, Account__c
                FROM contract_c__c
                WHERE Name = :input.contractNumber
                LIMIT 1
            ];
            if (!contracts.isEmpty()) {
                return contracts[0];
            }
        }

        // Path 3: From Case junction
        if (String.isNotBlank(input.caseId)) {
            List<CaseContract__c> junctions = [
                SELECT Contract__r.Id, Contract__r.Name, Contract__r.Contract_Status__c,
                       Contract__r.Net_Investment__c, Contract__r.Residual__c,
                       Contract__r.Past_Due_Total__c, Contract__r.Termination_Date__c,
                       Contract__r.Account__c
                FROM CaseContract__c
                WHERE Case__c = :input.caseId
                ORDER BY Contract__r.Contract_Status__c ASC
                LIMIT 1
            ];
            if (!junctions.isEmpty()) {
                return junctions[0].Contract__r;
            }
        }

        return null;
    }
}