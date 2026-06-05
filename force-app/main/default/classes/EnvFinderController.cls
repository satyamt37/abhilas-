public with sharing class EnvFinderController {
    public List<SettingWrapper> metadataList { get; set; }
    
    public EnvFinderController() {
        // Initialize the metadata list
        metadataList = new List<SettingWrapper>();
        
        // Call method to fetch metadata records
        fetchMetadataRecords();
    }
    
    // Method to fetch metadata records
    private void fetchMetadataRecords() {
        SettingWrapper s;
        String metaval;
        
        metaval = [SELECT Id,value__c FROM GC_CVA_StagingCostDetails_DWH__mdt  where label ='StagingCostDetails_DWH_ENV']?.value__c;
        s = new SettingWrapper('DWH - Get CVA Cost ID Instance',metaval,'');
        metadataList.add(s);
        
        metaval = [SELECT Id,value__c FROM GC_CVA_Setting__mdt where label ='models_callout_endpoint']?.value__c;
        s = new SettingWrapper('DWH - Get CVA All Eligible Model',metaval.replace('callout:GISDataPower_FPDMiddleware_OEBS', ''),'');
        metadataList.add(s);
        
        metaval = [SELECT Id,value__c FROM GC_CVA_Setting__mdt where label ='offers_and_buydowns_callout_url']?.value__c;
        s = new SettingWrapper('DWH - Get CVA Offerings And Buydown',metaval.replace('callout:GISDataPower_FPDMiddleware_OEBS', ''),'');
        metadataList.add(s);
        
        metaval = [SELECT Id,value__c FROM GC_CVA_Setting__mdt where label ='offers_and_buydowns_callout_instance']?.value__c;
        s = new SettingWrapper('DWH - Get CVA Offerings And Buydown Instance',metaval,'');
        metadataList.add(s);
        
        metaval = [SELECT Id,Endpoint,PrincipalType FROM NamedCredential where MasterLabel='GISTelematic_FPDMMT_CCDS']?.Endpoint;
        s = new SettingWrapper('Helios Endpoint',metaval,'');
        metadataList.add(s);
                    
        metaval = [SELECT Id,value__c FROM GC_CVA_Setting__mdt where label ='GC_CVA_EBS_CreateParty_CalloutURL']?.value__c;
        s = new SettingWrapper('PartyCall',metaval.replace('callout:GISDataPower_FPDMiddleware_OEBS', ''),'');
        metadataList.add(s);
        
        GC_CVA_EBS_PartyRequest__mdt metaval31 = [SELECT Id FROM GC_CVA_EBS_PartyRequest__mdt where label ='US_CFAS_OU - CUSTOMER'];
        Id pr = metaval31.Id;
        metaval  = [SELECT Id,Env__c FROM GC_CVA_EBS_PartyRequest_Party__mdt where label ='US_CFAS_OU - CUSTOMER']?.Env__c;
        s = new SettingWrapper('PartyCall - EBS Instance',metaval,'Custommetadata Name is GC_CVA_EBS_PartyRequest_Party__mdt and Label Name is US_CFAS_OU - CUSTOMER');
        metadataList.add(s);
        
        metaval = [SELECT Id,value__c FROM GC_CVA_Setting__mdt where label ='GC_CVA_OKS_CalloutURL']?.value__c;
        s = new SettingWrapper('Staging',metaval.replace('callout:GISDataPower_FPDMiddleware_OEBS', ''),'');
        metadataList.add(s);
        
        metaval= [SELECT Id,value__c FROM GC_CVA_Setting__mdt where label ='oks_ebs_instance']?.value__c;
        s = new SettingWrapper('Staging - EBS Instance',metaval,'Custommetadata Name is GC_CVA_Setting__mdt and Label Name is oks_ebs_instance');
        metadataList.add(s);
        
        
        metaval= [SELECT Id,value__c FROM GC_CVA_Setting__mdt where label ='GC_CVA_Web_ReimbursementCalloutURL']?.value__c;
        s = new SettingWrapper('Reimbursement',metaval,'');
        metadataList.add(s);
        
        metaval= [SELECT Id,value__c FROM GC_CVA_Setting__mdt where label ='EBS Unit']?.value__c;
        s = new SettingWrapper('Reimbursement - EBS Instance',metaval,'Custommetadata Name is GC_CVA_Setting__mdt and Label Name is EBS Unit');
        metadataList.add(s);
        
        metaval = [SELECT Id,value__c FROM GC_CVA_Setting__mdt where label ='Parts Callout Endpoint']?.value__c;
        s = new SettingWrapper('Parts API',metaval.replace('callout:GISDataPower_FPDMiddleware_OEBS', ''),'');
        metadataList.add(s);

        metaval = [SELECT Id,value__c FROM GC_CVA_Setting__mdt where label ='Parts Callout Instance']?.value__c;
        s = new SettingWrapper('Parts API Instance',metaval,'');
        metadataList.add(s);

        
        
        s = new SettingWrapper('CS to SF Staging','/services/apexrest/createOKSStage','');
        metadataList.add(s);
        
        /*metaval= [select value__c from CS_Setting__mdt where DeveloperName = 'CS_Instance']?.value__c;
        s = new SettingWrapper('Quote Push SF to CS',metaval);
        metadataList.add(s);*/
        
    }
    
    
    
    
    public class SettingWrapper{
        public String name{get;set;}
        public String value{get;set;}
        public String helper{get;set;}
        public SettingWrapper(String accRecord, String contactList,String help){
            this.name = accRecord;
            this.value = contactList;
            this.helper = help;
        }
    }
    
}