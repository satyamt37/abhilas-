/*<!--
- @author  CAT FI Perficient
- @date    1 March 2021
- @group 
-
- @description
- It is test class for  GC_CA_ContractPromotionalController
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 1 March 2021     CAT FI Perficient(Amol)          Initial Creation 
-->*/
@isTest
public class GC_CA_ContractPromotionalTest {
    //Test method for getContractPromotionalUrl()
    static testMethod void getContractPromotionalUrlTest() {
        Test.startTest();
        GC_CA_ContractPromotionalController.ContractPromotionalWrapper myContractPromoObj = GC_CA_ContractPromotionalController.getContractPromotionalUrl();
        System.assert(myContractPromoObj!=null);
        Test.stopTest();
        
    } 
    
    
}