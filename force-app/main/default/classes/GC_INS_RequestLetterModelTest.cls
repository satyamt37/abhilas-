@IsTest 
private with sharing class GC_INS_RequestLetterModelTest {
    @IsTest
    static void requestLetterModelTest(){
        Test.startTest();
        GC_INS_RequestLetterModel model = new GC_INS_RequestLetterModel();
        model.transactionId = 'blahblahblah';
        model.routing = new GC_INS_RequestLetterModel.Routing();
        model.letter = new GC_INS_RequestLetterModel.Letter();
        model.account = new GC_INS_RequestLetterModel.Account();
        model.assets = new List<GC_INS_RequestLetterModel.Assets>();
        model.losses = new List<GC_INS_RequestLetterModel.LossHistory>();
        model.losses.add(new GC_INS_RequestLetterModel.LossHistory());
        model.assets.add(new GC_INS_RequestLetterModel.Assets());
        Test.stopTest();
        
    }
}