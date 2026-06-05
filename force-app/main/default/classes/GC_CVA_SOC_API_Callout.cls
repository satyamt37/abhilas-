global with sharing class GC_CVA_SOC_API_Callout implements Database.AllowsCallouts {    
    public static void SOCcallout(list<Preventative_Maintenance__c> pmList){
        system.debug('pm list = ' + pmList);
        string error = '';
        list<Preventative_Maintenance__c> updatedPM = new list<Preventative_Maintenance__c>();
        for (Preventative_Maintenance__c pm: pmList){
            if (pm.Interval_sequence__c == 0){
                pm.SOC_Processed__c = true;
                pm.SOC_Error_Message__c = 'Interval Sequence = 0';
            }else{
                GC_CVA_SOC_Wrapper.serviceIntervalWrapper socResponse = new GC_CVA_SOC_Wrapper.serviceIntervalWrapper();
                string serialNo = pm.asset__r.SerialNumber__c;
                socResponse = getSOC(serialNo);
                system.debug('soc response = ' + socResponse);
                map<string, GC_CVA_SOC_Wrapper.serviceOption> soMap = new map<string, GC_CVA_SOC_Wrapper.serviceOption>();
                if (socResponse.isError != true && socResponse.socResult != null && socResponse.socResult.serviceOptions != null){
                    for (GC_CVA_SOC_Wrapper.serviceOption so: socResponse.socResult.serviceOptions){
                        system.debug('pm description short = ' + so.descriptionShort);
                        system.debug('pm first interval = ' + so.firstinterval);
                        if (so.isPM == true){
                            if (so.descriptionShort.contains('INITIAL')){
                                soMap.put(so.descriptionShort, so);
                            }else{
                                soMap.put(string.valueof(so.firstinterval), so);
                            }
                            
                        }
                    }
                    system.debug('PM2 = ' + soMap.get('500'));
                    system.debug('PM2 Initial = ' + soMap.get('PM 2 PERFORM INITIAL'));
                    string agreeentType = pm.Asset__r.Agreement_Type__c;
                    string intervalName = '';
                    boolean isUsed = (pm.Asset__r.Agreement_Type__C.contains('New')? false: true);
                    intervalName = pm.Interval_Name__c.substringBefore('/');
                    integer PMcycle = math.mod(integer.valueof(pm.Interval_sequence__c), 2000);
                    GC_CVA_SOC_Wrapper.serviceOption pmOption = new GC_CVA_SOC_Wrapper.serviceOption();
                    if (!isUsed){       
                        if (PMcycle == 0){
                            PMcycle = 2000;
                        }else if (PMcycle == 1500){
                            PMcycle = 500;
                        }
                                        
                    }else{
                        intervalName = pm.Interval_Name__c.substringAfter('Used PM ');
                        switch on intervalName {
                            when '3'{
                                PMcycle = 1000;
                            }
                            when '2'{
                                PMcycle = 500;
                            }
                            when '4'{
                                PMcycle = 2000;
                            }
                        }
                    }
                    if (soMap.get(string.valueof(PMcycle))!= null)
                        pmOption = soMap.get(string.valueof(PMcycle));
                    if (integer.valueof(pm.Interval_sequence__c) == 500 && soMap.get(string.valueof('PM 2 PERFORM INITIAL'))!= null){
                        pmOption = soMap.get(string.valueof('PM 2 PERFORM INITIAL'));
                    }      
                    if (pmOption.associatedMedias!= null && pmOption.associatedMedias.size()>0 && pmOption.associatedMedias[0].media != null && pmOption.associatedMedias[0].media.pdflinks!= null && pmOption.associatedMedias[0].media.pdflinks.size()>0){
                        pm.SOC_Link__c = pmOption.associatedMedias[0].media.pdflinks[0].link;
                        pm.SOC_Processed__c = true;
                        pm.SOC_Error__c = false;
                        pm.SOC_Manual_Name__c = pmOption.descriptionShort;
                        pm.SOC_Error_Message__c = '';
                        
                    }else{
                        pm.SOC_Error__c = true;
                        pm.SOC_Error_Message__c = 'Manual not found';
                    }
                }else{
                    pm.SOC_Error__c = true;
                    pm.SOC_Error_Message__c = socResponse.status;
                    if(socResponse.socResult.Message != null){
                        pm.SOC_Error_Message__c = 'Manual not found';
                    }
                }
            }
            updatedPM.add(pm);
        }   
        update updatedPM;
    }

    public static GC_CVA_SOC_Wrapper.serviceIntervalWrapper getSOC(string serialNumber){
        GC_CVA_SOC_Wrapper.serviceIntervalWrapper result = new GC_CVA_SOC_Wrapper.serviceIntervalWrapper();
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        String endpoint = GC_CVA_Utilities.getSetting('Setting', 'soc_endpoint', 'GC_CVA_SOC_API_Callout');
        endpoint = endpoint + serialNumber;
        request.setEndpoint(endpoint);
        request.setMethod('GET');
        request.setHeader('version', '4');
        request.setHeader('Content-Type', 'application/json');
        request.setHeader('Accept', 'application/json');

        system.debug('request = ' + request);
        try{
            HttpResponse socResponse = http.send(request);
            string jsonStr = socResponse.getbody();    
            integer socStatusCode = socResponse.getStatusCode();
            system.debug(jsonStr);
            if (socStatusCode != 200){
                result.isError = true;
                result.status = socResponse.getStatus();
            }
            if (string.isnotblank(socResponse.getbody())){
                GC_CVA_SOC_Wrapper.serviceIntervalResponse  socReturn = (GC_CVA_SOC_Wrapper.serviceIntervalResponse)JSON.deserialize(jsonStr,GC_CVA_SOC_Wrapper.serviceIntervalResponse.class);
                result.socResult = socReturn;
                result.isError = false;
                result.status = socResponse.getStatus();
            }
        }catch (Exception e){
            system.debug(e.getMessage());
            result.status = e.getMessage();
        }
        return result;
    }
}