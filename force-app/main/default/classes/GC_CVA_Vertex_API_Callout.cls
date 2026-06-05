//35550 Release Start 
public with sharing class GC_CVA_Vertex_API_Callout implements Database.AllowsCallouts{
    private static Map<String, GC_CVA_Utilities.CustomSetting> customSettings = new Map<String, GC_CVA_Utilities.CustomSetting>{
        'TRX_TYPE' => new GC_CVA_Utilities.CustomSetting('Setting', 'vt_TrxType', null),
        'SELLER_CO' => new GC_CVA_Utilities.CustomSetting('Setting', 'vt_SellerCo', null),
        'SELLER_DIV' => new GC_CVA_Utilities.CustomSetting('Setting', 'vt_SellerDiv', null),
        'MAIN_DIV' => new GC_CVA_Utilities.CustomSetting('Setting', 'vt_SellerMainDivision', null),
        'POSTAL' => new GC_CVA_Utilities.CustomSetting('Setting', 'vt_SellerPostal', null),
        'COUNTRY' => new GC_CVA_Utilities.CustomSetting('Setting', 'vt_SellerCountry', null),
        'PRODUCT_CLASS' => new GC_CVA_Utilities.CustomSetting('Setting', 'vt_ProductClass', null),
        'OPERATING_UNIT' => new GC_CVA_Utilities.CustomSetting('Setting', 'vt_OperatingUnit', null),
        'URL' => new GC_CVA_Utilities.CustomSetting('Setting', 'vt_URL', null),
        'STATE_JURISDICTION' => new GC_CVA_Utilities.CustomSetting('Setting', 'vt_state_jurisdiction', null),
        'CITY_JURISDICTION' => new GC_CVA_Utilities.CustomSetting('Setting', 'vt_city_jurisdiction', null),
        'COUNTY_JURISDICTION' => new GC_CVA_Utilities.CustomSetting('Setting', 'vt_county_jurisdiction', null),
        'DISTRICT_JURISDICTION' => new GC_CVA_Utilities.CustomSetting('Setting', 'vt_district_jurisdiction', null),
        'vertexCalloutEndpoint' => new GC_CVA_Utilities.CustomSetting('Setting', 'Vertex_Callout_Endpoint', null),
        'vertexTimeout' => new GC_CVA_Utilities.CustomSetting('Setting', 'vertex_timeout', null),
        'CVA_SUBMISSION_ERROR_CASETYPE' => new GC_CVA_Utilities.CustomSetting('Field', 'Case - Type - CVA Submission Errors', null),
        'VERTEX_CASESUBTYPE' => new GC_CVA_Utilities.CustomSetting('Field', 'Case - SubType - Vertex', null),
        'OPEN_STATUS' => new GC_CVA_Utilities.CustomSetting('Field', 'Case Status - Open', null)
    };
    private static Map<String, List<String>> cvaSettings = GC_CVA_Utilities.getSettings(customSettings);
    public static final String TRX_TYPE = getCvaSetting('TRX_TYPE');
    public static final String SELLER_CO = getCvaSetting('SELLER_CO');
    public static final String SELLER_DIV = getCvaSetting('SELLER_DIV');
    public static final String MAIN_DIV = getCvaSetting('MAIN_DIV');
    public static final String POSTAL = getCvaSetting('POSTAL');
    public static final String COUNTRY = getCvaSetting('COUNTRY');
    public static final String PRODUCT_CLASS = getCvaSetting('PRODUCT_CLASS');
    public static final String OPERATING_UNIT = getCvaSetting('OPERATING_UNIT');
    public static final String URL = getCvaSetting('URL');
    public static final String STATE_JURISDICTION = getCvaSetting('STATE_JURISDICTION');
    public static final String CITY_JURISDICTION = getCvaSetting('CITY_JURISDICTION');
    public static final String COUNTY_JURISDICTION = getCvaSetting('COUNTY_JURISDICTION');
    public static final String DISTRICT_JURISDICTION = getCvaSetting('DISTRICT_JURISDICTION');
    public static final String vertexCalloutEndpoint = getCvaSetting('vertexCalloutEndpoint');
    public static final String vertexTimeoutString = getCvaSetting('vertexTimeout');
    public static final String CVA_SUBMISSION_ERROR_CASETYPE = getCvaSetting('CVA_SUBMISSION_ERROR_CASETYPE');
    public static final String VERTEX_CASESUBTYPE = getCvaSetting('VERTEX_CASESUBTYPE');
    public static final String OPEN_STATUS = getCvaSetting('OPEN_STATUS');
    private static boolean renewalCalloutSuccess;
    //US 35550
 
    @AuraEnabled
    public static Id vertexCallout(Id OppId, Id offerId){
        //map<Id,taxOffer> result = new map<Id,taxOffer>();
        GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(System.AccessLevel.USER_MODE); 
        Opportunity opptoupdate;
        list <CVA_Quote_Offer__c> resultList = new list<CVA_Quote_Offer__c>();
        system.debug('opp id = ' + String.escapeSingleQuotes(OppId));
        Asset_Location__c mostRecentRelatedAssetLocation = new Asset_Location__c();
        Opportunity opp = new Opportunity();
        try {
            opp = [
                SELECT id, Offer_Case_Opened__c, Dealer__c, AccountId, CVA_Reference_Number_Auto__c, Customer_Tax_Rate__c, 
                    CVA_Install_At_City__c,CVA_Install_At_Country__c, CVA_Install_At_State_Province__c, CVA_Install_At_Zip_Postal_Code__c, 
                    Renewal__c, Renewal_Batch_Status__c, Renewal_Integration_Error__c, Contract_Number__c, CVA_Contract_Type__c
                FROM Opportunity WHERE Id = :String.escapeSingleQuotes(OppId) WITH USER_MODE
            ];
        } catch (Exception e) {
            // Opportunity is inaccessible
            System.debug(e.getMessage());
            return String.escapeSingleQuotes(OppId);
        }
        
        //vertex and address check
        if (opp.CVA_Install_At_City__c == null || opp.CVA_Install_At_Country__c == null || opp.CVA_Install_At_State_Province__c == null || opp.CVA_Install_At_Zip_Postal_Code__c == null)
        {
            //whe no address data in the oppty check if it is a auto renewal batch take address data from latest asset if not from batch create case
            if (opp.Renewal__c && opp.Renewal_Batch_Status__c != null) {
                Asset__c mostRecentRelatedAsset = [
                    SELECT Id, Asset_Country__c, (
                        SELECT Asset_Location__c.Id, Asset_Location__c.Install_At_City__c, Asset_Location__c.Install_At_Country__c, 
                            Asset_Location__c.Install_At_State_Province__c, Asset_Location__c.Install_At_Zip_Postal_Code__c 
                        FROM Asset_Locations__r 
                        ORDER BY CreatedDate DESC LIMIT 1) 
                    FROM Asset__c WHERE Contract_Number__c = :opp.Contract_Number__c WITH USER_MODE ORDER BY CreatedDate DESC LIMIT 1];
                if (mostRecentRelatedAsset != null && mostRecentRelatedAsset.Asset_Locations__r != null) {
                    for (Asset_Location__c al : mostRecentRelatedAsset.Asset_Locations__r) {
                        mostRecentRelatedAssetLocation.Id = al.Id;
                        mostRecentRelatedAssetLocation.Install_At_City__c = al.Install_At_City__c;
                        mostRecentRelatedAssetLocation.Install_At_Country__c = al.Install_At_Country__c;
                        mostRecentRelatedAssetLocation.Install_At_State_Province__c = al.Install_At_State_Province__c;
                        mostRecentRelatedAssetLocation.Install_At_Zip_Postal_Code__c = al.Install_At_Zip_Postal_Code__c;
                    }
                    opp.Offer_Case_Opened__c = false;
                //if no asset address data found handle renewal batch error
                } else {
                    handleRenewalErrorForVertexCall(opp, null, 'missing vertex address data');
                }
            } else {
                opp.Offer_Case_Opened__c = true;
            }
        } else {
            opp.Offer_Case_Opened__c = false;
        }

        if (!opp.Offer_Case_Opened__c && opp.Customer_Tax_Rate__c != -1){
            try {
                list<CVA_Quote_Offer__c> offerListFull = [
                    SELECT id, Quote__r.Account.Account_Ship_To_City__c, Quote__r.Account.Account_Ship_To_State_Province__c, Quote__r.Account.Account_Ship_To_County__c, CVA_Customer_Cost__c,
                        Quote__r.Account.Account_Ship_To_Zip_Postal_Code__c, Quote__r.Account.Account_Ship_To_Country__c, CVA_Value__c, Quote__r.Opportunity.CVA_Reference_Number_Auto__c,
                        Quote__r.Account.Name, CVA_County_Tax__c, CVA_City_Tax__c, CVA_State_Tax__c, CVA_District_Tax__c, Quote__r.OpportunityId, CVA_Discounts_Applied__c,CVA_Customer_Sales_Tax__c,
                        CVA_Filter_Discount_Amount__c, CVA_Discounts_Entered__c
                    FROM CVA_Quote_Offer__c WHERE Quote__r.OpportunityId = :opp.Id WITH USER_MODE
                ];
                List<CVA_Quote_Offer__c> offerList = new List<CVA_Quote_Offer__c>();
                Map<id, CVA_Quote_Offer__c> offerMap = new Map<id, CVA_Quote_Offer__c>();
                for (CVA_Quote_Offer__c o: offerListFull){
                    if(offerId==null || o.Id==offerId){
                        offerMap.put(o.Id, o);
                        offerList.add(o);
                    }
                }
                if (offerList.size() > 0){
                    makeVertexCall(opp, offerList, offerMap, mostRecentRelatedAssetLocation);
                }                  
            } catch (Exception e) {
                if (opp.Renewal__c && opp.Renewal_Batch_Status__c != null) {
                    handleRenewalErrorForVertexCall(opp, null, null);
                    return opp.Id;
                } else {
                    createCaseForFailedVertexCall(opp, 'Quote ' + opp.CVA_Reference_Number_Auto__c, 'line number: ' + String.valueof(e.getLineNumber()) + ' ' + e.getMessage() + ' ' + e.getStackTraceString());
                    opp.Offer_Case_Opened__c = true;
                    //update opp;
                    try{
                        opptoupdate = new Opportunity(Id=opp.Id, Offer_Case_Opened__c = opp.Offer_Case_Opened__c );
                        ssv.doUpdate(opptoupdate );
                    } catch(Exception e1) {
                        System.debug(e1.getMessage());
                    }
                    return opp.Id;
                }
            }
        }
        try{
            opptoupdate = new Opportunity(Id=opp.Id, Offer_Case_Opened__c = opp.Offer_Case_Opened__c );
            ssv.doUpdate(opptoupdate);
         }catch (Exception e2){
            System.debug(e2.getMessage());
        }
        //update opp;
        return opp.Id;
    }

    private static void makeVertexCall(Opportunity opp, List<CVA_Quote_Offer__c> offerList, Map<Id, CVA_Quote_Offer__c> offerMap, Asset_Location__c mostRecentRelatedAssetLocation){
        GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(System.AccessLevel.USER_MODE); 
        Opportunity opptoupdate;
        list <CVA_Quote_Offer__c> resultList = new list<CVA_Quote_Offer__c>();
        GC_CVA_Vertex_Wrapper.vertexRequest requestBody = GC_CVA_Vertex_API_Callout.buildVertexRequest(offerList, opp, mostRecentRelatedAssetLocation);
        GC_CVA_Vertex_Wrapper.vertexResponse CalloutResult = new GC_CVA_Vertex_Wrapper.vertexResponse();
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setMethod('GET');
        //request.setHeader('Content-Type', 'application/json');
        request.setBody(JSON.serialize(requestBody));
        request.setEndpoint(vertexCalloutEndpoint);
        Integer vertexTimeout = (vertexTimeoutString!=null) ? Integer.valueOf(vertexTimeoutString) : 30000;
        request.setTimeout(vertexTimeout);
        system.debug('request = ' + request.getbody());

        HttpResponse vertexResponse = http.send(request);
        system.debug('got response? ' + vertexResponse.getbody());
        
        string jsonStr = vertexResponse.getbody();  

        integer StatusCode = vertexResponse.getStatusCode();
        system.debug('jsonStr ===>'+jsonStr);
        if (StatusCode != 200){
            if (opp.Renewal__c && opp.Renewal_Batch_Status__c != null) {
                handleRenewalErrorForVertexCall(opp, null, null);
            } else {
                CalloutResult.isError = true;
                CalloutResult.calloutStatus = vertexResponse.getStatus();
                opp.Offer_Case_Opened__c = true;
            }                      
        }else{
            if (string.isnotblank(vertexResponse.getbody())){
                CalloutResult = (GC_CVA_Vertex_Wrapper.vertexResponse)JSON.deserialize(jsonStr,GC_CVA_Vertex_Wrapper.vertexResponse.class);
                CalloutResult.isError = false;
                CalloutResult.calloutStatus = vertexResponse.getStatus();
            }
            if (CalloutResult.status != null && CalloutResult.status.severity == 'Error' || CalloutResult.isError == true || CalloutResult.DatapowerError != null){
                string errormessage = 'callout error';
                if (CalloutResult.status != null){
                    errormessage = CalloutResult.status.messageText;
                }
                if (CalloutResult.DatapowerError != null){
                    errormessage = 'DatapowerError: ' + CalloutResult.DatapowerError;
                }
                if (opp.Renewal__c && opp.Renewal_Batch_Status__c != null) {
                    handleRenewalErrorForVertexCall(opp, null, errormessage);
                } else {
                    opp.Offer_Case_Opened__c = true;
                    try{
                    opptoupdate = new Opportunity(Id=opp.Id, Offer_Case_Opened__c = opp.Offer_Case_Opened__c );
                    ssv.doUpdate(opptoupdate );
                    }catch(Exception e){}
                    // update opp;
                    createCaseForFailedVertexCall(opp, 'Quote ' + opp.CVA_Reference_Number_Auto__c, errormessage);
                }
            }
            else if (CalloutResult.isError == false){
                for (GC_CVA_Vertex_Wrapper.quotationResponseVO r:CalloutResult.QuotationResponses) {
                    if (r.severity != 'Error') {
                        if(offerMap.get(r.transactionId) != null) {
                            CVA_Quote_Offer__c o = new CVA_Quote_Offer__c();
                            CVA_Quote_Offer__c tempOffer = offerMap.get(r.transactionId);
                            o.Id = r.transactionId;
                            tempOffer.CVA_Filter_Discount_Amount__c = tempOffer.CVA_Filter_Discount_Amount__c != null ? tempOffer.CVA_Filter_Discount_Amount__c : 0.00;
                            tempOffer.CVA_Discounts_Applied__c = tempOffer.CVA_Discounts_Applied__c != null ? tempOffer.CVA_Discounts_Applied__c : 0.00;
                            tempOffer.CVA_Customer_Sales_Tax__c = tempOffer.CVA_Customer_Sales_Tax__c != null ? tempOffer.CVA_Customer_Sales_Tax__c : 0.00;
                            tempOffer.CVA_Value__c = tempOffer.CVA_Value__c != null ? tempOffer.CVA_Value__c : 0.00;
                            if (opp.Renewal__c && opp.Renewal_Batch_Status__c != null || tempOffer.CVA_Customer_Cost__c > 0){
                                o.CVA_Customer_Sales_Tax__c = r.TotalTax != null ? r.TotalTax : 0.00;
                                // o.CVA_Customer_Cost__c = tempOffer.CVA_Value__c + o.CVA_Customer_Sales_Tax__c - tempOffer.CVA_Filter_Discount_Amount__c - tempOffer.CVA_Discounts_Applied__c;
                                o.CVA_Customer_Cost__c = tempOffer.CVA_Value__c + o.CVA_Customer_Sales_Tax__c - tempOffer.CVA_Discounts_Applied__c; // CVA_Discounts_Applied__c includes CVA_Filter_Discount_Amount__c
                                o.CVA_Discounts_Entered__c = tempOffer.CVA_Discounts_Entered__c !=null ? tempOffer.CVA_Discounts_Entered__c : 0.00;
                                o.CVA_Discounts_Applied__c = tempOffer.CVA_Discounts_Applied__c;
                            }                        
                            o.CVA_State_Tax__c = 0;
                            o.CVA_City_Tax__c = 0;
                            o.CVA_County_Tax__c = 0;
                            o.CVA_District_Tax__c = 0;
                            system.debug ('county jurisdiction = ' + COUNTY_JURISDICTION);
                            for (GC_CVA_Vertex_Wrapper.responselineItemVO l: r.LineItem){
                                for (GC_CVA_Vertex_Wrapper.taxesVO t: l.Taxes){
                                    system.debug ('jurisdiction level = ' + t.jurisdictionLevel);
                                    if (t.jurisdictionLevel != null){
                                        if(STATE_JURISDICTION.contains(t.jurisdictionLevel)){
                                            o.CVA_State_Tax__c += t.calculatedTax;
                                        }else if (COUNTY_JURISDICTION.contains(t.jurisdictionLevel)){
                                            o.CVA_County_Tax__c += t.calculatedTax;
                                        }else if (CITY_JURISDICTION.contains(t.jurisdictionLevel)){
                                            o.CVA_City_Tax__c += t.calculatedTax;
                                        }else if (DISTRICT_JURISDICTION.contains(t.jurisdictionLevel)){
                                            o.CVA_District_Tax__c += t.calculatedTax;
                                        }
                                    }
                                }                       
                            }
                            opp.Offer_Case_Opened__c = false;
                            resultList.add(o);
                        }
                        //if opportunity is renewal and callout is successfull mark as success to call next queuable job
                        renewalCalloutSuccess = true;
                    } else {
                        if (opp.Renewal__c && opp.Renewal_Batch_Status__c != null) {
                            handleRenewalErrorForVertexCall(opp, null, r.messageText);
                            break;
                        } else {
                            opp.Offer_Case_Opened__c = true;
                            createCaseForFailedVertexCall(opp, 'Quote ' + opp.CVA_Reference_Number_Auto__c, r.messageText);
                            break;
                        }
                    }
                }
                try{
                    //System.debug('#######'+opp);
                    if (opp.Renewal__c && opp.Renewal_Batch_Status__c != null && !resultList.isEmpty()) {
                        opptoupdate = new Opportunity(
                                Id = opp.Id, 
                                Offer_Case_Opened__c = opp.Offer_Case_Opened__c, 
                                Renewal_Batch_Status__c = (opp.CVA_Contract_Type__c != 'Auto Quote' && opp.CVA_Contract_Type__c != 'Auto Quote-Used' && opp.CVA_Contract_Type__c != 'Auto Quote-New') ? 'Batch Complete' : 'Docs Failed', 
                                Renewal_Integration_Error__c = ''
                            );
                    } else {
                        opptoupdate = new Opportunity(Id = opp.Id, Offer_Case_Opened__c = opp.Offer_Case_Opened__c );
                    }
                    ssv.doUpdate(opptoupdate);
                    // GC_CVA_Utilities.SecureSave sysSave = new GC_CVA_Utilities.SecureSave(System.AccessLevel.SYSTEM_MODE); 
                    // sysSave.doUpdate(resultList);
                    ssv.doUpdate(resultList);
                } catch(Exception e) {
                    System.debug(e+'Update Err::'+e.getMessage());
                    throw new AuraHandledException(e.getMessage());
                }
            }
        }
    }

    private static GC_CVA_Vertex_Wrapper.vertexRequest buildVertexRequest(list<CVA_Quote_Offer__c> offers, Opportunity opp, Asset_Location__c mostRecentAssetLocation){
        GC_CVA_Vertex_Wrapper.flexFieldVO flexCode1 = new GC_CVA_Vertex_Wrapper.flexFieldVO();
        list<Vertex_Flex_Field__mdt> flexFieldList = [SELECT type__c, id__c, value__c FROM Vertex_Flex_Field__mdt WITH USER_MODE];
        GC_CVA_Vertex_Wrapper.vertexRequest result = new GC_CVA_Vertex_Wrapper.vertexRequest();
        result.QuotationRequests = new list<GC_CVA_Vertex_Wrapper.QuotationRequestVO>();
        result.transactionId = offers[0].Quote__r.OpportunityId;
        result.OPERATING_UNIT = OPERATING_UNIT;
        result.URL = URL;
        for (CVA_Quote_Offer__c o: offers){
            GC_CVA_Vertex_Wrapper.QuotationRequestVO qr = new GC_CVA_Vertex_Wrapper.QuotationRequestVO();
            qr.documentDate = system.now();
            qr.transactionId = o.Id;
            qr.returnAssistedParametersIndicator = true;
            qr.transactionType = TRX_TYPE;
            qr.seller = new GC_CVA_Vertex_Wrapper.sellerVO();
            qr.seller.Company = SELLER_CO;
            qr.seller.Division = SELLER_DIV;
            qr.LineItem = new GC_CVA_Vertex_Wrapper.LineItemVO();
            qr.LineItem.postingDate = system.now();
            qr.LineItem.Seller = new GC_CVA_Vertex_Wrapper.partyVO();
            qr.LineItem.Seller.PhysicalOrigin = new GC_CVA_Vertex_Wrapper.addressVO();
            qr.LineItem.Seller.PhysicalOrigin.MainDivision = MAIN_DIV;
            qr.LineItem.Seller.PhysicalOrigin.PostalCode = POSTAL;
            qr.LineItem.Seller.PhysicalOrigin.Country = COUNTRY;
            qr.LineItem.Customer = new GC_CVA_Vertex_Wrapper.partyVO();
            qr.LineItem.Customer.Destination = new GC_CVA_Vertex_Wrapper.addressVO();
            //when no address data in the oppty, take it from latest asset 
            qr.LineItem.Customer.Destination.City = opp.CVA_Install_At_City__c == null ? mostRecentAssetLocation.Install_At_City__c : opp.CVA_Install_At_City__c;
            qr.LineItem.Customer.Destination.MainDivision = opp.CVA_Install_At_State_Province__c == null ? mostRecentAssetLocation.Install_At_State_Province__c : opp.CVA_Install_At_State_Province__c;
            //qr.LineItem.Customer.Destination.SubDivision = o.Quote__r.Account.Account_Ship_To_County__c;
            qr.LineItem.Customer.Destination.PostalCode = opp.CVA_Install_At_Zip_Postal_Code__c == null ? mostRecentAssetLocation.Install_At_Zip_Postal_Code__c : opp.CVA_Install_At_Zip_Postal_Code__c;
            qr.LineItem.Customer.Destination.Country = opp.CVA_Install_At_Country__c == null ? mostRecentAssetLocation.Install_At_Country__c : opp.CVA_Install_At_Country__c;
            qr.LineItem.Product = new GC_CVA_Vertex_Wrapper.productVO();
            qr.LineItem.Product.ProductClass = PRODUCT_CLASS;
            qr.LineItem.Cost = o.CVA_Value__c;
            qr.LineItem.ExtendedPrice = o.CVA_Value__c;
            qr.LineItem.FlexibleFields = new GC_CVA_Vertex_Wrapper.flexFieldsVO();
            qr.LineItem.FlexibleFields.FlexibleCodeField = new list<GC_CVA_Vertex_Wrapper.flexFieldVO>();
            for (Vertex_Flex_Field__mdt f: flexFieldList){
                if (f.type__c == 'Code'){
                    GC_CVA_Vertex_Wrapper.flexFieldVO vo = new GC_CVA_Vertex_Wrapper.flexFieldVO();
                    vo.fieldId = f.Id__c;
                    vo.value = f.value__c;
                    qr.LineItem.FlexibleFields.FlexibleCodeField.add(vo);
                }
                GC_CVA_Vertex_Wrapper.flexFieldVO customerVo = new GC_CVA_Vertex_Wrapper.flexFieldVO();
                customerVo.fieldId = '19';
                customerVo.value = o.Quote__r.Account.Name;
                qr.LineItem.FlexibleFields.FlexibleCodeField.add(customerVo);
                GC_CVA_Vertex_Wrapper.flexFieldVO cvaVo = new GC_CVA_Vertex_Wrapper.flexFieldVO();
                cvaVo.fieldId = '21';
                cvaVo.value = o.Quote__r.Opportunity.CVA_Reference_Number_Auto__c;
                qr.LineItem.FlexibleFields.FlexibleCodeField.add(cvaVo);
            }
            qr.LineItem.FlexibleFields.FlexibleNumericField = new list<GC_CVA_Vertex_Wrapper.flexFieldVO>();
            GC_CVA_Vertex_Wrapper.flexFieldVO termVO = new GC_CVA_Vertex_Wrapper.flexFieldVO();
            termVO.fieldId = '01';
            termVO.value = string.valueof('36');
            qr.LineItem.FlexibleFields.FlexibleNumericField.add(termVO);

            qr.LineItem.FlexibleFields.FlexibleDateField = new list<GC_CVA_Vertex_Wrapper.flexFieldVO>();
            GC_CVA_Vertex_Wrapper.flexFieldVO DateVo = new GC_CVA_Vertex_Wrapper.flexFieldVO();
            DateVo.fieldId = '01';
            DateVo.value = string.valueof(system.today());
            qr.LineItem.FlexibleFields.FlexibleDateField.add(DateVo);

            
            result.QuotationRequests.add(qr);
        }
        return result;
    }

    private static String getCvaSetting(String value){
        List<String> setList = cvaSettings.get(value);
        return (!setList.isEmpty()) ? setList[0] : '';
    }

    @TestVisible
    private static void createCaseForFailedVertexCall(Opportunity opp, String subject, string message) {
        GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(System.AccessLevel.USER_MODE); 
        User currentUser = [SELECT Id, FPD_Office__c, FPD_Division__c, Portal_Country__c, Country FROM User WHERE Id =: UserInfo.getUserId() WITH USER_MODE];
        String userCountry = (currentUser.Portal_Country__c!=null) ? currentUser.Portal_Country__c : currentUser.Country;
        if(Test.isRunningTest()){
            userCountry = GC_CVA_OFAC_CalloutTest.testCountry;
        } else {
            if(userCountry!=null){
                if(userCountry.length()==2){
                    userCountry = GC_Utility.getCountryName(userCountry);
                }
            }
        }
        Id recordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Origination').getRecordTypeId();
        Id queueId = [SELECT Id FROM Group WHERE DeveloperName = 'CFAS_CatCVA_Origination' AND Type = 'Queue' LIMIT 1].Id;
        Case objCase = new Case();
        objCase.OwnerId = queueId;
        objCase.RecordTypeId = recordTypeId;
        objCase.Type = CVA_SUBMISSION_ERROR_CASETYPE;
        objCase.Sub_Type__c = VERTEX_CASESUBTYPE;
        objCase.FPD_Office__c = currentUser.FPD_Office__c;
        objCase.FPD_Division__c = currentUser.FPD_Division__c;
        objCase.Origin = 'Portal';
        objCase.Status = OPEN_STATUS;
        objCase.Dealer_Name__c = opp.Dealer__c;
        objCase.Country__c = 'US';
        objCase.Subject = subject;
        objCase.Priority = 'Medium';
        objCase.Reason = 'New';
        objCase.AccountId = opp.AccountId;
        objCase.CurrencyIsoCode = 'USD';
        objCase.Opportunity__c = opp.Id;
        objCase.RMComments__c = message;
        try{
            ssv.doInsert(objCase);
        }catch(exception e){
            throw new AuraHandledException(e.getMessage());
        }
        
        System.debug('objCase Id '+objCase.Id);
    }
    
    public static boolean vertexCalloutResult(Id currOpptyId) {
        List<SObject> oppAccessCheck = AccessControllUtil.AccessCheck(currOpptyId);
        if(oppAccessCheck.size() > 0) {
            Id currentOpptyId = GC_CVA_Vertex_API_Callout.vertexCallout(oppAccessCheck[0].Id, null);
        } else {
            return false; //return failure since Opportunity cannot be accessed
        }
        boolean result = renewalCalloutSuccess;
        return result;
    }
    
    private static void handleRenewalErrorForVertexCall(Opportunity opp, String subject, string message) {
        renewalCalloutSuccess = false;
        Opportunity opptoupdate = new Opportunity(Id=opp.Id, Offer_Case_Opened__c = opp.Offer_Case_Opened__c );
        opptoupdate.Renewal_Batch_Status__c = 'Vertex Failed';
        opptoupdate.Renewal_Integration_Error__c = message != null ? message.abbreviate(254) : 'callout error';
        if(opptoupdate.Renewal_Batch_Status__c == 'Batch Complete'){
            opptoupdate.Renewal_Integration_Error__c = '';
        }
        GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(System.AccessLevel.USER_MODE);
        try{
            ssv.doUpdate(opptoupdate );
        }catch(Exception e){
            System.debug(e + 'Batch Status update failed at callout on opportunity ' + opp);
        }
    }
}