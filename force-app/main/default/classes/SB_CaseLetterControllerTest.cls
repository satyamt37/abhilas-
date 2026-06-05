@isTest
private class SB_CaseLetterControllerTest {

    static testMethod void RunTestOne() {
        SB_TestData.generateCaseData();
        Case testCase = [select Id from Case limit 1];
        SB_Case_Letter__c letterListItem = new SB_Case_Letter__c(Case__c = testCase.Id);
        insert letterListItem;
        SB_Case_Letter__c obj = new SB_Case_Letter__c(Case__c = testCase.Id);
        obj.Letter_Type__c ='None';
        
        
        ApexPages.Standardcontroller sControl = new ApexPages.Standardcontroller(obj);
        PageReference ref = Page.SB_GenerateCaseLetter;
        Test.setCurrentPageReference(ref);
        SB_CaseLetterController controller = new SB_CaseLetterController(sControl);
        Asset__c testAsset = [select Id from Asset__c where Name = 'test Asset'];
        SB_CaseLetterController.assetwrapper  conW = new SB_CaseLetterController.assetwrapper (testAsset);  //Covering inner/wrapper class
        SB_CaseLetterController.sortExpression='ContractName';
        conW.compareTo(conW); 
        
        SB_CaseLetterController.assetwrapper  conW1 = new SB_CaseLetterController.assetwrapper (testAsset);  //Covering inner/wrapper class
        SB_CaseLetterController.sortExpression='AssetName';
        conW.compareTo(conW1); 
        
         
        SB_CaseLetterController.assetwrapper  conW2 = new SB_CaseLetterController.assetwrapper (testAsset);  //Covering inner/wrapper class
        SB_CaseLetterController.sortExpression='AssetType';
        conW.compareTo(conW2); 
        
        SB_CaseLetterController.assetwrapper  conW3 = new SB_CaseLetterController.assetwrapper (testAsset);  //Covering inner/wrapper class
        SB_CaseLetterController.sortExpression='SerialNumber';
        conW.compareTo(conW3 ); 
        
        SB_CaseLetterController.assetwrapper  conW4 = new SB_CaseLetterController.assetwrapper (testAsset);  //Covering inner/wrapper class
        SB_CaseLetterController.sortExpression='AssetModel';
        conW.compareTo(conW4 ); 
        
        
        controller.getActiveList();
        controller.Next();
        controller.End();
        controller.Previous();
        controller.Beginning();
        controller.sortByField();
        controller.getDisablePrevious();
        controller.getDisableNext();
        controller.getPageNumber();
        controller.getTotalPages();
        
        
        
        ApexPages.Message[] pageMessages = ApexPages.getMessages();
            //System.assertNotEquals(0, pageMessages.size());
             Boolean emptySave = false;
            
            for(ApexPages.Message message : pageMessages) {
                if(message.getSeverity() == ApexPages.Severity.ERROR) {
                       emptySave = true;        
                   }
            }
            
           
         Boolean disablePrevious = controller.getDisablePrevious();
         System.assert(disablePrevious);
         Boolean disableNext = controller.getDisableNext();
         Integer PageNumber= controller.getPageNumber();
         System.assertEquals(1, PageNumber, 'Actual Number ==> '+PageNumber);
         Integer totalPages = controller.getTotalPages();
         ApexPages.currentPage().getParameters().put('srtColumn','AssetType');
            controller.sortByField();
            ApexPages.currentPage().getParameters().put('srtColumn','SerialNumber');
            controller.sortByField();
            ApexPages.currentPage().getParameters().put('srtColumn','AssetModel');
            controller.sortByField();
            ApexPages.currentPage().getParameters().put('srtColumn','AssetName');
            controller.sortByField();
            ApexPages.currentPage().getParameters().put('srtColumn','ContractName');
            controller.sortByField();
            
        PageReference testpage = controller.Beginning();
        testpage = controller.End();
        testpage = controller.Next();
        testpage = controller.Previous();
        boolean testBool = controller.getDisableNext();
        testbool = controller.getDisablePrevious();
        testbool = controller.getDisplayDetail();
        testbool = controller.getContainsLetterList();
        integer testint = controller.getPageNumber();
        
        testint = controller.getTotalPages();
        
             if(controller.aList.size() > 0){
            controller.aList[0].selected = true;
        }
        
        Test.setMock(WebServiceMock.class, new SB_CaseServiceCallMock());
        
        Test.startTest();
        
        controller.selectedLetterType = 'test letter class 1';
        PageReference result = controller.generateLetter();
        controller.selectedLetterType = 'test letter class 2';
        result = controller.generateLetter();
         controller.selectedLetterType = 'AUS - Cat Card - Dispute Resolved C';
        result = controller.generateLetter();
        controller.selectedLetterType = 'DL Guarantor Demand';
        result = controller.generateLetter();
        controller.selectedLetterType = 'Voluntary Surrender - Affidavit';
        result = controller.generateLetter();
                            controller.selectedLetterType  ='Panama - Carta de No Adeudo';
                result = controller.generateLetter();

        controller.selectedLetterType = 'Non Compliant Letter';
        result = controller.generateLetter();
    
        controller.selectedLetterType = 'Reservation of Rights Letter';
        result = controller.generateLetter();
    
        controller.selectedLetterType = 'OL Guarantor Demand2';
        result = controller.generateLetter();
        
        controller.selectedLetterType = 'US - Paid in Full Final Letter';
        result = controller.generateLetter();
        
        controller.selectedLetterType = 'ID.SUR1';
        result = controller.generateLetter();
        
        controller.selectedLetterType = 'CSFL Cat Card - Affidavit Letter';
        result = controller.generateLetter();
        
        controller.selectedLetterType = 'Mexico - Carta Cobro 61-90';
        result = controller.generateLetter();
        
        controller.selectedLetterType = 'Panama - Carta de Cobro Ultimatum';
        result = controller.generateLetter();   
        
        controller.selectedLetterType = 'NZ.PAYOFF1';
        result = controller.generateLetter();

        controller.selectedLetterType = 'ID.GuarantorLetter01';
        result = controller.generateLetter();

        controller.selectedLetterType = 'AU.PAYOFF.Multiple';
        result = controller.generateLetter();
        
        System.assert(ApexPages.hasMessages(ApexPages.SEVERITY.ERROR));
        List<SelectOption> letterTypes = controller.getLetterType();
        Boolean containsData = controller.getContainsLetterList();
        List<SB_CaseLetterController.CaseLetterVO> letterList = controller.getLetterList();
        Boolean displayDetail = controller.getDisplayDetail();  
        String att = 'VGhpcyBpcyBhIHRlc3QgcGRm';
        controller.saveAttachment(att);
        PageReference acctPage = controller.GoToCase();
        SB_CaseLetterController.CaseLetterVO vo = new SB_CaseLetterController.CaseLetterVO();
        vo.attId = 'test';
        vo.link = 'test';
        Test.stopTest();
        
    }
    
   
    static testMethod void TestUtil() {
    SB_TestData.generateCaseData();

    Case testCase = [select Id from Case limit 1];
    CaseContract__c caseContract = [
        SELECT Contract__c
        FROM CaseContract__c
        WHERE Case__c = :testCase.Id
        LIMIT 1
    ];
    Contract_c__c testContract = [
        SELECT Id, Total_OEBS_Contract_Due__c, Past_Due_Total__c, Total_Late_Charges_Due__c
        FROM Contract_c__c
        WHERE Id = :caseContract.Contract__c
        LIMIT 1
    ];
    testContract.Past_Due_Total__c = 0;
    testContract.Total_Late_Charges_Due__c = 0;
    update testContract;

    List<Letter_Reference_Table__mdt> letterConfig = [
        SELECT Letter_Name__c
        FROM Letter_Reference_Table__mdt
        WITH USER_MODE
        LIMIT 1
    ];
    System.assert(!letterConfig.isEmpty(), 'Expected at least one Letter_Reference_Table__mdt record.');

    SB_Case_Letter__c letterListItem = new SB_Case_Letter__c(
        Case__c = testCase.Id,
        Letter_Type__c = letterConfig[0].Letter_Name__c
    );
    SB_CaseLetterUtil letterUtil = new SB_CaseLetterUtil();
    List<Asset__c> selectedAssets = [SELECT Id FROM Asset__c LIMIT 1];

    Test.startTest();
    salesforcedocumentlibSfcaserequest.SFCaseRequest testRequest = letterUtil.getXMLRequest(letterListItem);
    salesforcedocumentlibSfcaserequest.SFCaseRequest testRequestWithAssets = letterUtil.getXMLRequest(letterListItem, selectedAssets);
    Test.stopTest();

    System.assertNotEquals(NULL, testRequest);
    System.assertNotEquals(NULL, testRequest.SFLetters);
    System.assertNotEquals(NULL, testRequestWithAssets);
    
    }

