@isTest
private class LEX_SB_GenerateAcctLetterControllerTest {
    @testsetup
    static void setupTestData(){
        SB_TestData.generateContractData();
    }
    @isTest 
    static void testGetLetterTypes() {
        
        Account testAccount = [select Id from Account where Name = 'test account' limit 1];
        SB_Account_Letter__c letterListItem = new SB_Account_Letter__c(Account__c = testAccount.Id);
        insert letterListItem;

        List<GC_Utility.PicklistOption> letterTypes = LEX_SB_GenerateAcctLetterController.getLetterTypes(testAccount.Id);
        system.assert(letterTypes.isEmpty());
        

        //test with US source
        testAccount.Source__c = 'US';
        update testAccount;
        letterTypes = LEX_SB_GenerateAcctLetterController.getLetterTypes(testAccount.Id);
        system.assert(!letterTypes.isEmpty());


        //test with AU
        testAccount.Source__c = 'AU';
        update testAccount;
        letterTypes = LEX_SB_GenerateAcctLetterController.getLetterTypes(testAccount.Id);
        system.assert(!letterTypes.isEmpty());

        //test with other
        testAccount.Source__c = 'Other';
        update testAccount;
        letterTypes = LEX_SB_GenerateAcctLetterController.getLetterTypes(testAccount.Id);
        system.assert(!letterTypes.isEmpty());
        System.assertNotEquals(0, LEX_SB_GenerateAcctLetterController.queryAsset(testAccount.Id).size());
        System.assertNotEquals(0, LEX_SB_GenerateAcctLetterController.queryInactiveContract(testAccount.Id).size());

    }

    @isTest 
    static void testGetRepoTypes() {
        List<GC_Utility.PicklistOption>  picklistValues = LEX_SB_GenerateAcctLetterController.getRepoTypes();
        System.assert(!picklistValues.isEmpty());
    }

    @isTest 
    static void testGetActionTakenTypes() {
        List<GC_Utility.PicklistOption>  picklistValues = LEX_SB_GenerateAcctLetterController.getActionTakenTypes();
        System.assert(!picklistValues.isEmpty());
    }

    @isTest 
    static void testGetLetterList() {
        Account testAccount = [select Id from Account where Name = 'test account' limit 1];
        SB_Account_Letter__c letterListItem = new SB_Account_Letter__c(Account__c = testAccount.Id, Letter_Type__c='xyz');
        insert letterListItem;

        Blob data = EncodingUtil.base64Decode('VGhpcyBpcyBhIHRlc3QgcGRm');
        Attachment attachment = new Attachment();
        attachment.Body = data;        
        attachment.Name = letterListItem.Letter_Type__c+'.pdf';        
        attachment.ContentType = 'application/pdf';        
        attachment.IsPrivate = false;        
        attachment.ParentId = letterListItem.Id;        
        insert attachment;  

        List<LEX_SB_GenerateAcctLetterController.AcctLetterVO>  letters = LEX_SB_GenerateAcctLetterController.getLetterList(testAccount.Id);
        System.assert(!letters.isEmpty());
         LEX_SB_GenerateAcctLetterController.RefClassResponseWrapper slw = LEX_SB_GenerateAcctLetterController.getRefClass('TEST', testAccount.Id);
    }

    @isTest 
    static void testgenerateAccountLetterWithAssets() {
        Account testAccount = [select Id from Account where Name = 'test account' limit 1];
        LEX_SB_GenerateAcctLetterController.RefClassResponseWrapper  refClassResponse = LEX_SB_GenerateAcctLetterController.getRefClass(
                                                                                        'test letter class 2',
                                                                                        testAccount.Id);
        Test.setMock(WebServiceMock.class, new SB_AccountServiceCallMock());
        Test.startTest();
        GC_Utility.DetailedResponse generateLetterResponse = LEX_SB_GenerateAcctLetterController.generateAccountLetter(
                                                            'test letter class 2',
                                                            testAccount.Id,
                                                            new SB_Account_Letter__c(),
                                                            JSON.serialize(refClassResponse.assets),
                                                            '[]',
                                                            '[]',
                                                            refClassResponse.refClass);
        Test.stopTest();
    }

    @isTest 
    static void testsaveAttachment() {
        Account testAccount = [select Id from Account where Name = 'test account' limit 1];
        SB_Account_Letter__c accountLetter = new SB_Account_Letter__c(Account__c = testAccount.Id, Letter_Type__c = 'test letter class 2');
        
        LEX_SB_GenerateAcctLetterController.saveAttachment('VGhpcyBpcyBhIHRlc3QgcGRm', accountLetter);
    }

    @isTest 
    static void testGetRefClassWithAssets() {
        Account testAccount = [select Id from Account where Name = 'test account' limit 1];
        LEX_SB_GenerateAcctLetterController.RefClassResponseWrapper  refClassResponse = LEX_SB_GenerateAcctLetterController.getRefClass(
                                                                                        'test letter class 2',
                                                                                        testAccount.Id);
        
        //System.assert(refClassResponse.isSuccess);
        //system.assert(refClassResponse.assets.size() > 0);
    }
    
     @isTest 
    static void testGetFieldLabels() {
        LEX_SB_GenerateAcctLetterController.FieldLabels  labels = LEX_SB_GenerateAcctLetterController.getFieldLabels();
        System.assert(labels.letterType != null);
    }
  }

   // @isTest 
   // static void testGetRefClassWithContracts() {
    //    Account testAccount = [select Id from Account where Name = 'test account' limit 1];
        //insert new SB_Ref_Table__c(Name = 'ref contract', Country_Code__c = 'test', Object__c = 'test object',
                                        //Company_Code__c = 'testcode',letter_code__c = 'USACCREPOSLTR' ,Letter_Description__c = 'test',class__c='7');

      //  LEX_SB_GenerateAcctLetterController.RefClassResponseWrapper  refClassResponse = LEX_SB_GenerateAcctLetterController.getRefClass(
       //                                                                                 'ref contract',
        //                                                                                testAccount.Id);
        
       // System.assert(refClassResponse.isSuccess);
       // system.assert(refClassResponse.inactiveContractList.size() > 0);
    //}