/*
<!--
- @author  Perficient
- @date    
- @group 
-
- @description
- This class takes care of creating the request for submitting the application to TYSE API.
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
-->
*/
public with sharing class GC_OCA_ClearIDCallout implements Database.AllowsCallouts {

    public static final string ACTIVE = 'Active';
    public static final string INACTIVE = 'Inactive';
    public static final string CALLOUT_FAILED = 'Callout Failed';
    public static final string SoS_call_failed = 'SoS call failed';
    public static final string ClearID = 'ClearID';
    public static final string SoSClearID = 'SoS ClearId';
    public static final string  FAILED = 'Failed';



    public static Online_Credit_Application__c ClearIDCallout(Online_Credit_Application__c ocaData, String clearIdSettings) {

        // WebResponse response = new WebResponse();
        String locale = UserInfo.getLocale();

         GC_OCA_Callout_Mapping__mdt ClearIDSoSSettings =[ Select Id,CallOut__c,Error_Queue_Name__c,Functionality_Name__c,CaseSubject__c 
                                                    from GC_OCA_Callout_Mapping__mdt where Inactive__c = false AND CallOut__c =:SoSClearID AND Functionality_Name__c =:SoS_call_failed	]; 
        System.debug('ClearIDSoSSettings'+ClearIDSoSSettings);
        // 1. Issue Call
        String namedCred = 'callout:GISDataPower_FPDMiddleware_ClearID';
        String addEnv = GP_Properties__c.getInstance('GC_CA_Web_CLEARID_DPENV').long_value__c;
        String addUri = GP_Properties__c.getInstance('GC_CA_Web_CLEARID_URL').long_value__c;
        String endpoint = namedCred + addEnv + addUri;
         System.debug('endpoint'+endpoint);
        HttpRequest req = new HttpRequest();
        req.setMethod('POST');
        req.setEndpoint(endpoint);
        req.setTimeout(120000); //max tim       
        req.setBody(GC_OCA_ClearIDCalloutbody(ocaData, clearIdSettings));
        System.debug('ocaData '+ocaData);
        System.debug('clearIdSettings '+clearIdSettings);
              
        Http http1 = new Http();
        HttpResponse response = new HttpResponse();
        response = http1.send(req);
        system.debug('request body '+req.getBody());
        responseWrapper respWrap = parseResponse(response.getBody());
       // String respWrap1 = 'responseWrapper:[corporateFilingsRiskScore=null, entitiesWithMaxScore=null, entityCount=0, personRiskScore=null, status=cls_status:[statusCode=200, subStatusCode=500], transactionId=OCA-000057424]';
       // String respWrap1 = '{"transactionId":"OCA-000057424","status":{"statusCode":"200","subStatusCode":"500","message":"No matching entities found"},"entityCount":"0"}';
        //responseWrapper respWrap = parseResponse(respWrap1);
        System.debug('respWrap '+respWrap);
        system.debug('response body'+response.getBody());
        Map<String,String> idResponseStatus = GC_OCA_GlobalCallout.checkStatusCode(respWrap);
        system.debug('stsCode'+idResponseStatus);
        String SOSVal;

        // Added for prod clear Id / Id check issue 
        if ((GC_OCA_Utils.isThisOCAOfPaperAppCatCardType(ocaData.recordTypeID)) && respWrap.status.subStatusCode != '200'){
            Online_Credit_Application__c ocaDataToreturn = new Online_Credit_Application__c(Id=ocaData.Id, Clear_ID_eID_Number__c = idResponseStatus.get('clearID'),
            ID_Check_Complete__c = FAILED,Is_Account_fields_Changed__c = false, SoS_Status__c = CALLOUT_FAILED,Callouts_Completed__c = ocaData.Callouts_Completed__c);
            if (Schema.sObjectType.Online_Credit_Application__c.fields.Callouts_Completed__c.isUpdateable()) {
             GC_OCA_Utils.trackCalloutComplete(GC_OCA_Utils.CLEARID, ocaDataToreturn.Id);
          }
            return ocaDataToreturn;
             
         } 

         else {  
        if(respWrap.corporateFilingsRiskScore == 0){
            SOSVal = ACTIVE;
        }else if(respWrap.corporateFilingsRiskScore > 0){
            SOSVal = INACTIVE;
        }else{
            SOSVal = CALLOUT_FAILED;
           // GC_OCA_Utils.logCalloutException ('callout:GISDataPower_FPDMiddleware_ClearID','','SoS call failed',
            //'',ClearIDSoSSettings.callout__c, ocaData, ClearIDSoSSettings);
        }         
        Online_Credit_Application__c ocaDataToreturn = new Online_Credit_Application__c(Id=ocaData.Id, Clear_ID_eID_Number__c = idResponseStatus.get('clearID'),
       ID_Check_Complete__c = idResponseStatus.get('idCheckResp'),Is_Account_fields_Changed__c = false, SoS_Status__c = SOSVal,Callouts_Completed__c = ocaData.Callouts_Completed__c);
       if (Schema.sObjectType.Online_Credit_Application__c.fields.Callouts_Completed__c.isUpdateable()) {
        //  ocaData.Callouts_Completed__c =  GC_OCA_Utils.addCalloutValue(ocaData.Callouts_Completed__c , GC_OCA_Utils.CLEARID,ocaData.Id);
        GC_OCA_Utils.trackCalloutComplete(GC_OCA_Utils.CLEARID, ocaDataToreturn.Id);
     }
       return ocaDataToreturn;
    }
        
    } // end method    

    public static string GC_OCA_ClearIDCalloutbody(Online_Credit_Application__c ocaData, String clearIdSettings) {
       // Account acc = [SELECT Id, Name, ShippingAddress ]
        Account acc = ocaData.Account__r;
                  System.debug('clearIdSettings'+clearIdSettings);
                   Map<String,GC_OCA_Callout_Static_Value__mdt> childSettingMap= GC_OCA_GlobalCallout.getStaticValuesChildSettingsMap(clearIdSettings);  
                  system.debug('childSettingMap Clear Id'+childSettingMap);
        cls_permissiblePurpose permissiblePurpose = new cls_permissiblePurpose();
        
        for(String StaticSettings: childSettingMap.keySet()){
                     system.debug('dwSettingMap Clear Id ' + childSettingMap.get(StaticSettings));
                    if(childSettingMap.get(StaticSettings).Attribute_Name__c.contains('permissiblePurpose.GLB')) {
                     permissiblePurpose.GLB=childSettingMap.get(StaticSettings).Attribute_Value__c;
                     system.debug('GLB Clear Id ' +permissiblePurpose.GLB);
                    }

                    if(childSettingMap.get(StaticSettings).Attribute_Name__c.contains('permissiblePurpose.DPPA')) {
                     permissiblePurpose.DPPA=childSettingMap.get(StaticSettings).Attribute_Value__c;
                     system.debug('DPPA Clear Id ' +permissiblePurpose.DPPA);
                    }

                     if(childSettingMap.get(StaticSettings).Attribute_Name__c.contains('permissiblePurpose.VOTER')) {
                     permissiblePurpose.VOTER=childSettingMap.get(StaticSettings).Attribute_Value__c;
                     system.debug('VOTER Clear Id' +permissiblePurpose.VOTER);
                    }

                   
        }
        

        cls_criteria criteria = new cls_criteria();
        criteria.businessName = acc.Name;
        System.debug('criteria.businessName'+criteria.businessName);
        criteria.street = acc.ShippingStreet;
        System.debug('criteria.street'+criteria.street);
        criteria.city = acc.ShippingCity;
           System.debug('criteria.city'+criteria.city);
         criteria.state = acc.ShippingState;
         System.debug('criteria.city'+criteria.city); 
         criteria.feinNumber = ocaData.Federal_Tax_ID_Number__c;
         system.debug('criteria.feinNumber'+criteria.feinNumber);        
        for(String StaticSettings: childSettingMap.keySet()){
                     system.debug('dwSettingMap Clear Id ' + childSettingMap.get(StaticSettings));
                    if(childSettingMap.get(StaticSettings).Attribute_Name__c.contains('criteria.country')) {
                     criteria.country =childSettingMap.get(StaticSettings).Attribute_Value__c;
                     system.debug('criteria.country ' +criteria.country);
                    }
                }
         criteria.phoneNumber = ocaData.Business_Phone__c;
         Contact contactData = ocaData.Business_Contact__r;
         criteria.officerAgentFirstName = contactData.FirstName;
         criteria.officerAgentMiddleName =  contactData.Middle_Name__c;
         criteria.officerAgentLastName = contactData.LastName;

      

        criteria.zipCode = acc.ShippingPostalCode;


        cls_businessRequest businessRequest = new cls_businessRequest();
        businessRequest.criteria = criteria;
        
          for(String StaticSettings: childSettingMap.keySet()){
                     system.debug('dwSettingMap Clear Id ' + childSettingMap.get(StaticSettings));
                    if(childSettingMap.get(StaticSettings).Attribute_Name__c.contains('businessRequest.eidVName')) {
                     businessRequest.eidVName =childSettingMap.get(StaticSettings).Attribute_Value__c;
                     system.debug('businessRequest.eidVName ' +businessRequest.eidVName);
                    }

                    if(childSettingMap.get(StaticSettings).Attribute_Name__c.contains('businessRequest.userReference')) {
                     businessRequest.userReference =childSettingMap.get(StaticSettings).Attribute_Value__c;
                     system.debug('businessRequest.userReference ' +businessRequest.userReference);
                    }
                    if(childSettingMap.get(StaticSettings).Attribute_Name__c.contains('businessRequest.riskInformDefName')) {
                        businessRequest.riskInformDefName =childSettingMap.get(StaticSettings).Attribute_Value__c;
                        system.debug('businessRequest.riskInformDefName ' +businessRequest.riskInformDefName);
                       }
   

                }
        


        GC_OCA_ClearID_RequestWrapper wrapper = new GC_OCA_ClearID_RequestWrapper();
        wrapper.transactionId = ocaData.name;
        wrapper.permissiblePurpose = permissiblePurpose;
        wrapper.businessRequest = businessRequest;

        return JSON.serialize(wrapper);
    }

    
    public class GC_OCA_ClearID_RequestWrapper {
        public String transactionId; //OCA-CLEARID-123
        public cls_permissiblePurpose permissiblePurpose;
        public cls_businessRequest businessRequest;
    }

    public class cls_permissiblePurpose {
        public String GLB; //Q
        public String DPPA; //0
        public String VOTER; //7
    }
    public class cls_businessRequest {
        public String eidVName; //CAT Business NameAddressUS
        // public String eidVVersion; //1
        public String riskInformDefName;	//OCA Cat Card Business RI Flags
        public String userReference; //Test Business Search call
        public cls_criteria criteria;
    }
    public class cls_criteria {
        public String businessName; //THOMSON REUTERS
        public String feinNumber; //74205042755
        public String corporationId; //C1586596
        public String dunsNumber; //021826905
        public String street; //3 TIMES SQUARE
        public String city; //NEW YORK
        public String state; //NY
        public String province; //
        public String zipCode; //10036
        public String country; //
        public String phoneNumber; //646-223-4000
        public String officerAgentFirstName; //STEPHANE
        public String officerAgentMiddleName; //M
        public String officerAgentLastName; //BELLO
        public String npiNumber; //9999999999
    }

  
    public class responseWrapper{
        public String transactionId;	//OCA-CLEARID-123
        public cls_status status;
        public Integer entityCount;	//1
        public cls_entitiesWithMaxScore[] entitiesWithMaxScore;
        public Decimal corporateFilingsRiskScore;	//0.00
        public Decimal personRiskScore;

    }
	public class cls_status {
		public String statusCode;	//200
		public String subStatusCode;	//200
	}
	public class cls_entitiesWithMaxScore {
		public String entityIdentifier;	//C1__MTA2NDY5NzU5
		public String recordNumber;	//1
		public String totalScore;	//99.16
	}

	public static responseWrapper parseResponse(String json){
		return (responseWrapper) System.JSON.deserialize(json, responseWrapper.class);
	}



}