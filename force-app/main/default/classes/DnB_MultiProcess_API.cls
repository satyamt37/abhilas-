/*********************************************************
Apex Class Name    : DnB_MultiProcess_API
Created Date       : April 20 2025
@description       : This is class is used for sending the newly created PSE and Marketing leads to DnB API 
@author            : Haseeb
Modification Log:
Ver   Date         Author                               Modification
1.0   04-20-2025   Haseeb                             Initial Version
*********************************************************
*/
public WITH SHARING class DnB_MultiProcess_API implements Database.Batchable<SObject>, Database.AllowsCallouts, Database.Stateful{
    public final List<lead> leads;
    private DnB_Credential__mdt keys = new DnB_Credential__mdt();
    public DnB_MultiProcess_API(){}
    public DnB_MultiProcess_API( list<lead> ld ){
        this.leads = ld;
        boolean isProd = AdminUtility.isProd();
        if (isProd){
            keys = [SELECT client_id__c, client_secret__c, confidence_level__c,Customer_Key__c,Customer_Key_MD5__c,Next_Run__c FROM DnB_Credential__mdt WHERE DeveloperName = 'DnB_Credential_Prod' WITH USER_MODE limit 1];
        }else{
            keys = [SELECT client_id__c, client_secret__c, confidence_level__c,Customer_Key__c,Customer_Key_MD5__c,Next_Run__c FROM DnB_Credential__mdt WHERE DeveloperName = 'DnB_Credential_Dev' WITH USER_MODE limit 1];
        }
    }
    public Database.QueryLocator start(Database.BatchableContext BC){
        Set<Id> ids = new Set<Id>();
        
        for(lead l : leads){
            ids.add( l.Id );
        }
        //system.debug(ids);
        return Database.getQueryLocator([SELECT Id, Business_Name__c, Street, City, State, Country, PostalCode, retry_flag__c,
                                         DUNS_Number__c, Tradestyle_Name__c, Global_Business_Ranking_GBR__c, phone, email,
                                         Chief_Executive_Officer_Name__c, Sales_Volume__c, Line_of_Business__c, DnB_Error__c,
                                         Employees_Total__c, SIC_Code__c, Legal_Status__c, Year_Started__c, Family_Tree_Role__c, 
                                         Status_Code__c, Subsidiary_Indicator__c, Company, division__c, Pre_Qualification_Amount__c,
                                         CAT_Fi_PSE_Processed__c, Total_Opportunity_Amount__c
                                         FROM Lead WHERE Id IN :ids and country != '' WITH USER_MODE] );
    }
    public void execute(Database.BatchableContext batchableContext, List<Lead> leads) {
        DnBCallout(leads);
    }
    public void finish(Database.BatchableContext BC) {
        //Get the schedule job to see if its already scheduled
        List<CronTrigger> jobsList = [SELECT Id, CronJobDetail.Name, CronJobDetail.Id,State FROM CronTrigger where CronJobDetail.Name = 'DnB Processing'];
        //Schedule to run
        if(jobsList.isEmpty() && !Test.isRunningTest()){
            System.scheduleBatch(new DnB_MultiProcess_Schedule(), 'DnB Processing', Integer.valueOf(keys.Next_Run__c), 1);
        } 
        
    }
    
    public JobSubmitResponse submitJob(){
        String namedCred  = 'callout:DnBJobSubmit';
        Http http = new Http();
        HttpRequest reqObj = new HttpRequest();
        reqObj.setEndpoint(namedCred);
        reqObj.setMethod('POST');
        reqObj.setHeader('Content-Type', 'application/json');
        reqObj.setBody('{"customerKey":"'+keys.Customer_Key__c+'","processId":"extmatch","processVersion":"v1","inputFileName":"'+System.now().format('yyyymmdd_hhmmss')+'.csv","productId":"aasgbr","versionId":"v1","jobParameters":{"confidenceLowerLevelThresholdValue":'+string.valueof(keys.confidence_level__c).substringbefore('.')+'}}');
        //System.debug('~~~ Req: '+reqObj.getBody());
        HTTPResponse res;
        res = http.send(reqObj);
        //system.debug('### '+ res.getBody());
        JobSubmitResponse JobSubmitRes = (JobSubmitResponse)JSON.deserialize(res.getBody(),JobSubmitResponse.class);
        //System.debug('~~~ Job Submit URL: '+JobSubmitRes.jobSubmissionDetail.contentURL);
        //System.debug('~~~ Job Id: '+JobSubmitRes.jobId);
        return JobSubmitRes;
    }
    
    public void DnBCallout(list<Lead> leads){
        
        DnB_Callout__c DnBCallout = new DnB_Callout__c();
        list <string> countryNames = new list<string>();
        list <string> regionNames = new list<string>();
        try{
            JobSubmitResponse JobSubmitRes = submitJob();
            DnBCallout.Job_Id__c = JobSubmitRes.jobId;
            DnBCallout.Job_Type__c = 'aasgbr';
            for (Lead l: leads){
                countryNames.add(l.country);
                regionNames.add(l.state);
            }
            Map<string, string> countryCodeMap = new map<string, string>();
            Map<string, string> regionCodeMap = new map<string, string>();
            
            list<TA_Country__c> countrycodes = [select name, country_code__c from TA_Country__c 
                                                where name IN: countryNames or country_code__c IN: countryNames WITH USER_MODE];
            list<state_or_Territory__c> stateCodes = [select name, abbreviation__c, country__r.country_code__c from state_or_Territory__c 
                                                      where name IN: regionNames or abbreviation__c IN: regionNames WITH USER_MODE];
            for (TA_Country__c c: countryCodes){
                countryCodeMap.put(c.name, c.country_code__c);
            }
            for (state_or_Territory__c s: stateCodes){
                string abbr = s.abbreviation__c;
                if (s.abbreviation__c.startswith(s.country__r.country_code__c)){
                    abbr = s.abbreviation__c.substringafter(s.country__r.country_code__c);
                }
                regionCodeMap.put(s.name, abbr);
            }
            
            list<Lead_Risk_Threshold_Prequal_Table__mdt> risktable = [select Prequalified_Amount__c, Risk_Threshold__c, division__c, country_code__c
                                                                      from Lead_Risk_Threshold_Prequal_Table__mdt
                                                                      where country__c IN: countryNames WITH USER_MODE];
            list<Lead_Risk_Threshold_Prequal_Table__mdt> risktable1 = [select Prequalified_Amount__c, Risk_Threshold__c, division__c, country_code__c
                                                                       from Lead_Risk_Threshold_Prequal_Table__mdt
                                                                       where country_code__c IN: countryNames WITH USER_MODE];
            
            risktable.addall(risktable1);
            map<string, Lead_Risk_Threshold_Prequal_Table__mdt> prequalMap = new map<string, Lead_Risk_Threshold_Prequal_Table__mdt>();
            for (Lead_Risk_Threshold_Prequal_Table__mdt t: risktable){
                prequalMap.put(t.country_code__c + t.division__c, t);
            }
            String bodyGBR = '';
            for (Lead lead: leads){
                string leadId = lead.Id; 
                string name = '';
                if (String.isNotBlank(lead.Company)){
                    name = lead.company.replaceAll('[^a-zA-Z0-9\\s+]', '%20');
                }
                string address = '';
                if (String.isNotBlank(lead.Street)){
                    address = address.substringBefore(',');
                    address = lead.Street.replaceAll('[^a-zA-Z0-9\\s+]', '');
                    
                }
                string city = '';
                if (String.isNotBlank(lead.City)){
                    city = lead.City.replaceAll('[^a-zA-Z0-9\\s+]', '');
                }
                string state = '';
                if (String.isNotBlank(lead.state)){
                    if (regionCodeMap.containskey(lead.state)){
                        state = regionCodeMap.get(lead.state).replaceAll('[^a-zA-Z0-9\\s+]', '');
                    }else if (regionCodeMap.values().contains(lead.state)){
                        state = lead.state.replaceAll('[^a-zA-Z0-9\\s+]', '');
                    }else {
                        state = lead.state.replaceAll('[^a-zA-Z0-9\\s+]', '');
                    }
                    //state = lead.state;
                }
                string country = '';
                if (String.isNotBlank(lead.country)){
                    if (lead.country == 'USA'){
                        lead.country = 'US';
                        country = 'US';
                    }else if (countryCodeMap.containskey(lead.country)){
                        country = countryCodeMap.get(lead.country);
                        lead.country = country.replaceAll('[^a-zA-Z0-9\\s+]', '');
                    }else if (countryCodeMap.values().contains(lead.country)){
                        country = lead.country.replaceAll('[^a-zA-Z0-9\\s+]', '');
                    }else{
                        country = lead.country.replaceAll('[^a-zA-Z0-9\\s+]', '');
                    }
                }
                string postal = '';
                if (String.isNotBlank(lead.PostalCode)){
                    postal = lead.PostalCode.replaceAll('[^a-zA-Z0-9\\s+]', '');
                }
                string email = '';
                if (String.isNotBlank(lead.email)){
                    email = lead.email;
                }
                string phone = '';
                if (String.isNotBlank(lead.phone)){
                    phone = lead.phone.replaceAll('[^a-zA-Z0-9\\s+]', '');
                }
                if(bodyGBR != '') bodyGBR = bodyGBR +'\n';
                bodyGBR = bodyGBR + lead.Id+',streetAddressLine1=';
                bodyGBR = bodyGBR + address.replace(' ', '%20') + '&addressLocality=' + city.replace(' ', '%20') + '&addressRegion=' + state.replace(' ', '%20') + '&countryISOAlpha2Code=' + country + '&postalCode=' + postal + '&name=' + name.replace(' ', '%20');
                bodyGBR = bodyGBR + '&email=' + email + '&telephoneNumber=' + phone.replace(' ', '%20');
                
            }
            //System.debug('~~~ GBR Body : '+bodyGBR);
            Http httpSendFile = new Http();
            HttpRequest reqObjFile = new HttpRequest();
            reqObjFile.setEndpoint(JobSubmitRes.jobSubmissionDetail.contentURL);
            reqObjFile.setMethod('PUT');
            reqObjFile.setHeader('x-amz-server-side-encryption-customer-key-MD5', keys.Customer_Key_MD5__c);
            reqObjFile.setHeader('x-amz-server-side-encryption-customer-algorithm', 'AES256');
            reqObjFile.setHeader('x-amz-server-side-encryption-customer-key', keys.Customer_Key__c);
            reqObjFile.setBody(bodyGBR);
            HTTPResponse res1;
            res1 = httpSendFile.send(reqObjFile);
            //system.debug('### '+ res1.getBody());
            if(res1.getStatusCode() == 200 || res1.getStatusCode() == 201)
                DnBCallout.Job_Status__c = 'Processing';
            else
                DnBCallout.Job_Status__c = 'Error';
            insert as user DnBCallout;
        }
        catch(exception ex){
            DnB_Callout__c DnBError = new DnB_Callout__c(Error_Message__c=(ex.getStackTraceString()+'-'+ex.getMessage()).left(255),Job_Status__c = 'Error',Job_Type__c='aasgbr');
            insert as user DnBError;
        }
        
    }
    public class JobSubmitResponse{
        public JobSubmissionDetailClass jobSubmissionDetail;
        public String jobId;
    }
    public class JobSubmissionDetailClass {
        public String contentURL;
    }
}