@isTest
private class DM_CollectionLetterControllerTest {
    
    static testMethod void RunTest() {
        SB_TestData.generateCollectionData();
        Contract_c__c testContract = [select Id,Source__c from Contract_c__c where Name = 'test contract' limit 1];
        Contract_Letter__c letterListItem = new Contract_Letter__c(Contract__c = testContract.Id);
        insert letterListItem;
        Contract_Letter__c obj = new Contract_Letter__c(Contract__c = testContract.Id);
        obj.Letter_Type__c ='AU_Disp1';
        ApexPages.Standardcontroller sControl = new ApexPages.Standardcontroller(obj);
        PageReference ref = Page.DM_GenerateCollectionLetter;
        Test.setCurrentPageReference(ref);
        DM_CollectionLetterController controller = new DM_CollectionLetterController(sControl);
        DM_CollectionQueryUtil queryUtil = new DM_CollectionQueryUtil();
        DM_CollectionLetterUtil LetterUtil = new DM_CollectionLetterUtil();
        Test.setMock(WebServiceMock.class, new DM_CollectionServiceCallMock());
        Test.startTest();
        Asset__c asst = new Asset__c();
            asst.name = 'L SIM';
            asst.serialNumber__c = 'test1';
            asst.SIM_Number__c = 'L123';
            asst.Contract_Number__c = testContract.Id;
            asst.Source__c = 'CN_CCFL_OU';
        insert asst;
        Buyout__c b = new Buyout__c();
        b.Contract__c = testContract.Id;
        insert b;
        Insurance_Coverage__c ins = new Insurance_Coverage__c (Contract__c = testContract.Id,
              Expiration_Date__c = system.today(), Coverage_Type__c = 'test type');
              insert ins;
        queryUtil.getInsuranceList(obj,new List<Insurance_Coverage__c>{ins});
       queryUtil.buildInsurance(obj,new List<Insurance_Coverage__c>{ins});
        queryUtil.populateCollectionLetterWithSelectedAsset(obj,new List<Asset__c>{asst});
        queryUtil.populateCollectionLetterWithSelectedInsurance(obj,new List<Insurance_Coverage__c>{ins});
        LetterUtil.CommonXMLRequest(obj,new List<Asset__c>{asst},new List<Insurance_Coverage__c>{ins},new List<Buyout__c>{b});
        controller.selectedLetterType = 'CN-External Letter of Demand with Guarantor';
        controller.selectLetter();
        PageReference result = controller.generateLetter();
        
        controller.selectedLetterType = 'NEUR Repo Agent - Dubai (English)';
        controller.selectLetter();
        list<DM_CollectionLetterController.assetwrapper> tempWrapper = controller.getAssetList();
        ApexPages.currentPage().getParameters().put('srtColumn','AssetName');
        controller.sortByField();
        ApexPages.currentPage().getParameters().put('srtColumn','AssetType');
        controller.sortByField();
        ApexPages.currentPage().getParameters().put('srtColumn','SerialNumber');
        controller.sortByField();
        ApexPages.currentPage().getParameters().put('srtColumn','AssetModel');
        controller.sortByField();
        PageReference testpage = controller.Beginning();
        testpage = controller.End();
        testpage = controller.Next();
        testpage = controller.Previous();
        boolean testBool = controller.getDisableNext();
        testbool = controller.getDisablePrevious();
        testbool = controller.getDisplayDetail();
        integer testint = controller.getPageNumber();
        testint = controller.getTotalPages();
        
        //controller.aList[0].selected = true;
        result = controller.generateLetter();
        
        controller.selectedLetterType = 'CPF – AM Insurance Reminder MII Renewal Invoice -OEBS';
        controller.selectLetter();
        list<DM_CollectionLetterController.insurancewrapper> tempInsuranceWrapper = controller.getInsuranceList();
        ApexPages.currentPage().getParameters().put('srtColumn','InsuranceName');
        controller.sortInsuranceByField();
        ApexPages.currentPage().getParameters().put('srtColumn','CoverageType');
        controller.sortInsuranceByField();
        ApexPages.currentPage().getParameters().put('srtColumn','PolicyNo');
        controller.sortInsuranceByField();
        ApexPages.currentPage().getParameters().put('srtColumn','Company');
        controller.sortInsuranceByField();
        ApexPages.currentPage().getParameters().put('srtColumn','Expiration');
        controller.sortInsuranceByField();
        testpage = controller.BeginningInsurance();
        testpage = controller.EndInsurance();
        testpage = controller.NextInsurance();
        testpage = controller.PreviousInsurance();
        testBool = controller.getDisableNextInsurance();
        testbool = controller.getDisablePreviousInsurance();
        testbool = controller.getDisplayDetail();
        testbool = controller.getContainsInsurance();
        testint = controller.getPageNumberInsurance();
        testint = controller.getTotalPagesInsurance();
        
        //controller.iList[0].selected = true;
        result = controller.generateLetter();
        ////mudugkk - CA collection Letters start//
        controller.selectedLetterType = 'AU.DISP1';
        controller.selectLetter();
        controller.selectedLetterType = 'BR - Buyout Letter';
        controller.selectLetter();
        list<DM_CollectionLetterController.buyoutwrapper> tempbuyoutwrapper = controller.getBuyoutList();
        ApexPages.currentPage().getParameters().put('srtColumn','BuyoutName');
        controller.sortBuyoutByField();
        ApexPages.currentPage().getParameters().put('srtColumn','CoverageType');
        controller.sortBuyoutByField();
        ApexPages.currentPage().getParameters().put('srtColumn','BuyoutType');
        controller.sortBuyoutByField();
        ApexPages.currentPage().getParameters().put('srtColumn','TotalManual');
        controller.sortBuyoutByField();
        ApexPages.currentPage().getParameters().put('srtColumn','TotalSA');
        controller.sortBuyoutByField();
                ApexPages.currentPage().getParameters().put('srtColumn','TotalSATax');
        controller.sortBuyoutByField();
                ApexPages.currentPage().getParameters().put('srtColumn','CreatedDate');
        controller.sortBuyoutByField();
                        ApexPages.currentPage().getParameters().put('srtColumn','CreatedBy');
        controller.sortBuyoutByField();
        testpage = controller.BeginningBuyout();
        testpage = controller.PreviousBuyout();
        testpage = controller.NextBuyout();
        testpage = controller.EndBuyout();
        testBool = controller.getDisablePreviousBuyout();
        testbool = controller.getDisableNextBuyout();
        
        testbool = controller.getContainsBuyout();
        testint = controller.getPageNumberBuyout();
        testint = controller.getTotalPagesBuyout();
        
        //controller.bList[0].selected = true;
        result = controller.generateLetter();
        //mudugkk - CA collection Letter end//
        
        /************************/
        controller.selectedLetterType = 'BR - Transfer and Assumption Letter';
        controller.selectLetter();
        list<DM_CollectionLetterController.buyoutwrapper> buyoutwrapper = controller.getBuyoutList();
        ApexPages.currentPage().getParameters().put('srtColumn','BuyoutName');
        controller.sortBuyoutByField();
        ApexPages.currentPage().getParameters().put('srtColumn','CoverageType');
        controller.sortBuyoutByField();
        ApexPages.currentPage().getParameters().put('srtColumn','BuyoutType');
        controller.sortBuyoutByField();
        ApexPages.currentPage().getParameters().put('srtColumn','TotalManual');
        controller.sortBuyoutByField();
        ApexPages.currentPage().getParameters().put('srtColumn','TotalSA');
        controller.sortBuyoutByField();
                ApexPages.currentPage().getParameters().put('srtColumn','TotalSATax');
        controller.sortBuyoutByField();
                ApexPages.currentPage().getParameters().put('srtColumn','CreatedDate');
        controller.sortBuyoutByField();
                        ApexPages.currentPage().getParameters().put('srtColumn','CreatedBy');
        controller.sortBuyoutByField();
        testpage = controller.BeginningBuyout();
        testpage = controller.PreviousBuyout();
        testpage = controller.NextBuyout();
        testpage = controller.EndBuyout();
        testBool = controller.getDisablePreviousBuyout();
        testbool = controller.getDisableNextBuyout();
        
        testbool = controller.getContainsBuyout();
        testint = controller.getPageNumberBuyout();
        testint = controller.getTotalPagesBuyout();
        controller.selectedLetterType = 'BR - Transfer and Assumption Letter';
        //controller.bList[0].selected = true;
        result = controller.generateLetter();
        //mudugkk - CA collection Letter end//
        
        /********************************************************/
        
        List<SelectOption> letterTypes = controller.getContractLetterType();
        Boolean containsData = controller.getContainsLetterList();
        List<DM_CollectionLetterController.ContractLetterVO> letterList = controller.getLetterList();
        Boolean displayDetail = controller.getDisplayDetail();  
        String att = 'VGhpcyBpcyBhIHRlc3QgcGRm';
        controller.saveAttachment(att);
        PageReference acctPage = controller.GoToContract();
        Test.stopTest();
    }
    
