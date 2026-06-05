public class GC_OCA_CA_EIDFirstCallout {
    public static final String CALLOUT_FAILED = 'Callout Failed';
    public static final String eIDFIRSTCALL = 'eID First Call';
    public static Final String NONEFOUND = 'None found';

public static GC_OCA_CA_EIDFirstCallout_RespWrap EIDCallout(String ocaRec,String ownerList) {

    // WebResponse response = new WebResponse();
    

    GC_OCA_CA_EIDFirstCallout_RespWrap respWrap = null;

    // 1. Issue Call
    String namedCred = 'callout:GISDataPower_FPDMiddleware_EID_First_Call';
    String addEnv = GP_Properties__c.getInstance('GC_CA_Web_CredEIDCallOut').long_value__c;
    String addUri = GP_Properties__c.getInstance('GC_CA_Web_EIDCallOut').long_value__c;
    String endpoint = namedCred + addEnv + addUri ;
   // String endpoint = 'https://fpdwsq.rd.cat.com:9443/EQF/SBX/kountgetquestions'; // remove later
    System.debug('endpoint'+endpoint);
    HttpRequest req = new HttpRequest();
    req.setMethod('POST');
    req.setEndpoint(endpoint);
    req.setTimeout(120000); //max tim       
    req.setBody(GC_OCA_EIDIDCalloutbody(ocaRec,ownerList));
 
          
    Http http1 = new Http();
    HttpResponse response = new HttpResponse();
    system.debug('request body '+req.getBody());
  
    system.debug('response body'+response.getBody());
    GC_OCA_Callout_Mapping__mdt eIDFirstSettingsmdt= ([SELECT Id,Error_Queue_Name__c,Functionality_Name__c,CaseSubject__c, Screens_Custom_Metadata_Name__c,Country_Name__c,Type__c,CallOut__c 
                                                       FROM GC_OCA_Callout_Mapping__mdt where Inactive__c = false AND CallOut__c =: eIDFIRSTCALL]); //Added inactive field by navaneeth for configuring metadata 64482
    Online_Credit_Application__c  ocaData = (Online_Credit_Application__c)JSON.deserialize(ocaRec, Online_Credit_Application__c.Class);
    List<Online_Credit_Application_Owner__c> ocaOwners = (List<Online_Credit_Application_Owner__c>)JSON.deserialize(ownerList, List<Online_Credit_Application_Owner__c>.class);
         try {
            response = http1.send(req);
            system.debug('EID request body '+req.getBody());
            System.debug('EID res.getBody '+response.getBody());
            // Added by Santoshi to work on popup should be removed when you start getting response.
            // String jsonStr1 = '{     "transactionId": "OCA-00012345",     "status": {         "statusCode": "200",         "subStatusCode": "200",         "message": "SUCCESS"     },     "transactionKey": "0000000006628000000020009",     "interactiveQueryId": "1",     "questions": [         {             "questionId": "1",             "questionText": "Your credit file indicates you may have a mortgage loan. Please choose the credit provider for this account from the following options.",             "answerChoice": [                 {                     "answerId": "1",                     "correctAnswer": "false",                     "answerText": "BANK OF TOKYO"                 },                 {                     "answerId": "2",                     "correctAnswer": "false",                     "answerText": "LAURENTIAN BANK"                 },                 {                     "answerId": "3",                     "correctAnswer": "false",                     "answerText": "PC FINANCIAL "                 },                 {                     "answerId": "4",                     "correctAnswer": "false",                     "answerText": "ROYAL BANK OF CANADA"                 },                 {                     "answerId": "5",                     "correctAnswer": "true",                     "answerText": "NONE OF THE ABOVE"                 }             ]         },         {             "questionId": "2",             "questionText": "Your credit file indicates you may have an auto loan/lease which was opened approximately November 2017. Please choose the credit provider for this account from the following options.",             "answerChoice": [                 {                     "answerId": "1",                     "correctAnswer": "false",                     "answerText": "GMAC "                 },                 {                     "answerId": "2",                     "correctAnswer": "false",                     "answerText": "HONDA FINANCE"                 },                 {                     "answerId": "3",                     "correctAnswer": "false",                     "answerText": "KIA CREDIT "                 },                 {                     "answerId": "4",                     "correctAnswer": "false",                     "answerText": "TOYOTA CREDIT"                 },                 {                     "answerId": "5",                     "correctAnswer": "true",                     "answerText": "NONE OF THE ABOVE"                 }             ]         },         {             "questionId": "3",             "questionText": "Your credit file indicates you may have a gas card or account which was opened approximately December 2016. Please choose the credit provider for this account from the following options.",             "answerChoice": [                 {                     "answerId": "1",                     "correctAnswer": "false",                     "answerText": "GOLDEN EAGLE"                 },                 {                     "answerId": "2",                     "correctAnswer": "false",                     "answerText": "IRVING OIL "                 },                 {                     "answerId": "3",                     "correctAnswer": "true",                     "answerText": "SUNCOR ENERGY INC."                 },                 {                     "answerId": "4",                     "correctAnswer": "false",                     "answerText": "TEXACO"                 },                 {                     "answerId": "5",                     "correctAnswer": "false",                     "answerText": "NONE OF THE ABOVE"                 }             ]         },         {             "questionId": "4",             "questionText": "Identify your business line extension in the following list?",             "answerChoice": [                 {                     "answerId": "1",                     "correctAnswer": "false",                     "answerText": "1754"                 },                 {                     "answerId": "2",                     "correctAnswer": "false",                     "answerText": "2775"                 },                 {                     "answerId": "3",                     "correctAnswer": "false",                     "answerText": "6930"                 },                 {                     "answerId": "4",                     "correctAnswer": "false",                     "answerText": "8146"                 },                 {                     "answerId": "5",                     "correctAnswer": "true",                     "answerText": "NONE OF THE ABOVE"                 }             ]         }     ]  }';
    
         if(response.getStatusCode() == 200){
            system.debug('EID response body'+response.getBody());
               String jsonStr=response.getBody();
                   respWrap  = (GC_OCA_CA_EIDFirstCallout_RespWrap) JSON.deserialize(jsonStr, GC_OCA_CA_EIDFirstCallout_RespWrap.class);
            System.debug('EID respWrap '+respWrap);
             System.debug('respWrap.status.statusCode '+respWrap.status.statusCode);
              if(respWrap.status.statusCode != '200'){
                System.debug('respWrap.status.statusCode 1 '+respWrap.status.statusCode);
                GC_OCA_Utils.logCalloutException('callout:GISDataPower_FPDMiddleware_EID_First_Call','','Callout Failed','',eIDFirstSettingsmdt.callout__c,ocaData,eIDFirstSettingsmdt);
                ocaData.Ca_Id_Initiated__c=CALLOUT_FAILED;
                ocaOwners[0].Clear_ID_eID_Number__c = NONEFOUND;
                update ocaOwners;
                update ocaData;
                System.debug('EID ocaData.Ca_Id_Initiated__c '+ocaData.Ca_Id_Initiated__c);
              }
         }else{
            System.debug('respWrap 1');
            GC_OCA_Utils.logCalloutException('callout:GISDataPower_FPDMiddleware_EID_First_Call','','Callout Failed','',eIDFirstSettingsmdt.callout__c,ocaData,eIDFirstSettingsmdt);
                ocaData.Ca_Id_Initiated__c=CALLOUT_FAILED;
                ocaOwners[0].Clear_ID_eID_Number__c = NONEFOUND;
                update ocaOwners;
                update ocaData;
         }
        
         }catch (System.CalloutException e) {
        System.debug('respWrap in catch'+respWrap);
        System.debug('EID Error'+ e.getMessage()+ 'line' + e.getStackTraceString());
        GC_OCA_Utils.logCalloutException('callout:GISDataPower_FPDMiddleware_EID_First_Call','',e.getMessage(),'',eIDFirstSettingsmdt.callout__c,ocaData,eIDFirstSettingsmdt);
        ocaData.Ca_Id_Initiated__c=CALLOUT_FAILED;
        ocaOwners[0].Clear_ID_eID_Number__c = NONEFOUND;
        update ocaOwners;
        update ocaData;
          //  GC_CA_DomainLayer.logError(e, 'Error in EID Callout', ocaData.Id);
      }

  return respWrap; 
    }

  //  public static string GC_OCA_EIDIDCalloutbody(Online_Credit_Application__c ocaData,List < Online_Credit_Application_Owner__c > ownerList){
    public static string GC_OCA_EIDIDCalloutbody(String ocaRec,String ownerList){
        System.debug('EID ocaData '+ocaRec);
        Online_Credit_Application__c  ocaData = (Online_Credit_Application__c)JSON.deserialize(ocaRec, Online_Credit_Application__c.Class);
        System.debug('EID ocaData2 '+ocaData);
        List<Online_Credit_Application_Owner__c> ocaOwners = (List<Online_Credit_Application_Owner__c>)JSON.deserialize(ownerList, List<Online_Credit_Application_Owner__c>.class);
        String addressType = GC_OCA_Callout_Static_Value__mdt.getInstance('eID_ADDRESS_TYPE').Attribute_Value__c;
        String recency = GC_OCA_Callout_Static_Value__mdt.getInstance('eID_Recency').Attribute_Value__c;


    JSON2Apex request = new JSON2Apex();
    
    Name nameCls = new Name();  
        nameCls.firstName = ocaData.Business_Contact__r.FirstName;
        nameCls.middleName = ocaData.Business_Contact__r.Middle_Name__c;
        nameCls.lastName = ocaData.Business_Contact__r.lastName;

    Address applicantAddress = new Address(); 

            applicantAddress.addressType = addressType; 
            applicantAddress.recency = recency;
            applicantAddress.addressLine = ocaData.Business_Contact__r.MailingStreet;
            applicantAddress.city = ocaData.Business_Contact__r.MailingCity;
            applicantAddress.postalCode = ocaData.Business_Contact__r.MailingPostalCode;    
            applicantAddress.province = ocaData.Business_Contact__r.MailingState;   
            system.debug('applicantAddress   '+applicantAddress);

        request.address = new List<Address>();
        if(applicantAddress != null){
            system.debug('applicantAddress'); 
            system.debug('applicantAddress req  '+ request.address); 
            request.address.add(applicantAddress);
        }
    
        DateOfBirth dob = new DateOfBirth();
            for (Online_Credit_Application_Owner__c owners: ocaOwners) {
                if (owners.Is_Primary__c) {
                    if(owners.Date_of_Birth__c != null) {
                            Date dt = date.ValueOf(owners.Date_of_Birth__c);
                            String day = String.valueOf(dt.Day());
                            if(day.length()==1){
                                dob.day = '0'+day;
                            }
                            else{
                                dob.day = String.valueOf(dt.day());
                            }
                            String month = String.valueOf(dt.Month());
                            if(month.length()==1){
                                dob.month = '0'+month;
                            }
                            else{
                                dob.month = String.valueOf(dt.Month());
                            }
                            dob.year = String.valueOf(dt.Year());
                        }
                    
                        String SSN = owners.Social_Security_Number__c;
                        if(!String.isblank(SSN)) // Added by Santoshi
                        SSN = SSN.left(3) + SSN.substring(3, 5) + SSN.right(4); 
                        request.sin = SSN;

                        PhoneNumber phNum = new PhoneNumber();
                        phNum.phoneNumber = ocaData.Business_Contact__r.MobilePhone;
                        phNum.phoneType ='Home';
                     //   request.phoneNumber = phNum;
                        request.phoneNumber = new List<PhoneNumber>();
                        request.phoneNumber.add(phNum);
                        }
                        }
                        String languageCode;

                        if(ocaData.Business_Contact__r.Portal_Locale__c != null && !String.isblank(ocaData.Business_Contact__r.Portal_Locale__c)){
                        languageCode = stripString(ocaData.Business_Contact__r.Portal_Locale__c,2); 
                        }/*else{
                            languageCode = 'en';
                        }*/
                        system.debug('languageCode' +languageCode);
                    ProcessingOptions p = new ProcessingOptions();
                    p.language =    languageCode;
                    request.processingOptions = p;
                    request.transactionId =  ocaData.Name;
                    request.name = nameCls;
               //   request.address = applicantAddress; 
                request.dateOfBirth = dob;
                //  request.email= contactObj.Email;


                    

                        
    return JSON.serialize(request);
                        
    }
    public class JSON2Apex {

        public String transactionId;
        public Name name;
        public List<Address> address;
       // public Address address;
        public String sin;
        public DateOfBirth dateOfBirth;
        public List<PhoneNumber> phoneNumber;
       // public PhoneNumber phoneNumber;
        public ProcessingOptions processingOptions;
    }
    public class DateOfBirth {
        public String day;
        public String month;
        public String year;
    }
        public class Address {
            public String addressType;
            public String addressLine;
            public String city;
            public String province;
            public String postalCode;
            public String recency;
        }
    
        public class ProcessingOptions {
            public String language;
        }
    
        public class PhoneNumber {
            public String phoneType;
            public String phoneNumber;
        }
    
        public class Name {
            public String firstName;
            public String middleInitial;
            public String lastName;
            public String middleName;
        }
    
        
        public static JSON2Apex parse(String json) {
            return (JSON2Apex) System.JSON.deserialize(json, JSON2Apex.class);
        }

        public static string stripString(String value, Integer strCount){
            if(String.isNotBlank(value) && value.length() > strCount){
                return value.substring(0,strCount);
            }
            return value;
        }
    }
     /*   public class fromJSON{
        public String transactionId;    //OCA-00012345
        public cls_name name;
        public cls_address address;
        public String sin;  //
        public cls_dateOfBirth dateOfBirth;
        public cls_driversLicense driversLicense;
        public cls_phoneNumber[] phoneNumber;
        public String email;    //
        public String creditCardNumber; //
        public String customerId;   //
        public cls_processingOptions processingOptions;
        }
        class cls_name {
            public String firstName;    //
            public String middleName;   //
            public String middleInitial;    //
            public String lastName; //
            public String suffix;   //
        }
        public class cls_address {
            public String addressType;  // - what to pass
            public String timeAtAddress;    // - what to pass
            public String addressLine;  // 
            public String city; //
            public String province; // - what to pass
            public String postalCode;   //
        }
        public class cls_dateOfBirth {
            public String day;  //
            public String month;    //
            public String year; //
        }
        public class cls_driversLicense {     //- what to pass
            public String driversLicenseAddressType;    //
        // public String number;    // getting error at this point Identifier name is reserved: number
            public String province; //
        }
        public class cls_phoneNumber {
            public String phoneType;    // - what to pass 
            public String phoneNumber;  //
        }
        public class cls_processingOptions {
            public String language; //
        }
        public static fromJSON parse(String json){
            return (fromJSON) System.JSON.deserialize(json, fromJSON.class);
        }*/