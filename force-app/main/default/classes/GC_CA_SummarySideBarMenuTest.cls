/*<!--
- @author  CAT FI Perficient
- @date    26 FEB 2021
- @group 
-
- @description
- 
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 26 FEB 2021    CAT FI Perficient(Amit Behere)          Initial Creation 
-->*/
@isTest 
public class GC_CA_SummarySideBarMenuTest {
    
    //for method getSummarySideBarMenu() method 
    static testMethod void getSummaryMenuTestCaseOne() {
        Account testAccount = GC_TestUtil.createCustomerAccount('XX Test Account');
        User testCustomer = GC_TestUtil.createUser(testAccount);
        System.runAs(testCustomer) {
            Test.startTest();
            try{  
                List < GC_CA_SummarySideBarMenuController.MenuListWrapper > menuList=GC_CA_SummarySideBarMenuController.getSummarySideBarMenu();
                System.assert(menuList!=null);
            }catch(Exception e){
                System.debug('Generic Catch Error');
            }
            Test.stopTest();
        }
        
    }
    static testMethod void getSummaryMenuTestCaseTwo() {
        GC_TestUtil.createGPProperties();
        GC_TestUtil.createTestDataCountry();
        List<AccountShare> accShare=new List<AccountShare>();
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
		//insert accList;
        Account testAccount = GC_TestUtil.createCustomerAccount('XX Test Account');
        User testCustomer = GC_TestUtil.createUser(testAccount);
        
        AccountShare accountShareOne = new AccountShare();
        accountShareOne.AccountId = testAccountCommercial.Id;
        accountShareOne.AccountAccessLevel = 'Read';
        accountShareOne.OpportunityAccessLevel = 'Read';
        accountShareOne.UserOrGroupId = testCustomer.id;
        accShare.add(accountShareOne);
        
        AccountShare accountShareTwo = new AccountShare();
        accountShareTwo.AccountId = testAccountCommercial.Id;
        accountShareTwo.AccountAccessLevel = 'Read';
        accountShareTwo.OpportunityAccessLevel = 'Read';
        accountShareTwo.UserOrGroupId = testCustomer.id;
        accShare.add(accountShareTwo);
        insert accShare;
        
        User mcfTestCustUser = [SELECT Id, Portal_Locale__c FROM User WHERE Id =: testCustomer.Id LIMIT 1];
        TA_Country__c testCountry = [SELECT Id, Country_Code__c, New_Cat_Card_Account_Hierarchy__c FROM TA_Country__c LIMIT 1];
        testCountry.Country_Code__c = GC_Utility.getCountryCode(mcfTestCustUser.Portal_Locale__c);
        testCountry.Enable_Account_Summary__c = true;
        testCountry.GC_CA_Enable_Cat_Card__c = true;
        testCountry.GC_CVA_AccountSummary__c = true;
        testCountry.GC_Insurance_Enable__c = true;
        testCountry.GC_CP_CatCredits_Intl__c = true;
        update testCountry;
        
        System.runAs(testCustomer) {
            Test.startTest();
           List < GC_CA_SummarySideBarMenuController.MenuListWrapper > menuList=GC_CA_SummarySideBarMenuController.getSummarySideBarMenu();
                System.assert(menuList!=null);
            
            Test.stopTest();
        }
    }
   
}