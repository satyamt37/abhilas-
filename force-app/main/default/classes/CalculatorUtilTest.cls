@istest
public with sharing class CalculatorUtilTest {

    public static testMethod void testIsValidResValueWithResidual() {
        Product2 product = createProductWithResidual();
        CalculatorUtil util = new CalculatorUtil();
        system.assert(util.isValidResValue(product.id));
        
    }

    public static Product2 createProductWithResidual(){
        Product2 product = new Product2(Name = 'some name',
                          Residual_Twelve__c = 0.40,
                     Residual_Twenty_Four__c = 0.34,
                      Residual_Thirty_Six__c = 0.27,
                     Residual_Forty_Eight__c = 0.21,
                           Residual_Sixty__c = 0.18);           
        insert product;
        return product;
    }
    
    public static testMethod void testIsValidResValueWithoutResidual() {
        Product2 product = createProductWithoutResidual();
        CalculatorUtil util = new CalculatorUtil();
        system.assertEquals(0.0, product.Residual_Twelve__c);
        system.assert(!util.isValidResValue(product.id));   
    }

    public static Product2 createProductWithoutResidual(){
        Product2 product = new Product2(Name = 'some name', Residual_Twelve__c = 0.0, Residual_Twenty_Four__c = 0.0, Residual_Thirty_Six__c = 0.0, Residual_Forty_Eight__c = 0.0 ,Residual_Sixty__c = 0.0);         
        insert product;
        return product;
    }
    
    public static testMethod void testIsValidResValueWhenNotFound() {
        CalculatorUtil util = new CalculatorUtil();
        system.assert(!util.isValidResValue('1234565'));    
    }
    
    public static testMethod void testGetProductsByFamily(){
        CalculatorUtil util = new CalculatorUtil();
        List<Product2> products = util.getProductsByFamily('Articulated Trucks', 'US');
        //system.assert(products.size() >0); //Tool not used but have not been removed yet.  committing out testclass issue. kjhb 10282021
    }
    
    public static testMethod void testGetFinalValueForFinanceLease(){
        CalculatorUtil util = new CalculatorUtil();
        Product2 product = createProductWithResidual();
        List<double> fvFinanceList = util.getFinalValueForFinanceLease(product.id, 50000);
        system.assert(fvFinanceList.size() >0);
        /*system.assertEquals(0.32, fvFinanceList[0]);
        system.assertEquals(0.272, fvFinanceList[1]); 
        system.assertEquals(0.216, fvFinanceList[2]);       
        system.assertEquals(0.168, fvFinanceList[3]); 
        system.assertEquals(0.144, fvFinanceList[4]);*/ 
    }
    
    public static testMethod void testGetFVForTaxLease(){
        CalculatorUtil util = new CalculatorUtil();
        Product2 product = createProductWithResidual();
        List<double> fvFinanceList = util.getFVForTaxLease(product.id);
        system.assert(fvFinanceList.size() >0);
        /*system.assertEquals(0.4, fvFinanceList[0]); 
        system.assertEquals(0.34, fvFinanceList[1]); 
        system.assertEquals(0.27, fvFinanceList[2]);        
        system.assertEquals(0.21, fvFinanceList[3]); 
        system.assertEquals(0.18, fvFinanceList[4]);*/  
    }
    
    public static testMethod void testValidateWhenMissingAValue(){
        CalculatorUtil util = new CalculatorUtil();
        String no_rate = '';
        List<String> results = util.validate( 'productFamily', 'baseModel', 'msrp', 'downPayment', 'loanAmt', no_rate, 'productClassification', '37209');
        system.assertEquals(system.label.Err_Enter_Req_Field, results[0]);
    }

    public static testMethod void testValidateWhenMissingAllValuesThereButNoneOrInvalid(){
        CalculatorUtil util = new CalculatorUtil();
        String no_rate = '';
        List<String> results = util.validate( CalculatorUtil.NONE, CalculatorUtil.NONE, CalculatorUtil.NONE, CalculatorUtil.NONE, CalculatorUtil.NONE, CalculatorUtil.NONE, CalculatorUtil.NONE, Label.Postal_Code);
        /*system.assertEquals(system.label.missingProductType, results[0]);
        system.assertEquals(system.label.missingProductFamily, results[1]);
        system.assertEquals(system.label.missingBaseModel, results[2]);
        system.assertEquals(system.label.missingDownPayment, results[3]);
        system.assertEquals(system.label.missingMSRP, results[4]);
        system.assertEquals(system.label.missingLoanAmount, results[5]);
        system.assertEquals(system.label.missingRate, results[6]);*/
    }
    
    public static testMethod void testGetInsurancePremiumWithMSRP(){
        CalculatorUtil util = new CalculatorUtil();
        calculated__c calculated = createCalculated();
        Double result = util.getInsurancePremium('OH', '12345.00', 'some');
        system.assertEquals(814.77, result);        
    }
    
    
    public static calculated__c createCalculated(){
        calculated__c calculated = new calculated__c(tax_rates__c = 0.5, state__c= 'OH', ProductTypes__c='some');       
        insert calculated;
        return calculated;
    }
    
    public static testMethod void testGetInsurancePremiumWithMissingTaxRate(){
        CalculatorUtil util = new CalculatorUtil();
        Double result = util.getInsurancePremium('OH', '12345.00', 'some');
        system.assertEquals(0.00, result);
        List<ApexPages.Message> messages = ApexPages.getMessages();
        system.assertEquals(1, messages.size());        
    }
    
    public static testMethod void testGetMachinePurposes(){
        CalculatorUtil util = new CalculatorUtil();
        List<SelectOption>  options = util.getMachinePurposes();
        system.assertEquals(4, options.size());
        system.assertEquals(system.Label.Logging, options[3].getLabel());
    }
    
    public static testMethod void testCalculatePaymentWithRateOfZero(){
        CalculatorUtil util = new CalculatorUtil();
        Double result = util.calculatePayment(10000, 0, 48);
        system.assertEquals(208.33, result);    
    }

    public static testMethod void testCalculatePaymentWithNormalRate(){
        CalculatorUtil util = new CalculatorUtil();
        Double result = util.calculatePayment(10000, 10, 48);
        system.assertEquals(253.63, result);    
    }
    
    public static testMethod void testCalculatePaymentForFinanceLease(){
        CalculatorUtil util = new CalculatorUtil();
        Double result = util.calculatePaymentForFinanceLease(10000, 10, 48);
        system.assertEquals(253.63, result);
    }
    
    public static testMethod void testCalculatePaymentForFinanceLeaseWithRateOfZero(){
        CalculatorUtil util = new CalculatorUtil();
        Double result = util.calculatePaymentForFinanceLease(10000, 0, 48);
        system.assertEquals(0.0, result);   
    }
    
    public static testMethod void testCalculatePaymentForNonOwn(){
        CalculatorUtil util = new CalculatorUtil();
        Double result = util.calculatePaymentForNonOwn(10000, 10, 48, 10000);
        system.assertEquals(3285.680007627494, result);
    }
    
    public static testmethod void testGetInsuranceQuoteOptions(){
        CalculatorUtil util = new CalculatorUtil();
        List<SelectOption> booleanList = util.getInsuranceQuoteOptions();
        system.assertEquals(2, booleanList.size());
        system.assertEquals('Yes', booleanList.get(0).getLabel());
        system.assertEquals('No', booleanList.get(1).getValue());
    }
    
    public static testMethod void testValidateInsuranceQuoteWhenValid(){
        CalculatorUtil util = new CalculatorUtil();
        List<String> results = util.validateInsuranceQuote('OH', 'digging', 'msrp', 'baseModel', 'productFamily' );
        //system.assertEquals(0, results.size());
    }

    public static testMethod void testValidateInsuranceQuoteWhenBothMissing(){
        CalculatorUtil util = new CalculatorUtil();
        List<String> results = util.validateInsuranceQuote(' ', ' ', ' ', ' ', ' ');
        //system.assertEquals(1, results.size());
        //system.assertEquals(system.label.Err_Enter_Req_Field, results[0]);
    }
    
    public static testMethod void testValidateInsuranceQuoteWhenStateMissing(){
        CalculatorUtil util = new CalculatorUtil();
        List<String> results = util.validateInsuranceQuote(CalculatorUtil.NONE, 'digging', 'msrp', 'baseModel', 'productFamily');
        //system.assertEquals(1, results.size());
        //system.assertEquals(system.Label.stateMissing, results[0]);
    }

    public static testMethod void testValidateInsuranceQuoteWhenMachinePurposeMissing(){
        CalculatorUtil util = new CalculatorUtil();
        List<String> results = util.validateInsuranceQuote('OH', CalculatorUtil.NONE, 'msrp', 'baseModel', 'productFamily');
        //system.assertEquals(1, results.size());
        //system.assertEquals(system.Label.machinePurposeMissing, results[0]);
    }
}