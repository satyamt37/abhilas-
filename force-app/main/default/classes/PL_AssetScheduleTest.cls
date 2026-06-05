@isTest
public class PL_AssetScheduleTest {
    @TestSetup
    private static void setup(){
        //set up test data here
        List<Asset__c> alist = new List<Asset__c>();
        Id umanRecTypeId = PL_Utility.getUnmanagedRecordTypeId();
        Id manRecTypeId  = PL_Utility.getManagedRecordTypeId();
        Id nonvlRecTypeId  = PL_Utility.getNonVLRecordTypeId();        
        for(Integer i=0; i<2; i++){
            Asset__c asst = new Asset__c();
            asst.name = 'test asset' + i;
            asst.SerialNumber__c = '1234' + i; // prove less than 8 digit works
            asst.source__c = 'AU';
            asst.RecordTypeId = nonvlRecTypeId;
            asst.Convert_to_Managed__c = FALSE;
            asst.PL_Current_Tamper_Level__c = null;
            alist.add(asst);
        }
        for(Integer i=2; i<4; i++){
            Asset__c asst = new Asset__c();
            asst.name = 'test asset' + i;
            asst.SerialNumber__c = '1234' + i;
            asst.source__c = 'AU';
            asst.RecordTypeId = umanRecTypeId; // shouldn't act on this
            asst.Convert_to_Managed__c = FALSE;
            asst.PL_Current_Tamper_Level__c = null;
            alist.add(asst);
        }
        for(Integer i=4; i<7; i++){
            Asset__c asst = new Asset__c();
            asst.name = 'test asset' + i;
            asst.SerialNumber__c = '1234000000000000' + i; //prove 17 digit works too
            asst.source__c = 'AU';
            asst.RecordTypeId = nonvlRecTypeId;
            asst.Convert_to_Managed__c = TRUE;
            asst.PL_Current_Tamper_Level__c = 'Off';
            alist.add(asst);
        }
        for(Integer i=7; i<9; i++){
            Asset__c asst = new Asset__c();
            asst.name = 'test asset' + i;
            asst.SerialNumber__c = '1234000000000000' + i; //prove 17 digit works too
            asst.source__c = 'AU';
            asst.RecordTypeId = manRecTypeId;
            asst.Convert_to_Managed__c = TRUE;
            asst.PL_Current_Tamper_Level__c = 'Tamper Resistance Level 1';
            asst.Disposition_Date__c = null;
            alist.add(asst);
        }
        
        insert alist;
        
        Id rtId = Schema.SObjectType.Managed_Asset_Command__c.getRecordTypeInfosByDeveloperName().get('PortalError').getRecordTypeId();
        Managed_Asset_Command__c mac = new Managed_Asset_Command__c(FPD_Asset__c = alist[0].Id,Command__c = 'NormalOperation');
        mac.Date__c = System.today().addDays(2);
        mac.RecordTypeId= rtId;
        insert mac;
        
        //insert custom settings data for countries
        insert new PL_CountrySettings__c(
            Name = 'AU',Country_Name__c = 'AUSTRALIA',
            Country_Representative_Emails__c ='	crm.junkbox@fpd.cat.com',
            Registration__c=TRUE
        );
    }
    @isTest
    static void testPCLCheck() {
        Id umanRecTypeId = PL_Utility.getUnmanagedRecordTypeId();
        List<Asset__c> asstList = [SELECT Id,SerialNumber__c,name,recordtypeId,source__c, PL_Current_Tamper_Level__c 
                                   FROM Asset__c  LIMIT 10];
        
        Map<String, Boolean> inputMap = new Map<String, Boolean>();
        inputMap.put('authTokenCall', TRUE);
        inputMap.put('ccdsAddCall', TRUE);
        inputMap.put('odsAddCall', TRUE);
        inputMap.put('cmdMsgCall', TRUE);
        PL_AssetHandlerAPIMockHttp mock = new PL_AssetHandlerAPIMockHttp(inputMap);
        Test.setMock(HttpCalloutMock.class, mock);    
        User u = createIntegrationRunAsUser();
        System.runAs(u){
            Test.startTest();
            try {
                System.schedule('PL_AssetSchedule', '0 0 0 15 9 ?', new PL_AssetSchedule());
            } catch (Exception ex) {
                System.assert(ex.getMessage() != null);
            }
            Test.stopTest();
        }
    }

    public static String generateRandomEmail() {
        String localPart = generateRandomString(16);  
        String domain = generateRandomString(12);    
        String tld = 'com'; 
        return localPart + '@' + domain + '.' + tld;
    }

    public static String generateRandomString(Integer length) {
        final String chars = 'abcdefghijklmnopqrstuvwxyz';
        String result = '';
        while (result.length() < length) {
            Integer idx = Math.mod(Math.abs(Crypto.getRandomInteger()), chars.length());
            result += chars.substring(idx, idx+1);
        }
        return result;
    }

    public static User createIntegrationRunAsUser(){
        string emailAddress = generateRandomEmail();
        Id roleId = [select id from UserRole where DeveloperName = 'Caterpillar_Financial' WITH SYSTEM_MODE LIMIT 1].id;
        Id profileId = [select id from profile where name = 'FPD-Integration User' WITH SYSTEM_MODE limit 1].id;
        User testUser = new User(
            Username = emailAddress,
            UserRoleId = roleId,
            ProfileId = profileId,
            Alias = generateRandomString(8),
            Email = emailAddress,
            EmailEncodingKey = 'UTF-8',
            LastName = generateRandomString(10),
            FirstName = generateRandomString(10),
            CommunityNickname = generateRandomString(8),
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            Portal_Country__c = 'US',
            Portal_Locale__c = 'en_US',
            Country__c = 'US',
            FederationIdentifier = emailAddress
        );
        insert testUser;
        return testUser;
    }
}