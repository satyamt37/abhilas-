@isTest
private class GC_INS_MW_DocuSignWrapperTest {

    @testSetup
    static void setupTestData() {
        Account testAccount = new Account(Name = 'test account');
        insert testAccount;
        
        Contact testContact = new Contact(LastName = 'Test', AccountId = testAccount.Id);
        insert testContact;

        Request__c req = new Request__c(
           Contact_Name__c = testContact.Id,
            Account__c = testAccount.Id,
            Request_Status__c = 'Customer Signed'
        );
        insert req;
        
        String mylocale =[select id , Portal_Locale__c from user where id = :  UserInfo.getuserid()].Portal_Locale__c;
        TA_Country__c countr1= new TA_Country__c();
        system.debug('mylocale---->'+mylocale) ;
        if(mylocale != null && mylocale.length() == 5)
        {
            String loca = mylocale.substring(3, 5);
            countr1.Name=loca;
            countr1.Country_Code__c=loca;
        }       
        else if(mylocale != null && mylocale.contains('Canada'))
        {
            countr1.Name='CA';
            countr1.Country_Code__c='CA';
            countr1.Geo_Region__c='North America';
        }
        else
        {
            countr1.Name='US';
            countr1.Country_Code__c='US';
            countr1.Geo_Region__c='North America';
        }
        insert countr1;
        
        TA_Country__c countr2 = new TA_Country__c(Name='CA',Country_Code__c='CA',Geo_Region__c='North America', OCA_View_Card_Info_Button__c=true );
        insert  countr2;
        
        List<GP_Properties__c> lstProp = new List<GP_Properties__c>();
        lstProp.add(new GP_Properties__c(Name = 'GC_OCA_NonDual_App_URL', Long_Value__c = 'https://mcURLSTRINGWEDECIDE.auth.marketingcloudapis.com/v2/token'));
        lstProp.add(new GP_Properties__c(Name = 'GC_OCA_NonDual_Retail_App_URL', Long_Value__c = 'https://mcURLSTRINGWEDECIDE.auth.marketingcloudapis.com/v2/token'));  
        lstProp.add(new GP_Properties__c(Name = 'GC_OCA_NonDual_CatCard_App_URL', Long_Value__c = 'https://mcURLSTRINGWEDECIDE.auth.marketingcloudapis.com/v2/token'));  
        lstProp.add(new GP_Properties__c(Name = 'GC_OCA_Dual_App_URL', Long_Value__c = 'https://mcURLSTRINGWEDECIDE.auth.marketingcloudapis.com/v2/token'));  
        lstProp.add(new GP_Properties__c(Name = 'GC_OCA_Dual_Retail_App_URL', Long_Value__c = 'https://mcURLSTRINGWEDECIDE.auth.marketingcloudapis.com/v2/token'));  
        lstProp.add(new GP_Properties__c(Name = 'GC_OCA_Dual_CatCard_App_URL', Long_Value__c = 'https://mcURLSTRINGWEDECIDE.auth.marketingcloudapis.com/v2/token'));          
        insert lstProp;

       

        
        GP_Properties__c prop1 = new GP_Properties__c(Name = 'GC_INS_Web_submitDocuSign_DPENV', long_value__c = '/PRE');
        insert prop1;

        GP_Properties__c prop2 = new GP_Properties__c(Name = 'GC_INS_Web_submitDocuSign_URL', long_value__c = '/signdocumentsf');
        insert prop2;

        
        ContentVersion cv = new ContentVersion(
            Title = 'INS Request Letter',
            PathOnClient = 'RequestLetter.pdf',
            VersionData = Blob.valueOf('Test')
        );
        insert cv;
    }

    static testMethod void Test_performeDocsProcess() {
        Test.startTest();

        User currentUser = [SELECT Id, Portal_Language__c, Portal_Locale__c FROM User WHERE Id = :UserInfo.getUserId()];
        System.runAs(currentUser) {
            currentUser.Portal_Language__c = 'en_US';
            currentUser.Portal_Locale__c = 'en_US';
            update currentUser;

            TA_Country__c cntry = new TA_Country__c();
            cntry.Name = 'US';
            cntry.Country_Code__c = 'NA';
            cntry.Geo_Region__c = 'North America';
            insert cntry;

            Account testAccount = new Account(Name = 'test account');
        insert testAccount;
        
        Contact testContact = new Contact(LastName = 'Test', AccountId = testAccount.Id);
        insert testContact;

        Request__c req = new Request__c(
           Contact_Name__c = testContact.Id,
            Account__c = testAccount.Id,
            Request_Status__c = 'Customer Signed'
        );
        insert req;
       
                ContentVersion content=new ContentVersion(); 
                content.Title='InsuranceQuoteLetter'; 
                content.PathOnClient='/' + content.Title + '.pdf'; 
                Blob bodyBlob=Blob.valueOf('Unit Test ContentVersion Body'); 
                content.VersionData=bodyBlob; 
                content.origin = 'H';
                insert content;
                List<ContentDocument> documents = [SELECT Id, Title, LatestPublishedVersionId FROM ContentDocument LIMIT 1];
                ContentDocumentLink contentlink=new ContentDocumentLink();
                contentlink.LinkedEntityId=req.id;
                contentlink.contentdocumentid=documents[0].id;
                contentlink.ShareType = 'I';
                contentlink.Visibility = 'AllUsers'; 
                insert contentlink;
        
        GC_INS_Callout_Mapping__mdt mdtData = [SELECT CallOut__c from GC_INS_Callout_Mapping__mdt LIMIT 1];
        GC_INS_MW_DocuSignWrapper.MWDocuSignrequestbody(req.id,documents[0].id);
        GC_INS_MW_DocuSignWrapper.submitDocuSign(req.id,documents[0].id,mdtData);
        }
        
        Test.stopTest();
    }

}