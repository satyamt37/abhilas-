@isTest
private class LEX_ReleaseLeaseOwnershipTest {

    @testSetup
	static void setup() {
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

        //insert accounts
        Account a = new Account();
        a.Name = 'Test Account';
        insert a;
        
        Asset__c ast = new Asset__c();
        ast.Name = 'Test Asset';
        ast.RecordTypeId = '012F0000000qHz2IAE';
        ast.Account__c = a.Id;
        insert ast;
    }
    
    private static testMethod void testHasVisionLinkAccess() {
        User u = [select id from user where ProfileId = '00eA0000000h1Gv'AND isActive = True  limit 1];
        System.runAs(u) {
            System.assert(LEX_ReleaseLeaseOwnership.hasVLAccess()!='5');
        }
    }
    
    private static testMethod void testReleaseOwnership() {
        Asset__c a = [select id from asset__c limit 1];
        LEX_ReleaseLeaseOwnership.releaseOwnership(a.Id);
    }
}