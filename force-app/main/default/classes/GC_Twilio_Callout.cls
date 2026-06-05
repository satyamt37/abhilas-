public with sharing class GC_Twilio_Callout {
    
    public static String makeTwilioCall(String calloutType, String queueNameOrChatSid){
        GC_Twilio_Callout.MetadataController mdc = new GC_Twilio_Callout.MetadataController();
        GC_TW_TwilioConfiguration__mdt twCalloutMetaData = mdc.getTwilioCalloutData();
        // step 1: get apigee token
        HttpRequest req = new HttpRequest();
        String ENDPOINT_BASE = 'callout:Twilio'; // our named credential
        String us_country_code = twCalloutMetaData.GC_TW_WebchatAllowedCountries__c;
        if(calloutType=='Business Hours'){
            req.setEndpoint(ENDPOINT_BASE + '/officeClosures?flowName=Chat&flowCountry=' + us_country_code);
        } else if(calloutType=='Active Agents' && queueNameOrChatSid!=null){
            req.setEndpoint(ENDPOINT_BASE + '/agents/activeCount?queueName=' + queueNameOrChatSid);
        } else if(calloutType=='End Call' && queueNameOrChatSid!=null){
            req.setEndpoint(ENDPOINT_BASE + '/customerEndChat?chatChannelSid=' + queueNameOrChatSid);
        } else {
            throw new AuraHandledException('Please provide a valid callout type');
        }
        req.setMethod('GET');
        Http http = new Http();
        String twilioResponse;
        
        try{
            HTTPResponse response = http.send(req);
            twilioResponse = response.getBody();
            System.debug(twilioResponse);
        } catch(Exception e){
            System.debug('Twilio callout failed => ' + e.getMessage());
            twilioResponse = e.getMessage();
        }
        return twilioResponse;
    }
    private without sharing class MetadataController {
        private GC_TW_TwilioConfiguration__mdt getTwilioCalloutData(){
            GC_TW_TwilioConfiguration__mdt returnData;
            try {
                returnData = [
                    SELECT GC_TW_VSTS_PING_GRANT_TYPE__c, GC_TW_APIGEE_BASE_URL__c, GC_TW_WebchatAllowedCountries__c
                    FROM GC_TW_TwilioConfiguration__mdt WHERE Label = 'Twilio Configuration'
                ];
            } catch(Exception e){
                System.debug('error retrieving twilio metadata => [' + e.getLineNumber() + ']' + e.getMessage());
                throw new AuraHandledException(e.getMessage());
            }
            return returnData;
        }
    }
}