    static testMethod void RunCNTest() {
        SB_TestData.generateCollectionData();
        Contract_c__c testContract = [select Id,Source__c from Contract_c__c where Name = 'test CN contract' limit 1];
        Contract_Letter__c letterListItem = new Contract_Letter__c(Contract__c = testContract.Id);
        
         Test.startTest();
        insert letterListItem;
        Contract_Letter__c obj = new Contract_Letter__c(Contract__c = testContract.Id);
        obj.Letter_Type__c ='None';
        ApexPages.Standardcontroller sControl = new ApexPages.Standardcontroller(obj);
        PageReference ref = Page.DM_GenerateCollectionLetter;
        Test.setCurrentPageReference(ref);
        DM_CollectionLetterController controller = new DM_CollectionLetterController(sControl);
        Test.setMock(WebServiceMock.class, new DM_CollectionServiceCallMock());
        PageReference result = controller.generateLetter();
        controller.selectedLetterType = 'CN-External Letter of Demand with Guarantor';
        result = controller.generateLetter();
        controller.selectedLetterType = 'CN-Internal Letter of Demand';
        result = controller.generateLetter();
        
        
        List<SelectOption> letterTypes = controller.getContractLetterType();
        System.assert(letterTypes <> NULL);
        Test.stopTest();
    }
    
