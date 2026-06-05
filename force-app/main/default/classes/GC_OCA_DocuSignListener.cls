/*<!--
- @author  Spandana Shekar
- @date    06/13/2024
-
- @description Rest Resource for the DocuSign to update Salesforce OCA and Submit the OCA Applciation for TSYS and Blaze
- 
- @log
- =======================================================================================
- Date           Developer                         Description    
- =======================================================================================
-     Initial Creation
-->*/
@RestResource(urlMapping='/docusignlistener/mxOCA')
global with sharing class GC_OCA_DocuSignListener {
	@HttpPost
    global static void run() {
        String OCAId;
        System.debug('~~~ oca listener');
        GC_OCA_DocuSignWrapper docuSign  = (GC_OCA_DocuSignWrapper) System.JSON.deserialize(RestContext.request.requestBody.toString(), GC_OCA_DocuSignWrapper.class);
        system.debug('~~~ DocuSign: '+docuSign.data.envelopeSummary.customFields);
        for(GC_OCA_DocuSignWrapper.textCustomFields cf : docuSign.data.envelopeSummary.customFields.textCustomFields){
            system.debug('~~~ Custom Field: '+cf.name + 'Value~~~ : '+cf.value);
            if(cf.name == 'OCAId'){
                System.debug('~~~ OCA value: '+cf.value);
                OCAId = cf.value;
            }
        }
        Online_Credit_Application__c oca = new Online_Credit_Application__c(status__c = 'Submitted',Id=OCAId);
     	GC_OCA_ApplicantInformation_SytemContext.executeDML(oca, false,false,true);//update oca;
        System.debug('~~~ '+RestContext.request.requestBody.toString());
        Map<String, Object> params = (Map<String, Object>)JSON.deserializeUntyped(RestContext.request.requestBody.toString());
        //System.debug('~~~1 '+params.get('OCAId'));
     	System.debug('~~~ '+RestContext.request.requestBody.toString());
        //Get the OCA Id from the Request Body
        //String OCAId = String.valueOf(params.get('OCAId'));
        //Update the OCA to Submitted before making callout to TSYS and Blaze ???
        GC_OCA_Utils.performCatCardCalloutAsync(OCAId);
        
    }
}