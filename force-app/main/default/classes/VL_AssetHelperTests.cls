@isTest
private class VL_AssetHelperTests
{
    
   static testMethod void visionTest()
   {
   
        Asset__c asset = new Asset__c ();
        asset.Name='test';
        asset.SOURCE__c='CN_CCFL_OU';
        asset.recordTypeid=VL_Utility.getVisionLinkRecordTypeId();
        insert asset;
        
        VisionLink_Properties__c vp = new VisionLink_Properties__c();
        vp.Name='Environment';
        vp.text_value__c='PROD';
        insert vp;
        
        VisionLink_Properties__c vp1 = new VisionLink_Properties__c();
        vp1.Name='Admin Emails';
        vp1.text_value__c='test@test.com';
        insert vp1;
        
        VisionLink_Properties__c vp2 = new VisionLink_Properties__c();
        vp2.Name='Send Logging Emails';
        vp2.Checkbox_Value__c=true;
        insert vp2;
        
        VL_CountrySettings__c  vc = new VL_CountrySettings__c  ();
        vc.name='cn';
        vc.Use_Prod__c=true;
        vc.API_Username__c='CCFLAPIProd2';
        vc.API_Password__c='Lenz$test';
        vc.API_URL__c='https://www.myvisionlink.cn/APIService/SecurityService';
        insert vc;
        
        VL_CountrySettings__c  vc1 = new VL_CountrySettings__c  ();
        vc1.name='cn';
        vc1.Use_Prod__c=false;
        vc1.API_Username__c='CCFLAPIProd2';
        vc1.API_Password__c='Lenz$test';
        vc1.API_URL__c='https://www.myvisionlink.cn/APIService/SecurityService';
        insert vc1;

        VL_AssetHelper.createVisionHistory(asset.id);
   
   }



}