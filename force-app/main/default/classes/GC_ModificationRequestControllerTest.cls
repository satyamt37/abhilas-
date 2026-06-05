/*<!--
- @author  CAT FI Perficient
- @date    20 OCT 2021  
- @group 
-
- @description
- This is an Test class for GC_ModificationRequestController Controller is used for Modification Request for Component 
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 20 OCT 2021     CAT FI Perficient(Amit Behere)          Initial Creation 
-->*/
@IsTest
public class GC_ModificationRequestControllerTest {
    public static final String PORTAL ='Portal'; 
    public static final String MODIFICATION_REQUEST_SUBJECT ='Contract Modification';
    public static final String MODIFICATION_REQUEST_TYPE ='Contract Modification';
    public static final String MODIFICATION_REQUEST_SUB_TYPE ='Payment Relief';
    public static final String CASE_MODIFICATION_REQUEST_RECORDTYPE = 'Customer_Services';
    public static final String CUSTOMER_SERVICE_QUEUE ='NABC_Customer_Solutions_Case_Setup'; 
    public static final String QUEUE  ='Queue'; 
    
    
    @TestSetup
    static void setupTestData() {
        List<Contract_c__c> contractList = new List<Contract_c__c>();
        List<CaseContract__c> caseContToInsert = new List<CaseContract__c>();
        GC_TestUtil.createGPProperties();
        Account account = GC_TestUtil.createCustomerAccount('Test Account');
        GC_TestUtil.createTestDataCountry();
        Contact contact = new Contact(
            AccountId = account.id,
            LastName = account.name,
            Email = 'a' + Math.random() + '@example.com',
            Reason_for_No_Mobile_Number__c = 'Does not have mobile number.',
            Contact_Type__c = 'Customer',
            Country_of_Residence__c = 'United States',
            Contact_Source__c = 'Online',
            Mobile_Country_Code__c = 'IN (+91)',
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
            LocaleSidKey = 'en_IN',
            LanguageLocaleKey = 'en_IN',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            Portal_Country__c = 'IN',
            Portal_Locale__c = 'en_IN',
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
            Source__c = 'US_CFSC_OU',
            Branch_Code__c = 'XXXX',
            Product_Name__c = 'CFAL.OL.FXD'
        );
        contractList.add(contract);
        Contract_c__c contract1 = new Contract_c__c(
            Account__c = account.Id,
            Name = '999-999-99' + Math.random(),
            Branch__c = ' Nashville',
            Commencement_Date__c = Date.newInstance(2010, 1, 1),
            Active_Assets__c = 1,
            Source__c = 'US_CFSC_OU',
            Branch_Code__c = 'XXXX',
            Product_Name__c = 'CFAL.OL.FXD'
        );
        contractList.add(contract1);
        insert contractList;      
        
        String RecordTypeId = AdminUtility.getAccountRecordTypeId(CASE_MODIFICATION_REQUEST_RECORDTYPE);
        List<Group> queues = [SELECT Id FROM Group WHERE  Type =: QUEUE AND DeveloperName  =: CUSTOMER_SERVICE_QUEUE];
        System.debug('queues main>>'+queues);
        Case caseObj = new Case(
            AccountId = account.Id,
            ContactId = user.ContactId, 
            Customer_Request_Open_Date__c = System.now(),  
            OwnerId =queues[0]?.Id,
            Type = MODIFICATION_REQUEST_TYPE, 
            Origin = PORTAL,
            Subject=MODIFICATION_REQUEST_SUBJECT,
            recordTypeId = RecordTypeId,
            Sub_Type__c = MODIFICATION_REQUEST_SUB_TYPE,
            Prolonged_Financial_Difficulty__c = 'No – NOT prolonged financial difficulty',
            Sub_Type_1__c = 'Partial Payments',
            GC_Relief_Request_Reason__c ='Test Class Test Case',
            GC_Relief_Request_Time_Period__c ='Test Class Test Case', 
            GC_Years_In_Business__c = 'Test Class Test Case',
            GC_Accounts_Receivable__c = 'Test Class Test Case 124 ;   ;  ',
            GC_Work_On_Hand__c = 'Test Class Test Case 332 ;   ;  ',
            GC_Percentage_Of_Equipment__c ='34 Test Class Test Case', 
            GC_Creditors_For_Any_Restructuring__c ='Test Class Test Case', 
            GC_Monthly_Fixed_Expenses__c ='36 Test Class Test Case',
            GC_Modification_Request_Mobile__c ='(987) 865-3202', 
            GC_Modification_Request_Email__c = 'tony.stark@cat.com.fake'
        );
        insert caseObj;
        
        for(Contract_c__c contrct : contractList){
            CaseContract__c caseContObj = new CaseContract__c(
                Case__c = caseObj.Id,
                Contract__c = contrct.Id
            );
            caseContToInsert.add(caseContObj);
        }
        
        insert caseContToInsert;
    }
    static testMethod void getUserInfoCaseTest() {
        Test.startTest();
        GC_ModificationRequestController.ModificationContactWrapper response = GC_ModificationRequestController.getUserInfo();
        System.assert(response.user != null);
        Test.stopTest();
    }
    
