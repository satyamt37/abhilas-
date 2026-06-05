public class PayoffDemo_AssetReview {

    // Fallback equipment names when no real assets are found
    private static final List<String> FALLBACK_EQUIPMENT = new List<String>{
        '336 Next Gen Excavator',
        'D6 XE Dozer',
        '930M Wheel Loader',
        '745 Articulated Truck'
    };

    private static final List<String> FALLBACK_SERIALS = new List<String>{
        'CAT38271', 'CAT52849', 'CAT71536', 'CAT93417'
    };

    public class AssetInput {
        @InvocableVariable(label='Case ID' description='The Case ID for this payoff request' required=true)
        public String caseId;

        @InvocableVariable(label='Contract Number' description='The contract number to review assets for')
        public String contractNumber;

        @InvocableVariable(label='Account ID' description='The Account ID from the contract lookup, used to find related assets')
        public String accountId;
    }

    public class AssetOutput {
        @InvocableVariable(label='Asset List' description='Formatted list of all assets on the contract with serial numbers')
        public String assetList;

        @InvocableVariable(label='Has Multiple Assets' description='Whether the contract has more than one asset')
        public Boolean hasMultipleAssets;

        @InvocableVariable(label='Has Titled Assets' description='Whether any assets on the contract require a title release')
        public Boolean hasTitledAssets;

        @InvocableVariable(label='Asset Count' description='Total number of assets on the contract')
        public Integer assetCount;

        @InvocableVariable(label='Status Message' description='Summary message about the asset review findings')
        public String statusMessage;
    }

    @InvocableMethod(label='Review Contract Assets' description='Reviews assets related to a contract by querying the Asset__c custom object through the Account. Returns real asset data including serial numbers, descriptions, and titled status. Falls back to demo data if no assets are found. Call this when the payoff type is Partial or to show asset details.')
    public static List<AssetOutput> reviewAssets(List<AssetInput> inputs) {
        List<AssetOutput> outputs = new List<AssetOutput>();
        for (AssetInput input : inputs) {
            AssetOutput output = new AssetOutput();

            List<Asset__c> realAssets = queryRealAssets(input);

            if (!realAssets.isEmpty()) {
                buildFromRealAssets(output, realAssets);
            } else {
                buildFallbackAssets(output);
            }

            outputs.add(output);
        }
        return outputs;
    }

    private static List<Asset__c> queryRealAssets(AssetInput input) {
        // Try Account ID first (most reliable path)
        if (String.isNotBlank(input.accountId)) {
            List<Asset__c> assets = [
                SELECT Id, Name, Asset_Description__c, SerialNumber__c,
                       Asset_Status__c, Titled__c, Machine_Serial_Number__c
                FROM Asset__c
                WHERE Account__c = :input.accountId
                AND Asset_Status__c IN ('BOOKED', 'ACTIVE')
                ORDER BY Name
                LIMIT 20
            ];
            if (!assets.isEmpty()) {
                return assets;
            }
        }

        // Fallback: try finding via CaseContract junction from Case
        if (String.isNotBlank(input.caseId)) {
            List<CaseContract__c> junctions = [
                SELECT Contract__r.Account__c
                FROM CaseContract__c
                WHERE Case__c = :input.caseId
                LIMIT 1
            ];
            if (!junctions.isEmpty() && junctions[0].Contract__r.Account__c != null) {
                return [
                    SELECT Id, Name, Asset_Description__c, SerialNumber__c,
                           Asset_Status__c, Titled__c, Machine_Serial_Number__c
                    FROM Asset__c
                    WHERE Account__c = :junctions[0].Contract__r.Account__c
                    AND Asset_Status__c IN ('BOOKED', 'ACTIVE')
                    ORDER BY Name
                    LIMIT 20
                ];
            }
        }

        return new List<Asset__c>();
    }

    private static void buildFromRealAssets(AssetOutput output, List<Asset__c> assets) {
        output.assetCount = assets.size();
        output.hasMultipleAssets = assets.size() > 1;
        output.hasTitledAssets = false;

        String assetListStr = '';
        for (Asset__c a : assets) {
            String serial = String.isNotBlank(a.SerialNumber__c) ? a.SerialNumber__c :
                           (String.isNotBlank(a.Machine_Serial_Number__c) ? a.Machine_Serial_Number__c : a.Name);
            String assetDesc = String.isNotBlank(a.Asset_Description__c) ? a.Asset_Description__c : a.Name;
            String titled = '';
            if (a.Titled__c == true) {
                titled = ' [TITLED]';
                output.hasTitledAssets = true;
            }
            assetListStr += '• ' + assetDesc + ' — S/N: ' + serial + titled + '\n';
        }

        output.assetList = assetListStr;
        output.statusMessage = 'Assets Found: ' + assets.size();
        if (output.hasTitledAssets) {
            output.statusMessage += '\nNote: Titled assets found — Title Release Form will be required.';
        }
    }

    private static void buildFallbackAssets(AssetOutput output) {
        // Demo fallback — fixed 3 assets for consistent output
        output.assetCount = 3;
        output.hasMultipleAssets = true;
        output.hasTitledAssets = true;

        String assetListStr = '';
        for (Integer i = 0; i < 3; i++) {
            String titled = (i == 0) ? ' [TITLED]' : '';
            assetListStr += '• ' + FALLBACK_EQUIPMENT[i] + ' — S/N: ' + FALLBACK_SERIALS[i] + titled + '\n';
        }

        output.assetList = assetListStr;
        output.statusMessage = 'Assets Found: 3' +
            '\nNote: Titled assets found — Title Release Form will be required.';
    }
}