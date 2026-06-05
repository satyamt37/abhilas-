/*
- @author  CAT FI Perficient
- @date    4 DEC 2020
- @group 
- 
- @description
- Test class for GC_CA_List_CatCardController 
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 4 DEC 2020     CAT FI Perficient(Amol)          Initial Creation 
- 3 March 2021   Amit 							  Updated code
 */
@isTest
public class GC_CA_List_CatCardControllerTest {   
    static testMethod void testAccountBill() {
        Account testAccountCust = GC_TestUtil.createCustomerAccount('XX Test Account');
        User testCustomer = GC_TestUtil.createUser(testAccountCust);
        
        Test.startTest();
        Account testAccountCommercial=new Account(
            Name='Test Account',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
            Source__c = 'US',
            Account_Country__c = 'US',
            status__c='BK',
            SIC_Code__c='IBU',
            Cust_Type_of_Business__c='C',
            Legal__c=false,
            CCAN__c='1234730543270000',
            Outstanding_Balance__c=25000,
            Credit_Limit__c=40000,
            Minimum_Payment_Date__c=date.today(),
            Available_Credit__c=23344,
            Past_Due_Total__c=12300,
            Minimum_Payment_Due__c=1300,
            Next_Due_Date__c=date.today(),
            Previous_Balance__c=4335
        );
        insert testAccountCommercial;
        
        Account testAccountCom=new Account(
            Name='Test Account',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
            Source__c = 'US',
            Account_Country__c = 'US',
            status__c='BK',
            SIC_Code__c='IBUA',
            Cust_Type_of_Business__c='C',
            Legal__c=false,
            CCAN__c='1234730543270000',
            Outstanding_Balance__c=25000,
            Credit_Limit__c=40000,
            Minimum_Payment_Date__c=date.today(),
            Available_Credit__c=23344,
            Past_Due_Total__c=12300,
            Minimum_Payment_Due__c=1300,
            Next_Due_Date__c=date.today(),
            Previous_Balance__c=4335
        );
        insert testAccountCom;
        
        GC_CA_List_CatCardController obj=new GC_CA_List_CatCardController();
        List<GC_CA_List_CatCardController.AccountsWrapper> accWrapperTrue=GC_CA_List_CatCardController.getAcctList(true);
        System.assert(accWrapperTrue!=null);
            
        List<GC_CA_List_CatCardController.AccountsWrapper> accWrapperFalse=GC_CA_List_CatCardController.getAcctList(false);
        System.assert(accWrapperFalse!=null);
        
        List<GC_CA_List_CatCardController.AccountsWrapper> accWrapperTrue1=GC_CA_List_CatCardController.getFullAcctList(true);
        System.assert(accWrapperTrue1!=null);
        
        Test.stopTest();
    }
     @isTest
    static  void testgetLoginUserPortalCountry()
    {
        
         Account acc = new Account (
            Name = 'Test Individual Account',
            AccountNumber = '9876543210',
            Account_Classification_TSYS__c = API_POS_Constants.INDIVIDUAL,
            recordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
            Cust_Type_of_Business__c  = 'C',
            ccan__c = '132456',
            dealer_code_del__c = '001400007',
            Source__c = 'MX',
        	Account_Country__c = 'MX',
            SIC_Code__c = 'IBU'
        );
        insert acc;
        Contact testContact = new Contact(
            LastName = 'Test Contact',
            AccountId = acc.ID,
            Email = 'card_test@cat.com.invalid'      	
        );
        insert testContact;
        
         String username = 'a' + Math.random() + '@example.com';
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        User usercheck = new User(
                    ContactId = testContact.Id,
                    Username = username,
                    Email = 'bob@example.com',
                    FederationIdentifier = username,
                    FirstName = 'bob',
                    LastName = 'example',
                    Alias = 'Bob',
                    CommunityNickname = username,
                    ProfileID = profileId,
                    PortalRole = 'Manager',
                    LocaleSidKey = 'es_MX',
                    LanguageLocaleKey = 'es_MX',
                    TimeZoneSidKey = 'America/Los_Angeles',
                    EmailEncodingKey = 'UTF-8',
                    Portal_Country__c = 'MX',
                    Portal_Locale__c = 'es_MX',
                    FPD_Division__c='Support',
                    FPD_Office__c='Support'
                );
                insert usercheck;
 
        System.runAs(usercheck) {
        Boolean result = GC_CA_List_CatCardController.getLoginUserPortalCountry();
         System.assertEquals(true, result);
    }
    }
    
  
}