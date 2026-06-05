global class VMT_Manual_Delayed_Response{

   global class ResponseAsset_element {
        webservice String AssetId;
        webservice String AssetManufacturer;
        webservice String AssetModel;
        webservice String AssetYear;
        webservice String AssetSerial;
        webservice String AssetVIN;
        webservice String AssetGPS;
        webservice String ExpirationDate;
        webservice AssetResponse_element[] AssetResponse;
       
    }
    global class SendResidualException_element {
        webservice RemarketingResponse RemarketingResponse;
       
    }
    global class SendResidualExceptionResponse_element {
        webservice SendManualDelayedResponse SendResidualExceptionResponse;
        
    }
    global class SendCollateralResponse_element {
        webservice SendManualDelayedResponse SendCollateralResponse;
        
    }
    global class SendCollateral_element {
        webservice RemarketingResponse RemarketingResponse;
       
    }
    global class ResponseAssetDetails_element {
        webservice ResponseAsset_element[] ResponseAsset;
      
    }
    global class Response_Status_element {
        webservice String Response_Code;
        webservice String Response_Message;
        webservice String Response_Severity;
        
    }
    global class RemarketingResponse {
        webservice String ResponseSourceId;
        webservice String ResponseVMTId;
        webservice String ResponseDealId;
        webservice String ResponseReturnURL;
        webservice ResponseAssetDetails_element ResponseAssetDetails;
        webservice Response_Status_element Response_Status;
       
    }
    global class SendManualDelayedResponse {
        webservice String Response_Code;
        webservice String Response_Message;
        webservice String Response_Severity;
       
    }
    global class AssetResponse_element {
        webservice String Term;
        webservice String Amount;
        webservice String Currency_x;
        webservice String AuthorizedBy;
        webservice String Comments;
        webservice String ExpirationDate;

    }
    
    global class SFDCResponse {
        webservice String SFDC_Response_Code;
        webservice String SFDC_Response_Message;
        webservice String SFDC_Response_Severity;
    }
    webservice static SFDCResponse updateCollatoral(List<RemarketingResponse> resp) {
        
        String FPDAssetId;
        Asset__c objAsset = new Asset__c();
        Contract_c__c objContract = new Contract_c__c();
        List<Asset__c> chkManualAssets = new List<Asset__c>();
        SFDCResponse response = new SFDCResponse();
        
        
        Id assetId;
        for (RemarketingResponse respRemarketing : resp)
        {
           for(ResponseAsset_element elemAsset : respRemarketing.ResponseAssetDetails.ResponseAsset)
           {
              assetId = elemAsset.AssetId;  
           }
        }
        
        System.debug('Asset ID: ' +assetId);
        System.debug('resp list: ' + resp);
        
        List<Asset__c> assetsToUpdate = new list<Asset__c>();
        
       
        Map<id,Asset__c> objAssetMap = new Map<id,Asset__c>([Select Collateral_Value__c, Collateral_Last_Requested_By_Email__c, Collateral_Evaluation_Comments__c, Contract_Number__c, PCL_Manual_Flag__c, Net_Investment__c from Asset__c where Id = :assetId]);
        System.debug('Map : ' + objAssetMap);
        
        String objContractNum = objAssetMap.get(assetId).Contract_Number__c;
        
        //JTM ALM 1967: Removing PCL_NI__c and replacing PCL_CV__c with Collateral_Value__c
        objContract = [Select Assets_Pending_Valuation__c, Collateral_Value__c from Contract_c__c where Id = :objContractNum].get(0);
        if (objContract.Collateral_Value__c == null){
            objContract.Collateral_Value__c = 0;
        }
        //if (objContract.PCL_NI__c == null){
        //    objContract.PCL_NI__c = 0;
        //}
        //JTM ALM 1967: end of modifcations
        System.debug('Contract : ' + objContract);          
        for (RemarketingResponse respRemarketing : resp)
        {
            system.debug('resp Loop :' + respRemarketing.ResponseAssetDetails.ResponseAsset);
           for(ResponseAsset_element elemAsset : respRemarketing.ResponseAssetDetails.ResponseAsset)
           {
               system.debug('respRemarketing Loop :' + elemAsset.AssetResponse);
               
               objAsset = objAssetMap.get(elemAsset.AssetId);
               
               system.debug('objAsset :' + objAsset);
               
               for(AssetResponse_element assetDetails : elemAsset.AssetResponse)
               {
                System.debug('assetDetails Loop' +assetDetails);
                   try{
                    objAsset.PCL_Manual_Flag__c = FALSE;
                    objAsset.Collateral_Value_Last_Updated__c = System.today();
                    objAsset.Collateral_Value__c = Decimal.valueOf(assetDetails.Amount);
                    objAsset.Collateral_Evaluation_Comments__c = assetDetails.Comments;
                    
                    //JTM ALM 1967: Removing PCL_NI__c and replacing PCL_CV__c with Collateral_Value__c
                    objContract.Collateral_Value__c += objAsset.Collateral_Value__c;
                    //objContract.PCL_NI__c += objAsset.Net_Investment__c;
                    assetsToUpdate.add(objAsset);
                    
                       
                  
                    } catch(DmlException e) {
                        response.SFDC_Response_Code = 'SFDC100000';
                        response.SFDC_Response_Message = 'Error Cause: ' + e.getCause() + 'Error message: ' + e.getMessage();
                        response.SFDC_Response_Severity = 'Error';
                        return response;
                    }
                                  
               }
           } 
        }
        
        update assetsToUpdate;
        for(Asset__c a:assetsToUpdate){
            sendNotificationEmail(a);
        }
        chkManualAssets = [Select Collateral_Value__c, Contract_Number__c, PCL_Manual_Flag__c from Asset__c where Contract_Number__c = :objContract.id and PCL_Manual_Flag__c = True];
        
        if (chkManualAssets.isEmpty() || chkManualAssets.size() == 0) {
                       objContract.Assets_Pending_Valuation__c = FALSE;   
                   }
        //JTM ALM 1967: Make sure picklist is set to Collateral Value
        objContract.Net_Proceeds_Method__c = 'Collateral Value';
        update objContract;
           response.SFDC_Response_Code = 'SFDC100001';
           response.SFDC_Response_Message = 'Collateral Value Successfully Updated in Salesforce';
                   response.SFDC_Response_Severity = 'Info';
                   return response;  
    }
    
    public static void sendNotificationEmail(Asset__c asset){
         
        System.debug('assetID: '+asset.Id);
        String toAddress = asset.Collateral_Last_Requested_By_Email__c;
        System.debug('Email:' + asset.Collateral_Last_Requested_By_Email__c);
        EmailTemplate templateId = [Select id from EmailTemplate where name = 'VMT Manual Valuation Complete'];
        Asset__c a = [select id, Account__r.id  from Asset__c where id =: asset.id limit 1];
        Contact tempContact = new Contact(email=toAddress, firstName='Temp', lastName='Temp', Reason_for_No_Email__c ='Does not have email address',
            Reason_for_No_Mobile_Number__c ='Does not have mobile number.', accountid = a.account__r.id,
            Contact_Type__c ='Customer',Country_of_Residence__c ='United States',
            Contact_Source__c ='Online' );
        insert tempContact;
        
        Messaging.SingleEmailMessage msg = new Messaging.SingleEmailMessage();
        msg.setTemplateId(templateid.id);
        msg.setTargetObjectId(tempContact.Id);
        msg.setWhatId(asset.Id);
        msg.setSaveAsActivity(false);
        Messaging.sendEmail(new Messaging.SingleEmailMessage[] { msg });
        
        delete tempContact;
        
    }
    
}