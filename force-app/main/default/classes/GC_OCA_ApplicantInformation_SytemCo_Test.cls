@isTest
public class GC_OCA_ApplicantInformation_SytemCo_Test {
    static testMethod void testSystemContext(){
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getNewInstanceOfOCARecord();
        GC_OCA_ApplicantInformation_SytemContext.executeDML(oca, false, true, false);
        new GC_OCA_ApplicantInformation_SytemContext();
        Test.startTest();
        GC_OCA_ApplicantInformation_SytemContext.executeDML(new List<Online_Credit_Application__c>{oca}, false, false, true);
        GC_OCA_ApplicantInformation_SytemContext.setFieldValue(oca, 'CurrencyIsoCode', 'USD');
        GC_OCA_ApplicantInformation_SytemContext.executeDML(oca, false, false, true);
        Test.stopTest();
    }
}