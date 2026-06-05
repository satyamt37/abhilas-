@isTest(seeAllData=false)
public class LabelTranslatorController_UT {
     static testMethod void testMethod1(){
     test.startTest();
        LabelTranslatorController ltc = new LabelTranslatorController();
        ApexPages.currentPage().getParameters().put('test','test1');       
     test.stopTest(); 
       system.assertNotEquals(ltc , null);
     }
}