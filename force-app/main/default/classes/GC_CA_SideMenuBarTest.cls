/*<!--
- @author  CAT FI Perficient
- @date    17 DEC 2020
- @group 
-
- @description
- This is test class used for Side Bar Menu
- @log
- ======================================================================================= 
- Date            Developer                               Description       
- =======================================================================================
- 17 DEC 2020     CAT FI Perficient(Amit Behere)          Initial Creation 
-->*/
@isTest
public class GC_CA_SideMenuBarTest {
    @TestSetup
    static void setupTestData() {
        List<Account> accList=new List<Account>();
        Account acct1 = new Account(
            AccountNumber = '86753091175309',
            CCAN__c = '1234478899874566',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_13249',
            Cust_Type_of_Business__c='F',
            Source__c='US',
            Name='Johan World',
            Legal__c=false,
            SIC_Code__c = 'IBU'
        );
        Account acct2 = new Account(
            AccountNumber = '86753091555309',
            CCAN__c = '1234478899874577',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_13248',
            Cust_Type_of_Business__c='F',
            Name='Johan Smith',
            Legal__c=false,
            SIC_Code__c = ''
        );
        accList.add(acct1);
        accList.add(acct2);
        insert accList;
        
        GC_TestUtil.createGPProperties();
        GC_TestUtil.createTestDataCountry();
    }
    
    static testMethod void testGetSideBarMenuforInvoice() {
        List<Account> accList=[Select Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account];
        List<GC_CA_SideMenuBarController.MenuListWrapper> sideBarMenuItemsInvoice = new List<GC_CA_SideMenuBarController.MenuListWrapper>();
        
        User testCustomer = GC_TestUtil.createUser(accList[0]);
        System.runAs(testCustomer) {
            Test.startTest();
            sideBarMenuItemsInvoice = GC_CA_SideMenuBarController.getSideBarMenu(accList[0].id);
            System.assert(sideBarMenuItemsInvoice!=null);
            Test.stopTest();
        }
        
        
    }
    static testMethod void testGetSideBarMenuforStatement() {
        List<Account> accList=[Select Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account];
        List<GC_CA_SideMenuBarController.MenuListWrapper> sideBarMenuItemsStatement= new List<GC_CA_SideMenuBarController.MenuListWrapper>();
        
        User testCustomer2 = GC_TestUtil.createUser(accList[1]);
        System.runAs(testCustomer2) {
            Test.startTest();
            sideBarMenuItemsStatement =  GC_CA_SideMenuBarController.getSideBarMenu(accList[1].id);
            System.assert(sideBarMenuItemsStatement!=null);
            Test.stopTest();
        }  
    }
}