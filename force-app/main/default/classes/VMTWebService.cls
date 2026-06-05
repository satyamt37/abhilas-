Global class VMTWebService {
    
    Global class ResponseResults{
        Public Boolean error;
        Public List<Asset__c> lstAutoResponse = new List<Asset__C>();
        Public List<Asset__c> lstManualResponse = new List<Asset__C>();
    }
    
   private String clean(String input) {
    //String acc = "ÀÂÄÇÉÈÊËÎÏÛÜÔÖaàâäbcçdeéèêëfghiîïjklmnoôöpqrstuùûüvwxyz";        
    //String maj    = "AAACEEEEIIUUOOAAAABCCDEEEEEFGHIIIJKLMNOOOPQRSTUUUUVWXYZ";
    String acc = 'àâäéèêëîïíùûüôöóÑ' + '°()§<>%^¨*$€£`#,;./?!+=_@"' + '\'';        // et Œ, Æ, &; 
    String maj = 'aaaeeeeiiiuuuooon' + '                          ' + ' ';
    
    String out = '';                 
    for (Integer i = 0 ; i < input.length() ; i++) {
        String car = input.substring(i, i+1);
        Integer idx = acc.indexOf(car);
        if (idx != -1){
            out += maj.substring(idx, idx+1);
        } else if (car == 'Œ') {
            out += 'OE';
        } else if (car == '&') {
            out += 'ET';
        } else if (car == 'Æ') {
            out += 'AE';
        } else {
            out += car;
        }
    }
    
    return out;
}
    
    public ResponseResults getCollateralValue(List<Asset__c> listAsset, String reqAssetCurrency, String reqAssetCustomer, String contractNum){
        
        ResponseResults objRespResults = new ResponseResults();
        String reqAssetCountry;
        List<VMT_Webservices_WSDL.RequestAsset_element> reqCollatoral = new List<VMT_Webservices_WSDL.RequestAsset_element>();
        VMT_Webservices_WSDL.RemarketingResponse respCollatoral = new VMT_Webservices_WSDL.RemarketingResponse();
        VMT_Webservices_WSDL.ResponseAssetDetails_element respElemAsset = new VMT_Webservices_WSDL.ResponseAssetDetails_element();
        VMT_Webservices_WSDL.RequestAssetDetails_element elemAsset = new VMT_Webservices_WSDL.RequestAssetDetails_element();               
        VMT_Webservices_WSDL.Response_Status_element status = new VMT_Webservices_WSDL.Response_Status_element();
        VMT_Webservices_WSDL.RequestAssetConfigurationDetails_element elemAssetConfigDetails = new VMT_Webservices_WSDL.RequestAssetConfigurationDetails_element();
        VMT_Webservices_WSDL.RequestAsset_element reqAssets = null;
        VMT_Webservices_WSDL.RequestAssetConfiguration_element elemAssetConfig = null;
        List<VMT_Webservices_WSDL.RequestAssetConfiguration_element> listAssetConfigs = new List<VMT_Webservices_WSDL.RequestAssetConfiguration_element>();
        //JTM ALM 1967: Removing PCL_NI__c and replacing PCL_CV__c with Collateral_Value__c
        Contract_c__c objContract = [Select Name, Assets_Pending_Valuation__c, SOURCE__c, Country_Code__c, Collateral_Value__c from Contract_c__c where Id =: contractNum].get(0); 
        String TimeStamp;
       // system.debug('Country Code 1st assignment: ' + reqAssetCountry);
       // system.debug('Length of country code: ' + reqAssetCountry.length());
        for (Asset__c req : listAsset) {
                                       
                reqAssets = new VMT_Webservices_WSDL.RequestAsset_element();
                     
               reqAssets.RequestAssetCost = req.Equipment_Cost__c.toPlainString();
                reqAssets.RequestAssetId = req.Id; 
                system.debug('request id = ' + req.Id);
                reqAssets.RequestAssetSerialNumber = req.SerialNumber__c;
                reqAssets.RequestAssetComments = req.ASSETDETAILDESCR__c;
            	if(req.PL_Machine_Status_TimeStamp__c != NULL)
                {
                    TimeStamp = req.PL_Machine_Status_TimeStamp__c.format('YYYY-MM-dd HH:mm:ss');
                if(req.PL_Machine_Status_TimeStamp__c.date().daysBetween(Date.Today())<=30)
                {
            	reqAssets.RequestMachineStatusDate = TimeStamp;
            	reqAssets.RequestAssetCurrentUsage = ConverterUtil.toString(Integer.valueOf(req.Current_Hours__c));
                }
                }
                if (req.Model__c == null || req.Model__c == '') {
                    reqAssets.RequestAssetModel = 'Not Provided';
                }
                else {
                    reqAssets.RequestAssetModel = req.Model__c;
                }
                system.debug('Request Model element: ' + reqAssets.RequestAssetModel);
                if (req.Year__c == null || req.Year__c == '') {
                    reqAssets.RequestAssetYearMade = '0000';
                }
                else {
                    reqAssets.RequestAssetYearMade = req.Year__c;
                }
                if (req.Manufacturer__c == null || req.Manufacturer__c == '') {
            reqAssets.RequestAssetManufacturer = 'Not Provided';
     } 
     else if (req.Manufacturer__c == 'Cat') {
         reqAssets.RequestAssetManufacturer = 'Caterpillar';
     } 
     else if (req.Manufacturer__c == '000CAT0000'){
        reqAssets.RequestAssetManufacturer = 'Caterpillar';
     }
     else if (req.Manufacturer__c == '0001030000 CATERPILLAR'){
       reqAssets.RequestAssetManufacturer = 'Caterpillar';
     }
     else {
       reqAssets.RequestAssetManufacturer = req.Manufacturer__c;
     }                
                reqAssets.RequestAssetEquipmentType = req.Equipment_Type__c;
                for (Equipment_Attachments__c equipAttach : req.Equipment_Attachments__r){
                    elemAssetConfig = new VMT_Webservices_WSDL.RequestAssetConfiguration_element();
                    elemAssetConfig.RequestAssetConfigurationName = equipAttach.Configuration_Attachment_Name__c;
                    system.debug('Request Config: ' + elemAssetConfig);
                    listAssetConfigs.add(elemAssetConfig);
                    
                }
                
                for (Asset_Location__c assetLoc : req.Asset_Locations__r) {
                    
                    if (assetLoc.Country__c != null){
                        reqAssetCountry = assetLoc.Country__c;
                    }
                }
                elemAssetConfigDetails.RequestAssetConfiguration = listAssetConfigs;
                reqAssets.RequestAssetConfigurationDetails = elemAssetConfigDetails;
                reqCollatoral.add(reqAssets);
                
                for (VMT_Webservices_WSDL.RequestAsset_element var : reqCollatoral){
                     system.debug('Request Asset Id: ' + var.RequestAssetId + ' Model ' + var.RequestAssetModel);
                   
                    
                 }     
        }
        
        
        
        if (reqAssetCountry == null){
            reqAssetCountry = objContract.source__c;
            if (reqAssetCountry == 'US' || reqAssetCountry == 'FCC'){
                reqAssetCountry = 'USA';
           }
           else if (reqAssetCountry.length() > 2){
                reqAssetCountry = reqAssetCountry.substring(0, 2);
                
                if (reqAssetCountry == 'UK'){
                   reqAssetCountry = 'GB'; 
                }
            }
        } 
        if (reqAssetCountry == 'Canada'){
            reqAssetCountry = 'CAN';
        }
        
        system.debug('Country Code 2nd assignment: ' + reqAssetCountry);
        system.debug('Length of country code: ' + reqAssetCountry.length());
            
        elemAsset.RequestAsset = reqCollatoral;
        VMT_Webservices_WSDL.VMT service = new VMT_Webservices_WSDL.VMT();
        service.timeout_x = 120000;
        List<Asset__c> objAssets = new List<Asset__c>();
        try{
        
        
        system.debug('before clean: ' + UserInfo.getName());
            string name = clean(UserInfo.getName());
            system.debug('after clean: ' + name);
            //JTM Changed 09/07/16: Removed WS Security
            //WS_Security__c ws = [SELECT User_Name__c,Password__c, EndPoint__c from WS_Security__c where Name ='WPS' LIMIT 1];
            string baseURL = system.URL.getSalesforceBaseUrl().getHost();
            //JTM Changed 09/07/16: Removed WS Security Variables
            //respCollatoral = service.getVMTRequest(null,null,null,null,'SFDC', name ,'collateral',reqAssetCustomer,null,null,reqAssetCountry,reqAssetCountry,reqAssetCurrency,null,objContract.Name,'Potential Credit Loss',null,null,elemAsset,ws.User_Name__c,ws.Password__c, baseURL);
            respCollatoral = service.getVMTRequest(null,null,null,null,'SFDC', name ,'collateral',reqAssetCustomer,null,null,reqAssetCountry,reqAssetCountry,reqAssetCurrency,null,objContract.Name,'Potential Credit Loss',userinfo.getUserEmail(),null,elemAsset, baseURL);
            status = respCollatoral.Response_Status; 
            respElemAsset = respCollatoral.ResponseAssetDetails;
            system.debug('Status: '+ status + ' Response: ' + respCollatoral.ResponseAssetDetails);
       
                 map<String,VMT_Webservices_WSDL.ResponseAsset_element> respAssetMap = new Map<String, VMT_Webservices_WSDL.ResponseAsset_element>();
                 map<String,VMT_Webservices_WSDL.AssetResponse_element> detailsMap = new  map<String,VMT_Webservices_WSDL.AssetResponse_element>();
                List<String> responseAssets = new List<String>();
                
                
             
                for(VMT_Webservices_WSDL.ResponseAsset_element req : respElemAsset.ResponseAsset){
                    responseAssets.add(req.AssetId);
                    respAssetMap.put(req.AssetId,req);
                    
                    for(VMT_Webservices_WSDL.AssetResponse_element resp : req.AssetResponse){ 
                       
                        detailsMap.put(req.AssetId,resp);
                    }
                }
                
                
               
                objAssets = [Select Collateral_Value__c, Year__c, Model__c, Name, SerialNumber__c, Contract_Number__c, Collateral_Evaluation_Comments__c, PCL_Manual_Flag__c, Net_Investment__c,PL_Machine_Status_TimeStamp__c from Asset__c where Id IN :responseAssets];
                List<Asset__c> assetsToUpdate = new List<Asset__c>();
               
                double selectedNI = 0;
                double selectedCV = 0;
                
                for(Asset__c objAsset:objAssets){               
                    
                    objAsset.Collateral_Last_Requested_By_Email__c = UserInfo.getUserEmail();
                    
                    if (Decimal.valueOf(detailsMap.get(objAsset.Id).Amount) == 0 || Decimal.valueOf(detailsMap.get(objAsset.Id).Amount) == null) {

                            objAsset.PCL_Manual_Flag__c = True;
                            objAsset.Collateral_Evaluation_Comments__c = detailsMap.get(objAsset.Id).Comments;
                            objAsset.Collateral_Value_Last_Updated__c = System.today();
                            //This will update the asset object
                            assetsToUpdate.add(objAsset);

                        system.debug('Asset contract num: ' + objAsset.Contract_Number__c);
                        objContract.Assets_Pending_Valuation__c = TRUE;
               
                        
                        objRespResults.error = false;
                        objRespResults.lstManualResponse.add(objAsset);
                       system.debug('Asset Amount: ' + objAsset.Collateral_Value__c + ' PCL manual flag: ' + objAsset.PCL_Manual_Flag__c);
                       
                    } 
                    else {
                        system.debug('Individual Asset NI = ' + objAsset.Net_Investment__c);
                        system.debug('Individual Asset CV = ' + objAsset.Collateral_Value__c);
                        if (objAsset.Net_Investment__c == null){
                            objAsset.Net_Investment__c = 0;
                        }
                        if (objAsset.Collateral_Value__c == null){
                            objAsset.Collateral_Value__c = 0;
                        }
                        
                        objAsset.Collateral_Value__c = Decimal.valueOf(detailsMap.get(objAsset.Id).Amount);
                        objAsset.Collateral_Value_Last_Updated__c = System.today();
                        //objAsset.Collateral_Value_Last_Updated__c = Date.today();
                        objAsset.Collateral_Evaluation_Comments__c = detailsMap.get(objAsset.Id).Comments;
                        selectedNI = selectedNI + objAsset.Net_Investment__c;
                        selectedCV = selectedCV + objAsset.Collateral_Value__c;
                        // System.Debug('Comments :' + objAsset.VMT_Collateral_Evaluation_Comments__c);
                      
                        system.debug('Asset Model Response: ' + respAssetMap.get(objAsset.Id).AssetModel + ' Asset Model obj: ' + objAsset.Model__c);
                        system.debug('Asset Year Response: ' + respAssetMap.get(objAsset.Id).AssetYear + ' Asset Year obj: ' + objAsset.Year__c);
                        
                        if (objAsset.Year__c <> respAssetMap.get(objAsset.Id).AssetYear || objAsset.Model__c <> respAssetMap.get(objAsset.Id).AssetModel) {
                            if ((objAsset.Year__c <> respAssetMap.get(objAsset.Id).AssetYear) && (objAsset.Model__c <> respAssetMap.get(objAsset.Id).AssetModel)) {
                            objAsset.Collateral_Evaluation_Comments__c = objAsset.Collateral_Evaluation_Comments__c + ' The VMT collateral evaluation was calculated on a different model year (' + respAssetMap.get(objAsset.Id).AssetYear + '), and a different model (' + respAssetMap.get(objAsset.Id).AssetModel + ') based on the Serial Number.';
                            
                            } else if(objAsset.Year__c <> respAssetMap.get(objAsset.Id).AssetYear){
                              objAsset.Collateral_Evaluation_Comments__c = objAsset.Collateral_Evaluation_Comments__c + ' The VMT collateral evaluation was calculated on a different model year (' + respAssetMap.get(objAsset.Id).AssetYear + ') based on the Serial Number.';
                            } else {
                              objAsset.Collateral_Evaluation_Comments__c = objAsset.Collateral_Evaluation_Comments__c + ' The VMT collateral evaluation was calculated on a different model (' + respAssetMap.get(objAsset.Id).AssetModel + ') based on the Serial Number.';
                            }
                        }
                        assetsToUpdate.add(objAsset);
                        objRespResults.error = false;
                        objRespResults.lstAutoResponse.add(objAsset);
                        system.debug('Asset Amount: ' + objAsset.Collateral_Value__c + ' PCL Updated date: ' + objAsset.Collateral_Value_Last_Updated__c);
                    }
                            
                }
                //JTM ALM 1967: Removing PCL_NI__c and replacing PCL_CV__c with Collateral_Value__c
                //system.debug ('PCL NI = ' + selectedNI);
                system.debug ('Collateral Value = ' + selectedCV);
                //objContract.PCL_NI__c = selectedNI;
                objContract.Collateral_Value__c = selectedCV;
                //JTM ALM 1967: Make sure picklist is set to Collateral Value
                objContract.Net_Proceeds_Method__c = 'Collateral Value';
            // Added by Avinash starts on Alm 2693 collateral value code change 
            	objContract.Proceeds_Last_Reviewed_By__c = UserInfo.getUserId();
            	objContract.Proceeds_Last_Reviewed_Date__c = date.today();
            // Added by Avinash ends 
                update objContract;
                update assetsToUpdate;
               
                
        
    }catch (Exception e) {
        objRespResults.error = true;
        system.debug('Catch Block Errr :' + e.getCause() + ' ' + e.getMessage() + ' ' + e.getStackTraceString());
        return objRespResults;
    }
        return objRespResults;
          
    }
    
    
}