//*****************************************************************
// Automation of Lease End Notification Project - ALM 3565
// By Avinash Reddy Malipedhi & Chuck Srodka
// Version 1 - 1/20/22
// This code is invoked by a scheduled flow to send emails to various groups about assets that 
// are within a specific distance of a Caterpillar dealer. It uses the Caterpillar Dealer Locator API
// and asset telematics data to see the distance from the dealer. A custom setting exists to disable
// all emails if there is a bug or issue with this code.
// Related classes include: AutomationSendingEMails.cls, AutomationServiceWrapper.cls,
// Invoke_DealerLocatorAPIMockHttp.cls
// See also Dealer_Locator_Service custom metadata
//*****************************************************************

global class InvokeAssetRecords implements Database.Batchable<sObject>, Database.AllowsCallouts, DataBase.Stateful {
    
    public class Request {
        @InvocableVariable
        public List<Asset__c> varAssets;
    }
    public class Response {
        
        @InvocableVariable
        public String message; //success/failure of the call
        @InvocableVariable
        public Integer sentCount; //success/failure of the call
        
    }
    @InvocableMethod(callout=true label='Invoke automation lease DealerLocator')
    public static List<List<Response>> getLeaseDealerLocation(List<Request> reqIds) {
        
        //TODO: Getting the assetIds from flow 
        set<Id> assetIds = new Set<Id>();
        for(Asset__c ass: reqIds[0].varAssets){
            assetIds.add(ass.Id);
        }

       //this single asset was used during testing and demonstations
       //assetIds.add('a0d1Y00000FW5E5QAL');
        if(!assetIds.IsEmpty()){
            // TO DO Call Batch Job
            DataBase.executeBatch(new InvokeAssetRecords(assetIds), 100);
        }
        List<List<Response>> outputResponse = new List<List<Response>>();
        return outputResponse; 
    }
    private set<Id> assIds;
    private string token;
    global Map<Id, List<AutomationServiceWrapper.dealerInformation>>  mapResult = new Map<Id, List<AutomationServiceWrapper.dealerInformation>> ();
    global Map<Id, List<AutomationServiceWrapper.dealerInformation>>  mapRepair = new Map<Id, List<AutomationServiceWrapper.dealerInformation>> ();
    global List<Dealer_Locator_Service__mdt> setting  = [SELECT Id, DeveloperName, Language, CcEmailAddress__c, ProfitCenterCode__c, Maximum_Dealers__c, Distance_Unit__c, Country_Code__c,
                                                         maxResults__c,JSSEmailAddress__c, CMFEmailAddress__c, Lease_Services_Email_Address__c,Area_Radius__c,Stop_Sending_Email__c, heliosDealerApi__c  FROM Dealer_Locator_Service__mdt Limit 1];
    
    global Boolean errorFlag = false;
    global InvokeAssetRecords( set<Id> assIds){
        this.assIds = assIds; 
    }
    
    global Database.QueryLocator start(Database.BatchableContext BC)
    {
        return Database.getQueryLocator([Select Id, Manufacturer__c,Longitude__c, Latitude_formula__c, Latitude__c, Profit_Center_Code__c,
                                         Account__c,Account__r.Name,Model__c, SerialNumber__c, Contract_Term_Date__c, Contract_Number__c,Contract_Number__r.Name, Send_email_check__c,Contract_Number__r.Regional_Office__c from Asset__c
                                         where Id IN: assIds AND Manufacturer__c <> null 
                                         AND Longitude__c <> null AND Latitude__c <> null WITH USER_MODE
                                         order by createdDate desc]);
    }
    global void execute(Database.BatchableContext BC, List<Asset__c> scope)
    {
        string unit = 'km';
        Integer maxResults = 1;
        if (setting.size()> 0){
            if(String.isNotBlank(setting[0].Distance_Unit__c)){
                unit = setting[0].Distance_Unit__c;
            }
            
            maxResults =Integer.valueOf(setting[0].maxResults__c);
        }
        system.debug('### '+ scope);
        if(scope.size()>0  && setting[0].Stop_Sending_Email__c == true){
            for(Asset__c ass : scope)
            {
                try{
                    String jsonStr;
                    String searchValue = ass.Longitude__c +','+ ass.Latitude__c;
                    String namedCred  = 'callout:DealerLocator';
                    string heliosDealerApi = namedCred +'/dealers/dealerLocator/v2/cat/locations/en?searchType=location&searchValue='+ searchValue +'&maxResults='+ maxResults +'&returnDecryptedDealerCode=true&&serviceId=1&productDivId=1&distanceUnit='+unit;
                     //https://digital.cat.com/apis/api-list/prod/dealer-locator-v2
                        // string heliosDealerApi = setting[0].heliosDealerApi__c
                        // https://services.cat.com/dealers/dealerLocator/v2/cat/locations/en
                    Http http = new Http();
                    HttpRequest reqObj = new HttpRequest();
                    reqObj.setEndpoint(heliosDealerApi);
                    reqObj.setMethod('GET');
                    //reqObj.setHeader('Authorization',  'Bearer ' + token);
                    reqObj.setHeader('Content-Type', 'application/assets-v1+json');
                    HTTPResponse res;
                    res = http.send(reqObj);
                    List<String> lstResponse = new List<String>();
                    system.debug('### '+ scope);
                    if (res != null) {
                        system.debug('### Response1 ' + res.getBody());
                        List<AutomationServiceWrapper> lstAWC = AutomationServiceWrapper.parse(res.getBody());
                        system.debug('### Response2 ' + lstAWC);
                        lstResponse.add(String.valueOf(res.getStatusCode()));
                        List<AutomationServiceWrapper.dealerInformation>  lstdealerInfo = new List<AutomationServiceWrapper.dealerInformation> ();
                        List<AutomationServiceWrapper.dealerInformation>  lstdealerRepInfo = new List<AutomationServiceWrapper.dealerInformation> ();
                        if(!lstAWC.isEmpty()){
                            for(AutomationServiceWrapper awc: lstAWC){                    
                                AutomationServiceWrapper.dealerInformation dealer = new AutomationServiceWrapper.dealerInformation();
                                dealer.AssetId = ass.Id;
                                dealer.dealerLocationId = awc.dealerLocationId;
                                dealer.siteAddress = awc.siteAddress;
                                dealer.dealerLocationName = awc.dealerLocationName;
                                dealer.sitePostal = awc.sitePostal;
                                dealer.dealerName = awc.dealerName;
                                dealer.profitCenterCode = String.IsNotBlank(ass.Profit_Center_Code__c) ? ass.Profit_Center_Code__c.substring(0,3).Trim(): '';
                                dealer.Account = ass.Account__r.Name;
                                dealer.SerialNumber = ass.SerialNumber__c;
                                dealer.Model = ass.Model__c;
                                decimal distance = decimal.valueOf(awc.distance).setscale(2);
                                dealer.distance = string.valueof(distance);
                                dealer.Contract_Term_Date = String.valueOf(ass.Contract_Term_Date__c);
                                dealer.Contract_Number = ass.Contract_Number__r.Name;
                                dealer.regionalOffice = String.IsNotBlank(ass.Contract_Number__r.Regional_Office__c) ? ass.Contract_Number__r.Regional_Office__c.substring(0,3).Trim(): '';
                                Location assetLoc = Location.newInstance(double.valueOf(ass.Latitude__c),double.valueOf(ass.Longitude__c));
                                Location dealerLoc = Location.newInstance(double.valueOf(awc.latitude),double.valueOf(awc.longitude));
                                Double dist = Location.getDistance(assetLoc, dealerLoc, 'mi');  
                                Integer convertMilesToMeter  = Integer.valueOf(dist * 1609); //Converting miles to Meters
                                system.debug(' convertMilesToMeter '+ convertMilesToMeter); 
                                if( convertMilesToMeter < setting[0].Area_Radius__c ){
                                    lstdealerInfo.add(dealer); 
                                }else{
                                    lstdealerRepInfo.add(dealer);
                                }
                            }
                            if(!lstdealerRepInfo.isEmpty()){
                                mapRepair.put(ass.Id, lstdealerRepInfo);
                            }
                            if(!lstdealerInfo.isEmpty()){
                                mapResult.put(ass.Id, lstdealerInfo);
                            }
                            
                        }
                    } 
                    
                } catch(exception ex){
                    system.debug('Http Call out errors : '+ ex.getMessage() +' '+ ex.getStackTraceString());
                }
            }
        }
        
    }
    global void finish(Database.BatchableContext BC) {
        //sending emails
        system.debug('### sending emails '+ mapResult.keySet());
        if(!mapResult.keySet().isEmpty() && setting[0].Stop_Sending_Email__c == true){
            DataBase.executeBatch(new AutomationSendingEMails(mapResult.values()), 1);
        }
        system.debug(' sending emails '+ mapRepair.keySet());
        if(! mapRepair.keySet().isEmpty()){
            List<Asset__c> lstAsset = new List<Asset__c>();
            for(Id assetId : mapRepair.keySet()){
                Asset__c ass = new Asset__c();
                ass.Id = assetId;
                ass.Send_email_check__c = false;
                lstAsset.add(ass);
            }
            update as user lstAsset;
        }
        
    }
    
    
}