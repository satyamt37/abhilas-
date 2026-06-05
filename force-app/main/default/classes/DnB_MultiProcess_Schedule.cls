/*********************************************************
Apex Class Name    : DnB_MultiProcess_Schedule
Created Date       : April 20 2025
@description       : This is class is used for sending the newly created PSE and Marketing leads to DnB API 
@author            : Haseeb
Modification Log:
Ver   Date         Author                               Modification
1.0   04-20-2025   Haseeb                             Initial Version
*********************************************************
*/
public WITH SHARING class DnB_MultiProcess_Schedule implements Database.Batchable<SObject>, Database.AllowsCallouts, Database.Stateful{
    private DnB_Credential__mdt keys = new DnB_Credential__mdt();
    public DnB_MultiProcess_Schedule(){
        boolean isProd = AdminUtility.isProd();
        if (isProd){
            keys = [SELECT client_id__c, client_secret__c, confidence_level__c,Customer_Key__c,Customer_Key_MD5__c,Next_Run__c FROM DnB_Credential__mdt WHERE DeveloperName = 'DnB_Credential_Prod' WITH USER_MODE limit 1];
        }else{
            keys = [SELECT client_id__c, client_secret__c, confidence_level__c,Customer_Key__c,Customer_Key_MD5__c,Next_Run__c FROM DnB_Credential__mdt WHERE DeveloperName = 'DnB_Credential_Dev' WITH USER_MODE limit 1];
        }
    }
    
    public Database.QueryLocator start(Database.BatchableContext bc){
        return Database.getQueryLocator([SELECT Id, Job_Id__c, Job_Type__c, Job_Status__c
                                         FROM DnB_Callout__c WHERE Job_Status__c = 'Processing' WITH USER_MODE] );
    }
    public void execute(Database.BatchableContext BC, List<DnB_Callout__c> scope){
        
        
        List<DnB_Callout__c> updateCalloutStatus = new List<DnB_Callout__c>();
        for(DnB_Callout__c dnBCallout : scope){
            try{
                JobStatusResponse jobStatus = statusJob(dnBCallout);
                //System.debug('~~~ job Status: '+jobStatus.information.message);
                if(jobStatus?.information?.message == 'Processed'){
                    String dnBRes = fetchProcessedLeads(jobStatus);
                    Map<Id,Lead> leadRecs = getLeadIds(dnBRes);
                    //System.debug('~~~ Lead Ids: '+leadRecs);
                    if(dnBCallout.Job_Type__c == 'aasgbr'){
                        processGBR(dnBCallout, dnBRes, leadRecs);
                        dnBCallout.Job_Status__c = 'Processed';
                        updateCalloutStatus.add(dnBCallout);
                    }
                    if(dnBCallout.Job_Type__c == 'cmpelf'){
                        processcmpelf(dnBCallout, dnBRes, leadRecs);
                        dnBCallout.Job_Status__c = 'Processed';
                        updateCalloutStatus.add(dnBCallout);
                    }
                }
            }
            catch(exception ex){
                dnBCallout.Error_Message__c=(ex.getStackTraceString()+'-'+ex.getMessage()).left(255);
                dnBCallout.Job_Status__c = 'Error';
                updateCalloutStatus.add(dnBCallout);
            }
        }
        update as user updateCalloutStatus;
    }
    public JobSubmitResponse submitJobCmpelf(DnB_Credential__mdt keys){
        String namedCred  = 'callout:DnBJobSubmit';
        //string DnBJobSubmit = namedCred ;//+'/v2/multiprocess/jobSubmission';
        Http http = new Http();
        HttpRequest reqObj = new HttpRequest();
        reqObj.setEndpoint(namedCred);
        reqObj.setMethod('POST');
        reqObj.setHeader('Content-Type', 'application/json');
        reqObj.setBody('{"customerKey":"'+keys.Customer_Key__c+'","processId":"extmatch","processVersion":"v1","inputFileName":"'+System.now().format('yyyymmdd_hhmmss')+'.csv","productId":"cmpelf","versionId":"v1","jobParameters":{"confidenceLowerLevelThresholdValue":'+string.valueof(keys.confidence_level__c).substringbefore('.')+'}}');
        
        HTTPResponse res;
        res = http.send(reqObj);
        //system.debug('### '+ res.getBody());
        JobSubmitResponse JobSubmitRes = (JobSubmitResponse)JSON.deserialize(res.getBody(),JobSubmitResponse.class);
        //System.debug('~~~ Job Submit URL: '+JobSubmitRes.jobSubmissionDetail.contentURL);
        //System.debug('~~~ Job Id: '+JobSubmitRes.jobId);
        return JobSubmitRes;
    }
    
    public JobStatusResponse statusJob(DnB_Callout__c dnBCallout){
        //system.debug('~~~ dnb '+dnBCallout);
        String namedCred  = 'callout:DnBJobStatus';
        string DnBJobStatus = namedCred+'/'+dnBCallout.Job_Id__c;
        Http http = new Http();
        HttpRequest reqObj = new HttpRequest();
        reqObj.setEndpoint(DnBJobStatus);
        reqObj.setMethod('GET');
        reqObj.setHeader('Content-Type', 'application/json');
        reqObj.setHeader('customer-key', keys.Customer_Key__c);
        //System.debug('~~~ Req: '+reqObj);
        HTTPResponse res;
        res = http.send(reqObj);
        //system.debug('~~~ Res '+ res.getBody());
        JobStatusResponse JobStatusRes = (JobStatusResponse)JSON.deserialize(res.getBody(),JobStatusResponse.class);
        return JobStatusRes;
        
    }
    public void finish(Database.BatchableContext bc){
        List<DnB_Callout__c> DnBList = [SELECT Id, Job_Id__c, Job_Type__c, Job_Status__c
                                        FROM DnB_Callout__c WHERE Job_Status__c = 'Processing' WITH USER_MODE];
        List<CronTrigger> jobsList = [SELECT Id, CronJobDetail.Name, CronJobDetail.Id,State FROM CronTrigger where CronJobDetail.Name = 'DnB Processing'];
        
        if(!DnBList.isEmpty()){
            if(jobsList.isEmpty()){
                if(!Test.isRunningTest()) System.scheduleBatch(new DnB_MultiProcess_Schedule(), 'DnB Processing', Integer.valueOf(keys.Next_Run__c), 1);
            } 
        }
        else{
            for(CronTrigger cron : jobsList){
                System.abortJob(cron.Id);
            }            
        }
        
    }
    
    public void processcmpelf(DnB_Callout__c dnBCallout, String dnBRes, Map<Id,Lead> leadRecs){
        for(String rec : dnBRes.split('\n')){
            List<String> resList = rec.split(',');
            //System.debug('~~~ res List: '+resList);
            if(resList.size() >= 3){
                Id leadId = resList[0];
                //System.debug('~~~ gbr resList 2= '+resList[2]);
                List<String> subList = new List<String>();
                for(Integer i = 2; i < resList.size(); i++){
                    subList.add(resList[i]);
                }
                String cmpResponseString = String.join(subList,',');
                String cmpRespBody = String.join(subList,',');
                string exp = 'currency';
                Pattern regexPattern = Pattern.compile(exp);
                Matcher regexMatcher = regexPattern.matcher(cmpResponseString);
                if(regexMatcher.find()) {
                    cmpResponseString = cmpResponseString.replaceAll(exp, 'currencyCode');
                }
                cmpelfResponse cmpelfReturn = (cmpelfResponse)JSON.deserialize(cmpResponseString,cmpelfResponse.class);
                //System.debug('~~~ gbr return = '+cmpelfReturn);
                if(cmpelfReturn.error != null && cmpelfReturn.error.errorMessage != null){
                    //System.debug('~~~ GBR Error: '+cmpelfReturn.error.errorCode + '  : ' + cmpelfReturn.error.errorMessage);
                    leadRecs.get(leadId).Dnb_Error__c = cmpelfReturn.error.errorCode + ':' + cmpelfReturn.error.errorMessage;
                    
                }
                else{
                    //system.debug(cmpelfReturn.embeddedProduct.organization.dunsControlStatus.operatingStatus.description);
                    leadRecs.get(leadId).Legal_Status__c = cmpelfReturn.embeddedProduct.organization.businessentityType.description;
                    for (cmpelfTradeStyleName tm: cmpelfReturn.embeddedProduct.organization.tradeStyleNames){
                        if (tm.priority == 1){
                            leadRecs.get(leadId).Tradestyle_Name__c = tm.name;
                        }                    
                    }
                    if (cmpelfReturn.embeddedProduct.organization.mostSeniorPrincipals.size()>0){
                        leadRecs.get(leadId).Chief_Executive_Officer_Name__c = cmpelfReturn.embeddedProduct.organization.mostSeniorPrincipals[0].fullName;
                    }
                    for(cmpelfIndustryCode ic :cmpelfReturn.embeddedProduct.organization.industryCodes){
                        if (ic.priority == 1 && ic.typeDnBCode == 399){
                            leadRecs.get(leadId).Line_of_Business__c = ic.description;
                            leadRecs.get(leadId).SIC_Code__c = ic.code;
                        }
                    }
                    for (cmpelfNumberofEmployees ne: cmpelfReturn.embeddedProduct.organization.numberOfEmployees){
                        if (ne.informationScopeDnBCode == 9067){
                            leadRecs.get(leadId).Employees_Total__c = string.valueof(ne.value);
                        }
                    }
                    if(cmpelfReturn.embeddedProduct.organization.controlOwnershipDate != null && cmpelfReturn.embeddedProduct.organization.controlOwnershipDate.contains('-')){
                        leadRecs.get(leadId).Year_Started__c = cmpelfReturn.embeddedProduct.organization.controlOwnershipDate.substringBefore('-');
                    }else{
                        leadRecs.get(leadId).Year_Started__c = cmpelfReturn.embeddedProduct.organization.controlOwnershipDate;
                    }                        
                    
                    if (cmpelfReturn.embeddedProduct.organization.isStandalone){
                        leadRecs.get(leadId).Family_Tree_Role__c = 'Stand-alone ';
                    }else if (cmpelfReturn.embeddedProduct.organization.corporateLinkage.familytreeRolesPlayed.size()>0){
                        leadRecs.get(leadId).Family_Tree_Role__c = cmpelfReturn.embeddedProduct.organization.corporateLinkage.familytreeRolesPlayed[0].description;                
                    }else{
                        leadRecs.get(leadId).Family_Tree_Role__c = '';
                    }
                    
                    map<String, Object> jsonObj = (Map<String, Object>)
                        JSON.deserializeUntyped(cmpRespBody);
                    Map<String, Object> cmpelfEmbedded = (Map<String, Object>)jsonObj.get('embeddedProduct');   
                    Map<String, Object> cmpelfOrg = (Map<String, Object>)cmpelfEmbedded.get('organization');   
                    List<Object> cmpelfFinancials = (List<Object>)cmpelfOrg.get('financials');   
                    List<Object> cmpelfyearlyRevenues = new list<Object>();
                    Map<String, Object> cmpelfyearlyRevenue = new Map<String, Object>();
                    Map<String, Object> cmpelfFinancial = new Map<String, Object>();
                    string unitCode = '';
                    string revenueString = '';
                    double revenueValue = 0;
                    double unitMultiplier = 1;
                    if (cmpelfFinancials.size()>0){
                        cmpelfFinancial = (Map<String, Object>)cmpelfFinancials[0];
                        unitCode = String.valueof(cmpelfFinancial.get('unitCode'));
                        switch on unitCode{
                            when 'Hundred' {
                                unitMultiplier = 100;
                            }
                            when 'Thousand'{
                                unitMultiplier = 1000;
                            }
                            when 'Million'{
                                unitMultiplier = 1000000;
                            }
                            when 'Billion'{
                                unitMultiplier = 1000000000;
                            }
                            when else{
                                unitMultiplier = 1;
                            }
                        }
                        cmpelfyearlyRevenues = (List<Object>)cmpelfFinancial.get('yearlyRevenue');   
                        if (cmpelfyearlyRevenues.size() > 0){
                            cmpelfyearlyRevenue = (Map<String, Object>)cmpelfyearlyRevenues[0];
                        }
                        if (cmpelfyearlyRevenue.get('value')!= null){
                            revenueString = String.valueof(cmpelfyearlyRevenue.get('value'));
                        }
                    }
                    if (revenueString !=''){
                        if (revenueString.contains('E')){
                            double multiplier = double.valueof(revenueString.substringbefore('E'));
                            double power = double.valueof(revenueString.substringafter('E'));
                            double base = double.valueof(10);
                            revenueValue = unitMultiplier * multiplier * MATH.pow(base,power);
                        }else{
                            revenueValue = double.valueof(revenueString);
                        }
                    }
                    
                    leadRecs.get(leadId).Sales_Volume__c = revenueValue;
                }
                leadRecs.get(leadId).CAT_Fi_PSE_Processed__c = 'Processed by CAT Fi';
            }
        }
        
        update as user leadRecs.values();
    }
    public void processGBR(DnB_Callout__c dnBCallout, String dnBRes, Map<Id,Lead> leadRecs){
        String cmpelfJob = '';
        List<Lead> leadsProcessed = new List<Lead>();
        list <string> countryNames = new list<string>();
        for (Lead l: leadRecs.values()){
            countryNames.add(l.country);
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
        for(String rec : dnBRes.split('\n')){
            List<String> resList = rec.split(',');
            //System.debug('~~~ res List: '+resList);
            if(resList.size() >= 3){
                Id leadId = resList[0];
                //System.debug('~~~ gbr resList 2= '+resList[2]);
                List<String> subList = new List<String>();
                for(Integer i = 2; i < resList.size(); i++){
                    subList.add(resList[i]);
                }
                gbrResponse gbrReturn = (gbrResponse)JSON.deserialize(String.join(subList,','),gbrResponse.class);
                //System.debug('~~~ gbr return = '+gbrReturn);
                if(gbrReturn.error != null && gbrReturn.error.errorMessage != null){
                    //System.debug('~~~ GBR Error: '+gbrReturn.error.errorCode + '  : ' + gbrReturn.error.errorMessage);
                    leadRecs.get(leadId).Dnb_Error__c = gbrReturn.error.errorCode + ':' + gbrReturn.error.errorMessage;
                    leadRecs.get(leadId).CAT_Fi_PSE_Processed__c = 'Processed by CAT Fi';
                }
                else{
                    string depth = gbrReturn.embeddedProduct.Organization.dnbAssessment.globalBusinessRanking.dataDepth.indicator;
                    integer segment = gbrReturn.embeddedProduct.Organization.dnbAssessment.globalBusinessRanking.predictiveSegment.segment;
                    string condition = depth + string.valueof(segment);
                    string gbrScore = '';
                    leadRecs.get(leadId).DUNS_Number__c = Decimal.valueOf(gbrReturn.embeddedProduct.Organization.duns);
                    if(cmpelfJob != '') cmpelfJob = cmpelfJob +'\n';
                    cmpelfJob = cmpelfJob + leadRecs.get(leadId).Id+',duns='+leadRecs.get(leadId).DUNS_Number__c;
                    //System.debug('~~~ cmpelf job file: '+cmpelfJob);
                    switch on condition {
                        when 'A1', 'A2', 'A3', 'A4', 'A5',
                            'B1', 'B2', 'B3', 'B4', 'B5',
                            'C1', 'C2', 'C3', 'C4', 'C5', 'C6', 'C7', 'C8', 'C9',
                            'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7',
                            'E1', 'E2', 'E3', 'E4', 
                            'F1', 'F2'{
                                gbrScore = '1';
                            }
                        when 'A6', 'A7',
                            'B6', 'B7',
                            'C10', 'C11',
                            'D8', 'D9',
                            'E5', 'E6',
                            'F3', 'F4', 'F5'{
                                gbrScore = '2';
                            }
                        when 'A8', 'A9', 'A10',
                            'B8', 'B9', 'B10',
                            'C12', 'C13',
                            'D10', 'D11', 'D12',
                            'E7', 
                            'F6'{
                                gbrScore = '3';
                            }
                        when 'A11', 'A12',
                            'B11', 'B12',
                            'C14',
                            'D13',
                            'E8', 'E9', 'E10', 'E11',
                            'F7', 'F8', 'F9', 'F10',
                            'G1', 'G2', 'G3', 'G4'{
                                gbrScore = '4';
                            }
                        when 'A13', 'A14', 'A15',
                            'B13', 'B14', 'B15',
                            'C15',
                            'D14', 'D15',
                            'E12', 'E13', 'E14', 'E15',
                            'F11', 'F12', 'F13', 'F14', 'F15',
                            'G5', 'G6', 'G7', 'G8', 'G9', 'G10', 'G11', 'G12', 'G13', 'G14', 'G15'{
                                gbrScore = '5';
                            }
                        when else {
                            gbrScore = '';
                        }
                    }
                    string leadKey = leadRecs.get(leadId).country + leadRecs.get(leadId).division__c;
                    if (gbrScore != ''){
                        Lead_Risk_Threshold_Prequal_Table__mdt thresholdTable = new Lead_Risk_Threshold_Prequal_Table__mdt();
                        if (prequalMap.containskey(leadKey)){                           
                            thresholdTable = prequalMap.get(leadKey);
                        }
                        if (thresholdTable != null){
                            if (integer.valueof(gbrScore) <= thresholdTable.Risk_Threshold__c){
                                if (leadKey.contains('PSE')){
                                    list<PSE_Setting__mdt> incrementSetting = [select increment_amount__c from PSE_Setting__mdt where developername = 'Increment_Amount' WITH USER_MODE];
                                    if (incrementSetting.size() > 0){
                                        integer roundedOppAmount = math.round(leadRecs.get(leadId).Total_Opportunity_Amount__c);
                                        integer inc = math.round(incrementSetting[0].increment_amount__c);
                                        integer remainder = math.mod(roundedOppAmount, inc);
                                        integer multiplier = (roundedOppAmount - remainder)/ inc;
                                        if (remainder > (inc/2)){
                                            multiplier ++;
                                        }
                                        leadRecs.get(leadId).Pre_Qualification_Amount__c = multiplier * inc;
                                    }else{
                                        leadRecs.get(leadId).Pre_Qualification_Amount__c = leadRecs.get(leadId).Total_Opportunity_Amount__c;
                                    }    
                                }else{
                                    leadRecs.get(leadId).Pre_Qualification_Amount__c = thresholdTable.Prequalified_Amount__c;
                                }
                                
                            }
                        }
                    }
                    leadRecs.get(leadId).Global_Business_Ranking_GBR__c = gbrScore;
                }
            }
        }
        if(cmpelfJob != ''){
            JobSubmitResponse JobSubmitRes = submitJobCmpelf(keys);
            DnB_Callout__c DnBCalloutCmpelf = new DnB_Callout__c();
            DnBCalloutCmpelf.Job_Id__c = JobSubmitRes.jobId;
            DnBCalloutCmpelf.Job_Type__c = 'cmpelf';
            //insert DnBCalloutCmpelf;
            Http httpSendFile = new Http();
            HttpRequest reqObjFile = new HttpRequest();
            reqObjFile.setEndpoint(JobSubmitRes.jobSubmissionDetail.contentURL);
            reqObjFile.setMethod('PUT');
            reqObjFile.setHeader('x-amz-server-side-encryption-customer-key-MD5', keys.Customer_Key_MD5__c);
            reqObjFile.setHeader('x-amz-server-side-encryption-customer-algorithm', 'AES256');
            reqObjFile.setHeader('x-amz-server-side-encryption-customer-key', keys.Customer_Key__c);
            reqObjFile.setBody(cmpelfJob);
            HTTPResponse res1;
            res1 = httpSendFile.send(reqObjFile);
            //system.debug('### '+ res1.getBody());
            if(res1.getStatusCode() == 200 || res1.getStatusCode() == 201)
                DnBCalloutCmpelf.Job_Status__c = 'Processing';
            else
                DnBCalloutCmpelf.Job_Status__c = 'Error';
            insert as user DnBCalloutCmpelf;
            
        }
        update as user leadRecs.values();
    }
    
    public string fetchProcessedLeads(JobStatusResponse jobStatus){
        Http httpFetch = new Http();
        HttpRequest httpReq = new HttpRequest();
        httpReq.setEndpoint(jobStatus.outputDetail.contentURL);
        httpReq.setMethod(jobStatus.outputDetail.urlMethod);
        httpReq.setHeader('x-amz-server-side-encryption-customer-key-MD5', keys.Customer_Key_MD5__c);
        httpReq.setHeader('x-amz-server-side-encryption-customer-algorithm', 'AES256');
        httpReq.setHeader('x-amz-server-side-encryption-customer-key', keys.Customer_Key__c);
        HTTPResponse httpRes;
        httpRes = httpFetch.send(httpReq);
        //system.debug('Processed Leads ~~~: '+ httpRes.getBody());
        return httpRes.getBody();
    }
    
    public Map<Id,Lead> getLeadIds(String dnBRes){
        List<Id> leadIds = new List<Id>();
        for(String rec : dnBRes.split('\n')){
            List<String> resList = rec.split(',');
            //System.debug('~~~ res List: '+resList);
            if(resList.size() >= 3)
                leadIds.add(resList[0]);
        }
        return new Map<Id,Lead>([SELECT Id, Business_Name__c, Street, City, State, Country, PostalCode, retry_flag__c,
                                 DUNS_Number__c, Tradestyle_Name__c, Global_Business_Ranking_GBR__c, phone, email,
                                 Chief_Executive_Officer_Name__c, Sales_Volume__c, Line_of_Business__c, DnB_Error__c,
                                 Employees_Total__c, SIC_Code__c, Legal_Status__c, Year_Started__c, Family_Tree_Role__c, 
                                 Status_Code__c, Subsidiary_Indicator__c, Company, division__c, Pre_Qualification_Amount__c,
                                 CAT_Fi_PSE_Processed__c, Total_Opportunity_Amount__c FROM Lead WHERE Id IN: leadIds WITH USER_MODE]);
    }
    
    public class JobStatusResponse{
        public Information information;
        public String jobId;
        public OutputDetail outputDetail;
    }
    public class Information {
        public String message;
    }
    public class OutputDetail{
        public String contentURL;
        public String urlMethod;
    }
    
    //GBR Wrapper
    public class gbrResponseWrapper{
        boolean isError;
        string status;
        double preapprovedAmount;
        string gbrScore;
    }
    public class gbrOrganization{
        public gbrDnbAssessment dnbAssessment;
        public String duns;
    }
    public class gbrDnbAssessment{
        public gbrGlobalBusinessRanking globalBusinessRanking;
    }
    public class gbrGlobalBusinessRanking{
        public gbrPredictiveSegment predictiveSegment;
        public gbrDataDepth dataDepth;
    }
    public class gbrPredictiveSegment{
        public integer segment;
    }
    public class gbrDataDepth{
        public string indicator;
    }
    public class gbrembeddedProduct{
        public gbrOrganization Organization;
    }
    public class GbrResponse{
        public gbrembeddedProduct embeddedProduct;
        public gbrError error;
    }
    public class gbrError{
        public string errorMessage;
        public string errorCode;
    }
    
    public class JobSubmitResponse{
        public JobSubmissionDetailClass jobSubmissionDetail;
        public String jobId;
    }
    public class JobSubmissionDetailClass {
        public String contentURL;
    }
    //cmpelf
    public class cmpelfResponse{
        public cmpembeddedProduct embeddedProduct;
        public cmpelfError error;
    }
    public class cmpembeddedProduct{
        public cmpelfOrganization Organization;
    }
    public class cmpelfError{
        public string errorMessage;
        public string errorCode;
    }
    public class cmpelfOrganization{
        public string primaryName;
        public list<cmpelfTradeStyleName> tradeStyleNames;
        public list<cmpelfIndustryCode> industryCodes;
        public string controlOwnershipDate;
        public list<cmpelfNumberofEmployees> numberOfEmployees;
        public list<cmpelfMostSeniorPrincipals> mostSeniorPrincipals;
        //public list<cmpelfFinancials> financials;
        public cmpelfBusinessentityType  businessentityType;
        public cmpelfDunsControlStatus dunsControlStatus;
        public boolean isStandalone;
        public cmpelfCorporateLinkage corporateLinkage;
        
    }
    public class cmpelfTradeStyleName{
        public string name;
        public integer priority;
    }
    public class cmpelfIndustryCode{
        public string code;
        public string typeDescription;
        public integer typeDnBCode;
        public string description;
        public integer priority;
    }
    public class cmpelfNumberofEmployees{
        public string informationScopeDescription;
        public string reliabilityDescription;
        public integer informationScopeDnBCode;
        public string reliabilityDnBCode;
        public integer value;
    }
    public class cmpelfFinancial{
        public string unitCode;
        //public list<cmpelfYearlyRevenue> yearlyRevenue;
        
    }
    public class cmpelfYearlyRevenue{
        public integer value;
        public string currencyCode;
    }
    public class cmpelfMostSeniorPrincipals{
        string fullName;
    }
    public class cmpelfBusinessentityType{
        string description;
        integer dnbCode;
    }
    public class cmpelfDunsControlStatus{
        public cmpelfOperatingStatus operatingStatus;
    }
    public class cmpelfOperatingStatus{
        public string description;
    }
    public class cmpelfCorporateLinkage{
        public list<cmpelfFamilytreeRolesPlayed> familytreeRolesPlayed;
    }
    public class cmpelfFamilytreeRolesPlayed{
        public string description;
        public integer dnbCode; 
    }
    
}