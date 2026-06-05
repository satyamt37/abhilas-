/*<!--
- @author  CAT FI Perficient
- @date    29 AUG 2022
- @group 
-
- @description
- This is test class used for gc_contractBalanceInfo lwc component
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 29 AUG 2022     CAT FI Perficient(Prajakta)     		  Initial Creation 
-->*/

@isTest
public class GC_ContractBalanceInfoControllerTest {
 	@TestSetup
    static void setupTestData() {
        List<TA_Country__c> countryList=new List<TA_Country__c>();
        
        TA_Country__c country1 = new TA_Country__c(
            name = 'US',
            Country_Code__c = 'US'
        );
        countryList.add(country1);
        insert countryList;
    }
    
    static testMethod void getTooltip() {
        List<GC_Tooltip__mdt> customMetadata = [ SELECT Id, Country__c, Language__c, Mapping__c, Source_Field__c, Tooltip_Text__c FROM GC_Tooltip__mdt ];
        List <GC_Tooltip__mdt> tooltipTextList = new List <GC_Tooltip__mdt> ();
        
        User thisUser = [SELECT Id, FirstName FROM User WHERE Id = :UserInfo.getUserId()];
        thisUser.Portal_Locale__c = 'en_US';
        thisUser.Portal_Country__c = 'US';
        thisUser.Country__c = 'US';
        update thisUser;
        
        System.runAs (thisUser){
            Test.startTest();
        	tooltipTextList = GC_ContractBalanceInfoController.getTooltipText();
            Test.stopTest();
            system.debug('tooltipTextList-->'+tooltipTextList);
        }
    } 
}