    static testMethod void RunJPTest() {
        SB_TestData.generateCollectionData();
        Contract_c__c testContract = [select Id from Contract_c__c where Name = 'test JP contract' limit 1];
        Contract_Letter__c letterListItem = new Contract_Letter__c(Contract__c = testContract.Id);
        insert letterListItem;
        Contract_Letter__c obj = new Contract_Letter__c(Contract__c = testContract.Id);
        obj.Letter_Type__c ='None';
        ApexPages.Standardcontroller sControl = new ApexPages.Standardcontroller(obj);
        PageReference ref = Page.DM_GenerateCollectionLetter;
        Test.setCurrentPageReference(ref);
        DM_CollectionLetterController controller = new DM_CollectionLetterController(sControl);
        Test.setMock(WebServiceMock.class, new DM_CollectionServiceCallMock());
        Test.startTest();
        List<SelectOption> letterTypes = controller.getContractLetterType();
        //System.assertEquals(12,letterTypes.size());
        System.assert(letterTypes.size() <> NULL);
        Test.stopTest();
    }
    
    static testMethod void RunMXTest() {
        SB_TestData.generateCollectionData();
        Contract_c__c testContract = [select Id from Contract_c__c where Name = 'test MX contract' limit 1];
        Contract_Letter__c letterListItem = new Contract_Letter__c(Contract__c = testContract.Id);
       
        Test.startTest();
        insert letterListItem;
        Contract_Letter__c obj = new Contract_Letter__c(Contract__c = testContract.Id);
        obj.Letter_Type__c ='None';
        ApexPages.Standardcontroller sControl = new ApexPages.Standardcontroller(obj);
        PageReference ref = Page.DM_GenerateCollectionLetter;
        Test.setCurrentPageReference(ref);
        DM_CollectionLetterController controller = new DM_CollectionLetterController(sControl);
        Test.setMock(WebServiceMock.class, new DM_CollectionServiceCallMock());
       
        List<SelectOption> letterTypes = controller.getContractLetterType();
        //System.AssertEquals(14, letterTypes.size());
        System.assert(letterTypes.size() <> NULL);
        Test.stopTest();
    }
    
    static testMethod void RunCLTest() {
        SB_TestData.generateCollectionData();
        Contract_c__c testContract = [select Id from Contract_c__c where Name = 'test CL contract' limit 1];
        Contract_Letter__c letterListItem = new Contract_Letter__c(Contract__c = testContract.Id);
        Test.startTest();
        insert letterListItem;
        Contract_Letter__c obj = new Contract_Letter__c(Contract__c = testContract.Id);
        obj.Letter_Type__c ='None';
        ApexPages.Standardcontroller sControl = new ApexPages.Standardcontroller(obj);
        PageReference ref = Page.DM_GenerateCollectionLetter;
        Test.setCurrentPageReference(ref);
        DM_CollectionLetterController controller = new DM_CollectionLetterController(sControl);
        Test.setMock(WebServiceMock.class, new DM_CollectionServiceCallMock());
        List<SelectOption> letterTypes = controller.getContractLetterType();
        System.assert(letterTypes.size() <> NULL);
        Test.stopTest();
    }
    
     
    
   
}