public class PayoffDemo_ContractStart {

    public class StartInput {
        @InvocableVariable(label='Contract Record ID' description='The Contract_c__c record ID from the current Contract page. Used when the user starts a payoff from a Contract record instead of a Case.' required=true)
        public String contractId;
    }

    public class StartOutput {
        @InvocableVariable(label='Case ID' description='The Case ID to use for all subsequent payoff actions. Either an existing linked Case or a newly created one.')
        public String caseId;

        @InvocableVariable(label='Case Number' description='The Case Number for display.')
        public String caseNumber;

        @InvocableVariable(label='Case Already Existed' description='Whether an existing Case was found (true) or a new one was created (false).')
        public Boolean caseAlreadyExisted;

        @InvocableVariable(label='Contract Number' description='The contract number (Name field) from the Contract record.')
        public String contractNumber;

        @InvocableVariable(label='Contract Status' description='The status of the Contract record.')
        public String contractStatus;

        @InvocableVariable(label='Contract Type' description='The contract type/classification.')
        public String contractType;

        @InvocableVariable(label='Balance Remaining' description='The remaining balance on the Contract.')
        public Decimal balanceRemaining;

        @InvocableVariable(label='Active Assets' description='Number of active assets on the Contract.')
        public Decimal activeAssets;

        @InvocableVariable(label='Account ID' description='The Account ID associated with the Contract, used for asset lookup in later phases.')
        public String accountId;

        @InvocableVariable(label='Status Message' description='Formatted status message showing what was found or created.')
        public String statusMessage;
    }

    @InvocableMethod(label='Start Payoff from Contract' description='Use this when the user is on a Contract record page instead of a Case. Looks up the Contract details, finds an existing linked Case or creates a new one, and returns the Case ID plus contract information so the normal payoff flow can continue.')
    public static List<StartOutput> startFromContract(List<StartInput> inputs) {
        List<StartOutput> outputs = new List<StartOutput>();

        for (StartInput input : inputs) {
            StartOutput output = new StartOutput();

            // 1. Get the Contract details
            List<Contract_c__c> contracts = [
                SELECT Id, Name, Contract_Status__c, Contract_Type__c,
                       Book_Classification__c, Balance_Remaining__c,
                       Active_Assets__c, Account__c, Account__r.Name
                FROM Contract_c__c
                WHERE Id = :input.contractId
                LIMIT 1
            ];

            if (contracts.isEmpty()) {
                output.caseId = null;
                output.statusMessage = 'Contract record not found for ID: ' + input.contractId;
                outputs.add(output);
                continue;
            }

            Contract_c__c contract = contracts[0];
            output.contractNumber = contract.Name;
            output.contractStatus = contract.Contract_Status__c;
            output.contractType = contract.Contract_Type__c;
            output.balanceRemaining = contract.Balance_Remaining__c;
            output.activeAssets = contract.Active_Assets__c;
            output.accountId = contract.Account__c;

            // 2. Check if a Case is already linked via CaseContract__c
            List<CaseContract__c> existingJunctions = [
                SELECT Case__c, Case__r.CaseNumber, Case__r.Status
                FROM CaseContract__c
                WHERE Contract__c = :input.contractId
                AND Case__r.Status != 'Closed'
                ORDER BY Case__r.CreatedDate DESC
                LIMIT 1
            ];

            if (!existingJunctions.isEmpty()) {
                // Use the existing open Case
                output.caseId = existingJunctions[0].Case__c;
                output.caseNumber = existingJunctions[0].Case__r.CaseNumber;
                output.caseAlreadyExisted = true;
                output.statusMessage = buildStatusMessage(output, contract, true);
            } else {
                // Create a new Case
                Case newCase = new Case(
                    Subject = 'Payoff Request — ' + contract.Name,
                    Status = 'Open',
                    Type = 'Buyout',
                    Reason = 'New',
                    AccountId = contract.Account__c,
                    Payoff_Contract_Number__c = contract.Name
                );
                insert newCase;

                // Create the junction
                CaseContract__c junction = new CaseContract__c(
                    Case__c = newCase.Id,
                    Contract__c = contract.Id
                );
                insert junction;

                // Re-query for Case Number
                Case created = [SELECT CaseNumber FROM Case WHERE Id = :newCase.Id LIMIT 1];
                output.caseId = newCase.Id;
                output.caseNumber = created.CaseNumber;
                output.caseAlreadyExisted = false;
                output.statusMessage = buildStatusMessage(output, contract, false);
            }

            outputs.add(output);
        }

        return outputs;
    }

    private static String buildStatusMessage(StartOutput output, Contract_c__c contract, Boolean existed) {
        String msg = '--- CONTRACT DETAILS ---\n\n';
        msg += 'Contract: ' + contract.Name + '\n';
        msg += 'Status: ' + (contract.Contract_Status__c != null ? contract.Contract_Status__c : 'N/A') + '\n';
        if (contract.Contract_Type__c != null) {
            msg += 'Type: ' + contract.Contract_Type__c + '\n';
        }
        if (contract.Balance_Remaining__c != null) {
            msg += 'Balance: $' + contract.Balance_Remaining__c.setScale(2) + '\n';
        }
        if (contract.Active_Assets__c != null && contract.Active_Assets__c > 0) {
            msg += 'Assets: ' + contract.Active_Assets__c.intValue() + ' active\n';
        }
        if (contract.Account__r != null && contract.Account__r.Name != null) {
            msg += 'Account: ' + contract.Account__r.Name + '\n';
        }
        msg += '\n';

        if (existed) {
            msg += '✅ Found existing Case ' + output.caseNumber + ' linked to this contract.';
        } else {
            msg += '✅ Created new Case ' + output.caseNumber + ' for this payoff request.';
        }

        return msg;
    }
}