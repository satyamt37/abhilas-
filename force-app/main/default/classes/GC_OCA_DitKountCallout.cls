public class GC_OCA_DitKountCallout {
    public static final string EIN = 'EIN';
    public static final string Y_VALUE = 'Y';
    public static final string N_VALUE = 'N';
    
    public static GC_OCA_DITKountResponseWrapper ditKountCallout(Online_Credit_Application__c ocaData, List < Online_Credit_Application_Owner__c > ownerList,String idCheckSettings,String currentComponent, String sessionId, String ownerDob, String ownerSsn,String ownerFirstname, String ownerLastname, String ownermailingCountry, String ownermailingStreet, String ownermailingCity, String ownermailingState, String ownermailingPostal) {
            String locale = UserInfo.getLocale();
            String namedCred = 'callout:GISDataPower_FPDMiddleware_EID';
            String addEnv = GP_Properties__c.getInstance('GC_CA_Web_CredEIDCallOut').long_value__c;
            String addUrl = GP_Properties__c.getInstance('GC_CA_DIT_Kount_Endpoint').long_value__c;
            String endpoint = namedCred + addEnv + addUrl;
            HttpRequest req = new HttpRequest();
            req.setMethod('POST');
            req.setEndpoint(endpoint);
            req.setTimeout(120000); //max tim       
            req.setBody(GC_OCA_DITKountCalloutbody(ocaData, ownerList,idCheckSettings,currentComponent, sessionId, ownerDob, ownerSsn, ownerFirstname, ownerLastname, ownermailingCountry, ownermailingStreet, ownermailingCity, ownermailingState, ownermailingPostal));
        
            Http http1 = new Http();
            HttpResponse response = new HttpResponse();
            response = http1.send(req);
            system.debug('@@@@@@ :::: '+req.getBody());
            GC_OCA_DITKountResponseWrapper respWrap = parse(response.getBody());
            system.debug('@@@ :::: ' + response.getBody());
            return respWrap;
    }
    
    public static String generateCorrelationId() {
        //Blob b = Crypto.generateAesKey(128);
        //String h = EncodingUtil.convertToHex(b);
        //String guid = h.substring(0,8) + '-' + h.substring(8,12) + '-' + h.substring(12,16) + '-' + h.substring(16,20) + '-' + h.substring(20);
        //return UUID.randomUUID();
        return String.valueOf(UUID.randomUUID());
       // return guid;

    }
    
    public static string GC_OCA_DITKountCalloutbody(Online_Credit_Application__c ocaData, List < Online_Credit_Application_Owner__c > ownerList, String idCheckSettings, String currentComponent, String sessionId, String ownerDob, String ownerSsn,String ownerFirstname, String ownerLastname, String ownermailingCountry, String ownermailingStreet, String ownermailingCity, String ownermailingState, String ownermailingPostal) {
        GC_OCA_DITKountRequestWrapper wrapper = new GC_OCA_DITKountRequestWrapper();
        wrapper.tenantId = 'caterpillar';
        wrapper.applicationId = 'ditenhanced';
        wrapper.productId = 'dit2';
        wrapper.configId = 'configId';
        wrapper.sessionId = sessionId;
        wrapper.correlationId = generateCorrelationId();
        wrapper.entityId= 'entityId';
        wrapper.transactionId = ocaData.name;

        GC_OCA_DITKountRequestWrapper.routingControl routingControlobj = new GC_OCA_DITKountRequestWrapper.routingControl();
        //routingControlobj.skipKount = true;
        if(System.Label.skipKount.equalsIgnoreCase('true')) {
            routingControlobj.skipKount = true;
        } else if(System.Label.skipKount.equalsIgnoreCase('false')) {
            routingControlobj.skipKount = false;
        }    
        wrapper.routingControl = routingControlobj;
        
        GC_OCA_DITKountRequestWrapper.data dataObj= new GC_OCA_DITKountRequestWrapper.data();
        GC_OCA_DITKountRequestWrapper.identity identityObj= new GC_OCA_DITKountRequestWrapper.identity();
        GC_OCA_DITKountRequestWrapper.name nameObj= new GC_OCA_DITKountRequestWrapper.name();
       // nameObj.firstName = ocaData.Business_Contact__r.FirstName;
       //  nameObj.lastName = ocaData.Business_Contact__r.LastName;
        nameObj.firstName = UserInfo.getUserType().equalsIgnoreCase('guest') ? ownerFirstname : ocaData.Business_Contact__r.FirstName;
       	nameObj.LastName = UserInfo.getUserType().equalsIgnoreCase('guest') ? ownerLastname : ocaData.Business_Contact__r.LastName;
        identityObj.name = nameObj;
        
        GC_OCA_DITKountRequestWrapper.address addressObj= new GC_OCA_DITKountRequestWrapper.address();
       	//addressObj.addressLine1 = ocaData.Business_Contact__r.MailingStreet;
       	addressObj.addressLine1 = UserInfo.getUserType().equalsIgnoreCase('guest') ? ownermailingStreet :ocaData.Business_Contact__r.MailingStreet;
        addressObj.addressType = 'CURRENT';
        addressObj.city = UserInfo.getUserType().equalsIgnoreCase('guest') ? ownermailingCity : ocaData.Business_Contact__r.MailingCity;
        addressObj.countryCode = ocaData.Business_Contact__r.MailingCountry;
        addressObj.isPrimary = true;
        addressObj.postalCode = UserInfo.getUserType().equalsIgnoreCase('guest') ? ownermailingPostal : ocaData.Business_Contact__r.MailingPostalCode;
        addressObj.region = UserInfo.getUserType().equalsIgnoreCase('guest') ? ownermailingState : ocaData.Business_Contact__r.MailingState;
        /*addressObj.addressType = 'CURRENT';
        addressObj.city = ocaData.Business_Contact__r.MailingCity;
        addressObj.countryCode = ocaData.Business_Contact__r.MailingCountry;
        addressObj.isPrimary = true;
        addressObj.postalCode = ocaData.Business_Contact__r.MailingPostalCode;
        addressObj.region = ocaData.Business_Contact__r.MailingState; */
        List<GC_OCA_DITKountRequestWrapper.address> addressList= new List<GC_OCA_DITKountRequestWrapper.address>{addressObj};
        identityObj.address = addressList;
        String dobStr = UserInfo.getUserType().equalsIgnoreCase('guest') ? ownerDob : ownerList[0].Date_of_Birth__c;
        if(String.isNotBlank(dobStr)) {
            List<String> dobExtract = dobStr.split('-');
            GC_OCA_DITKountRequestWrapper.dateOfBirth dateOfBirthObj= new GC_OCA_DITKountRequestWrapper.dateOfBirth();
            dateOfBirthObj.year= dobExtract[0];
            dateOfBirthObj.month= dobExtract[1];
            dateOfBirthObj.day = dobExtract[2];
            identityObj.dateOfBirth = dateOfBirthObj;
           // system.debug('@@@@@@dateOfBirthObj :::: '+dateOfBirthObj);
        }
        
        GC_OCA_DITKountRequestWrapper.governmentId governmentIdObj= new GC_OCA_DITKountRequestWrapper.governmentId();
        governmentIdObj.documentType = 'SSN';
        governmentIdObj.value = (UserInfo.getUserType().equalsIgnoreCase('guest') && ownerSsn != null) ? String.valueOf(ownerSsn) : (!UserInfo.getUserType().equalsIgnoreCase('guest') && ownerList[0].Social_Security_Number__c != null) ? String.valueOf(ownerList[0].Social_Security_Number__c) : null;
        identityObj.governmentId = governmentIdObj;
        //system.debug('@@@@@@governmentIdObj :::: '+governmentIdObj);
        
    //     GC_OCA_DITKountRequestWrapper.phone phoneObj= new GC_OCA_DITKountRequestWrapper.phone();
    //    // phoneObj.phonenumber = ocaData.Business_Contact__r.MobilePhone != null ? Long.valueOf(ocaData.Business_Contact__r.MobilePhone.replaceAll('\\D','')) : null;
    //    // phoneObj.countryCode = ocaData.Business_Contact__r.Mobile_Country_Code__c != null ? ocaData.Business_Contact__r.Mobile_Country_Code__c : null;
    //     phoneObj.phonenumber = ocaData.Business_Contact__r.MobilePhone != null ? Long.valueOf(ocaData.Business_Contact__r.MobilePhone.replaceAll('[^0-9]', '')) : null;
    //     phoneObj.countryCode = ocaData.Business_Contact__r.Mobile_Country_Code__c != null ? ocaData.Business_Contact__r.Mobile_Country_Code__c.replaceAll('[^0-9]', '') : null;
          
    //     phoneObj.isPrimary = true;
    //     List<GC_OCA_DITKountRequestWrapper.phone> phoneList= new List<GC_OCA_DITKountRequestWrapper.phone>{phoneObj};
    //     identityObj.phone = phoneList;
        
        GC_OCA_DITKountRequestWrapper.email emailObj= new GC_OCA_DITKountRequestWrapper.email();
        //emailObj.email = ocaData.Business_Contact__r.Email;
       	emailObj.email = UserInfo.getUserType().equalsIgnoreCase('guest') ? ownerList[0].Business_Email__c : ocaData.Primary_Applicant_Email__c;
        emailObj.emailType = 'Personal';
        List<GC_OCA_DITKountRequestWrapper.email> emailList= new List<GC_OCA_DITKountRequestWrapper.email>{emailObj};
        identityObj.email = emailList;
        
        dataObj.identity = identityObj;
       // wrapper.data = dataObj;
       // GC_OCA_DITKountRequestWrapper.InputWrapper inputWrapper = new GC_OCA_DITKountRequestWrapper.InputWrapper();
        wrapper.data = dataObj;
      //  wrapper.input = inputWrapper;

        GC_OCA_DITKountRequestWrapper.kount kountObj= new GC_OCA_DITKountRequestWrapper.kount();
        GC_OCA_DITKountRequestWrapper.account accountObj= new GC_OCA_DITKountRequestWrapper.account();
        accountObj.id = ocaData.Account__c;
        accountObj.type = 'Customer';
        //accountObj.username = ocaData.Primary_Applicant_Email__c;
        accountObj.username = UserInfo.getUserType().equalsIgnoreCase('guest') ? ownerList[0].Business_Email__c : ocaData.Primary_Applicant_Email__c;
        kountObj.account = accountObj;
        wrapper.kount = kountObj;
        
        // String requestWrapper = JSON.serialize(wrapper);
        // return requestWrapper.replaceAll('phonenumber', 'number');
        String requestWrapper = JSON.serialize(wrapper);
        return requestWrapper;

        // Map<String, Object> envelope = new Map<String, Object>{ 'data' => wrapper };
        // String finalJson = JSON.serialize(envelope).replaceAll('phonenumber', 'number');
        // return finalJson;
    }
    
    public static Map<String,String> checkStatusCode(GC_OCA_DITKountResponseWrapper response){
        Map<String,String> statusCodeList = new  Map<String,String>(); 
        if (response != null && response.status != null){ 
           if(String.isNotBlank(response.ditDecision)) {
               statusCodeList.put('dit_decision', response.ditDecision);
           }
           if(String.isNotBlank(response.kountDecision)) {
               statusCodeList.put('kount_decision', response.kountDecision);
           }
           if(String.isNotBlank(response.status.statusCode)) {
               statusCodeList.put('status_code', response.status.statusCode);
           }
        }
        return statusCodeList; 
    }
    
    public static GC_OCA_DITKountResponseWrapper parse(String json) {
        return (GC_OCA_DITKountResponseWrapper) System.JSON.deserialize(json, GC_OCA_DITKountResponseWrapper.class);
    } 
}