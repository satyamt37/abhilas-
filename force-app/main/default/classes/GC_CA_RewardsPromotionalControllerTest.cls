/*<!--
- @author  Perficient
- @date    12 April 2022
- @group 
-
- @description
- It is test class for  GC_CA_RewardsPromotionalController
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 4 April 2022     Perficient                           Initial Creation 
-->*/

@isTest
public class GC_CA_RewardsPromotionalControllerTest {
    static testMethod void getRewardsSettingsTest() {
        GP_TestData.createCountrySettingsForBrazil();
        User testUser = GP_TestData.createTestPortalUser_Brazil();
        Account acct = [SELECT Id FROM Account WHERE Id IN (SELECT AccountId FROM Contact WHERE Id = :testUser.ContactId)];
        System.debug('testUser accountId: ' + acct.Id);
        
        Contract_c__c cont = new Contract_c__c(
            Account__c = acct.Id,
            Name = '999-999-999' + Math.random(),
            Branch__c = '11 Nashville',
            Commencement_Date__c = Date.newInstance(2010, 1, 1),
            Active_Assets__c = 1,
            Source__c = 'BR',
            Branch_Code__c = 'XXXX',
            Product_Name__c = 'CFAL.OL.FXD',
            Mandate_Number__c = '423234',
            Mandate_Status__c = 'Pending',
            Net_Investment__c = 1000,
            Balance_Remaining__c = 2000
        );
        insert cont;
        
        Test.startTest();
        System.runAs(testUser) {
            GC_CA_RewardsPromotionalController.RewardsPromotionalWrapper response = GC_CA_RewardsPromotionalController.getRewardsSettings(acct.Id);
            System.assert(response != null);
        }
        Test.stopTest();
    }
}