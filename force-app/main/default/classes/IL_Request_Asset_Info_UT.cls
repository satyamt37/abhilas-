/****************************************************************************************************
 *  Title: IL_Request_Asset_Info_UT
 *  Description: Test code coverage for IL_Request_Asset_Info
 *  Created By: 
 *  Created Date: 02/17/2013 
 *  Revision History:
 *  Date        Modified by     Modification Details
 *  02/17/2013  Rajendiran K    Test class created for test code coverate for IL_Request_Asset_Info
 ****************************************************************************************************/
@isTest
public class IL_Request_Asset_Info_UT {

    //  variable declaration.
    static Account newAccount;
    static Asset__c newAsset;

    /*  
     *  Main Test method.
     *  This method makes call to test data creation method to create/update test data.
     *  Execute APEX testing.
     */
    static testMethod void IL_Request_Asset_Info_UT() {

        //  Call test data creation method.
        insertTestData();

        Test.startTest();

        assetserviceGetassetdataSbo.AssetDataResponse assetResponse = new assetserviceGetassetdataSbo.AssetDataResponse();
        assetserviceGetassetdataSbo.AssetInfo obj = new assetserviceGetassetdataSbo.AssetInfo();    
        obj.ModelNumber = '1234'; 
        obj.SerialNumber = '1234';
        obj.AssetDescription = '1234';
        obj.Manufacture = '1234';
        obj.YearManufactured = '1234';
        obj.AssetStatus = '1234';
        obj.PurchaseOption = '1234';   
        obj.PurchaseOptionAmount = '1234';    
        obj.PurchaseOptionDate = '1234';    
        obj.UsageCode = '1234';  
        assetResponse.AssetInfo = obj;
        //  Instantiate callout class.
        IL_Request_Asset_Info assetIL = new IL_Request_Asset_Info();

        //  Call to main webservice method without mock data. This will fail to make Infolease call.
        String retResp1 = IL_Request_Asset_Info.fetchAssetInfo('3', 'US', 'USD', 'CRM', newAsset.Id);

        //  Set mock webservice callout return.
        Test.setMock(WebServiceMock.class, new utilTestMockCallout.ILRequestAssetMock());

        //  Call to main webservice callout method.
        String retResp2 = IL_Request_Asset_Info.fetchAssetInfo('3', 'US', 'USD', 'CRM', newAsset.Id);
        Asset__c assetRec = [Select id, name, model__c, Year__c From Asset__c Where id =:newAsset.Id];
        system.assertNotEquals(assetRec.Year__c, null);

        //  Call response processing method with incorrect Id. This will go to exception block.
        try{
            IL_Request_Asset_Info.updateAsset(assetResponse, newAsset.Id);
        }catch(Exception e){
            system.assertEquals(system.label.IL_FPD_Asset_Update_ErrProcess, e.getMessage());
        }

        //  Set up error data for Infolease response object.
        assetserviceGetassetdataSbo.ErrorReturn errorRet = new assetserviceGetassetdataSbo.ErrorReturn();
        errorRet.ErrorMessage = 'No matching records found in Infolease :::' ;
        assetserviceGetassetdataSbo.ErrorReturn[] errorLst = new List<assetserviceGetassetdataSbo.ErrorReturn>();
        errorLst.add(errorRet);
        assetResponse.ErrorReturn = errorLst;

        //  Call response processing method with error return from Infolease.
        try{
            IL_Request_Asset_Info.updateAsset(assetResponse, newAsset.Id);
        }catch(Exception e){
            system.debug('Error at Infolease :::' + e.getMessage());
        }
        
        new assetserviceGetassetdataSbo.AssetFilings();
        new assetserviceGetassetdataSbo.AssetLocation();
        new assetserviceGetassetdataSbo.AssetComments();
        new assetserviceGetassetdataSbo.AttachmentInfo();
        new assetserviceGetassetdataSbo.CurrentLocation();
        
        new assetservicelibAssetservice.getGCSSSubsidyList_element();
        new assetservicelibAssetservice.getGCSSValidateResponse_element();
        new assetservicelibAssetservice.getAssetData_element();
        new assetservicelibAssetservice.getAssetDataResponse_element();
        new assetservicelibAssetservice.getSalesTaxInfo_element();
        new assetservicelibAssetservice.getSerialNumber_element();
        new assetservicelibAssetservice.getGCSSSubsidyListResponse_element();
        new assetservicelibAssetservice.getSunsetClauseResponse_element();
        new assetservicelibAssetservice.getSalesTaxInfoResponse_element();
        new assetservicelibAssetservice.getGCSSValidate_element();
        new assetservicelibAssetservice.getSerialNumberResponse_element();
        new assetservicelibAssetservice.getSunsetClause_element();
        assetservicelibAssetservice.AssetServiceExport1_AssetServiceHttpPort serv = new assetservicelibAssetservice.AssetServiceExport1_AssetServiceHttpPort();
        try{
           serv.getGCSSValidate('1', '1', '1', '1'); 
        }catch(Exception e){}
        try{
           serv.getSalesTaxInfo('1', '1', '1', '1'); 
        }catch(Exception e){}        
        try{
           serv.getSunsetClause('1', '1', '1', '1'); 
        }catch(Exception e){} 
        try{
           serv.getAssetData('1', '1', '1', '1'); 
        }catch(Exception e){} 
        try{
           serv.getGCSSSubsidyList('1', '1', '1', '1'); 
        }catch(Exception e){} 
        try{
           serv.getSerialNumber('1', '1', '1', '1'); 
        }catch(Exception e){} 
        try{
        	//JTM Changed 09/07/16: Removed WS Security Variables
            //serv.getAssetDataObject(new assetserviceGetassetdataSbo.AssetDataRequest(), '1', '1', '1','username', 'password');
           serv.getAssetDataObject(new assetserviceGetassetdataSbo.AssetDataRequest(), '1', '1', '1'); 
        }catch(Exception e){}                                                       

        Test.stopTest();
    } 

    // Test data creation method.
    static void insertTestData(){
        utilTestCRMService.createCRMEndPoint();
        newAccount = utilTestCRMService.createAccount('A-0001', 'USD');
        newAsset = utilTestCRMService.createFPDAsset('AST-0001', newAccount.id, 'CAT', '2014', '2014');        
    }
}