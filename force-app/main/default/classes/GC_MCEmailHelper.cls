/*
*********************************************************
Apex Class Name    : GC_MCEmailHelper
Created Date       : September 11, 2025
@description       : Helper class for sending emails through Marketing Cloud API
@author            : Karl Houseknecht
Modification Log:
Ver   Date         Author                   Modification
1.0   09-11-2025   Karl Houseknecht         Initial Version
2.0   01-06-2026   Karl Houseknecht         Secondary Related Record Functionality
*********************************************************
*/
public with sharing class GC_MCEmailHelper {
    
    /*
    *********************************************************
    @Method Name    : sendEmail
    @author         : Karl Houseknecht
    @description    : Initiates the email send process by creating MC_Email__e events.
                      called from GC_MCEmailFlowHandler.sendEmail() or directly from Apex
    @param          : emailInfos - The information about an email including:
                      metadata template name
                      contact id
                      related record id
                      programmatic source of the send
    @return         : void
    ********************************************************
    */
    public static List<Database.SaveResult> sendEmail(List<GC_MCEmailFlowHandler.EmailInfo> emailInfos){
        //create and publish platform events to start the process
        list<Database.SaveResult> results;

        try{
            List<MC_Email__e> events = new List<MC_Email__e>();
            
            for(GC_MCEmailFlowHandler.EmailInfo info : emailInfos){
                MC_Email__e event = new MC_Email__e();
                event.Contact_Key__c = info.contactId;
                event.Record_Id__c = info.relatedRecordId;
                event.Secondary_Record_Id__c = info.secondaryRelatedRecordId;
                event.Template_Name__c = info.templateName;
                event.Source__c = info.source;
                events.add(event);
            }
            
            if(events.size() != 0){
                results = EventBus.publish(events);
            }
        }
        catch(Exception ex){
            //TODO: log error
            //ExceptionLogger.Log('GC_MCEmailHelper', 'sendEmail', ex);
        }

        return results;
    }
    
    /*
    *********************************************************
    @Method Name    : createEmailRecords
    @author         : Karl Houseknecht
    @description    : Creates the MC_Email_Message__c records that log and trigger the send of API calls to Marketing Cloud.
                      Called by GC_MCEmailPEFlowHandler.handleMCEmailPlatformEvent()
    @param          : event - Platform Event that is published by the initial sendEmail() method.
                      There will only be one platform event at a time because it is handled by a Flow
    @return         : void
    ********************************************************
    */
    public static void createEmailRecords(MC_Email__e event){   
        try{

            GC_MC_Email_Template__mdt template = getEmailTemplate(event.Template_Name__c);
            sObject record = getRelatedObjectData(event.Record_Id__c, true, template);
            sObject secondaryRecord;

            if(string.isNotBlank(event.Secondary_Record_Id__c)){
                secondaryRecord = getRelatedObjectData(event.Secondary_Record_Id__c, false, template);
            } 

            string data = createDataJSON(record, secondaryRecord, template);
            
            MC_Email_Message__c message = new MC_Email_Message__c();
            message.ContactKey__c = event.Contact_Key__c;
            message.Data__c = data;

            //ensuring that test coverage is 100% in prod by executing the non-prod configuration unconditionally.  
            //Coverage will be 99% in sandboxes, since production configuration doesn't execute there.
            message.EventDefinitionKey__c = template.EventDefinitionKeyDev__c;
            Boolean isSandbox = [SELECT IsSandbox FROM Organization AS SYSTEM LIMIT 1].isSandbox;
            if(!isSandbox){
                message.EventDefinitionKey__c = template.EventDefinitionKey__c;
            }
            
            message.Template_Name__c = event.Template_Name__c;
            message.Record_Id__c = event.Record_Id__c;
            message.Secondary_Record_Id__c = event.Secondary_Record_Id__c;
            message.Source__c = event.Source__c;
            message.Sending_User__c = event.createdbyid;
            message.EventUuid__c = event.eventuuid;
        
            insert as system message;
       }
       catch(Exception ex){
            system.debug('CER:' + ex.getMessage() + ex.getStackTraceString());
       }
		
    }
    
    /*
    *********************************************************
    @Method Name    : getEmailTemplate
    @author         : Karl Houseknecht
    @description    : Gets the definition of the email related object and fields from custom metadata
    @param          : templateName - the GC_MC_Email_Template__mdt.Template_Name__c
    @return         : GC_MC_Email_Template__mdt - record and related GC_MC_Email_Template_Field__mdt records
    ********************************************************
    */
    @testVisible
    private static GC_MC_Email_Template__mdt getEmailTemplate(string templateName){
        return [select id, developername, EventDefinitionKey__c, EventDefinitionKeyDev__c, RelatedTo_Object_Name__c, Secondary_RelatedTo_Object_Name__c,
        (select id, RelatedTo__c, Field_API_Name__c, Field_Payload_Name__c from GC_MC_Email_Template_Field__r) 
        from GC_MC_Email_Template__mdt
        where developername = :templateName WITH SYSTEM_MODE limit 1];  
    }
    
    /*
    *********************************************************
    @Method Name    : getRelatedObjectData
    @author         : Karl Houseknecht
    @description    : Gets a generic sObject record with the data to merge into the email
                      called by createEmailRecords()
    @param          : recordId - the record id of the record related to the email
    @param          : isPrimaryRecord - denotes which record should be queried for data
    @param          : template - the custom metadata definition of the related record fields
    @return         : GC_MC_Email_Template__mdt - record and related GC_MC_Email_Template_Field__mdt records
    ********************************************************
    */
    private static sObject getRelatedObjectData(Id recordId, boolean isPrimaryRecord, GC_MC_Email_Template__mdt template){
        
        //construct SOQL
        string query = 'select id';

        Set<string> fieldNames = new Set<string>();

        //ensuring that field names are only represented once in the query or we get an error
        //by adding field names to a set variable
        for(GC_MC_Email_Template_Field__mdt field : template.GC_MC_Email_Template_Field__r){
            //only add the fields to the query that pertain to the object record in question
            //ie - only add primary related fields if this is the primary record, and secondary related fields if secondary record
            if((string.isNotEmpty(field.Field_API_Name__c) && !field.Field_API_Name__c.equalsIgnoreCase('id')) && 
            ((isPrimaryRecord && field.RelatedTo__c == 'Primary') || (!isPrimaryRecord && field.RelatedTo__c == 'Secondary'))){
                fieldNames.add(field.Field_API_Name__c.toLowerCase()); 
            }
        }
        
        for(string fieldName : fieldNames){
            query += ', ';
            query += fieldName; 
        }
        
        query += ' from ';

        //query the appropriate object name for primary or secondary related record
        if(isPrimaryRecord){
            query += template.RelatedTo_Object_Name__c;
        }
        else{
            query += template.Secondary_RelatedTo_Object_Name__c;
        }

        query += ' where id = :recordId LIMIT 1';
        
        NoSharingQuery noShare = new NoSharingQuery();
        sObject record = noShare.query(query, recordId)[0];
        
        return record;
    }
    
    /*
    *********************************************************
    @Method Name    : createDataJSON
    @author         : Karl Houseknecht
    @description    : JSON representing the data structure to pass to the API call
                      called by createEmailRecords()
    @param          : record - sObject data to merge into the JSON
    @param          : secondaryRecord - secondary sObject data to merge into the JSON
    @param          : template - the custom metadata definition of the related record fields
    @return         : string - JSON - e.g. {"numberEmployees":1000,"accountName":"Edge Communications","firstName":"Sean"}
    ********************************************************
    */
    private static string createDataJSON(sObject record, sObject secondaryRecord, GC_MC_Email_Template__mdt template){
        string result;
        
        Map<string, object> values = new Map<string, object>();
        
        for(GC_MC_Email_Template_Field__mdt field : template.GC_MC_Email_Template_Field__r){
            if(field.RelatedTo__c == 'Primary'){
                values.put(field.Field_Payload_Name__c, getFieldValue(field.Field_API_Name__c, record));
            }
            else if(secondaryRecord != null && field.RelatedTo__c == 'Secondary'){
                values.put(field.Field_Payload_Name__c, getFieldValue(field.Field_API_Name__c, secondaryRecord));
            }
        }
        
        result = JSON.serialize(values);
        
        return result;
    }
    
    /*
    *********************************************************
    @Method Name    : getFieldValue
    @author         : Karl Houseknecht
    @description    : Gets the data value of a given field in the record
                      called by createDataJSON()
    @param          : fieldName - the name of the field to get the value of 
    @param          : record - sObject record to get values from
    @return         : Object - data value of the field
    ********************************************************
    */
    @testVisible
    private static Object getFieldValue(string fieldName, sObject record){
        Object result;

        try{
            List<string> parts = fieldName.split('\\.');
        
            for(string part : parts){
                if(part == parts[parts.size() - 1]){
                    result = record.get(part);
                } 
                else{
                    record = record.getSObject(part);
                }
            }
        }
        catch(exception ex){
            //added because record.get(part) was de-referencing a null object
            //this can happen when a parent record is null
            //let this fail silently and return result = null;
        }
        
        return result;
    }

    /*
    *********************************************************
    @Method Name    : startEmailJourney
    @author         : Karl Houseknecht
    @description    : Orchestrates the call to the Marketing Cloud API and records the results to the email message record.
                      called by GC_MCEmailCalloutHandler.startEmailJourney()
    @param          : mcEmailMessageId - record id of an MC_Email_Message__c record
    @return         : void
    ********************************************************
    */
    @future(callout=true)
    public static void startEmailJourney(Id mcEmailMessageId){
        EventResponse response;
        MC_Email_Message__c record;
        
        try{
            record = [select id, 
                      EventUuid__c, 
                      EventDefinitionKey__c, 
                      EventInstanceId__c,
                      ContactKey__c,
                      Data__c,
                      Error_Message__c,
                      Error_Code__c,
                      Attempts__c,
                      Last_Attempt_Date__c
                      from MC_Email_Message__c
                      where id = :mcEmailMessageId WITH SYSTEM_MODE LIMIT 1];
            
            record.Attempts__c += 1;
        	record.Last_Attempt_Date__c = datetime.now();
            
            response = callMCEventsAPI(record);
            
            if(response != null && response.statusCode == 201){
                record.EventInstanceId__c = response.eventInstanceId;
                record.Error_Code__c = '';
                record.Error_Message__c = '';
            }
            else if(response != null && response.statusCode != 201){
                record.Error_Code__c = string.valueOf(response.errorcode);
                record.Error_Message__c = response.message;
            }
        }
        catch(Exception ex){
            //TODO: log error
            if(record != null){
                record.Error_Code__c = '500';
                record.Error_Message__c = ex.getMessage();
            }
        }
        finally{
            if(record != null){
                update as system record;
            }
        }
    }
    
    /*
    *********************************************************
    Apex Class Name    : GC_MCEmailHelper.ExceptionInfo
    @description       : Response for the Marketing Cloud API
    *********************************************************
    */
    public class EventResponse{
        public String eventInstanceId;
        public String message;
        public Integer errorcode;
        public string documentation;
        public integer statusCode;
    }
    
    /*
    *********************************************************
    @Method Name    : callMCEventsAPI
    @author         : Karl Houseknecht
    @description    : The actual call to the Marketing Cloud APIs.
                      called by startEmailJourney()
    @param          : record - MC_Email_Message__c record containing data and to be updated with results.
    @return         : EventResponse - details of the success or failure of the callout
    ********************************************************
    */
    private static EventResponse callMCEventsAPI(MC_Email_Message__c record){
        EventResponse result;

        //create JSON body
        Map<string, object> data = (Map<string, object>)JSON.deserializeUntyped(record.Data__c);
        Map<string, object> body = new Map<string, object>();

        //if we are in a sandbox, append "FPD_DEV" to the ContactKey
        Boolean isSandbox = [SELECT IsSandbox FROM Organization AS SYSTEM LIMIT 1].isSandbox;
        string contactKey = record.ContactKey__c;
        string endPoint = 'callout:MC_EMAIL_API';

        if(isSandbox){
            contactKey += 'FPD_DEV';
            endPoint = 'callout:MC_EMAIL_API_DEV';
        }

        //SubscriberKey is required by MC in the data extension of the call.  It is a duplicate of the ContactKey value
        data.put('SubscriberKey', contactKey);

        //Added a value to uniquely identify a call instead of relying on the recordId which will not be unique.
        //This value will need to be configured in every journey in MC
        data.put('Send_Instance', UUID.randomUUID().toString());

        body.put('ContactKey', contactKey);
        body.put('EventDefinitionKey', record.EventDefinitionKey__c);
        body.put('Data', data);
        
        HTTP http = new HTTP();
		HttpRequest request = new HttpRequest();
                
        //the Named Credential contains the auth token call in the external credential configuration.  
        //No need for two callouts.
        request.setEndpoint(endPoint);   
        request.setMethod('POST');
		request.setHeader('Content-Type', 'application/json');
        request.setBody(JSON.serialize(body));
        
        HttpResponse response = http.send(request);
        result = (EventResponse)JSON.deserialize(response.getBody(), EventResponse.class);
        result.statusCode = response.getStatusCode();

        return result;
    }

    private without sharing class NoSharingQuery{
        private List<SObject> query(string query, Id recordId){
            return database.query(query, AccessLevel.SYSTEM_MODE);
        }
    }
    
}