    @isTest
    private static void contractPaginationAndGetters() {
        SB_TestData.generateCaseData();
        Case testCase = [SELECT Id FROM Case LIMIT 1];
        SB_Case_Letter__c obj = new SB_Case_Letter__c(Case__c = testCase.Id, Letter_Type__c = 'AU.PAYOFF.Multiple');

        ApexPages.StandardController sControl = new ApexPages.StandardController(obj);
        Test.setCurrentPageReference(Page.SB_GenerateCaseLetter);
        SB_CaseLetterController controller = new SB_CaseLetterController(sControl);

        Test.startTest();

        // Active table navigation
        controller.currentTable = 'activeContracts';
        controller.BeginningContracts();
        controller.NextContracts();
        controller.EndContracts();
        controller.PreviousContracts();

        // Inactive table navigation
        controller.currentTable = 'inactiveContracts';
        controller.BeginningContracts();
        controller.NextContracts();
        controller.EndContracts();
        controller.PreviousContracts();

        // All pages
        Integer ap   = controller.getActivePageNumber();
        Integer ip   = controller.getInactivePageNumber();
        Integer tap  = controller.getTotalPagesActive();
        Integer tip  = controller.getTotalPagesInactive();

        // Disable previous/next getters
        Boolean dpa  = controller.getDisablePreviousActive();
        Boolean dpi  = controller.getDisablePreviousInactive();
        Boolean dna  = controller.getDisableNextActive();
        Boolean dni  = controller.getDisableNextInactive();
        List<SB_CaseLetterController.ContractWrapper> al = controller.getActiveContractList();
        List<SB_CaseLetterController.ContractWrapper> il = controller.getInactiveContractList();

        Test.stopTest();

        System.assertNotEquals(null, al);
        System.assertNotEquals(null, il);
        System.assertEquals(true, dpa, 'Should be at first active page');
        System.assertEquals(true, dpi, 'Should be at first inactive page');
    }

    @isTest
    private static void getGuarantors() {
        SB_TestData.generateCaseData();
        Case testCase = [SELECT Id FROM Case LIMIT 1];
        SB_Case_Letter__c obj = new SB_Case_Letter__c(Case__c = testCase.Id, Letter_Type__c = 'ID.GurantorLetter01');

        ApexPages.StandardController sControl = new ApexPages.StandardController(obj);
        Test.setCurrentPageReference(Page.SB_GenerateCaseLetter);
        SB_CaseLetterController controller = new SB_CaseLetterController(sControl);

        Test.startTest();
        List<SelectOption> guarantors = controller.getGuarantors();
        Test.stopTest();

        System.assertNotEquals(null, guarantors);
        System.assert(guarantors.size() >= 1, 'At least the --None-- option should be present');
    }
}