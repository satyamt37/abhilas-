@isTest
private class LEX_DM_CollectionLetterControllerTest {

    static testMethod void RunTest() {
        SB_TestData.generateCollectionData();
        Contract_c__c testContract = [select Id from Contract_c__c where Name = 'test contract' limit 1];
        Contract_Letter__c letter = new Contract_Letter__c();
        letter.Customer_Contact__c = 'Test Contact';
        String selectedLetterType = 'AU.DISP1'; //'CN-External Letter of Demand with Guarantor';
        //SB_Ref_Table__c refclass = new SB_Ref_Table__c(Name = selectedLetterType, Letter_Code__c = selectedLetterType, Letter_Description__c = selectedLetterType, Object__c = testContract.Id);
        //insert refclass;
        String att = 'VGhpcyBpcyBhIHRlc3QgcGRm';

        System.assertNotEquals(0, LEX_DM_CollectionLetterController.getLetterTypes(testContract.Id).size());
        System.assertNotEquals(0, LEX_DM_CollectionLetterController.getDealerAddressList().size());
        System.assertNotEquals(0, LEX_DM_CollectionLetterController.getContractTypeList().size());
        System.assertNotEquals(0, LEX_DM_CollectionLetterController.getAgreementInstructionList().size());
        System.assertNotEquals(0, LEX_DM_CollectionLetterController.getDealerList().size());
        System.assertNotEquals(0, LEX_DM_CollectionLetterController.getContractTypeList().size());
        System.assertNotEquals(null, LEX_DM_CollectionLetterController.getFieldLabels());

        String source = LEX_DM_CollectionLetterController.contractSource(testContract.Id);
        System.assert(source.length() > 0);

       LEX_DM_CollectionLetterController.SelectedLetterWrapper slw = LEX_DM_CollectionLetterController.getSelectedLetter('NEUR', testContract.Id);
       

        System.assertNotEquals(0, LEX_DM_CollectionLetterController.queryAssetWrappers(testContract.Id).size());
        //System.assertNotEquals(null, LEX_DM_CollectionLetterController.queryRefClass(selectedLetterType)); 
        List<Asset__c> assetList = LEX_DM_CollectionLetterController.queryAssets(testContract.Id);
        System.assertNotEquals(0, assetList.size());
        List<Insurance_Coverage__c> insuranceList = LEX_DM_CollectionLetterController.queryInsurances(testContract.Id);
        System.assertNotEquals(0, insuranceList.size());

        Test.setMock(WebServiceMock.class, new DM_CollectionServiceCallMock());
        Test.startTest();

        //LEX_DM_CollectionLetterController.generateLetter(letter, testContract.Id, selectedLetterType, new List<Asset__c>(), new List<Insurance_Coverage__c>());
        //Contract_Letter__c generatedContract = [SELECT Id from Contract_Letter__c where Contract__c = :testContract.id];
         //Contract_Letter__c generatedContract = new Contract_Letter__c(Contract__c = testContract.Id);
       // System.assertNotEquals(null, generatedContract);

        //GC_Utility.DetailedResponse resp = LEX_DM_CollectionLetterController.saveAttachment(new GC_Utility.DetailedResponse(), letter, att);
        //System.assert(resp.isSuccess);

        //Attachment letterAsset = [SELECT Id from Attachment where ParentId = :generatedContract.id];
        //System.assertNotEquals(null, letterAsset);
        //System.assertEquals(1, LEX_DM_CollectionLetterController.getLetterList(testContract.Id).size());
    }
}