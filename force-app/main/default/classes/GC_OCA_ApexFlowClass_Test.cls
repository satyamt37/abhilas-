@isTest
public class GC_OCA_ApexFlowClass_Test {
    static testMethod void test_updateOCA(){
        // Online_Credit_Application__c ocaRec = [Select Id from Online_Credit_Application__c LIMIT 1];
        Online_Credit_Application__c ocaRec = GC_OCA_TestDataGenerator.getOCARecord();
        ocaRec.RecordTypeId=GC_OCA_TestDataGenerator.getPaperAppRecordTypeId();
        Account testAccount =  GC_OCA_TestDataGenerator.createAccount('Applicant Account', 'Customer_Account_Type');  
        update ocaRec;

        GC_OCA_ApexFlowClass.inputVariables inputVar = new GC_OCA_ApexFlowClass.inputVariables();
        inputVar.ocaObjectId = ocaRec.Id;
        inputVar.CountryCode = '1';
        inputVar.screenComponent = 'GC_OCA_BlazeCallout';
        List<GC_OCA_ApexFlowClass.inputVariables> inputVarList = new List<GC_OCA_ApexFlowClass.inputVariables>();
        inputVarList.add(inputVar);
        Test.startTest();
        GC_OCA_ApexFlowClass.updateOCA(inputVarList);
        Test.stopTest();
    }
    static testMethod void test_updateOCA1(){
        // Online_Credit_Application__c ocaRec = [Select Id from Online_Credit_Application__c LIMIT 1];
        Online_Credit_Application__c ocaRec = GC_OCA_TestDataGenerator.getOCARecord();
        ocaRec.RecordTypeId=GC_OCA_TestDataGenerator.getPaperAppRecordTypeId();
        update ocaRec;

        GC_OCA_ApexFlowClass.inputVariables inputVar = new GC_OCA_ApexFlowClass.inputVariables();
        inputVar.ocaObjectId = ocaRec.Id;
        inputVar.CountryCode = '1';
        inputVar.screenComponent = 'GC_OCA_BlazeCallout1';
        List<GC_OCA_ApexFlowClass.inputVariables> inputVarList = new List<GC_OCA_ApexFlowClass.inputVariables>();
        inputVarList.add(inputVar);
        Test.startTest();
        GC_OCA_ApexFlowClass.updateOCA(inputVarList);
        Test.stopTest();
    }
}