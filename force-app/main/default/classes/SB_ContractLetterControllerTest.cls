@isTest
private class SB_ContractLetterControllerTest {

    static testMethod void RunTest() {
      SB_TestData.generateContractData();
      Contract_c__c testContract = [select Id from Contract_c__c where Name = 'test contract' limit 1];
      SB_Contract_Letter__c letterListItem = new SB_Contract_Letter__c(Contract__c = testContract.Id);
      insert letterListItem;
      SB_Contract_Letter__c obj = new SB_Contract_Letter__c(Contract__c = testContract.Id);
      obj.Letter_Type__c ='US-Affidavit of lien release';
    
    ApexPages.Standardcontroller sControl = new ApexPages.Standardcontroller(obj);
    PageReference ref = Page.SB_GenerateContractLetter;
    Test.setCurrentPageReference(ref);
    SB_ContractLetterController controller = new SB_ContractLetterController(sControl);
     Asset__c testAsset = [select Id from Asset__c where Name = 'test Asset'];
        SB_ContractLetterController.assetwrapper  conW = new SB_ContractLetterController.assetwrapper (testAsset);  //Covering inner/wrapper class
        SB_ContractLetterController.sortExpression='AssetName';
        conW.compareTo(conW);
        
        SB_ContractLetterController.assetwrapper  conW1 = new SB_ContractLetterController.assetwrapper (testAsset);  //Covering inner/wrapper class
        SB_ContractLetterController.sortExpression='AssetType';
        conW.compareTo(conW1);
        
        SB_ContractLetterController.assetwrapper  conW2 = new SB_ContractLetterController.assetwrapper (testAsset);  //Covering inner/wrapper class
        SB_ContractLetterController.sortExpression='SerialNumber';
        conW.compareTo(conW2);
        
        SB_ContractLetterController.assetwrapper  conW3 = new SB_ContractLetterController.assetwrapper (testAsset);  //Covering inner/wrapper class
        SB_ContractLetterController.sortExpression='AssetModel';
        conW.compareTo(conW3);
        
        SB_ContractLetterController.assetwrapper  conW4 = new SB_ContractLetterController.assetwrapper (testAsset);  //Covering inner/wrapper class
        SB_ContractLetterController.sortExpression='DispositionDate';
        conW.compareTo(conW4);
        
        SB_ContractLetterController.assetwrapper  conW5 = new SB_ContractLetterController.assetwrapper (testAsset);  //Covering inner/wrapper class
        SB_ContractLetterController.sortExpression='Inventorydate';
        conW.compareTo(conW5);
        
        //assetwrapper1
        //Asset__c testAssetInactive = [select Id from Asset__c where Name = 'test Assets'];
        SB_ContractLetterController.assetwrapper1  conWW = new SB_ContractLetterController.assetwrapper1 (testAsset);  //Covering inner/wrapper class
        SB_ContractLetterController.sortExpression='AssetName';
        conWW.compareTo(conWW);
        
        SB_ContractLetterController.assetwrapper1  conW11 = new SB_ContractLetterController.assetwrapper1 (testAsset);  //Covering inner/wrapper class
        SB_ContractLetterController.sortExpression='AssetType';
        conWW.compareTo(conW11);
        
        SB_ContractLetterController.assetwrapper1  conW22 = new SB_ContractLetterController.assetwrapper1 (testAsset);  //Covering inner/wrapper class
        SB_ContractLetterController.sortExpression='SerialNumber';
        conWW.compareTo(conW22);
        
        SB_ContractLetterController.assetwrapper1  conW33 = new SB_ContractLetterController.assetwrapper1 (testAsset);  //Covering inner/wrapper class
        SB_ContractLetterController.sortExpression='AssetModel';
        conWW.compareTo(conW33);
        
        SB_ContractLetterController.assetwrapper1  conW44 = new SB_ContractLetterController.assetwrapper1 (testAsset);  //Covering inner/wrapper class
        SB_ContractLetterController.sortExpression='DispositionDate';
        conWW.compareTo(conW44);
        
        SB_ContractLetterController.assetwrapper1  conW55 = new SB_ContractLetterController.assetwrapper1 (testAsset);  //Covering inner/wrapper class
        SB_ContractLetterController.sortExpression='Inventorydate';
        conWW.compareTo(conW55);
        
        //Insurance
        Insurance_Coverage__c ins = new Insurance_Coverage__c (Contract__c = testContract.Id,Coverage_Type__c = 'test type');
        SB_ContractLetterController.insurancewrapper  inwr = new SB_ContractLetterController.insurancewrapper (ins);  //Covering inner/wrapper class
        SB_ContractLetterController.sortExpression='InsuranceName';
        inwr.compareTo(inwr);
        
        SB_ContractLetterController.insurancewrapper  inwr1 = new SB_ContractLetterController.insurancewrapper (ins);  //Covering inner/wrapper class
        SB_ContractLetterController.sortExpression='CoverageType';
        inwr.compareTo(inwr1);
        
        SB_ContractLetterController.insurancewrapper  inwr2 = new SB_ContractLetterController.insurancewrapper (ins);  //Covering inner/wrapper class
        SB_ContractLetterController.sortExpression='Company';
        inwr.compareTo(inwr2);
        
        SB_ContractLetterController.insurancewrapper  inwr3 = new SB_ContractLetterController.insurancewrapper (ins);  //Covering inner/wrapper class
        SB_ContractLetterController.sortExpression='PolicyNo';
        inwr.compareTo(inwr3);
        
        SB_ContractLetterController.insurancewrapper  inwr4 = new SB_ContractLetterController.insurancewrapper (ins);  //Covering inner/wrapper class
        SB_ContractLetterController.sortExpression='Expiration';
        inwr.compareTo(inwr4);
        
    Test.setMock(WebServiceMock.class, new SB_ContractServiceCallMock());
    Test.startTest();
    
    controller.selectedLetterType = 'Direct Lending - Partial Asset Buyout';
    controller.selectLetter();
    
    
    controller.selectedLetterType = 'US - DL Guarantor Demand';
    PageReference result = controller.generateLetter();
    
    controller.selectedLetterType = 'US - Tax Lease Buyout';
    controller.selectLetter();
    list<SB_ContractLetterController.buyoutwrapper> tempBuyoutWrapper = controller.getBuyoutList();
    ApexPages.currentPage().getParameters().put('srtColumn','BuyoutName');
    controller.sortBuyoutByField();
    ApexPages.currentPage().getParameters().put('srtColumn','BuyoutType');
    controller.sortBuyoutByField();
    ApexPages.currentPage().getParameters().put('srtColumn','TotalManual');
    controller.sortBuyoutByField();
    ApexPages.currentPage().getParameters().put('srtColumn','TotalTaxLease');
    controller.sortBuyoutByField();
    ApexPages.currentPage().getParameters().put('srtColumn','TotalSA');
    controller.sortBuyoutByField();
    ApexPages.currentPage().getParameters().put('srtColumn','TotalSATax');
    controller.sortBuyoutByField();
    ApexPages.currentPage().getParameters().put('srtColumn','CreatedDate');
    controller.sortBuyoutByField();
    ApexPages.currentPage().getParameters().put('srtColumn','CreatedBy');
    controller.sortBuyoutByField();
    PageReference testpage = controller.BeginningBuyout();
    testpage = controller.EndBuyout();
    testpage = controller.NextBuyout();
    testpage = controller.PreviousBuyout();
    boolean testBool = controller.getDisableNextBuyout();
    testbool = controller.getDisablePreviousBuyout();
    testbool = controller.getDisplayDetail();
    testbool = controller.getContainsBuyout();
    integer testint = controller.getPageNumberBuyout();
    testint = controller.getTotalPagesBuyout();
    
    //controller.bList[0].selected = true;
    result = controller.generateLetter();
        
        ApexPages.Message[] pageMessages = ApexPages.getMessages();
            //System.assertNotEquals(0, pageMessages.size());
             Boolean emptySave = false;
            
            for(ApexPages.Message message : pageMessages) {
                if(message.getSeverity() == ApexPages.Severity.ERROR) {
                       emptySave = true;        
                   }
            }
    controller.selectedLetterType = 'CPF - AM Insurance Reminder MII Intro';
    controller.selectLetter();
    list<SB_ContractLetterController.insurancewrapper> tempInsuranceWrapper = controller.getInsuranceList();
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
    
    controller.selectedLetterType = 'CPF - Manual Buyout';
    controller.selectLetter();
    tempBuyoutWrapper = controller.getBuyoutList();
    ApexPages.currentPage().getParameters().put('srtColumn','BuyoutName');
    controller.sortBuyoutByField();
    ApexPages.currentPage().getParameters().put('srtColumn','BuyoutType');
    controller.sortBuyoutByField();
    ApexPages.currentPage().getParameters().put('srtColumn','TotalManual');
    controller.sortBuyoutByField();
    ApexPages.currentPage().getParameters().put('srtColumn','TotalTaxLease');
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
    testpage = controller.EndBuyout();
    testpage = controller.NextBuyout();
    testpage = controller.PreviousBuyout();
    testBool = controller.getDisableNextBuyout();
    testbool = controller.getDisablePreviousBuyout();
    testbool = controller.getDisplayDetail();
    testint = controller.getPageNumberBuyout();
    testint = controller.getTotalPagesBuyout();
    
    //controller.bList[0].selected = true;
        
    controller.selectedLetterType = 'SA Tax Lease - Asset Not Sold';
    list<SB_ContractLetterController.assetwrapper> tempAssetWrapper = controller.getAssetList();
    ApexPages.currentPage().getParameters().put('srtColumn','AssetName');
    controller.sortAssetByField();
    ApexPages.currentPage().getParameters().put('srtColumn','AssetType');
    controller.sortAssetByField();
    ApexPages.currentPage().getParameters().put('srtColumn','SerialNumber');
    controller.sortAssetByField();
    ApexPages.currentPage().getParameters().put('srtColumn','AssetModel');
    controller.sortAssetByField();
    ApexPages.currentPage().getParameters().put('srtColumn','Disposition date');
    controller.sortAssetByField();
    ApexPages.currentPage().getParameters().put('srtColumn','Inventory date');
    controller.sortAssetByField();
    testpage = controller.BeginningAsset();
    testpage = controller.EndAsset();
    testpage = controller.NextAsset();
    testpage = controller.PreviousAsset();
    testBool = controller.getDisableNextAsset();
    testbool = controller.getDisablePreviousAsset();
    testbool = controller.getDisplayDetail();
    testbool = controller.getContainsAsset();
    testint = controller.getPageNumberAsset();
    testint = controller.getTotalPagesAsset();
    
    //controller.aList[0].selected = true;
    controller.selectedLetterType = 'SA Tax Lease - Asset Sold';
    list<SB_ContractLetterController.assetwrapper1> tempInactiveAssetWrapper = controller.getInactiveAssetList();
    ApexPages.currentPage().getParameters().put('srtColumn','AssetName');
    controller.sortAssetByField();
    ApexPages.currentPage().getParameters().put('srtColumn','AssetType');
    controller.sortAssetByField();
    ApexPages.currentPage().getParameters().put('srtColumn','SerialNumber');
    controller.sortAssetByField();
    ApexPages.currentPage().getParameters().put('srtColumn','AssetModel');
    controller.sortAssetByField();
    ApexPages.currentPage().getParameters().put('srtColumn','Disposition date');
    controller.sortAssetByField();
    ApexPages.currentPage().getParameters().put('srtColumn','Inventory date');
    controller.sortAssetByField();
    testpage = controller.BeginningAsset();
    testpage = controller.EndAsset();
    testpage = controller.NextAsset();
    testpage = controller.PreviousAsset();
    testBool = controller.getDisableNextAsset();
    testbool = controller.getDisablePreviousAsset();
    testbool = controller.getDisplayDetail();
    testbool = controller.getContainsAsset();
    testint = controller.getPageNumberAsset();
    testint = controller.getTotalPagesAsset();
    
    //controller.inactiveList[0].selected = TRUE;
    
    result = controller.generateLetter();
    
    controller.selectedLetterType = 'DL Guarantor Demand1';
    boolean validationBool = controller.DLValidate();
    result = controller.generateLetter();
    
    controller.selectedLetterType = 'Canada - Tax Lease Buyout';
    controller.selectLetter();
    result = controller.generateLetter();
    
    controller.selectedLetterType = 'US - Manual Buyout - Asset Sold';
    controller.selectLetter();
    result = controller.generateLetter();
    
    controller.selectedLetterType = 'US - Manual Buyout - Asset Not Sold';
    controller.selectLetter();
    result = controller.generateLetter();
        
    controller.selectedLetterType = 'Canada - Manual Buyout';
    controller.selectLetter();
    result = controller.generateLetter();
    
    controller.selectedLetterType = 'CPF - Partial Buyout Letter';
    controller.selectLetter();
    result = controller.generateLetter();
        
    controller.selectedLetterType = 'SA Tax Lease - Asset Sold';
    controller.selectLetter();
    result = controller.generateLetter();
    
    controller.selectedLetterType = 'DL Guarantor Demand1';
    result = controller.generateLetter();
    
    controller.selectedLetterType = 'DL Guarantor Demand2';
    result = controller.generateLetter();
    
    controller.selectedLetterType = 'OL Guarantor Demand1';
    result = controller.generateLetter();
    
    controller.selectedLetterType = 'Motor Coaches - Tax Lease Buyouts';
    controller.selectLetter();
    result = controller.generateLetter();
    
    controller.selectedLetterType = 'Direct Lending - Manual Buyout';
    controller.selectLetter();
    result = controller.generateLetter();
        
    controller.selectedLetterType = 'SA Tax Lease - Asset Not Sold';
    controller.selectLetter();
    result = controller.generateLetter();  
    
    controller.selectedLetterType = 'US - Manual Buyout';
    
    controller.selectLetter();
    result = controller.generateLetter(); 
    controller.selectedLetterType = 'CPF - AM Insurance Reminder MII Renewal Invoice';
    controller.selectLetter();
    result = controller.generateLetter();     
    
    controller.selectedLetterType = 'OL Guarantor Demand2';
    result = controller.generateLetter();
    System.assert(ApexPages.hasMessages(ApexPages.SEVERITY.ERROR));
    List<SelectOption> letterTypes = controller.getLetterType();
    Boolean containsData = controller.getContainsLetterList();
    List<SB_ContractLetterController.ContractLetterVO> letterList = controller.getLetterList();
    Boolean displayDetail = controller.getDisplayDetail();  
    String att = 'VGhpcyBpcyBhIHRlc3QgcGRm';
    controller.saveAttachment(att);
    PageReference acctPage = controller.GoToContract();
    SB_ContractLetterController.ContractLetterVO vo = new SB_ContractLetterController.ContractLetterVO();
        vo.attId = 'test';
     
    Test.stopTest();
    }
    
   
    
   
}