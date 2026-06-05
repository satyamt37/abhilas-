public class GeocodeInstallAtBatch implements Database.Batchable<sObject>, Database.AllowsCallouts, Database.Stateful {
    
    private Geocoding_Setting__mdt geocodingMetadata;
    private String token;
    
    public GeocodeInstallAtBatch() {
        this.geocodingMetadata = Geocoding_Setting__mdt.getInstance('Install_At');
        system.debug('Geocoding Metadata: ' + geocodingMetadata);      
    }
    
    public String getToken() {       
        Http http = new Http();
        HttpRequest request = new HttpRequest();
		request.setMethod('POST');
        //request.setEndpoint(geocodingMetadata.oAuthURL__c);
        //request.setHeader('Content-Type', geocodingMetadata.Content_Type__c);
        //request.setHeader('Authorization', geocodingMetadata.Authorization__c); 
		request.setEndpoint('callout:FedLoginOAuthCredential');
		request.setBody('grant_type=client_credentials');
        
        HttpResponse response = http.send(request);
        
        if (response.getStatusCode() == 200) {
            Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(response.getBody());
            if (responseMap.containsKey('access_token')) {
                return (String) responseMap.get('access_token');
            } else {
                //System.debug('Token API Response: ' + response.getBody());
                throw new System.JSONException('Access token not found in the response');
            }
        } else {
            //System.debug('Token API Response: ' + response.getBody());
            throw new System.CalloutException('Error calling token API. Status code: ' + response.getStatusCode() + ', Response body: ' + response.getBody());
        }
    }

    public Database.QueryLocator start(Database.BatchableContext bc) {
        Id managedRecordTypeId = Schema.SObjectType.Asset__c.getRecordTypeInfosByName().get(geocodingMetadata.Record_Type__c).getRecordTypeId();
        //system.debug(geocodingMetadata.Record_Type__c + ' record type ID: ' + managedRecordTypeId);
        Date startDate = Date.today().addMonths(-(Integer)geocodingMetadata.Customer_Since__c);
        //system.debug('Start Date: ' + startDate);
        //system.debug('Source: ' + geocodingMetadata.Source__c);
        //system.debug('Payments Made: ' + geocodingMetadata.Payments_Made__c);
        //system.debug('Contract Status: ' + geocodingMetadata.Contract_Status__c);
        
        List<String> sourceValuesList = geocodingMetadata.Source__c.split(',');
        Set<String> sourceValuesSet = new Set<String>(sourceValuesList);
		//system.debug('Source set of values: ' + sourceValuesSet);
        
        List<String> contractStatusList = geocodingMetadata.Contract_Status__c.split(',');
        Set<String> contractStatusSet = new Set<String>(contractStatusList);
        //system.debug('Contract status set of values: ' + contractStatusSet);
        
        if(!Test.isRunningTest()){
        	//this.token = getToken();
        }
        
        //system.debug('Token at generation: ' + this.token);
        
        Database.QueryLocator queryLocator =  Database.getQueryLocator([SELECT Id, Install_At_Address_1__c, Install_At_City__c, Install_At_State_Province__c, Install_At_Zip_Postal_Code__c, Install_At_Country__c, Asset__c 
                                         FROM Asset_Location__c
                                         WHERE Geocoding_Error__c != true 
                                         and Install_At_Geolocation__Latitude__s = null 
                                         and Asset__r.Contract_Number__r.SOURCE__c IN :sourceValuesSet
                                         and Asset__r.Contract_Number__r.Payments_Made__c <= :geocodingMetadata.Payments_Made__c 
                                         and Asset__r.Account__r.Customer_Since__c >= :startDate
                                         and Asset__r.Contract_Number__r.Contract_Status__c IN :contractStatusSet
                                         and Asset__r.RecordTypeId = :managedRecordTypeId 
                                         and Asset__r.Longitude__c != null 
                                         and Asset__r.Latitude__c != null]);
        
        //Convert the QueryLocator to a List
        //List<SObject> records = new List<SObject>();
        //Iterator<SObject> iterator = queryLocator.iterator();
        //while (iterator.hasNext()) {
        //    records.add(iterator.next());
        //}
        
        //Output the records using System.debug
        //System.debug('Batch Start - Query Results: ' + records);
        //system.debug('END OF START Token: ' + this.token);
        
        return queryLocator;
    }

    public void execute(Database.BatchableContext bc, List<Asset_Location__c> scope) {
        /*
        //system.debug('BEGINNING OF EXECUTE Token: ' + this.token);
        
        List<Asset_Location__c> assetLocationsToUpdate = new List<Asset_Location__c>();
        
        for (Asset_Location__c aloc : scope) {
            try{
                String address = aloc.Install_At_City__c + ', ' + aloc.Install_At_State_Province__c + ' ' + aloc.Install_At_Zip_Postal_Code__c;
                String url = 'callout:GeoCodingAPI' + EncodingUtil.urlEncode(address, 'UTF-8');
                HttpRequest request = new HttpRequest();
                request.setEndpoint(url);
                request.setMethod('GET');
                //request.setHeader('Authorization', 'Bearer ' + this.token);                         
                HttpResponse response = new Http().send(request);
                //system.debug(response.getBody());
                //system.debug(response.getStatusCode());
                
                if (response.getStatusCode() == 200) {
                    //system.debug('Successful Response');
                    
                    // deserialize the JSON response into an untyped object
                    Object responseObj = JSON.deserializeUntyped(response.getBody());
                    
                    // cast the coordinates value to a List<Object> and retrieve the longitude and latitude values
                    List<Object> coordinates = (List<Object>) ((Map<String, Object>) ((Map<String, Object>) responseObj).get('point')).get('coordinates');
                    Decimal longitude = (Decimal) coordinates[0];
                    Decimal latitude = (Decimal) coordinates[1];
                    
                    //System.debug('Longitude: ' + longitude);
                    //System.debug('Latitude: ' + latitude);
                    
                    aloc.Install_At_Geolocation__latitude__s = latitude;
                    aloc.Install_At_Geolocation__longitude__s = longitude;
                    
                    assetLocationsToUpdate.add(aloc);
                    
                } else if (response.getStatusCode() == 401 || response.getStatusCode() == 401.001) {
                    //System.debug('Invalid Access Token: ' + response.getBody());
                    //aloc.Geocoding_Error__c = true;
                    //assetLocationsToUpdate.add(aloc);
                } else {
                    //System.debug('Error calling geocoding API: ' + response.getBody());
                    aloc.Geocoding_Error__c = true;
                    assetLocationsToUpdate.add(aloc);
                }
                
            } catch (Exception ex) {
                //system.debug('An error occured: ' + ex.getMessage());
            }
        }
        
        if (!assetLocationsToUpdate.isEmpty()) {
            update assetLocationsToUpdate;
        } 
*/
    }

    public void finish(Database.BatchableContext bc) {
        // Do any post-processing here
    }
}