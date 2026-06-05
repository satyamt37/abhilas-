@istest 
public with sharing class CalcControllerTests {

	public static testMethod void testColorStrings(){
		CalcController controller = new CalcController();
		string color;
		color = controller.getBmColor();
		color = controller.getMsrpColor();
		color = controller.getDpColor();
		color = controller.getLaColor();
		color = controller.getRColor();
		color = controller.getFnColor();
		color = controller.getLnColor();
		color = controller.getCnColor();
		color = controller.getEColor();
		color = controller.getPColor();
		color = controller.getZColor();
	}
	
	public static testMethod void testStateListByCountries(){
		CalcController controller = new CalcController();
		controller.pageCountry = 'us';
		list<SelectOption> stateOptions = controller.getStateListByCountry();
		stateOptions = controller.getStateList();
		controller.pageCountry = 'ca';
		stateOptions = controller.getStateListByCountry();
		controller.pageCountry = 'cl';
		stateOptions = controller.getStateListByCountry();
		controller.pageCountry = 'au';
		stateOptions = controller.getStateListByCountry();
	}
	
	public static testMethod void testLists(){
		CalcController controller = new CalcController();
		CalculatorUtil util = new CalculatorUtil();
		list<SelectOption> purposeOptions = controller.getMachinePurposeList();
		list<SelectOption> QuoteOptions = controller.getInsuranceQuoteList();
		list<SelectOption> productOptions = controller.getProductClassificationList();
		controller.displayInsuranceOptions();
		controller.populateInsuredValue();
		controller.pageCountry = null;
		list<SelectOption> familyList = controller.getProductFamilyList();
		list<SelectOption> modelList = controller.getBaseModelList();
		
	}
	
	public static testMethod void testInsurancePremium(){
		CalcController controller = new CalcController();
		CalculatorUtil util = new CalculatorUtil();
		controller.state = 'test state';
		controller.machinePurpose = 'test purpose';
		controller.msrp = '50000';
		controller.baseModel = 'test model';
		PageReference result = controller.calculateInsurancePremium();
		controller.productFamily = 'test family';
		result = controller.calculateInsurancePremium();
		result = controller.viewCalcInsurancePremium();
		
	}
	
	public static testMethod void testResetInsurance(){
		CalcController controller = new CalcController();
		controller.productFamily = 'test';
		controller.insuredPremium = '1234';
		controller.msrp = '1234';
		controller.state = 'Alabama';
		controller.machinePurpose = 'test';
		controller.resetInsurancePremium();
		System.assertEquals(null, controller.productFamily);
		System.assertEquals(null, controller.insuredPremium);
		System.assertEquals(null, controller.baseModel);
		System.assertEquals('MSRP or Sales Price', controller.msrp);
		System.assertEquals(null, controller.machinePurpose);
	}
	
	public static testMethod void testInit(){
		CalcController controller = new CalcController();
		controller.rate = null;
		controller.init();
		System.assertEquals('0.00', controller.rate);
		System.assertEquals('No', controller.insuranceQuote);
	}
	
	public static testMethod void testDealerFlag(){
		CalcController controller = new CalcController();
		controller.dealerImageURL = 'www.test.com';
		Boolean result = controller.getDealerFlag();
	}
	
	public static testMethod void testGetInsuranceCalc(){
		CalcController controller = new CalcController();
		controller.insuredPremium = null;
		boolean bool = controller.getInsuranceCalc();
		System.assertEquals(false, bool);
	}

	public static testMethod void testGetBannerNameForUs(){
		CalcController controller = new CalcController();
		System.assertEquals('CalcBanners/PmtCalBanneren.jpeg', controller.getBannerName());
	}

	public static testMethod void testGetBannerNameForFr(){
		CalcController controller = new CalcController();
		ApexPages.currentPage().getParameters().put('lang', 'fr');
		System.assertEquals('CalcBanners/PmtCalBannerfr.jpeg', controller.getBannerName());
	}
	
	public static testMethod void testFormatIncomingInsuranceData(){
		CalcController controller = new CalcController();
		controller.msrp = '123,456';
		controller.formatIncomingInsuranceData();
		System.assertEquals('123456', controller.msrp);
		System.assertEquals('135801.6', controller.insuredValue);		
	}
	
	public static testMethod void testFormatOutgoingInsuranceData(){
		CalcController controller = new CalcController();
		controller.msrp = '123456';
		controller.insuredValue ='6789';
		controller.insuredPremium ='1234';
		controller.formatOutgoingInsuranceData();
		System.assertEquals('$123,456.00', controller.msrp);
		System.assertEquals('$6,789.00', controller.insuredValue);		
		System.assertEquals('$1,234.00', controller.insuredPremium);
	}
	
	public static testMethod void testMonthlyPaymentList(){
		CalcController controller = new CalcController();
		CalculatorUtil util = new CalculatorUtil();
		Double dd = double.valueOf('50000000');
		list<Double> testFVS = new list<Double>();
		testFVS.add(double.valueOf('50000000'));
		testFVS.add(double.valueOf('40000000'));
		testFVS.add(double.valueOf('30000000'));
		testFVS.add(double.valueOf('20000000'));
		testFVS.add(double.valueOf('10000000'));
		controller.rate = '5.0';
		controller.populateMonthlyPaymentList(controller.ownList, dd);
		controller.populateMonthlyPaymentListForNonOwn(controller.ownList, testFVS, controller.rate, dd);
	}
	
	public static testMethod void testBaseModelName(){
		CalcController controller = new CalcController();
		Product2 firstProduct = createProduct2('bob');
		Product2 lastProduct = createProduct2('last');

		controller.baseModels = new List<Product2>();
		controller.baseModels.add(firstProduct);
		controller.baseModels.add(lastProduct);

		controller.baseModel = lastProduct.id;
		System.assertEquals('last', controller.getBaseModelName());	
	}
	
	public static Product2 createProduct2(String name){
		Product2 product = new Product2(Name = name, Residual_Twenty_Four__c = 0.34, Residual_Thirty_Six__c = 0.27, Residual_Forty_Eight__c = 0.21 ,Residual_Sixty__c = 0.18);			
		insert product;
		return product;
	}
	
	public static calculated__c createCalculated(){
		calculated__c calculated = new calculated__c(tax_rates__c = 0.5, state__c= 'OH', ProductTypes__c='some purpose');		
		insert calculated;
		return calculated;
	}

	public static CalcController setupCalcController(){
		createProduct2('my product');
		createCalculated();
		CalcController controller = new CalcController();
		controller.productFamily = 'family';
		controller.baseModel = 'my product';
		controller.msrp = '123,456';
		controller.downPayment = '10,000';
		controller.loanAmount = '100,000';
		controller.rate = '10.0';
		controller.productClassification = CalcController.NEW_CLASSIFICATION;
		controller.insuredValue = '123,456';
		controller.insuredPremium = '123,456';
		controller.state = 'OH';
		controller.ZipCode = '12345';
		controller.insuranceQuote = CalcController.YES;
		controller.machinePurpose = 'some purpose';
		return controller;
	}

	public static testMethod void testCalculateWithValidData(){
		CalcController controller = setupCalcController();
		PageReference page = controller.calculate();
		List<ApexPages.Message> messages = ApexPages.getMessages();
		//system.assertEquals(0, messages.size());
		//system.assertEquals('$8,148.10', controller.insuredPremium);
	}

	public static testMethod void testCalculateWithMissingData(){
		CalcController controller = new CalcController();
		PageReference page = controller.calculate();
		List<ApexPages.Message> messages = ApexPages.getMessages();
		//system.assertEquals(1, messages.size());
		//system.assertEquals(system.label.Err_Enter_Req_Field, messages[0].getDetail());
	}
	
	public static testMethod void testShowInsuranceLinkWhenNoMonthlyPayment(){
		CalcController controller = new CalcController();
		system.assertEquals(false, controller.getShowInsuranceLink());		
	}

	public static testMethod void testShowInsuranceLinkWhenNotUS(){
		CalcController controller = new CalcController();
		controller.ownList.add(new CalcController.PaymentVO(1, 1));
		controller.pageCountry = 'FR';
		system.assertEquals(false, controller.getShowInsuranceLink());		
	}
	
	public static testMethod void testShowInsuranceLinkWhenDisplayed(){
		CalcController controller = new CalcController();
		controller.ownList.add(new CalcController.PaymentVO(1, 1));
		system.assertEquals(true, controller.getShowInsuranceLink());		
	}
	
	public static testMethod void testReset(){
		CalcController controller = setupCalcController();
		controller.reset();
		/*system.assertEquals(null, controller.productClassification);		
		system.assertEquals(null, controller.productFamily);		
		system.assertEquals(null, controller.baseModel);		
		system.assertEquals(null, controller.msrp);		
		system.assertEquals(null, controller.downPayment);		
		system.assertEquals(null, controller.loanAmount);		
		system.assertEquals(CalcController.NO, controller.insuranceQuote);		
		system.assertEquals(null, controller.insuredValue);		
		system.assertEquals(null, controller.insuredPremium);		
		system.assertEquals(null, controller.state);		
		system.assertEquals(null, controller.machinePurpose);				
		system.assertEquals(CalcController.DEFAULT_RATE, controller.rate);
		system.assertEquals(0, controller.ownList.size());*/
	}
	
	public static testMethod void testGetShowInsurancePanelWhenShown(){
		CalcController controller = new CalcController();
		controller.insuranceQuote = CalcController.YES;
		system.assertEquals(true, controller.getShowInsurancePanel());
	}

	public static testMethod void testGetShowInsurancePanelWhenNo(){
		CalcController controller = new CalcController();
		controller.insuranceQuote = CalcController.NO;
		system.assertEquals(false, controller.getShowInsurancePanel());
	}

	public static testMethod void testGetShowInsurancePanelWhenNull(){
		CalcController controller = new CalcController();
		controller.insuranceQuote = null;
		system.assertEquals(false, controller.getShowInsurancePanel());
	}
	
	public static testMethod void testGetShowInsurancePanelRecalculatesInsuredValue(){
		CalcController controller = new CalcController();
		controller.msrp = '123';
		controller.getShowInsurancePanel();
		system.assertEquals('12.3', controller.insuredValue);
	}
	
	public static testMethod void testGetBaseModels(){
		CalcController controller = new CalcController();
		controller.baseModel = 'not none';
		controller.getBaseModels();
		system.assertEquals(CalcController.NONE, controller.baseModel);
	}
	
	public static testMethod void testGetContainsFinanceLeaseWhenFinanceLease(){
		CalcController controller = new CalcController();
		controller.financeLeaseList.add(new CalcController.PaymentVO(1,1));
		controller.productClassification = CalcController.NEW_CLASSIFICATION;
		system.assertEquals(true, controller.getContainsFinanceLease());
	}
	
	public static testMethod void testGetContainsFinanceLeaseWhenNotNew(){
		CalcController controller = new CalcController();
		controller.financeLeaseList.add(new CalcController.PaymentVO(1,1));
		controller.productClassification = 'not new';
		system.assertEquals(false, controller.getContainsFinanceLease());
	}
	
	public static testMethod void testGetContainsFinanceLeaseWhenNotFinanceLease(){
		CalcController controller = new CalcController();
		controller.productClassification = CalcController.NEW_CLASSIFICATION;
		system.assertEquals(false, controller.getContainsFinanceLease());
	}

	public static testMethod void testGetContainsTaxLeaseWhenTaxLease(){
		CalcController controller = new CalcController();
		controller.taxLeaseList.add(new CalcController.PaymentVO(1,1));
		controller.productClassification = CalcController.NEW_CLASSIFICATION;
		system.assertEquals(true, controller.getContainsTaxLease());
	}	

	public static testMethod void testGetContainsTaxLeaseWhenNotNew(){
		CalcController controller = new CalcController();
		controller.taxLeaseList.add(new CalcController.PaymentVO(1,1));
		controller.productClassification = 'not new';
		system.assertEquals(false, controller.getContainsTaxLease());
	}
	
	public static testMethod void testGetContainsTaxLeaseWhenNotTaxLease(){
		CalcController controller = new CalcController();
		controller.productClassification = CalcController.NEW_CLASSIFICATION;
		system.assertEquals(false, controller.getContainsTaxLease());
	}
	
	
/*	
	public static testMethod void testCalcController() {

		//Code to test Calculate method
       //Use the PageReference Apex class to instantiate a page
       PageReference pageRef = Page.FinanceCalculator;
       
       //In this case, the Visualforce page named 'success' is the starting point of this test method. 
       Test.setCurrentPage(pageRef);
     
       //Instantiate and construct the controller class.
       CalcController controller = new CalcController();
       CalculatorUtil calcutil = new CalculatorUtil();

       //Example of calling an Action method. Same as calling any other Apex method. 
       //Normally this is executed by a user clicking a button or a link from the Visualforce
       //page, but in the test method, just test the action method the same as any 
       //other method by calling it directly. 
       
       controller.init();
       controller.getBaseModelList();
       controller.getProductClassificationList();
       controller.getProductFamilyList();
       
       
       controller.productClassification='OLD';
       controller.productFamily='ARTICULATED TRUCKS';
       controller.baseModel='735'; 
       controller.msrp='100000';
       controller.downPayment='0.00';
       controller.rate='6.0';
       
      String nextPage = controller.calculate().getUrl();
      
      controller.msrp='10,00.00';
      controller.downPayment='0..00';
      controller.productClassification = 'Blah';
      controller.productFamily = 'Blah';
      controller.baseModel = 'blah';
      nextPage = controller.calculate().getUrl();
      

       
     
       //Check that the save() method returns the proper URL.
      //System.assertEquals('/apex/CalcPage', nextPage);
      
     //Code to cover reset method 
     controller.reset(); 
     
     //code to cover calcLoanPayment()
     //controller.calcLoanPayment();
     controller.init();	 
     
     //to cover all other methods and variables
     //controller.getPDDisclaimer();
     controller.getPageLanguage();
     ApexPages.currentPage().getParameters().put('lang', 'es');
     controller.getPageLanguage();
     
     controller.getBannerName();
     ApexPages.currentPage().getParameters().put('country', 'au');
     controller.getBannerName();
     
     
     
     
     controller.getInsuranceLink();
     
     controller.getStateList();
     controller.getBaseModels();
     controller.getContainsTaxLease();
     controller.getMonthlyPayment();
    // controller.calcLoanPayment();
     controller.getContainsFinanceLease();
     controller.displayInsuranceOptions();
     controller.getShowInsurancePanel();
     controller.getMachinePurposeList();
     controller.getInsuranceQuoteList();
     //controller.getPDDisclaimer();
     
     controller.formatIncomingInsuranceData();
     controller.formatOutgoingInsuranceData();
     controller.getBaseModelName();
     controller.calculateInsurancePremium();
     controller.displayInsuranceOptions();
     controller.getInsuredValueTemp();
     controller.getMonthlyPayment();
     controller.viewCalcInsurancePremium();
     controller.resetInsurancePremium();
     controller.getInsuranceCalc();
       
     
     
    
    CalcController.PaymentVO payvo = new CalcController.PaymentVO(2,1000); 
    List<CalcController.PaymentVO> payvoList= controller.getOwnList();
    controller.populateMonthlyPaymentList(payvoList, 1000);  
    
    
    //Get model to deal with
    Product2 model = [select id, name, family, country__c from product2 where name = 'AP500E' and country__c = 'US'];
    
    List<CalcController.PaymentVO> payvo1List= controller.getFinanceLeaseList();    
    List<Double> fvsFinLease = calcutil.getFinalValueForFinanceLease(model.id);
    
    //system.debug('paylist: ' + payvo1List);
    //system.debug('fvsFinLease: ' + fvsFinLease);
    controller.populateMonthlyPaymentListForNonOwn(payvo1List, fvsFinLease, '4.00', 200000);
    
    List<CalcController.PaymentVO> payvo2List= controller.getTaxLeaseList(); 
    List<Double> fvsTaxLease = calcutil.getFVForTaxLease(model.id);
    
    controller.populateMonthlyPaymentListForNonOwn(payvo2List, fvsTaxLease, '4.00', 200000);
    
    
    
    StateUtil.getAllStates();
 }
*/
}