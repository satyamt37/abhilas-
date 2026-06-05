@isTest
public class Pl_authenticatehandlerTest
{
    private static testmethod void myFirstTestMethod()
    {
    
    Test.setMock(HttpCalloutMock.class, new PL_MockHttpResponseGenerator ());
    
        PL_CountrySettings__c  pl = new PL_CountrySettings__c ();
        pl.Name='CN';
        pl.Registration__c=true;
        pl.Country_Name__c = 'CN';
        pl.Country_Representative_Emails__c = 'test@mail.com';
        insert pl;
        
        
        PL_Properties__c prop = new PL_Properties__c();
        prop.name='PL_GRPOAuth';
        prop.URL__c='https://test.salesforce.com/';
        insert prop;
       
        PL_Properties__c prop1 = new PL_Properties__c();
        prop1.name='PL_ContentTypeURL';
        prop1.longvalue__c='application/x-www-form-urlencoded';
        insert prop1;
        
        PL_Properties__c prop2 = new PL_Properties__c();
        prop2.name='PL_GRPClientId';
        prop2.longvalue__c='test@cat.com.visionlink';
        insert prop2;
       
    
        PL_Properties__c prop3 = new PL_Properties__c();
        prop3.name='PL_GRPClientSecret';
        prop3.longvalue__c='abac';
        insert prop3;
        
        PL_Properties__c prop4= new PL_Properties__c();
        prop4.name='PL_GRPURI';
        prop4.URL__c='https://test.salesforce.com/';
        insert prop4;
        
        PL_Properties__c prop5= new PL_Properties__c();
        prop5.name='PL_GRPID';
        prop5.longvalue__c='aaaa';
        insert prop5;
        
        
        PL_Properties__c prop6 = new PL_Properties__c();
        prop6.name='PL_ContentType';
        prop6.longvalue__c='application/x-www-form-urlencoded';
        insert prop6;
        
        PL_Properties__c prop7 = new PL_Properties__c();
        prop7.name='PL_SubscriptionKey';
        prop7.longvalue__c='test@cat.com.visionlink';
        insert prop7;
       
   PL_Properties__c prop8 = new PL_Properties__c();
        prop8.name='PL_CATDailyGRPName';
        prop8.longvalue__c='FPDManagedAssets';
        insert prop8;
        
       Asset__c asset = new Asset__c ();
        asset.Name='CN';
        asset.SOURCE__c='CN_CCFL_OU';
        asset.recordTypeid=PL_Utility.getManagedRecordTypeId();
        asset.recordTypeid=PL_Utility.getUnManagedRecordTypeId();

        insert asset;
        system.debug('asset.id asset.Name ='+asset.id+asset.Name);
        Map<id,String> m= new Map<id,String>();
        m.put(asset.id,asset.name);
        PL_Utility.getChinaSUEmails();
        PL_Utility.getCountryCode('CN_CCFL_OU');
        PL_Utility.getPLAdminEmails(asset.name,m);

        update asset;
   
   }


}