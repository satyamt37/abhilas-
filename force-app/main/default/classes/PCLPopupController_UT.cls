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
 * See the Apex Language Reference for more information about Testing and Code Coverage
 */
/******************************************************************************************
 * Modification: Addded System.assert
 ******************************************************************************************/
@isTest(seealldata=false)
private class PCLPopupController_UT {

    static Account account1 ;    
    static Contract_c__c contract1 ;
    //static Contract_c__c contract2 ;
    //static Contract_c__c contract3 ;
    static Asset__c fpdAssetAuto ;
    static Asset__c fpdAssetAuto1 ;
    static Asset__c fpdAssetAuto2 ;
    static Asset__c fpdAssetAuto3 ;
    static Asset__c fpdAssetMan ;
    static Equipment_Attachments__c equipAttach;
    static VMTWebService.ResponseResults results1 = new VMTWebService.ResponseResults();
    static VMTWebService.ResponseResults results2 = new VMTWebService.ResponseResults();
    static List<Asset__c> lstManualFpdAsset = new List<Asset__c>() ;
    static List<Asset__c> lstAutoFpdAsset = new List<Asset__c>() ;
    static List<PCLPopupController.assetwrapper> lstAssets = new List<PCLPopupController.assetwrapper>();
    static PCLPopupController.assetwrapper fpdassetWrapper = new PCLPopupController.assetwrapper(fpdAssetAuto);
	 
     public static testMethod void testPCLPopupController() {
         insertTestData() ;
         ApexPages.currentPage().getParameters().put('contractId',contract1.id);
         test.startTest() ;
         PCLPopupController PCLController = new PCLPopupController(); 
         
         PCLController.message = 'test';
         PCLController.messagetype = 'test';
         PCLController.manualListResults = new List<Asset__c>();
         PCLController.autoListResults = new List<Asset__c>();
         PCLController.contractNum = contract1.Id ;
         PCLController.reqAssetCurrency = contract1.CurrencyIsoCode ;
         PCLController.reqAssetCustomer = account1.Id ;
         PCLController.GetManualListResults(lstAutoFpdAsset);
         PCLController.GetAutoListResults(lstAutoFpdAsset);
         PCLController.GetManualAssets() ;
         PCLController.getInActiveAssets();
         PCLController.getActiveAssets();

         //PCLController.getAssets();
         PCLController.assetlist.addall(lstAssets);
         for(PCLPopupController.assetwrapper wrapper: PCLController.ActiveAssetList){
             wrapper.selected = true;
         }
         
         for(PCLPopupController.assetwrapper wrapper: PCLController.InactiveAssetList){
             wrapper.selected = true;
         }
         
         PCLController.getSelected();
        PCLController.GetSelectedAssets();
         
         Test.setMock(WebServiceMock.class, new utilTestMockCallout.VMTWebServiceMock());
         
         PCLController.collateralValues();
         
         PCLController.collateralValues();
         PCLController.selectedAssets = new List<Asset__c>();
         PCLController.GetSelectedAssets();
         System.assertEquals(NULL, PCLController.GetSelectedAssets());
         VMTWebService.ResponseResults result = new VMTWebService.ResponseResults();
         result.error = true;
         PCLController.processAssets(result);
         System.assertEquals(FALSE,  PCLController.processAssets(result));
         
         test.stopTest();
 
     } 
     
    static void insertTestData(){
        
        CRM_Endpoints__c obj = new CRM_Endpoints__c();
        obj.name= 'EIS';
        obj.EndPoint_URL__c = 'test';
        insert obj;
        
        RecordType objRecordType = [select Id from RecordType where developername = 'Additional_Collateral'].get(0);
        RecordType objRecordType1 = [select Id from RecordType where developername = 'Non_VisionLink'].get(0);
        account1 = utilTestCRMService.createAccount('Test Account 1', 'USD') ;
        contract1 = utilTestCRMService.createContract('Test Contract 1', 'USD') ;
        
        
        contract1.Account__c = account1.id ;
        contract1.SOURCE__c = 'UK_TEST';
        update contract1;
        insert new WS_Security__c (name = 'WPS', User_Name__c = 'testuser', Endpoint__c = 'endpoint');
        
        /*contract2 = utilTestCRMService.createContract('Test Contract 2', 'GBP') ;
        contract2.Account__c = account1.id ;
        contract2.Country_Code__c = 'RU';
        update contract2;
        
        contract3 = utilTestCRMService.createContract('Test Contract 3', 'USD') ;
        contract3.Account__c = account1.id;
        contract3.SOURCE__c = 'Canada';
        update contract3;*/
        
        
            fpdAssetAuto = utilTestCRMService.createFPDAsset('Test Asset Name 1', account1.id, 'Cat', '2013', 'DS4', contract1.id) ;
            equipAttach = utilTestCRMService.creatrAttachments('4x2', fpdAssetAuto.id);
            fpdAssetAuto.PCL_Manual_Flag__c = false ;
        	fpdAssetAuto.Net_Investment__c = 100;
        	fpdAssetAuto.Equipment_Cost__c = 2000;
        	fpdAssetAuto.RecordTypeId = objRecordType1.id;
        	lstAutoFpdAsset.add(fpdAssetAuto);   
       
            fpdAssetAuto1 = utilTestCRMService.createFPDAsset('Test Asset Name 2', account1.id, null, null, null, contract1.id) ;
            fpdAssetAuto1.PCL_Manual_Flag__c = false ;
        	fpdAssetAuto1.Net_Investment__c = 200;
        	fpdAssetAuto1.Equipment_Cost__c = 2000;
        	fpdAssetAuto1.RecordTypeId = objRecordType1.id;
        	fpdAssetAuto1.Inventory_Date__c = system.today();
        	lstAutoFpdAsset.add(fpdAssetAuto1);    
                
          
          
          
            fpdAssetAuto2 = utilTestCRMService.createFPDAsset('Test Asset Name', account1.id, '0001030000 CATERPILLAR', '2014', 'Ds', contract1.id) ;
            fpdAssetAuto2.PCL_Manual_Flag__c = false ;
        	fpdAssetAuto2.Net_Investment__c = 200;
        	fpdAssetAuto2.Equipment_Cost__c = 2000;
        	fpdAssetAuto2.RecordTypeId = objRecordType.id;
        	lstAutoFpdAsset.add(fpdAssetAuto2);
        	
        	fpdAssetAuto3 = utilTestCRMService.createFPDAsset('Test Asset Name', account1.id, '0001030000 CATERPILLAR', '2014', 'Ds', contract1.id) ;
            fpdAssetAuto3.PCL_Manual_Flag__c = true ;
            fpdAssetAuto3.Net_Investment__c = 200;
            fpdAssetAuto3.Equipment_Cost__c = 2000;
            fpdAssetAuto3.RecordTypeId = objRecordType.id;
            lstAutoFpdAsset.add(fpdAssetAuto3);
          	
          
       
       
        
        update lstAutoFpdAsset;
        
        
        
        for(integer i=0; i<4; i++){
        fpdAssetMan = utilTestCRMService.createFPDAsset('Test Asset Name', account1.id, null, null, '2013', contract1.id) ;
        
        fpdAssetMan.PCL_Manual_Flag__c = true ;
        lstManualFpdAsset.add(fpdAssetMan);
        }
        update lstManualFpdAsset;
        
        for(Asset__c asset: lstAutoFpdAsset){
            fpdassetWrapper = utilTestCRMService.createAssetWrapper(asset);
            fpdassetWrapper.selected = true;
            lstAssets.add(fpdassetWrapper);
        }
        
    }
}