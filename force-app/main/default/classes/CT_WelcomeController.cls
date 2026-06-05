public with sharing class CT_WelcomeController {
	public String locale {get;set;}
	public List<String> locales {get;set;}
	public String country {get; set;}
	public String language {get; set;}
	public String CountryLanguage {get; set;}
	public static final String NONE = 'None';
	
	public CT_WelcomeController(){
        language = ApexPages.currentPage().getParameters().get('lang');
    	country = ApexPages.currentPage().getParameters().get('country');
	}
	
	public List<SelectOption> getCountryLanguageList(){
            
            List<SelectOption> options = new List<SelectOption>();            
            
            options.add(new SelectOption(NONE,system.Label.CountryLanguage));
			options.add(new SelectOption('au-en', system.Label.au_en));			
			options.add(new SelectOption('ca-en', system.Label.ca_en));
			options.add(new SelectOption('ca-fr', system.Label.ca_fr));
			options.add(new SelectOption('cl-es', system.Label.cl_es));
			options.add(new SelectOption('cl-en', system.Label.cl_en));			
			options.add(new SelectOption('fr-fr', system.Label.fr_fr));
			options.add(new SelectOption('fr-en', system.Label.fr_en));
			options.add(new SelectOption('de-de', system.Label.de_de));
			options.add(new SelectOption('de-en', system.Label.de_en));
			options.add(new SelectOption('us-en', system.Label.us_en));
            return options;
        }
	
	public PageReference updateLocale(){
		
		PageReference pageref;
		
		if (CountryLanguage == 'us-en'){
			country = 'us';
			language = 'en';
			pageref = new PageReference ('/apex/Customer_Solutions?country='+country+'&lang='+language);
		}
		if (CountryLanguage == 'ca-en'){
			country = 'ca';
			language = 'en';
			pageref = new PageReference ('/apex/Customer_Solutions?country='+country+'&lang='+language);
		}
		if (CountryLanguage == 'ca-fr'){
			country = 'ca';
			language = 'fr_ca';
			pageref = new PageReference ('/apex/Customer_Solutions?country='+country+'&lang='+language);
		}
		if (CountryLanguage == 'cl-en'){
			country = 'cl';
			language = 'en';
			pageref = new PageReference ('/apex/financecalculator?country='+country+'&lang='+language);
		}
		if (CountryLanguage == 'cl-es'){
			country = 'cl';
			language = 'es';
			pageref = new PageReference ('/apex/financecalculator?country='+country+'&lang='+language);
		}
		if (CountryLanguage == 'de-en'){
			country = 'de';
			language = 'en';
			pageref = new PageReference ('/apex/decisiontree?country='+country+'&lang='+language);
		}
		if (CountryLanguage == 'de-de'){
			country = 'de';
			language = 'de';
			pageref = new PageReference ('/apex/decisiontree?country='+country+'&lang='+language);
		}
		if (CountryLanguage == 'fr-en'){
			country = 'fr';
			language = 'en';
			pageref = new PageReference ('/apex/decisiontree?country='+country+'&lang='+language);
		}
		if (CountryLanguage == 'fr-fr'){
			country = 'fr';
			language = 'fr';
			pageref = new PageReference ('/apex/decisiontree?country='+country+'&lang='+language);
		}
		if (CountryLanguage == 'au-en'){
			country = 'au';
			language = 'en';
			pageref = new PageReference ('/apex/decisiontree?country='+country+'&lang='+language);
		}
		return pageref;
	}
}