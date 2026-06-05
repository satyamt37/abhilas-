@RestResource(urlMapping='/PDCSRATES/*')
global with sharing class INS_PD_CS_QUOTEAPI {

    /* ===================== CONFIG ===================== */
    private static final String INSURANCE_API_VERSION = 'v66.0';
    private static final String INS_API_NAMED_CRED    = 'PDINS_Authentication';
    private static final String CACHE_PARTITION       = 'local.PDRating';
    private static final Integer CACHE_TTL_SECONDS    = 86400; /* 24 hours */


    /* ===================== DTOs ===================== */

    global class CapitalStreamRequest {
        public PDInsuranceRequest pdInsuranceRequest;
        public String apiTrxIdentifier;
    }

    global class PDInsuranceRequest {
        public String pdQuoteNumber;
        public String customerName;
        public String customerInsuranceState;
        public String optionCreationDate;
        public String deductibleAmount;
        public Boolean includeTiming;
        public List<Asset> assets;
    }

    global class Asset {
        public String assetPrimaryKey;
        public List<AssetInfo> assetInfo;
    }

    global class AssetInfo {
        public String productFamily;
        public String model;
        public String assetSerialNumber;
        public String manufacturer;
        public String year;
        public String assetCost;
        public String deductibleAmount;
    }

    global class QuoteResponseWrapper {
        public PDInsuranceResponse pdInsuranceResponse;
    }

    global class PDInsuranceResponse {
        public String statusMessage;
        public String statusCode;
        public String pdQuoteNumber;
        public List<AssetNode> assets;
    }

    global class AssetNode {
        public String assetPrimaryKey;
        public List<AssetInfoNode> assetInfo;
    }

    global class AssetInfoNode {
        public String premiumAmount;
        public String baseRateFactor;
        public String assetSerialNumber;
    }

    public class QuoteApiException extends Exception {}

    private class TimingMetrics {
        public Long ratingCalloutMs = 0;
        public Long mappingLoopMs = 0;
        public Long totalMs = 0;
        public Integer cacheHits = 0;
        public Integer cacheMisses = 0;
        public String cacheError;
        public String firstCacheKey;
    }


    /* ===================== REST ENTRY ===================== */

    @HttpPost
    global static QuoteResponseWrapper handle() {

        Blob raw = RestContext.request.requestBody;
        String jsonBody = raw == null ? null : raw.toString();

        QuoteResponseWrapper resp = new QuoteResponseWrapper();
        resp.pdInsuranceResponse = new PDInsuranceResponse();
        resp.pdInsuranceResponse.assets = new List<AssetNode>();

        if (String.isBlank(jsonBody)) {
            resp.pdInsuranceResponse.statusCode = '400';
            resp.pdInsuranceResponse.statusMessage = 'Request body is empty.';
            return resp;
        }

        CapitalStreamRequest input;
        try {
            input = (CapitalStreamRequest) JSON.deserialize(jsonBody, CapitalStreamRequest.class);
        } catch (Exception e) {
            resp.pdInsuranceResponse.statusCode = '400';
            resp.pdInsuranceResponse.statusMessage = 'Invalid JSON: ' + e.getMessage();
            return resp;
        }

        resp.pdInsuranceResponse.pdQuoteNumber =
            input.pdInsuranceRequest != null ? input.pdInsuranceRequest.pdQuoteNumber : null;

        Boolean includeTiming =
            input != null && input.pdInsuranceRequest != null && input.pdInsuranceRequest.includeTiming == true;
        TimingMetrics timing = includeTiming ? new TimingMetrics() : null;
        Long requestStartMs = includeTiming ? Datetime.now().getTime() : 0;

        try {
            /* 1 Build per-asset cache keys & look up cache */
            Cache.OrgPartition orgPart = null;
            try {
                orgPart = Cache.Org.getPartition(CACHE_PARTITION);
            } catch (Exception cacheInitEx) {
                /* Partition not available — skip caching, call API for everything */
            }

            Map<String, Map<String, String>> ratingData = new Map<String, Map<String, String>>();
            List<Asset> missedAssets = new List<Asset>();

            if (input.pdInsuranceRequest != null && input.pdInsuranceRequest.assets != null) {
                for (Asset a : input.pdInsuranceRequest.assets) {
                    if (a.assetInfo == null) continue;
                    List<AssetInfo> missedInfos = new List<AssetInfo>();

                    for (AssetInfo ai : a.assetInfo) {
                        String ck = buildCacheKey(input.pdInsuranceRequest, ai);
                        if (timing != null && timing.firstCacheKey == null) {
                            timing.firstCacheKey = ck;
                        }

                        Boolean foundInCache = false;
                        if (orgPart != null && !String.isBlank(ck)) {
                            String cachedVal = (String) orgPart.get(ck);
                            if (cachedVal != null) {
                                Map<String, String> rd = parseCachedValue(cachedVal);
                                String mapKey = !String.isBlank(ai.assetSerialNumber)
                                    ? ai.assetSerialNumber : ck;
                                ratingData.put(mapKey, rd);
                                if (timing != null) timing.cacheHits++;
                                foundInCache = true;
                            }
                        }

                        if (!foundInCache) {
                            missedInfos.add(ai);
                            if (timing != null) timing.cacheMisses++;
                        }
                    }

                    if (!missedInfos.isEmpty()) {
                        Asset missedAsset = new Asset();
                        missedAsset.assetPrimaryKey = a.assetPrimaryKey;
                        missedAsset.assetInfo = missedInfos;
                        missedAssets.add(missedAsset);
                    }
                }
            }

            /* 2 Call Product Rating API only for cache-missed assets */
            Long ratingStartMs = includeTiming ? Datetime.now().getTime() : 0;
            if (!missedAssets.isEmpty()) {
                /* Build a filtered request with only missed assets */
                CapitalStreamRequest filteredInput = new CapitalStreamRequest();
                filteredInput.apiTrxIdentifier = input.apiTrxIdentifier;
                filteredInput.pdInsuranceRequest = new PDInsuranceRequest();
                filteredInput.pdInsuranceRequest.pdQuoteNumber = input.pdInsuranceRequest.pdQuoteNumber;
                filteredInput.pdInsuranceRequest.customerName = input.pdInsuranceRequest.customerName;
                filteredInput.pdInsuranceRequest.customerInsuranceState = input.pdInsuranceRequest.customerInsuranceState;
                filteredInput.pdInsuranceRequest.optionCreationDate = input.pdInsuranceRequest.optionCreationDate;
                filteredInput.pdInsuranceRequest.deductibleAmount = input.pdInsuranceRequest.deductibleAmount;
                filteredInput.pdInsuranceRequest.assets = missedAssets;

                Map<String, Map<String, String>> apiResult = callProductRating(filteredInput);
                if (includeTiming) {
                    timing.ratingCalloutMs = Datetime.now().getTime() - ratingStartMs;
                }
                ratingData.putAll(apiResult);

                /* Store API results in cache */
                if (orgPart != null) {
                    storeBatchInCache(orgPart, filteredInput, apiResult, timing);
                }
            } else if (includeTiming) {
                timing.ratingCalloutMs = 0;
            }

            /* 4 Map rating data to every asset in response */
            mapRatingDataToResponse(ratingData, input, resp, timing);

            resp.pdInsuranceResponse.statusCode = '200';
            resp.pdInsuranceResponse.statusMessage = 'Success';

            if (includeTiming) {
                timing.totalMs = Datetime.now().getTime() - requestStartMs;
                resp.pdInsuranceResponse.statusMessage = buildTimingStatusMessage(resp.pdInsuranceResponse.statusMessage, timing);
            }

        } catch (Exception e) {
            resp.pdInsuranceResponse.statusCode = '500';
            resp.pdInsuranceResponse.statusMessage = e.getMessage();
            if (includeTiming) {
                timing.totalMs = Datetime.now().getTime() - requestStartMs;
                resp.pdInsuranceResponse.statusMessage = buildTimingStatusMessage(resp.pdInsuranceResponse.statusMessage, timing);
            }
        }

        return resp;
    }

    /* ===================== PRODUCT RATING ===================== */

    private static Map<String, Map<String, String>> callProductRating(CapitalStreamRequest input) {
        if (input == null || input.pdInsuranceRequest == null) {
            throw new QuoteApiException('Input or pdInsuranceRequest is null');
        }

        PDInsuranceRequest pdr = input.pdInsuranceRequest;

        HttpRequest r = new HttpRequest();
        r.setEndpoint('callout:' + INS_API_NAMED_CRED +
            '/services/data/' + INSURANCE_API_VERSION + '/connect/insurance/product-rating');
        r.setMethod('POST');
        r.setHeader('Content-Type', 'application/json');
        r.setHeader('Accept-Encoding', 'gzip');
        r.setTimeout(60000);

        Map<String, Object> body = new Map<String, Object>{
            'transactionType'  => 'Physical_Damage_Transaction',
            'effectiveDate'    => toIso8601(Date.today()),
            'ratingOptions'    => new Map<String, Object>{
                'executePricing'       => true,
                'returnContextJSON'    => true
            },
            'rootProductCodes' => new List<String>{ 'PD', 'Equipment' }
        };

        /* Build ratingInputs — PD root + one Equipment item per assetInfo */
        if (pdr.assets == null || pdr.assets.isEmpty()) {
            throw new QuoteApiException('No assets in request');
        }

        List<Object> ratingInputs = new List<Object>();

        List<String> validationErrors = new List<String>();
        Integer idx = 0;
        Integer assetIdx = -1;
        for (Asset a : pdr.assets) {
            assetIdx++;
            if (a.assetInfo == null) continue;
            Integer infoIdx = -1;
            for (AssetInfo ai : a.assetInfo) {
                infoIdx++;
                idx++;

                if (String.isBlank(ai.assetCost)) {
                    validationErrors.add('assets[' + assetIdx + '].assetInfo[' + infoIdx + '].assetCost is required');
                }

                Map<String, Object> equipmentAttributes = new Map<String, Object>{
                    'Description1'   => a.assetPrimaryKey,
                    'Insured_Value1' => ai.assetCost
                };

                if (!String.isBlank(ai.assetSerialNumber)) {
                    equipmentAttributes.put('Serial_Number1', ai.assetSerialNumber);
                }
                if (!String.isBlank(pdr.customerInsuranceState)) {
                    equipmentAttributes.put('State_Location1', pdr.customerInsuranceState);
                }
                String deductVal = !String.isBlank(ai.deductibleAmount) ? ai.deductibleAmount : pdr.deductibleAmount;
                if (!String.isBlank(deductVal)) {
                    String deductibleCode = mapDeductibleToCode(deductVal);
                    if (String.isBlank(deductibleCode)) {
                        validationErrors.add('Unsupported deductibleAmount value: ' + deductVal
                            + '. Supported values: 500, 1000, 2500, 5000, 10000');
                    } else {
                        equipmentAttributes.put('Deductible1', deductibleCode);
                    }
                }
                if (!String.isBlank(ai.model)) {
                    equipmentAttributes.put('Model1', ai.model);
                }
                if (!String.isBlank(ai.manufacturer)) {
                    equipmentAttributes.put('Manufacturer1', ai.manufacturer);
                }
                if (!String.isBlank(ai.year)) {
                    equipmentAttributes.put('Year1', ai.year);
                }

                ratingInputs.add(new Map<String, Object>{
                    'productCode'  => 'Equipment',
                    'instanceKeys' => new List<String>{ 'Equipment' + idx },
                    'attributes'   => equipmentAttributes
                });
            }
        }

        if (!validationErrors.isEmpty()) {
            throw new QuoteApiException('Invalid request for Equipment attributes: ' + String.join(validationErrors, ' | '));
        }

        if (idx == 0) {
            throw new QuoteApiException('No assetInfo entries found in request');
        }

        body.put('ratingInputs', ratingInputs);

        r.setBody(JSON.serialize(body));

        HttpResponse res = new Http().send(r);

        if (res.getStatusCode() < 200 || res.getStatusCode() >= 300) {
            String apiFailure = 'Product Rating API failed: ' + res.getStatus() + ' - ' + res.getBody();
            try {
                Map<String, Object> errOut = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
                String extracted = extractApiFailure(errOut);
                if (!String.isBlank(extracted)) {
                    apiFailure = 'Product Rating API failed: ' + extracted;
                }
            } catch (Exception ignoreEx) {
            }
            throw new QuoteApiException(apiFailure);
        }

        Map<String, Object> out = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
        if (out == null) {
            throw new QuoteApiException('Product Rating returned empty response');
        }

        String apiError = extractFirstApiError(out);
        if (!String.isBlank(apiError)) {
            throw new QuoteApiException('Product Rating API error: ' + apiError);
        }

        return extractRatingDataFromResponse(out);
    }

    /* ===================== EXTRACT RATING DATA FROM API RESPONSE ===================== */

    private static Map<String, Map<String, String>> extractRatingDataFromResponse(Map<String, Object> apiResponse) {
        Map<String, Map<String, String>> result = new Map<String, Map<String, String>>();
        if (apiResponse == null) return result;

        /* Strategy 1: contextJSON → salesTransactionItems (+ childNodes) */
        Object ctxObj = apiResponse.get('contextJSON');
        if (ctxObj != null) {
            Map<String, Object> contextJSON = (Map<String, Object>) ctxObj;
            List<Object> salesTransactions = null;
            if (contextJSON.containsKey('salesTransactions')) {
                salesTransactions = (List<Object>) contextJSON.get('salesTransactions');
            } else if (contextJSON.containsKey('SalesTransaction')) {
                salesTransactions = (List<Object>) contextJSON.get('SalesTransaction');
            }
            if (salesTransactions != null) {
                for (Object stObj : salesTransactions) {
                    if (stObj == null) continue;
                    Map<String, Object> st = (Map<String, Object>) stObj;
                    List<Object> items = resolveItemsList(st);
                    if (items != null) {
                        extractFromItemList(items, result);
                    }
                }
            }
        }

        /* Strategy 2: ratingResult → childNodes (recursive) */
        if (result.isEmpty() && apiResponse.containsKey('ratingResult')) {
            Object rrObj = apiResponse.get('ratingResult');
            if (rrObj != null) {
                Map<String, Object> ratingResult = (Map<String, Object>) rrObj;
                if (ratingResult.containsKey('childNodes')) {
                    List<Object> children = (List<Object>) ratingResult.get('childNodes');
                    if (children != null) {
                        extractFromRatingResultNodes(children, result);
                    }
                }
            }
        }

        /* Strategy 3: pricingResult — flat map keyed by instance key */
        if (result.isEmpty() && apiResponse.containsKey('pricingResult')) {
            Object prObj = apiResponse.get('pricingResult');
            if (prObj != null) {
                Map<String, Object> pricingResult = (Map<String, Object>) prObj;
                for (String prKey : pricingResult.keySet()) {
                    Object val = pricingResult.get(prKey);
                    if (val == null) continue;
                    Map<String, Object> entry = (Map<String, Object>) val;
                    String baseRate = entry.containsKey('BaseRateFactor__c') && entry.get('BaseRateFactor__c') != null
                        ? String.valueOf(entry.get('BaseRateFactor__c')) : null;
                    if (!String.isBlank(baseRate)) {
                        result.put(prKey, new Map<String, String>{ 'baseRateFactor' => baseRate });
                    }
                    /* Recurse into childNodes */
                    if (entry.containsKey('childNodes')) {
                        List<Object> children = (List<Object>) entry.get('childNodes');
                        if (children != null && !children.isEmpty()) {
                            extractFromRatingResultNodes(children, result);
                        }
                    }
                }
            }
        }

        return result;
    }

    private static List<Object> resolveItemsList(Map<String, Object> node) {
        if (node.containsKey('salesTransactionItems')) {
            return (List<Object>) node.get('salesTransactionItems');
        }
        if (node.containsKey('SalesTransactionItem')) {
            return (List<Object>) node.get('SalesTransactionItem');
        }
        if (node.containsKey('fields')) {
            Map<String, Object> f = (Map<String, Object>) node.get('fields');
            if (f.containsKey('salesTransactionItems')) {
                return (List<Object>) f.get('salesTransactionItems');
            }
            if (f.containsKey('SalesTransactionItem')) {
                return (List<Object>) f.get('SalesTransactionItem');
            }
        }
        return null;
    }

    private static void extractFromItemList(List<Object> items, Map<String, Map<String, String>> result) {
        for (Object itemObj : items) {
            if (itemObj == null) continue;
            Map<String, Object> item = (Map<String, Object>) itemObj;

            Map<String, Object> fields = item.containsKey('fields')
                ? (Map<String, Object>) item.get('fields') : item;

            /* Extract BaseRateFactor__c and TotalPremiumAmount__c from any item that has them */
            String baseRate = fields.containsKey('BaseRateFactor__c') && fields.get('BaseRateFactor__c') != null
                ? String.valueOf(fields.get('BaseRateFactor__c')) : null;
            String premium = fields.containsKey('TotalPremiumAmount__c') && fields.get('TotalPremiumAmount__c') != null
                ? String.valueOf(fields.get('TotalPremiumAmount__c')) : null;

            if (!String.isBlank(baseRate) || !String.isBlank(premium)) {
                String serialNum = fields.containsKey('DYN__Serial_Number')
                    ? String.valueOf(fields.get('DYN__Serial_Number')) : null;
                String key = !String.isBlank(serialNum) ? serialNum
                    : (fields.containsKey('InstanceKey') ? String.valueOf(fields.get('InstanceKey')) : null);
                if (!String.isBlank(key)) {
                    Map<String, String> rateData = new Map<String, String>();
                    rateData.put('baseRateFactor', baseRate);
                    rateData.put('premiumAmount', premium);
                    result.put(key, rateData);
                }
            }

            /* Recurse into childNodes */
            List<Object> childNodes = null;
            if (item.containsKey('childNodes')) {
                childNodes = (List<Object>) item.get('childNodes');
            } else if (fields != item && fields.containsKey('childNodes')) {
                childNodes = (List<Object>) fields.get('childNodes');
            }
            if (childNodes != null && !childNodes.isEmpty()) {
                extractFromItemList(childNodes, result);
            }
        }
    }

    private static void extractFromRatingResultNodes(List<Object> nodes, Map<String, Map<String, String>> result) {
        for (Object nodeObj : nodes) {
            if (nodeObj == null) continue;
            Map<String, Object> node = (Map<String, Object>) nodeObj;

            Map<String, Object> details = node.containsKey('details')
                ? (Map<String, Object>) node.get('details') : null;
            if (details != null) {
                String productCode = details.containsKey('ProductCode')
                    ? String.valueOf(details.get('ProductCode')) : null;
                String instanceKey = details.containsKey('InstanceKey')
                    ? String.valueOf(details.get('InstanceKey')) : null;
                String baseRate = details.containsKey('BaseRateFactor__c') && details.get('BaseRateFactor__c') != null
                    ? String.valueOf(details.get('BaseRateFactor__c')) : null;

                if (!String.isBlank(instanceKey) && !String.isBlank(baseRate)) {
                    result.put(instanceKey, new Map<String, String>{ 'baseRateFactor' => baseRate });
                }
            }

            /* Recurse */
            if (node.containsKey('childNodes')) {
                List<Object> children = (List<Object>) node.get('childNodes');
                if (children != null && !children.isEmpty()) {
                    extractFromRatingResultNodes(children, result);
                }
            }
        }
    }

    /* ===================== MAP RESPONSE ===================== */

    private static void mapRatingDataToResponse(
        Map<String, Map<String, String>> ratingData,
        CapitalStreamRequest input,
        QuoteResponseWrapper resp,
        TimingMetrics timing
    ) {
        if (input == null || input.pdInsuranceRequest == null || input.pdInsuranceRequest.assets == null) {
            return;
        }

        Map<String, String> defaultRateData = null;
        if (ratingData != null && !ratingData.isEmpty()) {
            defaultRateData = ratingData.values()[0];
        }

        Long mappingLoopStartMs = timing == null ? 0 : Datetime.now().getTime();
        for (Asset a : input.pdInsuranceRequest.assets) {
            AssetNode ra = new AssetNode();
            ra.assetPrimaryKey = a.assetPrimaryKey;
            ra.assetInfo = new List<AssetInfoNode>();

            if (a.assetInfo == null) continue;

            for (AssetInfo ai : a.assetInfo) {
                AssetInfoNode ri = new AssetInfoNode();
                ri.assetSerialNumber = ai.assetSerialNumber;

                Map<String, String> itemRate = null;
                if (ratingData != null && !String.isBlank(ai.assetSerialNumber)) {
                    itemRate = ratingData.get(ai.assetSerialNumber);
                }
                if (itemRate == null) {
                    itemRate = defaultRateData;
                }
                if (itemRate != null) {
                    ri.baseRateFactor = itemRate.get('baseRateFactor');
                    ri.premiumAmount = itemRate.get('premiumAmount');
                }

                ra.assetInfo.add(ri);
            }
            resp.pdInsuranceResponse.assets.add(ra);
        }

        if (timing != null) {
            timing.mappingLoopMs = Datetime.now().getTime() - mappingLoopStartMs;
        }
    }

    /* ===================== CACHE ===================== */

    private static String buildCacheKey(PDInsuranceRequest pdr, AssetInfo ai) {
        /* Key = MD5(state|productFamily|deductible|optionCreationDate)
           Produces 32-char alphanumeric key (within 50-char Platform Cache limit) */
        String state = safe(pdr.customerInsuranceState);
        String family = ai != null ? safe(ai.productFamily) : '';
        String deduct = ai != null && !String.isBlank(ai.deductibleAmount)
            ? safe(ai.deductibleAmount) : safe(pdr.deductibleAmount);
        String dt = safe(pdr.optionCreationDate);
        String raw = state + '|' + family + '|' + deduct + '|' + dt;
        String hash = EncodingUtil.convertToHex(
            Crypto.generateDigest('MD5', Blob.valueOf(raw)));
        return hash;
    }

    private static String safe(String val) {
        return String.isBlank(val) ? '' : val.trim().toLowerCase();
    }

    private static String buildCacheValue(Map<String, String> rateData) {
        /* Store as "baseRate|premium" — no sensitive data */
        String br = rateData != null ? rateData.get('baseRateFactor') : null;
        String pm = rateData != null ? rateData.get('premiumAmount') : null;
        return (br == null ? '' : br) + '|' + (pm == null ? '' : pm);
    }

    private static Map<String, String> parseCachedValue(String cachedVal) {
        Map<String, String> rateData = new Map<String, String>();
        if (String.isBlank(cachedVal)) return rateData;
        List<String> parts = cachedVal.split('\\|', -1);
        if (parts.size() > 0 && !String.isBlank(parts[0])) {
            rateData.put('baseRateFactor', parts[0]);
        }
        if (parts.size() > 1 && !String.isBlank(parts[1])) {
            rateData.put('premiumAmount', parts[1]);
        }
        return rateData;
    }

    private static void storeBatchInCache(Cache.OrgPartition orgPart, CapitalStreamRequest input, Map<String, Map<String, String>> apiResult, TimingMetrics timing) {
        if (input == null || input.pdInsuranceRequest == null) return;
        if (apiResult == null || apiResult.isEmpty()) return;

        PDInsuranceRequest pdr = input.pdInsuranceRequest;
        if (pdr.assets == null) return;

        /* Store each unique cache key with its matching API result */
        Set<String> storedKeys = new Set<String>();
        for (Asset a : pdr.assets) {
            if (a.assetInfo == null) continue;
            for (AssetInfo ai : a.assetInfo) {
                String ck = buildCacheKey(pdr, ai);
                if (String.isBlank(ck) || storedKeys.contains(ck)) continue;
                storedKeys.add(ck);

                /* Match by serial number; fall back to first result */
                Map<String, String> rateData = null;
                if (!String.isBlank(ai.assetSerialNumber)) {
                    rateData = apiResult.get(ai.assetSerialNumber);
                }
                if (rateData == null) {
                    rateData = apiResult.values()[0];
                }

                String cacheVal = buildCacheValue(rateData);
                try {
                    orgPart.put(ck, cacheVal, CACHE_TTL_SECONDS);
                } catch (Exception cacheEx) {
                    if (timing != null && timing.cacheError == null) {
                        timing.cacheError = 'put(' + ck + '): ' + cacheEx.getMessage();
                    }
                }
            }
        }
    }

    /* ===================== HELPERS ===================== */

    private static String toIso8601(Date d) {
        return Datetime.newInstance(d.year(), d.month(), d.day(), 0, 0, 0)
            .formatGmt('yyyy-MM-dd\'T\'HH:mm:ss.SSS\'Z\'');
    }

    private static String mapDeductibleToCode(String deductibleAmount) {
        if (String.isBlank(deductibleAmount)) return null;

        String normalized = deductibleAmount.replace(',', '').trim();
        Decimal value;
        try {
            value = Decimal.valueOf(normalized);
        } catch (Exception ex) {
            return null;
        }

        if (value == 500) return '1';
        if (value == 1000) return '2';
        if (value == 2500) return '3';
        if (value == 5000) return '4';
        if (value == 10000) return '5';
        return null;
    }

    private static String extractFirstApiError(Map<String, Object> apiResponse) {
        String combined = extractApiFailure(apiResponse);
        return String.isBlank(combined) ? null : combined;
    }

    private static String extractApiFailure(Map<String, Object> apiResponse) {
        if (apiResponse == null) return null;

        List<String> parts = new List<String>();

        if (apiResponse.containsKey('errors')) {
            List<Object> errs = (List<Object>) apiResponse.get('errors');
            if (errs != null) {
                for (Object errObj : errs) {
                    Map<String, Object> err = (Map<String, Object>) errObj;
                    if (err == null) continue;
                    String code = err.containsKey('code') ? String.valueOf(err.get('code')) : null;
                    String msg  = err.containsKey('message') ? String.valueOf(err.get('message')) : null;
                    if (!String.isBlank(code) && !String.isBlank(msg)) {
                        parts.add(code + ': ' + msg);
                    } else if (!String.isBlank(msg)) {
                        parts.add(msg);
                    } else if (!String.isBlank(code)) {
                        parts.add(code);
                    }
                }
            }
        }

        if (apiResponse.containsKey('configMessages')) {
            List<Object> cfgMsgs = (List<Object>) apiResponse.get('configMessages');
            if (cfgMsgs != null) {
                for (Object cfgObj : cfgMsgs) {
                    if (cfgObj == null) continue;
                    parts.add('configMessage: ' + String.valueOf(cfgObj));
                }
            }
        }

        if (parts.isEmpty()) return null;
        return String.join(parts, ' | ');
    }

    private static String buildTimingStatusMessage(String base, TimingMetrics timing) {
        String prefix = String.isBlank(base) ? 'Status' : base;
        if (timing == null) return prefix;

        List<String> parts = new List<String>{
            'ratingMs=' + String.valueOf(timing.ratingCalloutMs),
            'mapLoopMs=' + String.valueOf(timing.mappingLoopMs),
            'cacheHits=' + String.valueOf(timing.cacheHits),
            'cacheMisses=' + String.valueOf(timing.cacheMisses),
            'totalMs=' + String.valueOf(timing.totalMs)
        };
        if (!String.isBlank(timing.cacheError)) {
            parts.add('cacheErr=' + timing.cacheError);
        }
        if (!String.isBlank(timing.firstCacheKey)) {
            parts.add('key1=' + timing.firstCacheKey);
        }
        return prefix + ' | timing: ' + String.join(parts, ', ');
    }

}