public with sharing class CalculatorUtil {

    public static final String NONE ='None';
    
    public static final String YES ='Yes';
    
    public Boolean isValidResValue(String productId){
        Product2[] product = [Select Id,Residual_Twelve__c, Residual_Twenty_Four__c,Residual_Thirty_Six__c,Residual_Forty_Eight__c,Residual_Sixty__c From Product2 where id=:productId];
        
        return (product.size() > 0 && 
	         (isNotEmpty(product[0].Residual_Twelve__c)
	           || isNotEmpty(product[0].Residual_Twenty_Four__c)
	           || isNotEmpty(product[0].Residual_Thirty_Six__c)
	           || isNotEmpty(product[0].Residual_Forty_Eight__c)
	           || isNotEmpty(product[0].Residual_Sixty__c)
	         )
	        );
    }
	
	private Boolean isNotEmpty(Decimal value){
		return value != null && value != 0.0;
	}
	
    public List<Product2> getProductsByFamily(String family, string country){
        String familyStr = family;
        List<Product2> results = new List<Product2>();
        if(familyStr != null && familyStr != 'None'){
            system.debug('Family is: ' + familyStr);
            results = [select id,name from Product2 where family =:familyStr and country__c = :country 
            	AND isActive=true AND NAME NOT IN('CRANE','TRUCK (CONCRETE PUMPER)')  order by name];  
        }
        return results;
    }
    
    public List<Double> getFinalValueForFinanceLease(String baseModel, double msrp){
        List<Double> fvs = new List<Double>();
        system.debug('MSRP = ' + msrp);
        Double res12 = 0.0;
        Double res24 = 0.0;
        Double res36 = 0.0;
        Double res48 = 0.0;
        Double res60 = 0.0;
        
     // This section deals with the Non-US sections calculations  	
     Product2[] products = [Select Id,family,Residual_Twelve__c,Residual_Twenty_Four__c,Residual_Thirty_Six__c,Residual_Forty_Eight__c,Residual_Sixty__c From Product2 where id=:baseModel];
      
	if(products.size()>0){
		Product2 product = products[0];
		system.debug('Product retrieved in getFVForFinanceLease() is: '+ product);
		
		res24 = msrp * 0.55;
		res36 = msrp * 0.45;
		res48 = msrp * 0.35;
		res60 = msrp * 0.25;
		
		system.debug('Residual 24 = ' + res24);
		system.debug('Residual 36 = ' + res36);
		system.debug('Residual 48 = ' + res48);
		system.debug('Residual 60 = ' + res60);
	}                
		fvs.add(res60);
		fvs.add(res48);
		fvs.add(res36);
		fvs.add(res24);
		fvs.add(res12);
     return fvs;
	}   
    
    public List<Double> getFVForTaxLease(String baseModel){
        List<Double> fvs = new List<Double>();
        Double res12 = 0.0;
        Double res24 = 0.0;
        Double res36 = 0.0;
        Double res48 = 0.0;
        Double res60 = 0.0;
		Product2[] products =[Select Id,Residual_Twelve__c,Residual_Twenty_Four__c,Residual_Thirty_Six__c,Residual_Forty_Eight__c,Residual_Sixty__c From Product2 where id=:baseModel];
		 
	    if(products.size()>0){
	      	Product2 product = products[0];
			system.debug('Product retrieved in getFVForTaxLease() is: '+ product);
		    res12 = product.Residual_Twelve__c;
		    system.debug('Residual Value for 12 months is: '+res12);
		    res24 =product.Residual_Twenty_Four__c;
		    res36 =product.Residual_Thirty_Six__c;
		    system.debug(res36);
		    res48 = product.Residual_Forty_Eight__c;
		    res60 = product.Residual_Sixty__c;
		    
		}
		fvs.add(0.8*(res60));
		fvs.add(0.8*(res48));
		fvs.add(0.8*(res36));
		fvs.add(0.8*(res24));
		fvs.add(0.8*(res12));       
        return fvs;
    }   
    
    public Double getInsurancePremium(String state,String msrp,String machinePurpose){
        Double result = 0.0;
        Double salesPrice = 0.0;
        Double taxRate = 0.0;
        if(this.isNumeric(msrp)){
            salesPrice = Double.valueOf(msrp);  
        }
        
        //Here make a query to get the tax rate based on state and Machine Purpose
        
        List<calculated__c> liCal=[Select tax_rates__c, Id From calculated__c where state__c=:state and ProductTypes__c=:machinePurpose];
        if(liCal != null && liCal.size() > 0){
            taxRate = liCal[0].tax_rates__c;
        } else{
            ApexPages.Message myMsg = new ApexPages.Message(ApexPages.Severity.ERROR,'Error getting tax rate from database. Please contact admin');                     
            ApexPages.addMessage(myMsg);            
        }
          
        result = (salesPrice *1.1* taxRate*12)/100;
        
        result = (result*100)/100.00;
        
        return result;
    }   
    
    public List<SelectOption> getMachinePurposes(){
        List<SelectOption> options = new List<SelectOption>();
        options.add(new SelectOption('None', 'Machine Purpose'));
        options.add(new SelectOption('CCE', system.Label.CCE));
        options.add(new SelectOption('Non-CCE', system.Label.GeneralConstruction));
        options.add(new SelectOption('Logging', system.Label.Logging));
        return options;
    }   
    
    
    public List<String> validate(String productFamily, String baseModel,String msrp,String downPayment,String loanAmt,String rate, String productClassification, String ZipCode){
        List<String> result = new List<String>();
        
        if(isEmpty(productClassification)||
           isEmpty(productFamily) || 
           isEmpty(baseModel) || 
           isEmpty(msrp) || 
           isEmpty(loanAmt) || 
           isEmpty(rate) ||
           isEmpty(ZipCode)) 
           {
             result.add(system.label.Err_Enter_Req_Field);
             return result;
        }
        
        if(NONE.equalsIgnoreCase(productClassification)){
            result.add(system.label.missingProductType); 
        }
        if(NONE.equalsIgnoreCase(productFamily)){
            result.add(system.label.missingProductFamily); 
        }
        
        if(NONE.equalsIgnoreCase(baseModel)){
            result.add(system.label.missingBaseModel); 
        }       
        
        if(!isPositiveNumeric(downPayment)){
            result.add(system.label.missingDownPayment);  
        }
        
        if(!isPositiveNumeric(msrp)){
            result.add(system.label.missingMSRP);   
        }
        
        if(!isPositiveNumeric(loanAmt)){
            result.add(system.label.missingLoanAmount);   
        }
        
        if(!isGreaterThanZeroNumeric(msrp)){
            result.add(system.label.missingMSRP);  
        }
        
        if(!isPositiveNumeric(rate)){
            result.add(system.label.missingRate);  
        }
        if(ZipCode == Label.Postal_Code){
        	result.add(system.label.missingZipCode);
        }
        
        return result;
    }
    
    public List<String> validateContactMe(String FirstName, String LastName,String CompanyName,String phone){
        List<String> result = new List<String>();
        
        if(isEmpty(FirstName)||
           isEmpty(LastName) || 
           isEmpty(CompanyName) || 
           isEmpty(phone))
           {
             result.add(system.label.Err_Enter_Req_Field);
             return result;
        }
        
        return result;
    }
    
    
    public Boolean isNumeric(String value){
        if(isEmpty(value)){
            return false;
        }
        String result = value;
        String regex = '[0-9]*\\.?[0-9]+';
        Boolean isNumeric = Pattern.matches(regex, value.trim());

        return isNumeric;   
    }
    
    public Boolean isPositiveNumeric(String value){
        return isNumeric(value) && Decimal.valueOf(value.trim()) >= 0.0;
    }
    
    public Boolean isGreaterThanZeroNumeric(String value){
        return isNumeric(value) && Decimal.valueOf(value.trim()) > 0.0;
    }
    
    
    public Boolean isEmpty(String value){
        return value == null || value.trim().length() == 0;
    }
    
    public Double calculatePayment(Double loanAmount, Double rate, Integer months){
        if(rate==0.0){        
          rate=0.00001;
        }
        return calculatePaymentForFinanceLease(loanAmount, rate, months);
    }
    
    public Double calculatePaymentForFinanceLease(Double loanAmount, Double rate, Integer months){
        Double result = 0.0;
        Double divided = (Math.pow((1+(rate/1200)), months) - 1);
        system.debug ('caculated second term value = ' + months);
        system.debug ('caculated second div value = ' + divided);
        system.debug ('second input loan amount = ' + loanAmount);
        system.debug ('second rate = ' + rate);
        if(divided != 0.0){
            result = (loanAmount*(rate/1200)*Math.pow((1+(rate/1200)), months))/divided;
            system.debug ('caculated second result = ' + result);
            result = Math.round(result*100);
            result = result/100.00;
        }
        return result;
    }   
    
    public Double calculatePaymentForNonOwn(Double fv,Double rate,Integer months,Double msrp){
        Double result = 0.0;
        Double divided = Math.pow((1+(rate/1200)), months);
        system.debug ('rate is = ' + rate);
        system.debug ('term is ' + months);
        system.debug ('div number = ' + divided);
        system.debug ('future value = ' + fv);
        system.debug ('msrp is = ' + msrp);
        if(divided != 0.0){
            Double pv = fv/divided;
            system.debug ('present value = ' + pv);
            result = msrp - pv;
            system.debug ('result is = ' + result);
            result = result * 100;
            system.debug ('result is = ' + result);
            result = result/100.00;
            system.debug ('result is = ' + result);
        }
        return result;
    }   
    
    
    public List<SelectOption> getInsuranceQuoteOptions() {
        List<SelectOption> result = new List<SelectOption>();
        result.add(new SelectOption('Yes', system.Label.Yes));
        result.add(new SelectOption('No', system.Label.No));
        return result;
    }
    
    public List<String> validateInsuranceQuote(String state, String machinePurpose, String msrp, String baseModel, String productFamily){
        List<String> result = new List<String>();
        if(this.isEmpty(state) || this.isEmpty(machinePurpose) || this.isEmpty(msrp) || this.isEmpty(baseModel) || this.isEmpty(productFamily)){
            result.add(system.label.Err_Enter_Req_Field);
        }
        
        if(NONE.equalsIgnoreCase(productFamily)){
            result.add(system.label.missingProductFamily); 
        }
        
        if(NONE.equalsIgnoreCase(baseModel)){
            result.add(system.label.missingBaseModel); 
        }
        
        if(!isPositiveNumeric(msrp)){
            result.add(system.label.missingMSRP);   
        }
        
        if(NONE.equalsIgnoreCase(state)){
            result.add(system.Label.stateMissing);
        } 
        
        if(NONE.equalsIgnoreCase(machinePurpose)){
            result.add(system.Label.machinePurposeMissing);
        }
        
        return result;
    }
       

}