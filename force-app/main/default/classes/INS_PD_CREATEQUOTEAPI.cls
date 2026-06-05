@RestResource(urlMapping='/RATES/*')
global with sharing class INS_PD_CREATEQUOTEAPI {

    // ----------------- Configuration -----------------
    private static final String INSURANCE_API_VERSION = 'v65.0'; // adjust to your org
    private static final String PD_IP_NAME            = 'PD_Rating'; // your IP API name
    private static final String PD_PRODUCT_CODE_ROOT  = 'PD_ROOT';   // your PD product code

    // Use this Named Credential for Insurance Business API callouts
    // Base URL should be: https://catfinancial--fpdinsserv.sandbox.my.salesforce.com
    private static final String INS_API_NAMED_CRED    = 'PDINS_Authentication';

    // ----------------- Request/Response DTOs (single-level only) -----------------
    global class CapitalStreamRequest {
        public PDInsuranceRequest pdInsuranceRequest;
        public String apiTrxIdentifier;
    }
    global class PDInsuranceRequest {
        public String pdQuoteNumber;
        public String customerName;
        public String customerAddress1;
        public String customerAddress2;
        public String customerAddressCity;
        public String customerAddressState;
        public String customerAddressCountry;
        public String customerAddressPostalCode;
        public String customerInsuranceState;
        public String transactionNumber;
        public String contractNumber;
        public String quoteNumber;
        public String optionCreationDate;
        public String deductibleAmount;
        public List<Asset> assets;
    }
    global class Asset {
        public String assetPrimaryKey;
        public List<AssetInfo> assetInfo;
    }
    global class AssetInfo {
        public String model;
        public String assetSerialNumber;
        public String manufacturer;
        public String year;
        public String assetCost;
    }

    global class CapitalStreamResponse {
        public PDInsuranceResponse pdInsuranceResponse;
    }
    global class PDInsuranceResponse {
        public String statusCode;
        public String statusMessage;
        public String pdQuoteNumber;
        public List<RespAsset> assets;
    }
    global class RespAsset {
        public String assetPrimaryKey;
        public List<RespInfo> assetInfo;
    }
    global class RespInfo {
        public String assetSerialNumber;
        public String premiumAmount;
        public String insuranceRate;
    }

    // ----------------- REST Entry Point -----------------
    @HttpPost
    global static CapitalStreamResponse handle() {
        RestRequest req = RestContext.request;

        Blob raw = RestContext.request.requestBody;
        String jsonBody = (raw == null) ? null : raw.toString();
        CapitalStreamRequest input =
            (CapitalStreamRequest) JSON.deserialize(jsonBody, CapitalStreamRequest.class);

        CapitalStreamResponse resp = new CapitalStreamResponse();
        resp.pdInsuranceResponse = new PDInsuranceResponse();
        resp.pdInsuranceResponse.assets = new List<RespAsset>();

        try {
            // 1) Resolve Account
            Id accountId = resolveAccountId(input);

            // 2) Create Insurance Quote via Insurance Business API (Named Credential)
            Id quoteId = createInsuranceQuote(input, accountId);

            // 3) Run OmniStudio Integration Procedure (rating)
        //    Map<String, Object> ipResult = runIntegrationProcedure(quoteId, input);

            // 4) Build response: echo pdQuoteNumber and map results back to assets
            resp.pdInsuranceResponse.pdQuoteNumber =
                (input.pdInsuranceRequest != null ? input.pdInsuranceRequest.pdQuoteNumber : null);

           // Map<String, Map<String, Object>> resultBySerial = indexIpResultsBySerial(ipResult);
/*
            if (input.pdInsuranceRequest != null && input.pdInsuranceRequest.assets != null) {
                for (Asset a : input.pdInsuranceRequest.assets) {
                    RespAsset outAsset = new RespAsset();
                    outAsset.assetPrimaryKey = a.assetPrimaryKey;
                    outAsset.assetInfo = new List<RespInfo>();

                    if (a.assetInfo != null) {
                        for (AssetInfo ai : a.assetInfo) {
                            RespInfo outInfo = new RespInfo();
                            outInfo.assetSerialNumber = ai.assetSerialNumber;

                            Map<String, Object> row =
                                (resultBySerial.containsKey(ai.assetSerialNumber))
                                ? resultBySerial.get(ai.assetSerialNumber)
                                : new Map<String, Object>();

                            Decimal premium = toDecimal(row.get('premiumAmount'));
                            Decimal rate    = toDecimal(row.get('insuranceRate'));

                            outInfo.premiumAmount = (premium == null ? null : String.valueOf(premium));
                            outInfo.insuranceRate = (rate    == null ? null : String.valueOf(rate));

                            outAsset.assetInfo.add(outInfo);
                        }
                    }
                    resp.pdInsuranceResponse.assets.add(outAsset);
                }
            }

            resp.pdInsuranceResponse.statusCode    = '200';
            resp.pdInsuranceResponse.statusMessage = 'Success';*/
        } catch (Exception ex) {
            resp.pdInsuranceResponse.statusCode    = '500';
            resp.pdInsuranceResponse.statusMessage = ex.getMessage();
        } 

        return resp;
    }

    // ----------------- Create Quote via Insurance Business API (Named Credential) -----------------
    private static Id createInsuranceQuote(CapitalStreamRequest input, Id accountId) {
        Http http = new Http();
        HttpRequest r = new HttpRequest();

        // Build endpoint using Named Credential as the base
        // Named Credential base URL: https://catfinancial--fpdinsserv.sandbox.my.salesforce.com
        String path = '/services/data/' + INSURANCE_API_VERSION + '/connect/insurance/quotes';
        r.setEndpoint('callout:' + INS_API_NAMED_CRED + path);

        r.setMethod('POST');
        // Do NOT set Authorization; Named Credential injects it
        r.setHeader('Content-Type', 'application/json');
        r.setTimeout(60000);

        Map<String, Object> body = new Map<String, Object>();
        String quoteName = 'PD Quote - ' + safe(input.pdInsuranceRequest != null ? input.pdInsuranceRequest.contractNumber : null);
        if (String.isBlank(quoteName)) quoteName = 'PD Quote';
        body.put('quoteName', quoteName);

        if (accountId != null) {
            body.put('accountId', accountId);
        }

        body.put('configOptions', new Map<String, Object>{
            'executePricing' => true,
            'validateProductCatalog' => false,
            'executeConfigurationRules' => true,
            'executeQualificationRules' => false
        });
        body.put('options', new Map<String, Object>{
            'saveQuote' => true,
            'productSellingModel' => 'One Time'
        });

        List<Object> quoteInputs = new List<Object>();
        if (input.pdInsuranceRequest != null && input.pdInsuranceRequest.assets != null) {
            Integer index = 0;
            for (Asset a : input.pdInsuranceRequest.assets) {
                if (a.assetInfo == null){ continue;
                                        }
                for (AssetInfo ai : a.assetInfo) {
                    Map<String, Object> one = new Map<String, Object>();
                    one.put('productCode', PD_PRODUCT_CODE_ROOT);
                    one.put('instanceKeys', new List<String>{ 'Root', 'Item' + String.valueOf(++index) });

                    Map<String, Object> attrs = new Map<String, Object>();
                    attrs.put('Asset_Serial_Number__c', ai.assetSerialNumber);
                    attrs.put('Asset_Model__c',         ai.model);
                    attrs.put('Asset_Manufacturer__c',  ai.manufacturer);
                    attrs.put('Asset_Year__c',          ai.year);
                    attrs.put('Asset_Cost__c',          ai.assetCost);
                    attrs.put('Deductible__c',          (input.pdInsuranceRequest != null ? input.pdInsuranceRequest.deductibleAmount : null));
                    attrs.put('Asset_Primary_Key__c',   a.assetPrimaryKey);
                    one.put('attributes', attrs);

                    quoteInputs.add(one);
                }
            }
        }
        body.put('quoteInputs', quoteInputs);

        r.setBody(JSON.serialize(body));

        HttpResponse res = http.send(r);
        Integer sc = res.getStatusCode();
        system.debug('RESPONSECODE'+sc);
        system.debug('RESPONSEBODY'+res.getBody());
      
        if (sc < 200 || sc >= 300) {
          //  throw new AuraHandledException('Create Quote API failed: ' + res.getStatus() + ' - ' + res.getBody());
        }

        Map<String, Object> out = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
        String quoteId = (String) out.get('id');
        if (String.isBlank(quoteId)) quoteId = (String) out.get('quoteId');
        if (String.isBlank(quoteId)) {
            //throw new AuraHandledException('Create Quote API returned no Quote Id.');
        }
        return (Id) quoteId;
    }

    // ----------------- Invoke Integration Procedure -----------------
    private static Map<String, Object> runIntegrationProcedure(Id quoteId, CapitalStreamRequest input) {
        Map<String, Object> payload = new Map<String, Object>{
            'QuoteId'    => (String)quoteId,
            'Deductible' => (input.pdInsuranceRequest != null ? input.pdInsuranceRequest.deductibleAmount : null),
            'Assets'     => buildAssetArrayForIP(input)
        };

        ConnectAPI.IntegrationProcedureServiceRunInputRepresentation apiIn =
            new ConnectAPI.IntegrationProcedureServiceRunInputRepresentation();
        apiIn.input = new List<String>{ JSON.serialize(payload) };

        ConnectAPI.IntegrationProcedureServiceRunOptionsRepresentation opts =
            new ConnectAPI.IntegrationProcedureServiceRunOptionsRepresentation();
        opts.isDebug = false;
        apiIn.options = opts;

        ConnectAPI.IntegrationProcedureServiceRunOutputRepresentation out =
            ConnectAPI.OmniDesignerConnect.integrationProcedureExecute(PD_IP_NAME, apiIn);

        if (out != null && out.response != null && !out.response.isEmpty()) {
            return (Map<String, Object>) JSON.deserializeUntyped(out.response[0]);
        }
        return new Map<String, Object>();
    }

    // ----------------- Helpers -----------------
    private static Id resolveAccountId(CapitalStreamRequest input) {
        if (input == null || input.pdInsuranceRequest == null || String.isBlank(input.pdInsuranceRequest.customerName)) {
            return null;
        }
        List<Account> accts = [
            SELECT Id FROM Account
            WHERE Name = :input.pdInsuranceRequest.customerName
            LIMIT 1
        ];
        return accts.isEmpty() ? null : accts[0].Id;
    }

    private static List<Object> buildAssetArrayForIP(CapitalStreamRequest input) {
        List<Object> arr = new List<Object>();
        if (input == null || input.pdInsuranceRequest == null || input.pdInsuranceRequest.assets == null) return arr;

        for (Asset a : input.pdInsuranceRequest.assets) {
            if (a.assetInfo == null) continue;
            for (AssetInfo ai : a.assetInfo) {
                Map<String, Object> row = new Map<String, Object>();
                row.put('assetPrimaryKey',   a.assetPrimaryKey);
                row.put('assetSerialNumber', ai.assetSerialNumber);
                row.put('model',             ai.model);
                row.put('manufacturer',      ai.manufacturer);
                row.put('year',              ai.year);
                row.put('assetCost',         ai.assetCost);
                arr.add(row);
            }
        }
        return arr;
    }

    private static Map<String, Map<String, Object>> indexIpResultsBySerial(Map<String, Object> ip) {
        Map<String, Map<String, Object>> bySerial = new Map<String, Map<String, Object>>();
        if (ip == null) return bySerial;

        List<Object> rows = (List<Object>) ip.get('results');
        if (rows == null) return bySerial;

        for (Object o : rows) {
            Map<String, Object> m = (Map<String, Object>) o;
            String serial = (String) m.get('assetSerialNumber');
            if (!String.isBlank(serial)) {
                bySerial.put(serial, m);
            }
        }
        return bySerial;
    }

    private static String safe(String s) { return (s == null ? '' : s); }
    private static Decimal toDecimal(Object o) {
        if (o == null) return null;
        if (o instanceof Decimal) return (Decimal) o;
        try { return Decimal.valueOf(String.valueOf(o)); } catch (Exception e) { return null; }
    }
}