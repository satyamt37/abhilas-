@isTest
public with sharing class GC_CPC_ProgramSelectionControllerTest {
    
    @TestSetup
    static void createPrograms(){
        // Creating a program
        String profileName = 'FPD-Vendor Partner';
        String commAccountRecId = [SELECT Id, DeveloperName FROM RecordType WHERE DeveloperName = 'Commercial_Account_Type'][0].Id;
        String prodType = [SELECT MasterLabel, Product_Type__c FROM GC_CPC_Program_RecordType__mdt LIMIT 1][0].Product_Type__c;
        Id vendorUserProfileId = [SELECT Id FROM Profile WHERE Name =: profileName LIMIT 1].Id;
        Account programToInsert = new Account(
            Name = 'Test Program Account',
            RecordTypeId = commAccountRecId,
            Product_Type_TSYS__c = prodType,
            Email__c = 'testProgramEmail@gmail.com',
            SOURCE__C ='TSYS_US'
        );
        Account primaryProgramToInsert = new Account(
            Name = 'Portal User Account fileupload',
            RecordTypeId = commAccountRecId,
            Product_Type_TSYS__c = prodType,
            Email__c = 'testProgramEmail@gmail.com'
        );

        insert primaryProgramToInsert;

        Contact portalUserContact = new Contact(
            FirstName = 'Firstfileupload',
            LastName = 'Lastfileupload',
            Email = 'emailtestfileupload@test.com',
            AccountId = primaryProgramToInsert.Id
        );
        insert portalUserContact;
        
        insert programToInsert;
         user vendorUserNew = new user(
            Username = 'fileupload@test.com.catfinancial',
            FirstName = 'Firstfileupload',
            LastName = 'Lastfileupload',
            Alias = 'Afile',
            Email = 'fileupload@test.com',
            TimeZoneSidKey = 'America/New_York',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'ISO-8859-1',
            ProfileId = vendorUserProfileId,
            LanguageLocaleKey = 'en_US',
            contactId = portalUserContact.Id,
            FederationIdentifier = 'pscnt.user@cat.com'
        );

        insert vendorUserNew;
        
        // Creating a program access record with the program created before
        User vendorUser = [SELECT Id, Name, Profile.Name  FROM User WHERE Profile.Name LIKE '%Vendor%' AND isActive = True LIMIT 1];
        
        CPC_Program_Access__c programAccessRecord = new CPC_Program_Access__c(
            User__c = vendorUser.Id,
            Program__c = programToInsert.Id
        );
        
        insert programAccessRecord;
        
        Id accIdShare = programToInsert.Id;
        Id userIdShare = vendorUser.Id;
		List<AccountShare> existingAccountShare = new List<AccountShare>();
        existingAccountShare = [Select ID From AccountShare WHERE UserOrGroupId =: userIdShare AND AccountID =: accIdShare limit 1];
        if(existingAccountShare.isEmpty()){
            AccountShare accShare = new AccountShare(OpportunityAccessLevel='None',UserOrGroupId=userIdShare,AccountId=accIdShare,AccountAccessLevel='Read');
        	insert accShare;
        }
    }
    
    @isTest
    public static void getTestData() {
        String commAccountRecId = [SELECT Id, DeveloperName FROM RecordType WHERE DeveloperName = 'Commercial_Account_Type'][0].Id;
        String prodType = [SELECT MasterLabel, Product_Type__c FROM GC_CPC_Program_RecordType__mdt LIMIT 1][0].Product_Type__c;
        
        List<Account> lstTstPrograms = [SELECT Id FROM Account WHERE Name = 'Test Program Account'];
        
        User vendorUser = [SELECT Id  FROM User WHERE Profile.Name LIKE '%Vendor%' AND isActive = True LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        PermissionSet ps = [SELECT Id, Name, Label FROM PermissionSet WHERE Name ='Cat_PrePaid_Credit_Master'];
        psa.AssigneeId =vendorUser.Id;
        psa.PermissionSetId =ps.Id;
        
        List<PermissionSetAssignment> checkExiPsa = [SELECT Id, AssigneeId, PermissionSetId FROM PermissionSetAssignment WHERE AssigneeId =: vendorUser.Id AND PermissionSetId =: ps.Id];
        
        if(checkExiPsa.size() == 0){
          	Test.startTest();
            insert psa;
            Test.stopTest();  
        } 
        
        System.runAs(vendorUser){
            Integer prgmLstSize = 0;
            
            List<Account> prgmList = GC_CPC_ProgramSelectionController.getProgramNames();
            prgmLstSize = prgmList.size();
            System.assertEquals(lstTstPrograms.size(), prgmLstSize);
        }
    }
    
    @isTest
    public static void getTestINtData() {
        PermissionSetAssignment ps= [SELECT Id, PermissionSetId, PermissionSetGroupId, AssigneeID, Assignee.Portal_Country__c FROM PermissionSetAssignment 
                                     WHERE PermissionSet.Name ='Cat_Credit_Customer_Support' AND Assignee.Portal_Country__c= 'MX' AND Assignee.isActive = true LIMIT 1];
        User intUser = [SELECT Id, Name, Profile.Name,Portal_Country__c  FROM User WHERE Id =:ps.AssigneeID  LIMIT 1];
        CPC_Prepaid_Program__c p = new CPC_Prepaid_Program__c(Name ='Program Name');
        p.Source__c ='MX_CPC ';
        p.Country__c ='MX';
        p.Allow_Cat_Credits_Upload__c =true;
        
        System.runAs(intUser){
            insert p; 
            Approval.ProcessSubmitRequest r = new Approval.ProcessSubmitRequest();
            r.setObjectId(p.Id);
            Approval.process(r);
        }
        User u =[SELECT ID FROM USER WHERE PROFILE.Name ='FPD-Integration User' AND ISACTIVE = true LIMIT 1];
        System.runAs(u){
            p.Status__c ='Active';
            update p;
        }
        System.runAs(intUser){
            Test.startTest();
            List<CPC_Prepaid_Program__c> prglst = GC_CPC_ProgramSelectionController.getProgramNames();
            Test.stopTest();
            System.assert(prglst.size()>0);
        }
    }
    
    @isTest
    public static void getLanguageStrTest() {
        Boolean isOk =true;
        Test.startTest();
        try{
            List<String> lstTstLanguages = new List<String> {'en_US', 'en_GB', 'en_AU', 'en_NZ', 'zh_CN', 'ja_JP', 'ja', 'es_mx', 'es_US', 'en_CA', 'fr_CA', 'fr', 'fr_FR', 'th', 'th_TH', 'nl_NL', 'zh_SG', 'pt_BR', 'pt_PT'};
                for (String lang : lstTstLanguages) {
                    Blob jsonBlob = Blob.valueOf(JSON.serialize(new Map<String,String>{'langCode'=> lang}));
                    String rawDataForToken = EncodingUtil.base64Encode(jsonBlob);
                    String resultProgram = GC_CPC_ProgramSelectionController.getLanguageStr(MCF_EncryptionUtility.getsignedEncryption(rawDataForToken));
                }   
        }catch(Exception ex){
            isOk =false;
        }
        System.assert(isOk);
        Test.stopTest();
        
    }
    
    @isTest
    public static void getLanguageMapTest() {
        Boolean isOk =true;
        Test.startTest();
        try{
            GC_CPC_ProgramSelectionController.getLanguageMap();
        }catch(Exception ex){
            isOk =false;
        }
        System.assert(isOk);
        Test.stopTest();
    }
    
    @isTest
    public static void isUserFromIntCountryTest() {
        Boolean isOk =true;
        Test.startTest();
        try{
            GC_CPC_ProgramSelectionController.isUserFromIntCountry();
        }catch(Exception ex){
            isOk =false;
        }
        System.assert(isOk);
        Test.stopTest();
    }
    
    @isTest
    public static void getCountryInfoTest() {
        Boolean isOk =true;
        Test.startTest();
        try{
            String rawDataForToken  = EncodingUtil.base64Encode(Blob.valueOf(JSON.serialize(new Map<String,String>{'currentCountry'=> 'US'})));
            List<TA_Country__c> countryLst = GC_CPC_ProgramSelectionController.getCountryInfo(MCF_EncryptionUtility.getsignedEncryption(rawDataForToken));
        }catch(Exception ex){
            isOk =false;
        }
        System.assert(isOk);
        Test.stopTest();
        
    }
}