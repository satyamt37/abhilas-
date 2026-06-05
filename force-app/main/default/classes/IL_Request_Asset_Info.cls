/****************************************************************************************************
 *  Title: IL_Request_Asset_Info
 *  Description: Call Infolease to get Account information and update in Salesforce.com.
 *  Created By: 
 *  Created Date: 02/17/2013 
 *  Revision History:
 *  Date        Modified by     Modification Details
 *  02/17/2013  Bala Krishna    Created.
 *  Aug12,2014  Ankit G         Fixed the issue for Date parsing Line 132.  
 ****************************************************************************************************/
global class IL_Request_Asset_Info{
    static assetserviceGetassetdataSbo.AssetDataRequest reqAssetInfo = new assetserviceGetassetdataSbo.AssetDataRequest();
    static assetserviceGetassetdataSbo.AssetDataResponse AssetResponse = new assetserviceGetassetdataSbo.AssetDataResponse();
    static assetserviceGetassetdataSbo.ErrorReturn errors = new assetserviceGetassetdataSbo.ErrorReturn();
    static assetservicelibAssetservice.AssetServiceExport1_AssetServiceHttpPort callService = new assetservicelibAssetservice.AssetServiceExport1_AssetServiceHttpPort();
    static string AssetNum;
    static String reqCountry;
    static String reqCurrency;
    static String reqSource;
    static String assetId;

    //  Constructor declaration.
    public IL_Request_Asset_Info(){}

    /* 
     *  Custom exception class declaration.
     *  This custom exception is used to throw exceptions when there is any problem with Infolease callout, 
     *  or processing Infolease response
     */
    global class customException extends Exception{}

    /* 
     *  Webservice method which is being called from Update Customer Button Javascript on FPD Asset object.
     *  This method takes Salesforce's FPD Asset values as input, makes call out to Infolease.
     *  Response from Infolease is received as object of type assetserviceGetassetdataSbo.AssetDataResponse.
     *  Process the response received from Infolease, update Salesforce's FPD Asset record with response from Infolease. 
     */ 
    webservice static string  fetchAssetInfo(string inAssetNum, string inCountry, string inCurrency, string inSource, id inId){
        try{
            assetNum = inAssetNum;
            reqCountry = inCountry;
            reqCurrency = inCurrency;
            reqSource = inSource;
            assetId = inId;

            //  Populate request data.
            assetReqData(assetNum);

            //  Call method to Make callout to Infolease.
            calloutInfolease();

            //  Call method to Process Infolease response.
            updateAsset(AssetResponse, assetId);

            // Return message to display information on the UI.
            return system.label.IL_FPD_Asset_Update_Success;
        }catch(Exception e){
            return e.getMessage();
        }
    }


    //  Method to populate Infolease request data information.
    public static void assetReqData(string aNum){
        reqAssetInfo.AssetNumber = AssetNum;
        //getAssetInfo.RequestType = '';
        //getAssetInfo.SourceID = '';
        reqAssetInfo.Misc1 = '';
        reqAssetInfo.Misc2 = '';    
    }

    //  Makes callout to Infolease.
    public static void calloutInfolease(){
        try{
        	//WS_Security__c ws = [SELECT User_Name__c,Password__c, EndPoint__c from WS_Security__c where Name ='WPS' LIMIT 1];
            //AssetResponse = callService.getAssetDataObject(reqAssetInfo, reqSource, reqCountry, reqCurrency, ws.User_Name__c, ws.Password__c);
            //JTM Change 09/07/16
            AssetResponse = callService.getAssetDataObject(reqAssetInfo, reqSource, reqCountry, reqCurrency);
            system.debug('Response In class :::' + AssetResponse);
        }catch(Exception e){
            throw new customException(system.label.IL_FPD_Asset_Update_ErrCallout);
        }   
    }   


    /*
     *  Supporting method to process Infolease response.
     *  If there are any error messages received from Infolease, those will be processed and thrown Exception on application UI.
     */
    public static void updateAsset(assetserviceGetassetdataSbo.AssetDataResponse objResponse, id reqId) {
        assetserviceGetassetdataSbo.AssetInfo AssetInfo = new assetserviceGetassetdataSbo.AssetInfo();

        list<assetserviceGetassetdataSbo.ErrorReturn> errorsRet = objResponse.ErrorReturn;

        //  Check for erorr message from Infolease and throw exception.
        if(errorsRet != null && !errorsRet.isEmpty()){
            assetserviceGetassetdataSbo.ErrorReturn firstError = errorsRet.get(0);
            throw new customException(firstError.ErrorMessage);
        }

        AssetInfo = objResponse.AssetInfo;

        //  Fetch FPD Asset record from Salesforce. Update field values with data received from Infolease.
        try{
            Asset__c objAsset = [Select name,SerialNumber__c,Model__c,Asset_Description__c,Manufacturer__c,Year__c,Asset_Status__c,Purchase_Option__c,Purchase_Option_Date__c,Purchase_Option_Amount__c,Usage_Type__c from Asset__c where Id=: reqId limit 1]; 
            system.debug('Asset model:::' + AssetInfo.ModelNumber);
            if(string.isNotEmpty(AssetInfo.ModelNumber) && string.isNotBlank(AssetInfo.ModelNumber))
                objAsset.Model__c = AssetInfo.ModelNumber;

            if(string.isNotEmpty(AssetInfo.SerialNumber) && string.isNotBlank(AssetInfo.SerialNumber))
                objAsset.SerialNumber__c = AssetInfo.SerialNumber;

            if(string.isNotEmpty(AssetInfo.AssetDescription) && string.isNotBlank(AssetInfo.AssetDescription))
                objAsset.Asset_Description__c = AssetInfo.AssetDescription;

            if(string.isNotEmpty(AssetInfo.Manufacture) && string.isNotBlank(AssetInfo.Manufacture))
                objAsset.Manufacturer__c = AssetInfo.Manufacture;

            if(string.isNotEmpty(AssetInfo.YearManufactured) && string.isNotBlank(AssetInfo.YearManufactured))
                objAsset.Year__c = AssetInfo.YearManufactured;

            if(string.isNotEmpty(AssetInfo.AssetStatus) && string.isNotBlank(AssetInfo.AssetStatus))
                objAsset.Asset_Status__c = AssetInfo.AssetStatus;

            if(string.isNotEmpty(AssetInfo.PurchaseOption) && string.isNotBlank(AssetInfo.PurchaseOption))
                objAsset.Purchase_Option__c = AssetInfo.PurchaseOption;

            system.debug('Asset date:::' + AssetInfo.PurchaseOptionDate);

            if(string.isNotEmpty(AssetInfo.PurchaseOptionAmount) && string.isNotBlank(AssetInfo.PurchaseOptionAmount) && AssetInfo.PurchaseOptionAmount.isNumeric())
                objAsset.Purchase_Option_Amount__c = Decimal.valueOf(AssetInfo.PurchaseOptionAmount);

            if(string.isNotEmpty(AssetInfo.PurchaseOptionDate) && string.isNotBlank(AssetInfo.PurchaseOptionDate))
                objAsset.Purchase_Option_Date__c = UtilityCRMService.parseDate(AssetInfo.PurchaseOptionDate);

            system.debug('Asset code:::' + AssetInfo.UsageCode);

            if(string.isNotEmpty(AssetInfo.UsageCode) && string.isNotBlank(AssetInfo.UsageCode))
                objAsset.Usage_Type__c = AssetInfo.UsageCode;

            update objAsset;
        }catch(Exception e){
            throw new customException(system.label.IL_FPD_Asset_Update_ErrProcess);
        }
    } 
}