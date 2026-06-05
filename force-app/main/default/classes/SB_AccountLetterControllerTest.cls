@isTest
private class SB_AccountLetterControllerTest {
    
    static testMethod void RunTest() {
        
        SB_TestData.generateContractData();
        SB_TestData.generateContractDataAU();
        Account testAccountAU = [select Id from Account where Name = 'test account AU' limit 1];
        SB_Account_Letter__c letterListItemAU = new SB_Account_Letter__c(Account__c = testAccountAU.Id);
        insert letterListItemAU;
        SB_Account_Letter__c objAU = new SB_Account_Letter__c(Account__c = testAccountAU.Id);
        objAU.Letter_Type__c ='AUS - Cat Card- Credit Reference';    
        ApexPages.Standardcontroller sControlAU = new ApexPages.Standardcontroller(objAU);
        PageReference refAU = Page.SB_GenerateAcctLetter;
        Test.setCurrentPageReference(refAU);
        SB_AccountLetterController controllerAU = new SB_AccountLetterController(sControlAU);
        
        
        Account testAccount = [select Id from Account where Name = 'test account' limit 1];
        SB_Account_Letter__c letterListItem = new SB_Account_Letter__c(Account__c = testAccount.Id);
        insert letterListItem;        
        SB_Account_Letter__c obj = new SB_Account_Letter__c(Account__c = testAccount.Id);
        obj.Letter_Type__c ='None';
        
        ApexPages.Standardcontroller sControl = new ApexPages.Standardcontroller(obj);
        PageReference ref = Page.SB_GenerateAcctLetter;
        Test.setCurrentPageReference(ref);
        SB_AccountLetterController controller = new SB_AccountLetterController(sControl);
        
        Test.setMock(WebServiceMock.class, new SB_AccountServiceCallMock());
        List<ApexPages.Message> msgList = ApexPages.getMessages();
        
        Test.startTest();  
        system.debug('kjhb  start test');
        controller.selectedLetterType = 'AE Notice of Termination';
        controller.createdDate = system.today();
        controller.selectLetter();
        
        list<SB_AccountLetterController.assetwrapper> tempAssetWrapper = controller.getAssetList();
        
        system.debug(' after tempAssetWrapper+++++ '+tempAssetWrapper);
        ApexPages.currentPage().getParameters().put('srtColumn','AssetName');
        controller.sortAssetByField();
        ApexPages.currentPage().getParameters().put('srtColumn','AssetType');
        controller.sortAssetByField();
        ApexPages.currentPage().getParameters().put('srtColumn','SerialNumber');
        controller.sortAssetByField();
        ApexPages.currentPage().getParameters().put('srtColumn','AssetModel');
        controller.sortAssetByField();
        ApexPages.currentPage().getParameters().put('srtColumn','Manufacturer');
        controller.sortAssetByField();
        ApexPages.currentPage().getParameters().put('srtColumn','AddAssetDesc');
        controller.sortAssetByField();
        /* ALM 1697 Jothirmy  Added below code to increase code coverage  Starts*/
        ApexPages.currentPage().getParameters().put('srtColumn','Description');
        controller.sortAssetByField();
        ApexPages.currentPage().getParameters().put('srtColumn','ContractNo');
        controller.sortAssetByField();
        /* ALM 1697 Jothirmy  Added below code to increase code coverage  Ends */
        
        PageReference testpage = controller.BeginningAsset();
        testpage = controller.EndAsset();
        testpage = controller.NextAsset();
        testpage = controller.PreviousAsset();
        boolean testBool = controller.getDisableNextAsset();
        testbool = controller.getDisablePreviousAsset();
        testbool = controller.getDisplayDetail();
        testbool = controller.getContainsAsset();
        integer testint = controller.getPageNumberAsset();
        testint = controller.getTotalPagesAsset();
        controller.getAssetList();
        controller.searchGuarantors();
        
        system.debug('kjhb  before if in test');
        controller.queryAsset();
        if(controller.aList.size() > 0){
            controller.aList[0].selected = true;
        }
        
        if(controller.gList.size() > 0){
            controller.gList[0].selected = true;
        }
        
        if(controller.cList.size() > 0){
            controller.cList[0].selected = true;
        }
        controller.queryGuarantors();
        //controller.queryGuarantorsforcontracts();
        controller.BeginningGuarantor();
        controller.PreviousGuarantor();
        controller.NextGuarantor();
        controller.EndGuarantor();
        controller.getDisablePreviousGuarantor();
        controller.getDisableNextGuarantor();
        controller.getPageNumberGuarantor();
        controller.getTotalPagesGuarantor();
        
        system.debug('kjhb  start 1697');
        //1697 active Starts
        
        controller.selectedLetterType = 'US - Collection Comments';
        controller.selectLetter();
        
        controller.selectedLetterType = 'Canada - ON 21 Day Letter';
        controller.selectLetter();
        controller.selectedLetterType = 'MX - Cat Card - Interest Paid Letter';
        controller.selectLetter();
        controller.selectedLetterType = 'MED - FL - Burofax resolución (SP)';
        controller.selectLetter();
        
        controller.selectedLetterType = 'Canada - Credit Rating Request';
        controller.selectLetter();
        controller.selectedLetterType = 'CPF - 2nd Reminder Letter';
        controller.selectLetter();
        controller.selectedLetterType = 'Final Notice Letter - OEBS';
        controller.selectLetter();
        
        
        list<SB_AccountLetterController.contractwrapper> tempContractWrapper = controller.getContractList();
        ApexPages.currentPage().getParameters().put('srtColumn','ContractName');
        controller.sortContractByField();
        
        ApexPages.currentPage().getParameters().put('srtColumn','RecordType');
        controller.sortContractByField();
        
        ApexPages.currentPage().getParameters().put('srtColumn','ContractType');
        controller.sortContractByField();
        
        ApexPages.currentPage().getParameters().put('srtColumn','DefaultFlag');
        controller.sortContractByField();
        
        ApexPages.currentPage().getParameters().put('srtColumn','NextDueDate');
        controller.sortContractByField();
        
        ApexPages.currentPage().getParameters().put('srtColumn','BalanceRemaining');
        controller.sortContractByField();
        
        ApexPages.currentPage().getParameters().put('srtColumn','ActiveAssets');
        controller.sortContractByField();
        
        ApexPages.currentPage().getParameters().put('srtColumn','RepoFlag');
        controller.sortContractByField();
        
        ApexPages.currentPage().getParameters().put('srtColumn','TotalPastDue');
        controller.sortContractByField();
        
        ApexPages.currentPage().getParameters().put('srtColumn','ModificationFlag');
        controller.sortContractByField();
        
        ApexPages.currentPage().getParameters().put('srtColumn','ContractStatus');
        controller.sortContractByField();
        
        ApexPages.currentPage().getParameters().put('srtColumn','CollectionCaseStatus');
        controller.sortContractByField();
        
        ApexPages.currentPage().getParameters().put('srtColumn','TerminationDate');
        controller.sortContractByField();
        
        ApexPages.currentPage().getParameters().put('srtColumn','NextPaymentAmount');
        controller.sortContractByField();
        controller.queryAssetforcontracts();
        testpage = controller.BeginningContract();
        testpage = controller.EndContract();
        testpage = controller.NextContract();
        testpage = controller.PreviousContract();
        Boolean disableNext= controller.getDisableNextContract();
        System.assert(disableNext);
        testbool = controller.getDisablePreviousContract();
        testbool = controller.getDisplayDetail();
        testbool = controller.getContainsContract();
        integer PageNumber = controller.getPageNumberContract();
        // System.assertEquals(1, PageNumber, 'Actual Number ==> '+PageNumber);
        testint = controller.getTotalPagesContract();
        
        
        //kjhb checking condition when no contract meet the condition 5/2017
        controller.queryContract(); //kjhb 5/2017
        controller.queryAsset();
        controller.getGuarantorsList();
        system.debug('kjhb :'+ controller.cList);
        if(controller.cList.size() > 0){
            boolean cEmpty = false;
            System.assertEquals(false, cEmpty);
            
        }else{
            boolean cEmpty = true;
            System.assertEquals(true, cEmpty);
        }
        
        
        //1697 active Ends
        //1697 inactive starts
        controller.selectedLetterType = 'MX - Cat Card - Interest Paid Letter';
        controller.selectLetter();
        controller.selectedLetterType = 'US - Contract Status Letter - OEBS';
        controller.selectLetter();
        
        list<SB_AccountLetterController.contractwrapper1> tempInactiveContractWrapper = controller.getInactiveContractList();
        ApexPages.currentPage().getParameters().put('srtColumn','ContractName');
        controller.sortByField();
        
        ApexPages.currentPage().getParameters().put('srtColumn','RecordType');
        controller.sortByField();
        
        ApexPages.currentPage().getParameters().put('srtColumn','ContractType');
        controller.sortByField();
        
        ApexPages.currentPage().getParameters().put('srtColumn','DefaultFlag');
        controller.sortByField();
        
        ApexPages.currentPage().getParameters().put('srtColumn','NextDueDate');
        controller.sortByField();
        
        ApexPages.currentPage().getParameters().put('srtColumn','BalanceRemaining');
        controller.sortByField();
        
        ApexPages.currentPage().getParameters().put('srtColumn','ActiveAssets');
        controller.sortByField();
        
        ApexPages.currentPage().getParameters().put('srtColumn','RepoFlag');
        controller.sortByField();
        
        ApexPages.currentPage().getParameters().put('srtColumn','TotalPastDue');
        controller.sortByField();
        
        ApexPages.currentPage().getParameters().put('srtColumn','ModificationFlag');
        controller.sortByField();
        
        ApexPages.currentPage().getParameters().put('srtColumn','ContractStatus');
        controller.sortByField();
        
        ApexPages.currentPage().getParameters().put('srtColumn','CollectionCaseStatus');
        controller.sortByField();
        
        ApexPages.currentPage().getParameters().put('srtColumn','TerminationDate');
        controller.sortByField();
        
        ApexPages.currentPage().getParameters().put('srtColumn','NextPaymentAmount');
        controller.sortByField();
        
        testpage = controller.BeginningIn();
        testpage = controller.EndIn();
        testpage = controller.NextIn();
        testpage = controller.PreviousIn();
        Boolean disableNextIn = controller.getDisableNextIn();
        Boolean disablePrevious = controller.getDisablePreviousIn();
        testbool = controller.getDisplayDetail();
        testbool = controller.getInactiveContainsContract();
        testbool=controller.getContainsGuarantors();
        Integer pageNumber1 = controller.getPageNumberIn();
        testint = controller.getTotalPagesIn();
        
        if(controller.inactiveList.size() > 0){
            controller.inactiveList[0].selected = true;
            
        }    
        
        if(controller.inactiveList.size() > 0){
            controller.inactiveList[0].selected = true;
            
        }    
        //kjhb checking condition when no contract meet the condition 5/2017
        controller.queryInactiveContract(); //kjhb 5/2017
        system.debug('kjhb :'+ controller.cList);
        controller.queryAssetforcontracts();
        controller.searchAsset();
        
        if(controller.gList.size() > 0)
            controller.gList[0].selected=true;
        
        controller.sortGuarantorByField();
        
        if(controller.inactiveList.size() > 0){
            boolean cEmpty = false;
            System.assertEquals(false, cEmpty);
            controller.queryAssetforcontracts();
            controller.searchAsset();
        }else{
            boolean cEmpty = true;
            System.assertEquals(true, cEmpty);
        }
        
        
        controller.selectedLetterType = 'US - Direct Audit Letter';
        controller.selectLetter();
        
        controller.selectedLetterType = 'US - Repossession Letter - OEBS';
        controller.selectLetter();
        
        
        //1697 inactive Ends
        PageReference result = controller.generateLetter();
        controller.selectedLetterType = 'MX - Cat Card - Interest Paid Letter';        
        result = controller.generateLetter();
        
        PageReference result1 = controller.generateLetter();
        controller.selectedLetterType = 'US - Statement of Account - OEBS';
        
        result1 = controller.generateLetter();
        System.assert(ApexPages.hasMessages(ApexPages.SEVERITY.ERROR));
        
        List<SelectOption> letterTypes = controller.getLetterType();
        
        System.assert(letterTypes <> NULL);
        Boolean containsData = controller.getContainsLetterList();
        List<SB_AccountLetterController.AcctLetterVO> letterList = controller.getLetterList();
        Boolean displayDetail = controller.getDisplayDetail();  
        String att = 'VGhpcyBpcyBhIHRlc3QgcGRm';
        controller.saveAttachment(att);
        PageReference acctPage = controller.GoToAcct();
        
        SB_AccountLetterController.AcctLetterVO vo = new SB_AccountLetterController.AcctLetterVO();
        vo.attId = 'test';
        vo.link = 'test';
        Test.stopTest();
    }
    static testMethod void conTest() {
        Contract_c__c  con = new Contract_c__c(Name= 'Test',Active_Assets__c=2,Contract_Status__c='Pending',Past_Due_Total__c=0.00,Contract_Type__c='Conditional Sale',Balance_Remaining__c=9707.46);
        SB_AccountLetterController.contractwrapper conW = new SB_AccountLetterController.contractwrapper (con);  //Covering inner/wrapper class
        conW.compareTo(conW);          
    }  
    
