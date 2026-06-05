@isTest
public class CVA_RegisterCVAController_TestMock implements HttpCalloutMock {
    public Map<String, Boolean> inputMap;
    private PL_MMT_Setting__mdt cmdtSettings;
    
    public CVA_RegisterCVAController_TestMock(Map<String, Boolean> inputMap){
        this.inputMap = inputMap;
    }
    
    public HTTPResponse respond(HTTPRequest req ) {
        HttpResponse res = new HttpResponse();
        
        List<PL_MMT_Setting__mdt> setList = [SELECT PL_AuthContentType__c, PL_CATDailyGRPName__c, PL_CCDSAcceptType__c, PL_CCDSContentType__c,
                                             PL_CCDSGroupId__c, PL_CCDSGroupURL__c, /*PL_GRPClientId__c, PL_GRPClientSecret__c, */PL_GRPOAuthURL__c,
                                             PL_OAuthURI__c, PL_ODSAddURI__c, PL_ODSContentType__c, PL_CCDSBatchLimit__c, PL_TelematicAsstURL__c, PL_TelematicAsstContent__c
                                             FROM PL_MMT_Setting__mdt 
                                             WHERE DeveloperName='Default_CVA_Setting' 
                                             LIMIT 1];
        cmdtSettings = setList[0]; 
        
        // decide how to respond
        /*if(req.getEndpoint().startsWith(cmdtSettings.PL_GRPOAuthURL__c)){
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
           } else */if(req.getEndpoint().startsWith('callout:GISTelematic_Aftermarket_CVA_With_oAuth2/catDigital/customerValueAgreements/v2/agreement')){
               // respond to a CVA upsert call
               if (this.inputMap.get('createCVACall')){
                   res.setHeader('Content-Type', 'application/json');
                   res.setBody(
                       '{' +
                       '   "index":1,' +
                       '   "message":"Agreement created",' +
                       '   "messageType":"Created",' +
                       '   "agreement":{' +
                       '      "id":"36cfcdfd-4df7-4569-a360-327faf4bcbe5",' +
                       '      "dealerCode":"Z14F",' +
                       '      "equipmentType":"CAT",' +
                       '      "application":{"code":"Machine"},' +
                       '      "make":"CAT",' +
                       '      "serialNumber":"GWR03233",' +
                       '      "model":"249DHF",' +
                       '      "expirationScenario":{"code":"On Date"},' +
                       '      "startDate":"2020-07-10",' +
                       '      "endDate":"2025-07-09",' +
                       '      "connectivityDevice":{"code":"Product Link"},' +
                       '      "principalWorkCode":"   ",' +
                       '      "primeProductType":{"code":"Machine"},' +
                       '      "inspection":{"code":"No"},' +
                       '      "inspectionType":{"code":"No"},' +
                       '      "oilSampling":{"code":"No"},' +
                       '      "includeMaintenanceParts":false,' +
                       '      "includeDealerLabor":true,' +
                       '      "includeRepairParts":false,' +
                       '      "agreementType":{"code":"Other (Non-CVA/Exception)"},' +
                       '      "dealerAgreementNumber":"001-1020001-001",' +
                       '      "dealerCustomerNumber":"001-1020001-001",' +
                       '      "includeCatOil":false,' +
                       '      "includeCMARecommendations":false,' +
                       '      "includeCustomerAlertManagementAndAdvise":false,' +
                       '      "isGlobalCustomer":false,' +
                       '      "includeCompleteMechanicalInstallationMaintenance":false,' +
                       '      "includeElectricalInstallationMaintenance":false,' +
                       '      "comments":"5 years/2500 hours/without fluids/without EPP",' +
                       '      "status":{"status":"active"},' +
                       '      "isGrandFatheredAgreement":false,' +
                       '      "isLegacyAgreement":false,' +
                       '      "isRenewable":true,' +
                       '      "auditDetails":{' +
                       '         "createdBy":"PPI-10770789",' +
                       '         "createdTime":"2020-07-31T19:01:37.822Z",' +
                       '         "updatedBy":"PPI-10770789",' +
                       '         "updatedTime":"2020-07-31T19:01:37.822Z"' +
                       '      },' +
                       '      "connectivityDetails":{' +
                       '         "lastSMUTime":"2020-07-10T05:21:49.000Z",' +
                       '         "lastSMU":8.7916737' +
                       '      },' +
                       '      "catQualificationStatus":{' +
                       '         "isCatQualified":false,' +
                       '         "qualificationDescription":"May not be Cat Qualified"' +
                       '      },' +
                       '      "warnings":[' +
                       '         {' +
                       '            "isCatQualified":[' +
                       '               "CVA might not meet the minimum definition. Final determination is calculated in reporting dashboards. Please contact your Caterpillar representative."' +
                       '            ],' +
                       '            "componentGroup":[' +
                       '               "Component Group will be ignored since application is not \'Component\'."' +
                       '            ],' +
                       '            "model":[' +
                       '               "Model has been updated to 249DHF."' +
                       '            ]' +
                       '         }' +
                       '      ]' +
                       '   }' +
                       '}'
                   ); 
                   res.setStatusCode(200);
               }
               else if (this.inputMap.get('throwCalloutException')){ 
                    CalloutException e = (CalloutException)CalloutException.class.newInstance();
                    e.setMessage('callout exception test');
                    throw e;

               } else if(this.inputMap.get('throwGeneralException')){
                    throw new AuraHandledException('general exception test');
               } else {
                   res.setBody(
                       '{' +
                       '	"index":1,' +
                       '	"message":"Failed to upsert agreement. Please review field level error(s) for more details.",' +
                       '	"messageType":"Error",' +
                       '	"agreement":{' +
                       '		"dealerCode":"TD00",' +
                       '		"equipmentType":"CAT",' +
                       '		"application":{"code":"Machine"},' +
                       '		"make":"CAT",' +
                       '		"serialNumber":"GWR03233",' +
                       '		"model":"249D",' +
                       '		"expirationScenario":{"code":"On Date"},' +
                       '		"startDate":"2020-08-13",' +
                       '		"endDate":"2024-08-31",' +
                       '		"connectivityDevice":{"code":"Product Link"},' +
                       '		"primeProductType":{"code":"Machine"},' +
                       '		"inspection":{"code":"No"},' +
                       '		"inspectionType":{"code":"No"},' +
                       '		"oilSampling":{"code":"No"},' +
                       '		"includeMaintenanceParts":false,' +
                       '		"includeDealerLabor":true,' +
                       '		"includeRepairParts":false,' +
                       '		"dealerAgreementNumber":"001-1020001-001",' +
                       '		"dealerCustomerNumber":"001-1020001-001",' +
                       '		"includeCatOil":false,' +
                       '		"includeCMARecommendations":false,' +
                       '		"includeCustomerAlertManagementAndAdvise":false,' +
                       '		"isGlobalCustomer":false,' +
                       '		"includeCompleteMechanicalInstallationMaintenance":false,' +
                       '		"includeElectricalInstallationMaintenance":false,' +
                       '		"comments":"3 years/1500 hours/without fluids"' +
                       '	},' +
                       '	"errors":[' +
                       '		{"agreement":["Agreement already exists for natural key."]}' +
                       '	]' +
                       '}'                       
                   ); 
                   res.setStatusCode(400);
               }
           }
        return res;
    }
}