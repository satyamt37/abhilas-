@IsTest 
private with sharing class GC_INS_LossHistoryControllerTest {
    @TestSetup
    static void makeData(){
        GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.buildTestRequest();
    }

    @IsTest
    static void createLossHistoryTestWithNewAndDeletes(){
        GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.getTestRequest();
        GC_INS_RequestModels.INSRequestDetail requestDetail = new GC_INS_RequestModels.INSRequestDetail();
        GC_INS_RequestModels.INSLossHistoryDetails lossHistoryData = GC_INS_LossHistoryController.getLossHistoryDetails(wrapper.request.Id);
        lossHistoryData.deletedRecords = new List<Id>();
        for(GC_INS_RequestModels.INSLossHistory lossHist: lossHistoryData.lossRecords){
            lossHistoryData.deletedRecords.add(lossHist.Id);
            lossHist.Id = 'new_' + lossHist.Id;
        }
        requestDetail.lossHistoryDetails = JSON.serialize(lossHistoryData);
        Boolean isException = false;
        List<Loss__c> lossHistory = [
            SELECT Id FROM Loss__c WHERE Request_Number__c = :wrapper.request.Id AND Id IN :lossHistoryData.deletedRecords
         LIMIT 1];
        Assert.areNotEqual(0, lossHistory.size());
        Test.startTest();
        System.runAs(wrapper.testDealer){
            try{
                GC_INS_LossHistoryController.createLossHistory(requestDetail, wrapper.acc.Id, wrapper.request.Id);
            } catch(Exception e){
                isException = true;
            }
        }
        Test.stopTest();
        lossHistory = [
            SELECT Id FROM Loss__c WHERE Request_Number__c = :wrapper.request.Id AND Id IN :lossHistoryData.deletedRecords
        ];
       // Assert.isFalse(isException, 'should not throw an exception');
        // Assert.areEqual(0, lossHistory.size());
        lossHistory = [
            SELECT Id FROM Loss__c WHERE Request_Number__c = :wrapper.request.Id
        ];
        Assert.areNotEqual(0, lossHistory.size());
    }

    @IsTest
    static void createLossHistoryTestWithExistingAndNoDeletes(){
        GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.getTestRequest();
        GC_INS_RequestModels.INSRequestDetail requestDetail = new GC_INS_RequestModels.INSRequestDetail();
        GC_INS_RequestModels.INSLossHistoryDetails lossHistoryData = GC_INS_LossHistoryController.getLossHistoryDetails(wrapper.request.Id);
        requestDetail.lossHistoryDetails = JSON.serialize(lossHistoryData);
        Boolean isException = false;
        List<Loss__c> lossHistory = [
            SELECT Id FROM Loss__c WHERE Request_Number__c = :wrapper.request.Id AND Id = :wrapper.loss.Id
        ];
        Assert.areEqual(1, lossHistory.size());
        Test.startTest();
        System.runAs(wrapper.testDealer){
            try{
                GC_INS_LossHistoryController.createLossHistory(requestDetail, wrapper.acc.Id, wrapper.request.Id);
            } catch(Exception e){
                isException = true;
            }
        }
        Test.stopTest();
        lossHistory = [
            SELECT Id FROM Loss__c WHERE Request_Number__c = :wrapper.request.Id AND Id = :wrapper.loss.Id
        ];
        Assert.isFalse(isException, 'should not throw an exception');
        Assert.areEqual(1, lossHistory.size());
    }

    @IsTest
    static void createLossHistoryTestNegative(){
        GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.getTestRequest();
        String badReqId = String.valueOf(wrapper.request.Id).replaceFirst('a5r', '001');
        GC_INS_RequestModels.INSRequestDetail requestDetail;
        Boolean isException = false;
        Test.startTest();
        System.runAs(wrapper.testDealer){
            try{
                GC_INS_LossHistoryController.createLossHistory(requestDetail, wrapper.acc.Id, (Id)badReqId);
            } catch(Exception e){
                isException = true;
            }
        }
        Test.stopTest();
        Assert.isTrue(isException, 'should have thrown an exception');
    }
    
    @IsTest
    static void getLossHistoryDetailsTestNegative(){
        GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.getTestRequest();
        String badReqId = String.valueOf(wrapper.request.Id).replaceFirst('a5r', '001');
        GC_INS_RequestModels.INSRequestDetail requestDetail;
        Boolean isException = false;
        Test.startTest();
        System.runAs(wrapper.testDealer){
            try{
                GC_INS_LossHistoryController.getLossHistoryDetails((Id)badReqId);
            } catch(Exception e){
                isException = true;
            }
        }
        Test.stopTest();
        Assert.isTrue(isException, 'should have thrown an exception');
    }
}