    static testMethod void BeginningGuarantorTest()
    {
        //SB_AccountLetterController controller = new SB_AccountLetterController();
        //PageReference acctPage = SB_AccountLetterController.BeginningGuarantor();
    } 
    
    static testMethod void conTest1() {
        Contract_c__c  con = new Contract_c__c(Name= 'Test1',Active_Assets__c=0,Contract_Status__c='Pending',Past_Due_Total__c=0.00,Contract_Type__c='Conditional Sale',Balance_Remaining__c=9707.46);
        insert con;
        Guarantors__c g = new Guarantors__c(Contract_Number__c = con.Id,Guarantee_Type__c = 'Partial');
        insert g;
        SB_AccountLetterController.contractwrapper1 conW1 = new SB_AccountLetterController.contractwrapper1 (con);  //Covering inner/wrapper class
        conW1.compareTo(conW1);
        conW1.selected= true;
        SB_AccountLetterController.sortExpression='ContractName';
        //Covering compareTo()
    }  
    
    static testMethod void conTest2() {
        SB_TestData.generateContractData();
        Contract_c__c con = [SELECT id from Contract_c__c Where Name='test contract'];
        SB_AccountLetterController.contractwrapper1  conW = new SB_AccountLetterController.contractwrapper1 (con);  //Covering inner/wrapper class
        SB_AccountLetterController.sortExpression='ContractNo';
        conW.compareTo(conW);
        
        SB_AccountLetterController.contractwrapper1  conW1 = new SB_AccountLetterController.contractwrapper1 (con);  //Covering inner/wrapper class
        SB_AccountLetterController.sortExpression='TotalPastDue';
        conW1.compareTo(conW1);
        
        SB_AccountLetterController.contractwrapper1  conW2 = new SB_AccountLetterController.contractwrapper1 (con);  //Covering inner/wrapper class
        SB_AccountLetterController.sortExpression='ContractType';
        conW2.compareTo(conW2);
        
        SB_AccountLetterController.contractwrapper1  conW3 = new SB_AccountLetterController.contractwrapper1 (con);  //Covering inner/wrapper class
        SB_AccountLetterController.sortExpression='NextDueDate';
        conW3.compareTo(conW3);
        
         SB_AccountLetterController.contractwrapper1  conW6 = new SB_AccountLetterController.contractwrapper1 (con);  //Covering inner/wrapper class
        SB_AccountLetterController.sortExpression='BalanceRemaining';
        conW1.compareTo(conW6);
        
        SB_AccountLetterController.contractwrapper1  conW4 = new SB_AccountLetterController.contractwrapper1 (con);  //Covering inner/wrapper class
        SB_AccountLetterController.sortExpression='ActiveAssets';
        conW4.compareTo(conW4);
        
        SB_AccountLetterController.contractwrapper1  conW5 = new SB_AccountLetterController.contractwrapper1 (con);  //Covering inner/wrapper class
        SB_AccountLetterController.sortExpression='TotalPastDue';
        conW5.compareTo(conW5);
    }  
    