    static testMethod void getPortalUserInfoCaseTest() {
        Test.startTest();
        User u = [SELECT ID,ProfileId,Portal_Country__c FROM User WHERE Email = 'bob1@example.com'];
        system.runAs(u) {
            GC_ModificationRequestController.ModificationContactWrapper response = GC_ModificationRequestController.getUserInfo();
        	System.assert(response.user != null);
        }
        Test.stopTest();
    }
    
    static testMethod void getAssoicatedContractDetailsTest() {
        List<Account> accountList=[SELECT Id, Name FROM Account];
        Test.startTest();
        User u = [SELECT ID,ProfileId,Portal_Country__c FROM User WHERE Email = 'bob1@example.com'];
        TA_Country__c country = new TA_Country__c();
        country.Country_Code__c = 'IN';
        country.Name = 'IN';
        insert country;
        System.runAs(u){
        GC_ModificationRequestController.ContractAndCountrySettingWrapper contCountryObj = GC_ModificationRequestController.getAssoicatedContractDetails(accountList[0].Id);
        List<Contract_c__c> contractList = contCountryObj.contractList;
        System.assert(contractList != null);
        }
        Test.stopTest();
    }
    
    static testMethod void createModificationRequestCaseTest() {
        List<Contract_c__c> conList=[SELECT Id, Name FROM Contract_c__c];
        List<Group> queues = [SELECT Id FROM Group WHERE  Type =: QUEUE AND DeveloperName  =: CUSTOMER_SERVICE_QUEUE];
        List<User> userList = [SELECT ID FROM User WHERE Email = 'bob1@example.com'];
        List<String> modificationContractIdList = new List<String>();
        List<Account> accountList=[SELECT Id, Name FROM Account];
        modificationContractIdList.add(conList[0].Id);
        String modificationRequestData='{"contactMobile":"(987) 865-3202","contactEmail":"tony.stark@cat.com.fake","subType":"Partial Payments","reliefRequestReason":"Test Class Test Case","reliefRequestTimePeriod":"Test Class Test Case","yearsInBusiness":"Test Class Test Case","accountsReceivable":"Test Class Test Case 124 ;   ;  ","workOnHand":"Test Class Test Case 332 ;   ;  ","percentageOfEquipment":"34 Test Class Test Case","creditorsForAnyRestructuring":"Test Class Test Case","monthlyFixedExpenses":"36 Test Class Test Case","contactId":"'+conList[0].Id+'","mobileCode":"US (+1)","accountId":"'+accountList[0].Id+'"}';
        Test.startTest();
       try {
            String response = GC_ModificationRequestController.createModificationRequestCase(modificationContractIdList,modificationRequestData);
             System.assert(response != null);
        }catch (Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
            GC_CA_DomainLayer.logError(e,'getManagePaymentMandatesCase','');
           
        }
       
        Test.stopTest();
    }
}