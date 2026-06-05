public with sharing class GC_CA_Web_SubmitCatCard_OCA implements Database.AllowsCallouts {

    // issue call
    // process response
    // return inner object
    public Online_Credit_Application__c ocaData {get; private set;}

    public static WebResponse submitCatCardOCA(GC_CA_Web_SC_OCA_ReqWrapper requestWrapper, String countryName) {
        // should we move all this to a reusable utility method in some GC_CA_Web_Utility.cls ?
        WebResponse response = new WebResponse();
        String locale = UserInfo.getLocale();

        // 1. Issue Call
        String namedCred = 'callout:GISDataPower_FPDMiddleware_TSYS_Generic';
        String addEnv = GP_Properties__c.getInstance('GC_CA_Web_SubmitCatCard_DPENV').long_value__c;
        String addUri = GP_Properties__c.getInstance('GC_CA_Web_SubmitCatCard_URL').long_value__c;
        String endpoint = namedCred + addEnv + addUri;
        HttpRequest req = new HttpRequest();
        req.setMethod('POST');
        req.setEndpoint(endpoint);
        req.setTimeout(120000); //max tim       
        req.setBody(createJsonRequestFromOCA(requestWrapper, countryName));

        Http http1 = new Http();
        HttpResponse res = new HttpResponse();

        try {
            res = http1.send(req);
            System.debug('++ call response ' + res.getBody());

            String jsonStr = res.getBody();
            //GC_CA_Web_SC_OCA_ResWrapper resSubApp = (GC_CA_Web_SC_OCA_ResWrapper)JSON.deserialize(jsonStr, GC_CA_Web_SC_OCA_ResWrapper.class);
            response.isSuccess = true;
            response.JSONResponse = jsonStr;
            response.resp = (GC_CA_Web_SC_OCA_ResWrapper) JSON.deserialize(jsonStr, GC_CA_Web_SC_OCA_ResWrapper.class);
            response.statusCode = res.getStatusCode();
            response.message = locale != null ? System.Label.get(null,'GC_CA_Web_AddPayorSuccess', locale) : System.Label.GC_CA_Web_AddPayorSuccess;
        } catch (System.CalloutException e) {
            GC_CA_DomainLayer.logError(e, 'submitCatCardOCA', null);
            response.isSuccess = false;
            response.statusCode = 500;
            response.message = e.getMessage();
        }

        return response; // 3. Return inner object 
    } // end method 

    public static string createJsonRequestFromOCA(GC_CA_Web_SC_OCA_ReqWrapper requestWrapper, String countryName) {

        System.debug('<=><=><=><=><=> parameter passed from ui requestWrapper11' + requestWrapper.toString());
        System.debug('<=><=><=><=><=> inside createJsonRequestFromOCA: Parameters->countryName' + countryName);


        GC_CA_Web_SC_OCA_ReqWrapper newWrapper = populateStaticValues(requestWrapper, countryName); // This should populate static values non-conditional
        //  GC_CA_Web_SC_OCA_ReqWrapper newWrapper = buildReqBodyStatic(requestWrapper, countryName);// This will test hard-coded payload.
        String JSONString = JSON.serialize(newWrapper);
        JSONString = JSONString.replace('"currencyV":','"currency":');
        system.debug('JSONString11 ==' + JSONString);
        return JSONString;
    }

    public static GC_CA_Web_SC_OCA_ReqWrapper populateStaticValues(GC_CA_Web_SC_OCA_ReqWrapper subApp, String countryName) {

        System.debug('<=><=><=><=><=> inside populateStaticValues: Parameters->subApp' + subApp);
        System.debug('<=><=><=><=><=> inside populateStaticValues: Parameters->countryName' + countryName);

        GC_CA_Web_SC_OCA_ReqWrapper.application app = subApp.application;
        app = app != null ? app : new GC_CA_Web_SC_OCA_ReqWrapper.application();
        System.debug('<=><=><=><=><=> inside populateStaticValues: app' + app);
        // if (ocaData.OCA_Locale__c == 'en_US') {
        //     app.strategyId = 'USDEC';
        // } else if (ocaData.OCA_Locale__c == 'en_CA') {
        //     app.strategyId = 'CADEC';
        // }
        //app.dataDisplayId = 'COMP';
        system.debug('app.dataDisplayId:'+countryName );
        if (countryName.contains('MX')) {
            app.dataDisplayId = 'MXCOMP';
             } 
        else {
            app.dataDisplayId = 'COMP';  
             }
        GC_CA_Web_SC_OCA_ReqWrapper.correspondenceAddressIds corresAdd = subApp.application.correspondenceAddressIds;
        corresAdd = corresAdd != null ? corresAdd : new GC_CA_Web_SC_OCA_ReqWrapper.correspondenceAddressIds();
        corresAdd.generalCorrespondence = '01';
        corresAdd.statement = '01';
        corresAdd.card = '01';
        app.correspondenceAddressIds = corresAdd;

        GC_CA_Web_SC_OCA_ReqWrapper.companyInformation comp = subApp.companyInformation;
        comp = comp != null ? comp : new GC_CA_Web_SC_OCA_ReqWrapper.companyInformation();
        comp.companyType = 'CORPORATE';
        comp.multipleProductCodesAllowed = 'NO';
        System.debug('check company---' + subApp.companyInformation);
        GC_CA_Web_SC_OCA_ReqWrapper.totalBusinessReporting businessReporting = comp.totalBusinessReporting;
        businessReporting = businessReporting != null ? businessReporting : new GC_CA_Web_SC_OCA_ReqWrapper.totalBusinessReporting();
        businessReporting.reportingIndicator = 'YES';
        businessReporting.cycleIndicator = 'NO';
        businessReporting.defaultIndicator = 'NO';
        businessReporting.unitProcessingModel = 'NO'; //added for mexico
        comp.totalBusinessReporting = businessReporting;
        comp.billingType = 'CORPORATE';
        comp.reissueLevel = 'INDIVIDUAL';
        comp.multipleClientProductCodesAllowed = 'YES';
        comp.statement = 'DETAIL';
        comp.embossCompanyName = 'YES';
        comp.defaultCompanyAddress = 'YES';
        

        LIST < GC_CA_Web_SC_OCA_ReqWrapper.customerInformation > custInfoList = subApp.customerInformation;

        if (custInfoList != null && !custInfoList.isEmpty()) {
            for (GC_CA_Web_SC_OCA_ReqWrapper.customerInformation custInfo: custInfoList) {
                if(String.isBlank(custInfo.applicantId)){
                    custInfo.applicantId = 'COMPANY';
                }
                GC_CA_Web_SC_OCA_ReqWrapper.account custAcc = custInfo != null ? custInfo.account : new GC_CA_Web_SC_OCA_ReqWrapper.account();
                if(custInfo.applicantId == 'COMPANY'){
                custAcc.accountType = 'CORPORATE';
                }else{
                    custAcc.accountType = 'INDIVIDUAL';
                }
                GC_CA_Web_SC_OCA_ReqWrapper.totalBusinessReporting custBusinessReport = custAcc.totalBusinessReporting;
                custBusinessReport = custBusinessReport != null ? custBusinessReport : new GC_CA_Web_SC_OCA_ReqWrapper.totalBusinessReporting();
                custBusinessReport.reportingIndicator = 'YES';
                custBusinessReport.unitProcessingModel = 'YES';
                custAcc.totalBusinessReporting = custBusinessReport;
                custAcc.productCode = 'PL';
                    GC_CA_Web_SC_OCA_ReqWrapper.correspondenceAddressIds custCorresAdd = custAcc.correspondenceAddressIds;
                    custCorresAdd = custCorresAdd != null ? custCorresAdd : new GC_CA_Web_SC_OCA_ReqWrapper.correspondenceAddressIds();
                    custCorresAdd.generalCorrespondence = '01';
                    custCorresAdd.statement = '01';
                    custCorresAdd.card = '01';
                custAcc.correspondenceAddressIds = custCorresAdd;
                    GC_CA_Web_SC_OCA_ReqWrapper.providerInformation providerInfo = custAcc.providerInformation;
                    providerInfo = providerInfo != null ? providerInfo : new GC_CA_Web_SC_OCA_ReqWrapper.providerInformation();
                   // providerInfo.id1 = '002150';
				custAcc.providerInformation = providerInfo;
               // custAcc.branch = '00B150';
                custInfo.account = custAcc;
                //custInfoList.add(custInfo);
            }
        } else {
            custInfoList = new List<GC_CA_Web_SC_OCA_ReqWrapper.customerInformation>();
            GC_CA_Web_SC_OCA_ReqWrapper.customerInformation custInfo = (custInfoList != null && !custInfoList.isEmpty()) ? custInfoList[0] : new GC_CA_Web_SC_OCA_ReqWrapper.customerInformation();
            custInfo.applicantId = 'COMPANY';
            GC_CA_Web_SC_OCA_ReqWrapper.account custAcc = custInfo != null ? custInfo.account : new GC_CA_Web_SC_OCA_ReqWrapper.account();
            custAcc = custAcc != null ? custAcc : new GC_CA_Web_SC_OCA_ReqWrapper.account();
            //custAcc.accountType = 'CORPORATE';
            if(custInfo.applicantId == 'COMPANY'){
                custAcc.accountType = 'CORPORATE';
                }else{
                    custAcc.accountType = 'INDIVIDUAL';
                }
            GC_CA_Web_SC_OCA_ReqWrapper.totalBusinessReporting custBusinessReport = custAcc.totalBusinessReporting;
            custBusinessReport = custBusinessReport != null ? custBusinessReport : new GC_CA_Web_SC_OCA_ReqWrapper.totalBusinessReporting();
            custBusinessReport.reportingIndicator = 'YES';
            custBusinessReport.unitProcessingModel = 'YES';
            custAcc.totalBusinessReporting = custBusinessReport;
            custAcc.productCode = 'PL';
                GC_CA_Web_SC_OCA_ReqWrapper.correspondenceAddressIds custCorresAdd = custAcc.correspondenceAddressIds;
                custCorresAdd = custCorresAdd != null ? custCorresAdd : new GC_CA_Web_SC_OCA_ReqWrapper.correspondenceAddressIds();
                custCorresAdd.generalCorrespondence = '01';
                custCorresAdd.statement = '01';
                custCorresAdd.card = '01';
            custAcc.correspondenceAddressIds = custCorresAdd;
            	GC_CA_Web_SC_OCA_ReqWrapper.providerInformation providerInfo = custAcc.providerInformation;
                providerInfo = providerInfo != null ? providerInfo : new GC_CA_Web_SC_OCA_ReqWrapper.providerInformation();
                providerInfo.id1 = '002150';
				custAcc.providerInformation = providerInfo;
            custAcc.branch = '00B150';
            custInfo.account = custAcc;
            //custInfoList.add(custInfo);
        }
		
        subApp.application = app;
        subApp.companyInformation = comp;
        subApp.customerInformation = custInfoList;

        return subApp;
    }

    // end utility methods

    // start wrapper classes here
    public class WebResponse {
        @AuraEnabled public Boolean isSuccess;
        @AuraEnabled public Integer statusCode;
        @AuraEnabled public String message;
        @AuraEnabled public GC_CA_Web_SC_OCA_ResWrapper resp;
        @AuraEnabled public String JSONResponse;
        public WebResponse() {}
    }
    // end wrapper classes

}