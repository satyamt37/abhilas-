public class GC_OCA_BusinessVerificationCallout{
    public static final string EIN = 'EIN';
    public static final string Y_VALUE = 'Y';
    public static final string N_VALUE = 'N';
    
    public static GC_OCA_BusinessVerifyResponseWrapper businessVerificationCallout(Online_Credit_Application__c ocaData, List < Online_Credit_Application_Owner__c > ownerList,String idCheckSettings,String currentComponent ) {
        String locale = UserInfo.getLocale();
        String namedCred = 'callout:GISDataPower_FPDMiddleware_EID';
        String addEnv = GP_Properties__c.getInstance('GC_CA_Web_CredEIDCallOut').long_value__c;
        String addUrl = GP_Properties__c.getInstance('GC_CA_Web_Business_KYB_Endpoint').long_value__c;
        String endpoint = namedCred + addEnv + addUrl;
        HttpRequest req = new HttpRequest();
        req.setMethod('POST');
        req.setEndpoint(endpoint);
        req.setTimeout(120000); //max tim       
        req.setBody(GC_OCA_BusinessVerificationCalloutbody(ocaData, ownerList,idCheckSettings,currentComponent));
        
        Http http1 = new Http();
        HttpResponse response = new HttpResponse();
        response = http1.send(req);
        system.debug('@@@@@@ :::: '+req.getBody());
        GC_OCA_BusinessVerifyResponseWrapper respWrap = parse(response.getBody());
        system.debug('@@@ :::: ' + response.getBody());
        return respWrap;
    }
    
    public static string GC_OCA_BusinessVerificationCalloutbody(Online_Credit_Application__c ocaData, List < Online_Credit_Application_Owner__c > ownerList, String idCheckSettings, String currentComponent) {
        GC_OCA_BusinessVerifyRequestWrapper wrapper = new GC_OCA_BusinessVerifyRequestWrapper();
        GC_OCA_BusinessVerifyRequestWrapper.businessSubject bsObj= new GC_OCA_BusinessVerifyRequestWrapper.businessSubject();
        GC_OCA_BusinessVerifyRequestWrapper.name nameObj= new GC_OCA_BusinessVerifyRequestWrapper.name();
        nameObj.businessName = ocaData.Account__r.Name;
        bsObj.name = nameObj;
        
        GC_OCA_BusinessVerifyRequestWrapper.address addressObj = new GC_OCA_BusinessVerifyRequestWrapper.address();
        if(currentComponent == 'GC_OCA_EQF_CoappBusiness_Verification' && !ownerList.isEmpty())
        {
            for(Online_Credit_Application_Owner__c owner : ownerList)
            {
                addressObj.addressLine1 = owner.Contact__r.MailingStreet;
                addressObj.city = owner.Contact__r.MailingCity;
                addressObj.state = owner.Contact__r.MailingState;
                addressObj.postalCode = owner.Contact__r.MailingPostalCode;
            }    
        bsObj.phoneNumber =  String.isNotBlank(ocaData.Business_Contact__r.MobilePhone) ? ocaData.Business_Contact__r.MobilePhone.replaceAll( '[^0-9]', '' ) : '';
        }
        else
        {
            addressObj.addressLine1 = ocaData.Account__r.ShippingStreet;
            addressObj.city = ocaData.Account__r.ShippingCity;
            addressObj.state = ocaData.Account__r.ShippingState;
            addressObj.postalCode = ocaData.Account__r.ShippingPostalCode;
            bsObj.phoneNumber =  String.isNotBlank(ocaData.Business_Phone__c) ? ocaData.Business_Phone__c.replaceAll( '[^0-9]', '' ) : '';
        }
        bsObj.address = addressObj;
        
        GC_OCA_BusinessVerifyRequestWrapper.identities identityObj = new GC_OCA_BusinessVerifyRequestWrapper.identities();
        if(currentComponent == 'GC_OCA_EQF_Business_Verification')
        {
            identityObj.type = EIN;
            identityObj.identityNumber = ocaData.Federal_Tax_ID_Number__c;
            bsObj.identities = new List<GC_OCA_BusinessVerifyRequestWrapper.identities> {identityObj};
        }
        
        GC_OCA_BusinessVerifyRequestWrapper.preferences preferencesObj= new GC_OCA_BusinessVerifyRequestWrapper.preferences();
        preferencesObj.includeBusinessVerification = Y_VALUE;
        preferencesObj.includeTINValidation = N_VALUE;
        
        wrapper.transactionId = ocaData.Name;
        wrapper.customerReferenceNumber = ocaData.Name;
        wrapper.businessSubject = bsObj;
        wrapper.preferences = preferencesObj;
        
        String requestWrapper = JSON.serialize(wrapper);
        return requestWrapper.replaceAll('number_str', 'number');
    }
    
   public static Map<String,String> checkStatusCode(GC_OCA_BusinessVerifyResponseWrapper response){
    Map<String,String> statusCodeList = new Map<String,String>(); 
    if (response != null && response.status != null){ 
        String sosStatus = 'Callout Failed';

        if(response.commercialBusinessVerificationReport != null) {
            // Check corporate status
            if(response.commercialBusinessVerificationReport.businessRegistration != null 
                && String.isNotBlank(response.commercialBusinessVerificationReport.businessRegistration.corporateStatus)) {
                sosStatus = response.commercialBusinessVerificationReport.businessRegistration.corporateStatus == 'ACTIVE' ? 
                            'Active' : response.commercialBusinessVerificationReport.businessRegistration.corporateStatus == 'INACTIVE' ? 
                            'Inactive' : 'Callout Failed';
            }
            // Verification status
            if(String.isNotBlank(response.commercialBusinessVerificationReport.verificationStatus)) {
                statusCodeList.put('verification_status', response.commercialBusinessVerificationReport.verificationStatus);
            }
            // Reg number and sate of incorp
            // if(String.isNotBlank(response.commercialBusinessVerificationReport.businessRegistration.registrationNumber)) {
            //     statusCodeList.put('registration_number', response.commercialBusinessVerificationReport.businessRegistration.registrationNumber);
            // }

            if (    response.commercialBusinessVerificationReport.businessRegistration != null &&
                    response.commercialBusinessVerificationReport.businessRegistration.registrationNumber != null &&
                    String.isNotBlank(response.commercialBusinessVerificationReport.businessRegistration.registrationNumber)
                ) {
                    statusCodeList.put('registration_number', response.commercialBusinessVerificationReport.businessRegistration.registrationNumber);
                }
            // if(String.isNotBlank(response.commercialBusinessVerificationReport.businessRegistration.incorporationState)) {
            //     statusCodeList.put('incorporation_state', response.commercialBusinessVerificationReport.businessRegistration.incorporationState);
            // }
            if (    response.commercialBusinessVerificationReport.businessRegistration != null &&
                    response.commercialBusinessVerificationReport.businessRegistration.incorporationState != null &&
                    String.isNotBlank(response.commercialBusinessVerificationReport.businessRegistration.incorporationState)
                ) {
                    statusCodeList.put('incorporation_state', response.commercialBusinessVerificationReport.businessRegistration.incorporationState);
                }


            // Business names
            if (response.commercialBusinessVerificationReport.businessIdentityInformation != null
                && response.commercialBusinessVerificationReport.businessIdentityInformation.names != null
                && !response.commercialBusinessVerificationReport.businessIdentityInformation.names.isEmpty()) {

                List<String> legalNames = new List<String>();
                for (GC_OCA_BusinessVerifyResponseWrapper.names n : response.commercialBusinessVerificationReport.businessIdentityInformation.names) {
                    if (String.isNotBlank(n.legalBusinessName)) {
                        statusCodeList.put('legal_businessname', n.legalBusinessName);
                        
                    }
                }
            }
            // Status code
            if(response.status != null && String.isNotBlank(response.status.statusCode)) {
                statusCodeList.put('status_code', response.status.statusCode);
            }
        }

        statusCodeList.put('sos_status', sosStatus);
    }
    return statusCodeList; 
}

    
    public static GC_OCA_BusinessVerifyResponseWrapper parse(String json) {
        return (GC_OCA_BusinessVerifyResponseWrapper) System.JSON.deserialize(json, GC_OCA_BusinessVerifyResponseWrapper.class);
    } 
}