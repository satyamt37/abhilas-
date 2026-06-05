public with sharing class GC_CA_OCA_ClearIDReqWrapper implements Database.AllowsCallouts {

         public static   GC_OCA_ClearIDCallout.responseWrapper IDCheckCallout(Online_Credit_Application__c ocaData, 
                                                                              List < Online_Credit_Application_Owner__c > ownerList,
                                                                              String idCheckSettings ) {

                  // WebResponse response = new WebResponse();
                  String locale = UserInfo.getLocale();

                  // 1. Issue Call
                  String namedCred = 'callout:GISDataPower_FPDMiddleware_ClearID';
                  String addEnv = GP_Properties__c.getInstance('GC_CA_Web_CLEARID_DPENV').long_value__c;
                  String addUrl = GP_Properties__c.getInstance('GC_CA_Web_IDCheck').long_value__c;
                  String endpoint = namedCred + addEnv + addUrl;
                  HttpRequest req = new HttpRequest();
                  req.setMethod('POST');
                  req.setEndpoint(endpoint);
                  req.setTimeout(120000); //max tim       
                  req.setBody(GC_OCA_IDCheckCalloutbody(ocaData, ownerList,idCheckSettings));

                  Http http1 = new Http();
                  HttpResponse response = new HttpResponse();
                  system.debug('response@ :::: ' + response);
                  response = http1.send(req);
                  system.debug('@@@@@@ :::: '+req.getBody());
                  GC_OCA_ClearIDCallout.responseWrapper respWrap = parse(response.getBody());
                  system.debug('@@@ :::: ' + response.getBody());
                  List<Online_Credit_Application_Owner__c> newOwnerList = new   List<Online_Credit_Application_Owner__c>(); 
                
                  return respWrap;
               }
         public static string GC_OCA_IDCheckCalloutbody(Online_Credit_Application__c ocaData, List < Online_Credit_Application_Owner__c > ownerList, String idCheckSettings) {
                  system.debug('ocaData===' + ocaData);
                  Contact conData = ocaData.Business_Contact__r;
                  system.debug('==conData' + conData);

                  Criteria request = new Criteria();
                  request.firstName = conData.FirstName;
                  request.middleName = conData.Middle_Name__c;
                  request.lastName = conData.LastName;
                  request.street = conData.MailingStreet;
                  request.city = conData.MailingCity;
                  request.state = conData.MailingState;
                  request.zipCode = conData.MailingPostalCode;
                  if(conData.Phone != null && conData.Phone != ''){
                     request.phoneNumber = conData.Phone;
                  }else{
                  request.phoneNumber = conData.MobilePhone;
                  }
                  //    request.npiNumber ='3455678';

                  BirthDate dob = new BirthDate();
                  for (Online_Credit_Application_Owner__c owners: ownerList) {
                     if (owners.Is_Primary__c) {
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
                           String SSNRequest = owners.Social_Security_Number__c;
                           SSNRequest =  SSNRequest.left(3) +  '-' + SSNRequest.substring(3, 5) + '-' + SSNRequest.right(4);	
                           request.ssn = SSNRequest;
                           // request.middleName = owners.Middle_Name__c;
                           request.driversLicense = owners.Drivers_Licence_Number__c;
                           System.debug('formatted SSN ==='+SSNRequest);
                     }
                  }
                  request.birthDate = dob;
                 

                   System.debug('idCheckSettings==='+idCheckSettings);
                   Map<String,GC_OCA_Callout_Static_Value__mdt> childSettingMap= GC_OCA_GlobalCallout.getStaticValuesChildSettingsMap(idCheckSettings);  
                  system.debug('childSettingMap'+childSettingMap);
                  PermissiblePurpose permissiblePurpose = new PermissiblePurpose();
                //  permissiblePurpose.GLB = 'Q';
              //  permissiblePurpose.GLB = childSettingMap.keySet().
                //  permissiblePurpose.DPPA = '0';
               //   permissiblePurpose.VOTER = '7';
                  for(String StaticSettings: childSettingMap.keySet()){
                   
                    if(childSettingMap.get(StaticSettings).Attribute_Name__c.contains('permissiblePurpose.GLB')) {
                     permissiblePurpose.GLB=childSettingMap.get(StaticSettings).Attribute_Value__c;
                        system.debug('GLB====' +permissiblePurpose.GLB);
                     }
                     if(childSettingMap.get(StaticSettings).Attribute_Name__c.contains('permissiblePurpose.DPPA')) {
                        permissiblePurpose.DPPA=childSettingMap.get(StaticSettings).Attribute_Value__c;
                        system.debug('DPPA====' +permissiblePurpose.DPPA);
                     }
                     if(childSettingMap.get(StaticSettings).Attribute_Name__c.contains('permissiblePurpose.VOTER')) {
                        permissiblePurpose.VOTER=childSettingMap.get(StaticSettings).Attribute_Value__c;
                        system.debug('VOTER====' +permissiblePurpose.VOTER);
                     }
                  }

                  PersonRequest person = new PersonRequest();
                  person.criteria = request;
                for(String StaticSettings: childSettingMap.keySet()){
                  if(childSettingMap.get(StaticSettings).Attribute_Name__c.contains('person.eidVName')) {
                     person.eidVName =childSettingMap.get(StaticSettings).Attribute_Value__c;
                     system.debug('userReference====' +person.eidVName);
                  }
               //   if(childSettingMap.get(StaticSettings).Attribute_Name__c.contains('person.eidVVersion')) {
               //     person.eidVVersion=childSettingMap.get(StaticSettings).Attribute_Value__c;
               //    }
                  if(childSettingMap.get(StaticSettings).Attribute_Name__c.contains('person.userReference')) {
                     person.userReference=childSettingMap.get(StaticSettings).Attribute_Value__c;
                  }

                  if(childSettingMap.get(StaticSettings).Attribute_Name__c.contains('personRequest.riskInformDefName')) {
                     person.riskInformDefName=childSettingMap.get(StaticSettings).Attribute_Value__c;
                     system.debug('riskinform===' +person.riskInformDefName);
                     system.debug('riskinform1===' +childSettingMap.get(StaticSettings).Attribute_Value__c);

                  }
                
               }

                  GC_OCA_IDCheck_RequestWrapper wrapper = new GC_OCA_IDCheck_RequestWrapper();
                  wrapper.permissiblePurpose = permissiblePurpose;
                  wrapper.personRequest = person;
                  wrapper.transactionId = ocaData.name;
                   /*for(String StaticSettings: childSettingMap.keySet()){
                    if(childSettingMap.get(StaticSettings).Attribute_Name__c.contains('wrapper.transactionId')) {
                        wrapper.transactionId=childSettingMap.get(StaticSettings).Attribute_Value__c;
                           system.debug('wrapper.transactionId====' +wrapper.transactionId);
                        }
                  }*/
                  return JSON.serialize(wrapper);
               }

               public class PermissiblePurpose {
                  public String GLB;
                  public String DPPA;
                  public String VOTER;
               }

               public class GC_OCA_IDCheck_RequestWrapper {
                  public String transactionId;
                  public PermissiblePurpose permissiblePurpose;
                  public PersonRequest personRequest;
               }
               public class PersonRequest {
                  public String eidVName;
                  // public String eidVVersion;
                  public String userReference;
                  public Criteria criteria;
                  public String riskInformDefName;	
               }

               public class Criteria {
                  public String firstName;
                  public String lastName;
                  public String middleName;
                  public BirthDate birthDate;
                  public String ssn;
                  public String driversLicense;
                  public String street;
                  public String city;
                  public String state;
                  public String zipCode;
                  public String phoneNumber;
                  public String npiNumber;
               }

               public class BirthDate {
                  public String day;
                  public String month;
                  public String year;
               }

               public class Status {
                  public String statusCode;
                  public String subStatusCode;
               }
               /**public class responseWrapper {
                  public String transactionId;
                  public Status status;
                  public Integer entityCount;
                  public List < EntitiesWithMaxScore > entitiesWithMaxScore;
               }*/
               public class EntitiesWithMaxScore {
                  public String entityIdentifier;
                  public String recordNumber;
                  public String totalScore;
               }

               public static GC_OCA_ClearIDCallout.responseWrapper parse(String json) {
                  return (GC_OCA_ClearIDCallout.responseWrapper) System.JSON.deserialize(json, GC_OCA_ClearIDCallout.responseWrapper.class);
            }
          /*  public static responseWrapper checkStatusCode(responseWrapper response){
             
               if (response.status.statusCode == '200'  && response.entityCount == '0'){
                  system.debug('111response'+response);
                  return response;
               } else if(response.status.statusCode == '200'  && response.entityCount >='1') {
                  system.debug('222response'+response);
                  return response ;
               }
               system.debug('@@response'+response);
               return response;
              
            }*/
             
         }