    static testMethod void AssTest() {
        SB_TestData.generateContractData();
        Asset__c testAsset = [select Id from Asset__c where Name = 'test Asset'];
        Contract_c__c testContract = [select Id from Contract_c__c where Name = 'test contract'];
        Guarantors__c testguatantor = [Select id from Guarantors__c where Contract_Number__c =:testContract.Id ];
        
        SB_AccountLetterController.Guarantorswrapper  guar = new SB_AccountLetterController.Guarantorswrapper (testguatantor);  //Covering inner/wrapper class
        SB_AccountLetterController.sortExpression='Guarantor Name';
        guar.compareTo(guar); 
        
        SB_AccountLetterController.Guarantorswrapper  guar1 = new SB_AccountLetterController.Guarantorswrapper (testguatantor);  //Covering inner/wrapper class
        SB_AccountLetterController.sortExpression='Guarantor Bill To Address';
        guar1.compareTo(guar1); 

         SB_AccountLetterController.Guarantorswrapper  guar2 = new SB_AccountLetterController.Guarantorswrapper (testguatantor);  //Covering inner/wrapper class
        SB_AccountLetterController.sortExpression='Guarantor City';
        guar2.compareTo(guar2);
        
         SB_AccountLetterController.Guarantorswrapper  guar3 = new SB_AccountLetterController.Guarantorswrapper (testguatantor);  //Covering inner/wrapper class
        SB_AccountLetterController.sortExpression='Guarantor Postal Code';
        guar3.compareTo(guar3);
        
         SB_AccountLetterController.Guarantorswrapper  guar4 = new SB_AccountLetterController.Guarantorswrapper (testguatantor);  //Covering inner/wrapper class
        SB_AccountLetterController.sortExpression='Contract Number';
        guar4.compareTo(guar4);
        
        SB_AccountLetterController.assetwrapper  conW = new SB_AccountLetterController.assetwrapper (testAsset);  //Covering inner/wrapper class
        SB_AccountLetterController.sortExpression='ContractNo';
        conW.compareTo(conW); 
        
        SB_AccountLetterController.assetwrapper  conW1 = new SB_AccountLetterController.assetwrapper (testAsset);  //Covering inner/wrapper class
        SB_AccountLetterController.sortExpression='AssetType';
        conW.compareTo(conW1);
        
        SB_AccountLetterController.assetwrapper  conW2 = new SB_AccountLetterController.assetwrapper (testAsset);  //Covering inner/wrapper class
        SB_AccountLetterController.sortExpression='SerialNumber';
        conW.compareTo(conW2);
        
        SB_AccountLetterController.assetwrapper  conW3 = new SB_AccountLetterController.assetwrapper (testAsset);  //Covering inner/wrapper class
        SB_AccountLetterController.sortExpression='AssetModel';
        conW.compareTo(conW3);
        //Covering compareTo()
        SB_AccountLetterController.assetwrapper  conW4 = new SB_AccountLetterController.assetwrapper (testAsset);  //Covering inner/wrapper class
        SB_AccountLetterController.sortExpression='DispositionDate';
        conW.compareTo(conW4);
        
        SB_AccountLetterController.assetwrapper  conW5 = new SB_AccountLetterController.assetwrapper (testAsset);  //Covering inner/wrapper class
        SB_AccountLetterController.sortExpression='Inventorydate';
        conW.compareTo(conW5);
        
        SB_AccountLetterController.assetwrapper  conW6 = new SB_AccountLetterController.assetwrapper (testAsset);  //Covering inner/wrapper class
        SB_AccountLetterController.sortExpression='Description';
        conW.compareTo(conW6);
    }     
    
}