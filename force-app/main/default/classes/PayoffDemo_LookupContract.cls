public class PayoffDemo_LookupContract {

    public class LookupInput {
        @InvocableVariable(label='Case ID' description='The Case ID to look up related contracts for' required=true)
        public String caseId;
    }

    public class LookupOutput {
        @InvocableVariable(label='Contracts Found' description='Whether any related contracts were found on this Case')
        public Boolean contractsFound;

        @InvocableVariable(label='Contract Count' description='Number of related contracts on this Case')
        public Integer contractCount;

        @InvocableVariable(label='Contract Summary' description='Formatted summary of all related contracts including number, status, type, balance, and asset count')
        public String contractSummary;

        @InvocableVariable(label='Primary Contract Number' description='The contract number of the first BOOKED contract found, or the first contract if none are BOOKED')
        public String primaryContractNumber;

        @InvocableVariable(label='Primary Contract Status' description='The status of the primary contract')
        public String primaryContractStatus;

        @InvocableVariable(label='Primary Contract Type' description='The contract type/classification of the primary contract')
        public String primaryContractType;

        @InvocableVariable(label='Primary Balance Remaining' description='The remaining balance on the primary contract')
        public Decimal primaryBalanceRemaining;

        @InvocableVariable(label='Primary Active Assets' description='Number of active assets on the primary contract')
        public Decimal primaryActiveAssets;

        @InvocableVariable(label='Primary Contract Account ID' description='The Account ID associated with the primary contract, used for asset lookup')
        public String primaryContractAccountId;
    }

    @InvocableMethod(label='Lookup Related Contracts' description='Looks up contracts related to a Case through the CaseContract junction object. Returns contract details including number, status, type, balance, and active asset count. Call this at the start of a payoff request to identify which contract the user wants to pay off.')
    public static List<LookupOutput> lookupContracts(List<LookupInput> inputs) {
        List<LookupOutput> outputs = new List<LookupOutput>();
        for (LookupInput input : inputs) {
            LookupOutput output = new LookupOutput();

            List<CaseContract__c> junctions = [
                SELECT Id, Contract__c, Contract__r.Name, Contract__r.Contract_Status__c,
                       Contract__r.Contract_Type__c, Contract__r.Book_Classification__c,
                       Contract__r.Balance_Remaining__c, Contract__r.Active_Assets__c,
                       Contract__r.Account__c
                FROM CaseContract__c
                WHERE Case__c = :input.caseId
                ORDER BY Contract__r.Contract_Status__c ASC
                LIMIT 20
            ];

            output.contractCount = junctions.size();
            output.contractsFound = !junctions.isEmpty();

            if (junctions.isEmpty()) {
                output.contractSummary = 'No related contracts found on this Case.';
                outputs.add(output);
                continue;
            }

            // Find primary contract — prefer BOOKED status
            CaseContract__c primary = junctions[0];
            for (CaseContract__c jn : junctions) {
                if (jn.Contract__r.Contract_Status__c == 'BOOKED') {
                    primary = jn;
                    break;
                }
            }

            output.primaryContractNumber = primary.Contract__r.Name;
            output.primaryContractStatus = primary.Contract__r.Contract_Status__c;
            output.primaryContractType = primary.Contract__r.Contract_Type__c;
            output.primaryBalanceRemaining = primary.Contract__r.Balance_Remaining__c;
            output.primaryActiveAssets = primary.Contract__r.Active_Assets__c;
            output.primaryContractAccountId = primary.Contract__r.Account__c;

            String summary = '';
            for (CaseContract__c jn : junctions) {
                Contract_c__c c = jn.Contract__r;
                summary += '• ' + c.Name + ' — ' + c.Contract_Status__c;
                if (c.Contract_Type__c != null) {
                    summary += ' | ' + c.Contract_Type__c;
                }
                if (c.Balance_Remaining__c != null) {
                    summary += ' | Balance: $' + c.Balance_Remaining__c.setScale(2);
                }
                if (c.Active_Assets__c != null && c.Active_Assets__c > 0) {
                    summary += ' | Assets: ' + c.Active_Assets__c.intValue();
                }
                summary += '\n';
            }
            output.contractSummary = summary;

            outputs.add(output);
        }
        return outputs;
    }
}