public with sharing class LDS_CallCenterConsole_AppController {
    
    public class MetaDataWrapper{
        //Set return variables for field information
        @AuraEnabled
        public String fieldDefaultValue;
        @AuraEnabled
        public Boolean fieldRequired;
        @AuraEnabled
        public Boolean fieldDisabled;        
    }
    
    public class OpenCaseWrapper{
        @AuraEnabled
        public String returnMessage;
        @AuraEnabled
        public Boolean caseExists;
        @AuraEnabled
        public Id caseId;
    }
    
    public class PicklistWrapper{
        @AuraEnabled
        public Map<String, List<String>> pickListMap;
        @AuraEnabled
        public String parentFieldLabel;
        @AuraEnabled
        public String childFieldLabel;      
    }
    
    public class PicklistEntryWrapper{
        public String active;
        public String defaultValue;
        public String label;
        public String value;
        public String validFor;
        
    }
    
    Public class WrapperForStorage{  
        @AuraEnabled Public List<Account> acntsLst {get;set;}  
        @AuraEnabled Public List<Contact> cntsLst {get;set;} 
        @AuraEnabled Public List<Contact> cntsPhoneLst {get; set;}
        @AuraEnabled Public Integer actsSize {get;set;}  
        @AuraEnabled Public Integer cntsSize {get;set;} 
        @AuraEnabled Public Integer cntsPhoneSize {get; set;}  
        Public WrapperForStorage(){}    
    }    
    
    public static String decimalToBinary(Integer val) {
        String bits = '';
        while (val > 0) {
            Integer remainder = Math.mod(val, 2);
            val = Integer.valueOf(Math.floor(val / 2));
            bits = String.valueOf(remainder) + bits;
        }
        return bits;
    }
    
    public static String base64ToBits(String validFor) {
        if (String.isEmpty(validFor)) return '';
        
        String validForBits = '';
        
        for (Integer i = 0; i < validFor.length(); i++) {
            String thisChar = validFor.mid(i, 1);
            Integer val = base64Chars.indexOf(thisChar);
            String bits = decimalToBinary(val).leftPad(6, '0');
            validForBits += bits;
        }
        
        return validForBits;
    }
    
    private static final String base64Chars = '' +
        'ABCDEFGHIJKLMNOPQRSTUVWXYZ' +
        'abcdefghijklmnopqrstuvwxyz' +
        '0123456789+/';
    
    //Retrieve Meta Data Type data for field information
    @AuraEnabled
    public static MetaDataWrapper getMetaData(string attributeID){
        System.debug('Field ID: '+attributeID);
        MetaDataWrapper mdw = new MetaDataWrapper();
        
        //Query the Meta Data Type using the provided field name
        FPD_Call_Center_Setting__mdt mdtCallCenterSettings = [SELECT Id, Default_Value__c, Required__c, Disabled__c, DeveloperName, Record_Type__c, Object__c FROM FPD_Call_Center_Setting__mdt where DeveloperName=:attributeID WITH USER_MODE];
        
        mdw.fieldDefaultValue = mdtCallCenterSettings.Default_Value__c;
        mdw.fieldRequired = mdtCallCenterSettings.Required__c;
        mdw.fieldDisabled = mdtCallCenterSettings.Disabled__c;
        return mdw;
    }
    
    @AuraEnabled
    public static Map<String, String> getQuickText(string comObject) {
        // Checking with Object and Type
        list<FPD_Call_Center_Setting__mdt> lst=[select id,Quick_Text_Name__c,Quick_Text_Value__c, object__c from FPD_Call_Center_Setting__mdt where Type__c ='Quick Text' WITH USER_MODE ORDER BY Quick_Text_Name__c ASC];
        Map<String, String> mapOfKeysAndValues = new Map<String, String>();
        for (FPD_Call_Center_Setting__mdt f:lst){
            if(f.Object__c != NULL && f.Object__c.split(',').contains(comObject)) {
                mapOfKeysAndValues.put(f.Quick_Text_Name__c, f.Quick_Text_Value__c);    
            }            
        }
        system.debug('### mapOfKeysAndValues '+mapOfKeysAndValues);
        return mapOfKeysAndValues;
    }
    
    // Checking if the Account is having the Collection Case or not IF YES returning the Id of that Collection Case
    @AuraEnabled
    public static OpenCaseWrapper checkCollectionCase(id IdVal) {
        system.debug('Acct ID: ' + IdVal);
        OpenCaseWrapper ocw = new OpenCaseWrapper();
        Integer temp = 0;
        String msg = Label.FPD_CallCenterCon_Collectioncase_Doesnot_Exist_Error;
        List<FPD_Call_Center_Setting__mdt> lstOfCollectionMdt = [SELECT Id, Profile_Names__c, Case_Types__c FROM FPD_Call_Center_Setting__mdt WHERE DeveloperName='Collection_CaseWrap_Up' WITH USER_MODE];
        if(!lstOfCollectionMdt.isEmpty()) {
            List<String> lstOfCaseTypes = (lstOfCollectionMdt[0].Case_Types__c).split(',');
            List<Account> lstOfAcc=[select id, (select id from Cases where type=:lstOfCaseTypes AND status='Open')  from account where id=: IdVal WITH USER_MODE];
            if(!lstOfAcc.isEmpty() && lstOfAcc[0].Cases.size() > 0) {
                ocw.caseId=lstOfAcc[0].Cases[0].id;
                ocw.caseExists = true;
            } else {
                ocw.returnMessage = msg;
                ocw.caseExists = false;
            }
            return ocw;
        }
        return null;
    }
    
    // Method to insert record in to Task Object - SM
    @AuraEnabled
    public static String sendTaskRequest(Id ID, String typeTask,DateTime WrapUpStart,String Subject,List<String> CallAttempt, String RequestedBy, String ColConOut, String CallWrapUpType, String CallStatus, String FirstCategory, String FirstReason, String Comments){
        Task t = new Task();
        list<sObject> accCheck = AccessControllUtil.AccessCheck(ID);
        if(typeTask == 'Collections Call Wrap-Up'){
            if(accCheck.size() >0){
                OpenCaseWrapper retVal = checkCollectionCase(accCheck[0].Id);
                if(retVal.caseExists == false) {
                    return retVal.returnMessage;
                } else {
                    String multiSelectRec='';
                    t.WhatId = retVal.caseId;
                    //t.RecordTypeId = [Select Id,SobjectType,Name From RecordType Where Name =:typeTask and SobjectType ='Task' WITH USER_MODE limit 1].Id;
                    t.RecordTypeId = Schema.SObjectType.Task.getRecordTypeInfosByName().get(typeTask).getRecordTypeId();
                    if(!CallAttempt.isEmpty()) {
                        for(string rec :CallAttempt) {
                            multiSelectRec+=rec+';';
                        }
                        t.Call_Attempt_Type__c = multiSelectRec.right(multiSelectRec.length());
                    }
                    t.Collection_Contact_Outcome__c = ColConOut;
                    t.Call_Status__c = CallStatus;
                }
            }                
        }
        
        if(typeTask == 'Customer Service Call Wrap Up'){
            if(accCheck.size() >0){ t.WhatId = accCheck[0].Id;}
            t.Wrap_Up_Start__c = WrapUpStart;
            t.Requested_By__c = RequestedBy;
            t.Call_Wrap_up_Type__c = CallWrapUpType;
            t.Primary_Category__c = FirstCategory;
            t.Primary_Reason__c = FirstReason;
            //t.RecordTypeId = [Select Id,SobjectType,Name From RecordType Where Name =:typeTask and SobjectType ='Task' WITH USER_MODE limit 1].Id;
            t.RecordTypeId = Schema.SObjectType.Task.getRecordTypeInfosByName().get(typeTask).getRecordTypeId();
        }
        
        if(typeTask != ''){
            t.Subject = Subject;
            t.Description = Comments;
            t.ActivityDate = System.today();
            t.Priority = 'Normal';
            t.Status = 'Completed';
            t.FPD_Call_Center_Console_Generated__c = true;
            if(Schema.sObjectType.Task.isCreateable()) insert as user t;
        }
        return String.ValueOf (t.Id);
    }
    
    //Method to retrieve the values for dependent picklist in an object - SM
    @AuraEnabled 
    public static PicklistWrapper getPicklistItems(string ObjectName, string parentField, string childField){
        
        Map<String,List<String>> pickListMap = new Map<String,List<String>>();
        PicklistWrapper pw = new PicklistWrapper();
        pw.pickListMap = pickListMap;
        
        //Check for null values
        if (Schema.getGlobalDescribe().get(ObjectName) ==null || String.isBlank(parentField)){
            System.debug('### Here Returning');
            return pw;
        }
        System.debug('### Object Data: '+Schema.getGlobalDescribe().get(ObjectName));
        Schema.sObjectType objType = Schema.getGlobalDescribe().get(ObjectName).newSObject().getSObjectType();
        
        //Create a Case object field map
        Map<String, Schema.SObjectField> objFieldMap = objType.getDescribe().fields.getMap();
        
        //Retrieve picklist values for standard picklists without dependencies
        if (String.isBlank(ChildField)){
            if (parentField=='Wrap_Up_Start__c'){
                pw.parentFieldLabel = objFieldMap.get(parentField).getDescribe().getLabel();//return the field label from salesforce 
            }else{
                List<String> controllingValues = new List<String>(); 
                for (Schema.PicklistEntry ple : objFieldMap.get(parentField).getDescribe().getPicklistValues()) {
                    pickListMap.put(ple.getLabel(), new List<String>());
                    controllingValues.add(ple.getLabel());
                }
                
                pw.pickListMap = pickListMap;//return picklist values to the component controller
                pw.parentFieldLabel = objFieldMap.get(parentField).getDescribe().getLabel();//return the field label from salesforce
            }          
        }
        
        //Retrieve picklist values for picklists with dependencies
        if (!String.isBlank(ChildField)){
            if (!objFieldMap.containsKey(parentField) || !objFieldMap.containsKey(childField)){
                System.debug('### Here Returning 2');
                return pw;     
            }
            System.debug('### Parent Key: '+objFieldMap.containsKey(parentField));
            System.debug('### Child Key: '+objFieldMap.containsKey(childField));
            
            List<PicklistEntryWrapper> depEntries = (List<PicklistEntryWrapper>)JSON.deserialize(JSON.serialize(objFieldMap.get(ChildField).getDescribe().getPicklistValues()), List<PicklistEntryWrapper>.class);
            List<String> controllingValues = new List<String>();
            System.debug('### Dep Pick List Data: '+depEntries);
            
            for (Schema.PicklistEntry ple : objFieldMap.get(parentField).getDescribe().getPicklistValues()) {
                pickListMap.put(ple.getLabel(), new List<String>());
                controllingValues.add(ple.getLabel());//Add picklist values for the controlling field
            }
            
            for (PicklistEntryWrapper plew : depEntries) {
                String validForBits = base64ToBits(plew.validFor);
                for (Integer i = 0; i < validForBits.length(); i++) {
                    String bit = validForBits.mid(i, 1);
                    if (bit == '1') {
                        pickListMap.get(controllingValues.get(i)).add(plew.label);//Add values for the dependant field and keys to the corresponding controlling fields
                    }
                }
            }
            
            pw.pickListMap = pickListMap; //return picklist values to the component controller
            pw.parentFieldLabel = objFieldMap.get(parentField).getDescribe().getLabel();//return the parent field label from salesforce
            pw.childFieldLabel = objFieldMap.get(childField).getDescribe().getLabel();//return the child field label from salesforce
        }
        
        System.debug('### pw '+pw);
        return pw;
    }   
    
    //Method to check the profile access as CS Wrap up should be available to specific profiles - SM
    @AuraEnabled
    public static boolean checkProfile() {
        Id profileId = UserInfo.getProfileId();
        Profile prof = [SELECT Id, name from Profile where id=:profileId WITH USER_MODE][0];
        /*String profNames = Label.FPD_CallCenterCon_CS_Wrap_Up_Profiles;//Custom label with allowed profiles for the CS Call Wrap Up creation component
		if(!String.isEmpty(profNames)) {
		List<String> lstOfProfName = profNames.split(',');
		if(lstOfProfName.contains(prof.name)) {
		return true;
		}  
		} */
        
        String profileNames = [SELECT Profile_Names__c FROM FPD_Call_Center_Setting__mdt WHERE DeveloperName='CS_Call_Wrap_Up' WITH USER_MODE].Profile_Names__c;
        if(!String.isEmpty(profileNames)) {
            List<String> profiles = profileNames.split(',');
            if(profiles.contains(prof.Name)){
                return true;
            }
        }
        return false;
    }
    
    @AuraEnabled
    public static boolean Wait() {
        Long startingTime = System.now().getTime(); // Num milliseconds since Jan 1 1970
        Integer delayInMilliseconds = 1000; // 1-second delay
        while (System.now().getTime() - startingTime < delayInMilliseconds)  {
            // Do nothing until desired delay has passed
        }
        return true;
    }
    
    // Method to retrieve DateTime 
    @AuraEnabled
    public static DateTime getDateTime(String caseType){
        Date targetDate;
        if (caseType=='Buyout'){
            targetDate = Date.today();            
        }
        if (caseType=='Contract Modification'){
            targetDate = Date.today()+7;            
        }
        Time targetTime = Time.newInstance(12, 0, 0, 0);//Sets time at 12 noon
        Datetime targetDatetime = Datetime.newInstance(targetDate, targetTime);//Combines Date and Time for Date Time fields.
        
        return targetDatetime;
        
    }
    // The below will utilize SOSL search for custom global search component - SM 07/24
    @AuraEnabled  
    Public static WrapperForStorage getSearchRelated(String searchName){
        WrapperForStorage wrperObj = new WrapperForStorage();  
        if(searchName != null && searchName != ' ') {   
            String searchStr1 = searchName+'*';
            // builiding two SOSL Queries - One for phone fields and other for remaining fields  
            String searchQuery = 'FIND \'' + String.escapeSingleQuotes(searchName) + '\'  IN ALL FIELDS RETURNING Contact(Id,Name,Contact.Account.Name,Email,MobilePhone,Phone),Account(Id,Name,CCAN__c,Account_AR_City__c,Account_AR_State__c) WITH USER_MODE';  
            list<list<Sobject>> totalResults = search.query(searchQuery);  
            String searchQuery1 = 'FIND \'' + String.escapeSingleQuotes(searchName) + '\'  IN PHONE FIELDS RETURNING Contact(MobilePhone) WITH USER_MODE'; 
            list<list<Sobject>> totalResults1 = search.query(searchQuery1);
            Contact[] conList = (Contact[])totalResults[0];   
            Account[] accList = (Account[])totalResults[1];
            Contact[] conPhnList = (Contact[])totalResults1[0];
            wrperObj.acntsLst = accList;  
            wrperObj.cntsLst = conList;
            wrperObj.cntsPhoneLst = conPhnList;
            wrperObj.actsSize = accList.size();  
            wrperObj.cntsSize = conList.size();
            wrperObj.cntsPhoneSize = conPhnList.size(); 
        }
        return wrperObj;           
    }
    //Added for Send email starts
    @AuraEnabled
    public static EmailTemplateWrapperClass emailTemplateRetrieval() {
        //Emailtemplate em = [Select id, body, HtmlValue, name, subject from Emailtemplate where Name =:emailTemplateName][0]; 
        EmailTemplateWrapperClass rec = new EmailTemplateWrapperClass();
        //rec.body = em.Body;
        rec.fromAddress = UserInfo.getUserEmail();
        rec.bccAddress = UserInfo.getUserEmail();
        //rec.subject = em.Subject;        
        return rec;
    }
    
    @AuraEnabled
    public static void method1() {
        System.debug('### callled');
    }
    
    
    @AuraEnabled
    public static boolean sendEmailMethod(String toAddress, boolean sendMeCopy, String emailBody, String emailSubject, String accountId) {
        System.debug('### sendEmailMethod Started');
        System.debug('### toAddress '+toAddress);
        System.debug('### sendMeCopy '+sendMeCopy);
        System.debug('### emailBody '+emailBody);
        System.debug('### emailSubject '+emailSubject);
        System.debug('### toAddress.split'+toAddress.split(';'));
        
        for(String emailRec : toAddress.split(';')) {
            Boolean chkEmail = checkEmail(emailRec.trim());
            if(!chkEmail) {
                return chkEmail;
            }
        }
        
        Messaging.SingleEmailMessage em = new Messaging.SingleEmailMessage();
        List<Account> lstOfAcc = new List<Account>();
        lstOfAcc = [SELECT id, name from account where id=:accountId WITH USER_MODE];
        System.debug('### lstOfAcc '+lstOfAcc);
        if(!lstOfAcc.isEmpty()) {
            System.debug('### emailBody '+emailBody);
            emailBody = emailBody.replace('{!Account.Name}',lstOfAcc[0].name);
            System.debug('### emailBody 1 '+emailBody);
        }
        String temp = emailBody;
        em.setPlainTextBody(temp);
        em.setSubject(emailSubject);
        em.setToAddresses(toAddress.split(';'));
        System.debug('### em '+em);
        if(sendMeCopy) {
            em.setBccAddresses(new List<String>{UserInfo.getUserEmail()});
        }
        System.debug('### em '+em);
        
        Messaging.SendEmailResult[] results = Messaging.sendEmail(new List<Messaging.Email> {em});
        if (results[0].success) {
            System.debug('The email was sent successfully.');
        } else {
            System.debug('The email failed to send: ' + results[0].errors[0].message);
        }
        return true;
        
    }
    //SP
    @AuraEnabled
    public static Map<String, emailTemplate> getEmailTemplatesData(){
        Map<String, emailTemplate> emailTemplates = new Map<String, emailTemplate>([select Id, DeveloperName, Name, Body, Subject from EmailTemplate where Folder.DeveloperName = 'FPD_Call_Center_Console'ORDER BY Name ASC]);
        return emailTemplates;
    }
    @AuraEnabled
    public static String getEmailTemplateBodyData(String emailBody, String recordId){
        String fields = '';
        string objectName = '';
        Map<String, string> mergeFiledTofiledMap = new Map<String, string>();
        if(emailBody.contains('}') && String.isnotBlank(recordId)){
            for(string body:emailBody.split('}')){
                system.debug('body is:'+body);
                if(body.contains('!') && body.contains('.')){
                    string mergeField = body.substringafter('!');//Account.Name
                    
                    String fieldName = mergeField.substringAfter('.');
                    fields = fields + fieldName + ',';//Name
                    System.debug('field Name:'+fieldName);
                    objectName = mergeField.substringBefore('.');//Account
                    System.debug('Object Name:'+objectName);
                    body = body + '}';//Adding closing curly bracket back to the body which is removed by split method.
                    System.debug('body before map:'+body);
                    string mergeFieldText = body.substring(body.indexOf('{'), body.indexOf('}')+1);
                    System.debug('merge Field before map:'+mergeFieldText);
                    mergeFiledTofiledMap.put(mergeFieldText, fieldName);//{!Account.Name} => Name
                    
                }
            }
            if(fields.contains(',')){
                fields = fields.removeEnd(',');
            }
            
            String query = 'Select '+String.escapeSingleQuotes(fields)+' from '+String.escapeSingleQuotes(objectName)+' Where Id=:recordId WITH USER_MODE LIMIT 1';
            
            sObject rec = database.query(query);
            
            for(String mergeField:mergeFiledTofiledMap.keySet()){
                
                string fieldName = mergeFiledTofiledMap.get(mergeField);
                
                String fieldValue = (String)rec.get(fieldName);
                
                if(fieldValue != null){
                    emailBody = emailBody.replace(mergeField,fieldValue);
                }else{
                    emailBody = emailBody.replace(mergeField,'');
                }
                
            }
        }
        System.debug('Final output:'+emailBody);
        
        return emailBody;
    }
    
    @AuraEnabled
    public static EmailSignatureWrapper getEmailSign(){
        EmailSignatureWrapper signature = new EmailSignatureWrapper();
        List<FPD_Call_Center_Setting__mdt> lstOfCollectionMdt = [SELECT Id, Toll_Free__c, Direct_Line__c, Fax__c FROM FPD_Call_Center_Setting__mdt WHERE DeveloperName='Collection_CaseWrap_Up' WITH USER_MODE];        
        User currentUser = [SELECT Id, Name, Title, Email FROM User WHERE Id=: UserInfo.getUserId() WITH USER_MODE LIMIT 1];
        
        signature.Title = currentUser.title;
        signature.Name = currentUser.Name;
        signature.tollfree = lstOfCollectionMdt[0].Toll_Free__c;
        signature.Email = currentUser.Email;
        signature.DirectLine = lstOfCollectionMdt[0].Direct_Line__c;
        signature.Fax = lstOfCollectionMdt[0].Fax__c;
        return signature;
    }
    
    public class EmailSignatureWrapper{
        @AuraEnabled
        public String Title;
        @AuraEnabled
        public String Name;
        @AuraEnabled
        public String tollfree;
        @AuraEnabled
        public String Email;
        @AuraEnabled
        public String DirectLine;
        @AuraEnabled
        public String Fax;
    }
    //SP
    public class EmailTemplateWrapperClass {
        @AuraEnabled
        public String body;
        @AuraEnabled
        public String fromAddress;
        @AuraEnabled
        public String bccAddress;
        @AuraEnabled
        public String subject;
        
    }
    
    public static Boolean checkEmail (String semail) {
        String InputString = semail;
        String emailRegex = '([a-zA-Z0-9_\\-\\.]+)@((\\[a-z]{1,3}\\.[a-z]{1,3}\\.[a-z]{1,3}\\.)|(([a-zA-Z0-9\\-]+\\.)+))([a-zA-Z]{2,4}|[0-9]{1,3})';
        Pattern MyPattern = Pattern.compile(emailRegex);
        
        // Then instantiate a new Matcher object "MyMatcher"
        Matcher MyMatcher = MyPattern.matcher(InputString);
        
        if (!MyMatcher.matches()) {
            return FALSE;
        }
        else {
            return TRUE;
        }
    } //end email check
    
    //Added for Send email ends
    
    //Contact Component Code
    @AuraEnabled
    public static list<Contact> getRelatedContacts(Id accountId) // This method is used to query for the required fieldss from the Contact.
    {
        List<Contact> conList=new List<Contact>();
        if(accountId.getSobjectType() == Account.sObjectType){ // Querying the required fields from Contacts within the Account ID in the line below.
            conList = [SELECT Id, AccountId, Name, FirstName, LastName, Role__c, Email, MobilePhone FROM Contact WHERE accountId =: accountId WITH USER_MODE order by Name asc];
        }
        system.debug('contacts list:'+conList);
     	return conList;
    }
    @AuraEnabled 
    public static Map<String, String> getRolePickList(){ // This method is to display the picklist values for 'Role' field when editing or creating a Contact.
        Map<String, String> options = new Map<String, String>();
        Schema.DescribeFieldResult fieldResult = Contact.Role__c.getDescribe();
        List<Schema.PicklistEntry> pList = fieldResult.getPicklistValues();
        for (Schema.PicklistEntry p: pList) {
            options.put(p.getValue(), p.getLabel());
        }
        return options;
    }
    @AuraEnabled 
    public static String getRecTypeName(Id accountId){ 
        String recTypeName = [SELECT Id, RecordType.Name FROM Account WHERE Id =:accountId WITH USER_MODE].RecordType.Name;
        system.debug('Rec Type Name:'+recTypeName);
        return recTypeName;
    }
    //End Contact Component Code
}