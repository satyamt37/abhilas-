// June 2021 -- Test comment to test PCL Change Tracking.  
public class PCLPopupController
{     
    public string contractNum;
    public string country;
    public String reqAssetCurrency;
    public string reqAssetCustomer;
    public List<assetwrapper> assetList = new List<assetwrapper>();
    
    public List<assetwrapper> ActiveAssetList = new List<assetwrapper>();
    public List<assetwrapper> inActiveAssetList = new List<assetwrapper>();
    
    public List<Asset__c> assetsToGet = new List<Asset__c>();
    
    
    public List<Asset__c> selectedAssets = new List<Asset__c>();
    public List<Asset__c> manualList{ get; set; }
    public String message{ get; set; }
    public String messagetype {get; set;}
    public List<Asset__c> manualListResults{ get; set; }
    public List<Asset__c> autoListResults{ get; set; }
    VMTWebService.ResponseResults result = new VMTWebService.ResponseResults();
    
    public static List<VMT_Webservices_WSDL.RequestAsset_element> arrAssets = new List<VMT_Webservices_WSDL.RequestAsset_element>();      
 
 public PCLPopupController (){
    string test;
    contractNum = ApexPages.currentPage().getParameters().get('contractId');
    country = ApexPages.currentPage().getParameters().get('country');
    reqAssetCurrency = ApexPages.currentPage().getParameters().get('contractCurrency');
    reqAssetCustomer = ApexPages.currentPage().getParameters().get('accountName');
    
    populateAssetList();
    
    manualList = new List<Asset__c>();
    GetManualAssets();
    }
    
   
    public List<Asset__c> GetManualListResults(List<Asset__c> respManualList)
    {
        manualListResults = respManualList;
        return manualListResults;
    }
    
    public List<Asset__c> GetAutoListResults(List<Asset__c> respAutoList)
    {
        autoListResults = respAutoList;
        return autoListResults;
    }


    public List<Asset__c> GetManualAssets()
    {
        
        
        List<Asset__c> manAssetsToGet = [select Id, Name, Collateral_Evaluation_Comments__c, PCL_Manual_Flag__c, Net_Investment__c, Collateral_Value__c, Collateral_Value_Last_Updated__c, SerialNumber__c, Equipment_Type__c, Model__c, Year__c, Manufacturer__c, CurrencyIsoCode, Site_Country__c, ASSETDETAILDESCR__c,PL_Machine_Status_TimeStamp__c from Asset__c WHERE Contract_Number__c =: contractNum and PCL_Manual_Flag__c = True];    
        for(Asset__c a: manAssetsToGet){
            manualList.add(a);  
        } 
        return manualList;
    }
    
    
    public void populateAssetList(){
        String test;
        assetList.clear();       
        RecordType objRecordType = [select Id from RecordType where developername = 'Additional_Collateral'].get(0);  
        assetsToGet = [select Id, Name,Equipment_Cost__c, Collateral_Evaluation_Comments__c, PCL_Manual_Flag__c, SerialNumber__c,  Net_Investment__c, Collateral_Value__c, Collateral_Value_Last_Updated__c, Equipment_Type__c, Model__c, Year__c, Manufacturer__c, CurrencyIsoCode, Site_Country__c,Disposition_Date__c,Inventory_Date__c, ASSETDETAILDESCR__c, PL_Machine_Status_TimeStamp__c,
                       (Select Country__c from Asset_Locations__r), (Select Configuration_Attachment_Name__c from Equipment_Attachments__r) 
                       from Asset__c WHERE Contract_Number__c = :contractNum and PCL_Manual_Flag__c = False and RecordTypeId <> :objRecordType.id];        
        for(Asset__c a:assetsToGet){    
            assetList.add(new assetwrapper(a));
            if(a.Disposition_Date__c == null && a.Inventory_Date__c == null)
                ActiveAssetList.add(new assetwrapper(a));
            else
                InActiveAssetList.add(new assetwrapper(a));    
        }
    }
    
        
    public List<assetwrapper> getActiveAssets(){
        return ActiveAssetList;
    }
    
    
    public List<assetwrapper> getInActiveAssets(){
        return InActiveAssetList;
    }
    
    public PageReference getSelected()
    {
        selectedAssets.clear();
        for(assetwrapper awrapper: ActiveAssetList){
            if(awrapper.selected == true)
               selectedAssets.add(awrapper.asset);
        }  
        
        for(assetwrapper awrapper: InactiveAssetList){
            if(awrapper.selected == true)
               selectedAssets.add(awrapper.asset);
        }    
        return null;
    }
    
    public List<Asset__c> GetSelectedAssets()
    {
        if(selectedAssets.size()>0)
        return selectedAssets;
        else
        return null;
    }    
  
    public PageReference collateralValues()
    {

        system.debug('********selectedAssets: '+selectedAssets);
        VMTWebService callWebservice = new VMTWebService();
        VMTWebService.ResponseResults result = new VMTWebService.ResponseResults();
        system.debug('Customer name: ' + reqAssetCustomer);
         
        
        if(selectedAssets.size()>0){
          result =  callWebservice.getCollateralValue(selectedAssets, reqAssetCurrency,reqAssetCustomer, contractNum);
         System.debug('Result List: ' +result);
         boolean retStatus = processAssets(result) ;
         if(retStatus){
                PageReference pageRef = new PageReference ('/apex/PCL_Getting_Collaterals');
                pageRef.setRedirect(false);
                return pageRef;
         }          
         }
        else{
        // Notify User that no Assets have been Selected
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.INFO, 'No Assets Selected. Please select an asset.'));
            //
        }             
        return null;       
   }

public boolean processAssets(VMTWebService.ResponseResults result) { 
        Contract_c__c updateContractError = new Contract_c__c();
          selectedAssets.clear();
          System.debug('Result List: ' +result);
            if (result.error == true) {
                ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'An error has occured. Please contact the Help Center.'));
                updateContractError = [Select VMT_Error_Flag__c from Contract_c__c where Id =: contractNum];
                updateContractError.VMT_Error_Flag__c = false;
                update updateContractError;
                return false;
                
            } else {
                
                GetManualListResults(result.lstManualResponse);
                GetAutoListResults(result.lstAutoResponse);

                return true;
            }
            
    }
   
    public class assetwrapper
    {
        public Asset__c asset{get; set;}
        public Boolean selected {get; set;}
        public assetwrapper(Asset__c a) 
        {
            asset = a;
            selected = false;
        }
    }
    
}