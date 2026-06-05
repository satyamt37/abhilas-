@isTest
public class PL_AssetHandlerAPIMockHttp implements HttpCalloutMock {
    public Map<String, Boolean> inputMap;
    private PL_MMT_Setting__mdt cmdtSettings;
    
    public PL_AssetHandlerAPIMockHttp(Map<String, Boolean> inputMap){
        this.inputMap = inputMap;
    }
    
    public HTTPResponse respond(HTTPRequest req ) {
        List<PL_MMT_Setting__mdt> setList = [SELECT PL_AuthContentType__c, PL_CATDailyGRPName__c, PL_CCDSAcceptType__c, PL_CCDSContentType__c,
                                             PL_CCDSGroupId__c, PL_CCDSGroupURL__c, PL_GRPClientId__c, PL_GRPClientSecret__c, PL_GRPOAuthURL__c,
                                             PL_OAuthURI__c, PL_ODSAddURI__c, PL_ODSContentType__c, PL_CCDSBatchLimit__c,
                                             PL_CGW_URL__c, PL_CGW_APIKEY__c, PL_CGW_EQWAKE_URI__c
                                             FROM PL_MMT_Setting__mdt 
                                             WHERE DeveloperName='Default_MMT_Setting' 
                                             LIMIT 1];
        cmdtSettings = setList[0];         
        
        HttpResponse res = new HttpResponse();
        // decide how to respond
        if(req.getEndpoint().startsWith(cmdtSettings.PL_GRPOAuthURL__c) || 
           req.getEndpoint().startsWith(cmdtSettings.PL_OAuthURI__c)){
               // respond to an auth token call
               if (this.inputMap.get('authTokenCall')){
                   String response = '[{"access_token": 72sImtpZCI6IjEifQ.eyJzY29wZSI6W10sImNsa}]';
                   res.setHeader('Content-Type', 'application/json');
                   res.setBody(response);
                   res.setStatusCode(200);
               } 
               else{
                   res.setStatusCode(400);
               }
           }
        else if(req.getEndpoint().startsWith('callout:GISTelematic_FPDMMT_CCDSOAuth/assetManagement/groups/')){
            // respond to a CCDS Add to Group call
            if (this.inputMap.get('ccdsAddCall')){
                res.setHeader('Content-Type', 'application/json');
                res.setBody('{ '+
                            '    "id": "b3365564-27a8-454a-ad20-95ccb8b9c39e", '+
                            '    "name": "FPDManagedAssetsQA", '+
                            '    "organization": "1000099999", '+
                            '    "organizationType": "Customer", '+
                            '    "type": "Custom", '+
                            '    "createTime": "2019-09-08T05:08:57.176Z", '+
                            '    "self": "https://services.cat.com/assetManagement/groups/b3365564-27a8-454a-ad20-95ccb8b9c39e", '+
                            '    "role": null, '+
                            '    "failedAssets": [{ '+
                            '            "Make": "CAT", '+
                            '            "SerialNumber": "12340" '+
                            '    }] '+
                            '}'
                           ); 
                res.setStatusCode(200);
            }
            else {
                res.setBody('"Assets Not Valid"'); 
                res.setStatusCode(400);
            }
        }
        else if(req.getEndpoint().startsWith('callout:GISTelematic_FPDMMT_CCDSOAuth/command/messages')){
            if(this.inputMap.get('cmdMsgCall')){
                res.setBody('');
                res.setHeader('Location', 'https://services-qa.cat.com/command/messages/7d215414-6c3d-4869-a588-9f1b186a5fac');
                res.setStatusCode(201);
            } else {
                res.setBody('');
                res.setStatusCode(400);
            }
        }
        else if(req.getEndpoint().startsWith('callout:GISTelematic_FPDMMT_ODSOAuth/TelematicsWS/rest/operatorKeys/startCatFinancing')){
            // respond to an ODS Add to Group call
            if (this.inputMap.get('odsAddCall')){
                res.setHeader('Content-Type', 'application/json');
                res.setBody('');  // none required really
                res.setStatusCode(202);
            }
            else {
                res.setBody('');
                res.setStatusCode(400);
            }
        }
        else if(req.getEndpoint().startsWith('callout:GISTelematic_FPDMMT_ODSOAuth/TelematicsWS/rest/operatorKeys/catFinancingStatus')){
            //retrieve password method
            if(this.inputMap.get('startCodeCall')){
                res.setHeader('Content-Type', 'application/json');
                res.setBody('{' +
                            '  "catFinancedAssetsList": [' +
                            '     {' +
                            '         "make": "CAT",' +
                            '          "serialNumber": "HEX02701",' +
                            '          "catFinanced": "Y",' +
                            '          "status": "Failed",' +
                            '          "reason": "Current list is not valid to push the changes to device"' +
                            '      }' +
                            '  ]' +
                            '}');  // none required really
                res.setStatusCode(200);
            } else {
                res.setStatusCode(400);
            }
        }
        else if(req.getEndpoint().startsWith('callout:GISTelematic_FPDMMT_CCDSOAuth/telematics/assets/SUM/LATEST')){
            if(this.inputMap.get('telematicsDataCall')){
                res.setStatusCode(200);
                res.setBody(
                    ' {' +
                    '     "assets": [' +
                    '         {' +
                    '             "assetKey": 5233452684570704477,' +
                    '             "assetKeyString": "5233452684570704477",' +
                    '             "make": "CAT",' +
                    '             "serialNumber": "QVE64151",' +
                    '             "model": "32D",' +
                    '             "customerAssetId": "QVE64151",' +
                    '             "serviceMeterReading": 3627.9821,' +
                    '             "serviceMeterReadingTime": "2019-08-22T17:17:54.000Z",' +
                    '             "idleServiceMeterReading": 99.9500,' +
                    '             "serviceMeterReadingIdleTime": "2019-08-22T17:17:54.000Z",' +
                    '             "workingServiceMeterReading": 3528.0321,' +
                    '             "serviceMeterReadingUOM": "h",' +
                    '             "cumulativeFuel": 1892.7050,' +
                    '             "cumulativeFuelTime": "2019-08-22T17:17:54.000Z",' +
                    '             "idleFuel": 1135.6230,' +
                    '             "idleFuelTime": "2019-08-22T17:17:54.000Z",' +
                    '             "workingFuel": 757.0820,' +
                    '             "cumulativeFuelWithoutSubstitution": 378.5410,' +
                    '             "cumulativeFuelWithoutSubstitutionTime": "2019-08-22T17:17:54.000Z",' +
                    '             "cumulativeFuelDisplaced": -1514.1640,' +
                    '             "fuelUOM": "L",' +
                    '             "fuelLevel": 80.0000,' +
                    '             "fuelLevelTime": "2019-08-22T17:17:54.000Z",' +
                    '             "fuelLevelUOM": "%",' +
                    '             "dynamicGasBlending": -400.0,' +
                    '             "dynamicGasBlendingUOM": "%",' +
                    '             "cumulativePower": 300.0000,' +
                    '             "cumulativePowerTime": "2019-01-09T16:11:31.000Z",' +
                    '             "cumulativePowerUOM": "kwh",' +
                    '             "cumulativeReactivePower": 500.0000,' +
                    '             "cumulativeReactivePowerTime": "2019-01-09T16:11:31.000Z",' +
                    '             "cumulativeReactivePowerUOM": "kvarh",' +
                    '             "batteryVoltage": 24.1500,' +
                    '             "deviceBatteryVoltageTime": "2019-08-22T05:27:13.000Z",' +
                    '             "latitude": 40.838330,' +
                    '             "longitude": -89.554720,' +
                    '             "locationsTime": "2019-08-19T00:24:18.000Z",' +
                    '             "address": "Mossville, IL, US",' +
                    '             "altitude": 154.000000,' +
                    '             "altitudeUOM": "m",' +
                    '             "engineStatus": "Running",' +
                    '             "engineReportedTime": "2019-08-19T00:24:18.000Z",' +
                    '             "cumulativeEngineStarts": 100,' +
                    '             "engineStartStops": "https://services-qa.cat.com/telematics/engineStartStops?assetKey=5233452684570704477",' +
                    '             "locations": "https://services-qa.cat.com/telematics/locations?assetKey=5233452684570704477",' +
                    '             "faultCodes": "https://services-qa.cat.com/telematics/faultCodes?assetKey=5233452684570704477",' +
                    '             "communicationMode": "CELL",' +
                    '             "lastReportedTime": "2019-08-22T17:17:54.000Z",' +
                    '             "totalPayload": 600.0000,' +
                    '             "totalCycle": 200.0000,' +
                    '             "totalPayloadTime": "2019-08-22T17:17:54.000Z",' +
                    '             "payloadUOM": "tonne",' +
                    '             "extendedAddress": {' +
                    '                 "address": "Mossville, IL, US",' +
                    '                 "city": "Mossville",' +
                    '                 "subRegion": "Peoria County",' +
                    '                 "region": "Illinois",' +
                    '                 "countryCode": "US",' +
                    '                 "territoryDealerCode": "uIV93YDTV6dkE7dy92yxww=="' +
                    '             }' +
                    '         }' +
                    '     ],' +
                    '     "totalCount": 1' +
                    ' }' );
            } else {
                res.setStatusCode(400);
            }
        }
        else if(req.getEndpoint().startsWith('callout:GISTelematic_FPDMMT_CCDSOAuth/assetManagement/startModes/configurations/LATEST')){
            if(this.inputMap.get('startModeConfigCall')){
                res.setStatusCode(200);
                res.setBody(
                    '{' +
                    '    "assetStartModeConfigurations": [' +
                    '        {' +
                    '            "id": "b76d0724-d8a6-4605-8da3-2c76625eea27",' +
                    '            "make": "CAT",' +
                    '            "serialNumber": "QVE64151",' +
                    '            "assetKey": 5233452684570704477,' +
                    '            "assetKeyString": "5233452684570704477",' +
                    '            "model": "32D",' +
                    '            "startModeId": 0,' +
                    '            "startModeDescripiton": "Normal Operation",' +
                    '            "startModeSourceId": 0,' +
                    '            "startModeSourceDescripiton": "Never Configured",' +
                    '            "tamperLevelId": 0,' +
                    '            "tamperLevelDescription": "Off",' +
                    '            "tamperLevelSourceId": 0,' +
                    '            "tamperLevelSourceDescription": "Never Configured",' +
                    '            "securityModeId": null,' +
                    '            "securityModeDescription": null,' +
                    '            "immobilizerStatusId": null,' +
                    '            "immobilizerStatusDescription": null,' +
                    '            "rdmStatusId": null,' +
                    '            "rdmStatusDescription": null,' +
                    '            "time": "2019-08-21T20:53:04.000Z",' +
                    '            "self": "https://services-qa.cat.com/assetManagement/startModes/configurations/b76d0724-d8a6-4605-8da3-2c76625eea27"' +
                    '        }' +
                    '    ],' +
                    '    "totalCount": 1,' +
                    '    "next": null' +
                    '}' );
            } else {
                res.setStatusCode(400); 
            }
        }
        else if(req.getEndpoint().startsWith('callout:GISTelematic_FPDMMT_CCDSOAuth/gateway/wakeup/equipment')){
            if(this.inputMap.get('shoulderTapCall')){
                res.setStatusCode(200);
                res.setBody(
                    '{"equipment":[{' +
                    '	"eq_make":"CAT",' +
                    '	"eq_sn":"12346578",' +
                    '	"characterization":"master",' +
                    '	"status_code":-1,' +
                    '	"status_message":"Equipment not found"' +
                    '	}]' +
                    '}'
                );
            } else {
                res.setStatusCode(400); 
            }
        }
        else {
            res.setStatusCode(400); 
        }           
        return res;
    }
}