/**
 * This class contains unit tests for validating the behavior of Apex classes
 * and triggers.
 *
 * Unit tests are class methods that verify whether a particular piece
 * of code is working properly. Unit test methods take no arguments,
 * commit no data to the database, and are flagged with the testMethod
 * keyword in the method definition.
 *
 * All test methods in an organization are executed whenever Apex code is deployed
 * to a production organization to confirm correctness, ensure code
 * coverage, and prevent regressions. All Apex classes are
 * required to have at least 75% code coverage in order to be deployed
 * to a production organization. In addition, all triggers must have some code coverage.
 * 
 * The @isTest class annotation indicates this class only contains test
 * methods. Classes defined with the @isTest annotation do not count against
 * the organization size limit for all Apex scripts.
 *
 * See the Apex Language Reference for more information about Testing and Code Coverage.
 */
@isTest
private class VMT_Manual_Delayed_Response_UT {

    static VMT_Manual_Delayed_Response.AssetResponse_element assetRespEle = new VMT_Manual_Delayed_Response.AssetResponse_element();
    static VMT_Manual_Delayed_Response.ResponseAsset_element respAssetEle = new VMT_Manual_Delayed_Response.ResponseAsset_element();
    static List<VMT_Manual_Delayed_Response.AssetResponse_element> lstAssetRespEle = new List<VMT_Manual_Delayed_Response.AssetResponse_element>();
    static List<VMT_Manual_Delayed_Response.ResponseAsset_element> lstrespAssetEle = new List<VMT_Manual_Delayed_Response.ResponseAsset_element>();
    static VMT_Manual_Delayed_Response.ResponseAssetDetails_element respAssetDetailsEle = new VMT_Manual_Delayed_Response.ResponseAssetDetails_element();
    static VMT_Manual_Delayed_Response.RemarketingResponse remarketingResponse = new VMT_Manual_Delayed_Response.RemarketingResponse();
    static VMT_Manual_Delayed_Response.SendManualDelayedResponse sendManDelayedResp = new VMT_Manual_Delayed_Response.SendManualDelayedResponse();
    static VMT_Manual_Delayed_Response.Response_Status_element respStatusEle = new VMT_Manual_Delayed_Response.Response_Status_element();
    static VMT_Manual_Delayed_Response.SendCollateral_element sendCollateralEle = new VMT_Manual_Delayed_Response.SendCollateral_element();
    static VMT_Manual_Delayed_Response.SendCollateralResponse_element sendCollateralRespEle = new VMT_Manual_Delayed_Response.SendCollateralResponse_element();
    static VMT_Manual_Delayed_Response.SendResidualException_element sendResidualExcepEle = new VMT_Manual_Delayed_Response.SendResidualException_element();
    static VMT_Manual_Delayed_Response.SendResidualExceptionResponse_element sendResidualExcepResp = new  VMT_Manual_Delayed_Response.SendResidualExceptionResponse_element();
    
    static Asset__c fpdAssetMan ;
    static Account account1 ;    
    static Contract_c__c contract1 ;
    
    static testMethod void testVMTManualResponse() {
        // TO DO: implement unit test
       // respAssetEle
       List<VMT_Manual_Delayed_Response.RemarketingResponse> lstRemarketingResp = new List<VMT_Manual_Delayed_Response.RemarketingResponse>();
       createResponseData();
       
       test.startTest();
       lstRemarketingResp.add(remarketingResponse);
       VMT_Manual_Delayed_Response.updateCollatoral(lstRemarketingResp);
       test.stopTest();
       
    }
    
    static void createResponseData() {
        account1 = utilTestCRMService.createAccount('Test Account 2', 'USD') ;
        contract1 = utilTestCRMService.createContract('Test Contract 2', 'USD') ;
        contract1.Account__c = account1.id ;
        update contract1;
        
        
        fpdAssetMan = utilTestCRMService.createFPDAsset('Test Asset Name', account1.id, null, null, '2013') ;
        fpdAssetMan.Contract_Number__c = contract1.id;
        fpdAssetMan.PCL_Manual_Flag__c = true ;
        fpdAssetMan.Collateral_Last_Requested_By_Email__c = 'IT-CRM@cat.com';
        fpdAssetMan.Net_Investment__c = 10000;
        update fpdAssetMan;
        
        assetRespEle.Term = '60';
        assetRespEle.Amount = '200030';
        assetRespEle.Currency_x = 'USD';
        assetRespEle.AuthorizedBy = 'James Collins';
        assetRespEle.Comments = 'Evaluation based on model and year provided.';
        lstAssetRespEle.add(assetRespEle);
        
        respAssetEle.AssetId = fpdAssetMan.Id;
        respAssetEle.AssetManufacturer = 'Caterpillar';
        respAssetEle.AssetModel = 'D4';
        respAssetEle.AssetYear = '2011';
        respAssetEle.AssetSerial = 'Test34598';
        respAssetEle.AssetVIN = 'Test';
        respAssetEle.AssetGPS = 'Test';
        respAssetEle.AssetResponse = lstAssetRespEle;
        
        lstrespAssetEle.add(respAssetEle);
        
        respAssetDetailsEle.ResponseAsset = lstrespAssetEle;
        
        remarketingResponse.ResponseSourceId = 'SFDC';
        remarketingResponse.ResponseVMTId = '23456';
        remarketingResponse.ResponseDealId = '1287';
        remarketingResponse.ResponseReturnURL = 'salesforce.cat.com';
        remarketingResponse.ResponseAssetDetails = respAssetDetailsEle;
        
        respStatusEle.Response_Code = 'Test';
        respStatusEle.Response_Message = 'Collateral amount sent.';
        respStatusEle.Response_Severity = 'Info';
        
        sendManDelayedResp.Response_Code = 'Test';
        sendManDelayedResp.Response_Message = 'Collateral amount sent.';
        sendManDelayedResp.Response_Severity = 'Info';
        
        sendCollateralRespEle.SendCollateralResponse = sendManDelayedResp;
        sendResidualExcepResp.SendResidualExceptionResponse = sendManDelayedResp;
        sendResidualExcepEle.RemarketingResponse = remarketingResponse;
        
        remarketingResponse.Response_Status = respStatusEle;
        sendCollateralEle.RemarketingResponse = remarketingResponse;
        
    }
    
}