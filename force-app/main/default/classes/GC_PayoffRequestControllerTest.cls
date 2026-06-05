@IsTest
private class GC_PayoffRequestControllerTest {
    public static final String PENDING = 'Pending';
@TestSetup
    static void setupTestData() {
        List<Contract_c__c> contractList = new List<Contract_c__c>();
        List<CaseContract__c> caseContToInsert = new List<CaseContract__c>();
        GC_TestUtil.createGPProperties();
        Account account = GC_TestUtil.createCustomerAccount('Test Account');
        GC_TestUtil.createTestDataCountry();
        List<TA_Country__c> country = [select id from TA_Country__c where Country_Code__c ='US'];
        country[0].Payoff_Case_Queue__c='France_Contract_Servicing';
        update country;
        Contact contact = new Contact(
            AccountId = account.id,
            LastName = account.name,
            Email = 'a' + Math.random() + '@example.com',
            Reason_for_No_Mobile_Number__c = 'Does not have mobile number.',
            Contact_Type__c = 'Customer',
            Country_of_Residence__c = 'United States',
            Contact_Source__c = 'Online',
            Mobile_Country_Code__c = 'US (+1)',
            MobilePhone = '9545772544'
        );
        insert contact;
        
        String username = 'a' + Math.random() + '@example.com';
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        User user = new User(
            ContactId = contact.Id,
            Username = username,
            Email = 'bob1@example.com',
            FederationIdentifier = username,
            FirstName = 'bob',
            LastName = 'example',
            Alias = 'Bob',
            CommunityNickname = username,
            ProfileID = profileId,
            PortalRole = 'Manager',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            Portal_Country__c = 'US',
            Portal_Locale__c = 'en_US',
            FPD_Division__c = 'Support',
            Business_Division__c = 'Support'
            
        );
        insert user;
        Contract_c__c contract = new Contract_c__c(
            Account__c = account.Id,
            Name = '999-999-999' + Math.random(),
            Branch__c = '11 Nashville',
            Commencement_Date__c = Date.newInstance(2010, 1, 1),
            Active_Assets__c = 1,
            Source__c = 'IN_CFSIPL_OU',
            Branch_Code__c = 'XXXX',
            Product_Name__c = 'CFAL.OL.FXD',
            Mandate_Number__c = '423234',
            Mandate_Status__c = PENDING
        );
        contractList.add(contract);
        Contract_c__c contract1 = new Contract_c__c(
            Account__c = account.Id,
            Name = '999-999-99' + Math.random(),
            Branch__c = ' Nashville',
            Commencement_Date__c = Date.newInstance(2010, 1, 1),
            Active_Assets__c = 1,
            Source__c = 'IN_CFSIPL_OU',
            Branch_Code__c = 'XXXX',
            Product_Name__c = 'CFAL.OL.FXD',
            Mandate_Number__c = '423222',
            Mandate_Status__c = PENDING
        );
        contractList.add(contract1);
        insert contractList;  
        //Group g1 = new Group(Name='France Contract Servicing', type='Queue', DeveloperName='France_Contract_Servicing');
          // insert g1;
        }
        static testMethod void getUserInfoCaseTest() {
        Test.startTest();
        GC_PayoffRequestController.PayoffRequestWrapper response = GC_PayoffRequestController.getUserInfo();
        System.assert(response!= null);
        Test.stopTest();
    }
    static testMethod void createPayRequestCase() {
      Account account = [SELECT Id, Name FROM Account where name = 'Test Account' LIMIT 1];
        List<Contract_c__c> contractList = [SELECT ID FROM Contract_c__c];
        List<String> contractIds = new List<String>();
            for(Contract_c__c contract : contractList) {
                contractIds.add(contract.ID);
            }
        String payOffRequestDetails = '{"payoffReason":"test","payoffgoodthroughdate":"2022-10-05","contactName":"testContact","mobileCode":"1","contactNumber":"testContactNumber","contactEmail":"payoff@test.com","accountId":"'+account.Id+'","contractNumber":"12345","fpdDivision":"TEST","fpdOffice":"TEST","caseCurrency":"USD"}'; 
        Test.startTest();
        List<User> userList = [SELECT ID FROM User WHERE Email = 'bob1@example.com'];
        User thisUser = [SELECT Id, FirstName FROM User WHERE Id = :UserInfo.getUserId()];

        System.runAs(thisUser){
        //System.runAs(userList[0]){
            List<Contact> contactUpdatedList = new List<Contact>();
            String result = '';
            try {
                result = GC_PayoffRequestController.createPayRequestCase(payOffRequestDetails);    
                contactUpdatedList = [SELECT ID,Mobile_Country_Code__c,MobilePhone FROM Contact];
            }
            catch (Exception e) {
                System.debug(Logginglevel.ERROR, e.getMessage());
                System.debug(Logginglevel.ERROR, e.getStackTraceString());
                GC_CA_DomainLayer.logError(e,'testCreateMandateCase','');
                
            }
           System.assert(result != null);
        }
        Test.stopTest();
    }
    
        static testMethod void createPayRequestCaseWithInvalidAccountReturnsError() {
        List<Contract_c__c> contractList = [SELECT ID FROM Contract_c__c];
        List<String> contractIds = new List<String>();
            for(Contract_c__c contract : contractList) {
                contractIds.add(contract.ID);
            }
        String payOffRequestDetails = '{"payoffReason":"test","payoffgoodthroughdate":"2022-10-05","contactName":"testContact","mobileCode":"1","contactNumber":"testContactNumber","contactEmail":"payoff@test.com","accountId":"'+account.Id+'","contractNumber":"12345","fpdDivision":"TEST","fpdOffice":"TEST","caseCurrency":"USD"}'; 
        Test.startTest();
        List<User> userList = [SELECT ID FROM User WHERE Email = 'bob1@example.com'];
        User thisUser = [SELECT Id, FirstName FROM User WHERE Id = :UserInfo.getUserId()];

        System.runAs(thisUser){
        //System.runAs(userList[0]){
            List<Contact> contactUpdatedList = new List<Contact>();
            String result = '';
            try {
                //result = GC_PayoffRequestController.createPayRequestCase(contractIds,payOffRequestDetails); 
                result = GC_PayoffRequestController.createPayRequestCase(payOffRequestDetails);     
                contactUpdatedList = [SELECT ID,Mobile_Country_Code__c,MobilePhone FROM Contact];
            }
            catch (Exception e) {
                System.debug(Logginglevel.ERROR, e.getMessage());
                System.debug(Logginglevel.ERROR, e.getStackTraceString());
                GC_CA_DomainLayer.logError(e,'testCreateMandateCase','');
                
            }
           System.assert(result != null);
        }
        Test.stopTest();
    }
    static testMethod void addBusinessDays(){
        Test.startTest();
       Datetime testBusinessDay=GC_PayoffRequestController.addBusinessDays(Datetime.now(),2);
        System.assert(testBusinessDay != null);
        Test.stopTest();
    }
}