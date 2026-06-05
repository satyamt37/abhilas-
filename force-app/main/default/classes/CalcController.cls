global class CalcController
{
    private Credit_Application__c record = null;
    public string getPageLanguage{get;set;}
    public String productClassification {get;set;}
    public String productFamily {get;set;}
    public String baseModel {get;set;}
	public String firstName {get; set;}
	public String lastName {get; set;}
	public String companyName {get; set;}
    public String email {get; set;}
    public String phone {get; set;}
    public String ZipCode {get; set;}
    public String msrp {get;set;}    
    public String downPayment {get;set;}
    public String loanAmount {get;set;}
    public String insuranceQuote {get;set;}
    public String insuredValue {get;set;}
    public String insuredPremium {get;set;}
    public String rate {get;set;}
    public String state {get;set;}
    public String machinePurpose {get;set;}
    public String dealerWebsite {get; set;}
    public String dealerImageURL {get; set;}
    public String guid {get; set;}
    private CalculatorUtil util = new CalculatorUtil();
    public List<PaymentVO> ownList {get;set;}
    public List<PaymentVO> financeLeaseList {get;set;}
    public List<PaymentVO> taxLeaseList {get;set;}
    public List<Product2> baseModels = new List<Product2>();
    public String pageCountry {get; set;}
    public static final String NEW_CLASSIFICATION = 'NEW';
    public static final String YES = 'Yes';
    public static final String NO = 'No';
    public static final String DEFAULT_RATE = '0.00';
    public static final String NONE = 'None';
    public static final String elqFormName = 'CatFinancial_1113_MultipleRegions_en_Nurture_Payme';
    public static final String elqSiteId = '2936';
    public static final String seePayment = 'seePayment';
    public static final String contactMe = 'contactMe';
    
    public string getColor(Boolean match) {
 		if (match )
	    	return 'color:#808080';
 		return 'color:#000';
    }

    public string getBmColor() {
    	return getColor((baseModel=='None'));
    }    
    
    public string getMsrpColor() {
    	return getColor((msrp == Label.MSRP_or_Sales_Price));
    }
    
    public string getDpColor() {           		
    	return getColor((downPayment==Label.Down_Payment));
    }
    
    public string getLaColor() {
    	return getColor((loanAmount==Label.Loan_Amount));
    }
    
    public string getRColor() {
    	return getColor((rate==Label.Rate));
    }    

    public string getFnColor() {    	
    	return getColor((firstName==Label.First_Name));
    }
    public string getLnColor() {    	
    	return getColor((lastName==Label.First_Name));
    }
    public string getCnColor() {    	
    	return getColor((companyName==Label.Company_Name));
    } 
       
    public string getEColor() {
    	return getColor((email==Label.Email));
    }    
    public string getPColor() {    	
    	return getColor((phone==Label.Phone));
    }    
    public string getZColor() {
    	return getColor((ZipCode==Label.Postal_Code));
    }        
    private void setDefaultValues() {
        productClassification = NONE; //system.Label.Product_Type;
        productFamily = NONE; //system.Label.Product_Family;
        baseModel = NONE; //system.Label.Base_Model;
     	msrp = Label.MSRP_or_Sales_Price;
     	downpayment = Label.Down_Payment;
     	loanAmount = Label.Loan_Amount;
     	rate = Label.Rate;
     	firstName = Label.First_Name;
     	lastName = Label.Last_Name;
     	companyName = Label.Company_Name;
     	email = Label.Email;
     	phone = Label.Phone;
     	ZipCode = Label.Postal_Code;
    }
    
    public CalcController(){
    	ownList = new List<PaymentVO>();
      	financeLeaseList = new List<PaymentVO>();
     	taxLeaseList = new List<PaymentVO>();
     	pageCountry = ApexPages.currentPage().getParameters().get('country');
     	// set default value (label) 
     	this.setDefaultValues();
    }
        
    public string getPageLanguage() {
        system.debug('Checking language');
        string lang = ApexPages.currentPage().getParameters().get('lang'); 
        system.debug('lang is: ' + lang);
        if ( lang != null)
                return lang;
        else
                return 'en';
    }
    
   
    public void init(){
        //if((rate == null) || (rate == Label.Rate)){
        if(rate == null) {
                rate = DEFAULT_RATE;
        }
        
        if(insuranceQuote == null){
                insuranceQuote =NO;
        }
    }
    
    public void resetInsurancePremium(){
        productFamily = null;
        insuredPremium = null;
        baseModel = null;
        msrp = 'MSRP or Sales Price';
        state = null;
        machinePurpose = null;          
    }
    
     public Boolean getInsuranceCalc(){
        return (insuredPremium != null);// && this.getMonthlyPayment());
     }    
    
    public PageReference calculateInsurancePremium(){
        insuredPremium = null;
        formatIncomingInsuranceData();
        
        try {
            List<String> messages =  util.validateInsuranceQuote(state, machinePurpose, msrp, baseModel, productFamily);
            if(messages != null && messages.size() > 0){
                    for(String msg:messages){
                            this.addMessage(ApexPages.Severity.ERROR, msg);         
                    }       
            } else {
                insuredPremium = ''+util.getInsurancePremium(state,msrp,machinePurpose);    
            }           
        } catch(Exception e){
            this.addMessage(ApexPages.Severity.ERROR, e.getMessage());      
        }
        
        formatOutgoingInsuranceData();
        return ApexPages.currentPage(); 
    }
    
    public PageReference viewCalcInsurancePremium(){
        PageReference result = Page.CatInsurance;
        return result;  
    }
    
    public Boolean getDealerFlag(){
    	Boolean result = false;
    	if (dealerImageURL != null && dealerImageURL != ''){
    		result = true;
    	}
    	system.debug ('dealer flag = ' + result);
    	return result;
    }
    
	public void getDealer(){
		HTTPResponse hTTPRes;
		HTTPRequest req = new HttpRequest();
		req.setTimeout(120000);
		req.setEndpoint(Admin_Setting__c.getInstance('Dealer URL').text_value__c + ZipCode + '&country='+ pageCountry);
		req.setMethod('GET');
		HTTP http = new HTTP();
		String body;
		hTTPRes = http.send(req);
		body = hTTPRes.getBody();
		
		JSONParser parser = System.JSON.createParser(body);
		while(parser.nextToken() != null)
		{
			if((parser.getCurrentToken() == JSONToken.FIELD_NAME) && (parser.getText() == 'dealerWebsite'))
			{
				parser.nextToken();
				dealerWebsite = parser.getText();
			}
			if((parser.getCurrentToken() == JSONToken.FIELD_NAME) && (parser.getText() == 'dealerLogoUrl'))
			{
				parser.nextToken();
				dealerImageURL = parser.getText();
				if (dealerImageURL.contains('imagethumbnails/'))
				{
					dealerImageURL = dealerImageURL.replace('imagethumbnails/', '');
				}
			}
		}
		system.debug ('dealer website = ' + dealerWebsite);
    	system.debug ('dealer Image = ' + dealerImageURL);
    }
    
    @RemoteAction
	global static String sendELQ (String guid, String email, String Phone, String zip, String company, String productFamily, String productType,
							String baseModel, String msrp, String downpayment, String loanAmount, String rate, 
							String firstName, string lastName, String country, String state, String formName){
		system.debug ('hit eloqua call');
		string ELQcountry;
		
		if (productFamily == system.Label.Scrapers){
			productFamily = 'Wheel-Tractor Scrapers';
		}
		if (productFamily == system.Label.Integrated_Tool_Carriers){
			productFamily = 'Wheel Loaders';
		}
		if (country == 'us')
		{
			ELQcountry = 'United States';
		}
		if (country == 'ca')
		{
			ELQcountry = 'Canada';
		}
		if (country == 'cl')
		{
			ELQcountry = 'Chile';
		}
		if (country == 'au')
		{
			ELQcountry = 'Australia';
		}
		
		list<Product2> baseModelName = [select Name from Product2 where Id =: baseModel];
		
		system.debug('transformed family = ' +productFamily);
		
		string elqRequest = 'http://s2936.t.eloqua.com/e/f2'+
		'?elqFormName='+elqFormName+
		'&elqSiteId='+elqSiteId+
		'&elqCustomerGUID='+guid+
		'&elqCookieWrite=0'+
		'&email='+email+
		'&phone='+phone+
		'&zip='+zip+
		'&company='+company+
		'&productType='+productType+
		'&productFamily='+productFamily+
		'&baseModel='+baseModelName[0].Name+
		'&firstName='+firstName+
		'&lastName='+lastName+
		'&country='+ELQcountry+
		'&state='+state+
		'&formName='+formName+
		'&comment=Down_Payment:'+ downPayment+';MSRP:_'+msrp + ';Loan_Amount:_'+loanAmount + ';rate:_' + rate;
		
		elqRequest = elqRequest.replace (' ', '%20');
		HTTPResponse hTTPRes;
		HTTPRequest req = new HttpRequest();
		req.setTimeout(120000);
		req.setEndpoint(elqRequest);
		req.setMethod('GET');
		HTTP http = new HTTP();
		String body;
		try{
			hTTPRes = http.send(req);
			body = hTTPRes.getBody();
		}catch(Exception e) {
			return e.getMessage();
			// cannot call this function from global
            //addMessage(ApexPages.Severity.ERROR, e.getMessage());              
		}
		return 'success';
	}
	
	public String sendElqNoneStatic (String guid, String email, String Phone, String zip, String company, String productFamily, String productType,
							String baseModel, String msrp, String downpayment, String loanAmount, String rate, 
							String firstName, string lastName, String country, String state, String formName){
		system.debug ('hit eloqua call');
		
		string ELQcountry;
		
		if (productFamily == system.Label.Scrapers){
			productFamily = 'Wheel-Tractor Scrapers';
		}
		if (productFamily == system.Label.Integrated_Tool_Carriers){
			productFamily = 'Wheel Loaders';
		}
		if (country == 'us')
		{
			ELQcountry = 'United States';
		}
		if (country == 'ca')
		{
			ELQcountry = 'Canada';
		}
		if (country == 'cl')
		{
			ELQcountry = 'Chile';
		}
		if (country == 'au')
		{
			ELQcountry = 'Australia';
		}
		
		list<Product2> baseModelName = [select Name from Product2 where Id =: baseModel];
		
		system.debug('transformed family = ' +productFamily);
		
		string elqRequest = 'http://s2936.t.eloqua.com/e/f2'+
			'?elqFormName='+elqFormName+
			'&elqSiteId='+elqSiteId+
			'&elqCustomerGUID='+guid+
			'&elqCookieWrite=0'+
			'&email='+email+
			'&phone='+phone+
			'&zip='+zip+
			'&company='+company+
			'&productType='+productType+
			'&productFamily='+productFamily+
			'&baseModel='+baseModelName[0].Name+
			'&firstName='+firstName+
			'&lastName='+lastName+
			'&country='+ELQcountry+
			'&state='+state+
			'&formName='+formName+
			'&comment=Down_Payment:'+ downPayment+';MSRP:_'+msrp + ';Loan_Amount:_'+loanAmount + ';rate:_' + rate;
		
		elqRequest = elqRequest.replace (' ', '%20');
		HTTPResponse hTTPRes;
		HTTPRequest req = new HttpRequest();
		req.setTimeout(120000);
		req.setEndpoint(elqRequest);
		req.setMethod('GET');
		HTTP http = new HTTP();
		String body;
		try{
			hTTPRes = http.send(req);
			body = hTTPRes.getBody();
		}catch(Exception e) {
			return e.getMessage();           
		}
		return 'success';
	}

    public PageReference calculate(){
        try {
            clearMonthlyPayments();
            insuredPremium = null;
            formatIncomingData();
            //this.getDealer();
            system.debug('APEX GUID = ' + guid);
            system.debug ('zipcode = '+ ZipCode);
            system.debug ('postal code = '+Label.Postal_Code);
            List<String> messages =  util.validate(productFamily, baseModel, msrp, downPayment, loanAmount, rate, productClassification, ZipCode);
            if(messages != null && messages.size() > 0){
                for(String msg:messages){
                        this.addMessage(ApexPages.Severity.ERROR, msg);         
                }       
            } else {
            	populateMonthlyPaymentList(this.ownList,Double.valueOf(loanAmount));
                
                if((NEW_CLASSIFICATION.equalsIgnoreCase(productClassification)) && (util.isValidResValue(baseModel))){
	                Double salesPrice = Double.valueOf(msrp);
	                system.debug('sales price = ' + salesPrice);
	                List<Double> fvsFinanceLease = util.getFinalValueForFinanceLease(baseModel, salesPrice);
	                List<Double> fvsTaxLease = util.getFVForTaxLease(baseModel);
	                system.debug('finance lease list' + fvsFinanceLease);
	               
	                populateMonthlyPaymentListForNonOwn(this.financeLeaseList,fvsFinanceLease,rate,salesPrice);
	                populateMonthlyPaymentListForNonOwn(this.taxLeaseList,fvsTaxLease,rate,salesPrice);
                }
                
                
                if(this.insuranceQuote != null && YES.equalsIgnoreCase(insuranceQuote)){
                    insuredPremium = ''+util.getInsurancePremium(state,msrp,machinePurpose);        
                }
                this.sendElqNoneStatic(guid, email, Phone, ZipCode, companyName, productFamily, productClassification, baseModel, msrp, downpayment, loanAmount, rate, firstName, lastName, pageCountry, '', 'seePayment');   
            }
                      
        } catch(Exception e) {
                this.addMessage(ApexPages.Severity.ERROR, e.getMessage());              
        }  
        this.formatOutgoingData();     
        return ApexPages.currentPage();        
                
    }
    
        public List<SelectOption> getProductFamilyList(){
            List<SelectOption> options = new List<SelectOption>();
            options.add(new SelectOption(NONE, system.Label.Product_Family ));
            
            if (pageCountry ==  null){
                pageCountry = 'US';
            }
            
            
            //Get the English translation
            list<Machine_Family__c> engFamily = [select id, family_name__c from machine_family__c where country__c = :pageCountry];
            
            //Get the families from the family object
            for (Machine_Family__c family : [select id, toLabel(family_name__c) from machine_family__c 
                                                where country__c = :pageCountry order by family_name__c]){
				for (Machine_Family__c engFam: engFamily){
					if (engFam.Id == family.Id){
						options.add(new SelectOption(engFam.family_name__c, family.family_name__c));
					}
				}
            }                      
            return options;
        } 
        
        public List<SelectOption> getBaseModelList(){
            List<SelectOption> options = new List<SelectOption>();
            options.add(new SelectOption(NONE, system.Label.Base_Model));
            for(Product2 model:baseModels){
                options.add(new SelectOption(model.id, model.name));    
            }          
            return options;
        }

        public void getBaseModels(){
            try {
                baseModel = NONE;
                baseModels = util.getProductsByFamily(productFamily, pageCountry);   
            } catch(Exception e) {
                this.addMessage(ApexPages.Severity.ERROR, e.getMessage());              
            }
        }

         private void addMessage(ApexPages.Severity severity,String message){
            ApexPages.Message myMsg = new ApexPages.Message(severity,message);                     
            ApexPages.addMessage(myMsg);
          }
          
          
          
         public class PaymentVO{
            public Integer months {get;set;}
            public Double payment {get;set;}
            
            public PaymentVO(Integer mon,Double pay)
            {
                    months = mon;
                    payment = pay;
            }
         }
         
         public Boolean getMonthlyPayment(){              
                Boolean result = (ownList != null && ownList.size() > 0 );//&& (pageCountry == 'US' || pageCountry == null)
                system.debug('The result from  getMonthlyPayment(): '+ result);
                return result;               
         }
          
        public void clearMonthlyPayments(){
                this.ownList.clear();
                this.financeLeaseList.clear();
                this.taxLeaseList.clear();
        }
        
        public void populateMonthlyPaymentList(List<PaymentVO> dataList,Double amount){
                dataList.clear();
                Double loanRate = Double.valueOf(rate);
				double value = util.calculatePayment(amount,loanRate, 60);
				dataList.add(new PaymentVO(60,value));
				value = util.calculatePayment(amount,loanRate, 48);
				dataList.add(new PaymentVO(48,value));
				value = util.calculatePayment(amount,loanRate, 36);
				dataList.add(new PaymentVO(36,value));
				value = util.calculatePayment(amount,loanRate, 24);
				dataList.add(new PaymentVO(24,value));
        }
        
        
        public void populateMonthlyPaymentListForNonOwn(List<PaymentVO> dataList,List<Double> fvs,String rate,Double msrp){
                dataList.clear();
                Double loanRate = Double.valueOf(rate); 
                double value = util.calculatePaymentForNonOwn(fvs[0], loanRate, 60,msrp);
                value = util.calculatePayment(value,loanRate,60);
                dataList.add(new PaymentVO(60,value));
                value = util.calculatePaymentForNonOwn(fvs[1], loanRate, 48,msrp);
                value = util.calculatePayment(value,loanRate,48);
                dataList.add(new PaymentVO(48,value));
                value = util.calculatePaymentForNonOwn(fvs[2],loanRate, 36,msrp);
                value = util.calculatePayment(value,loanRate,36);
                dataList.add(new PaymentVO(36,value));
                value = util.calculatePaymentForNonOwn(fvs[3],loanRate, 24,msrp);
                value = util.calculatePayment(value,loanRate,24);
                dataList.add(new PaymentVO(24,value));
                //value = util.calculatePaymentForNonOwn(fvs[4],loanRate,12,msrp);
                //value = util.calculatePayment(value,loanRate,12);
                //dataList.add(new PaymentVO(12,value));
        }       
        
        public List<SelectOption> getStateList(){
			List<SelectOption> options = new List<SelectOption>();
			options.add(new SelectOption('None','State'));
			options.add(new SelectOption('ALABAMA','ALABAMA'));
			options.add(new SelectOption('ALASKA','ALASKA'));
			options.add(new SelectOption('ARIZONA','ARIZONA'));      
			options.add(new SelectOption('ARKANSAS','ARKANSAS'));
			options.add(new SelectOption('CALIFORNIA','CALIFORNIA'));
			options.add(new SelectOption('COLORADO','COLORADO'));
			options.add(new SelectOption('CONNECTICUT','CONNECTICUT'));
			options.add(new SelectOption('DELAWARE','DELAWARE'));
			options.add(new SelectOption('FLORIDA','FLORIDA'));
			options.add(new SelectOption('GEORGIA','GEORGIA'));
			options.add(new SelectOption('HAWAII','HAWAII'));
			options.add(new SelectOption('IDAHO','IDAHO'));
			options.add(new SelectOption('ILLINOIS','ILLINOIS'));
			options.add(new SelectOption('INDIANA','INDIANA'));
			options.add(new SelectOption('IOWA','IOWA'));
			options.add(new SelectOption('KANSAS','KANSAS'));
			options.add(new SelectOption('KENTUCKY','KENTUCKY'));
			options.add(new SelectOption('LOUISIANA','LOUISIANA'));
			options.add(new SelectOption('MAINE','MAINE'));
			options.add(new SelectOption('MARYLAND','MARYLAND'));          
			options.add(new SelectOption('MASSACHUSETTS','MASSACHUSETTS'));           
			options.add(new SelectOption('MICHIGAN','MICHIGAN'));
			options.add(new SelectOption('MINNESOTA','MINNESOTA'));
			options.add(new SelectOption('MISSISSIPPI','MISSISSIPPI'));
			options.add(new SelectOption('MISSOURI','MISSOURI'));
			options.add(new SelectOption('MONTANA','MONTANA'));          
			options.add(new SelectOption('NEBRASKA','NEBRASKA'));
			options.add(new SelectOption('NEVADA','NEVADA'));
			options.add(new SelectOption('NEW HAMPSHIRE','NEW HAMPSHIRE'));
			options.add(new SelectOption('NEW JERSEY','NEW JERSEY'));
			options.add(new SelectOption('NEW MEXICO','NEW MEXICO'));
			options.add(new SelectOption('NEW YORK','NEW YORK'));
			options.add(new SelectOption('NORTH CAROLINA','NORTH CAROLINA'));
			options.add(new SelectOption('NORTH DAKOTA','NORTH DAKOTA'));
			options.add(new SelectOption('OHIO','OHIO'));    
			options.add(new SelectOption('OKLAHOMA','OKLAHOMA'));
			options.add(new SelectOption('OREGON','OREGON'));
			options.add(new SelectOption('PENNSYLVANIA','PENNSYLVANIA'));
			options.add(new SelectOption('RHODE ISLAND','RHODE ISLAND'));
			options.add(new SelectOption('SOUTH CAROLINA','SOUTH CAROLINA'));
			options.add(new SelectOption('SOUTH DAKOTA','SOUTH DAKOTA'));
			options.add(new SelectOption('TENNESSEE','TENNESSEE'));
			options.add(new SelectOption('TEXAS','TEXAS'));
			options.add(new SelectOption('UTAH','UTAH'));
			options.add(new SelectOption('VERMONT','VERMONT'));
			options.add(new SelectOption('VIRGINIA','VIRGINIA'));
			options.add(new SelectOption('WASHINGTON','WASHINGTON'));
			options.add(new SelectOption('WASHINGTON DC','WASHINGTON DC'));
			options.add(new SelectOption('WEST VIRGINIA','WEST VIRGINIA'));
			options.add(new SelectOption('WISCONSIN','WISCONSIN'));
			options.add(new SelectOption('WYOMING','WYOMING')); 
		return options;
        }
        
		public List<SelectOption> getStateListByCountry (){
			List<SelectOption> options = new List<SelectOption>();
			if (pageCountry == 'us'){
				options.add(new SelectOption('','State'));
				options.add(new SelectOption('AL','Alabmama'));
				options.add(new SelectOption('AK','Alaska'));      
				options.add(new SelectOption('AS','Arkansas'));
				options.add(new SelectOption('AZ','Arizona'));
				options.add(new SelectOption('CA','California'));
				options.add(new SelectOption('CO','Colorado'));
				options.add(new SelectOption('CT','Connecticut'));
				options.add(new SelectOption('DE','Delaware'));      
				options.add(new SelectOption('DE','District Of Columbia'));
				options.add(new SelectOption('FL','Florida'));
				options.add(new SelectOption('GA','Georgia'));
				options.add(new SelectOption('HI','Hawaii'));
				options.add(new SelectOption('ID','Idaho'));
				options.add(new SelectOption('IL','Illinois'));
				options.add(new SelectOption('IN','Indiana'));
				options.add(new SelectOption('IA','Iowa'));
				options.add(new SelectOption('KS','Kansas'));
				options.add(new SelectOption('KY','Kentucky'));
				options.add(new SelectOption('LA','Louisiana'));
				options.add(new SelectOption('ME','Maine'));
				options.add(new SelectOption('MD','Maryland'));          
				options.add(new SelectOption('MA','Massachussetts'));           
				options.add(new SelectOption('MI','Michigan'));
				options.add(new SelectOption('MN','Minnesota'));
				options.add(new SelectOption('MS','Mississippi'));
				options.add(new SelectOption('MO','Missouri'));
				options.add(new SelectOption('MT','Montana'));          
				options.add(new SelectOption('NE','Nebraska'));
				options.add(new SelectOption('NV','Nevada'));
				options.add(new SelectOption('NH','New Hampshire'));
				options.add(new SelectOption('NJ','New Jersey'));
				options.add(new SelectOption('NM','New Mexico'));
				options.add(new SelectOption('NY','New York'));
				options.add(new SelectOption('NC','North Carolina'));
				options.add(new SelectOption('ND','North Dakota'));
				options.add(new SelectOption('OH','Ohio'));    
				options.add(new SelectOption('OK','Oklahoma'));
				options.add(new SelectOption('OR','Oregon'));
				options.add(new SelectOption('PA','Pennsylvania'));
				options.add(new SelectOption('RI','Rhode Island'));
				options.add(new SelectOption('SC','South Carolina'));
				options.add(new SelectOption('SD','South Dakota'));
				options.add(new SelectOption('TN','Tennessee'));
				options.add(new SelectOption('TX','Texas'));
				options.add(new SelectOption('UT','Utah'));
				options.add(new SelectOption('VT','Vermont'));
				options.add(new SelectOption('VA','Virginia'));
				options.add(new SelectOption('WA','Washington'));
				options.add(new SelectOption('WV','West Virginia'));
				options.add(new SelectOption('WI','Wisconsin'));
				options.add(new SelectOption('WY','Wyoming'));
			}else if (pageCountry == 'ca'){
				options.add(new SelectOption('','Province'));
				options.add(new SelectOption('AB','Alberta'));
				options.add(new SelectOption('BC','British Columbia'));
				options.add(new SelectOption('NB','New Brunswick'));
				options.add(new SelectOption('NL','Newfoundland and Labrador'));
				options.add(new SelectOption('NS','Nova Scotia'));
				options.add(new SelectOption('NT','Northwest Territories'));
				options.add(new SelectOption('NU','Nunavut'));
				options.add(new SelectOption('ON','Ontario'));
				options.add(new SelectOption('PE','Prince Edward Island'));
				options.add(new SelectOption('QC','Quebec'));
				options.add(new SelectOption('SK','Saskatchewan'));
				options.add(new SelectOption('YT','Yukon Territory'));
			}else if (pageCountry == 'cl'){
				options.add(new SelectOption('','Region'));
				options.add(new SelectOption('AI','Aisén del General Carlos Ibáñez del Campo'));
				options.add(new SelectOption('AN','Antofagasta'));
				options.add(new SelectOption('AR','Araucanía'));
				options.add(new SelectOption('AP','Arica y Parinacota'));
				options.add(new SelectOption('AT','Atacama'));
				options.add(new SelectOption('BI','Bío-Bío'));
				options.add(new SelectOption('CO','Coquimbo'));
				options.add(new SelectOption('LI','Libertador General Bernardo OHiggins'));
				options.add(new SelectOption('LL','Los Lagos'));
				options.add(new SelectOption('LR','Los Ríos'));
				options.add(new SelectOption('MA','Magallanes y Antártica Chilena'));
				options.add(new SelectOption('ML','Maule'));
				options.add(new SelectOption('RM','Región Metropolitana de Santiago'));
				options.add(new SelectOption('TA','Tarapacá'));
				options.add(new SelectOption('VS','Valparaíso'));
			}else if (pageCountry == 'au'){
				options.add(new SelectOption('','State'));
				options.add(new SelectOption('ACT','Australian Capital Territory'));
				options.add(new SelectOption('NSW','New South Wales'));
				options.add(new SelectOption('NT','Northern Territory'));
				options.add(new SelectOption('QLD','Queensland'));
				options.add(new SelectOption('SA','South Australia'));
				options.add(new SelectOption('TAS','Tasmania'));
				options.add(new SelectOption('VIC','Victoria'));
				options.add(new SelectOption('WA','Western Australia'));
			}
			return options;
		}
        
        public List<SelectOption> getMachinePurposeList(){
                return util.getMachinePurposes();
        }
        
        public List<SelectOption> getInsuranceQuoteList(){
                return util.getInsuranceQuoteOptions();
        }                               
        
        public List<SelectOption> getProductClassificationList(){
            List<SelectOption> options = new List<SelectOption>();            
            
            options.add(new SelectOption(NONE, system.Label.Product_Type ));
            Schema.DescribeFieldResult fieldResult = Product2.Product_Classification__c.getDescribe();
            List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
            system.debug('newpicklist values: ' + ple);
            for(Schema.PicklistEntry p : ple){
                    system.debug('newpicklist: ' + p);
                    options.add(new SelectOption(p.getValue(), p.getLabel()));
            }   
            return options;
        }        
        
        public void displayInsuranceOptions(){
            try {
                    this.state = NONE;
                    this.insuredPremium = null;
                    this.machinePurpose = NONE;
            }
            catch(Exception e)
            {
                    this.addMessage(ApexPages.Severity.ERROR, e.getMessage());              
            }               
        }
        

        
        
        public void formatIncomingData(){
            msrp = formatInputValues(msrp);
            downPayment = formatInputValues(downPayment);
            system.debug('loan amount before format input values'+loanAmount);
            loanAmount = formatInputValues(loanAmount);
            system.debug('loan amount after format input values'+loanAmount);
            Decimal salesPrice = 0.0;               
            if(util.isNumeric(msrp))
            {
                    salesPrice = Decimal.valueOf(msrp);
                            
            } 
            this.insuredValue = ''+(salesPrice * 1.1);
            insuredValue = formatInputValues(insuredValue);
            insuredPremium = formatInputValues(insuredPremium);
        }
        
        public String formatInputValues(String value){
            String temp = value;
            if(temp != null){
                temp = temp.replace(',','');
                temp = temp.replace('$','');
            } 
            
         	return temp;               
        }
        
        public void formatOutgoingData(){
            msrp = formatAmount(msrp);
            downPayment = formatAmount(downPayment);
            loanAmount = formatAmount(loanAmount);
            insuredValue = formatAmount(insuredValue);
            insuredPremium = formatAmount(insuredPremium);
        }
        
        public String formatAmount(String value){
            String temp = value;
            if(temp != null && util.isNumeric(temp)){
                Decimal decValue = Decimal.valueOf(temp);
                decValue = decValue.setScale(2);
                List<String> args = new String[]{'0','number','###,###,###.##'};
                String formated = String.format(decValue.format(),args);
                Integer dotIndex = formated.indexOf('.');
                if(dotIndex < 0) {
                    formated += '.';
                    for(Integer i=0; i<2; i++) {
                      formated += '0';  
                    }
                  } else {
                    Integer needed = 2 - formated.substring(dotIndex+1).length();
                    for(Integer i=0; i <needed; i++) {
                      formated += '0';
                    }
                  }
                  temp = '$'+formated;                
            } 
           system.debug('loan amount after format'+temp);
           return temp;               
        }
        
        
	public Boolean getContainsTaxLease(){
       return (taxLeaseList != null && taxLeaseList.size() > 0 && productClassification == NEW_CLASSIFICATION );
	} 
         
   public Boolean getContainsFinanceLease(){
       return (financeLeaseList != null && financeLeaseList.size()>0 && productClassification == NEW_CLASSIFICATION);
   }

	public Boolean getShowInsurancePanel(){  
		recalculateInsuredValue();
	    return YES.equalsIgnoreCase(insuranceQuote);
	}
        
   public void recalculateInsuredValue(){
   	    //Do some calculation
   	    Decimal salesPrice = 0.0;               
        if(util.isNumeric(msrp)){
                salesPrice = Decimal.valueOf(msrp);
        }               
        insuredValue = ''+(salesPrice * 0.1);
   }
   
   public void populateInsuredValue(){
		Decimal salesPrice = 0.0;               
		if(util.isNumeric(msrp)){
			salesPrice = Decimal.valueOf(msrp);
		}               
		insuredValue = ''+(salesPrice * 1.1);
   }
            
   //To reset the values in the page based on click of 'Reset' button   
   public void reset() {
        clearMonthlyPayments();
     	this.setDefaultValues();
        insuranceQuote =NO;
   }
   
    public void formatIncomingInsuranceData(){
        msrp = formatInputValues(msrp);
        this.insuredValue = calculateInsuredValue();
        insuredValue = formatInputValues(insuredValue);
    }
    
    private String calculateInsuredValue(){
    	Decimal salesPrice = 0.0;
        if(util.isNumeric(msrp)){
            salesPrice = Decimal.valueOf(msrp);
        } 
        return ''+(salesPrice * 1.1);
    }               
    
    public void formatOutgoingInsuranceData(){
        msrp = formatAmount(msrp);
        insuredValue = formatAmount(insuredValue);
        insuredPremium = formatAmount(insuredPremium);
    } 
    
    public String getBaseModelName(){
        String result = '';
        for(Product2 model:baseModels){
            String id = model.id;
            if(id.equalsIgnoreCase(baseModel)){
                result = model.name;
                break;  
            }    
        }
        return result;      
    }
    
    //Method to get the banners of the countries, based on the country parameter input from URL
    public String getBannerName(){      
       return 'CalcBanners/PmtCalBanner' + getPageLanguage() + '.jpeg';          
    }
    
    public Boolean getShowInsuranceLink(){
        return getMonthlyPayment() == true && (pageCountry == 'US' || pageCountry == null);
	}
	
	
}